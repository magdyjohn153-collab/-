import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/app_store.dart';
import '../core/app_theme.dart';
import '../widgets/common_widgets.dart';

class StatsPage extends StatefulWidget {
  const StatsPage({super.key});
  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  String chartMode = 'focus';

  @override
  Widget build(BuildContext context) {
    final s = AppStore.instance;
    final p = context.palette;
    final done = s.completedTasksCount;
    final total = s.tasks.length;
    final completedMins = s.tasks
        .where((t) => t['done'] == true)
        .fold<int>(0, (a, t) => a + ((t['minutes'] as num?)?.toInt() ?? 0));

    final now = DateTime.now();
    final labels = <String>[];
    final values = <int>[];
    for (var i = 6; i >= 0; i--) {
      final d = now.subtract(Duration(days: i));
      final key = dateKeyOf(d);
      labels.add(DateFormat('E', 'ar').format(d));
      values.add(
        chartMode == 'focus'
            ? (s.dailyFocusMinutes[key] ?? 0)
            : (s.dailyTasksDone[key] ?? 0),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('إحصائياتي وإنجازاتي', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 48),
        children: [
          // Level Banner
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [p.panelAlt, p.panel]),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: p.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    AvatarWithWear(
                      avatarId: s.selectedAvatar,
                      wearId: s.equippedWear,
                      size: 54,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'المستوى ${s.level} • ${s.userName}',
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                          ),
                          Text(
                            '${s.xp} / ${s.xpForNextLevel} XP للمستوى الجاي',
                            style: TextStyle(color: p.muted, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    BadgePill(label: '🔥 ${s.studyStreak}', color: p.warning),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: s.levelProgress,
                    minHeight: 8,
                    color: p.accent,
                    backgroundColor: Colors.white12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Weekly Chart Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: p.panel,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: Colors.white10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text('نشاط آخر 7 أيام', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                    const Spacer(),
                    SegmentedButton<String>(
                      style: SegmentedButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                      ),
                      segments: const [
                        ButtonSegment(value: 'focus', label: Text('تركيز')),
                        ButtonSegment(value: 'tasks', label: Text('مهام')),
                      ],
                      selected: {chartMode},
                      onSelectionChanged: (v) => setState(() => chartMode = v.first),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                WeeklyBarChart(
                  values: values,
                  labels: labels,
                  unit: chartMode == 'focus' ? 'د' : '',
                  barColor: chartMode == 'focus' ? p.accent : p.success,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // KPI Grid
          Row(
            children: [
              Expanded(
                child: StatCard(
                  icon: Icons.task_alt_rounded,
                  title: 'إنجاز المهام',
                  value: '$done/$total',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatCard(
                  icon: Icons.timer_rounded,
                  title: 'دقائق التركيز',
                  value: '${s.focusMinutesTotal} د',
                  iconColor: const Color(0xFF38BDF8),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  icon: Icons.hourglass_bottom_rounded,
                  title: 'وقت المهام المنجزة',
                  value: '$completedMins د',
                  iconColor: p.success,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatCard(
                  icon: Icons.local_fire_department_rounded,
                  title: 'أفضل ستريك',
                  value: '${s.bestStreak} يوم',
                  iconColor: p.danger,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Achievements Section
          SectionTitle('الشارات والإنجازات (${s.achievements.length}/${allAchievements.length})'),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 1.35,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemCount: allAchievements.length,
            itemBuilder: (_, i) {
              final a = allAchievements[i];
              final unlocked = s.achievements.contains(a.id);
              return Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: unlocked ? p.panelAlt : p.panel,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: unlocked ? p.warning.withValues(alpha: 0.5) : Colors.white10,
                  ),
                ),
                child: Opacity(
                  opacity: unlocked ? 1.0 : 0.45,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Text(a.icon, style: const TextStyle(fontSize: 22)),
                          const Spacer(),
                          Icon(
                            unlocked ? Icons.verified_rounded : Icons.lock_outline_rounded,
                            size: 16,
                            color: unlocked ? p.warning : p.muted,
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            a.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
                          ),
                          Text(
                            a.description,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: p.muted, fontSize: 10.5),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
