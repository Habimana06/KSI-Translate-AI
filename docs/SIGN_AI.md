# Sign recognition prototype → production

## Current app behavior

`SignRecognitionService` opens the front camera (fallback: first back camera) and runs **`classifyFrameDemo`**: random label from the local dictionary. This validates UI, permissions, and TTS wiring without a trained model.

## Target pipeline (MediaPipe + TFLite)

1. **Frames**: `CameraImage` YUV stream (or periodic JPEG) at ~5–10 FPS.
2. **Hands + pose** (Android/iOS):
   - Option A: Google ML Kit Pose + custom hand model.
   - Option B: MediaPipe Tasks via platform channels (recommended for research prototypes).
3. **Features**: normalized 2D/3D landmarks + optional velocities; fixed-length vector per frame or sliding window (e.g. 16 frames).
4. **Classifier**: TFLite `float32` model, `N` classes (20–50 signs), softmax output.
5. **Stability**: majority vote over last `k` predictions; confidence threshold.

## Dataset structure (example)

```
dataset/
  Amazi/
    session001_0001.jpg (or .npy landmarks)
  Muraho/
    ...
```

Augment: lighting, background, signer variation, slight time warp.

## Training plan (50 signs)

1. Collect ≥300–500 clips per sign across ≥10 signers (more is better).
2. Extract landmarks offline; save as `.npz` or TFRecord.
3. Train small temporal model (1D CNN or Transformer encoder) **or** frame-level MLP first.
4. Export TFLite (FP16 or int8 with calibration).
5. Add `tflite_flutter` (or FFI) in `SignRecognitionService.runInterpreter`.

## Safety note

Emergency and medical phrases should **not** rely solely on a prototype classifier; keep one-tap fixed phrases (implemented in `EmergencyScreen`).
