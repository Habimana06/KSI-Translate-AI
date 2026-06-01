# Unity avatar module (KSI Translate)

1. Create a Unity **3D (URP)** project (2022 LTS or newer recommended).
2. Import a **humanoid** avatar (Ready Player Me, Mixamo, or custom rigged FBX/GLB).
3. Add the scripts from `Assets/Scripts/` (copy this folder into your Unity project).
4. Build **Android / iOS** as a library following [flutter_unity_widget](https://pub.dev/packages/flutter_unity_widget) or your chosen embedding, **or** call into Unity from the Android `MainActivity` bridge once `unityLibrary` is linked.

Animation clips must be named to match Firestore / Hive mappings (e.g. `Muraho`, `Amazi`).
