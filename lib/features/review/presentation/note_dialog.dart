import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_radii.dart';
import '../../../core/constants/app_typography.dart';

/// Asks for a short free-text note. Returns the text (possibly empty), or
/// null if the user cancelled.
Future<String?> showNoteDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String hint,
  required String confirmLabel,
  bool destructive = false,
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _NoteDialog(
      title: title,
      message: message,
      hint: hint,
      confirmLabel: confirmLabel,
      destructive: destructive,
    ),
  );
}

// Owns its controller so it is disposed only after the dialog has left the
// tree (disposing right after pop breaks the exit animation).
class _NoteDialog extends StatefulWidget {
  final String title;
  final String message;
  final String hint;
  final String confirmLabel;
  final bool destructive;

  const _NoteDialog({
    required this.title,
    required this.message,
    required this.hint,
    required this.confirmLabel,
    required this.destructive,
  });

  @override
  State<_NoteDialog> createState() => _NoteDialogState();
}

class _NoteDialogState extends State<_NoteDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surfaceCard,
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.radiusXl),
      title: Text(widget.title, style: AppTypography.headlineSmall),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.message, style: AppTypography.bodyMedium),
            const SizedBox(height: 12),
            TextField(
              controller: _controller,
              maxLines: 3,
              maxLength: 300,
              decoration: InputDecoration(hintText: widget.hint),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, _controller.text.trim()),
          style: TextButton.styleFrom(
            foregroundColor: widget.destructive
                ? AppColors.error
                : AppColors.primary,
          ),
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}
