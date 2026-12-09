<div align="center">

<img src="docs/banner.webp" alt="dotfiles: a calm desktop for a small laptop" width="100%">

<br><br>

<a href="https://hypr.land"><img src="https://img.shields.io/badge/Hyprland-0.55+-b1c5ff?style=for-the-badge&labelColor=121318" alt="Hyprland 0.55 or newer"></a>
<a href="https://quickshell.org"><img src="https://img.shields.io/badge/Quickshell-QML-b1c5ff?style=for-the-badge&labelColor=121318" alt="Built with Quickshell"></a>
<a href="https://archlinux.org"><img src="https://img.shields.io/badge/Arch-Linux-b1c5ff?style=for-the-badge&labelColor=121318" alt="For Arch Linux"></a>

**Apple's calm, Material's shapes, and whatever colors your wallpaper brings.**
<br>
Made to feel good on an 11-inch Chromebook with two cores and 4 GB of memory.

[Try it](#try-it) · [Shortcuts](#shortcuts) · [Make it yours](#make-it-yours) · [How it stays light](#how-it-stays-light)

</div>

<br>

## Pick a wallpaper, get a desktop

Panels, icons, terminal, folders and apps all recolor themselves. Nothing keeps running afterward.

<img src="docs/themes.webp" alt="The same desktop in four wallpapers: teal circles, a misty lake, a farmhouse in green fields, a dark ribbon" width="100%">

<br>

## Everything lives in the island

<table>
<tr>
<td width="50%"><img src="docs/dock.webp" alt="The dock dropping out of the island"><br><b>Hold Super</b> and the dock drops out.</td>
<td width="50%"><img src="docs/music.webp" alt="Music controls in the island"><br><b>Click it</b> for whatever's playing.</td>
</tr>
<tr>
<td><img src="docs/capture.webp" alt="Screenshot options in the island"><br><b>Screenshots and recordings</b> of the screen, a window or an area.</td>
<td><img src="docs/power.webp" alt="The power menu in the island"><br><b>Power, Wi-Fi, Bluetooth and sound</b> open here too.</td>
</tr>
</table>

<br>

## And the rest

<table>
<tr>
<td width="50%"><img src="docs/panels.webp" alt="Both side panels open"><br><b>Two panels, one shortcut.</b> Settings on the left; notifications, a timer and the calendar on the right.</td>
<td width="50%"><img src="docs/search.webp" alt="Search showing results"><br><b>Search that starts empty.</b> Apps, files, settings, math and the web.</td>
</tr>
<tr>
<td><img src="docs/settings.webp" alt="The Settings app"><br><b>A real Settings app.</b> 21 pages, so you never open a config file.</td>
<td><img src="docs/lock.webp" alt="The lock screen"><br><b>A quiet lock screen.</b> Stays locked even if the shell crashes.</td>
</tr>
</table>

<br>

## Try it

It installs **next to** your current desktop, Omarchy included, as a second choice on the login screen.

```sh
git clone https://github.com/vsiskind/dotfiles.git ~/dotfiles
~/dotfiles/install.sh
```

Then log out and choose **Rice**.

On a fresh Arch install it also sets up the basics: its own login screen (your wallpaper, like the lock screen), yay for the AUR, compressed memory (zram), and on a btrfs disk a snapshot before every update.

<table>
<tr><td><b>Update</b></td><td><code>git -C ~/dotfiles pull</code>, then log out and back in</td></tr>
<tr><td><b>Remove</b></td><td><code>~/dotfiles/uninstall.sh</code></td></tr>
<tr><td><b>Stuck?</b></td><td><kbd>Ctrl</kbd> <kbd>Alt</kbd> <kbd>Backspace</kbd> exits to the login screen</td></tr>
</table>

<br>

## Shortcuts

On a Chromebook, <kbd>Super</kbd> is the Search key.

| | | | |
|---|---|---|---|
| <kbd>Super</kbd> <kbd>Space</kbd> | Search | <kbd>Super</kbd> <kbd>Enter</kbd> | Terminal |
| Hold <kbd>Super</kbd> | Dock | <kbd>Super</kbd> <kbd>W</kbd> | Close window |
| <kbd>Super</kbd> <kbd>A</kbd> | Both panels | <kbd>Super</kbd> <kbd>F</kbd> | Full screen |
| <kbd>Super</kbd> <kbd>S</kbd> | Screenshot | <kbd>Super</kbd> <kbd>T</kbd> | Float window |
| <kbd>Super</kbd> <kbd>V</kbd> | Clipboard history | <kbd>Super</kbd> <kbd>J</kbd> | Change the split |
| <kbd>Super</kbd> <kbd>M</kbd> | Music | <kbd>Super</kbd> <kbd>←↑↓→</kbd> | Move between windows |
| <kbd>Super</kbd> <kbd>K</kbd> | Keyboard language | <kbd>Super</kbd> <kbd>Shift</kbd> <kbd>←↑↓→</kbd> | Swap windows |
| <kbd>Super</kbd> <kbd>I</kbd> | Settings | <kbd>Super</kbd> <kbd>1</kbd>–<kbd>9</kbd> | Go to a workspace |
| <kbd>Super</kbd> <kbd>L</kbd> | Lock | <kbd>Super</kbd> <kbd>Shift</kbd> <kbd>1</kbd>–<kbd>9</kbd> | Send a window there |
| <kbd>Super</kbd> <kbd>Tab</kbd> | Next workspace | <kbd>Alt</kbd> <kbd>Tab</kbd> | Next window |
| <kbd>Super</kbd> <kbd>Shift</kbd> <kbd>F</kbd> | Files | <kbd>Super</kbd> <kbd>-</kbd> <kbd>=</kbd> | Narrower, wider |
| <kbd>Super</kbd> <kbd>Shift</kbd> <kbd>Enter</kbd> | Browser | <kbd>Super</kbd> drag | Move a window |
| <kbd>Super</kbd> <kbd>P</kbd> | Power | <kbd>Super</kbd> <kbd>Shift</kbd> <kbd>W</kbd> | Wallpaper |

They're all listed in **Settings → Keyboard**. To add one, use **Your shortcuts** there: press any keys, then choose an app, an action or a command.

<br>

## Make it yours

- **Wallpapers:** drop pictures into `Pictures/Wallpapers`.
- **Panels:** add, remove, reorder and swap what's in them.
- **Trackpad:** choose what three- and four-finger swipes and pinches do.
- **Top-left icon:** pick a symbol, or use your own letter.
- **Colors:** follow the wallpaper or choose an accent, in dark or light.
- **Updates and apps:** Settings → Software tells you when updates are ready, and finds, installs and removes apps, including the AUR with yay or paru.
- **Moving to another computer?** Settings → Backup saves everything to one file.

<br>

## How it stays light

- **One program** draws the bar, island, panels, search, lock screen, notifications and wallpaper.
- **No blur and no shadows behind windows**, the two effects small graphics chips struggle with most.
- **Nothing polls.** Usage meters only run while a panel is open, and Wi-Fi only scans while you're looking at the list.
- **Colors and icons are made once** when the wallpaper changes, then just read from disk.

<details>
<summary><b>What's in the box</b></summary>
<br>

| Folder | What it is |
|---|---|
| [`shell`](shell) | Everything you see |
| [`hypr`](hypr) | Window manager setup; reads its options from the Settings app |
| [`bin`](bin) | Small helpers: recoloring, recording, starting the session |
| [`wallpapers`](wallpapers) | Nine to start with: geometric, nature and countryside |
| [`tests`](tests) | Runs the real shell in an Arch Linux container: `tests/quick.sh` |

</details>

<br>

## Thanks

App icons are [MacOS-Like](https://github.com/Scrimas/MacOS-Like) by Scrimas, built on [MacTahoe](https://github.com/vinceliuice/MacTahoe-icon-theme) by vinceliuice (GPL-3.0, downloaded by the installer). Symbols are [Framework7 Icons](https://framework7.io/icons/) (MIT). Ideas came from [Serpantinum](https://github.com/ilyamiro/serpantinum), [thelerp/mac](https://github.com/thelerp/mac), Nucleus and Dynamite.

<sub>Wallpapers from <a href="https://unsplash.com/license">Unsplash</a>, by Martin Martz, Pat Hayden, Sebastian Svenson, Ginny Rose Stewart, Meadowz, Kathrine Coonjohn, Victor Lu, Mohammad Ebesh and Nicole Sara. Pictures here were taken in a test container with sample data.</sub>
