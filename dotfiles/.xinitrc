#!/bin/sh

# Desktop appearance
xsetroot -solid "#20242b"

# Start custom system monitor statusbar
statusbar &
STATUS_PID=$!

# Start window manager
dwm

# Start window manager
dwm

# Clean up when dwm exits
kill "$STATUS_PID" 2>/dev/null
