#!/bin/bash
# Take the desktop away again. Keeps the programs and your settings; say --all to remove the settings too.
set -euo pipefail
repo=$(dirname "$(readlink -f "$0")")
config=${XDG_CONFIG_HOME:-$HOME/.config} data=${XDG_DATA_HOME:-$HOME/.local/share} state=${XDG_STATE_HOME:-$HOME/.local/state} cache=${XDG_CACHE_HOME:-$HOME/.cache}

link=$config/quickshell/rice
[ -L "$link" ] && [ "$(readlink -f "$link")" = "$(readlink -f "$repo/shell")" ] && rm -- "$link"
[ -e /usr/share/wayland-sessions/rice.desktop ] && sudo rm -- /usr/share/wayland-sessions/rice.desktop
[ -L "$data/icons/MacTahoe" ] && rm -- "$data/icons/MacTahoe"
for v in gtk-3.0 gtk-4.0; do
    css=$config/$v/gtk.css
    if [ -f "$css" ] && grep -q 'Written by rice-theme' "$css"; then rm -- "$css"; fi
    if [ -f "$css.before-rice" ]; then mv -- "$css.before-rice" "$css"; fi
done
systemctl --user unmask localsearch-3.service localsearch-control-3.service >/dev/null 2>&1 || true
if [ "${1:-}" = --all ]; then
    : "${config:?}" "${state:?}" "${data:?}" "${cache:?}"
    rm -rf -- "$config/rice" "$state/rice" "$data/rice" "$cache/rice"
    rm -f -- "$config/dconf/rice"
fi
echo "Removed. Your other desktop is as it was. You can delete this folder too: $repo"
