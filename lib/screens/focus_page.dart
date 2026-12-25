import 'dart:async';

import 'package:flutter/material.dart';

import '../core/app_locale.dart';
import '../core/app_store.dart';
import '../core/app_theme.dart';
import '../services/notice_service.dart';
import '../widgets/common_widgets.dart';

enum FocusMode { focus, shortBreak, longBreak }

class FocusPage extends StatefulWidget {
  final String? initialTaskTitle;
  final int? initialMinutes;

  const FocusPage({super.key, this.initialTaskTitle, this.initialMinutes});

  @override
  State<FocusPage> createState() => _FocusPageState();
}

class _FocusPageState extends State<FocusPage> with WidgetsBindingObserver {
  Timer? timer;
  FocusMode mode = FocusMode.focus;
  int totalSeconds = 25 * 60;
  int remaining = 25 * 60;
  bool running = false;
  bool finished = false;
  String? selectedTaskTitle;
  bool _handlingCompletion = false;

  String _modeKey(FocusMode m) => switch (m) {
        FocusMode.focus => 'focus',
        FocusMode.shortBreak => 'shortBreak',
        FocusMode.longBreak => 'longBreak',
      };

  FocusMode _modeFromKey(String? key) => switch (key) {
        'shortBreak' => FocusMode.shortBreak,
        'longBreak' => FocusMode.longBreak,
        _ => FocusMode.focus,
      };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final s = AppStore.instance;
    final completedWhileAway = s.reconcileFocusTimer();

