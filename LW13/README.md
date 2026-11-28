# LW13 — Narxoz Geotagged Photo Diary

Laboratory Work 13, Cross-Platform Mobile Application Development (Flutter & Dart).
Narxoz University, School of Digital Technologies.

The app takes a photo (camera or gallery), gets the current GPS position
and saves both in a diary list with a caption.

## Features

- Take a photo with the camera or pick one from the gallery (`image_picker`),
  compressed with `imageQuality: 80` and `maxWidth: 1080`.
- Photo preview with rounded corners (`Image.file`), camera icon if no photo.
- Latitude, longitude, altitude, accuracy and timestamp (`geolocator`).
- Loading spinner while the GPS position is being received.
- GPS is fetched automatically after a photo from the camera, or by the
  "Fetch Current GPS Location" button.
- Caption field and "Save Entry to Diary" button.
- Scrollable diary list: thumbnail, caption, coordinates and time.

## Permissions

Android (`android/app/src/main/AndroidManifest.xml`):

- `CAMERA`
- `ACCESS_FINE_LOCATION`
- `ACCESS_COARSE_LOCATION`
- `READ_MEDIA_IMAGES`

iOS (`ios/Runner/Info.plist`):

- `NSCameraUsageDescription`
- `NSPhotoLibraryUsageDescription`
- `NSLocationWhenInUseUsageDescription`

Permission handling in the code:

- GPS off: a dialog opens the location settings (`Geolocator.openLocationSettings()`).
- Permission denied: a SnackBar message, the app does not crash.
- Permission denied forever: a dialog opens the app settings (`Geolocator.openAppSettings()`).
- Camera or gallery error (for example, no camera in the simulator): a SnackBar message.

## Project structure

    lib/
      main.dart
      models/diary_entry.dart
      screens/diary_screen.dart
      widgets/diary_card.dart
    test/widget_test.dart

## Run

    cd LW13
    flutter pub get
    flutter run

Tests:

    flutter test

Notes:

- The iOS simulator has no camera. Use the gallery there, or a real device.
- Simulator location: Features > Location in the iOS Simulator.
- The diary is stored in memory and is cleared when the app is closed.

## Defense notes

- **Why NSCameraUsageDescription is mandatory on iOS**: iOS shows this text in the
  permission dialog and explains to the user why the app needs the camera. If the key
  is missing in Info.plist, the app is terminated by the system when it tries to open
  the camera, and the App Store rejects such an app.
- **What happens after "Don't ask again" on Android**: the system does not show the
  permission dialog anymore, and `requestPermission()` returns the result immediately.
  With `geolocator` it is `LocationPermission.deniedForever`. The only way is to send
  the user to the app settings (`Geolocator.openAppSettings()`) so they can allow it
  manually. The app must not crash, it shows an explanation instead.

## Author

Nurdaulet Orazgeldy
