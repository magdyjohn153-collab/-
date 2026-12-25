import 'package:flutter/material.dart';

class ThemePalette {
  final String id;
  final String name;
  final Color bg;
  final Color accent;
  final Color secondaryAccent;
  final Color panel;
  final Color panelAlt;
  final String rarity;

  const ThemePalette({
    required this.id,
    required this.name,
    required this.bg,
    required this.accent,
    required this.secondaryAccent,
    required this.panel,
    required this.panelAlt,
    required this.rarity,
  });

  Color get muted => const Color(0xFF9EA3B8);
  Color get textPrimary => const Color(0xFFF6F7FF);
  Color get border => accent.withValues(alpha: 0.28);
  Color get glassFill => panel.withValues(alpha: 0.72);
  Color get softAccent => accent.withValues(alpha: 0.14);
  Color get success => const Color(0xFF34D399);
  Color get warning => const Color(0xFFFBBF24);
  Color get danger => const Color(0xFFFB7185);
}

const List<ThemePalette> appThemes = [
  ThemePalette(id: 'theme_0', name: 'سايبر بينك', bg: Color(0xFF06060D), accent: Color(0xFFFF4FA3), secondaryAccent: Color(0xFF38BDF8), panel: Color(0xFF121220), panelAlt: Color(0xFF281227), rarity: 'أساسي'),
  ThemePalette(id: 'theme_1', name: 'أورورا سماوي', bg: Color(0xFF040D18), accent: Color(0xFF38BDF8), secondaryAccent: Color(0xFF2DD4BF), panel: Color(0xFF0D1F30), panelAlt: Color(0xFF122D48), rarity: 'أساسي'),
  ThemePalette(id: 'theme_2', name: 'دهب مستقبلي', bg: Color(0xFF0D0B06), accent: Color(0xFFFFC857), secondaryAccent: Color(0xFFFB923C), panel: Color(0xFF1F1A10), panelAlt: Color(0xFF302614), rarity: 'أساسي'),
  ThemePalette(id: 'theme_3', name: 'نيون لافندر', bg: Color(0xFF0A0714), accent: Color(0xFFB794F4), secondaryAccent: Color(0xFFE879F9), panel: Color(0xFF1A142B), panelAlt: Color(0xFF291D42), rarity: 'أساسي'),
  ThemePalette(id: 'theme_4', name: 'ماتريكس زمردي', bg: Color(0xFF04120E), accent: Color(0xFF34D399), secondaryAccent: Color(0xFF38BDF8), panel: Color(0xFF0E231B), panelAlt: Color(0xFF143528), rarity: 'أساسي'),
  ThemePalette(id: 'theme_5', name: 'بلازما روز', bg: Color(0xFF14070B), accent: Color(0xFFFB7185), secondaryAccent: Color(0xFFFBBF24), panel: Color(0xFF261218), panelAlt: Color(0xFF3A1A23), rarity: 'نادر'),
  ThemePalette(id: 'theme_6', name: 'هايبر إنديجو', bg: Color(0xFF080814), accent: Color(0xFF818CF8), secondaryAccent: Color(0xFF67E8F9), panel: Color(0xFF181A30), panelAlt: Color(0xFF24274A), rarity: 'نادر'),
  ThemePalette(id: 'theme_7', name: 'سولار أمبر', bg: Color(0xFF120B05), accent: Color(0xFFF59E0B), secondaryAccent: Color(0xFFFB7185), panel: Color(0xFF241B0E), panelAlt: Color(0xFF382914), rarity: 'نادر'),
  ThemePalette(id: 'theme_8', name: 'أكوا تيل', bg: Color(0xFF061314), accent: Color(0xFF2DD4BF), secondaryAccent: Color(0xFF60A5FA), panel: Color(0xFF11282B), panelAlt: Color(0xFF183A3E), rarity: 'نادر'),
  ThemePalette(id: 'theme_9', name: 'ألترا ماجنتا', bg: Color(0xFF120714), accent: Color(0xFFE879F9), secondaryAccent: Color(0xFF38BDF8), panel: Color(0xFF231329), panelAlt: Color(0xFF361B40), rarity: 'نادر'),
  ThemePalette(id: 'theme_10', name: 'تيتانيوم دارك', bg: Color(0xFF0A0A0D), accent: Color(0xFFE5E7EB), secondaryAccent: Color(0xFF94A3B8), panel: Color(0xFF1C1C22), panelAlt: Color(0xFF2C2C36), rarity: 'نادر'),
  ThemePalette(id: 'theme_11', name: 'فولكانو طاقة', bg: Color(0xFF130B06), accent: Color(0xFFFB923C), secondaryAccent: Color(0xFFFBBF24), panel: Color(0xFF261810), panelAlt: Color(0xFF3B2416), rarity: 'مميز'),
  ThemePalette(id: 'theme_12', name: 'كوانتم أزرق', bg: Color(0xFF060C15), accent: Color(0xFF60A5FA), secondaryAccent: Color(0xFFA78BFA), panel: Color(0xFF122031), panelAlt: Color(0xFF1B304A), rarity: 'مميز'),
  ThemePalette(id: 'theme_13', name: 'هولو بينك', bg: Color(0xFF10070D), accent: Color(0xFFF472B6), secondaryAccent: Color(0xFFC084FC), panel: Color(0xFF241320), panelAlt: Color(0xFF381C30), rarity: 'مميز'),
  ThemePalette(id: 'theme_14', name: 'لايم فولت', bg: Color(0xFF09130C), accent: Color(0xFFA3E635), secondaryAccent: Color(0xFF2DD4BF), panel: Color(0xFF162415), panelAlt: Color(0xFF22381F), rarity: 'مميز'),
  ThemePalette(id: 'theme_15', name: 'كريستال آيس', bg: Color(0xFF070E14), accent: Color(0xFF67E8F9), secondaryAccent: Color(0xFF818CF8), panel: Color(0xFF14222B), panelAlt: Color(0xFF1E3240), rarity: 'مميز'),
  ThemePalette(id: 'theme_16', name: 'نيون كوفي', bg: Color(0xFF110C0B), accent: Color(0xFFD6A77A), secondaryAccent: Color(0xFFFDE68A), panel: Color(0xFF261A15), panelAlt: Color(0xFF38271F), rarity: 'مميز'),
  ThemePalette(id: 'theme_17', name: 'جلاكسي دييب', bg: Color(0xFF080A14), accent: Color(0xFF93C5FD), secondaryAccent: Color(0xFFF472B6), panel: Color(0xFF182032), panelAlt: Color(0xFF24304A), rarity: 'مميز'),
  ThemePalette(id: 'theme_18', name: 'أوميجا جولد', bg: Color(0xFF120C07), accent: Color(0xFFFDE68A), secondaryAccent: Color(0xFFF59E0B), panel: Color(0xFF271F12), panelAlt: Color(0xFF3A2E1A), rarity: 'مميز'),
  ThemePalette(id: 'theme_19', name: 'سايبر مينت', bg: Color(0xFF061013), accent: Color(0xFF5EEAD4), secondaryAccent: Color(0xFF34D399), panel: Color(0xFF132227), panelAlt: Color(0xFF1C353C), rarity: 'أسطوري'),
  ThemePalette(id: 'theme_20', name: 'كورال نيو', bg: Color(0xFF130709), accent: Color(0xFFFCA5A5), secondaryAccent: Color(0xFFFF4FA3), panel: Color(0xFF261317), panelAlt: Color(0xFF3A1C22), rarity: 'أسطوري'),
  ThemePalette(id: 'theme_21', name: 'نوفا فيوليت', bg: Color(0xFF090911), accent: Color(0xFFC4B5FD), secondaryAccent: Color(0xFF67E8F9), panel: Color(0xFF1B1729), panelAlt: Color(0xFF2B2440), rarity: 'أسطوري'),
  ThemePalette(id: 'theme_22', name: 'إنيرجي لايم', bg: Color(0xFF0B1007), accent: Color(0xFFBEF264), secondaryAccent: Color(0xFF38BDF8), panel: Color(0xFF1D2412), panelAlt: Color(0xFF2C381A), rarity: 'أسطوري'),
  ThemePalette(id: 'theme_23', name: 'أكوا فيوتشر', bg: Color(0xFF080A12), accent: Color(0xFF67E8F9), secondaryAccent: Color(0xFFE879F9), panel: Color(0xFF191F32), panelAlt: Color(0xFF252E4A), rarity: 'أسطوري'),
  ThemePalette(id: 'theme_24', name: 'أوركيد كوسموس', bg: Color(0xFF130713), accent: Color(0xFFF0ABFC), secondaryAccent: Color(0xFFFF4FA3), panel: Color(0xFF29142B), panelAlt: Color(0xFF3F1E42), rarity: 'أسطوري'),
];

