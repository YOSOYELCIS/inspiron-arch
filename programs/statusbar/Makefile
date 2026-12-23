CC = gcc
CFLAGS = -Wall -Wextra -O2
LDLIBS = -lX11

statusbar: statusbar.c
	$(CC) $(CFLAGS) $< -o $@ $(LDLIBS)

clean:
	rm -f statusbar

.PHONY: clean
