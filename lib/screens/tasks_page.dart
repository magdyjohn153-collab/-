import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/app_store.dart';
import '../core/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'focus_page.dart';
import 'memories_page.dart';

class TasksPage extends StatefulWidget {
  const TasksPage({super.key});
  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  String filter = 'الكل';
  String sortBy = 'priority';
  String query = '';
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  int _priorityRank(String p) {
    const ranks = {'عاجلة': 0, 'عالية': 1, 'عادية': 2, 'منخفضة': 3};
    return ranks[p] ?? 2;
  }

  int _difficultyRank(String d) {
    const ranks = {'صعبة': 0, 'متوسطة': 1, 'سهلة': 2};
    return ranks[d] ?? 1;
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStore.instance;
    final p = context.palette;
    final todayStr = DateFormat('yyyy/MM/dd').format(DateTime.now());

    final list = s.tasks.where((t) {
      if (filter == 'معلقة' && t['done'] == true) return false;
      if (filter == 'منجزة' && t['done'] != true) return false;
      if (filter == 'عاجلة' && (t['done'] == true || t['priority'] != 'عاجلة')) {
        return false;
      }
      if (filter == 'اليوم' && (t['due'] ?? '').toString() != todayStr) {
        return false;
      }
      if (query.trim().isNotEmpty) {
        final q = query.trim().toLowerCase();
        final title = (t['title'] ?? '').toString().toLowerCase();
        final subj = (t['subject'] ?? '').toString().toLowerCase();
        if (!title.contains(q) && !subj.contains(q)) return false;
      }
      return true;
    }).toList();

    list.sort((a, b) {
      final ad = a['done'] == true ? 1 : 0;
      final bd = b['done'] == true ? 1 : 0;
      if (ad != bd) return ad.compareTo(bd);

      if (sortBy == 'priority') {
        final pr = _priorityRank((a['priority'] ?? 'عادية').toString())
            .compareTo(_priorityRank((b['priority'] ?? 'عادية').toString()));
        if (pr != 0) return pr;
      } else if (sortBy == 'due') {
        final adue = (a['due'] ?? '9999/99/99').toString();
        final bdue = (b['due'] ?? '9999/99/99').toString();
        final dr = adue.compareTo(bdue);
        if (dr != 0) return dr;
      } else if (sortBy == 'difficulty') {
        final dr = _difficultyRank((a['difficulty'] ?? 'متوسطة').toString())
            .compareTo(_difficultyRank((b['difficulty'] ?? 'متوسطة').toString()));
        if (dr != 0) return dr;
      }
      return ((b['createdAt'] as num?)?.toInt() ?? 0)
          .compareTo((a['createdAt'] as num?)?.toInt() ?? 0);
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'مهامي (${s.pendingTasksCount} معلقة)',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'ترتيب المهام',
            icon: const Icon(Icons.sort_rounded),
            onSelected: (v) => setState(() => sortBy = v),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'priority', child: Text('الترتيب حسب الأولوية')),
              PopupMenuItem(value: 'due', child: Text('الترتيب حسب الموعد')),
              PopupMenuItem(value: 'difficulty', child: Text('الترتيب حسب الصعوبة')),
              PopupMenuItem(value: 'newest', child: Text('الأحدث أولاً')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => query = v),
              decoration: InputDecoration(
                hintText: 'ابحث في المهام أو المواد...',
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
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              children: ['الكل', 'معلقة', 'منجزة', 'عاجلة', 'اليوم'].map((f) {
                final selected = filter == f;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(f),
                    selected: selected,
                    selectedColor: p.accent.withValues(alpha: 0.24),
                    onSelected: (_) => setState(() => filter = f),
                    side: BorderSide(color: selected ? p.accent : Colors.white12),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: list.isEmpty
                ? EmptyHint(
                    query.isNotEmpty
                        ? 'مفيش مهام مطابقة للبحث.'
                        : 'لسه مفيش مهام هنا. دوس + وضيف أول مهمة!',
                    actionLabel: query.isNotEmpty ? null : 'مهمة جديدة',
                    onAction: query.isNotEmpty ? null : () => showTaskDialog(context),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(14, 6, 14, 112),
                    itemCount: list.length,
                    itemBuilder: (_, i) {
                      final task = list[i];
                      return Dismissible(
                        key: ValueKey(task['id'] ?? i),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          alignment: Alignment.centerLeft,
                          decoration: BoxDecoration(
                            color: p.danger.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Icon(Icons.delete_outline_rounded, color: p.danger),
                        ),
                        onDismissed: (_) async {
                          final backupTask = Map<String, dynamic>.from(task);
                          final idx = s.tasks.indexWhere((x) => x['id'] == task['id']);
                          s.tasks.removeWhere((x) => x['id'] == task['id']);
                          await s.save();
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text('تم حذف المهمة'),
                              action: SnackBarAction(
                                label: 'تراجع',
                                onPressed: () async {
                                  if (idx >= 0 && idx <= s.tasks.length) {
                                    s.tasks.insert(idx, backupTask);
                                  } else {
                                    s.tasks.insert(0, backupTask);
                                  }
                                  await s.save();
                                },
                              ),
                            ),
                          );
                        },
                        child: TaskTile(task: task, detailed: true),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: p.accent,
        foregroundColor: Colors.black,
        onPressed: () => showTaskDialog(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('مهمة جديدة', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }
}

class TaskTile extends StatelessWidget {
  final Map<String, dynamic> task;
  final bool detailed;

  const TaskTile({super.key, required this.task, this.detailed = false});

  @override
  Widget build(BuildContext context) {
    final s = AppStore.instance;
    final p = context.palette;
    final done = task['done'] == true;
    final priority = (task['priority'] ?? 'عادية').toString();
    final difficulty = (task['difficulty'] ?? 'متوسطة').toString();
    final subject = (task['subject'] ?? '').toString().trim();
    final minutes = (task['minutes'] as num?)?.toInt() ?? 30;
    final due = (task['due'] ?? '').toString().trim();

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: p.panel,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: done
              ? Colors.white10
              : priority == 'عاجلة'
                  ? p.danger.withValues(alpha: 0.45)
                  : Colors.white.withValues(alpha: 0.06),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Checkbox(
            value: done,
            activeColor: p.accent,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
            onChanged: (v) async {
              final next = v ?? false;
              triggerHaptic(strong: next);
              final unlocked = await s.toggleTaskDone(task, next);
              if (next && context.mounted) {
                showRewardFeedback(
                  context,
                  '${s.nickname} فخور بيك! خلصت المهمة وكسبت مكافأتك 🎉',
                  unlocked: unlocked,
                );
              }
            },
          ),
          Expanded(
            child: InkWell(
              onTap: () => showTaskDialog(context, existing: task),
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      (task['title'] ?? '').toString(),
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14.5,
                        decoration: done ? TextDecoration.lineThrough : null,
                        color: done ? p.muted : p.textPrimary,
                      ),
                    ),
                    if (detailed) ...[
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          if (subject.isNotEmpty)
                            BadgePill(label: subject, color: p.accent),
                          BadgePill(
                            label: '$minutes د',
                            color: const Color(0xFF38BDF8),
                          ),
                          BadgePill(
                            label: difficulty,
                            color: difficultyColor(difficulty, p),
                          ),
                          if (priority == 'عاجلة' || priority == 'عالية')
                            BadgePill(
                              label: priority,
                              color: priorityColor(priority, p),
                            ),
                        ],
                      ),
                    ],
                    if (due.isNotEmpty) ...[
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          Icon(Icons.event_rounded, size: 13, color: p.muted),
                          const SizedBox(width: 4),
                          Text(
                            'الموعد: $due',
                            style: TextStyle(color: p.muted, fontSize: 11),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          if (detailed)
            PopupMenuButton<String>(
              icon: Icon(Icons.more_vert_rounded, color: p.muted, size: 20),
              onSelected: (v) async {
                if (v == 'focus') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => FocusPage(
                        initialTaskTitle: (task['title'] ?? '').toString(),
                        initialMinutes: minutes.clamp(5, 90),
                      ),
                    ),
                  );
                } else if (v == 'memory') {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => MemoriesPage(initialTaskId: task['id']?.toString())));
                } else if (v == 'edit') {
                  await showTaskDialog(context, existing: task);
                } else if (v == 'duplicate') {
                  final copy = Map<String, dynamic>.from(task)
                    ..['id'] = uuid.v4()
                    ..['done'] = false
                    ..['rewarded'] = false
                    ..remove('completedAt')
                    ..['createdAt'] = DateTime.now().millisecondsSinceEpoch;
                  s.tasks.insert(0, copy);
                  await s.save();
                } else if (v == 'delete') {
                  s.tasks.removeWhere((x) => x['id'] == task['id']);
                  await s.save();
                }
              },
              itemBuilder: (_) => [
                const PopupMenuItem(value: 'focus', child: Text('ابدأ جلسة تركيز عليها')),
                if (done) const PopupMenuItem(value: 'memory', child: Text('أضف إلى ذكرياتي')),
                const PopupMenuItem(value: 'edit', child: Text('تعديل')),
                const PopupMenuItem(value: 'duplicate', child: Text('تكرار المهمة')),
                const PopupMenuItem(value: 'delete', child: Text('حذف')),
              ],
            ),
        ],
      ),
    );
  }
}

