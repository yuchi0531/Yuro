import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:asmrapp/core/audio/models/play_mode.dart';
import 'package:asmrapp/l10n/app_localizations.dart';
import 'package:asmrapp/presentation/viewmodels/player_viewmodel.dart';

class PlayerControls extends StatelessWidget {
  const PlayerControls({super.key});

  IconData _modeIcon(PlayMode mode) {
    switch (mode) {
      case PlayMode.single:
        return Icons.repeat_one;
      case PlayMode.loop:
        return Icons.repeat;
      case PlayMode.sequence:
        return Icons.playlist_play;
    }
  }

  String _modeTooltip(BuildContext context, PlayMode mode) {
    final l10n = AppLocalizations.of(context);
    switch (mode) {
      case PlayMode.single:
        return l10n.mode_single;
      case PlayMode.loop:
        return l10n.mode_loop;
      case PlayMode.sequence:
        return l10n.mode_sequence;
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = GetIt.I<PlayerViewModel>();

    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              iconSize: 28,
              tooltip: _modeTooltip(context, viewModel.playMode),
              icon: Icon(_modeIcon(viewModel.playMode)),
              onPressed: viewModel.cyclePlayMode,
            ),
            const SizedBox(width: 8),
            IconButton(
              iconSize: 32,
              icon: const Icon(Icons.skip_previous),
              onPressed: viewModel.previous,
            ),
            const SizedBox(width: 16),
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Theme.of(context).primaryColor,
              ),
              child: IconButton(
                iconSize: 32,
                color: Colors.white,
                icon: Icon(
                  viewModel.isPlaying ? Icons.pause : Icons.play_arrow,
                ),
                onPressed: viewModel.playPause,
              ),
            ),
            const SizedBox(width: 16),
            IconButton(
              iconSize: 32,
              icon: const Icon(Icons.skip_next),
              onPressed: viewModel.next,
            ),
          ],
        );
      },
    );
  }
}
