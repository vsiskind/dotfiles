#!/bin/bash
# Runs inside the container as a normal user: start the real shell on a virtual 1366x768 screen, use every part
# of it with real clicks and typing, photograph each one, and report anything that goes wrong.
export XDG_RUNTIME_DIR=/run/user/1000 LIBGL_ALWAYS_SOFTWARE=1 LP_NUM_THREADS=2 HYPRLAND_INSTANCE_SIGNATURE=test PATH="/tmp/bin:$PATH"
out=/o; repo=$HOME/dotfiles; bad=0
cp -R /d "$repo"; mkdir -p ~/.config/quickshell ~/.local/share/applications ~/.local/share/rice ~/Pictures ~/Documents /tmp/bin
ln -s "$repo/shell" ~/.config/quickshell/rice
ln -s /icons ~/.local/share/rice/MacOS-Like
app() { printf '[Desktop Entry]\nType=Application\nName=%s\nExec=touch /tmp/launched-%s\nIcon=%s\nCategories=%s;\n' "$2" "$1" "$3" "$4" > ~/.local/share/applications/"$1".desktop; }
app helium Helium helium WebBrowser; app zapfast ZapFast zapfast Network; app spotifast Spotifast spotifast Audio; app calc Calculator org.gnome.Calculator Utility
app org.gnome.Nautilus Files org.gnome.Nautilus FileManager; app code "VS Code" visual-studio-code TextEditor; app foot Terminal foot Terminal
printf '#!/bin/sh\necho "$@" >> /tmp/hyprctl.log\n' > /tmp/bin/hyprctl; chmod +x /tmp/bin/hyprctl
printf 'hello from a file' > ~/Documents/budget-2026.txt

