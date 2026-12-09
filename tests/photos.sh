#!/bin/bash
# Take the README's pictures of the real desktop:  tests/photos.sh   (needs Docker; pictures land in tests/out)
if [ -z "${RICE_INSIDE:-}" ]; then
    cd "$(dirname "$0")/.." || exit 1
    here=$(pwd -W 2>/dev/null || pwd); mkdir -p tests/out
    docker build -q -t rice-test tests > /dev/null || exit 1
    MSYS_NO_PATHCONV=1 exec docker run --rm -u root -e RICE_INSIDE=1 -v "$here:/d:ro" -v "$here/tests/out:/o" rice-test su rice -s /bin/bash -c "dbus-run-session -- bash /d/tests/photos.sh"
fi
export XDG_RUNTIME_DIR=/run/user/1000 LIBGL_ALWAYS_SOFTWARE=1 LP_NUM_THREADS=4 HYPRLAND_INSTANCE_SIGNATURE=test PATH="/tmp/bin:$PATH" TZ=UTC
repo=$HOME/dotfiles; cp -R /d "$repo"
mkdir -p ~/.config/quickshell ~/.local/share/applications ~/.local/share/rice /tmp/bin
ln -s "$repo/shell" ~/.config/quickshell/rice; ln -s /icons ~/.local/share/rice/MacOS-Like
app() { printf '[Desktop Entry]\nType=Application\nName=%s\nExec=true\nIcon=%s\nCategories=Utility;\n' "$2" "$3" > ~/.local/share/applications/"$1".desktop; }
app helium Helium helium; app zapfast ZapFast zapfast; app spotifast Spotifast spotifast; app org.gnome.Calculator Calculator org.gnome.Calculator
app org.gnome.Nautilus Files org.gnome.Nautilus; app code "VS Code" visual-studio-code; app foot Terminal foot; app org.gnome.TextEditor "Text Editor" org.gnome.TextEditor
printf '#!/bin/sh\n' > /tmp/bin/hyprctl; chmod +x /tmp/bin/hyprctl

# A pretend laptop: battery, Wi-Fi and Bluetooth
eval "$(dbus-daemon --session --fork --print-address=1 | sed 's/^/DBUS_SYSTEM_BUS_ADDRESS="/;s/$/"/')"; export DBUS_SYSTEM_BUS_ADDRESS
mock() { gdbus call --address "$DBUS_SYSTEM_BUS_ADDRESS" "$@" > /dev/null 2>> /tmp/mock.log; }
python -m dbusmock --system --template upower > /tmp/up.log 2>&1 &
python -m dbusmock --system --template networkmanager > /tmp/nm.log 2>&1 &
sleep 2
up=(--dest org.freedesktop.UPower --object-path /org/freedesktop/UPower)
mock "${up[@]}" --method org.freedesktop.DBus.Mock.AddDischargingBattery b0 "Battery" 79.0 18000
mock "${up[@]}" --method org.freedesktop.DBus.Mock.SetupDisplayDevice 2 2 79.0 40.0 50.0 8.0 18000 0 true battery-full-symbolic 1
mock "${up[@]}" --method org.freedesktop.DBus.Properties.Set org.freedesktop.UPower OnBattery "<true>"
nm=(--dest org.freedesktop.NetworkManager --object-path /org/freedesktop/NetworkManager)
mock "${nm[@]}" --method org.freedesktop.NetworkManager.Mock.AddWiFiDevice w0 wlan0 100
mock --dest org.freedesktop.NetworkManager --object-path /org/freedesktop/NetworkManager --method org.freedesktop.DBus.Mock.AddAccessPoint /org/freedesktop/NetworkManager/Devices/w0 a1 Home 00:11:22:33:44:55 2 2425 5400 88 256