ThemePalette paletteFor(String themeId) {
  for (final t in appThemes) {
    if (t.id == themeId) return t;
  }
  return appThemes.first;
}

class AppPaletteScope extends InheritedWidget {
  final ThemePalette palette;

  const AppPaletteScope({
    super.key,
    required this.palette,
    required super.child,
  });

  static ThemePalette of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppPaletteScope>();
    return scope?.palette ?? appThemes.first;
  }

  @override
  bool updateShouldNotify(AppPaletteScope oldWidget) =>
      palette.id != oldWidget.palette.id;
}

extension ThemeContextExt on BuildContext {
  ThemePalette get palette => AppPaletteScope.of(this);
  Color get accent => palette.accent;
  Color get secondaryAccent => palette.secondaryAccent;
  Color get bg => palette.bg;
  Color get panel => palette.panel;
  Color get panelAlt => palette.panelAlt;
  Color get muted => palette.muted;
  Color get textPrimary => palette.textPrimary;
}

const List<String> avatarNames = [
  'الكتكوت الفضائي', 'الطالب الذكي', 'النابغة', 'ثعلب التركيز', 'باندا هادي',
  'قطة المذاكرة', 'ضفدع النجاح', 'أرنب سريع', 'نمر القوة', 'كوالا رايق',
  'شامبانزي شاطر', 'دب مجتهد', 'يونيكورن الحلم', 'تنين الأساطير', 'بيكسل برو',
  'روبوت التركيز', 'شبح الليل', 'ساحر المعادلات', 'نينجا الوقت', 'سوبر هيرو',
  'فامباير الليل', 'جنية الإلهام', 'بطريق القطب', 'بومة الحكمة', 'ذئب القمة',
];

