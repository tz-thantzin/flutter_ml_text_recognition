import 'package:flutter_ml_text_recognition/core/utils/widget_extensions.dart';
import 'package:flutter_ml_text_recognition/presentation/pages/settings_page.dart';
import 'package:flutter_ml_text_recognition/presentation/viewmodels/text_recognition_viewmodel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(textRecognitionViewModelProvider);
    final viewModel = ref.read(textRecognitionViewModelProvider.notifier);

    ref.listen(
      textRecognitionViewModelProvider.select((state) => state.error),
      (_, error) {
        if (error != null) _showError(context, error);
      },
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Text Recognizer'),
        actions: [
          IconButton(
            tooltip: 'Permissions',
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SettingsPage()),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.camera),
                    label: const Text('Camera'),
                    onPressed: state.isLoading
                        ? null
                        : () => _takePhoto(context, viewModel),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Gallery'),
                    onPressed: state.isLoading
                        ? null
                        : () => viewModel.pickImage(ImageSource.gallery),
                  ),
                ),
              ],
            ).withVerticalSpace(20),
            if (state.isLoading)
              const Center(
                child: CircularProgressIndicator(),
              ).withVerticalSpace(20),
            const Text(
              'Recognized Text:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ).withVerticalSpace(10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(8),
              ),
              constraints: const BoxConstraints(minHeight: 150),
              child: SelectableText(
                state.text ?? 'Pick an image to recognize text.',
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showError(BuildContext context, String message) {
    final colors = Theme.of(context).colorScheme;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: colors.error,
        content: Text(message, style: TextStyle(color: colors.onError)),
      ),
    );
  }

  Future<void> _takePhoto(
    BuildContext context,
    TextRecognitionViewModel viewModel,
  ) async {
    final status = await Permission.camera.request();
    if (status.isGranted) {
      await viewModel.pickImage(ImageSource.camera);
      return;
    }
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Camera permission is required.'),
        // The system no longer asks after the user refused for good.
        action: status.isPermanentlyDenied
            ? const SnackBarAction(
                label: 'Settings',
                onPressed: openAppSettings,
              )
            : null,
      ),
    );
  }
}
