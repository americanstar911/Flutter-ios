# LW11 — Offline-First Notes and Settings Vault

Flutter app that keeps its state on the device with shared_preferences.

## Features

- **Dark mode:** the switch is saved under `app_theme_dark_mode`. The value is
  read in `main()` before `runApp()`, so the app starts in the right theme
  without a white flash.
- **Username:** a text field and a Save button. The name is saved under
  `user_display_name` and shown in the header. If nothing is saved, the app
  shows `Guest User`.
- **Notes:** `NoteItem` (id, title, dateText, isCompleted) with `toJson()` and
  `fromJson()`. The whole list is converted with `jsonEncode()` to one string
  and saved under `notes_json_list`. Adding, toggling and deleting a note
  saves the list again.

## Cold restart test

1. Add 2 notes, toggle a note, turn on dark mode, save a username.
2. Stop the app and swipe it away from the app switcher.
3. Open the app again: the theme, the name and the notes are restored.

## Run

    cd LW11
    flutter pub get
    flutter run

## Notes

- shared_preferences stores data as plain text. It is good for settings and
  small data, but passwords and tokens should go to Keychain (iOS) or
  Keystore (Android), for example with flutter_secure_storage.
- Data is deleted when the app is uninstalled.
