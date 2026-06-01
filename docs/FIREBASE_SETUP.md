# Firebase (optional) setup

## Why optional

Adding `firebase_core` + `cloud_firestore` requires platform config files (`google-services.json`, `GoogleService-Info.plist`). This repo uses **Hive** first so the app builds everywhere.

## Firestore collections

### `signs`

| Field | Type |
|-------|------|
| `id` | string |
| `word_kinyarwanda` | string |
| `word_english` | string |
| `animation_name` | string |
| `category` | string |
| `created_at` | timestamp |

### `phrases`

| Field | Type |
|-------|------|
| `id` | string |
| `phrase_kinyarwanda` | string |
| `phrase_english` | string |
| `tokens` | array of strings |
| `category` | string |
| `offline_available` | bool |

### `users` (optional)

| Field | Type |
|-------|------|
| `id` | string |
| `role` | `admin` \| `user` |

## Integration steps (summary)

1. Create a Firebase project; enable Firestore (and Auth if you gate admin).
2. Run `flutterfire configure` and add dependencies:

   ```yaml
   firebase_core: ^3.8.1
   cloud_firestore: ^5.6.0
   ```

3. Implement a `RemoteSignRepository` that reads/writes the same shapes as `SignEntry` / `PhraseEntry`.
4. On sync success, upsert into Hive for offline cache.

## Storage

Optional: store `.tflite` or large assets in Firebase Storage; download on “Offline download” in Settings.

## Admin auth

Use Firebase Auth custom claims or a `users/{uid}.role` document; mirror `AppSettings.isAdmin` or fetch role at login.
