#!/bin/bash
# Install the desktop next to whatever you already use. Nothing existing is removed:
# it adds packages, one link, and one entry on the login screen (or, on a fresh Arch, the login screen itself). Undo with ./uninstall.sh
set -euo pipefail
repo=$(dirname "$(readlink -f "$0")")
config=${XDG_CONFIG_HOME:-$HOME/.config} data=${XDG_DATA_HOME:-$HOME/.local/share} state=${XDG_STATE_HOME:-$HOME/.local/state}
icons_commit=a5f16dac25accc3b491b041c4d8bd1dd72141a56

say() { printf '\n\033[1m%s\033[0m\n' "$*"; }
stop() { printf '\n\033[31m%s\033[0m\n' "$*" >&2; exit 1; }
ask() { local a; read -rp "$1 [y/N] " a; [[ $a == [yY]* ]]; }

[ "$(id -u)" != 0 ] || stop "Run this as yourself, not as root. It asks for your password when it needs it."
command -v pacman >/dev/null || stop "This needs Arch Linux (or Omarchy, which is based on it)."
free=$(($(stat -f -c '%a*%S' "$HOME") / 1048576))
[ "$free" -gt 3000 ] || stop "Only $free MB of disk space is free. Please free up at least 3 GB first."
link=$config/quickshell/rice
if [ -e "$link" ] && [ ! -L "$link" ]; then stop "$link already exists and isn't ours. Move it away first."; fi

packages=(quickshell hyprland matugen alacritty grim wf-recorder wl-clipboard cliphist librsvg python-pillow inter-font ttf-jetbrains-mono
    libqalculate pacman-contrib brightnessctl playerctl upower libnotify fd hyprsunset hyprpolkitagent bluez bluez-utils xdg-desktop-portal-hyprland xdg-desktop-portal-gtk
    qt6-svg qt6-imageformats qt6-wayland adw-gtk-theme nautilus papers loupe gnome-text-editor gnome-calculator mpv satty gnome-keyring libsecret gcr seahorse)
pacman -Qq tlp >/dev/null 2>&1 || packages+=(power-profiles-daemon)
mapfile -t missing < <(pacman -T "${packages[@]}" || true)

say "1 of 6  Programs"
if [ "${#missing[@]}" -gt 0 ]; then
    echo "To install: ${missing[*]}"
    # --ask=4 answers yes when a package we want (nautilus) conflicts with one you have: the old one goes
    sudo pacman -S --needed --ask=4 "${missing[@]}" || stop "Installing failed. Update your system first (on Omarchy: omarchy update), then run this again."
else echo "Everything is already here."; fi

version=$(Hyprland --version 2>/dev/null || true)
[[ $version =~ ([0-9]+\.[0-9]+) ]] && version=${BASH_REMATCH[1]} || version=0.0
[ "${version%%.*}" -gt 0 ] || [ "${version##*.}" -ge 55 ] || stop "Hyprland $version is too old; this needs 0.55 or newer. Update your system, then run this again."
verdict=$(Hyprland --verify-config --config "$repo/hypr/hyprland.lua" 2>&1 || true)
[[ $verdict == *"config ok"* ]] || stop "Your Hyprland ($version) doesn't accept the config. Nothing was changed besides the programs."

say "2 of 6  System basics"
# yay: installs apps from the AUR, and lets Settings → Software find them
if ! command -v yay >/dev/null && ! command -v paru >/dev/null; then
    echo "Installing yay..."
    sudo pacman -S --needed --noconfirm base-devel git
    build=$(mktemp -d)
    if git clone -q --depth 1 https://aur.archlinux.org/yay-bin.git "$build/yay-bin" && (cd "$build/yay-bin" && makepkg -si --noconfirm); then echo "yay is ready."
    else echo "Could not install yay. Settings → Software will show official apps only."; fi
    rm -rf -- "$build"
fi
# zram: compressed memory, so 4 GB stretches further before things slow down
if [[ $(swapon --show=NAME --noheadings) != *zram* ]]; then
    sudo pacman -S --needed --noconfirm zram-generator
    [ -e /etc/systemd/zram-generator.conf ] || printf '[zram0]\nzram-size = ram / 2\ncompression-algorithm = zstd\n' | sudo tee /etc/systemd/zram-generator.conf >/dev/null
    sudo systemctl daemon-reload
    sudo systemctl start systemd-zram-setup@zram0.service && echo "Compressed memory is on." || echo "Compressed memory starts after a restart."
