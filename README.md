# Flutter Text Recognition

A Flutter app that reads the text in a photo with [Google ML Kit](https://developers.google.com/ml-kit/vision/text-recognition/v2). The recognition runs on the device. It is built with MVVM and [Riverpod](https://riverpod.dev).

## Features

- Read text from a new photo or one from the gallery
- Select and copy the text
- Clear messages when an image has no text or a permission is missing
- A page that shows the camera and photo permissions

The app reads Latin script. To support another one, change `TextRecognitionScript` in `TextRecognitionDataSource` and add the [language package](https://pub.dev/packages/google_mlkit_text_recognition) for it.

## Getting started

You need a current version of Flutter.

```bash
git clone https://github.com/tz-thantzin/flutter_ml_text_recognition.git
cd flutter_ml_text_recognition
flutter pub get
flutter run
```

iOS 15.5 or later is required. ML Kit may not run on every iOS simulator, so use a real device there.

## Project structure

```text
lib
├── data               ML Kit data source and repository implementation
├── domain             Repository interface and errors
└── presentation       Pages and view model
```

## Tests

```bash
flutter analyze
flutter test
```

The tests replace the image picker and ML Kit, so they need no device.

## Support

If this project helps you, you can [buy me a coffee](https://buymeacoffee.com/devthantziq) to support my work.