const List<String> avatarFallbackEmojis = [
  '🐥', '🧑🏻‍🎓', '👩🏻‍🎓', '🦊', '🐼',
  '🐱', '🐸', '🐰', '🐯', '🐨',
  '🐵', '🐻', '🦄', '🐲', '👾',
  '🤖', '👻', '🧙', '🥷', '🦸',
  '🧛', '🧚', '🐧', '🦉', '🐺',
];

const List<String> wearNames = [
  'تيشيرت سايبر', 'كاب التركيز', 'نظارة هولو', 'شنطة الكتب', 'كوتشي الانطلاق',
  'جاكيت النجوم', 'سماعة عازلة', 'تاج التفوق', 'كوفية دافية', 'جوانتي مريح',
  'فيونكة أنيقة', 'نظارة نيون', 'خوذة فضاء', 'شراب مريح', 'بوت المغامرة',
  'شنطة لابتوب', 'ساعة ذكية', 'خاتم الحظ', 'عصا الطاقة', 'أجنحة الإنجاز',
  'درع الصبر', 'سيف العزيمة', 'باك باك سفر', 'دبدوب لطيف', 'زهرة الربيع',
  'نجمة ساطعة', 'لمعة الأبطال', 'عملة ذهبية', 'يد تحكم', 'مايك برو',
];

const List<String> wearEmojis = [
  '👕', '🧢', '👓', '🎒', '👟',
  '🧥', '🎧', '👑', '🧣', '🧤',
  '🎀', '🕶️', '🪖', '🧦', '🥾',
  '👜', '⌚', '💍', '🪄', '🪽',
  '🛡️', '⚔️', '🧳', '🧸', '🌸',
  '⭐', '💫', '🪙', '🎮', '🎙️',
];

String rarityForIndex(int index) {
  if (index < 8) return 'أساسي';
  if (index < 16) return 'نادر';
  if (index < 23) return 'مميز';
  return 'أسطوري';
}

Color rarityColor(String rarity) {
  switch (rarity) {
    case 'أسطوري':
      return const Color(0xFFF59E0B);
    case 'مميز':
      return const Color(0xFFA78BFA);
    case 'نادر':
      return const Color(0xFF38BDF8);
    default:
      return const Color(0xFF94A3B8);
  }
}

const List<Color> subjectColors = [
  Color(0xFFFF4FA3),
  Color(0xFF38BDF8),
  Color(0xFF34D399),
  Color(0xFFFBBF24),
  Color(0xFFA78BFA),
  Color(0xFFFB7185),
  Color(0xFF2DD4BF),
  Color(0xFFFB923C),
];
