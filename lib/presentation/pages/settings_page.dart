import 'dart:async';

import 'package:flutter_ml_text_recognition/core/utils/widget_extensions.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Permissions Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          const _PermissionTile(
            title: 'Camera Permission',
            permission: Permission.camera,
          ).withVerticalSpace(10),
          // Android opens its own photo picker, which needs no permission.
          if (Theme.of(context).platform == TargetPlatform.iOS)
            const _PermissionTile(
              title: 'Photo/Gallery Permission',
              permission: Permission.photos,
            ),
        ],
      ),
    );
  }
}

class _PermissionTile extends StatefulWidget {
  const _PermissionTile({required this.title, required this.permission});

  final String title;
  final Permission permission;

  @override
  State<_PermissionTile> createState() => _PermissionTileState();
}

class _PermissionTileState extends State<_PermissionTile> {
  PermissionStatus _status = PermissionStatus.denied;

  // Updates the tile when the user comes back from the system settings.
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _refresh);
    unawaited(_refresh());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _refresh() => _update(widget.permission.status);

  Future<void> _update(Future<PermissionStatus> request) async {
    final status = await request;
    if (mounted) setState(() => _status = status);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(widget.title),
        subtitle: Text('Current status: ${_status.name.toUpperCase()}'),
        trailing: switch (_status) {
          // On iOS, limited means that the user shared only some photos.
          PermissionStatus.granted ||
          PermissionStatus.limited ||
          PermissionStatus.provisional => Chip(
            label: const Text('Granted'),
            backgroundColor: Colors.green.shade100,
            avatar: const Icon(Icons.check, size: 18),
          ),
          PermissionStatus.permanentlyDenied => const ActionChip(
            label: Text('Open Settings'),
            avatar: Icon(Icons.settings, size: 18),
            onPressed: openAppSettings,
          ),
          PermissionStatus.denied || PermissionStatus.restricted => ActionChip(
            label: const Text('Grant Permission'),
            avatar: const Icon(Icons.lock_open, size: 18),
            onPressed: () => _update(widget.permission.request()),
          ),
        },
        onTap: _refresh,
      ),
    );
  }
}
