import 'package:flutter/material.dart';

import '../core/app_store.dart';
import '../core/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'tasks_page.dart';

class PlannerPage extends StatefulWidget {
  const PlannerPage({super.key});
  @override
  State<PlannerPage> createState() => _PlannerPageState();
}

class _PlannerPageState extends State<PlannerPage> {
  int hours = 3;
  int days = 5;

  Future<void> _generatePlan() async {
    final s = AppStore.instance;
    final pending = s.tasks.where((t) => t['done'] != true).toList();
    if (pending.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('ضيف مهام الأول عشان ${s.nickname} يرتبلك خطتك!')),
      );
      return;
    }

    int priorityRank(String p) =>
        const {'عاجلة': 0, 'عالية': 1, 'عادية': 2, 'منخفضة': 3}[p] ?? 2;

    final sorted = [...pending]..sort((a, b) {
        final aDue = (a['due'] ?? '').toString();
        final bDue = (b['due'] ?? '').toString();
        if (aDue.isNotEmpty && bDue.isNotEmpty) {
          final cmp = aDue.compareTo(bDue);
          if (cmp != 0) return cmp;
        } else if (aDue.isNotEmpty) {
          return -1;
        } else if (bDue.isNotEmpty) {
          return 1;
        }
        final pr = priorityRank((a['priority'] ?? 'عادية').toString())
            .compareTo(priorityRank((b['priority'] ?? 'عادية').toString()));
        if (pr != 0) return pr;
        return (a['difficulty'] == 'صعبة' ? 0 : 1)
            .compareTo(b['difficulty'] == 'صعبة' ? 0 : 1);
      });

    final buckets = List.generate(days, (_) => <String>[]);
    final loads = List<int>.filled(days, 0);
    for (final task in sorted) {
      final mins = (task['minutes'] as num?)?.toInt() ?? 30;
      var target = 0;
      for (var i = 1; i < days; i++) {
        if (loads[i] < loads[target]) target = i;
      }
      buckets[target].add(task['id'].toString());
      loads[target] += mins;
    }

    s.savedPlan
      ..clear()
      ..addAll(List.generate(days, (i) {
        return {
          'day': i + 1,
          'load': loads[i],
          'capacity': hours * 60,
          'taskIds': buckets[i],
        };
      }));
    triggerHaptic(strong: true);
    await s.save();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStore.instance;
    final p = context.palette;
    final pending = s.tasks.where((t) => t['done'] != true).toList();
    final total = pending.fold<int>(0, (a, t) => a + ((t['minutes'] as num?)?.toInt() ?? 30));
    final capacity = hours * 60 * days;
    final ratio = capacity == 0 ? 0.0 : (total / capacity).clamp(0.0, 1.0);
    final overloaded = total > capacity;

    return Scaffold(
      appBar: AppBar(
        title: const Text('ظبّطلي دنيتي ✨', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          if (s.savedPlan.isNotEmpty)
            IconButton(
              tooltip: 'مسح الخطة',
              onPressed: () async {
                s.savedPlan.clear();
                await s.save();
                setState(() {});
              },
              icon: const Icon(Icons.delete_sweep_rounded),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 110),
        children: [
          Text(
            'خلّي ${s.nickname} يرتبلك المذاكرة حسب المواعيد والأولوية والصعوبة ووقتك الحقيقي.',
            style: TextStyle(color: p.muted, fontSize: 13),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: p.panel,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: p.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text('ساعات المذاكرة يومياً', style: TextStyle(fontWeight: FontWeight.w700)),
                    const Spacer(),
                    BadgePill(label: '$hours ساعة', color: p.accent),
                  ],
                ),
                Slider(
                  value: hours.toDouble(),
                  min: 1,
                  max: 12,
                  divisions: 11,
                  activeColor: p.accent,
                  onChanged: (v) => setState(() => hours = v.round()),
                ),
                Row(
                  children: [
                    const Text('الأيام المتاحة', style: TextStyle(fontWeight: FontWeight.w700)),
                    const Spacer(),
                    BadgePill(label: '$days يوم', color: const Color(0xFF38BDF8)),
                  ],
                ),
                Slider(
                  value: days.toDouble(),
                  min: 1,
                  max: 30,
                  divisions: 29,
                  activeColor: const Color(0xFF38BDF8),
                  onChanged: (v) => setState(() => days = v.round()),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text('المطلوب: $total دقيقة', style: const TextStyle(fontWeight: FontWeight.w600)),
                    const Spacer(),
                    Text('المتاح: $capacity دقيقة', style: TextStyle(color: p.muted)),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: ratio,
                    minHeight: 8,
                    color: overloaded ? p.danger : p.accent,
                    backgroundColor: Colors.white12,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  overloaded
                      ? '⚠️ الحمل أكبر من الوقت المتاح بـ ${total - capacity} دقيقة. زوّد الأيام أو الساعات.'
                      : '✅ الوقت مناسب ولسه عندك ${capacity - total} دقيقة مرونة ومراجعة.',
                  style: TextStyle(
                    color: overloaded ? p.danger : p.success,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _generatePlan,
                  icon: const Icon(Icons.auto_awesome_rounded),
                  label: Text(s.savedPlan.isEmpty ? 'اعمل خطتي' : 'تحديث الخطة'),
                ),
              ),
              const SizedBox(width: 10),
              OutlinedButton.icon(
                onPressed: () => showTaskDialog(context),
                icon: const Icon(Icons.add_rounded),
                label: const Text('مهمة'),
              ),
            ],
          ),
          const SizedBox(height: 18),
          if (s.savedPlan.isEmpty)
            const EmptyHint(
              'دوس "اعمل خطتي" وهوزعلك مهامك على الأيام مع حفظ الخطة تلقائياً.',
              emoji: '🧠',
            )
          else ...[
            const SectionTitle('خطتك المحفوظة'),
            ...s.savedPlan.map((dayMap) {
              final dayNum = (dayMap['day'] as num?)?.toInt() ?? 1;
              final dayCap = (dayMap['capacity'] as num?)?.toInt() ?? (hours * 60);
              final taskIds = ((dayMap['taskIds'] as List?) ?? []).map((e) => e.toString()).toList();
              final dayTasks = s.tasks.where((t) => taskIds.contains(t['id'].toString())).toList();
              final load = dayTasks.fold<int>(0, (a, t) => a + ((t['minutes'] as num?)?.toInt() ?? 30));
              final doneInDay = dayTasks.where((t) => t['done'] == true).length;
              final dayRatio = dayCap <= 0 ? 0.0 : (load / dayCap).clamp(0.0, 1.0);
              final isOver = load > dayCap;

              return Card(
                color: p.panel,
                margin: const EdgeInsets.only(bottom: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: BorderSide(color: isOver ? p.danger.withValues(alpha: 0.5) : Colors.white10),
                ),
                child: ExpansionTile(
                  initiallyExpanded: dayNum == 1,
                  title: Row(
                    children: [
                      Text('اليوم $dayNum', style: const TextStyle(fontWeight: FontWeight.w800)),
                      const SizedBox(width: 8),
                      BadgePill(
                        label: '$load/$dayCap د',
                        color: isOver ? p.danger : p.accent,
                      ),
                      const Spacer(),
                      if (dayTasks.isNotEmpty)
                        Text(
                          '$doneInDay/${dayTasks.length} ✓',
                          style: TextStyle(color: p.success, fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                    ],
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: dayRatio,
                        minHeight: 5,
                        color: isOver ? p.danger : p.accent,
                        backgroundColor: Colors.white12,
                      ),
                    ),
                  ),
                  children: dayTasks.isEmpty
                      ? [
                          Padding(
                            padding: const EdgeInsets.all(14),
                            child: Text('يوم راحة أو مراجعة خفيفة ✨', style: TextStyle(color: p.muted)),
                          ),
                        ]
                      : dayTasks.map((t) {
                          final done = t['done'] == true;
                          return CheckboxListTile(
                            value: done,
                            activeColor: p.accent,
                            title: Text(
                              (t['title'] ?? '').toString(),
                              style: TextStyle(
                                decoration: done ? TextDecoration.lineThrough : null,
                                color: done ? p.muted : p.textPrimary,
                              ),
                            ),
                            subtitle: Text(
                              '${(t['subject'] ?? 'عام')} • ${t['minutes'] ?? 30} دقيقة • ${t['difficulty'] ?? 'متوسطة'}',
                              style: TextStyle(color: p.muted, fontSize: 11.5),
                            ),
                            onChanged: (v) async {
                              triggerHaptic(strong: v ?? false);
                              final unlocked = await s.toggleTaskDone(t, v ?? false);
                              if ((v ?? false) && context.mounted) {
                                showRewardFeedback(
                                  context,
                                  'أنجزت مهمة من خطتك! 🔥',
                                  unlocked: unlocked,
                                );
                              }
                              setState(() {});
                            },
                          );
                        }).toList(),
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}
