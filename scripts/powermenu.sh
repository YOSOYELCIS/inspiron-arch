#!/bin/bash

# Display power options
choice=$(printf '%s\n' \
    "Shutdown" \
    "Restart" \
    "Suspend" \
    "Hibernate" \
    "Log Out" \
    "Cancel" |
    rofi -dmenu -i -no-custom \
        -p "Power Menu" \
        -theme-str 'window { width : 30%; }
                    listview { lines : 6; }'
)  || exit 0

case "$choice" in
    Shutdown)
        systemctl poweroff
        ;;
    Restart)
        systemctl reboot
        ;;
    Suspend)
        systemctl suspend
        ;;
    Hibernate) 
        systemctl hibernate
        ;;
    "Log Out")
        loginctl terminate-session ""
        ;;
    *)
        exit 0
        ;;
esac