import 'package:flutter/material.dart';

import '../core/app_store.dart';
import '../core/app_theme.dart';
import '../widgets/common_widgets.dart';

class SubjectsPage extends StatefulWidget {
  const SubjectsPage({super.key});
  @override
  State<SubjectsPage> createState() => _SubjectsPageState();
}

class _SubjectsPageState extends State<SubjectsPage> {
  List<Map<String, dynamic>> _normalizedChapters(Map<String, dynamic> sub) {
    final raw = (sub['chapters'] as List?) ?? [];
    final result = <Map<String, dynamic>>[];
    for (final item in raw) {
      if (item is String) {
        result.add({'title': item, 'done': false});
      } else if (item is Map) {
        result.add(Map<String, dynamic>.from(item));
      }
    }
    sub['chapters'] = result;
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStore.instance;
    final p = context.palette;

    return Scaffold(
      appBar: AppBar(
        title: const Text('المواد والفصول', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: p.accent,
        foregroundColor: Colors.black,
        onPressed: _addOrEditSubject,
        icon: const Icon(Icons.add_rounded),
        label: const Text('مادة جديدة', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: s.subjects.isEmpty
          ? const EmptyHint('ضيف موادك وفصولك وتابع نسبة إنجازك في كل مادة.', emoji: '📚')
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 112),
              itemCount: s.subjects.length,
              itemBuilder: (_, idx) {
                final sub = s.subjects[idx];
                final chapters = _normalizedChapters(sub);
                final doneCount = chapters.where((c) => c['done'] == true).length;
                final progress = chapters.isEmpty ? 0.0 : doneCount / chapters.length;
                final colorIndex = ((sub['colorIndex'] as num?)?.toInt() ?? idx) % subjectColors.length;
                final subColor = subjectColors[colorIndex];

                return Card(
                  color: p.panel,
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(color: subColor.withValues(alpha: 0.28)),
                  ),
                  child: ExpansionTile(
                    leading: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: subColor.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.book_rounded, color: subColor, size: 20),
                    ),
                    title: Text(
                      (sub['name'] ?? '').toString(),
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 2),
                        Text(
                          '${(sub['teacher'] ?? '').toString().isEmpty ? 'مدرس غير محدد' : sub['teacher']} • $doneCount/${chapters.length} فصل',
                          style: TextStyle(color: p.muted, fontSize: 12),
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 5,
                            color: subColor,
                            backgroundColor: Colors.white12,
                          ),
                        ),
                      ],
                    ),
                    children: [
                      if (chapters.isEmpty)
                        Padding(
                          padding: const EdgeInsets.all(14),
                          child: Text('مفيش فصول مضافة لسه.', style: TextStyle(color: p.muted)),
                        ),
                      ...chapters.asMap().entries.map((entry) {
                        final ci = entry.key;
                        final ch = entry.value;
                        final done = ch['done'] == true;
                        return CheckboxListTile(
                          dense: true,
                          value: done,
                          activeColor: subColor,
                          title: Text(
                            (ch['title'] ?? '').toString(),
                            style: TextStyle(
                              decoration: done ? TextDecoration.lineThrough : null,
                              color: done ? p.muted : p.textPrimary,
                            ),
                          ),
                          secondary: IconButton(
                            icon: Icon(Icons.close_rounded, size: 18, color: p.muted),
                            onPressed: () async {
                              chapters.removeAt(ci);
                              await s.save();
                              setState(() {});
                            },
                          ),
                          onChanged: (v) async {
                            ch['done'] = v ?? false;
                            triggerHaptic();
                            await s.save();
                            setState(() {});
                          },
                        );
                      }),
                      OverflowBar(
                        alignment: MainAxisAlignment.end,
                        children: [
                          TextButton.icon(
                            onPressed: () => _addChapter(sub),
                            icon: const Icon(Icons.add_rounded, size: 18),
                            label: const Text('فصل'),
                          ),
                          TextButton.icon(
                            onPressed: () => _addOrEditSubject(existing: sub),
                            icon: const Icon(Icons.edit_rounded, size: 18),
                            label: const Text('تعديل'),
                          ),
                          TextButton.icon(
                            style: TextButton.styleFrom(foregroundColor: p.danger),
                            onPressed: () async {
                              s.subjects.removeWhere((x) => x['id'] == sub['id']);
                              await s.save();
                              setState(() {});
                            },
                            icon: const Icon(Icons.delete_outline_rounded, size: 18),
                            label: const Text('حذف'),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  Future<void> _addOrEditSubject({Map<String, dynamic>? existing}) async {
    final nameCtrl = TextEditingController(text: (existing?['name'] ?? '').toString());
    final teacherCtrl = TextEditingController(text: (existing?['teacher'] ?? '').toString());
    int colorIndex = (existing?['colorIndex'] as num?)?.toInt() ?? 0;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => AlertDialog(
          title: Text(existing == null ? 'مادة جديدة' : 'تعديل المادة'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'اسم المادة *'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: teacherCtrl,
                decoration: const InputDecoration(labelText: 'المدرس (اختياري)'),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: List.generate(subjectColors.length, (i) {
                  return InkWell(
                    onTap: () => set(() => colorIndex = i),
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: subjectColors[i],
                        shape: BoxShape.circle,
                        border: colorIndex == i
                            ? Border.all(color: Colors.white, width: 2.5)
                            : null,
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            FilledButton(
              onPressed: () async {
                if (nameCtrl.text.trim().isEmpty) return;
                if (existing == null) {
                  AppStore.instance.subjects.add({
                    'id': uuid.v4(),
                    'name': nameCtrl.text.trim(),
                    'teacher': teacherCtrl.text.trim(),
                    'colorIndex': colorIndex,
                    'chapters': <Map<String, dynamic>>[],
                  });
                } else {
                  existing['name'] = nameCtrl.text.trim();
                  existing['teacher'] = teacherCtrl.text.trim();
                  existing['colorIndex'] = colorIndex;
                }
                await AppStore.instance.save();
                if (ctx.mounted) Navigator.pop(ctx);
                setState(() {});
              },
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
    nameCtrl.dispose();
    teacherCtrl.dispose();
  }

  Future<void> _addChapter(Map<String, dynamic> sub) async {
    final c = TextEditingController();
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إضافة فصل'),
        content: TextField(
          controller: c,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'اسم الفصل / الوحدة'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          FilledButton(
            onPressed: () async {
              if (c.text.trim().isEmpty) return;
              final list = _normalizedChapters(sub);
              list.add({'title': c.text.trim(), 'done': false});
              await AppStore.instance.save();
              if (ctx.mounted) Navigator.pop(ctx);
              setState(() {});
            },
            child: const Text('إضافة'),
          ),
        ],
      ),
    );
    c.dispose();
  }
}
