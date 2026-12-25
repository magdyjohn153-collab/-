import 'package:flutter/material.dart';

import '../core/app_store.dart';
import '../core/app_theme.dart';
import '../widgets/common_widgets.dart';

class NotesPage extends StatefulWidget {
  const NotesPage({super.key});
  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  String query = '';
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStore.instance;
    final p = context.palette;

    final list = s.notes.where((n) {
      if (query.trim().isEmpty) return true;
      final q = query.trim().toLowerCase();
      return (n['title'] ?? '').toString().toLowerCase().contains(q) ||
          (n['body'] ?? '').toString().toLowerCase().contains(q) ||
          (n['subject'] ?? '').toString().toLowerCase().contains(q);
    }).toList()
      ..sort((a, b) {
        final ap = a['pinned'] == true ? 0 : 1;
        final bp = b['pinned'] == true ? 0 : 1;
        if (ap != bp) return ap.compareTo(bp);
        return ((b['updatedAt'] as num?)?.toInt() ?? 0)
            .compareTo((a['updatedAt'] as num?)?.toInt() ?? 0);
      });

    return Scaffold(
      appBar: AppBar(
        title: const Text('دفتر الملاحظات', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: p.accent,
        foregroundColor: Colors.black,
        onPressed: () => _edit(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('ملاحظة جديدة', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => query = v),
              decoration: InputDecoration(
                hintText: 'ابحث في ملاحظاتك...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => query = '');
                        },
                      ),
              ),
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? const EmptyHint('اكتب أفكارك وملاحظات المحاضرات هنا وثبّت المهم منها.', emoji: '📝')
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(14, 6, 14, 96),
                    itemCount: list.length,
                    itemBuilder: (_, i) {
                      final n = list[i];
                      final pinned = n['pinned'] == true;
                      final subject = (n['subject'] ?? '').toString().trim();
                      return Card(
                        color: p.panel,
                        margin: const EdgeInsets.only(bottom: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                          side: BorderSide(
                            color: pinned ? p.accent.withValues(alpha: 0.45) : Colors.white10,
                          ),
                        ),
                        child: ListTile(
                          title: Row(
                            children: [
                              if (pinned) ...[
                                Icon(Icons.push_pin_rounded, size: 16, color: p.accent),
                                const SizedBox(width: 6),
                              ],
                              Expanded(
                                child: Text(
                                  (n['title'] ?? '').toString(),
                                  style: const TextStyle(fontWeight: FontWeight.w800),
                                ),
                              ),
                              if (subject.isNotEmpty)
                                BadgePill(label: subject, color: p.accent),
                            ],
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              (n['body'] ?? '').toString(),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: p.muted, height: 1.4),
                            ),
                          ),
                          onTap: () => _edit(n),
                          trailing: PopupMenuButton<String>(
                            onSelected: (v) async {
                              if (v == 'pin') {
                                n['pinned'] = !pinned;
                                await s.save();
                                setState(() {});
                              } else if (v == 'delete') {
                                s.notes.removeWhere((x) => x['id'] == n['id']);
                                await s.save();
                                setState(() {});
                              }
                            },
                            itemBuilder: (_) => [
                              PopupMenuItem(
                                value: 'pin',
                                child: Text(pinned ? 'إلغاء التثبيت' : 'تثبيت في الأعلى'),
                              ),
                              const PopupMenuItem(value: 'delete', child: Text('حذف')),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _edit([Map<String, dynamic>? n]) async {
    final tCtrl = TextEditingController(text: (n?['title'] ?? '').toString());
    final subCtrl = TextEditingController(text: (n?['subject'] ?? '').toString());
    final bCtrl = TextEditingController(text: (n?['body'] ?? '').toString());
    bool pinned = n?['pinned'] == true;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => AlertDialog(
          title: Text(n == null ? 'ملاحظة جديدة' : 'تعديل الملاحظة'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: tCtrl,
                  decoration: const InputDecoration(labelText: 'العنوان *'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: subCtrl,
                  decoration: const InputDecoration(labelText: 'المادة أو التصنيف (اختياري)'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: bCtrl,
                  maxLines: 6,
                  decoration: const InputDecoration(labelText: 'المحتوى'),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: pinned,
                  title: const Text('تثبيت الملاحظة في الأعلى'),
                  onChanged: (v) => set(() => pinned = v ?? false),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            FilledButton(
              onPressed: () async {
                if (tCtrl.text.trim().isEmpty) return;
                final m = n ?? {'id': uuid.v4()};
                m.addAll({
                  'title': tCtrl.text.trim(),
                  'subject': subCtrl.text.trim(),
                  'body': bCtrl.text.trim(),
                  'pinned': pinned,
                  'updatedAt': DateTime.now().millisecondsSinceEpoch,
                });
                if (n == null) AppStore.instance.notes.insert(0, m);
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
    tCtrl.dispose();
    subCtrl.dispose();
    bCtrl.dispose();
  }
}