else echo "Compressed memory is already on."; fi
# Snapshots: a copy of the system before every update or install, to go back to if one breaks something
if [ "$(findmnt -no FSTYPE /)" = btrfs ]; then
    if [ ! -e /etc/snapper/configs/root ]; then
        sudo pacman -S --needed --noconfirm snapper snap-pac
        if mountpoint -q /.snapshots; then
            # archinstall already made a place for them; snapper insists on making its own, so swap it back afterwards
            sudo umount /.snapshots && sudo rmdir /.snapshots
            sudo snapper -c root create-config /
            sudo btrfs subvolume delete -q /.snapshots && sudo mkdir /.snapshots && sudo mount -a
        else sudo snapper -c root create-config /; fi
        # Only the last 10, and none on a timer: the disk is small
        sudo snapper -c root set-config NUMBER_LIMIT=10 NUMBER_LIMIT_IMPORTANT=5 TIMELINE_CREATE=no
        sudo systemctl enable --now snapper-cleanup.timer
        echo "Snapshots are on. List them with: snapper list"
    else echo "Snapshots are already set up."; fi
else echo "Snapshots need a btrfs disk; this one isn't, so skipped."; fi

say "3 of 6  Your apps (optional)"
helper=$(command -v yay || command -v paru || true)
if [ -n "$helper" ]; then
    for app in helium-browser-bin spotifast-bin zapfast-bin visual-studio-code-bin; do
        pacman -Qq "$app" >/dev/null 2>&1 && continue
        note=""; [ "$app" = zapfast-bin ] && note=" (unofficial: WhatsApp could restrict your account)"
        if ask "Install $app?$note"; then "$helper" -S --needed "$app" || echo "Skipped $app."; fi
    done
else echo "No AUR helper (yay or paru) found, so Helium, Spotifast, ZapFast and VS Code are up to you."; fi

say "4 of 6  App icons"
theme=$data/rice/MacOS-Like
if [ "$(git -C "$theme" rev-parse HEAD 2>/dev/null || true)" != "$icons_commit" ]; then
    mkdir -p "$theme"
    [ -d "$theme/.git" ] || git -C "$theme" init -q
    git -C "$theme" remote add origin https://github.com/Scrimas/MacOS-Like.git 2>/dev/null || true
    git -C "$theme" sparse-checkout set prebuilt/Dark vendor/MacTahoe/apps/scalable vendor/MacTahoe/places/scalable vendor/MacTahoe/mimes/scalable
    if git -C "$theme" fetch -q --depth 1 --filter=blob:none origin "$icons_commit" && git -C "$theme" checkout -q FETCH_HEAD; then echo "Done."
    else echo "Could not download the icons. Apps will keep their own; run this again later to retry."; fi
else echo "Already here."; fi
# The same theme for folders and files in other apps
if [ -d "$theme/vendor/MacTahoe" ] && [ ! -e "$data/icons/MacTahoe" ]; then mkdir -p "$data/icons"; ln -s "$theme/vendor/MacTahoe" "$data/icons/MacTahoe"; fi

