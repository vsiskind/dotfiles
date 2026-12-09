# Dotfiles

A desktop for a small laptop: Apple's calm, Material's shapes, and colors from your wallpaper.
Built on [Hyprland](https://hypr.land) and [Quickshell](https://quickshell.org), tuned for an Acer Chromebook 311 (2 cores, 4 GB of memory).

![The desktop with both panels open](docs/panels.png)

## Try it

It installs next to your current desktop (including Omarchy) as a second choice on the login screen.

```sh
git clone https://github.com/vsiskind/dotfiles.git ~/dotfiles
~/dotfiles/install.sh
```

Changed your mind? `~/dotfiles/uninstall.sh` puts things back.

## Using it

On a Chromebook, Super is the Search key.

| Keys | What happens |
|---|---|
| Tap Super | Search: apps, files, settings, math, the web |
| Hold Super | Dock |
| Super + A | Both panels |
| Super + S | Screenshot or recording |
| Super + V | Clipboard history |
| Super + M | Music |
| Super + K | Switch keyboard language |
| Super + I | Settings |
| Super + P | Power |
| Super + L | Lock |
| Super + Shift + W | Wallpaper |
| Super + Return | Terminal |
| Super + W or Q | Close window |
| Super + F / T / J | Full screen / float / change split |
| Super + arrows | Move between windows (add Shift to swap them) |
| Super + 1 to 9 | Workspaces (add Shift to move a window there) |
| Ctrl + Alt + Backspace | Emergency exit |

Everything else is in the Settings app. Nothing needs a config file.

## What's inside

| Folder | What it is |
|---|---|
| `shell` | Everything you see: bar, island, panels, search, lock screen, Settings |
| `hypr` | Window manager setup; reads its options from the Settings app |
| `bin` | Small helpers: recoloring, recording, starting the session |
| `wallpapers` | Four to start with; add yours to `Pictures/Wallpapers` |
| `tests` | Runs the real shell in an Arch Linux container and photographs it: `tests/run.sh` |

## Credits

- App icons: [MacOS-Like](https://github.com/Scrimas/MacOS-Like) by Scrimas, from [MacTahoe](https://github.com/vinceliuice/MacTahoe-icon-theme) by vinceliuice (GPL-3.0). Downloaded by the installer, not included here.
- Symbols: [Framework7 Icons](https://framework7.io/icons/) (MIT).
- Twilight lake: "Sapphire Twilight" by Jeff P. Alpine sunset: "Alpenglow on Lake McDonald" by GlacierNPS. Both [CC BY 2.0](https://creativecommons.org/licenses/by/2.0/), cropped, from Wikimedia Commons. Rose dunes and Foggy forest: U.S. National Park Service, public domain.
- Ideas from [Serpantinum](https://github.com/ilyamiro/serpantinum), [thelerp/mac](https://github.com/thelerp/mac), Nucleus and Dynamite. No code was copied.
