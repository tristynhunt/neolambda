-- wayland and cursor env, nvidia bits go in hosts/<hostname>.lua
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
hl.env("XCURSOR_THEME", "Bibata-Modern-Ice")
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("STEAM_FORCE_DESKTOPUI_SCALING", "1")
-- gtk apps ask the portal for open and save dialogs so they get superfile too
-- electron apps like vs code already use the portal on their own
hl.env("GTK_USE_PORTAL", "1")
hl.env("GDK_DEBUG", "portals")

-- city for the weather widgets, leave it out and it guesses from your ip
-- hl.env("NEO_WEATHER_CITY", "London")
