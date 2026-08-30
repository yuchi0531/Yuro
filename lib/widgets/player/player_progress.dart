import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:asmrapp/presentation/viewmodels/player_viewmodel.dart';
import 'package:asmrapp/l10n/app_localizations.dart';

class PlayerProgress extends StatelessWidget {
  const PlayerProgress({super.key});

  String _formatDuration(Duration? duration) {
    if (duration == null) return '--:--';
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    return '$twoDigitMinutes:$twoDigitSeconds';
  }

  double _ensureValueInRange(double value, double min, double max) {
    if (value < min) return min;
    if (value > max) return max;
    return value;
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = GetIt.I<PlayerViewModel>();
    
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(
            children: [
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 2,
                  thumbShape: const RoundSliderThumbShape(
                    enabledThumbRadius: 6,
                  ),
                ),
                child: Slider(
                  value: _ensureValueInRange(
                    viewModel.position?.inMilliseconds.toDouble() ?? 0,
                    0,
                    viewModel.duration?.inMilliseconds.toDouble() ?? 1
                  ),
                  min: 0,
                  max: viewModel.duration?.inMilliseconds.toDouble() ?? 1,
                  onChanged: (value) {
                    viewModel.seek(Duration(milliseconds: value.round()));
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _formatDuration(viewModel.position),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                      ),
                    ),
                    Text(
                      _formatDuration(viewModel.duration),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
              // ABリピートコントロール
              Align(
                alignment: Alignment.center,
                child: PopupMenuButton<String>(
                  tooltip: AppLocalizations.of(context).abRepeat,
                  icon: Icon(
                    viewModel.isRepeatActive ? Icons.repeat_on : Icons.repeat,
                    size: 20,
                    color: viewModel.isRepeatActive
                        ? Theme.of(context).colorScheme.primary
                        : viewModel.repeatStart != null
                            ? Theme.of(context).colorScheme.outline
                            : null,
                  ),
                  onSelected: (value) {
                    switch (value) {
                      case 'A':
                        viewModel.setRepeatPointA();
                      case 'B':
                        viewModel.setRepeatPointB();
                      case 'clear':
                        viewModel.clearRepeat();
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem<String>(
                      value: 'A',
                      child: Text(AppLocalizations.of(context).setPointA),
                    ),
                    PopupMenuItem<String>(
                      value: 'B',
                      enabled: viewModel.repeatStart != null,
                      child: Text(AppLocalizations.of(context).setPointB),
                    ),
                    PopupMenuItem<String>(
                      value: 'clear',
                      enabled: viewModel.isRepeatActive,
                      child: Text(AppLocalizations.of(context).clearRepeat),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
} 