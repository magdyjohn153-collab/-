import 'package:flutter/material.dart';

import '../core/app_store.dart';
import '../core/app_theme.dart';
import 'exams_page.dart';
import 'flashcards_page.dart';
import 'focus_page.dart';
import 'habits_page.dart';
import 'memories_page.dart';
import 'notes_page.dart';
import 'settings_page.dart';
import 'shop_page.dart';
import 'stats_page.dart';
import 'subjects_page.dart';

class MorePage extends StatelessWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppStore.instance;
    final p = context.palette;

    final items = <_ToolItem>[
      _ToolItem('المواد والفصول', '${s.subjects.length} مادة', Icons.menu_book_rounded, const SubjectsPage(), p.accent),
      _ToolItem('كروت المراجعة', '${s.flashcards.length} كارت', Icons.style_rounded, const FlashcardsPage(), const Color(0xFF38BDF8)),
      _ToolItem('استوديو التركيز', '${s.focusSessionsTotal} جلسة', Icons.timer_rounded, const FocusPage(), p.danger),
      _ToolItem('ذكرياتي', '${s.memories.length} ذكرى', Icons.photo_library_rounded, const MemoriesPage(), const Color(0xFFF472B6)),
      _ToolItem('دفتر الملاحظات', '${s.notes.length} ملاحظة', Icons.sticky_note_2_rounded, const NotesPage(), p.warning),
      _ToolItem('العادات اليومية', '${s.habits.length} عادة', Icons.checklist_rounded, const HabitsPage(), p.success),
      _ToolItem('الامتحانات', '${s.exams.length} امتحان', Icons.school_rounded, const ExamsPage(), const Color(0xFFA78BFA)),
      _ToolItem('المتجر والأفاتار', '${s.coins} 🪙', Icons.storefront_rounded, const ShopPage(), p.warning),
      _ToolItem('إحصائياتي وإنجازاتي', '${s.achievements.length}/${allAchievements.length} شارة', Icons.insights_rounded, const StatsPage(), const Color(0xFF2DD4BF)),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('كل أدواتك', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            tooltip: 'الإعدادات',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsPage()),
            ),
            icon: const Icon(Icons.settings_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 112),
        children: [
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 1.25,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: items.length,
            itemBuilder: (ctx, i) {
              final item = items[i];
              return InkWell(
                borderRadius: BorderRadius.circular(22),
                onTap: () => Navigator.push(
                  ctx,
                  MaterialPageRoute(builder: (_) => item.page),
                ),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: p.panel,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: item.color.withValues(alpha: 0.22)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: item.color.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(item.icon, color: item.color, size: 22),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.subtitle,
                            style: TextStyle(color: p.muted, fontSize: 11.5),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          Card(
            color: p.panel,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(color: p.border),
            ),
            child: ListTile(
              leading: Icon(Icons.settings_rounded, color: p.accent),
              title: const Text('الإعدادات والنسخ الاحتياطي', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('اسمك، الإشعارات، هدف اليوم، وحفظ بياناتك', style: TextStyle(color: p.muted, fontSize: 12)),
              trailing: const Icon(Icons.chevron_left_rounded),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsPage()),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ToolItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final Widget page;
  final Color color;

  _ToolItem(this.title, this.subtitle, this.icon, this.page, this.color);
}
