import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/app_store.dart';
import '../core/app_theme.dart';
import '../services/notice_service.dart';
import '../widgets/common_widgets.dart';

class ExamsPage extends StatefulWidget {
  const ExamsPage({super.key});
  @override
  State<ExamsPage> createState() => _ExamsPageState();
}

class _ExamsPageState extends State<ExamsPage> {
  @override
  Widget build(BuildContext context) {
    final s = AppStore.instance;
    final p = context.palette;

    final exams = [...s.exams]..sort((a, b) {
        final da = s.examDaysRemaining(a);
        final db = s.examDaysRemaining(b);
        if (da >= 0 && db < 0) return -1;
        if (da < 0 && db >= 0) return 1;
        return da.compareTo(db);
      });

    return Scaffold(
      appBar: AppBar(
        title: const Text('الامتحانات والعد التنازلي', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: p.accent,
        foregroundColor: Colors.black,
        onPressed: () => _addOrEdit(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('امتحان جديد', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: exams.isEmpty
          ? const EmptyHint('سجل امتحاناتك عشان تتابع العد التنازلي وتوصلك تذكيرات قبلها بيوم.', emoji: '🎓')
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 112),
              itemCount: exams.length,
              itemBuilder: (_, i) {
                final e = exams[i];
                final days = s.examDaysRemaining(e);
                final note = (e['note'] ?? '').toString().trim();
                final statusColor = days < 0
                    ? p.muted
                    : days <= 3
                        ? p.danger
                        : days <= 7
                            ? p.warning
                            : p.accent;
                final label = days < 0
                    ? 'انتهى'
                    : days == 0
                        ? 'النهارده!'
                        : days == 1
                            ? 'بكرة!'
                            : 'باقي $days يوم';

                return Card(
                  color: p.panel,
                  margin: const EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                    side: BorderSide(color: statusColor.withValues(alpha: 0.3)),
                  ),
                  child: ListTile(
                    leading: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Icon(Icons.school_rounded, color: statusColor),
                    ),
                    title: Text(
                      (e['title'] ?? '').toString(),
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    subtitle: Text(
                      note.isEmpty ? '${e['date']}' : '${e['date']} • $note',
                      style: TextStyle(color: p.muted, fontSize: 12),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        BadgePill(label: label, color: statusColor),
                        PopupMenuButton<String>(
                          icon: Icon(Icons.more_vert_rounded, color: p.muted, size: 18),
                          onSelected: (v) async {
                            if (v == 'edit') {
                              await _addOrEdit(existing: e);
                            } else if (v == 'delete') {
                              await NoticeService.instance.cancelExamReminder(e['id'].toString());
                              s.exams.removeWhere((x) => x['id'] == e['id']);
                              await s.save();
                              setState(() {});
                            }
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(value: 'edit', child: Text('تعديل')),
                            PopupMenuItem(value: 'delete', child: Text('حذف')),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  Future<void> _addOrEdit({Map<String, dynamic>? existing}) async {
    final c = TextEditingController(text: (existing?['title'] ?? '').toString());
    final noteCtrl = TextEditingController(text: (existing?['note'] ?? '').toString());
    DateTime d = existing?['date'] == null
        ? DateTime.now().add(const Duration(days: 7))
        : (DateTime.tryParse(existing!['date'].toString()) ?? DateTime.now());

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => AlertDialog(
          title: Text(existing == null ? 'امتحان جديد' : 'تعديل الامتحان'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: c,
                  decoration: const InputDecoration(labelText: 'اسم المادة *'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: noteCtrl,
                  decoration: const InputDecoration(labelText: 'ملاحظة (لجنة / مقعد / إلخ)'),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () async {
                    final now = DateTime.now();
                    final x = await showDatePicker(
                      context: ctx,
                      firstDate: now.subtract(const Duration(days: 30)),
                      lastDate: now.add(const Duration(days: 1500)),
                      initialDate: d,
                    );
                    if (x != null) set(() => d = x);
                  },
                  icon: const Icon(Icons.event_rounded, size: 18),
                  label: Text(DateFormat('yyyy/MM/dd').format(d)),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            FilledButton(
              onPressed: () async {
                if (c.text.trim().isEmpty) return;
                final examId = existing?['id']?.toString() ?? uuid.v4();
                final map = existing ?? {'id': examId};
                map.addAll({
                  'title': c.text.trim(),
                  'note': noteCtrl.text.trim(),
                  'date': DateFormat('yyyy-MM-dd').format(d),
                });
                if (existing == null) AppStore.instance.exams.add(map);
                await AppStore.instance.save();
                await NoticeService.instance.scheduleExamReminder(examId, c.text.trim(), d);
                if (ctx.mounted) Navigator.pop(ctx);
                setState(() {});
              },
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
    c.dispose();
    noteCtrl.dispose();
  }
}
