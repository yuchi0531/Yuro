import 'package:asmrapp/core/rating/rating_repository.dart';
import 'package:asmrapp/data/models/mark_status.dart';
import 'package:asmrapp/presentation/viewmodels/detail_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:asmrapp/widgets/detail/mark_selection_dialog.dart';
import 'package:asmrapp/l10n/app_localizations.dart';
import 'package:get_it/get_it.dart';
import 'package:provider/provider.dart';

class WorkActionButtons extends StatefulWidget {
  final VoidCallback onRecommendationsTap;
  final bool hasRecommendations;
  final bool checkingRecommendations;
  final VoidCallback onFavoriteTap;
  final bool loadingFavorite;
  final VoidCallback onMarkTap;
  final MarkStatus? currentMarkStatus;
  final bool loadingMark;

  const WorkActionButtons({
    super.key,
    required this.onRecommendationsTap,
    required this.hasRecommendations,
    required this.checkingRecommendations,
    required this.onFavoriteTap,
    this.loadingFavorite = false,
    required this.onMarkTap,
    this.currentMarkStatus,
    this.loadingMark = false,
  });

  @override
  State<WorkActionButtons> createState() => _WorkActionButtonsState();
}

class _WorkActionButtonsState extends State<WorkActionButtons> {
  String? _workId;
  int? _currentRating;

  RatingRepository? get _repository =>
      GetIt.I.isRegistered<RatingRepository>()
          ? GetIt.I<RatingRepository>()
          : null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // DetailViewModel / DetailScreen には触れず、Provider 経由で workId を取得する。
    final workId = context.read<DetailViewModel>().work.id?.toString();
    if (workId != _workId) {
      _workId = workId;
      _currentRating = workId == null ? null : _repository?.getRating(workId);
    }
  }

  Future<void> _showRatingDialog() async {
    final workId = _workId;
    final repository = _repository;
    if (workId == null || repository == null) return;
    await showDialog(
      context: context,
      builder: (dialogContext) => _RatingSelectionDialog(
        initialRating: _currentRating,
        onSelected: (rating) async {
          if (rating == null) {
            await repository.removeRating(workId);
          } else {
            await repository.setRating(workId, rating);
          }
          if (mounted) {
            setState(() => _currentRating = rating);
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final canRate = _workId != null && _repository != null;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _ActionButton(
            icon: Icons.favorite_border,
            label: l10n.favorites,
            onTap: widget.onFavoriteTap,
            loading: widget.loadingFavorite,
          ),
          _ActionButton(
            icon: Icons.bookmark_border,
            label: widget.currentMarkStatus != null
                ? markStatusLabel(widget.currentMarkStatus!, l10n)
                : l10n.mark,
            onTap: widget.onMarkTap,
            loading: widget.loadingMark,
          ),
          _ActionButton(
            icon: _currentRating != null ? Icons.star : Icons.star_border,
            label: _currentRating != null
                ? '${l10n.rating} $_currentRating/5'
                : l10n.rating,
            onTap: canRate ? _showRatingDialog : null,
          ),
          _ActionButton(
            icon: Icons.recommend,
            label: widget.checkingRecommendations
                ? l10n.checking
                : (widget.hasRecommendations
                      ? l10n.similarWorks
                      : l10n.noSimilarWorks),
            onTap: widget.hasRecommendations
                ? widget.onRecommendationsTap
                : null,
            loading: widget.checkingRecommendations,
          ),
        ],
      ),
    );
  }
}

/// 星1〜5選択ダイアログ。評価済みの場合は解除ボタンも表示する。
class _RatingSelectionDialog extends StatefulWidget {
  final int? initialRating;
  final Future<void> Function(int? rating) onSelected;

  const _RatingSelectionDialog({
    required this.initialRating,
    required this.onSelected,
  });

  @override
  State<_RatingSelectionDialog> createState() => _RatingSelectionDialogState();
}

class _RatingSelectionDialogState extends State<_RatingSelectionDialog> {
  int? _selected;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialRating;
  }

  Future<void> _select(int? rating) async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _selected = rating;
    });
    await widget.onSelected(rating);
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    return AlertDialog(
      backgroundColor: colorScheme.surfaceContainerHigh,
      title: Text(
        l10n.rating_title,
        style: TextStyle(color: colorScheme.onSurface),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (index) {
              final value = index + 1;
              final filled = (_selected ?? 0) >= value;
              return IconButton(
                onPressed: _saving ? null : () => _select(value),
                icon: Icon(filled ? Icons.star : Icons.star_border),
                color: filled ? Colors.amber : null,
                tooltip: '$value',
              );
            }),
          ),
          if (widget.initialRating != null)
            TextButton(
              onPressed: _saving ? null : () => _select(null),
              child: Text(l10n.rating_clear),
            ),
        ],
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool loading;

  const _ActionButton({
    required this.icon,
    required this.label,
    this.onTap,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final disabled = onTap == null && !loading;
    
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (loading)
              SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: theme.colorScheme.primary,
                ),
              )
            else
              Icon(
                icon,
                color: disabled 
                    ? theme.colorScheme.onSurface.withValues(alpha: 0.38)
                    : null,
              ),
            const SizedBox(height: 4),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: disabled
                    ? theme.colorScheme.onSurface.withValues(alpha: 0.38)
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
