import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'core/app_locale.dart';
import 'core/app_store.dart';
import 'core/app_theme.dart';
import 'screens/home_page.dart';
import 'screens/more_page.dart';
import 'screens/onboarding_page.dart';
import 'screens/planner_page.dart';
import 'screens/schedule_page.dart';
import 'screens/tasks_page.dart';
import 'services/notice_service.dart';
import 'widgets/common_widgets.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('ar');
  await initializeDateFormatting('en');
  await AppStore.instance.load();
  await NoticeService.instance.initialize();
  await NoticeService.instance.syncSmartNudge(AppStore.instance);
  await AppStore.instance.markActiveNow();
  runApp(const YallaDa7App());
}

class YallaDa7App extends StatelessWidget {
  const YallaDa7App({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppStore.instance,
      builder: (context, _) {
        final store = AppStore.instance;
        final palette = paletteFor(store.selectedTheme);
        return AppPaletteScope(
          palette: palette,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Yalla Da7',
            locale: Locale(store.languageCode),
            supportedLocales: const [Locale('ar'), Locale('en')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: ThemeData(
              brightness: Brightness.dark,
              scaffoldBackgroundColor: palette.bg,
              colorScheme: ColorScheme.dark(
                primary: palette.accent,
                secondary: palette.secondaryAccent,
                surface: palette.panel,
              ),
              useMaterial3: true,
              fontFamily: 'Roboto',
              appBarTheme: const AppBarTheme(
                backgroundColor: Colors.transparent,
                elevation: 0,
                surfaceTintColor: Colors.transparent,
              ),
              cardTheme: CardThemeData(
                color: palette.panel.withValues(alpha: 0.85),
                elevation: 0,
              ),
              filledButtonTheme: FilledButtonThemeData(
                style: FilledButton.styleFrom(
                  backgroundColor: palette.accent,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              inputDecorationTheme: InputDecorationTheme(
                filled: true,
                fillColor: palette.panel.withValues(alpha: 0.85),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: palette.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: palette.accent, width: 1.5),
                ),
              ),
            ),
            builder: (context, child) {
              return Directionality(
                textDirection: store.languageCode == 'en' ? TextDirection.ltr : TextDirection.rtl,
                child: child ?? const SizedBox.shrink(),
              );
            },
            home: const SplashGate(),
          ),
        );
      },
    );
  }
}

class SplashGate extends StatefulWidget {
  const SplashGate({super.key});
  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1400), () {
      if (!mounted) return;
      final next = AppStore.instance.onboardingDone
          ? const MainShell()
          : const OnboardingPage();
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 420),
          pageBuilder: (_, __, ___) => next,
          transitionsBuilder: (_, anim, __, child) =>
              FadeTransition(opacity: anim, child: child),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = AppStore.instance;
    return Scaffold(
      body: FuturisticBackdrop(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.72, end: 1.0),
                duration: const Duration(milliseconds: 900),
                curve: Curves.elasticOut,
                builder: (_, scale, child) => Transform.scale(scale: scale, child: child),
                child: const AppLogoOrb(size: 128),
              ),
              const SizedBox(height: 18),
              ShaderMask(
                shaderCallback: (bounds) => LinearGradient(
                  colors: [p.accent, p.secondaryAccent],
                ).createShader(bounds),
                child: const Text(
                  'Yalla Da7',
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: 1.4,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                s.onboardingDone
                    ? 'رفيقك المستقبلي "${s.nickname}" جاهز ✨'
                    : 'مستقبل تنظيم مذاكرتك يبدأ هنا ✨',
                style: const TextStyle(color: Colors.white70, fontSize: 14.5),
              ),
              const SizedBox(height: 52),
              BadgePill(
                label: 'POWERED BY JOHN MAGDY',
                color: p.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final pages = [
      HomePage(onOpenTasksTab: () => setState(() => index = 1)),
      const TasksPage(),
      const PlannerPage(),
      const SchedulePage(),
      const MorePage(),
    ];

    final navItems = [
      (Icons.home_rounded, tr('الرئيسية', 'Home')),
      (Icons.task_alt_rounded, tr('المهام', 'Tasks')),
      (Icons.auto_awesome_rounded, tr('خطتي', 'Planner')),
      (Icons.calendar_month_rounded, tr('جدولي', 'Schedule')),
      (Icons.grid_view_rounded, tr('المزيد', 'More')),
    ];

    return Scaffold(
      extendBody: true,
      body: FuturisticBackdrop(
        child: SafeArea(
          bottom: false,
          child: IndexedStack(index: index, children: pages),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              height: 68,
              decoration: BoxDecoration(
                color: p.panel.withValues(alpha: 0.78),
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: p.accent.withValues(alpha: 0.28), width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.45),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: List.generate(navItems.length, (i) {
                  final active = index == i;
                  final item = navItems[i];
                  return Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () {
                        triggerHaptic();
                        setState(() => index = i);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                        decoration: BoxDecoration(
                          gradient: active
                              ? LinearGradient(
                                  colors: [
                                    p.accent.withValues(alpha: 0.26),
                                    p.secondaryAccent.withValues(alpha: 0.14),
                                  ],
                                )
                              : null,
                          borderRadius: BorderRadius.circular(18),
                          border: active
                              ? Border.all(color: p.accent.withValues(alpha: 0.45))
                              : null,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              item.$1,
                              size: active ? 23 : 21,
                              color: active ? p.accent : p.muted,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              item.$2,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: active ? FontWeight.w800 : FontWeight.w500,
                                color: active ? p.textPrimary : p.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
