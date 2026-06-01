# Flutter ↔ Unity integration

## Current Flutter side

`UnityBridgeService` invokes:

- Channel: `com.ksitranslate/unity`
- Method: `playSigns`
- Arguments: `{ "signs": ["Muraho","Neza"], "json": "{\"signs\":[\"Muraho\",\"Neza\"]}" }`

Android (`MainActivity.kt`) and iOS (`AppDelegate.swift`) log the payload today. **Forward** this string to Unity:

- `UnityPlayer.UnitySendMessage("FlutterBridge", "OnFlutterMessage", json);` (adjust GameObject name), or
- Use **flutter_unity_widget**’s message API after exporting Unity as a library.

## Unity side

1. Add `SignSequenceController` + `FlutterUnityBridge` from `unity/Assets/Scripts/`.
2. Humanoid **Animator Controller**: one state per sign; state name = clip name (`Muraho`, `Amazi`, …).
3. Use **cross-fade transitions** (0.15–0.25s) between states.
4. If `JsonUtility` fails on your Unity version for `string[]`, swap `PlayFromJson` for `Newtonsoft.Json` or minimal manual parsing.

## JSON contract

```json
{"signs":["Muraho","Neza"]}
```

Unity plays sequentially until the queue is empty, then idles.
