import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/no_text_found_exception.dart';
import '../../domain/repositories/text_recognition_repository.dart';
import '../datasources/text_recognition_data_source.dart';

final textRecognitionRepositoryProvider = Provider<TextRecognitionRepository>(
  (ref) => const TextRecognitionRepositoryImpl(TextRecognitionDataSource()),
);

class TextRecognitionRepositoryImpl implements TextRecognitionRepository {
  const TextRecognitionRepositoryImpl(this._dataSource);

  final TextRecognitionDataSource _dataSource;

  @override
  Future<String> recognizeText(String imagePath) async {
    final text = (await _dataSource.recognizeText(imagePath)).trim();
    if (text.isEmpty) throw const NoTextFoundException();
    return text;
  }
}