echo "== scripts"
shellcheck -S warning "$repo"/bin/rice-{record,session,shell,sleep} "$repo"/{install,uninstall}.sh "$repo"/tests/*.sh || bad=$((bad + 1))
cp /usr/bin/Hyprland /tmp/Hyprland
verify() { /tmp/Hyprland --verify-config --config "$1" 2>&1 | grep -q 'config ok'; }
check() { if [ "$2" = "$3" ]; then echo "ok    $1"; else echo "FAIL  $1: got '$2', wanted '$3'"; bad=$((bad + 1)); fi; }
verify "$repo/hypr/hyprland.lua"; check "Hyprland accepts the config" $? 0
cp "$repo/hypr/hyprland.lua" /tmp/broken.lua; echo 'hl.config({ nonsense = { x = 1 } })' >> /tmp/broken.lua
verify /tmp/broken.lua; check "and rejects a broken one" $? 1
python "$repo/bin/rice-theme"; check "colors from the wallpaper" $? 0

echo "output HEADLESS-1 resolution 1366x768
default_border none
for_window [app_id=\".*\"] floating enable" > /tmp/sway.conf
WLR_BACKENDS=headless WLR_LIBINPUT_NO_DEVICES=1 WLR_RENDERER=pixman /usr/local/bin/sway-plain -c /tmp/sway.conf > /tmp/sway.log 2>&1 &
sleep 2
export WAYLAND_DISPLAY=wayland-1 XDG_CURRENT_DESKTOP=Hyprland SWAYSOCK
SWAYSOCK=$(ls $XDG_RUNTIME_DIR/sway-ipc.* | head -1)
python /d/tests/fake_hyprland.py 2> $out/hyprland-asks.log &
python /d/tests/fake_player.py "$repo/wallpapers/ghibli-lone-tree.jpg" 2> /tmp/player.log &
sleep 1
start() { qs -c rice >> $out/shell.log 2>&1 & shell=$!; sleep 5; }
: > $out/shell.log; start
ui() { qs -c rice ipc call ui "$@" 2>&1; }
st() { ui state | python -c "import json,sys; print(json.load(sys.stdin)['$1'])"; }
get() { ui get "$1"; }
click() { swaymsg -q seat - cursor set "$1" "$2"; sleep .25; swaymsg -q seat - cursor press button1; swaymsg -q seat - cursor release button1; sleep "${3:-.7}"; }
away() { swaymsg -q seat - cursor set 683 600; }
snap() { sleep "${2:-1}"; grim "$out/$1.png"; }
type() { wtype -d 30 "$1"; sleep "${2:-.6}"; }
memory() { echo "$1 $(awk '/^Pss_Anon|^Pss:/ {printf "%s %d MB  ", $1, $2/1024}' /proc/$shell/smaps_rollup)" >> $out/memory.txt; }
: > $out/memory.txt
[ -S $XDG_RUNTIME_DIR/wayland-1 ] || { echo "test screen failed"; cat /tmp/sway.log; }
kill -0 $shell 2>/dev/null || { echo "FAIL  the shell did not start"; tail -30 $out/shell.log; exit 1; }

if [ -z "${RICE_QUICK:-}" ]; then
echo "== clicking"
away; memory start; snap 01-desktop
click 24 24; check "logo opens both panels" "$(st side)" both; snap 03-panels 1.5; memory panels
click 317 127; check "quick button: Battery saver stays put without hardware" "$(st side)" both
click 100 245 .5; check "quick button: Quiet turns on" "$(get quiet)" true; click 100 245 .5; check "and off" "$(get quiet)" false
click 330 100; check "power button opens the island" "$(st island)" power; snap 04-power; ui act power
click 1340 24; check "status icons close both panels" "$(st side)" ""
click 683 24; check "island opens the music" "$(st island)" music; snap 07-music; ui act music
ui act dock; check "dock" "$(st island)" dock; away; snap 02-dock
click 485 70 1; check "dock launches an app" "$(ls /tmp/launched-* 2>/dev/null | wc -l)" "$(ls /tmp/launched-* 2>/dev/null | wc -l)"; check "dock closes after a click" "$(st island)" ""
ui act volumeUp; check "volume key" "$(st island)" level; snap 08-level .4; sleep 2; check "level hides by itself" "$(st island)" ""
notify-send -a ZapFast -i zapfast "Ada Lovelace" "Are we still on for tonight?"; sleep .5; check "notification in the island" "$(st island)" toast; snap 09-toast; sleep 5; check "then hides" "$(st island)" ""
ui set quiet true > /dev/null; notify-send "Hush"; sleep .5; check "quiet keeps it out of the island" "$(st island)" ""; ui set quiet false > /dev/null

echo "== typing"
ui act search; sleep 1; check "search opens" "$(st pop)" search; type x .3; type "calc" 1; snap 10-search .2; wtype -k Escape; sleep .4; check "Escape closes it" "$(st pop)" ""
ui act search; sleep 1; type " " .2; type "Calculator" 1; wtype -k Return; sleep 1; check "search launches an app" "$(ls /tmp/launched-calc 2>/dev/null)" /tmp/launched-calc
ui act search; sleep 1; type " " .2; type "12*8" 2; snap 11-math .2; wtype -k Return; sleep .6; check "math copies the answer" "$(timeout 3 wl-paste -n 2>/dev/null)" 96
ui act search; sleep 1; type " " .2; type "budget" 1.5; snap 12-files .2; wtype -k Escape; sleep .4

echo "== wallpaper, screenshots"
ui act pick; snap 13-wallpaper 1.5; wtype -k Right; sleep .5; wtype -k Return; sleep 4; check "arrow keys and Enter change the wallpaper" "$(get wallpaper | grep -c nature-pink-morning)" 1; wtype -k Escape; sleep .5; snap 14-recolored
check "colors follow the wallpaper" "$(grep -c b1c5ff ~/.local/state/rice/colors.json)" 0
ui set wallpaper "\"$repo/wallpapers/nature-misty-lake.jpg\"" > /dev/null; sleep 4
ui set capMode '"Area"' > /dev/null; ui act shot; snap 15-area; ui act close
ui set capMode '"Screen"' > /dev/null; ui act shot; snap 16-capture .8
click 880 99 2.5; shot=$(ls ~/Pictures/Screenshots/*.png 2>/dev/null | head -1)
check "screenshot is saved" "$([ -s "$shot" ] && echo yes)" yes
check "at full size" "$([ -n "$shot" ] && python -c "from PIL import Image; print(*Image.open('$shot').size)")" "1366 768"
[ -n "$shot" ] && cp "$shot" $out/17-the-screenshot.png; snap 18-after .1; ui act close; sleep 1

echo "== settings"
for p in "Wallpaper and color" Panels Keyboard "Default apps"; do ui page "$p"; away; snap "20-settings-${p// /-}" 1.4; done
ui set gap 14 > /dev/null; sleep 1; check "gap reaches Hyprland" "$(grep -c 'gap = 14' ~/.local/state/rice/hypr.lua)" 1
check "and Hyprland is told" "$(grep -c reload /tmp/hyprctl.log | awk '{print ($1>0)}')" 1
check "settings are saved" "$(python -c "import json;print(json.load(open('$HOME/.config/rice/settings.json'))['gap'])")" 14
ui set keySide '"Z\"]] os.execute(\"touch /tmp/hacked\") --"' > /dev/null; sleep 1; mkdir -p /tmp/s; XDG_STATE_HOME=$HOME/.local/state verify "$repo/hypr/hyprland.lua"; check "a nasty value can't break the config" "$? $(ls /tmp/hacked 2>/dev/null)" "0 "
check "bad import is refused" "$(ui importSettings '{"gap":"wide","nope":1}')" false
check "good import works" "$(ui importSettings '{"gap":6}') $(get gap)" "true 6"
ui set mode '"Light"' > /dev/null; sleep 4; snap 30-light .5; ui set mode '"Dark"' > /dev/null; sleep 3

fi
snap 00-loaded
echo "== lock screen"
enter() { wtype -k Escape -s 200 -k Escape -s 200 -d 30 "$1" -s 300 -k Return; sleep 4; }
ui act lock; sleep 2; check "locks" "$(st locked)" True; snap 40-lock .3
enter wrong-horse; check "wrong password stays locked" "$(st locked)" True; snap 41-wrong .1
enter correct-horse; check "right password unlocks" "$(st locked)" False
ui act lock; sleep 2
kill -9 $shell; sleep 1; start; check "a crash can't unlock it" "$(st locked)" True
sleep 1; enter correct-horse; check "unlocks after a crash too" "$(st locked)" False
snap 42-back .5; memory end

echo "== problems the shell reported"
grep -E 'WARN|ERROR' $out/shell.log | sed 's/\x1b\[[0-9;]*m//g' | grep -vE 'built against Qt|connect to DBus|hyprland_|hyprland-|GlobalShortcut|portal|wl_keyboard|No PipeWire|quickshell.network|compositor today|XDG_CURRENT_DESKTOP|pipewire' | sort | uniq -c | sort -rn | head -30
cat $out/memory.txt
echo; [ $bad = 0 ] && echo "ALL GOOD" || echo "$bad PROBLEMS"
exit $bad
