#!/bin/sh

# initialize X11 session environment
if [ -d /etc/X11/xinit/xinitrc.d ]; then
	for f in /etc/X11/xinit/xinitrc.d/?*.sh;do
		[ -x "$f" ] && . "$f"
	done
	unset f
fi

# Desktop appearance
xsetroot -solid "#000000"

if [ -x "$HOME/.fehbg" ]; then
	"$HOME/.fehbg"
fi

# Start custom system monitor statusbar
statusbar &
STATUS_PID=$!

# Start window manager
dwm

# Start window manager
dwm

# Clean up when dwm exits
kill "$STATUS_PID" 2>/dev/null
