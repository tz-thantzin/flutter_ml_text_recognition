import 'package:flutter_riverpod/legacy.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../core/utils/logger.dart';
import '../../domain/entities/recognized_text.dart';
import '../../domain/usecases/recognize_text_from_image.dart';

// Riverpod Provider for the ViewModel
final textRecognitionViewModelProvider =
    StateNotifierProvider<TextRecognitionViewModel, TextRecognitionState>((
      ref,
    ) {
      final recognizeText = ref.watch(recognizeTextFromImageProvider);
      return TextRecognitionViewModel(recognizeText);
    });

// State definition
class TextRecognitionState {
  final RecognizedTextEntity? recognizedText;
  final bool isLoading;
  final String? error;
  final XFile? imageFile;

  TextRecognitionState({
    this.recognizedText,
    this.isLoading = false,
    this.error,
    this.imageFile,
  });

  TextRecognitionState copyWith({
    RecognizedTextEntity? recognizedText,
    bool? isLoading,
    String? error,
    XFile? imageFile,
  }) {
    return TextRecognitionState(
      recognizedText: recognizedText ?? this.recognizedText,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      imageFile: imageFile ?? this.imageFile,
    );
  }
}

class TextRecognitionViewModel extends StateNotifier<TextRecognitionState> {
  final RecognizeTextFromImage _recognizeTextFromImage;
  final ImagePicker _picker = ImagePicker();

  TextRecognitionViewModel(this._recognizeTextFromImage)
    : super(TextRecognitionState());

  Future<void> pickImage(ImageSource source) async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      logger.i('ViewModel: Attempting to pick image from $source');

      final XFile? image = await _picker.pickImage(source: source);

      if (image == null) {
        state = state.copyWith(isLoading: false);
        return;
      }

      state = state.copyWith(imageFile: image);
      await recognizeText(image);
    } catch (e) {
      logger.e('ViewModel Error during image pick: $e');
      state = state.copyWith(
        isLoading: false,
        error: "Failed to pick image: $e",
      );
    }
  }

  Future<void> recognizeText(XFile imageFile) async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      logger.i('ViewModel: Recognizing text...');
      final result = await _recognizeTextFromImage.call(imageFile);

      state = state.copyWith(
        recognizedText: result,
        isLoading: false,
        error: null,
      );
    } catch (e) {
      logger.e('ViewModel Error during text recognition: $e');
      state = state.copyWith(
        isLoading: false,
        error: e.toString().contains("No text was detected")
            ? "Error: No text found in the image. Please try another one."
            : "Text Recognition Failed: $e",
      );
    }
  }

  // --- Permission Handling Logic ---
  Future<bool> checkCameraPermission() async {
    final status = await Permission.camera.status;
    logger.i('Permission Status (Camera): $status');
    if (status.isGranted) {
      return true;
    }

    final result = await Permission.camera.request();
    return result.isGranted;
  }

  Future<bool> checkPhotosPermission() async {
    final status = await Permission.photos.status;
    logger.i('Permission Status (Photos): $status');
    if (status.isGranted) {
      return true;
    }

    final result = await Permission.photos.request();
    return result.isGranted;
  }
}
