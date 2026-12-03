import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../state/garden_controller.dart';
import '../theme/app_theme.dart';

/// Opens the sheet to create a habit, or to edit [habit] when provided.
Future<void> showHabitSheet(
  BuildContext context,
  GardenController controller, {
  Habit? habit,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _HabitSheet(controller: controller, habit: habit),
  );
}

class _HabitSheet extends StatefulWidget {
  const _HabitSheet({required this.controller, this.habit});

  final GardenController controller;
  final Habit? habit;

  @override
  State<_HabitSheet> createState() => _HabitSheetState();
}

class _HabitSheetState extends State<_HabitSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController =
      TextEditingController(text: widget.habit?.name ?? '');
  late int _selectedColor = widget.habit?.colorValue ?? kHabitPalette.first;
  bool _saving = false;

  bool get _isEditing => widget.habit != null;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false) || _saving) return;
    setState(() => _saving = true);

    final name = _nameController.text;
    if (_isEditing) {
      await widget.controller.updateHabit(
        id: widget.habit!.id,
        name: name,
        colorValue: _selectedColor,
      );
    } else {
      await widget.controller.addHabit(name: name, colorValue: _selectedColor);
    }

    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + bottomInset),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _isEditing ? 'Edit habit' : 'Plant a new habit',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            Text(
              _isEditing
                  ? 'Rename or recolor your plant. Its history is kept.'
                  : 'Small daily actions help it grow.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _nameController,
              autofocus: !_isEditing,
              maxLength: 40,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                labelText: 'Habit name',
                hintText: 'e.g. Read 20 pages',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if ((value?.trim() ?? '').isEmpty) {
                  return 'Give your habit a name';
                }
                return null;
              },
              onFieldSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 12),
            Text('Color', style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final value in kHabitPalette)
                  _ColorSwatch(
                    color: Color(value),
                    selected: value == _selectedColor,
                    onTap: () => setState(() => _selectedColor = value),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _saving ? null : _submit,
              icon: Icon(_isEditing ? Icons.check : Icons.eco),
              label: Text(_isEditing ? 'Save changes' : 'Plant habit'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ColorSwatch extends StatelessWidget {
  const _ColorSwatch({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      label: 'Color option',
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(
              color: selected
                  ? Theme.of(context).colorScheme.onSurface
                  : Colors.transparent,
              width: 3,
            ),
          ),
          child: selected
              ? const Icon(Icons.check, color: Colors.white, size: 18)
              : null,
        ),
      ),
    );
  }
}
