#!/usr/bin/env bash

set -euo pipefail

source "$REPO_DIR/scripts/common.sh"

DOTFILES="$REPO_DIR/dotfiles"
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"

BACKUP_ROOT="$HOME/.local/state/inspiron-arch/backups"
BACKUP_DIR="$BACKUP_ROOT/$(date +%Y%m%d-%H%M%S)-$$"

info "Starting user configuration deployment."

# Deploy an individual configuration file.
deploy_file() {
    local source="$1"
    local destination="$2"
    local permissions="${3:-644}"
    local backup

    [[ -f "$source" ]] ||
        die "Missing configuration: $source"

    # Avoid overwriting symbolic links.
    if [[ -L "$destination" ]]; then
        die "Destination is a symbolic link: $destination"
    fi

    if [[ -e "$destination" && ! -f "$destination" ]]; then
        die "Destination is not a regular file: $destination"
    fi

    # Skip identical files.
    if [[ -f "$destination" ]] &&
        cmp -s "$source" "$destination"; then

        info "Already configured: $destination"

        run chmod "$permissions" "$destination"
        return
    fi

    # Preserve an existing configuration.
    if [[ -f "$destination" ]]; then
        backup="$BACKUP_DIR$destination"

        info "Backing up: $destination"

        run mkdir -p "$(dirname "$backup")"
        run cp -p "$destination" "$backup"
    fi

    # Install the repository configuration.
    info "Deploying: $destination"

    run install -Dm"$permissions" \
        "$source" "$destination"
}

# Shell and X11 configurations.
for file in .bashrc .bash_profile .nanorc .xinitrc; do
    deploy_file "$DOTFILES/$file" "$HOME/$file"
done

# Wallpaper and initialization script.
deploy_file "$DOTFILES/.fehbg" \
    "$HOME/.fehbg" 755

deploy_file "$DOTFILES/wallpapers/arch-gruvbox.png" \
    "$HOME/arch-gruvbox.png"

# Application configurations.
for file in \
    rofi/config.rasi \
    rofimoji.rc \
    Mousepad/accels.scm \
    Thunar/accels.scm \
    Thunar/uca.xml \
    btop/btop.conf \
    gtk-3.0/settings.ini \
    xfce4/xfconf/xfce-perchannel-xml/thunar.xml \
    mimeapps.list \
    pavucontrol.ini \
    user-dirs.dirs
do
    deploy_file "$DOTFILES/$file" \
        "$CONFIG_HOME/$file"
done

# Deploy Flameshot with a user-specific screenshot path.
run mkdir -p "$HOME/Pictures/Screenshots"

if [[ "$DRY_RUN" == "1" ]]; then

    info "Preparing portable Flameshot configuration."

    sed "s|__HOME__|$HOME|g" \
        "$DOTFILES/flameshot/flameshot.ini"

else

    flameshot_config="$(mktemp)"

    sed "s|__HOME__|$HOME|g" \
        "$DOTFILES/flameshot/flameshot.ini" \
        > "$flameshot_config"

    deploy_file "$flameshot_config" \
        "$CONFIG_HOME/flameshot/flameshot.ini"

    rm -f "$flameshot_config"

fi

# Visual Studio Code preferences.
deploy_file "$DOTFILES/Code/settings.json" \
    "$CONFIG_HOME/Code/User/settings.json"

# Visual Studio Code extensions.
EXTENSION_LIST="$DOTFILES/Code/extensions.txt"

if [[ -s "$EXTENSION_LIST" ]]; then
    if [[ "${DRY_RUN:-0}" != "1" ]]; then
        require_command code
    fi

    while IFS= read -r extension; do
        [[ -z "$extension" ]] && continue

        info "Installing VS Code extension: $extension"

        run code --install-extension "$extension"

    done < "$EXTENSION_LIST"
fi

info "User configuration deployment completed."
info "Backup location, if needed: $BACKUP_DIR"
