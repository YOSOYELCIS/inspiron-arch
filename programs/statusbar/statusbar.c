#include <X11/Xlib.h>
#include <stdio.h>
#include <time.h>
#include <unistd.h>

int main(void)
{
	Display *display = XOpenDisplay(NULL);

	if(display == NULL)
	{
		fprintf(stderr, "Unable to open X display\n");
		return 1;
	}

	Window root = DefaultRootWindow(display);
	char status[128];

	while(1)
	{
		time_t now = time(NULL);
		struct tm *local = localtime(&now);

		if(local != NULL)
		{
			strftime(status, sizeof(status), "%a %b %d | %I:%M:%S %p", local);
			XStoreName(display, root, status);
			XFlush(display);
		}
		sleep(1);
	}

	return 0;
}
