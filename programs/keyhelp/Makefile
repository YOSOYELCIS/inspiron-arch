CC = gcc
CFLAGS = -Wall -Wextra -O2
CPPFLAGS = $(shell pkg-config --cflags x11 xft)
LDLIBS = $(shell pkg-config --libs x11 xft)

PREFIX = /usr/local

keyhelp: keyhelp.c
	$(CC) $(CPPFLAGS) $(CFLAGS) $< -o $@ $(LDLIBS)

install: keyhelp
	install -Dm755 keyhelp $(PREFIX)/bin/keyhelp

uninstall:
	rm -f $(PREFIX)/bin/keyhelp

clean:
	rm -f keyhelp

.PHONY: install uninstall clean