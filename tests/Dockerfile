# Arch Linux with the same packages as the real desktop, plus a virtual screen (sway) for screenshots.
FROM archlinux:latest
RUN pacman -Syu --noconfirm --needed quickshell hyprland matugen foot grim wf-recorder wl-clipboard cliphist \
    librsvg python-pillow inter-font ttf-jetbrains-mono libqalculate brightnessctl playerctl python-gobject python-dbusmock pipewire wireplumber \
    upower libnotify fd git sudo qt6-svg qt6-imageformats qt6-wayland glib2 sway mesa wtype dbus shellcheck procps-ng && pacman -Scc --noconfirm
RUN git clone -q --depth 1 --filter=blob:none --sparse https://github.com/Scrimas/MacOS-Like.git /icons && cd /icons && git sparse-checkout set prebuilt/Dark vendor/MacTahoe/apps/scalable vendor/MacTahoe/places/scalable vendor/MacTahoe/mimes/scalable
# "sway" without its special privilege, which containers refuse
RUN cp /usr/bin/sway /usr/local/bin/sway-plain
RUN useradd -m rice && echo rice:correct-horse | chpasswd && mkdir -p /run/user/1000 && chown rice /run/user/1000 && chmod 700 /run/user/1000
