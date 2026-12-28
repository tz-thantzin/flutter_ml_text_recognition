/// Reads the text in an image.
abstract interface class TextRecognitionRepository {
  /// Throws a `NoTextFoundException` when the image has no text.
  Future<String> recognizeText(String imagePath);
}
