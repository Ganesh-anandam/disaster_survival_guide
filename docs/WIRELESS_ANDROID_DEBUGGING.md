# Wireless Android debugging

Use a trusted Wi-Fi network. Android 11+ supports pairing a physical phone with ADB over Wi-Fi.

## On the phone
1. Open **Settings → About phone** and tap **Build number** seven times if Developer options are not already enabled.
2. Open **Developer options → Wireless debugging** and enable it.
3. Connect the development computer and Android phone to the same trusted Wi-Fi network.
4. Choose **Pair device with pairing code**. The phone displays a **pairing IP/port** and a **one-time pairing code**.

## On the development computer

Install Flutter, Android SDK Platform Tools, and Android Studio. In a terminal:

```bash
flutter doctor
adb pair PHONE_IP:PAIR_PORT
# Type the pairing code only into your local terminal when prompted.
adb devices
flutter devices
flutter pub get
flutter run -d DEVICE_ID
```

If the phone paired but does not show in `adb devices`, use **Wireless debugging → IP address & port** (the debugging connection port is often different from the pairing port):

```bash
adb connect PHONE_IP:DEBUG_PORT
adb devices
flutter run -d DEVICE_ID
```

Within `flutter run`, press `r` for hot reload and `R` for hot restart. When finished, disable Wireless debugging on the phone. Avoid public/untrusted networks and do not share the pairing code or device IP publicly.

## Test with the app
- Test small phones, larger phones, and tablets in portrait and landscape.
- Turn off Wi-Fi **and mobile data**. Verify the already-installed disaster guides, emergency plan, and supplies remain usable; verify nearby place lookup clearly fails rather than showing fabricated safe zones.
- Deny GPS permission and verify the app never invents coordinates.
- Test that phone and SMS buttons **open** a dialer/composer; do not place real emergency calls or send live distress messages as part of testing.
- Check text scaling, touch targets, TalkBack, and battery usage.

## Limitations
ADB wireless debugging requires an Android device reachable on the same network as the computer. A remote cloud runner cannot directly access your phone through this pairing flow. The CI workflow builds a debug APK for local installation, but **it does not run a hardware test**.

Official references:
- https://developer.android.com/tools/adb
- https://docs.flutter.dev/platform-integration/android/setup
