import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/utils/logger.dart';

// Riverpod Provider
final textRecognitionDataSourceProvider = Provider<TextRecognitionDataSource>((
  ref,
) {
  return TextRecognitionDataSourceImpl();
});

abstract class TextRecognitionDataSource {
  Future<String> recognizeText(XFile imageFile);
}

class TextRecognitionDataSourceImpl implements TextRecognitionDataSource {
  @override
  Future<String> recognizeText(XFile imageFile) async {
    final inputImage = InputImage.fromFilePath(imageFile.path);
    final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);

    logger.i('DataSource: Starting text recognition...');
    final RecognizedText recognizedText = await textRecognizer.processImage(
      inputImage,
    );
    logger.i('DataSource: Text recognition complete.');

    await textRecognizer.close();

    final text = recognizedText.text;
    if (text.trim().isEmpty) {
      throw Exception("No text was detected in the image.");
    }

    return text;
  }
}
