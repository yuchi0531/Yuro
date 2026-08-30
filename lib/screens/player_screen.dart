import 'package:asmrapp/core/platform/lyric_overlay_manager.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:asmrapp/presentation/viewmodels/player_viewmodel.dart';
import 'package:asmrapp/widgets/player/player_controls.dart';
import 'package:asmrapp/widgets/player/player_progress.dart';
import 'package:asmrapp/widgets/player/player_cover.dart';
import 'package:asmrapp/screens/detail_screen.dart';
import 'package:asmrapp/widgets/lyrics/components/player_lyric_view.dart';
import 'package:asmrapp/widgets/player/player_work_info.dart';
import 'package:asmrapp/core/platform/wakelock_controller.dart';
import 'package:asmrapp/l10n/app_localizations.dart';

class PlayerScreen extends StatefulWidget {
  const PlayerScreen({super.key});

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  bool _showLyrics = false;
  bool _canSwitchView = true;
  late final PlayerViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = GetIt.I<PlayerViewModel>();
  }

  Widget _buildContent() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      switchInCurve: Curves.easeOutQuart,
      switchOutCurve: Curves.easeInQuart,
      transitionBuilder: (Widget child, Animation<double> animation) {
        final isLyrics = (child as dynamic).key == const ValueKey('lyrics');
        
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: Offset(0, isLyrics ? 0.1 : -0.1),
              end: Offset.zero,
            ).animate(animation),
            child: ScaleTransition(
              scale: Tween<double>(
                begin: 0.95,
                end: 1.0,
              ).animate(animation),
              child: child,
            ),
          ),
        );
      },
      layoutBuilder: (currentChild, previousChildren) {
        return Stack(
          alignment: Alignment.center,
          children: <Widget>[
            ...previousChildren,
            if (currentChild != null) currentChild,
          ],
        );
      },
      child: _showLyrics
          ? LayoutBuilder(
              key: const ValueKey('lyrics'),
              builder: (context, constraints) {
                return PlayerLyricView(
                  onScrollStateChanged: (canSwitch) {
                    setState(() {
                      _canSwitchView = canSwitch;
                    });
                  },
                );
              },
            )
          : ListenableBuilder(
              listenable: _viewModel,
              builder: (context, _) {
                final l10n = AppLocalizations.of(context);
                return Column(
                  key: const ValueKey('cover'),
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 32),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Hero(
                        tag: 'mini-player-cover',
                        child: PlayerCover(
                          coverUrl: _viewModel.currentTrackInfo?.coverUrl,
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Column(
                        children: [
                          Hero(
                            tag: 'player-title',
                            child: Material(
                              color: Colors.transparent,
                              child: Text(
                                _viewModel.currentTrackInfo?.title ?? l10n.notPlaying,
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          if (_viewModel.currentTrackInfo?.artist != null)
                            Text(
                              _viewModel.currentTrackInfo!.artist,
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface
                                        .withValues(alpha: 0.7),
                                  ),
                              textAlign: TextAlign.center,
                            ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    PlayerWorkInfo(context: _viewModel.currentContext),
                  ],
                );
              },
            ),
    );
  }

  void _showSpeedDialog(BuildContext context) {
    final viewModel = _viewModel;
    showModalBottomSheet<void>(
      context: context,
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  l10n.playbackSpeed,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              for (final speed in const [0.5, 0.75, 1.0, 1.25, 1.5, 2.0, 3.0])
                ListTile(
                  title: Text('${speed}x'),
                  trailing: viewModel.speed == speed ? const Icon(Icons.check) : null,
                  onTap: () {
                    viewModel.setSpeed(speed);
                    Navigator.of(context).pop();
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  void _showSleepTimerDialog(BuildContext context) {
    final viewModel = _viewModel;
    showModalBottomSheet<void>(
      context: context,
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  l10n.sleepTimer,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              ListTile(
                title: Text(l10n.sleepOff),
                leading: const Icon(Icons.stop),
                onTap: () {
                  viewModel.cancelSleepTimer();
                  Navigator.of(context).pop();
                },
              ),
              for (final minutes in const [15, 30, 60])
                ListTile(
                  title: Text(l10n.sleepMinutes(minutes)),
                  leading: const Icon(Icons.timer_outlined),
                  trailing: viewModel.sleepRemainingSeconds == minutes * 60 ? const Icon(Icons.check) : null,
                  onTap: () {
                    viewModel.setSleepTimer(Duration(minutes: minutes));
                    Navigator.of(context).pop();
                  },
                ),
              ListTile(
                title: Text(l10n.sleepUntilTrackEnd),
                leading: const Icon(Icons.music_note),
                onTap: () {
                  viewModel.setSleepAtTrackEnd();
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatRemaining(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final lyricManager = GetIt.I<LyricOverlayManager>();
    final wakeLockController = GetIt.I<WakeLockController>();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.expand_more),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              final currentWork = _viewModel.currentContext?.work;
              if (currentWork != null) {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => DetailScreen(
                      work: currentWork,
                      fromPlayer: true,
                    ),
                  ),
                );
              }
            },
          ),
          IconButton(
            icon: Icon(
              lyricManager.isShowing ? Icons.lyrics : Icons.lyrics_outlined,
            ),
            onPressed: () => lyricManager.toggle(context),
          ),
          ListenableBuilder(
            listenable: _viewModel,
            builder: (context, _) {
              final l10n = AppLocalizations.of(context);
              final speed = _viewModel.speed;
              return IconButton(
                icon: Text('${speed.toStringAsFixed(1)}x', style: const TextStyle(fontSize: 14)),
                tooltip: l10n.playbackSpeed,
                onPressed: () => _showSpeedDialog(context),
              );
            },
          ),
          ListenableBuilder(
            listenable: _viewModel,
            builder: (context, _) {
              final l10n = AppLocalizations.of(context);
              return IconButton(
                icon: Icon(
                  _viewModel.isSleepTimerActive ? Icons.bedtime : Icons.bedtime_outlined,
                  color: _viewModel.isSleepTimerActive ? Theme.of(context).colorScheme.primary : null,
                ),
                tooltip: _viewModel.isSleepTimerActive
                    ? l10n.sleepTimerRemaining(_formatRemaining(_viewModel.sleepRemainingSeconds ?? 0))
                    : l10n.sleepTimer,
                onPressed: () => _showSleepTimerDialog(context),
              );
            },
          ),
          ListenableBuilder(
            listenable: wakeLockController,
            builder: (context, _) {
              final l10n = AppLocalizations.of(context);
              return IconButton(
                icon: Icon(
                  wakeLockController.enabled 
                    ? Icons.lightbulb
                    : Icons.lightbulb_outline,
                ),
                tooltip: wakeLockController.enabled ? l10n.wakeLockOff : l10n.wakeLockOn,
                onPressed: () => wakeLockController.toggle(),
              );
            },
          ),
        ],
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () {
                  if (_canSwitchView) {
                    setState(() {
                      _showLyrics = !_showLyrics;
                    });
                  }
                },
                behavior: HitTestBehavior.opaque,
                child: _buildContent(),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 32),
              child: const Column(
                children: [
                  PlayerProgress(),
                  SizedBox(height: 8),
                  SizedBox(height: 8),
                  PlayerControls(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
