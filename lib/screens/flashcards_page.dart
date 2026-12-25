import 'package:flutter/material.dart';

import '../core/app_store.dart';
import '../core/app_theme.dart';
import '../widgets/common_widgets.dart';

class FlashcardsPage extends StatefulWidget {
  const FlashcardsPage({super.key});
  @override
  State<FlashcardsPage> createState() => _FlashcardsPageState();
}

class _FlashcardsPageState extends State<FlashcardsPage> {
  String selectedSubject = 'الكل';

  @override
  Widget build(BuildContext context) {
    final s = AppStore.instance;
    final p = context.palette;
    final subjects = <String>{'الكل'};
    for (final c in s.flashcards) {
      final sub = (c['subject'] ?? '').toString().trim();
      if (sub.isNotEmpty) subjects.add(sub);
    }

    final filtered = s.flashcards.where((c) {
      if (selectedSubject == 'الكل') return true;
      return (c['subject'] ?? '').toString().trim() == selectedSubject;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('كروت المراجعة', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          if (filtered.isNotEmpty)
            TextButton.icon(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => FlashcardStudyPage(cards: filtered.map((e) => Map<String, dynamic>.from(e as Map)).toList()),
                  ),
                );
                if (mounted) setState(() {});
              },
              icon: const Icon(Icons.play_circle_filled_rounded, size: 18),
              label: const Text('وضع المذاكرة'),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: p.accent,
        foregroundColor: Colors.black,
        onPressed: () => _addOrEdit(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('كارت جديد', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          if (subjects.length > 1)
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                children: subjects.map((sub) {
                  final sel = selectedSubject == sub;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(sub),
                      selected: sel,
                      onSelected: (_) => setState(() => selectedSubject = sub),
                    ),
                  );
                }).toList(),
              ),
            ),
          Expanded(
            child: filtered.isEmpty
                ? const EmptyHint(
                    'اعمل كروت سؤال وإجابة، وبعدها دوس "وضع المذاكرة" عشان تقلب الكروت وتختبر نفسك!',
                    emoji: '🃏',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 96),
                    itemCount: filtered.length,
                    itemBuilder: (_, i) {
                      final c = filtered[i];
                      final mastered = ((c['mastered'] as num?)?.toInt() ?? 0) >= 2;
                      final sub = (c['subject'] ?? '').toString().trim();
                      return Card(
                        color: p.panel,
                        margin: const EdgeInsets.only(bottom: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                          side: BorderSide(
                            color: mastered ? p.success.withValues(alpha: 0.4) : Colors.white10,
                          ),
                        ),
                        child: ExpansionTile(
                          leading: Icon(
                            mastered ? Icons.verified_rounded : Icons.style_rounded,
                            color: mastered ? p.success : p.accent,
                          ),
                          title: Text(
                            (c['question'] ?? '').toString(),
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Row(
                            children: [
                              if (sub.isNotEmpty) ...[
                                Text(sub, style: TextStyle(color: p.accent, fontSize: 11.5)),
                                const Text(' • '),
                              ],
                              Text(
                                mastered ? 'متقن ✅' : 'اضغط لعرض الإجابة',
                                style: TextStyle(color: p.muted, fontSize: 11.5),
                              ),
                            ],
                          ),
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  (c['answer'] ?? '').toString(),
                                  style: const TextStyle(fontSize: 15, height: 1.5),
                                ),
                              ),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                TextButton.icon(
                                  onPressed: () => _addOrEdit(existing: c),
                                  icon: const Icon(Icons.edit_rounded, size: 17),
                                  label: const Text('تعديل'),
                                ),
                                IconButton(
                                  icon: Icon(Icons.delete_outline_rounded, color: p.danger),
                                  onPressed: () async {
                                    s.flashcards.removeWhere((x) => x['id'] == c['id']);
                                    await s.save();
                                    setState(() {});
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _addOrEdit({Map<String, dynamic>? existing}) async {
    final qCtrl = TextEditingController(text: (existing?['question'] ?? '').toString());
    final aCtrl = TextEditingController(text: (existing?['answer'] ?? '').toString());
    final subCtrl = TextEditingController(text: (existing?['subject'] ?? '').toString());

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? 'كارت مراجعة جديد' : 'تعديل الكارت'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: qCtrl,
                decoration: const InputDecoration(labelText: 'السؤال أو المصطلح *'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: aCtrl,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'الإجابة أو التعريف *'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: subCtrl,
                decoration: const InputDecoration(labelText: 'المادة (اختياري)'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          FilledButton(
            onPressed: () async {
              if (qCtrl.text.trim().isEmpty || aCtrl.text.trim().isEmpty) return;
              if (existing == null) {
                AppStore.instance.flashcards.add({
                  'id': uuid.v4(),
                  'question': qCtrl.text.trim(),
                  'answer': aCtrl.text.trim(),
                  'subject': subCtrl.text.trim(),
                  'mastered': 0,
                });
              } else {
                existing['question'] = qCtrl.text.trim();
                existing['answer'] = aCtrl.text.trim();
                existing['subject'] = subCtrl.text.trim();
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
    qCtrl.dispose();
    aCtrl.dispose();
    subCtrl.dispose();
  }
}

class FlashcardStudyPage extends StatefulWidget {
  final List<Map<String, dynamic>> cards;
  const FlashcardStudyPage({super.key, required this.cards});

  @override
  State<FlashcardStudyPage> createState() => _FlashcardStudyPageState();
}

class _FlashcardStudyPageState extends State<FlashcardStudyPage> {
  int index = 0;
  bool showAnswer = false;
  int knownCount = 0;
  bool finished = false;

  Future<void> _answer(bool knewIt) async {
    final card = widget.cards[index];
    final current = (card['mastered'] as num?)?.toInt() ?? 0;
    card['mastered'] = knewIt ? current + 1 : 0;
    if (knewIt) knownCount++;
    triggerHaptic(strong: knewIt);
    await AppStore.instance.save(syncNotice: false);

    if (index + 1 >= widget.cards.length) {
      final unlocked = await AppStore.instance.reward(15, 25);
      if (mounted) {
        setState(() => finished = true);
        showRewardFeedback(context, 'خلصت جلسة المراجعة وكسبت 15 Coins و25 XP! 🧠', unlocked: unlocked);
      }
    } else {
      setState(() {
        index++;
        showAnswer = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    if (finished) {
      return Scaffold(
        appBar: AppBar(title: const Text('نتيجة المراجعة')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('🏆', style: TextStyle(fontSize: 64)),
                const SizedBox(height: 12),
                Text(
                  'أنت عرفت $knownCount من ${widget.cards.length} كارت!',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('رجوع للكروت'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final card = widget.cards[index];
    return Scaffold(
      appBar: AppBar(
        title: Text('كارت ${index + 1} من ${widget.cards.length}'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: (index + 1) / widget.cards.length,
                minHeight: 7,
                color: p.accent,
                backgroundColor: Colors.white12,
              ),
            ),
            const Spacer(),
            GestureDetector(
              onTap: () {
                triggerHaptic();
                setState(() => showAnswer = !showAnswer);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                width: double.infinity,
                constraints: const BoxConstraints(minHeight: 260),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: showAnswer ? p.panelAlt : p.panel,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: showAnswer ? p.success.withValues(alpha: 0.5) : p.accent.withValues(alpha: 0.4),
                    width: 2,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    BadgePill(
                      label: showAnswer ? 'الإجابة 💡' : 'السؤال ❓',
                      color: showAnswer ? p.success : p.accent,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      showAnswer
                          ? (card['answer'] ?? '').toString()
                          : (card['question'] ?? '').toString(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, height: 1.5),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      showAnswer ? 'دوس عشان ترجع للسؤال' : 'دوس على الكارت لعرض الإجابة',
                      style: TextStyle(color: p.muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
            const Spacer(),
            if (showAnswer)
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: p.danger,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () => _answer(false),
                      icon: const Icon(Icons.replay_rounded),
                      label: const Text('لسه محتاج أراجعها'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: p.success,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () => _answer(true),
                      icon: const Icon(Icons.check_rounded),
                      label: const Text('فاكرها تمام!'),
                    ),
                  ),
                ],
              )
            else
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                  onPressed: () => setState(() => showAnswer = true),
                  child: const Text('اكشف الإجابة'),
                ),
              ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
