CC = gcc
CFLAGS = -Wall -Wextra -O2
LDLIBS = -lX11

PREFIX = /usr/local
BINDIR = $(PREFIX)/bin

statusbar: statusbar.c
	$(CC) $(CFLAGS) $< -o $@ $(LDLIBS)

install: statusbar
	install -Dm755 statusbar $(DESTDIR)$(BINDIR)/statusbar

uninstall:
	rm -f $(DESTDIR)$(BINDIR)/statusbar

clean:
	rm -f statusbar

.PHONY: clean
