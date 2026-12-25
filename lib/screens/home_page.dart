import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/app_locale.dart';
import '../core/app_store.dart';
import '../core/app_theme.dart';
import '../core/chick_phrases.dart';
import '../widgets/common_widgets.dart';
import 'exams_page.dart';
import 'flashcards_page.dart';
import 'focus_page.dart';
import 'notes_page.dart';
import 'tasks_page.dart';

class HomePage extends StatelessWidget {
  final VoidCallback? onOpenTasksTab;
  const HomePage({super.key, this.onOpenTasksTab});

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'صباح الخير';
    if (hour < 18) return 'مساء النشاط';
    return 'ليل التركيز';
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStore.instance;
    final p = context.palette;
    final today = DateFormat('EEEE، d MMMM', 'ar').format(DateTime.now());
    final done = s.completedTasksCount;
    final doneToday = s.completedTodayCount;
    final pendingTasks = s.tasks.where((t) => t['done'] != true).toList();
    final nextExam = s.nextUpcomingExam;
    final challengeClaimed = s.dailyChallengeClaimed;
    final challengeProgress = (doneToday / 3).clamp(0.0, 1.0);

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 110),
      children: [
        // Futuristic Header
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: p.success,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(color: p.success.withValues(alpha: 0.8), blurRadius: 8),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${s.nickname} • ONLINE',
                        style: TextStyle(
                          color: p.secondaryAccent,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    tr('أهلاً يا ${s.userName} 👋', 'Hey ${s.userName} 👋'),
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
                  ),
                  Text(
                    '${_greeting()} • $today',
                    style: TextStyle(color: p.muted, fontSize: 12),
                  ),
                ],
              ),
            ),
            AvatarWithWear(
              avatarId: s.selectedAvatar,
              wearId: s.equippedWear,
              size: 54,
            ),
          ],
        ),
        const SizedBox(height: 18),

        // Holographic Hero Progress Card
        GlassCard(
          padding: const EdgeInsets.all(18),
          radius: 26,
          borderColor: p.accent.withValues(alpha: 0.4),
          child: Row(
            children: [
              CircularProgressRing(
                progress: s.dailyGoalProgress,
                size: 92,
                strokeWidth: 8.5,
                color: p.accent,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${(s.dailyGoalProgress * 100).round()}%',
                      style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
                    ),
                    Text('هدف اليوم', style: TextStyle(fontSize: 9.5, color: p.muted)),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            tr('يلا ننجز مع ${s.nickname}!', 'Let\'s go with ${s.nickname}!'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w900),
                          ),
                        ),
                        if (s.studyStreak > 0)
                          BadgePill(label: '🔥 ${s.studyStreak}', color: p.warning),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'ركزت ${s.focusMinutesToday} من ${s.dailyGoal} دقيقة النهارده.',
                      style: const TextStyle(color: Colors.white70, fontSize: 12.5),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Text(
                          'LVL ${s.level}',
                          style: TextStyle(
                            color: p.accent,
                            fontWeight: FontWeight.w900,
                            fontSize: 11.5,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${s.xp}/${s.xpForNextLevel} XP',
                          style: TextStyle(color: p.muted, fontSize: 11),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: s.levelProgress,
                        minHeight: 7,
                        color: p.accent,
                        backgroundColor: Colors.white.withValues(alpha: 0.1),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        // Live Chick Mood Message
        const SizedBox(height: 12),
        GlassCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          radius: 18,
          blur: false,
          borderColor: p.secondaryAccent.withValues(alpha: 0.36),
          child: Row(
            children: [
              const Text('🐥', style: TextStyle(fontSize: 24)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ChickPhrases.buddyName(s),
                      style: TextStyle(
                        color: p.secondaryAccent,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      ChickPhrases.smartDailyMessage(s),
                      style: const TextStyle(fontSize: 12.5, height: 1.4, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        // 2x2 Futuristic KPI Deck
        Row(
          children: [
            Expanded(
              child: StatCard(
                icon: Icons.check_circle_rounded,
                title: tr('المهام المنجزة', 'Tasks Done'),
                value: '$done/${s.tasks.length}',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: StatCard(
                icon: Icons.monetization_on_rounded,
                title: 'D7 Coins',
                value: '${s.coins}',
                iconColor: p.warning,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: StatCard(
                icon: Icons.timer_rounded,
                title: tr('تركيز النهارده', 'Focus Today'),
                value: '${s.focusMinutesToday} د',
                iconColor: p.secondaryAccent,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: StatCard(
                icon: Icons.local_fire_department_rounded,
                title: tr('الستريك', 'Streak'),
                value: '${s.studyStreak} يوم',
                subtitle: s.bestStreak > 0 ? 'الأفضل: ${s.bestStreak}' : null,
                iconColor: p.danger,
              ),
            ),
          ],
        ),

        // Upcoming Exam Module
        if (nextExam != null) ...[
          const SizedBox(height: 14),
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ExamsPage()),
            ),
            child: GlassCard(
              padding: const EdgeInsets.all(14),
              radius: 20,
              blur: false,
              borderColor: s.examDaysRemaining(nextExam) <= 3
                  ? p.danger.withValues(alpha: 0.55)
                  : p.warning.withValues(alpha: 0.4),
              child: Row(
                children: [
                  Icon(
                    Icons.school_rounded,
                    color: s.examDaysRemaining(nextExam) <= 3 ? p.danger : p.warning,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'امتحان جاي: ${nextExam['title']}',
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
                        ),
                        Text(
                          '${s.nickname} بيفكّرك • ${nextExam['date']}',
                          style: TextStyle(color: p.muted, fontSize: 11.5),
                        ),
                      ],
                    ),
                  ),
                  BadgePill(
                    label: s.examDaysRemaining(nextExam) == 0
                        ? 'النهارده!'
                        : s.examDaysRemaining(nextExam) == 1
                            ? 'بكرة!'
                            : 'باقي ${s.examDaysRemaining(nextExam)} يوم',
                    color: s.examDaysRemaining(nextExam) <= 3 ? p.danger : p.warning,
                  ),
                ],
              ),
            ),
          ),
        ],

        // Daily Challenge Glass Module
        const SizedBox(height: 14),
        GlassCard(
          padding: const EdgeInsets.all(14),
          radius: 20,
          blur: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('🏆 تحدي ${s.nickname} اليومي', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                  const Spacer(),
                  Text(
                    challengeClaimed ? 'تم الاستلام ✅' : '$doneToday/3 مهام',
                    style: TextStyle(
                      color: challengeClaimed ? p.success : p.accent,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'أنجز 3 مهام النهارده واكسب 25 Coins و35 XP.',
                style: TextStyle(color: p.muted, fontSize: 12),
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: challengeProgress,
                  minHeight: 7,
                  color: challengeClaimed ? p.success : p.accent,
                  backgroundColor: Colors.white.withValues(alpha: 0.1),
                ),
              ),
              if (!challengeClaimed && doneToday >= 3) ...[
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () async {
                      triggerHaptic(strong: true);
                      final ok = await s.claimDailyChallenge();
                      if (ok && context.mounted) {
                        showRewardFeedback(
                          context,
                          '${s.nickname} فخور بيك! استلمت 25 Coins و35 XP 🏆',
                        );
                      }
                    },
                    icon: const Icon(Icons.card_giftcard_rounded, size: 18),
                    label: const Text('استلام مكافأة التحدي'),
                  ),
                ),
              ],
            ],
          ),
        ),

        // Quick Command Deck
        const SizedBox(height: 20),
        SectionTitle(tr('أوامر سريعة', 'Quick Actions')),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            QuickAction('مهمة جديدة', Icons.add_task_rounded, () => showTaskDialog(context)),
            QuickAction(
              'تركيز مع ${s.nickname}',
              Icons.timer_rounded,
              () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FocusPage())),
            ),
            QuickAction(
              'ملاحظة',
              Icons.edit_note_rounded,
              () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotesPage())),
            ),
            QuickAction(
              'مراجعة الكروت',
              Icons.style_rounded,
              () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FlashcardsPage())),
            ),
          ],
        ),

        // Pending Tasks Preview
        const SizedBox(height: 20),
        SectionTitle(
          'مهام مستنياك',
          action: 'كل المهام (${pendingTasks.length})',
          onTap: () {
            if (onOpenTasksTab != null) {
              onOpenTasksTab!();
            } else {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const TasksPage()));
            }
          },
        ),
        if (pendingTasks.isEmpty)
          EmptyHint(
            'مفيش مهام معلقة دلوقتي. ${s.nickname} مستنيك تضيف أول هدف! 🎯',
            actionLabel: 'إضافة مهمة',
            onAction: () => showTaskDialog(context),
          )
        else
          ...pendingTasks.take(4).map((t) => TaskTile(task: t, detailed: true)),
      ],
    );
  }
}
