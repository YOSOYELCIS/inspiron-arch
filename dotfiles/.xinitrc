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

# Screen locking and session security
export XSECURELOCK_AUTH_BACKGROUND_COLOR="#000000"
export XSECURELOCK_AUTH_FOREGROUND_COLOR="#89b482"

xset s 1800 0

xss-lock --transfer-sleep-lock -- xsecurelock &
LOCK_PID=$!

# Start window manager
dwm

# Clean up when dwm exits
kill "$STATUS_PID" "$LOCK_PID" 2>/dev/null