python "$repo/bin/rice-theme"
echo "output HEADLESS-1 resolution 1366x768
default_border none
for_window [app_id=\".*\"] floating enable, resize set 980 660, move position 193 72" > /tmp/sway.conf
WLR_BACKENDS=headless WLR_LIBINPUT_NO_DEVICES=1 WLR_RENDERER=pixman /usr/local/bin/sway-plain -c /tmp/sway.conf > /tmp/sway.log 2>&1 &
sleep 2
export WAYLAND_DISPLAY=wayland-1 XDG_CURRENT_DESKTOP=Hyprland SWAYSOCK
SWAYSOCK=$(ls $XDG_RUNTIME_DIR/sway-ipc.* | head -1)
pipewire > /dev/null 2>&1 & sleep 1; wireplumber > /dev/null 2>&1 & sleep 2
pw-cli create-node adapter '{ factory.name=support.null-audio-sink node.name=speakers node.description=Speakers media.class=Audio/Sink object.linger=true audio.position=[FL FR] }' > /dev/null 2>&1
python /d/tests/fake_hyprland.py 2> /dev/null &
python /d/tests/fake_player.py "$repo/wallpapers/ghibli-lone-tree.jpg" 2> /dev/null &
sleep 1
qs -c rice > /o/photos.log 2>&1 & shell=$!
sleep 7
ui() { qs -c rice ipc call ui "$@" > /dev/null 2>&1; }
snap() { sleep "${2:-1.4}"; grim "/o/$1.png"; }
kill -0 $shell || { echo "FAIL  the shell did not start"; tail -20 /o/photos.log; exit 1; }
echo "ok    it loads"
ui set showWifi false; ui set islandClick '"Music"'

notify-send -a ZapFast -i zapfast "Grace Hopper" "Literally. Taped it into the logbook."; notify-send -a Files -i org.gnome.Nautilus "Download finished" "Resume.pdf"; sleep 7
ui act side; snap p-panels 2
# Closing: photograph as fast as possible and make sure nothing blinks back
ui act side; for i in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18; do grim -t ppm -g "8,60 330x600" /tmp/f$i.ppm; done
python - <<'E'
from PIL import Image
# how much of the left panel is still showing in each frame
n = [round(sum(1 for p in Image.open(f"/tmp/f{i}.ppm").resize((33, 60)).getdata() if max(p[:3]) < 60) / 1980, 2) for i in range(1, 19)]
print("ok   " if all(b <= a + .02 for a, b in zip(n, n[1:])) and n[-1] == n[-4] else "FAIL ", "panel only ever shrinks while closing:", n)
E
ui act dock; snap p-dock; ui act dockEnd
ui act music; snap p-music; ui act music
ui act power; snap p-power; ui act power
ui act pick; snap p-wallpapers 2; ui act pick; sleep 1; ui act pick; snap p-wallpapers2 1; ui state; ui act pick
mkdir -p ~/Documents/"Team notes" ~/Pictures; : > ~/Documents/"Taxes 2026.pdf"; : > ~/Pictures/"tea garden.jpg"
ui act search; sleep 1; wtype -k Escape; sleep .3; ui act search; sleep .6; [ "$(qs -c rice ipc call ui state | grep -c '"search"')" = 1 ] || ui act search; sleep .8; wtype -k Shift_L -s 100 "te"; snap p-search; ui act close; sleep .5
ui set capMode '"Area"'; ui act shot; snap p-capture; ui act close
for w in nature-misty-lake ghibli-lone-tree nature-snowy-peaks nature-pink-morning; do ui set wallpaper "\"$repo/wallpapers/$w.jpg\""; sleep 7; ui act side; ui act dock; snap "p-theme-$w" 2; ui act dockEnd; ui act side; sleep 1; done
ui set wallpaper "\"$repo/wallpapers/nature-misty-lake.jpg\""; sleep 6;
qs -c rice ipc call ui set binds ' ["CTRL + ALT + code:28|Ctrl + Alt + T|run|foot -e sh -c \"echo hi\" ]] -- end", "code:71|F5|app|helium", "ALT + code:40|Alt + D|do|side"]'; sleep 2
cp /usr/bin/Hyprland /tmp/Hyprland; /tmp/Hyprland --verify-config --config "$repo/hypr/hyprland.lua" 2>&1 | grep -q 'config ok' && echo "ok    Hyprland accepts custom shortcuts" || echo "FAIL  custom shortcuts"
grep -q 'binds = {{ keys' ~/.local/state/rice/hypr.lua || echo 'FAIL  shortcuts were not saved'; grep -o 'binds = .*' ~/.local/state/rice/hypr.lua | cut -c1-230
qs -c rice ipc call ui set gestures ' ["3 left|do|slide", "3 right|do|slide", "3 up|do|dockOpen", "4 down|run|foot -e \"x\"", "4 pinchin|do|win:tabnext", "4 pinchout|do|search", "4 left|do|nextSong", "4 right|app|helium", "4 up|do|side"]'; sleep 2
grep -oE '(gestures|scroll) = .*' ~/.local/state/rice/hypr.lua; /tmp/Hyprland --verify-config --config "$repo/hypr/hyprland.lua" 2>&1 | tail -3
ui page Trackpad; snap p-trackpad 2
printf "#!/bin/sh
echo \"firefox 140.0-1 -> 141.0-1\"
echo \"mesa 1:25.1-1 -> 1:25.2-1\"
" > /tmp/bin/checkupdates; chmod +x /tmp/bin/checkupdates
ui page Software; snap p-software 3
ui page Keyboard; snap p-keyboard 2; ui page Bluetooth; snap p-bluetooth 2
python -c "import json;d=json.load(open('/home/rice/.local/state/rice/colors.json'));print('accent before',d['a'],d['choices'])"; ui set accentPick 1; sleep 6; python -c "import json;print('accent after',json.load(open('/home/rice/.local/state/rice/colors.json'))['a'])"; ui set accentPick 0; sleep 4
cat > ~/.local/share/applications/fakebrowser.desktop <<'B'
[Desktop Entry]
Type=Application
Name=Fake Browser
Exec=/tmp/bin/fakebrowser %U
Categories=Network;WebBrowser;
B
printf '#!/bin/sh
echo "started $*" >> /tmp/browser.log
' > /tmp/bin/fakebrowser; chmod +x /tmp/bin/fakebrowser
sleep 3; ui browser; sleep 1; cat /tmp/browser.log 2>/dev/null || echo "browser did not start"
ui page "Wallpaper and color"; snap p-settings 2; ui act lock; snap p-lock 2
grep -E 'WARN|ERROR' /o/photos.log | sed 's/\x1b\[[0-9;]*m//g' | grep -vE 'built against|hyprland|GlobalShortcut|portal|wl_keyboard|XDG_CURRENT|compositor|DBus|bluez|PowerProfiles' | sort | uniq -c | head -12
