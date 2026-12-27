# System: audio, login, GTK, portals

## SDDM

Display manager — graphical login. **install.sh** enables **`sddm`**.

At login, pick **Hyprland** from the session menu.

**Theme:** [qylock](https://github.com/Darkkal44/qylock) (GPL-3.0) provides both the login and the lock screen, so they match. **`sddm/setup.sh`** downloads it at a pinned version, with only the theme in use. Default theme: **winter**.

```bash
echo field > ~/.config/qylock/theme     # any folder name under themes/ in the qylock repo
bash ~/dotfiles/sddm/setup.sh           # apply to login and lock screen
```

**Your own themes** go in **`~/.config/qylock/themes/<name>/`** (`Main.qml`, `theme.conf`, `metadata.desktop`). Always preview before applying: if a theme does not load, SDDM shows its own plain login and the lock screen switches to hyprlock.

```bash
sddm-greeter-qt6 --test-mode --theme ~/.config/qylock/themes/<name>
```

**Stuck on the lock screen?** **Ctrl+Alt+F3**, log in, **`pkill quickshell`**, then **Ctrl+Alt+F1** (or F2): hyprlock takes over and accepts your password.

## PipeWire

Audio stack: **pipewire**, **wireplumber**, PulseAudio/JACK compatibility.

**install.sh** enables user units: **pipewire**, **pipewire-pulse**, **wireplumber**.

Check: **`pactl info`** (should show PipeWire). Waybar’s pulse module and **pamixer** keybinds use this stack.

## Polkit

**polkit-kde-agent** runs on Hyprland login so GUI apps can ask for root (e.g. some installers).

## GTK / icons

**gsettings** on login sets **Adwaita-dark** + **Papirus-Dark**. Run **`nwg-look`** anytime to tweak GTK/Qt appearance.

## XDG / Wayland portals

**xdg-desktop-portal-hyprland** — screen share, file dialogs for Flatpak/sandboxed apps, etc.

**Qt Wayland** packages help Qt apps on Wayland.

## Intel / AMD video

**install.sh** tries **mesa**, **vulkan-intel**, **intel-media-driver** (soft-fail). Pure AMD: install **vulkan-radeon** etc. (see **arch-install.md**).
