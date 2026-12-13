# Dotfiles

My personal dotfiles managed with [chezmoi](https://www.chezmoi.io/).

## Requirements

The following software is required to fully utilize the configurations provided in this repository:

*   **Mangowm**: The default tiling window manager.
*   **Hyprland**: Alternative tiling window manager.
*   **xdg-desktop-portal-wlr**: `ScreenCast`/`Screenshot` portal backend for wlroots-based compositors such as MangoWM, required for screen sharing (OBS, browsers/Electron apps) on MangoWM.
*   **PipeWire** and **WirePlumber**: audio/video server and session manager (wpctl), base of screen sharing.
*   **xdg-desktop-portal-gtk**: default portal dialog backend (file chooser) on Mango.
*   **Waybar**: Status bar.
*   **jq**: JSON for Waybar modules on Mango and helper scripts.
*   **Grim** and **Slurp**: screen capture and region selection on Mango.
*   **wl-clipboard**: copy screenshots to the clipboard.
*   **wl-clip-persist**: keeps the clipboard after the owning program exits (startup on both compositors).
*   **SwayNC**: Notification daemon.
*   **Rofi**: Application launcher used by both MangoWM and Hyprland (`dot_config/rofi/`).
*   **Awww**: Wallpaper daemon used by both setups (see `wallpapermenu_awww.sh`).
*   **Hypridle**: Idle management daemon.
*   **Swayidle** and **wlopm**: idle handling and monitor power-off on Mango (equivalent to Hypridle on Hyprland).
*   **Polkit-Gnome**: Authentication agent.
*   **Gnome Keyring**: Secrets management.
*   **Wlogout**: Logout menu.
*   **Hyprshot**: Screenshot utility.
*   **Hyprpicker**: Color picker.
*   **Wob**: Wayland Overlay Bar (for volume/brightness indicators).
*   **Wljoywake**: Prevent sleep on controller input.
*   **NM-Applet**: Network Manager system tray applet.
*   **Blueman**: Bluetooth manager.
*   **Udiskie**: removable disk automounting (startup on both compositors).
*   **Brightnessctl**: Screen brightness control.
*   **Playerctl**: Media playback control.
* 	**gsimplecal**: Calendar.
*   **Imagepicker**: Front-end for the wallpaper selector script. (https://github.com/Disklo/imagepicker)
*   **obs-cmd**: Command line tool for controlling OBS Studio.
*   **xdg-terminal-exec**: default terminal for applications (see `xdg-terminals.list`).
*   **Foot**: Terminal emulator.
*   **Fish**: Shell.
*   **Starship**: Cross-shell prompt.
*   **Thunar**: File manager.
*   **Tumbler**: Thumbnail generator for Thunar.
*   **VS Code**: code editor (pinned in rofi, manual theme below).
*   **Micro**: Terminal text editor.
*   **Btop++**: Resource monitor.
*   **Fastfetch**: System information fetcher.
*   **MPV**: Video player

### Fonts
*   **JetBrains Mono Nerd Font**: Can be found in the Arch 'Extra' repo under the package name `ttf-jetbrains-mono-nerd`.

## Automatic installation

To install these dotfiles, ensure you have [chezmoi](https://www.chezmoi.io/) and [the programs listed above in the requirements section](#requirements) installed as well as the listed required font, then run:

```bash
chezmoi init --apply https://github.com/Disklo/dotfiles
```

If you've already cloned this repository:

```bash
chezmoi init --apply --source=$PWD
```

## Manual installation required

Below are the installation instructions for parts of my setup which require manual installation. These instructions assume you are using an Arch-based system with an AUR helper like `yay`.

### Icons & System Themes

**Icons:** [Gruvbox Plus](https://github.com/SylEleuth/gruvbox-plus-icon-pack)
```bash
yay -S gruvbox-plus-icon-theme-git
```
To apply it:
```bash
gsettings set org.gnome.desktop.interface icon-theme 'Gruvbox-Plus-Dark'
```
To set the folder colors, download the folder color changer script on the icon theme repository, then allow its execution with `chmod +x` and run:
```bash
sudo (path to script)/folders-color-chooser.sh --c=pistachio
```

**GTK Theme:** [Gruvbox Material GTK](https://github.com/TheGreatMcPain/gruvbox-material-gtk)
```bash
yay -S gruvbox-material-gtk-theme-git
```
To apply it:
```bash
gsettings set org.gnome.desktop.interface gtk-theme 'Gruvbox-Material-Dark'
```
You may also use nwg-look.

**QT Theme:** [Gruvbox Kvantum](https://github.com/TheSerphh/Gruvbox-Kvantum)
```bash
yay -S kvantum-theme-gruvbox-git
```
Use qt5ct, qt6ct and kvantum manager to apply the theme. As for qt5ct and qt6ct, I highly recommend the use of their respective patched versions:
```bash
yay -S qt5ct-kde qt6ct-kde
```

**Adwaita/Libadwaita Theme:** [Rewaita](https://github.com/SwordPuffin/Rewaita)
```bash
yay -S rewaita
```
Then open it and apply the built-in Gruvbox theme.

**Cursor:** [Capitaine Cursors](https://github.com/sainnhe/capitaine-cursors)
Download "Linux.zip" from the releases page, then extract the contents of the folder "Capitaine Cursors (Gruvbox)" to `/usr/share/icons/capitaine-cursors-gruvbox/`

### Application-specific Theming

**Firefox:** [Custom Firefox Color theme](https://color.firefox.com/?theme=XQAAAAI9AQAAAAAAAABBKYhm849SCia48_6EGccwS-xMDPsA3z21-ZkHMR68RWm6ZSBlkFnylGzRdfX3mZg4q0bP7pWy8JPnGjCixnrKO7fhlXBWUgMqcln92oXnfwX3nE5DPMIlrnlSlubIOp_SINOM4dw1LWs6Xn62CE0Eew7Lm4m5l4PEPRsr9nfZnqDXonWDleEE-4fr17Y6FXScel-8PSOWgkhr0DGEjMqj0NZPmovTNFg0I47_q08AAA)
1. Make sure to have the Firefox Color add-on installed
2. Install this [Firefox Color theme](https://color.firefox.com/?theme=XQAAAAI9AQAAAAAAAABBKYhm849SCia48_6EGccwS-xMDPsA3z21-ZkHMR68RWm6ZSBlkFnylGzRdfX3mZg4q0bP7pWy8JPnGjCixnrKO7fhlXBWUgMqcln92oXnfwX3nE5DPMIlrnlSlubIOp_SINOM4dw1LWs6Xn62CE0Eew7Lm4m5l4PEPRsr9nfZnqDXonWDleEE-4fr17Y6FXScel-8PSOWgkhr0DGEjMqj0NZPmovTNFg0I47_q08AAA)

**VS Code:** [Gruvbox Material](https://marketplace.visualstudio.com/items?itemName=sainnhe.gruvbox-material)
```bash
code --install-extension sainnhe.gruvbox-material
```

**Steam:** [AdwSteamGtk](https://github.com/Foldex/AdwSteamGtk)
```bash
yay -S adwsteamgtk
```
Then open it and apply the built-in Gruvbox theme.

**Spotify:** [Spicetify Text Theme](https://github.com/spicetify/spicetify-themes/tree/master/text)
1. Install [Spicetify CLI](https://github.com/spicetify/spicetify-cli).
2. Install [spicetify-themes](https://github.com/spicetify/spicetify-themes).
3. Apply the "text" theme:
```bash
spicetify config current_theme text
spicetify config color_scheme Gruvbox
spicetify apply
```
Alternatively you could install the theme through the [Spicetify Marketplace](https://github.com/spicetify/marketplace).

**Krita:**
The color scheme is included in this repository at `~/.local/share/krita/color-schemes/gruvboxmaterial.colors`.
1. Open Krita.
2. Go to **Settings** -> **Manage Resources...** -> **Import Resource**.
3. Navigate to `~/.local/share/krita/color-schemes/` and select `gruvboxmaterial.colors`
4. Go to **Settings** -> **Configure Krita...** -> **Color Scheme**.
5. Select **Gruvbox Material Dark** from the list.
6. Click **OK**.

## Credits
- **Waybar CSS base:** https://github.com/timkicker/dotfiles
