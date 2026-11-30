// loads chrome/userChrome.css from this profile
user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);
// the theme is light so keep thunderbird light even if the system asks for dark
user_pref("ui.systemUsesDarkTheme", 0);
// stop asking to be the default mail app every launch
user_pref("mail.shell.checkDefaultClient", false);
// open and save dialogs go through the portal which hands them to superfile
user_pref("widget.use-xdg-desktop-portal.file-picker", 1);
