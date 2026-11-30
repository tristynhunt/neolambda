// loads chrome/userChrome.css and chrome/userContent.css from this profile
user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);
// open and save dialogs go through the portal which hands them to superfile
user_pref("widget.use-xdg-desktop-portal.file-picker", 1);
