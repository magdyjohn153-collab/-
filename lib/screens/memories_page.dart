import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../core/app_locale.dart';
import '../core/app_store.dart';
import '../core/app_theme.dart';

class MemoriesPage extends StatefulWidget {
  final String? initialTaskId;
  const MemoriesPage({super.key, this.initialTaskId});

  @override
  State<MemoriesPage> createState() => _MemoriesPageState();
}

class _MemoriesPageState extends State<MemoriesPage> {
  final _picker = ImagePicker();
  final _uuid = const Uuid();

  Future<String?> _pickAndStore(ImageSource source) async {
    final picked = await _picker.pickImage(source: source, imageQuality: 88, maxWidth: 2000);
    if (picked == null) return null;
    final root = await getApplicationDocumentsDirectory();
    final folder = Directory('${root.path}/memories');
    if (!await folder.exists()) await folder.create(recursive: true);
    final ext = picked.path.contains('.') ? picked.path.split('.').last : 'jpg';
    final destination = '${folder.path}/${_uuid.v4()}.$ext';
    await File(picked.path).copy(destination);
    return destination;
  }

  Future<void> _addMemory() async {
    final s = AppStore.instance;
    final completed = s.tasks.where((t) => t['done'] == true).toList();
    if (completed.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('لا توجد مهام مكتملة بعد. أنجز مهمة أولاً!','No completed tasks yet. Complete a task first!'))));
      return;
    }
    String? taskId = completed.any((t) => t['id']?.toString() == widget.initialTaskId)
        ? widget.initialTaskId
        : completed.first['id']?.toString();
    String? imagePath;
    final caption = TextEditingController();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.palette.panel,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
      builder: (sheetContext) => StatefulBuilder(builder: (ctx, setSheet) {
        final p = ctx.palette;
        return Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + MediaQuery.of(ctx).viewInsets.bottom),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(tr('ذكرى جديدة','New memory'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              value: taskId,
              decoration: InputDecoration(labelText: tr('المهمة المكتملة','Completed task')),
              items: completed.map((t) => DropdownMenuItem(value: t['id']?.toString(), child: Text((t['title'] ?? '').toString(), overflow: TextOverflow.ellipsis))).toList(),
              onChanged: (v) => setSheet(() => taskId = v),
            ),
            const SizedBox(height: 12),
            if (imagePath != null)
              ClipRRect(borderRadius: BorderRadius.circular(16), child: Image.file(File(imagePath!), height: 170, fit: BoxFit.cover))
            else
              Container(height: 120, decoration: BoxDecoration(color: p.bg, borderRadius: BorderRadius.circular(16), border: Border.all(color: p.border)), child: Center(child: Icon(Icons.add_a_photo_outlined, size: 38, color: p.muted))),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: OutlinedButton.icon(onPressed: () async { final path = await _pickAndStore(ImageSource.gallery); if (path != null) setSheet(() => imagePath = path); }, icon: const Icon(Icons.photo_library_outlined), label: Text(tr('المعرض','Gallery')))),
              const SizedBox(width: 8),
              Expanded(child: OutlinedButton.icon(onPressed: () async { final path = await _pickAndStore(ImageSource.camera); if (path != null) setSheet(() => imagePath = path); }, icon: const Icon(Icons.camera_alt_outlined), label: Text(tr('الكاميرا','Camera')))),
            ]),
            const SizedBox(height: 10),
            TextField(controller: caption, maxLines: 2, decoration: InputDecoration(labelText: tr('اكتب تعليقًا (اختياري)','Add a note (optional)'), hintText: tr('احكي عن اللحظة دي...','Write about this moment...'))),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: imagePath == null ? null : () async {
                final task = completed.firstWhere((t) => t['id']?.toString() == taskId, orElse: () => completed.first);
                s.memories.insert(0, {'id': _uuid.v4(), 'taskId': taskId, 'taskTitle': (task['title'] ?? '').toString(), 'imagePath': imagePath, 'caption': caption.text.trim(), 'createdAt': DateTime.now().millisecondsSinceEpoch});
                await s.save();
                if (ctx.mounted) Navigator.pop(ctx);
                if (mounted) setState(() {});
              },
              icon: const Icon(Icons.save_rounded), label: Text(tr('حفظ الذكرى','Save memory')),
            ),
          ]),
        );
      }),
    );
    caption.dispose();
  }

  Future<void> _deleteMemory(Map<String, dynamic> memory) async {
    final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: Text(tr('حذف الذكرى؟','Delete memory?')),
      content: Text(tr('لن تتمكن من استرجاعها بعد الحذف.','This memory cannot be recovered after deletion.')),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(tr('إلغاء','Cancel'))), FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(tr('حذف','Delete')))],
    ));
    if (ok != true) return;
    final path = memory['imagePath']?.toString() ?? '';
    if (path.isNotEmpty) { final f = File(path); if (await f.exists()) await f.delete(); }
    AppStore.instance.memories.removeWhere((m) => m['id'] == memory['id']);
    await AppStore.instance.save();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStore.instance;
    final p = context.palette;
    final memories = s.memories;
    return Scaffold(
      appBar: AppBar(title: Text(tr('ذكرياتي','Memories'), style: const TextStyle(fontWeight: FontWeight.w900)), actions: [IconButton(onPressed: _addMemory, icon: const Icon(Icons.add_a_photo_rounded), tooltip: tr('إضافة ذكرى','Add memory'))]),
      floatingActionButton: FloatingActionButton.extended(onPressed: _addMemory, icon: const Icon(Icons.add_rounded), label: Text(tr('ذكرى جديدة','New memory'))),
      body: memories.isEmpty
          ? Center(child: Padding(padding: const EdgeInsets.all(30), child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.photo_library_outlined, size: 64, color: p.muted), const SizedBox(height: 14), Text(tr('لسه مفيش ذكريات','No memories yet'), style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)), const SizedBox(height: 6), Text(tr('احتفظ بصور إنجازاتك ولحظاتك الحلوة.','Save photos of your achievements and special moments.'), textAlign: TextAlign.center, style: TextStyle(color: p.muted)), const SizedBox(height: 18), FilledButton.icon(onPressed: _addMemory, icon: const Icon(Icons.add_a_photo), label: Text(tr('أضف أول ذكرى','Add your first memory')))])))
          : GridView.builder(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 100),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: .76),
              itemCount: memories.length,
              itemBuilder: (ctx, i) {
                final m = memories[i];
                final path = (m['imagePath'] ?? '').toString();
                final file = File(path);
                final date = DateTime.fromMillisecondsSinceEpoch((m['createdAt'] as num?)?.toInt() ?? 0);
                return Container(decoration: BoxDecoration(color: p.panel, borderRadius: BorderRadius.circular(18), border: Border.all(color: p.border)), clipBehavior: Clip.antiAlias, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Expanded(child: Stack(fit: StackFit.expand, children: [if (path.isNotEmpty && file.existsSync()) Image.file(file, fit: BoxFit.cover) else Container(color: p.bg, child: Icon(Icons.image_not_supported_outlined, color: p.muted, size: 36)), Positioned(top: 6, right: 6, child: Material(color: Colors.black54, borderRadius: BorderRadius.circular(20), child: IconButton(onPressed: () => _deleteMemory(m), icon: const Icon(Icons.delete_outline, color: Colors.white, size: 19), visualDensity: VisualDensity.compact))) ])),
                  Padding(padding: const EdgeInsets.all(10), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text((m['taskTitle'] ?? tr('مهمة مكتملة','Completed task')).toString(), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800)), if ((m['caption'] ?? '').toString().isNotEmpty) Padding(padding: const EdgeInsets.only(top: 3), child: Text(m['caption'].toString(), maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: p.muted, fontSize: 11))), const SizedBox(height: 4), Text('${date.day}/${date.month}/${date.year}', style: TextStyle(color: p.muted, fontSize: 10))]))
                ]));
              },
            ),
    );
  }
}
