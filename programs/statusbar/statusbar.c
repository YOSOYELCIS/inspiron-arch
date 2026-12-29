#define _POSIX_C_SOURCE 200809L
#include <X11/Xlib.h>
#include <X11/Xatom.h>
#include <stdio.h>
#include <time.h>
#include <unistd.h>
#include <string.h>
#include <dirent.h>
#include <sys/stat.h>
#include <sys/sysmacros.h>

double get_memory_usage(void)
{
	FILE *file = fopen("/proc/meminfo", "r");

	if(file == NULL) return -1.0;

	unsigned long total = 0;
	unsigned long available = 0;
	char line[256];

	while(fgets(line, sizeof(line), file))
	{
		if(strncmp(line, "MemTotal:", 9) == 0)
			sscanf(line, "MemTotal: %lu", &total);

		else if(strncmp(line, "MemAvailable:", 13) == 0)
			sscanf(line, "MemAvailable: %lu", &available);

		if(total > 0 && available > 0) break;
	}

	fclose(file);

	if(total == 0) return -1.0;

	return 100.0 * (total - available) / total;
}

double get_cpu_usage(void)
{
	static unsigned long long prev_total = 0;
	static unsigned long long prev_idle = 0;

	unsigned long long user, nice, system;
	unsigned long long idle, iowait;
	unsigned long long irq, softirq, steal;

	FILE *file = fopen("/proc/stat", "r");

	if(file == NULL) return -1.0;

	int fields = fscanf(file,
		"cpu %llu %llu %llu %llu %llu %llu %llu %llu",
		&user, &nice, &system, &idle, &iowait, &irq, &softirq, &steal);

	fclose(file);

	if(fields != 8) return -1.0;

	unsigned long long idle_time = idle + iowait;
	unsigned long long total = user + nice + system + idle + iowait + irq + softirq + steal;

	unsigned long long delta_total = total - prev_total;
	unsigned long long delta_idle = idle_time - prev_idle;

	int first_reading = (prev_total == 0);

	prev_total = total;
	prev_idle = idle_time;

	if(first_reading || delta_total == 0) return -1.0;

	return 100.0 * (1.0 - (double)delta_idle / delta_total);
}

double get_cpu_temperature(void)
{
	DIR *dir = opendir("/sys/class/hwmon");

	if(dir == NULL) return -1.0;

	struct dirent *entry;
	char path[512];
	char name[64];
	double temperature = -1.0;

	while((entry =  readdir(dir)) != NULL)
	{
		if(strncmp(entry->d_name, "hwmon", 5) != 0) continue;

		snprintf(path, sizeof(path), "/sys/class/hwmon/%s/name", entry->d_name);

		FILE *file = fopen(path, "r");

		if(file == NULL) continue;

		int result = fscanf(file, "%63s", name);
		fclose(file);

		if(result != 1 || strcmp(name, "coretemp") != 0) continue;

		snprintf(path, sizeof(path), "/sys/class/hwmon/%s/temp1_input", entry->d_name);

		file = fopen(path, "r");

		if(file == NULL) continue;

		long millidegrees;

		if(fscanf(file, "%ld", &millidegrees) == 1) temperature = millidegrees / 1000.0;

		fclose(file);

		if(temperature >= 0) break;
	}

	closedir(dir);

	return temperature;
}

