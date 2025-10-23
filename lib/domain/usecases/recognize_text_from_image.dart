import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/utils/logger.dart';
import '../../data/repositories/text_recognition_repository_impl.dart';
import '../entities/recognized_text.dart';
import '../repositories/text_recognition_repository.dart';

// Riverpod Provider for the Usecase
final recognizeTextFromImageProvider = Provider<RecognizeTextFromImage>((ref) {
  final repository = ref.watch(textRecognitionRepositoryProvider);
  return RecognizeTextFromImage(repository);
});

class RecognizeTextFromImage {
  final TextRecognitionRepository _repository;

  RecognizeTextFromImage(this._repository);

  Future<RecognizedTextEntity> call(XFile imageFile) async {
    logger.i('Usecase: Recognizing text from image path: ${imageFile.path}');
    return _repository.recognizeText(imageFile);
  }
}
