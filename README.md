# Ready / Response — Disaster Survival Guide

An **Android-first Flutter emergency preparedness companion** designed for readable, practical actions under stress.

> **Safety:** This app is not an emergency dispatch service, a live-warning authority or a validated evacuation planner. If you need help, contact your verified local emergency services and follow official instructions. Medical guidance requires qualified review before public release.

## What works without mobile data?

| Capability | Network requirement | Important limits |
| --- | --- | --- |
| Bundled earthquake, flood, fire, storm and heat safety checklists | **Offline after install** | General guidance, not real-time warnings |
| Preloaded first-aid reference | **Offline after install** | Needs a clinical safety review |
| Emergency kit checklist | **Offline after install** | SQLite on Android |
| Family contact and meeting-point plan | **Offline after install** | Stored in device preferences, not encrypted backup |
| View or copy a **fresh** GPS coordinate | GPS/location permissions, not internet | Satellite fixes may fail indoors |
| Open phone dialer / SMS composer | Android capability and cellular network | **Never claims an SMS was sent or a call connected** |
| Nearby hospitals, police, fire stations and other mapped places | **Internet required** | Public map data is unverified and places may be closed |
| Compass direction and straight-line distance | Location/sensor permissions | **Not an evacuation route**; cannot determine a safe path |

The project **does not currently include a Flutter web target**. It does not provide an installable web PWA or a verified offline Chrome experience. Web support would require a dedicated platform build and storage migration.

## Core experience

Open the app → choose **Emergency Help**, **First Aid**, **Disaster Guidance**, **Family Plan**, **Supply Checklist**, or **Places and Compass**. The home view scrolls on small phones and adapts into multiple columns on tablets.

The emergency hub lets you enter a verified local emergency telephone number and a trusted SMS recipient, capture an optional GPS fix with accuracy and timestamp, copy coordinates, and open the Android dialer or SMS composer. **It never silently sends an SMS.** The national emergency number in India is **112**, but phone numbers must be chosen for the user's actual country and situation.

The family plan stores contact details and a meeting place on this device with SharedPreferences. It is not remotely synced, end-to-end encrypted, or a substitute for a paper copy.

## Run on Android

```bash
git clone https://github.com/Ganesh-anandam/disaster_survival_guide.git
cd disaster_survival_guide
flutter doctor
flutter pub get
flutter run
```

To test on an **Android 11+ phone wirelessly**, enable Developer options and Wireless debugging, then pair it with your computer:

```bash
adb pair PHONE_IP:PAIR_PORT
# Enter one-time pairing code in your local terminal.
adb devices
# If necessary, connect using the separate debugging port:
adb connect PHONE_IP:DEBUG_PORT
flutter devices
flutter run -d DEVICE_ID
```

Full details: [Wireless Android debugging](docs/WIRELESS_ANDROID_DEBUGGING.md).

## Quality checks

```bash
flutter analyze
flutter test
flutter build apk --debug
```

A [GitHub Actions workflow](.github/workflows/flutter-checks.yml) runs analysis, widget smoke tests and the Android debug APK build. An artifact is available from a successful workflow run. Check the [release safety checklist](docs/RELEASE_SAFETY_CHECKLIST.md) before sharing with people who may depend on it.

## Implementation status

Flutter/Dart, Provider, SQLite, geolocator, shared_preferences and url_launcher are used. This redesign is in a **draft development pull request**; do not treat it as production-ready until checks, actual device QA, accessibility assessment, content review and offline-network tests pass.

## Legal / medical caution

Instructions are intended as basic educational preparedness prompts. Qualified experts and local authorities must review first-aid, disaster and emergency-contact content before deployment in a real emergency setting. Do not use live emergency numbers for tests.
