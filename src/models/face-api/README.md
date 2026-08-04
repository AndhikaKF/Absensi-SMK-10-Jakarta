// src/models/face-api/README.md
# Face API Models

This directory should contain the pretrained models required by `@vladmandic/face-api`.

Download the following files from the official repository and place them here:
- `face_detection_model-weights_manifest.json`
- `face_detection_model.weights.bin`
- `face_landmark_68_model-weights_manifest.json`
- `face_landmark_68_model.weights.bin`
- `face_recognition_model-weights_manifest.json`
- `face_recognition_model.weights.bin`

You can obtain them via:
```bash
mkdir -p src/models/face-api && cd src/models/face-api
wget https://github.com/vladmandic/face-api-models/raw/master/face_detection_model-weights_manifest.json
wget https://github.com/vladmandic/face-api-models/raw/master/face_detection_model.weights.bin
# repeat for the other models
```

These files are ~10 MB total. They are required for the server‑side face‑recognition pipeline.