say "5 of 6  The desktop"
mkdir -p "$config/quickshell" "$config/rice" "$state/rice" "$HOME/Pictures/Wallpapers" "$HOME/Pictures/Screenshots" "$HOME/Videos" "$HOME/Documents"
chmod +x "$repo"/bin/*
ln -sfn "$repo/shell" "$link"
DCONF_PROFILE="$repo/theme/dconf-profile" "$repo/bin/rice-theme" || echo "Colors will be set on first start."
# Nautilus brings a file indexer that slows down small laptops
systemctl --user mask localsearch-3.service localsearch-control-3.service >/dev/null 2>&1 || true

# The terminal takes its colors from the wallpaper, however it's opened
if [ ! -e "$config/alacritty/alacritty.toml" ]; then
    mkdir -p "$config/alacritty"
    printf '[general]\nimport = ["%s/rice/alacritty.toml"]\n' "$state" > "$config/alacritty/alacritty.toml"
elif ! grep -q rice/alacritty.toml "$config/alacritty/alacritty.toml"; then
    echo "You have your own $config/alacritty/alacritty.toml; add this line under [general] for the rice colors: import = [\"$state/rice/alacritty.toml\"]"
fi

sudo systemctl enable --now bluetooth.service || echo "Bluetooth could not be turned on."
# A keyring for apps that save logins (ZapFast, the browser)
systemctl --user enable gnome-keyring-daemon.socket >/dev/null 2>&1 || true

say "6 of 6  The login and boot screens"
sudo tee /usr/share/wayland-sessions/rice.desktop >/dev/null <<EOF
[Desktop Entry]
Name=Rice
Comment=The custom desktop
Exec="$repo/bin/rice-session"
Type=Application
DesktopNames=Hyprland
EOF
# Our own login screen, if nothing else shows one (a fresh Arch) or you'd like to switch to it
dm=$(systemctl show -p Id --value display-manager.service 2>/dev/null || true)
[ "$dm" = display-manager.service ] && dm=""
# Omarchy and others may log you in straight from the text console instead; ask then too
[ -z "$dm" ] && [ -d /etc/systemd/system/getty@tty1.service.d ] && dm="automatic login"
if [ -z "$dm" ] || [ "$dm" = greetd.service ] || ask "You log in through ${dm%.service} now. Switch to this desktop's own login screen?"; then
    sudo pacman -S --needed --noconfirm greetd cage
    greeter=/var/lib/rice-greeter
    # Yours to write, so the wallpaper there follows yours; the greeter can only read it
    sudo install -d -m 755 -o "$(id -un)" -g "$(id -gn)" "$greeter"
    cp "$repo/greeter/shell.qml" "$greeter/shell.qml"
    name=$(getent passwd "$(id -un)" | cut -d: -f5 | cut -d, -f1)
    python3 -c 'import json,sys; print(json.dumps({"user": sys.argv[1], "name": sys.argv[2], "session": sys.argv[3]}))' "$(id -un)" "$name" "$repo/bin/rice-session" > "$greeter/greeter.json"
    "$repo/bin/rice-theme" >/dev/null 2>&1 || true
    # Wipes the text screen and keeps every message off it, so there's no wall of text between sessions
    # Switching keyboard language on the login screen leaves the next one in $t/next: open it again with that one
    cat > "$greeter/start" <<'EOF'
#!/bin/sh
printf '\033c\033[?25l'
t=/tmp/rice-greeter
export XDG_CACHE_HOME=$t XDG_STATE_HOME=$t
mkdir -p "$t"; rm -f "$t/layout" "$t/next"
while :; do
    XKB_DEFAULT_LAYOUT=$(cat "$t/layout" 2>/dev/null || cut -d, -f1 /var/lib/rice-greeter/layouts 2>/dev/null || echo us) cage -s -d -- qs -p /var/lib/rice-greeter > /dev/null 2>&1
    [ -s "$t/next" ] && mv -f "$t/next" "$t/layout" || break
done
EOF
    chmod 755 "$greeter/start"
    # Kernel messages stay off the screen too
    echo "kernel.printk = 3 3 3 3" | sudo tee /etc/sysctl.d/20-quiet-console.conf >/dev/null
    sudo sysctl -q -p /etc/sysctl.d/20-quiet-console.conf || true
    sudo tee /etc/greetd/config.toml >/dev/null <<EOF
# Written by the rice installer
[terminal]
vt = 1

[default_session]
command = "$greeter/start"
user = "greeter"
EOF
    [[ $dm == *.service && $dm != greetd.service ]] && sudo systemctl disable "$dm"
    sudo systemctl enable greetd.service
    # Your login password also unlocks the keyring, so apps never ask for it
    if ! grep -q pam_gnome_keyring /etc/pam.d/greetd; then
        sudo sed -i '/^auth.*include/a auth       optional     pam_gnome_keyring.so' /etc/pam.d/greetd
        echo 'session    optional     pam_gnome_keyring.so auto_start' | sudo tee -a /etc/pam.d/greetd >/dev/null
    fi
    [ "$dm" = "automatic login" ] && echo "Your automatic login on the text console is still set up; remove /etc/systemd/system/getty@tty1.service.d to use this login screen."
    login=ours
fi

# The boot screen: the same colors, three dots while it starts, and the disk password in the login screen's pill.
# Drawn now in today's colors; run this again to redraw it after changing them.
was=$(plymouth-set-default-theme 2>/dev/null || true)
if [ "$was" = rice ] || ask "Use this desktop's boot screen too? It replaces ${was:-the text} you see while the computer starts."; then
    sudo pacman -S --needed --noconfirm plymouth
    boot=$(mktemp -d)
    if "$repo/bin/rice-theme" --boot "$boot"; then
        sudo install -d /usr/share/plymouth/themes/rice
        sudo install -m 644 "$boot"/* /usr/share/plymouth/themes/rice/
        ready=yes
        # plymouth goes into the startup image, after udev (or systemd) and before the disk password
        if ! grep -qsw plymouth /etc/mkinitcpio.conf /etc/mkinitcpio.conf.d/*.conf; then
            if grep -qs '^HOOKS' /etc/mkinitcpio.conf.d/*.conf || ! grep -qE '^HOOKS=.*\b(udev|systemd)\b' /etc/mkinitcpio.conf; then
                echo "Add plymouth to HOOKS in your mkinitcpio config, then run: sudo plymouth-set-default-theme -R rice"; ready=""
            else sudo sed -i -E '/^HOOKS=/ s/\b(udev|systemd)\b/& plymouth/' /etc/mkinitcpio.conf; fi
        fi
        # It only shows when the kernel is started with "splash"
        if ! grep -qw splash /proc/cmdline; then
            esp=$(sudo bootctl -p 2>/dev/null || true)
            if [ -n "$esp" ] && sudo test -d "$esp/loader/entries"; then
                sudo find "$esp/loader/entries" -name '*.conf' -exec sed -i -E '/^options/ { / splash( |$)/! s/$/ splash/; / quiet( |$)/! s/$/ quiet/ }' {} +
            elif [ -f /etc/default/grub ]; then
                sudo sed -i -E '/^GRUB_CMDLINE_LINUX_DEFAULT="/ { /splash/! s/"$/ splash"/; /quiet/! s/"$/ quiet"/ }' /etc/default/grub && grub=yes
            elif [ -f /etc/kernel/cmdline ]; then
                sudo sed -i -E '1 { /splash/! s/$/ splash/; /quiet/! s/$/ quiet/ }' /etc/kernel/cmdline
            else echo "Add \"quiet splash\" to your kernel options to see the boot screen."; fi
        fi
        if [ -n "$ready" ]; then
            echo "Rebuilding the startup image, this takes a minute..."
            sudo plymouth-set-default-theme -R rice || echo "Could not rebuild it; run: sudo plymouth-set-default-theme -R rice"
            [ -n "${grub:-}" ] && sudo grub-mkconfig -o /boot/grub/grub.cfg >/dev/null
        fi
        # The boot screen stays up until the login screen takes over, with no text in between
        if [ "${login:-}" = ours ]; then
            sudo install -d /etc/systemd/system/greetd.service.d
            printf '[Unit]\nConflicts=plymouth-quit.service\nAfter=plymouth-quit.service\n\n[Service]\nExecStartPre=-/usr/bin/plymouth quit --retain-splash\n' | sudo tee /etc/systemd/system/greetd.service.d/rice-boot.conf >/dev/null
            sudo systemctl daemon-reload
        fi
    else echo "Could not draw the boot screen; it stays as it was."; fi
    rm -rf -- "$boot"
fi

say "Done!"
cat <<EOF
$( [ "${login:-}" = ours ] && echo "Restart, then log in with your password." || echo 'Log out, pick "Rice" on the login screen, and log in.')
If you go straight back into your old desktop, switch to a text console with
Ctrl+Alt+F3 (on a Chromebook: Ctrl+Alt+Refresh), log in, and run:

    $repo/bin/rice-session

Super+Space to search. Hold Super (the Search key) for the dock. Super+A opens the panels.
To leave: Super+P, then Log out. If anything is stuck: Ctrl+Alt+Backspace.
EOF
