import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/garden_controller.dart';

/// Confirms, deletes, and offers an undo snackbar. Returns true if deleted.
Future<bool> deleteHabitWithUndo(
  BuildContext context,
  GardenController controller,
  Habit habit,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      icon: const Icon(Icons.delete_outline),
      title: Text('Remove "${habit.name}"?'),
      content: const Text(
        'This plant and its full history will be removed. You can undo this for a few seconds.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Remove'),
        ),
      ],
    ),
  );
  if (confirmed != true) return false;

  final deleted = await controller.deleteHabit(habit.id);
  if (deleted == null || !context.mounted) return deleted != null;

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text('"${habit.name}" removed'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => controller.restoreHabit(deleted),
        ),
      ),
    );
  return true;
}
