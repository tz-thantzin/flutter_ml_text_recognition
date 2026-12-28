import 'package:material_ui/material_ui.dart';

extension WidgetExtensions on Widget {
  /// Adds vertical spacing below the widget.
  Widget withVerticalSpace(double height) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        this,
        SizedBox(height: height),
      ],
    );
  }
}
