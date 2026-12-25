import 'package:flutter/material.dart';

import '../core/app_locale.dart';
import '../core/app_store.dart';
import '../core/app_theme.dart';
import '../main.dart';
import '../widgets/common_widgets.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _chickCtrl = TextEditingController(text: 'دح');

  final List<String> _suggestions = const ['دح', 'نوفا', 'صقر', 'كوكي', 'زيرو', 'شعلة'];

  @override
  void initState() {
    super.initState();
    final s = AppStore.instance;
    if (s.userName != 'صاحبي') _nameCtrl.text = s.userName;
    if (s.nickname.isNotEmpty) _chickCtrl.text = s.nickname;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _chickCtrl.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    triggerHaptic(strong: true);
    await AppStore.instance.completeOnboarding(
      name: _nameCtrl.text,
      chickName: _chickCtrl.text,
    );
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 420),
        pageBuilder: (_, __, ___) => const MainShell(),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final previewName = _chickCtrl.text.trim().isEmpty ? 'دح' : _chickCtrl.text.trim();

    return Scaffold(
      body: FuturisticBackdrop(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: GlassCard(
                padding: const EdgeInsets.all(24),
                radius: 28,
                borderColor: p.accent.withValues(alpha: 0.4),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'ar', label: Text('العربية')),
                        ButtonSegment(value: 'en', label: Text('English')),
                      ],
                      selected: {AppStore.instance.languageCode},
                      onSelectionChanged: (v) async {
                        AppStore.instance.languageCode = v.first;
                        await AppStore.instance.save(syncNotice: false);
                        if (mounted) setState(() {});
                      },
                    ),
                    const SizedBox(height: 16),
                    const AppLogoOrb(size: 92),
                    const SizedBox(height: 16),
                    ShaderMask(
                      shaderCallback: (bounds) => LinearGradient(
                        colors: [p.accent, p.secondaryAccent],
                      ).createShader(bounds),
                      child: Text(
                        tr('أهلاً بيك في Yalla Da7', 'Welcome to Yalla Da7'),
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'سمّي كتكوتك المستقبلي عشان يوصلك باسمه في كل مكان جوه وبره التطبيق ✨',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: p.muted, fontSize: 13, height: 1.5),
                    ),
                    const SizedBox(height: 22),
                    TextField(
                      controller: _nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'اسمك إيه؟',
                        prefixIcon: Icon(Icons.person_rounded),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _chickCtrl,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'اسم الكتكوت (رفيقك الذكي) *',
                        prefixIcon: Icon(Icons.auto_awesome_rounded),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      alignment: WrapAlignment.center,
                      children: _suggestions.map((s) {
                        final selected = _chickCtrl.text.trim() == s;
                        return ChoiceChip(
                          label: Text(s),
                          selected: selected,
                          onSelected: (_) => setState(() => _chickCtrl.text = s),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: p.bg.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: p.border),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.notifications_active_rounded, color: p.accent, size: 20),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'معاينة الإشعار: "$previewName بيفكّرك 🐥 يلا ننجز خطوة النهارده!"',
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 15),
                        ),
                        onPressed: _start,
                        icon: const Icon(Icons.rocket_launch_rounded),
                        label: Text(
                          tr('يلا نبدأ مع $previewName', 'Launch with $previewName'),
                          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
