import 'package:material_ui/material_ui.dart';

extension WidgetExtensions on Widget {
  Widget withVerticalSpace(double height) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        this,
        SizedBox(height: height),
      ],
    );
  }

  /// Adds horizontal spacing after the widget.
  Widget withHorizontalSpace(double width) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        this,
        SizedBox(width: width),
      ],
    );
  }

  /// Wraps the widget in a Padding.
  Widget padded(EdgeInsetsGeometry padding) {
    return Padding(padding: padding, child: this);
  }
}
