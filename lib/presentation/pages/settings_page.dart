import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../core/utils/widget_extensions.dart';
import '../viewmodels/text_recognition_viewmodel.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewModel = ref.read(textRecognitionViewModelProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Permissions Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _PermissionTile(
            title: 'Camera Permission',
            permission: Permission.camera,
            viewModel: viewModel,
          ).withVerticalSpace(10),
          _PermissionTile(
            title: 'Photo/Gallery Permission',
            permission: Permission.photos,
            viewModel: viewModel,
          ),
        ],
      ),
    );
  }
}

class _PermissionTile extends StatefulWidget {
  final String title;
  final Permission permission;
  final TextRecognitionViewModel viewModel;

  const _PermissionTile({
    required this.title,
    required this.permission,
    required this.viewModel,
  });

  @override
  State<_PermissionTile> createState() => _PermissionTileState();
}

class _PermissionTileState extends State<_PermissionTile> {
  PermissionStatus _status = PermissionStatus.denied;

  @override
  void initState() {
    super.initState();
    _checkPermissionStatus();
  }

  Future<void> _checkPermissionStatus() async {
    final status = await widget.permission.status;
    setState(() {
      _status = status;
    });
  }

  Future<void> _requestPermission() async {
    final status = await widget.permission.request();
    setState(() {
      _status = status;
    });
  }

  Widget _buildActionChip() {
    if (_status.isGranted) {
      return Chip(
        label: const Text('Granted'),
        backgroundColor: Colors.green.shade100,
        avatar: const Icon(Icons.check, size: 18),
      );
    } else if (_status.isPermanentlyDenied) {
      return ActionChip(
        label: const Text('Open Settings'),
        avatar: const Icon(Icons.settings, size: 18),
        onPressed: () {
          openAppSettings();
        },
      );
    } else {
      return ActionChip(
        label: const Text('Grant Permission'),
        avatar: const Icon(Icons.lock_open, size: 18),
        onPressed: _requestPermission,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(widget.title),
        subtitle: Text('Current status: ${_status.name.toUpperCase()}'),
        trailing: _buildActionChip(),
        onTap: _checkPermissionStatus, // Refresh on tap
      ),
    );
  }
}
