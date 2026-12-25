import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../core/app_locale.dart';
import '../core/app_store.dart';
import '../core/app_theme.dart';
import '../widgets/common_widgets.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _nickCtrl;

  @override
  void initState() {
    super.initState();
    final s = AppStore.instance;
    _nameCtrl = TextEditingController(text: s.userName);
    _nickCtrl = TextEditingController(text: s.nickname);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _nickCtrl.dispose();
    super.dispose();
  }

  TimeOfDay _parseTime(String raw) {
    final parts = raw.split(':');
    final h = int.tryParse(parts.first) ?? 7;
    final m = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
    return TimeOfDay(hour: h.clamp(0, 23), minute: m.clamp(0, 59));
  }

  Future<void> _saveProfile() async {
    final s = AppStore.instance;
    final name = _nameCtrl.text.trim();
    final nick = _nickCtrl.text.trim();
    if (name.isNotEmpty) s.userName = name;
    if (nick.isNotEmpty) s.nickname = nick;
    await s.save();
    if (mounted) {
      showRewardFeedback(context, 'تم حفظ بياناتك الشخصية ✅');
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStore.instance;
    final p = context.palette;

    return Scaffold(
      appBar: AppBar(
        title: const Text('الإعدادات', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 48),
        children: [
          const SectionTitle('الملف الشخصي'),
          TextField(
            controller: _nameCtrl,
            decoration: const InputDecoration(labelText: 'اسمك داخل التطبيق'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _nickCtrl,
            decoration: const InputDecoration(labelText: 'اسم الكتكوت (بيوصل بيه كل إشعار جوه وبره)', prefixIcon: Icon(Icons.auto_awesome_rounded)),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _saveProfile,
              icon: const Icon(Icons.save_rounded),
              label: const Text('حفظ الاسم'),
            ),
          ),
          const SizedBox(height: 22),

          SectionTitle(tr('التفضيلات اليومية', 'Preferences')),
          const SizedBox(height: 10),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'ar', label: Text('العربية (RTL)')),
              ButtonSegment(value: 'en', label: Text('English (LTR)')),
            ],
            selected: {s.languageCode},
            onSelectionChanged: (v) async {
              s.languageCode = v.first;
              await s.save(syncNotice: true);
              if (mounted) setState(() {});
            },
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: p.panel,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text('هدف التركيز اليومي', style: TextStyle(fontWeight: FontWeight.w700)),
                    const Spacer(),
                    BadgePill(label: '${s.dailyGoal} دقيقة', color: p.accent),
                  ],
                ),
                Slider(
                  value: s.dailyGoal.toDouble().clamp(30, 600),
                  min: 30,
                  max: 480,
                  divisions: 15,
                  activeColor: p.accent,
                  onChanged: (v) async {
                    s.dailyGoal = v.round();
                    await s.save(syncNotice: false);
                    setState(() {});
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          SwitchListTile(
            tileColor: p.panel,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            value: s.notificationsEnabled,
            title: Text('تفعيل تذكيرات ${s.nickname} الذكية'),
            subtitle: Text('تذكير يومي يتغير حسب مهامك والستريك', style: TextStyle(color: p.muted, fontSize: 12)),
            onChanged: (v) async {
              s.notificationsEnabled = v;
              await s.save();
              setState(() {});
            },
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            tileColor: p.panel,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            value: s.hapticsEnabled,
            title: const Text('اهتزاز لمسي خفيف'),
            subtitle: Text('تأثير عند إنجاز المهام والمكافآت', style: TextStyle(color: p.muted, fontSize: 12)),
            onChanged: (v) async {
              s.hapticsEnabled = v;
              await s.save(syncNotice: false);
              setState(() {});
            },
          ),
          const SizedBox(height: 10),
          Card(
            color: p.panel,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Column(
              children: [
                ListTile(
                  title: const Text('بداية اليوم المفضلة'),
                  subtitle: Text(s.wakeTime, style: TextStyle(color: p.muted)),
                  leading: Icon(Icons.wb_sunny_rounded, color: p.warning),
                  onTap: () async {
                    final t = await showTimePicker(
                      context: context,
                      initialTime: _parseTime(s.wakeTime),
                    );
                    if (t != null) {
                      s.wakeTime =
                          '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
                      await s.save();
                      setState(() {});
                    }
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  title: const Text('وقت الهدوء والنوم'),
                  subtitle: Text(s.sleepTime, style: TextStyle(color: p.muted)),
                  leading: Icon(Icons.bedtime_rounded, color: p.accent),
                  onTap: () async {
                    final t = await showTimePicker(
                      context: context,
                      initialTime: _parseTime(s.sleepTime),
                    );
                    if (t != null) {
                      s.sleepTime =
                          '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
                      await s.save(syncNotice: false);
                      setState(() {});
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          const SectionTitle('النسخ الاحتياطي والبيانات'),
          Card(
            color: p.panel,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.backup_rounded, color: p.accent),
                  title: const Text('إنشاء نسخة احتياطية (JSON)'),
                  subtitle: Text('احفظ كل مهامك وتقدمك بأمان', style: TextStyle(color: p.muted, fontSize: 12)),
                  onTap: () async {
                    final path = await s.backup();
                    await Share.shareXFiles([XFile(path)], text: '${s.nickname} • Yalla Da7 Backup v3');
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.restore_rounded, color: const Color(0xFF38BDF8)),
                  title: const Text('استعادة نسخة احتياطية'),
                  subtitle: Text('يدعم النسخ القديمة (v2) والجديدة (v3)', style: TextStyle(color: p.muted, fontSize: 12)),
                  onTap: () async {
                    final f = await FilePicker.platform.pickFiles(
                      type: FileType.custom,
                      allowedExtensions: ['json'],
                    );
                    if (f?.files.single.path != null) {
                      try {
                        await s.restore(f!.files.single.path!);
                        _nameCtrl.text = s.userName;
                        _nickCtrl.text = s.nickname;
                        if (mounted) {
                          setState(() {});
                          showRewardFeedback(context, 'تم استرجاع بياناتك بنجاح ✅');
                        }
                      } catch (_) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('ملف النسخة الاحتياطية غير صالح.')),
                          );
                        }
                      }
                    }
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.delete_forever_rounded, color: p.danger),
                  title: Text('إعادة ضبط كل البيانات', style: TextStyle(color: p.danger)),
                  onTap: () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('تأكيد المسح'),
                        content: const Text('هل أنت متأكد إنك عايز تمسح كل المهام والتقدم وترجع من الصفر؟'),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
                          FilledButton(
                            style: FilledButton.styleFrom(backgroundColor: p.danger),
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text('مسح الكل'),
                          ),
                        ],
                      ),
                    );
                    if (ok == true) {
                      await s.resetAllData();
                      if (mounted) {
                        setState(() {});
                        showRewardFeedback(context, 'تم إعادة ضبط التطبيق.');
                      }
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          Center(
            child: Column(
              children: [
                const AppLogoOrb(size: 64),
                const SizedBox(height: 10),
                Text(
                  'Yalla Da7 • الإصدار 3.0.0',
                  style: TextStyle(color: p.muted, fontSize: 12, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  'Powered by John Magdy',
                  style: TextStyle(color: p.muted.withValues(alpha: 0.8), fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