/* Measure busy time on the block device backing the root filesystem. */
double get_disk_utilization(const char *path)
{
	static unsigned long long prev_busy = 0;
	static struct timespec prev_time;
	static dev_t prev_device;
	static int have_sample = 0;

	struct stat info;
	struct timespec now;
	char device[128], partition[160], stats[160];
	unsigned long long busy = 0;

	if(stat(path, &info) != 0) goto unavailable;

	/* Resolve the filesystem device by major/minor, not by disk name. */
	snprintf(device, sizeof(device), "/sys/dev/block/%u:%u",
		major(info.st_dev), minor(info.st_dev));
	snprintf(partition, sizeof(partition), "%s/partition", device);

	/* A partition's parent is the whole disk (SATA, NVMe, etc.). */
	if(access(partition, F_OK) == 0)
		snprintf(stats, sizeof(stats), "%s/../stat", device);
	else
		snprintf(stats, sizeof(stats), "%s/stat", device);

	FILE *file = fopen(stats, "r");
	if(file == NULL) goto unavailable;

	/* Field 10 of the block-device stat file is I/O busy milliseconds. */
	int fields = 0;
	while(fields < 10 && fscanf(file, "%llu", &busy) == 1)
		fields++;
	fclose(file);

	if(fields != 10 || clock_gettime(CLOCK_MONOTONIC, &now) != 0)
		goto unavailable;

	double elapsed_ms = (now.tv_sec - prev_time.tv_sec) * 1000.0
		+ (now.tv_nsec - prev_time.tv_nsec) / 1000000.0;
	double utilization = -1.0;

	if(have_sample && info.st_dev == prev_device &&
	   busy >= prev_busy && elapsed_ms > 0.0)
	{
		utilization = 100.0 * (busy - prev_busy) / elapsed_ms;
		if(utilization > 100.0) utilization = 100.0;
	}

	prev_busy = busy;
	prev_time = now;
	prev_device = info.st_dev;
	have_sample = 1;

	return utilization;

unavailable:
	have_sample = 0;
	return -1.0;
}


/* Publish audio state independently of the right-hand status text. */
static void publish_volume(Display *display, Window root, Atom atom)
{
    static char previous[32];
    char output[128];
    char volume[32] = "VOL --";
    double level;
    FILE *file = popen("LC_ALL=C wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null", "r");

    if (file) {
        int valid = fgets(output, sizeof(output), file) != NULL
            && sscanf(output, "Volume: %lf", &level) == 1;
        if (pclose(file) == 0 && valid) {
            if (strstr(output, "[MUTED]"))
                snprintf(volume, sizeof(volume), "VOL MUTE");
            else
                snprintf(volume, sizeof(volume), "VOL %.0f%%", level * 100);
        }
    }
    if (strcmp(previous, volume) != 0) {
        XChangeProperty(display, root, atom, XA_STRING, 8, PropModeReplace,
                        (unsigned char *)volume, (int)strlen(volume));
        strcpy(previous, volume);
    }
}

int main(void)
{
	Display *display = XOpenDisplay(NULL);

	if(display == NULL)
	{
		fprintf(stderr, "Unable to open X display\n");
		return 1;
	}

	Window root = DefaultRootWindow(display);
	Atom volumeatom = XInternAtom(display, "_INSPIRON_VOLUME", False);
	char status[256];
	char datetime[64];

	while(1)
	{
		double cpu = get_cpu_usage();
		double ram = get_memory_usage();
		double temp = get_cpu_temperature();
		double disk = get_disk_utilization("/");

		time_t now = time(NULL);
		struct tm *local = localtime(&now);

		if(local != NULL)
		{
			strftime(datetime, sizeof(datetime), "%b %-d | %-I:%M %p", local);

			char cpu_text[32];
			char ram_text[32];
			char temp_text[32];
			char disk_text[32];

			if(cpu < 0) snprintf(cpu_text, sizeof(cpu_text), "N/A");
			else snprintf(cpu_text, sizeof(cpu_text), "%.1f%%", cpu);

			if(ram < 0) snprintf(ram_text, sizeof(ram_text), "N/A");
			else snprintf(ram_text, sizeof(ram_text), "%.1f%%", ram);

			if(temp < 0) snprintf(temp_text, sizeof(temp_text), "N/A");
			else snprintf(temp_text, sizeof(temp_text), "%.0f\u00B0C", temp);

			if(disk < 0) snprintf(disk_text, sizeof(disk_text), "N/A");
			else snprintf(disk_text, sizeof(disk_text), "%.1f%%", disk);

			snprintf(status, sizeof(status), "CPU %s | %s | RAM %s | IO %s | %s", cpu_text, temp_text, ram_text, disk_text, datetime);
			publish_volume(display, root, volumeatom);
			XStoreName(display, root, status);
			XFlush(display);
		}
		sleep(1);
	}

	return 0;
}
