# neolambda

A neo-brutalist Hyprland desktop for Arch: cream and ink, 2px borders, hard offset shadows, pastel
accents with lilac as the main one, and Maple Mono everywhere, including its cursive italic.

![The desktop with its widgets: tasks, a pomodoro timer, now playing, a clock, a calendar and the weather](examples/home-desktop.png)

<table>
  <tr>
    <td><img src="examples/quick-menu.png" alt="The control panel"></td>
    <td><img src="examples/app-search.png" alt="The app launcher"></td>
    <td><img src="examples/terminal.png" alt="kitty running fastfetch, next to superfile"></td>
  </tr>
  <tr>
    <td align="center">control panel <code>SUPER ALT SPACE</code></td>
    <td align="center">app launcher <code>SUPER SPACE</code></td>
    <td align="center">kitty with fastfetch, and superfile</td>
  </tr>
</table>

- **Hyprland** (the 0.56+ Lua config) with snappy animations and solid offset shadows
- **Quickshell** for the bar, launcher (apps, clipboard, keybinds, emoji), control panel, notifications,
  volume/brightness OSD, power menu, desktop widgets, a calculator and a screensaver
- **Themes** for kitty, fish + starship, neovim (LazyVim), btop, cava, eza, fastfetch, superfile, zathura,
  imv, GTK, hyprlock, and app themes for Spotify, Discord (Vencord), VS Code, Waterfox,
  Thunderbird and Obsidian
- **`apps`**, a fish command to find, inspect, edit, hide and remove launcher entries (`apps help`)

## Install

On an existing Arch install:

```bash
git clone https://github.com/tristynhunt/neolambda ~/neolambda
bash ~/neolambda/install.sh
```

The script:

- updates the system
- installs the packages in `packages/`, plus graphics drivers and laptop extras for your hardware
- installs yay and the Bibata cursor from the AUR
- links in the bundled Maple Mono build
- moves any of your configs that are in the way to `~/.config-backup/`, then stows everything
- asks before changing your shell or setting up autologin

It's safe to run again.

### By hand

```bash
yay -S --needed stow $(sed 's/#.*//' packages/*.txt)
cd ~/neolambda
stow -t ~ --no-folding bin btop cava eza fastfetch filechooser fish fontconfig fonts gtk hypr imv kitty nvim spicetify starship superfile vencord zathura
stow -t ~ quickshell   # one folder link so hot reload sees your edits
fc-cache -f
```

## App themes

Apps themselves aren't installed. Install one, open it once so it creates its profile, then run:

```bash
neo-apps install   # one time: spicetify for Spotify, Vencord for Discord
neo-apps           # applies every theme it can find
```

## Per-machine settings

`hypr/.config/hypr/host.lua` loads `hosts/<hostname>.lua` if it exists. Monitors, NVIDIA variables,
touchpad settings and per-machine autostart go there. `hosts/example.lua` shows each of these.
`install.sh` writes one for you when there's an NVIDIA card or a laptop screen.

A few environment variables (set with `hl.env` in `envs.lua` or your host file):

| Variable | What it does |
| --- | --- |
| `NEO_WEATHER_CITY` | city for the weather widgets. If unset, it's guessed once from your IP (ipinfo.io) |
| `NEO_WIDGET_SCREEN` | which output the desktop widgets go on (default: the first screen) |
| `NEO_WIDGET_SCALE` | size the desktop widgets by hand instead of fitting them to the screen |

The control panel's app buttons and quick links (`SUPER ALT SPACE`) are plain lists near the bottom of
`quickshell/.config/quickshell/panel/ControlPanel.qml`, marked `── apps ──` and `── quick links ──`. Each
quick link is a label, a Nerd Font icon, a tint from `Theme.qml` and a URL. Edit the list and quickshell
reloads as soon as you save.

For a wallpaper image instead of the gradient, set `wallpaper` in `quickshell/.config/quickshell/Theme.qml`.

## Keybinds

`SUPER K` lists every bind. The main ones:

| Keys | |
| --- | --- |
| `SUPER RETURN` | terminal |
| `SUPER SPACE` | app launcher |
| `SUPER ALT SPACE` | control panel |
| `SUPER ESCAPE` | power menu |
| `SUPER W` | close window |
| `SUPER 1-0` | workspaces |
| `SUPER SHIFT F` | file manager (superfile) |
| `SUPER SHIFT B` | browser |
| `SUPER CTRL V` | clipboard history |
| `SUPER CTRL E` | emoji picker |
| ``SUPER ` `` | screenshot a region (`SHIFT` for a window, `CTRL` for the display) |
| `SUPER CTRL SPACE` | toggle desktop widgets |
| `SUPER SHIFT SPACE` | toggle the bar |

## Notes

- Wi-Fi works with either **iwd** or **NetworkManager**. The bar's network pill reads whichever one is running,
  and `SUPER CTRL W` opens impala for iwd or nmtui for NetworkManager. impala is installed either way.
- If a display manager is enabled, `install.sh` offers to switch it off for tty1 autologin. Hyprland
  then opens straight to hyprlock.
- To use a different font, change `Maple Mono NF` across the configs (`grep -r "Maple Mono NF"`).

## Credits

- The neovim config is based on the [LazyVim starter](https://github.com/LazyVim/starter) (Apache 2.0, see `nvim/.config/nvim/LICENSE`)
- Font: a custom build of [Maple Mono](https://github.com/subframe7536/maple-font) (OFL 1.1), bundled in
  `fonts/` along with the `build-config.json` used to make it

## Inspiration

The look started from [Bruteon](https://github.com/Darkkal44/Bruteon) by Darkkal44. That repo only has
screenshots so far, no configs, so I built this from scratch instead.
