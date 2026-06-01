# KSI Translate

Cross-platform mobile app for **Rwanda Sign Language (RSL)** with **voice**, **text**, a **3D avatar placeholder** (Unity integration path), **offline** phrase/sign packs (Hive), and a **prototype** sign-to-text flow (camera + demo classifier).

## Run

```bash
flutter pub get
flutter run
```

- **Android / iOS**: grant microphone and camera when prompted.
- **Whisper** (optional): add an OpenAI API key under **Settings** (wired for file/API use in `WhisperSttService`; extend recording if you need in-app capture).

## Project layout

| Area | Path |
|------|------|
| Flutter UI & logic | `lib/` |
| Offline seed data | `assets/data/` |
| Unity scripts (copy into Unity project) | `unity/Assets/Scripts/` |
| Deep-dive docs | `docs/` |

## Architecture (short)

1. **STT**: `DeviceSttService` (on-device) + optional `WhisperSttService`.
2. **NLP**: `NlpService` → sign-friendly tokens.
3. **T2S**: `SignCatalogService` maps tokens → Unity animation names → `UnityBridgeService` (`MethodChannel` `com.ksitranslate/unity`).
4. **S2T**: `SignRecognitionService` (camera + **demo** classification; replace with MediaPipe + TFLite).
5. **TTS**: `TtsService` (`flutter_tts`).
6. **Storage**: Hive (`LocalStorageService`) mirrors Firestore-oriented fields for offline use.

See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) for a diagram-style description and data flow.

## Unity 3D avatar

- C#: [unity/Assets/Scripts/SignSequenceController.cs](unity/Assets/Scripts/SignSequenceController.cs) plays a queue of animator state names matching your clips (`Muraho`, `Amazi`, …).
- Flutter ↔ Unity: today the app sends the same payload over `MethodChannel`; forward from Kotlin/Swift to `UnitySendMessage` or embed [flutter_unity_widget](https://pub.dev/packages/flutter_unity_widget). Details: [docs/FLUTTER_UNITY.md](docs/FLUTTER_UNITY.md).

## Firebase / Supabase

Not bundled (avoids breaking builds without `google-services.json`). Schema and steps: [docs/FIREBASE_SETUP.md](docs/FIREBASE_SETUP.md).

## Sign AI prototype

Dataset, TFLite, MediaPipe outline: [docs/SIGN_AI.md](docs/SIGN_AI.md).

## Store builds

[docs/DEPLOYMENT.md](docs/DEPLOYMENT.md) — APK, iOS archive, Play Store checklist.

## Tests

```bash
flutter analyze
flutter test
```
