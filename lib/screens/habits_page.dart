import 'package:flutter/material.dart';

import '../core/app_store.dart';
import '../core/app_theme.dart';
import '../widgets/common_widgets.dart';

class HabitsPage extends StatefulWidget {
  const HabitsPage({super.key});
  @override
  State<HabitsPage> createState() => _HabitsPageState();
}

class _HabitsPageState extends State<HabitsPage> {
  @override
  Widget build(BuildContext context) {
    final s = AppStore.instance;
    final p = context.palette;
    final doneToday = s.habits.where((h) => s.isHabitDoneToday(h)).length;
    final total = s.habits.length;
    final progress = total == 0 ? 0.0 : doneToday / total;

    return Scaffold(
      appBar: AppBar(
        title: const Text('العادات اليومية', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: p.accent,
        foregroundColor: Colors.black,
        onPressed: () => _addOrEdit(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('عادة جديدة', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 112),
        children: [
          if (total > 0) ...[
            Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.only(bottom: 14),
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
                      const Text('إنجاز عادات النهارده', style: TextStyle(fontWeight: FontWeight.w800)),
                      const Spacer(),
                      Text(
                        '$doneToday/$total',
                        style: TextStyle(color: p.accent, fontWeight: FontWeight.w900),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                      color: doneToday == total ? p.success : p.accent,
                      backgroundColor: Colors.white12,
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (s.habits.isEmpty)
            const EmptyHint('ضيف عادة بسيطة والتزم بيها كل يوم عشان تكبر الستريك بتاعك!', emoji: '🔥')
          else
            ...s.habits.map((h) {
              final done = s.isHabitDoneToday(h);
              final streak = (h['streak'] as num?)?.toInt() ?? 0;
              final best = (h['bestStreak'] as num?)?.toInt() ?? streak;
              return Card(
                color: p.panel,
                margin: const EdgeInsets.only(bottom: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: BorderSide(color: done ? p.success.withValues(alpha: 0.4) : Colors.white10),
                ),
                child: ListTile(
                  leading: Checkbox(
                    value: done,
                    activeColor: p.success,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    onChanged: (v) async {
                      triggerHaptic(strong: v ?? false);
                      await s.toggleHabit(h, v ?? false);
                      if ((v ?? false) && context.mounted) {
                        showRewardFeedback(context, 'عاش على الالتزام! كسبت 5 Coins و8 XP 🔥');
                      }
                      setState(() {});
                    },
                  ),
                  title: Text(
                    (h['title'] ?? '').toString(),
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      decoration: done ? TextDecoration.lineThrough : null,
                      color: done ? p.muted : p.textPrimary,
                    ),
                  ),
                  subtitle: Text(
                    '🔥 سلسلة الالتزام: $streak يوم • الأفضل: $best يوم',
                    style: TextStyle(color: p.muted, fontSize: 11.5),
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (v) async {
                      if (v == 'edit') {
                        await _addOrEdit(existing: h);
                      } else if (v == 'delete') {
                        s.habits.removeWhere((x) => x['id'] == h['id']);
                        await s.save();
                        setState(() {});
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'edit', child: Text('تعديل')),
                      PopupMenuItem(value: 'delete', child: Text('حذف')),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  Future<void> _addOrEdit({Map<String, dynamic>? existing}) async {
    final c = TextEditingController(text: (existing?['title'] ?? '').toString());
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? 'عادة جديدة' : 'تعديل العادة'),
        content: TextField(
          controller: c,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'مثلاً: اقرأ 10 صفحات يومياً'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          FilledButton(
            onPressed: () async {
              if (c.text.trim().isEmpty) return;
              if (existing == null) {
                AppStore.instance.habits.add({
                  'id': uuid.v4(),
                  'title': c.text.trim(),
                  'doneToday': false,
                  'lastDoneDate': '',
                  'lastRewardedDate': '',
                  'streak': 0,
                  'bestStreak': 0,
                });
              } else {
                existing['title'] = c.text.trim();
              }
              await AppStore.instance.save();
              if (ctx.mounted) Navigator.pop(ctx);
              setState(() {});
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
    c.dispose();
  }
}
