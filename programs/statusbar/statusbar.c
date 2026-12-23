#include <X11/Xlib.h>
#include <stdio.h>
#include <time.h>
#include <unistd.h>
#include <string.h>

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


int main(void)
{
	Display *display = XOpenDisplay(NULL);

	if(display == NULL)
	{
		fprintf(stderr, "Unable to open X display\n");
		return 1;
	}

	Window root = DefaultRootWindow(display);
	char status[256];
	char datetime[64];

	while(1)
	{
		double cpu = get_cpu_usage();
		double ram = get_memory_usage();

		time_t now = time(NULL);
		struct tm *local = localtime(&now);

		if(local != NULL)
		{
			strftime(datetime, sizeof(datetime), "%a %b %d | %I:%M:%S %p", local);

			char cpu_text[32];
			char ram_text[32];

			if(cpu < 0) snprintf(cpu_text, sizeof(cpu_text), "N/A");
			else snprintf(cpu_text, sizeof(cpu_text), "%.1f%%", cpu);

			if(ram < 0) snprintf(ram_text, sizeof(ram_text), "N/A");
			else snprintf(ram_text, sizeof(ram_text), "%.1f%%", ram);

			snprintf(status, sizeof(status), "CPU %s | RAM %s | %s", cpu_text, ram_text, datetime);
			XStoreName(display, root, status);
			XFlush(display);
		}
		sleep(1);
	}

	return 0;
}
