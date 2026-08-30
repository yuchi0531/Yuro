import 'package:flutter/material.dart';
import 'package:asmrapp/data/models/mark_status.dart';

class MarkSelectionDialog extends StatelessWidget {
  final MarkStatus? currentStatus;
  final Function(MarkStatus) onMarkSelected;
  final bool loading;

  const MarkSelectionDialog({
    super.key,
    this.currentStatus,
    required this.onMarkSelected,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AlertDialog(
      backgroundColor: colorScheme.surfaceContainerHigh,
      title: Text(
        'マーク状態',
        style: TextStyle(color: colorScheme.onSurface),
      ),
      content: RadioGroup<MarkStatus>(
        groupValue: currentStatus,
        onChanged: (MarkStatus? value) {
          if (loading || value == null) return;
          onMarkSelected(value);
          Navigator.of(context).pop();
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: MarkStatus.values.map((status) {
            final isSelected = status == currentStatus;
            return ListTile(
              enabled: !loading,
              leading: Radio<MarkStatus>(
                value: status,
                fillColor: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.disabled)) {
                    return colorScheme.onSurface.withValues(alpha: 0.38);
                  }
                  if (states.contains(WidgetState.selected)) {
                    return colorScheme.primary;
                  }
                  return colorScheme.onSurface.withValues(alpha: 0.5);
                }),
              ),
              title: Text(
                status.label,
                style: TextStyle(
                  color: loading
                      ? colorScheme.onSurface.withValues(alpha: 0.38)
                      : (isSelected
                          ? colorScheme.onSurface
                          : colorScheme.onSurface.withValues(alpha: 0.75)),
                ),
              ),
              onTap: loading ? null : () {
                onMarkSelected(status);
                Navigator.of(context).pop();
              },
              hoverColor: colorScheme.onSurface.withValues(alpha: 0.05),
            );
          }).toList(),
        ),
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }
}
