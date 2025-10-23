import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class RecognizedTextEntity {
  final String text;
  final List<TextBlock> blocks;

  RecognizedTextEntity({
    required this.text,
    required this.blocks,
  });
}