import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../core/utils/widget_extensions.dart';
import '../viewmodels/text_recognition_viewmodel.dart';
import 'settings_page.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(textRecognitionViewModelProvider);
    final viewModel = ref.read(textRecognitionViewModelProvider.notifier);

    // Error Listener for SnackBar
    ref.listen<TextRecognitionState>(textRecognitionViewModelProvider, (
      previous,
      current,
    ) {
      if (current.error != null && previous?.error != current.error) {
        _showError(context, current.error!);
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Text Recognizer'),
        actions: [
          IconButton(
            tooltip: 'Permissions',
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const SettingsPage()),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- Action Buttons ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.camera),
                    label: const Text('Camera'),
                    onPressed: state.isLoading
                        ? null
                        : () => _handleCameraPick(context, viewModel),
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

            // --- Loading State ---
            if (state.isLoading)
              const Center(
                child: CircularProgressIndicator(),
              ).withVerticalSpace(20),

            // --- Recognized Text Display ---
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

  Future<void> _handleCameraPick(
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
