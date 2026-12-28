import 'package:flutter_ml_text_recognition/data/repositories/text_recognition_repository_impl.dart';
import 'package:flutter_ml_text_recognition/domain/no_text_found_exception.dart';
import 'package:flutter_ml_text_recognition/domain/repositories/text_recognition_repository.dart';
import 'package:flutter_ml_text_recognition/main.dart';
import 'package:flutter_ml_text_recognition/presentation/viewmodels/text_recognition_viewmodel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

class _FakePicker extends Fake implements ImagePicker {
  XFile? image = XFile('receipt.jpg');

  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async => image;
}

class _FakeRepository implements TextRecognitionRepository {
  Exception? error;

  @override
  Future<String> recognizeText(String imagePath) async {
    if (error case final error?) throw error;
    return 'Text in $imagePath';
  }
}

void main() {
  late _FakePicker picker;
  late _FakeRepository repository;

  setUp(() {
    picker = _FakePicker();
    repository = _FakeRepository();
  });

  Future<void> openApp(WidgetTester tester) => tester.pumpWidget(
    ProviderScope(
      overrides: [
        imagePickerProvider.overrideWithValue(picker),
        textRecognitionRepositoryProvider.overrideWithValue(repository),
      ],
      child: const MyApp(),
    ),
  );

  Future<void> pickFromGallery(WidgetTester tester) async {
    await tester.tap(find.text('Gallery'));
    await tester.pumpAndSettle();
  }

  testWidgets('shows the text of the chosen image', (tester) async {
    await openApp(tester);
    await pickFromGallery(tester);

    expect(find.text('Text in receipt.jpg'), findsOneWidget);
  });

  testWidgets('keeps the text when no image is chosen', (tester) async {
    await openApp(tester);
    await pickFromGallery(tester);

    picker.image = null;
    await pickFromGallery(tester);

    expect(find.text('Text in receipt.jpg'), findsOneWidget);
  });

  testWidgets('tells the user when an image has no text', (tester) async {
    repository.error = const NoTextFoundException();
    await openApp(tester);
    await pickFromGallery(tester);

    expect(
      find.text('No text found in the image. Try another one.'),
      findsOneWidget,
    );
  });

  testWidgets('tells the user when reading fails', (tester) async {
    repository.error = Exception('ML Kit is not available');
    await openApp(tester);
    await pickFromGallery(tester);

    expect(find.text('Could not read the image. Try again.'), findsOneWidget);
  });
}
