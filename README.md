# Copperbreak Pool

Copperbreak Pool is a portrait, offline Android billiards game built with Flutter. Free Play gives you a 15-ball rack. Shot Challenges gives you six original layouts with individual shot limits. Aim directly on the felt, adjust the angle with the rotation controls, select power, and shoot. Both modes use arcade clear-the-table rules.

## Run on Android

Install Flutter 3.47.7 (Dart 3.13.5) with Android Studio, Android SDK Platform 36 and JDK 17. Connect an Android phone with USB debugging enabled or start an emulator. From the extracted project folder, run:

```powershell
flutter doctor
flutter pub get
flutter run
```

For an installable test APK:

```powershell
flutter build apk --debug
```

The output is `build/app/outputs/flutter-apk/app-debug.apk`. Initial SDK and Gradle downloads may need internet. The Android project uses Gradle 9.3.1 and Android Gradle Plugin 9.1.0, matching the Flutter 3.47.7 template. Installed gameplay uses no network connection. The production manifest does not request internet access. Debug and profile manifests retain Flutter's development networking.

## Publishing details

- Android application ID is `com.copperbreakgame.copperbreak`. An existing listing requires its registered application ID and signing key.
- The build retains Flutter’s default debug signing for local testing. Configure a release upload key before generating a Play Store bundle.
- The logo, 1024 × 1024 master icon and 512 × 512 store icon are in `assets/branding`. Android launcher icons are already installed for all five densities.
- The main menu includes Terms and Conditions, Privacy Policy and Contact Us. Confirm the support mailbox in `lib/main.dart` before publishing. The app includes an in-app privacy policy. Host a public copy if you need a store listing URL.
