import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

import '../core/app_store.dart';
import '../core/app_theme.dart';
import '../services/notice_service.dart';
import '../widgets/common_widgets.dart';

class SchedulePage extends StatefulWidget {
  const SchedulePage({super.key});
  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  String tab = 'الكل';

  @override
  Widget build(BuildContext context) {
    final s = AppStore.instance;
    final p = context.palette;
    final events = s.events.where((e) {
      if (tab == 'مواعيد' && e['kind'] == 'file') return false;
      if (tab == 'ملفات' && e['kind'] != 'file') return false;
      return true;
    }).toList()
      ..sort((a, b) => (a['date'] ?? '').toString().compareTo((b['date'] ?? '').toString()));

    return Scaffold(
      appBar: AppBar(
        title: const Text('جدولي ومواعيدي', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 112),
        children: [
          Card(
            color: p.panel,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(color: p.border),
            ),
            child: ListTile(
              leading: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: p.softAccent,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(Icons.picture_as_pdf_rounded, color: p.accent),
              ),
              title: const Text('استيراد جدول PDF أو صورة', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('احفظ جدولك داخل التطبيق وافتحه في أي وقت', style: TextStyle(color: p.muted, fontSize: 12)),
              onTap: () async {
                final result = await FilePicker.platform.pickFiles(
                  type: FileType.custom,
                  allowedExtensions: ['pdf', 'png', 'jpg', 'jpeg'],
                  withData: true,
                );
                if (result == null) return;
                final f = result.files.single;
                final dir = await getApplicationDocumentsDirectory();
                final saved = File('${dir.path}/${DateTime.now().millisecondsSinceEpoch}_${f.name}');
                if (f.bytes != null) {
                  await saved.writeAsBytes(f.bytes!);
                } else if (f.path != null) {
                  await File(f.path!).copy(saved.path);
                }
                s.events.add({
                  'id': uuid.v4(),
                  'title': f.name,
                  'date': DateFormat('yyyy/MM/dd').format(DateTime.now()),
                  'time': '',
                  'file': saved.path,
                  'kind': 'file',
                });
                await s.save();
                setState(() {});
                if (context.mounted) {
                  showRewardFeedback(context, 'تم حفظ الملف داخل التطبيق بنجاح 📁');
                }
              },
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () async {
                await showEventDialog(context);
                if (mounted) setState(() {});
              },
              icon: const Icon(Icons.add_rounded),
              label: const Text('إضافة محاضرة أو موعد'),
            ),
          ),
          const SizedBox(height: 14),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'الكل', label: Text('الكل')),
              ButtonSegment(value: 'مواعيد', label: Text('مواعيد')),
              ButtonSegment(value: 'ملفات', label: Text('ملفات')),
            ],
            selected: {tab},
            onSelectionChanged: (v) => setState(() => tab = v.first),
          ),
          const SizedBox(height: 12),
          if (events.isEmpty)
            const EmptyHint('جدولك فاضي حالياً. ضيف محاضراتك أو استورد صورة الجدول.', emoji: '📅')
          else
            ...events.map((e) {
              final isFile = e['kind'] == 'file';
              final place = (e['place'] ?? '').toString().trim();
              final date = (e['date'] ?? '').toString().trim();
              final time = (e['time'] ?? '').toString().trim();
              final subtitleParts = [
                if (date.isNotEmpty) date,
                if (time.isNotEmpty) time,
                if (place.isNotEmpty) place,
              ];
              return Card(
                color: p.panel,
                margin: const EdgeInsets.only(bottom: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: BorderSide(color: Colors.white.withValues(alpha: 0.06)),
                ),
                child: ListTile(
                  leading: Icon(
                    isFile ? Icons.insert_drive_file_rounded : Icons.event_rounded,
                    color: p.accent,
                  ),
                  title: Text(
                    (e['title'] ?? '').toString(),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    subtitleParts.isEmpty ? (isFile ? 'ملف محفوظ' : '') : subtitleParts.join(' • '),
                    style: TextStyle(color: p.muted, fontSize: 12),
                  ),
                  onTap: () async {
                    if (isFile && e['file'] != null) {
                      final path = e['file'].toString();
                      if (!await File(path).exists()) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('الملف مش موجود في مساحة التطبيق.')),
                          );
                        }
                        return;
                      }
                      final ext = path.split('.').last.toLowerCase();
                      if (['png', 'jpg', 'jpeg'].contains(ext)) {
                        if (context.mounted) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => SavedImagePage(
                                path: path,
                                title: (e['title'] ?? 'الجدول').toString(),
                              ),
                            ),
                          );
                        }
                      } else {
                        await OpenFilex.open(path);
                      }
                    } else {
                      await showEventDialog(context, existing: e);
                      if (mounted) setState(() {});
                    }
                  },
                  trailing: IconButton(
                    icon: Icon(Icons.delete_outline_rounded, color: p.muted),
                    onPressed: () async {
                      if (isFile && e['file'] != null) {
                        final f = File(e['file'].toString());
                        if (await f.exists()) {
                          try {
                            await f.delete();
                          } catch (_) {}
                        }
                      } else {
                        await NoticeService.instance.cancelEventReminder(e['id'].toString());
                      }
                      s.events.removeWhere((x) => x['id'] == e['id']);
                      await s.save();
                      if (mounted) setState(() {});
                    },
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}

