# Deployment

## Android APK / App Bundle

```bash
flutter build apk --release
# or
flutter build appbundle --release
```

- Configure signing in `android/app/build.gradle.kts` (release `signingConfig`).
- Play Console: create app, upload AAB, complete content rating, privacy policy (microphone/camera/data).

## iOS

```bash
flutter build ios --release
```

Open `ios/Runner.xcworkspace` in Xcode:

- Set team, bundle ID, versioning.
- **Archive** → **Distribute** (TestFlight / App Store).

Enable capabilities as needed; microphone/camera strings are in `Info.plist`.

## Windows / macOS / Web

The UI runs, but **speech**, **camera**, and **Unity embedding** differ per platform; treat mobile as the primary target for this project.

## Checklist

- [ ] Replace demo sign classifier before clinical / safety-critical use.
- [ ] Link Unity library or remove placeholder copy if you ship without 3D.
- [ ] Privacy policy for audio, camera, and optional cloud keys.
- [ ] Localize strings fully if you ship bilingual UI beyond Settings toggle.
