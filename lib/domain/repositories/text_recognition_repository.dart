import 'package:image_picker/image_picker.dart';

import '../entities/recognized_text.dart';

abstract class TextRecognitionRepository {
  Future<RecognizedTextEntity> recognizeText(XFile imageFile);
}
