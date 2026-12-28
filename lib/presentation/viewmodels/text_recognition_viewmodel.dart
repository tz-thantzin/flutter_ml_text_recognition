import 'package:flutter_ml_text_recognition/data/repositories/text_recognition_repository_impl.dart';
import 'package:flutter_ml_text_recognition/domain/no_text_found_exception.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

final imagePickerProvider = Provider<ImagePicker>((ref) => ImagePicker());

final textRecognitionViewModelProvider =
    NotifierProvider<TextRecognitionViewModel, TextRecognitionState>(
      TextRecognitionViewModel.new,
    );

class TextRecognitionState {
  const TextRecognitionState({this.text, this.error, this.isLoading = false});

  final String? text;
  final String? error;
  final bool isLoading;
}

class TextRecognitionViewModel extends Notifier<TextRecognitionState> {
  @override
  TextRecognitionState build() => const TextRecognitionState();

  /// Lets the user choose an image and reads its text.
  Future<void> pickImage(ImageSource source) async {
    final previous = state;
    state = const TextRecognitionState(isLoading: true);

    try {
      final image = await ref
          .read(imagePickerProvider)
          .pickImage(source: source);
      if (image == null) {
        state = TextRecognitionState(text: previous.text);
        return;
      }

      final text = await ref
          .read(textRecognitionRepositoryProvider)
          .recognizeText(image.path);
      state = TextRecognitionState(text: text);
    } on NoTextFoundException {
      state = const TextRecognitionState(
        error: 'No text found in the image. Try another one.',
      );
    } on Exception {
      state = const TextRecognitionState(
        error: 'Could not read the image. Try again.',
      );
    }
  }
}