Future<void> showTaskDialog(
  BuildContext context, {
  Map<String, dynamic>? existing,
}) async {
  final titleCtrl = TextEditingController(text: (existing?['title'] ?? '').toString());
  final subjectCtrl = TextEditingController(text: (existing?['subject'] ?? '').toString());
  final minutesCtrl = TextEditingController(text: '${existing?['minutes'] ?? 30}');
  final notesCtrl = TextEditingController(text: (existing?['notes'] ?? '').toString());
  String difficulty = (existing?['difficulty'] ?? 'متوسطة').toString();
  String priority = (existing?['priority'] ?? 'عادية').toString();
  DateTime? due = existing?['due'] == null || existing!['due'].toString().isEmpty
      ? null
      : DateTime.tryParse(existing['due'].toString().replaceAll('/', '-'));

  final existingSubjects = AppStore.instance.subjectNames;

  await showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, set) {
        final p = context.palette;
        return AlertDialog(
          title: Text(existing == null ? 'مهمة جديدة' : 'تعديل المهمة'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: titleCtrl,
                  autofocus: existing == null,
                  decoration: const InputDecoration(labelText: 'اسم المهمة *'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: subjectCtrl,
                  decoration: const InputDecoration(labelText: 'المادة (اختياري)'),
                ),
                if (existingSubjects.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: existingSubjects.take(6).map((name) {
                      return ActionChip(
                        label: Text(name, style: const TextStyle(fontSize: 11)),
                        visualDensity: VisualDensity.compact,
                        onPressed: () => set(() => subjectCtrl.text = name),
                      );
                    }).toList(),
                  ),
                ],
                const SizedBox(height: 10),
                TextField(
                  controller: minutesCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'المدة بالدقايق'),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  children: [15, 30, 45, 60, 90].map((m) {
                    return ActionChip(
                      label: Text('$m د', style: const TextStyle(fontSize: 11)),
                      visualDensity: VisualDensity.compact,
                      onPressed: () => set(() => minutesCtrl.text = '$m'),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: ['سهلة', 'متوسطة', 'صعبة'].contains(difficulty)
                      ? difficulty
                      : 'متوسطة',
                  decoration: const InputDecoration(labelText: 'الصعوبة'),
                  items: ['سهلة', 'متوسطة', 'صعبة']
                      .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                      .toList(),
                  onChanged: (v) => set(() => difficulty = v ?? 'متوسطة'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: ['منخفضة', 'عادية', 'عالية', 'عاجلة'].contains(priority)
                      ? priority
                      : 'عادية',
                  decoration: const InputDecoration(labelText: 'الأولوية'),
                  items: ['منخفضة', 'عادية', 'عالية', 'عاجلة']
                      .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                      .toList(),
                  onChanged: (v) => set(() => priority = v ?? 'عادية'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: notesCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'ملاحظات إضافية (اختياري)'),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final now = DateTime.now();
                          final d = await showDatePicker(
                            context: ctx,
                            firstDate: now.subtract(const Duration(days: 30)),
                            lastDate: now.add(const Duration(days: 730)),
                            initialDate: due ?? now,
                          );
                          if (d != null) set(() => due = d);
                        },
                        icon: Icon(Icons.event_rounded, color: p.accent, size: 18),
                        label: Text(
                          due == null
                              ? 'موعد نهائي'
                              : DateFormat('yyyy/MM/dd').format(due!),
                        ),
                      ),
                    ),
                    if (due != null)
                      IconButton(
                        tooltip: 'إزالة الموعد',
                        onPressed: () => set(() => due = null),
                        icon: const Icon(Icons.close_rounded, size: 18),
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
                final map = existing ??
                    {
                      'id': uuid.v4(),
                      'done': false,
                      'rewarded': false,
                      'createdAt': DateTime.now().millisecondsSinceEpoch,
                    };
                map.addAll({
                  'title': titleCtrl.text.trim(),
                  'subject': subjectCtrl.text.trim(),
                  'minutes': (int.tryParse(minutesCtrl.text) ?? 30).clamp(5, 600),
                  'difficulty': difficulty,
                  'priority': priority,
                  'notes': notesCtrl.text.trim(),
                });
                if (due != null) {
                  map['due'] = DateFormat('yyyy/MM/dd').format(due!);
                } else {
                  map.remove('due');
                }
                if (existing == null) AppStore.instance.tasks.insert(0, map);
                await AppStore.instance.save();
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('حفظ'),
            ),
          ],
        );
      },
    ),
  );
  titleCtrl.dispose();
  subjectCtrl.dispose();
  minutesCtrl.dispose();
  notesCtrl.dispose();
}
