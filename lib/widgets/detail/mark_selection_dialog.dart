import 'package:flutter/material.dart';
import 'package:asmrapp/data/models/mark_status.dart';
import 'package:asmrapp/l10n/app_localizations.dart';

/// MarkStatus → ローカライズ済みラベル
String markStatusLabel(MarkStatus status, AppLocalizations l10n) {
  switch (status) {
    case MarkStatus.wantToListen:
      return l10n.markWantToListen;
    case MarkStatus.listening:
      return l10n.markListening;
    case MarkStatus.listened:
      return l10n.markListened;
    case MarkStatus.relistening:
      return l10n.markRelistening;
    case MarkStatus.onHold:
      return l10n.markOnHold;
  }
}

class MarkSelectionDialog extends StatelessWidget {
  final MarkStatus? currentStatus;
  final Function(MarkStatus) onMarkSelected;
  final bool loading;
  final String? defaultTargetName;

  const MarkSelectionDialog({
    super.key,
    this.currentStatus,
    required this.onMarkSelected,
    this.loading = false,
    this.defaultTargetName,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final targetName = defaultTargetName;

    return AlertDialog(
      backgroundColor: colorScheme.surfaceContainerHigh,
      title: Text(
        AppLocalizations.of(context).markStatus,
        style: TextStyle(color: colorScheme.onSurface),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (targetName != null && targetName.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                AppLocalizations.of(context).mark_saveTarget(targetName),
                style: TextStyle(
                  color: colorScheme.onSurface.withValues(alpha: 0.65),
                  fontSize: 13,
                ),
              ),
            ),
          RadioGroup<MarkStatus>(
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
                markStatusLabel(status, AppLocalizations.of(context)),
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
        ],
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }
}
