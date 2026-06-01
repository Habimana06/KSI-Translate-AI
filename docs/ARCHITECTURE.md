# KSI Translate — system architecture

## High-level modules

```mermaid
flowchart LR
  subgraph input
    Mic[Microphone]
    Keyboard[Text input]
    Cam[Camera]
  end
  subgraph flutter
    STT[STT: device + Whisper]
    NLP[NLP normalize]
    Cat[Sign catalog Hive]
    Bridge[Unity MethodChannel]
    TTS[TTS]
    S2T[Sign recognition prototype]
  end
  subgraph unity
    AV[Humanoid avatar]
    AC[Animator states]
  end
  Mic --> STT
  Keyboard --> NLP
  STT --> NLP
  NLP --> Cat
  Cat --> Bridge
  Bridge --> AV
  AV --> AC
  Cam --> S2T
  S2T --> TTS
```

## Translation pipelines

**Voice / text → sign**

1. Raw text (typed or recognized).
2. `NlpService.normalizeToSignTokens` — punctuation removal, filler drop, light compounding (`kwa` + `muganga` → `KwaMuganga`).
3. `SignCatalogService.tokensToAnimations` — dictionary lookup → clip names.
4. `UnityBridgeService.playSignSequence` — JSON `{"signs":[...]}` + list args to native; Unity plays clips in order.

**Sign → text / voice**

1. `CameraController` preview.
2. **Prototype**: `SignRecognitionService.classifyFrameDemo` picks from seeded labels (replace with landmarks + TFLite).
3. Display string; optional `TtsService.speak`.

## Offline model

- Hive boxes: `settings`, `signs`, `phrases`.
- First launch seeds from `assets/data/seed_*.json`.
- Optional cloud sync can mirror the same document shape (see `FIREBASE_SETUP.md`).

## Emergency mode

Pre-defined token lists per button → same Unity bridge + optional TTS, no NLP splitting.
