import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/utils/logger.dart';
import '../../domain/entities/recognized_text.dart';
import '../../domain/repositories/text_recognition_repository.dart';
import '../datasources/text_recognition_data_source.dart';

// Riverpod Provider for the Repository Implementation
final textRecognitionRepositoryProvider = Provider<TextRecognitionRepository>((
  ref,
) {
  final dataSource = ref.watch(textRecognitionDataSourceProvider);
  return TextRecognitionRepositoryImpl(dataSource);
});

class TextRecognitionRepositoryImpl implements TextRecognitionRepository {
  final TextRecognitionDataSource _dataSource;

  TextRecognitionRepositoryImpl(this._dataSource);

  @override
  Future<RecognizedTextEntity> recognizeText(XFile imageFile) async {
    try {
      logger.i('Repository: Calling data source to recognize text.');
      final recognizedString = await _dataSource.recognizeText(imageFile);

      return RecognizedTextEntity(text: recognizedString, blocks: []);
    } catch (e) {
      logger.e('Repository Error: Failed to recognize text: $e');
      rethrow;
    }
  }
}
