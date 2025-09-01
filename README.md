# Breast Cancer Detector App

A Flutter mobile application for detecting breast cancer from images.

## Features

- Clean and intuitive UI
- Image upload functionality
- ML-based breast cancer detection
- Classification as Normal, Benign, or Malignant
- Confidence score and detailed analysis

## Setup Instructions

### 1. Install Dependencies

```bash
flutter pub get
```

### 2. Convert the Model

The app requires a TensorFlow Lite model. The original H5 model needs to be converted to TFLite format.

#### Requirements for Conversion

- Python 3.6+
- TensorFlow 2.x

#### Install Python Dependencies

```bash
pip install tensorflow
```

#### Run the Conversion Script

```bash
python convert_model.py model/Model.h5 assets/model/model.tflite
```

### 3. Run the App

```bash
flutter run
```

## How to Use

1. Launch the app
2. Click "Get Started" on the welcome screen
3. Upload an image using the "Upload Image" button
4. Click "Analyze" to process the image
5. View the results in the popup dialog

## Technical Details

- The model analyzes breast tissue images and classifies them as:

  - Normal: No breast cancer detected
  - Benign: Non-cancerous abnormality
  - Malignant: Cancerous abnormality

- The result includes:
  - Classification result
  - Confidence percentage
  - Detailed probability for each category

## Troubleshooting

If you encounter issues:

1. Ensure the model is correctly converted and placed in the assets/model directory
2. Verify that you have the required dependencies installed
3. Check that image permissions are granted on your device
