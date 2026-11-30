//@ pragma IconTheme Adwaita
import Quickshell
import qs.bar
import qs.calc
import qs.launcher
import qs.notifs
import qs.osd
import qs.panel
import qs.widgets
import qs.power
import qs.screensaver

// entry point, qs loads this from ~/.config/quickshell and hot reloads on save
ShellRoot {
    Wallpaper {}
    Bar {}
    Launcher {}
    PowerMenu {}
    PowerModes {}
    NotificationPopups {}
    VolumeOsd {}
    ControlPanel {}
    Desktop {}
    ScreenSaver {}
    Calculator {}
}