class SavedImagePage extends StatelessWidget {
  final String path;
  final String title;
  const SavedImagePage({super.key, required this.path, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      backgroundColor: Colors.black,
      body: Center(
        child: InteractiveViewer(
          minScale: 0.5,
          maxScale: 5,
          child: Image.file(
            File(path),
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const EmptyHint('مش قادرين نعرض الصورة دي.'),
          ),
        ),
      ),
    );
  }
}

Future<void> showEventDialog(
  BuildContext context, {
  Map<String, dynamic>? existing,
}) async {
  final titleCtrl = TextEditingController(text: (existing?['title'] ?? '').toString());
  final placeCtrl = TextEditingController(text: (existing?['place'] ?? '').toString());
  DateTime date = existing?['date'] == null
      ? DateTime.now()
      : (DateTime.tryParse(existing!['date'].toString().replaceAll('/', '-')) ??
          DateTime.now());
  TimeOfDay time = TimeOfDay(
    hour: (existing?['hour'] as num?)?.toInt() ?? TimeOfDay.now().hour,
    minute: (existing?['minute'] as num?)?.toInt() ?? TimeOfDay.now().minute,
  );

  await showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, set) => AlertDialog(
        title: Text(existing == null ? 'إضافة محاضرة أو موعد' : 'تعديل الموعد'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(labelText: 'اسم المحاضرة / الموعد *'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: placeCtrl,
                decoration: const InputDecoration(labelText: 'المكان أو المدرس (اختياري)'),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final d = await showDatePicker(
                          context: ctx,
                          firstDate: DateTime.now().subtract(const Duration(days: 365)),
                          lastDate: DateTime.now().add(const Duration(days: 1095)),
                          initialDate: date,
                        );
                        if (d != null) set(() => date = d);
                      },
                      icon: const Icon(Icons.calendar_today_rounded, size: 16),
                      label: Text(DateFormat('yyyy/MM/dd').format(date)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final t = await showTimePicker(context: ctx, initialTime: time);
                        if (t != null) set(() => time = t);
                      },
                      icon: const Icon(Icons.access_time_rounded, size: 16),
                      label: Text(time.format(ctx)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () async {
              if (titleCtrl.text.trim().isEmpty) return;
              final eventId = existing?['id']?.toString() ?? uuid.v4();
              final map = existing ?? {'id': eventId, 'kind': 'event'};
              map.addAll({
                'title': titleCtrl.text.trim(),
                'place': placeCtrl.text.trim(),
                'date': DateFormat('yyyy/MM/dd').format(date),
                'time': time.format(ctx),
                'hour': time.hour,
                'minute': time.minute,
                'kind': 'event',
              });
              if (existing == null) AppStore.instance.events.add(map);
              await AppStore.instance.save();
              await NoticeService.instance.scheduleEventReminder(
                eventId,
                titleCtrl.text.trim(),
                DateTime(date.year, date.month, date.day, time.hour, time.minute),
              );
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    ),
  );
  titleCtrl.dispose();
  placeCtrl.dispose();
}
