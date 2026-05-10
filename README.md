# Mobile Offline ASL App

This is now a full Flutter app flow:

- animated splash
- onboarding
- login and signup
- home with offline ASL camera recognition

## Run The App

From `mobile_offline/`:

1. `flutter pub get`
2. Ensure these files exist:
   - `assets/models/asl_classifier.tflite`
   - `assets/models/labels.json`
3. Add MediaPipe hand model:
   - `android/app/src/main/assets/hand_landmarker.task`
4. Run:
   - `flutter run`

## Architecture

- Method channel: `asl/offline/landmarks`
  - `initializeHandLandmarker()`
  - `processFrame({bytes, width, height, rotation}) -> {features42, ts} | null`
- Camera stream -> JPEG frame encode -> MediaPipe landmarks -> normalized 42 features -> TFLite classifier -> smoothing/debounce -> recognized text.

## Important

- If `hand_landmarker.task` is missing, the app UI still starts but recognition initialization fails and shows an error.
