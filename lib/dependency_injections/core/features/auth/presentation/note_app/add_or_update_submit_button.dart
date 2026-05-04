import 'package:flutter/material.dart';

/// Primary filled button for add vs update flows: disables while [loading],
/// shows a small progress indicator, and switches label from [addLabel] to
/// [updateLabel] when [isEditing] is true.
class AddOrUpdateSubmitButton extends StatelessWidget {
  const AddOrUpdateSubmitButton({
    super.key,
    required this.loading,
    required this.isEditing,
    required this.onPressed,
    this.addLabel = 'Add Note',
    this.updateLabel = 'Update Note',
    this.progressIndicatorSize = 22,
    this.strokeWidth = 2,
  });

  final bool loading;
  final bool isEditing;
  final Future<void> Function() onPressed;
  final String addLabel;
  final String updateLabel;
  final double progressIndicatorSize;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: loading ? null : () => onPressed(),
      child: loading
          ? SizedBox(
              width: progressIndicatorSize,
              height: progressIndicatorSize,
              child: CircularProgressIndicator(strokeWidth: strokeWidth),
            )
          : Text(isEditing ? updateLabel : addLabel),
    );
  }
}