    if (s.focusTimerRunning || completedWhileAway || s.focusTimerFinished) {
      mode = _modeFromKey(s.focusTimerMode);
      totalSeconds = s.focusTimerTotalSeconds > 0 ? s.focusTimerTotalSeconds : s.focusMinutes * 60;
      remaining = s.effectiveFocusRemainingSeconds();
      running = s.focusTimerRunning;
      finished = s.focusTimerFinished;
      selectedTaskTitle = widget.initialTaskTitle ?? s.focusTimerTaskTitle;
      if (completedWhileAway) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _finalizeCompletedSession());
      } else if (running) {
        _startTicker();
      }
    } else {
      final startMin = widget.initialMinutes ?? s.focusMinutes;
      totalSeconds = startMin * 60;
      remaining = totalSeconds;
      selectedTaskTitle = widget.initialTaskTitle;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _syncFromStore();
    } else if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      _persistSnapshot();
    }
  }

  Future<void> _persistSnapshot() async {
    final s = AppStore.instance;
    final endEpochMs = running
        ? (s.focusTimerEndEpochMs ?? (DateTime.now().millisecondsSinceEpoch + remaining * 1000))
        : null;
    await s.saveFocusTimerState(
      mode: _modeKey(mode),
      totalSeconds: totalSeconds,
      remainingSeconds: remaining,
      running: running,
      finished: finished,
      endEpochMs: endEpochMs,
      taskTitle: selectedTaskTitle,
    );
  }

  Future<void> _syncFromStore() async {
    final s = AppStore.instance;
    final completedWhileAway = s.reconcileFocusTimer();
    final nextRemaining = s.effectiveFocusRemainingSeconds();
    if (!mounted) return;
    setState(() {
      mode = _modeFromKey(s.focusTimerMode);
      totalSeconds = s.focusTimerTotalSeconds > 0 ? s.focusTimerTotalSeconds : totalSeconds;
      remaining = nextRemaining;
      running = s.focusTimerRunning;
      finished = s.focusTimerFinished;
      selectedTaskTitle = selectedTaskTitle ?? s.focusTimerTaskTitle;
    });
    if (completedWhileAway) {
      timer?.cancel();
      await _finalizeCompletedSession();
    } else if (running && timer == null) {
      _startTicker();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    timer?.cancel();
    super.dispose();
  }

  void _startTicker() {
    timer?.cancel();
    timer = Timer.periodic(const Duration(seconds: 1), (t) async {
      final s = AppStore.instance;
      final completed = s.reconcileFocusTimer();
      final nextRemaining = s.effectiveFocusRemainingSeconds();
      if (completed || nextRemaining <= 0) {
        t.cancel();
        timer = null;
        if (!mounted) return;
        setState(() {
          remaining = 0;
          running = false;
          finished = true;
        });
        await _finalizeCompletedSession();
      } else {
        if (mounted) {
          setState(() => remaining = nextRemaining);
        }
      }
    });
  }

  Future<void> _finalizeCompletedSession() async {
    if (_handlingCompletion) return;
    _handlingCompletion = true;
    try {
      final s = AppStore.instance;
      await s.saveFocusTimerState(
        mode: _modeKey(mode),
        totalSeconds: totalSeconds,
        remainingSeconds: 0,
        running: false,
        finished: true,
        endEpochMs: null,
        taskTitle: selectedTaskTitle,
      );
      triggerHaptic(strong: true);
      if (mode == FocusMode.focus) {
        final mins = (totalSeconds / 60).round().clamp(1, 240);
        final unlocked = await s.completeFocusSession(mins);
        if (mounted) {
          showRewardFeedback(
            context,
            tr(
              '${s.nickname} فخور بيك! خلصت $mins دقيقة تركيز 🎉',
              '${s.nickname} is proud of you! Finished $mins min of focus 🎉',
            ),
            unlocked: unlocked,
          );
        }
      } else if (mounted) {
        showRewardFeedback(
          context,
          tr('خلصت الراحة! يلا نرجع ننجز 💪', 'Break is over! Let us get back to work 💪'),
        );
      }
    } finally {
      _handlingCompletion = false;
    }
  }

  Future<void> _setMode(FocusMode next) async {
    timer?.cancel();
    timer = null;
    await NoticeService.instance.cancelFocusTimerReminder();
    final s = AppStore.instance;
    final mins = next == FocusMode.focus
        ? s.focusMinutes
        : next == FocusMode.shortBreak
            ? s.breakMinutes
            : 15;
    final nextTotal = mins * 60;
    setState(() {
      mode = next;
      running = false;
      finished = false;
      totalSeconds = nextTotal;
      remaining = nextTotal;
    });
    await s.saveFocusTimerState(
      mode: _modeKey(next),
      totalSeconds: nextTotal,
      remainingSeconds: nextTotal,
      running: false,
      finished: false,
      endEpochMs: null,
      taskTitle: selectedTaskTitle,
    );
  }

  Future<void> _setMinutes(int mins) async {
    timer?.cancel();
    timer = null;
    await NoticeService.instance.cancelFocusTimerReminder();
    final s = AppStore.instance;
    if (mode == FocusMode.focus) {
      s.focusMinutes = mins;
      await s.save(syncNotice: false);
    } else if (mode == FocusMode.shortBreak) {
      s.breakMinutes = mins;
      await s.save(syncNotice: false);
    }
    final nextTotal = mins * 60;
    setState(() {
      running = false;
      finished = false;
      totalSeconds = nextTotal;
      remaining = nextTotal;
    });
    await s.saveFocusTimerState(
      mode: _modeKey(mode),
      totalSeconds: nextTotal,
      remainingSeconds: nextTotal,
      running: false,
      finished: false,
      endEpochMs: null,
      taskTitle: selectedTaskTitle,
    );
  }

  Future<void> _toggleStartPause() async {
    final s = AppStore.instance;
    if (running) {
      timer?.cancel();
      timer = null;
      await NoticeService.instance.cancelFocusTimerReminder();
      triggerHaptic();
      setState(() => running = false);
      await s.saveFocusTimerState(
        mode: _modeKey(mode),
        totalSeconds: totalSeconds,
        remainingSeconds: remaining,
        running: false,
        finished: false,
        endEpochMs: null,
        taskTitle: selectedTaskTitle,
      );
      return;
    }

    final startRemaining = remaining <= 0 ? totalSeconds : remaining;
    final endAt = DateTime.now().add(Duration(seconds: startRemaining));
    triggerHaptic(strong: true);
    setState(() {
      remaining = startRemaining;
      running = true;
      finished = false;
    });
    await s.saveFocusTimerState(
      mode: _modeKey(mode),
      totalSeconds: totalSeconds,
      remainingSeconds: startRemaining,
      running: true,
      finished: false,
      endEpochMs: endAt.millisecondsSinceEpoch,
      taskTitle: selectedTaskTitle,
    );
    await NoticeService.instance.scheduleFocusTimerReminder(
      endAt,
      isFocusSession: mode == FocusMode.focus,
      taskTitle: selectedTaskTitle,
    );
    _startTicker();
  }

  Future<void> _reset() async {
    timer?.cancel();
    timer = null;
    await NoticeService.instance.cancelFocusTimerReminder();
    triggerHaptic();
    setState(() {
      running = false;
      finished = false;
      remaining = totalSeconds;
    });
    await AppStore.instance.saveFocusTimerState(
      mode: _modeKey(mode),
      totalSeconds: totalSeconds,
      remainingSeconds: totalSeconds,
      running: false,
      finished: false,
      endEpochMs: null,
      taskTitle: selectedTaskTitle,
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStore.instance;
    final p = context.palette;
    final progress = totalSeconds == 0 ? 0.0 : (1 - (remaining / totalSeconds)).clamp(0.0, 1.0);
    final ringColor = mode == FocusMode.focus
        ? p.accent
        : mode == FocusMode.shortBreak
            ? p.success
            : const Color(0xFF38BDF8);
    final mm = (remaining ~/ 60).toString().padLeft(2, '0');
    final ss = (remaining % 60).toString().padLeft(2, '0');

    return Scaffold(
      appBar: AppBar(
        title: Text(
          tr('استوديو التركيز', 'Focus Studio'),
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 40),
        children: [
          SegmentedButton<FocusMode>(
            segments: [
              ButtonSegment(value: FocusMode.focus, label: Text(tr('تركيز', 'Focus'))),
              ButtonSegment(value: FocusMode.shortBreak, label: Text(tr('راحة', 'Short'))),
              ButtonSegment(value: FocusMode.longBreak, label: Text(tr('طويلة', 'Long'))),
            ],
            selected: {mode},
            onSelectionChanged: running ? null : (v) => _setMode(v.first),
          ),
          const SizedBox(height: 18),

          if (selectedTaskTitle != null && selectedTaskTitle!.isNotEmpty)
            Center(
              child: Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: p.panel,
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: p.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.track_changes_rounded, size: 16, color: p.accent),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        selectedTaskTitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5),
                      ),
                    ),
                    const SizedBox(width: 4),
                    InkWell(
                      onTap: () => setState(() => selectedTaskTitle = null),
                      child: Icon(Icons.close_rounded, size: 15, color: p.muted),
                    ),
                  ],
                ),
              ),
            ),

          Center(
            child: CircularProgressRing(
              progress: progress,
              size: 256,
              strokeWidth: 12,
              color: ringColor,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    mode == FocusMode.focus
                        ? tr('${s.nickname} معاك في التركيز 🎯', '${s.nickname} is locking in with you 🎯')
                        : mode == FocusMode.shortBreak
                            ? tr('راحة قصيرة ☕', 'Short break ☕')
                            : tr('راحة طويلة 🌿', 'Long break 🌿'),
                    style: TextStyle(color: p.muted, fontSize: 13.5, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$mm:$ss',
                    style: const TextStyle(
                      fontSize: 52,
                      fontWeight: FontWeight.w900,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  if (finished)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: BadgePill(
                        label: mode == FocusMode.focus
                            ? tr('جلسة مكتملة! 🌟', 'Session complete! 🌟')
                            : tr('خلصت الراحة!', 'Break complete!'),
                        color: p.success,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 26),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: ringColor,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                ),
                onPressed: _toggleStartPause,
                icon: Icon(running ? Icons.pause_rounded : Icons.play_arrow_rounded),
                label: Text(
                  running
                      ? tr('إيقاف مؤقت', 'Pause')
                      : remaining < totalSeconds && remaining > 0
                          ? tr('كمّل', 'Resume')
                          : tr('ابدأ', 'Start'),
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                ),
                onPressed: _reset,
                icon: const Icon(Icons.replay_rounded),
                label: Text(tr('إعادة', 'Reset')),
              ),
            ],
          ),
          const SizedBox(height: 26),

          if (mode == FocusMode.focus) ...[
            Text(
              tr('اختيار سريع للمدة', 'Quick duration'),
              style: TextStyle(color: p.muted, fontSize: 12.5, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [15, 25, 45, 60].map((m) {
                final selected = (totalSeconds ~/ 60) == m;
                return ChoiceChip(
                  label: Text(tr('$m دقيقة', '$m min')),
                  selected: selected,
                  onSelected: running ? null : (_) => _setMinutes(m),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            Text(
              tr('ضبط دقيق: ${totalSeconds ~/ 60} دقيقة', 'Fine tune: ${totalSeconds ~/ 60} min'),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            Slider(
              value: (totalSeconds ~/ 60).toDouble().clamp(5, 90),
              min: 5,
              max: 90,
              divisions: 17,
              activeColor: ringColor,
              onChanged: running ? null : (v) => _setMinutes(v.round()),
            ),
          ],

          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  icon: Icons.today_rounded,
                  title: tr('تركيز اليوم', 'Today Focus'),
                  value: tr('${s.focusMinutesToday} د', '${s.focusMinutesToday}m'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatCard(
                  icon: Icons.local_fire_department_rounded,
                  title: tr('إجمالي الجلسات', 'Total Sessions'),
                  value: '${s.focusSessionsTotal}',
                  iconColor: p.warning,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
