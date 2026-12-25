import 'dart:math';

import 'app_store.dart';

/// Rich, context-aware Egyptian Arabic (and English) phrases spoken by the
/// user's custom-named chick mascot inside the app and in external notifications.
class ChickPhrases {
  ChickPhrases._();
  static final _rng = Random();

  static String _pick(List<String> list) => list[_rng.nextInt(list.length)];

  static String buddyName(AppStore s) {
    final n = s.nickname.trim();
    return n.isEmpty ? (s.languageCode == 'en' ? 'Da7' : 'دح') : n;
  }

  static String smartDailyMessage(AppStore store) {
    final en = store.languageCode == 'en';
    final buddy = buddyName(store);
    final user = store.userName.trim().isEmpty ? (en ? 'champ' : 'صاحبي') : store.userName.trim();
    final pending = store.pendingTasksCount;
    final doneToday = store.completedTodayCount;
    final last = DateTime.fromMillisecondsSinceEpoch(store.previousActiveAt);
    final inactiveDays = DateTime.now().difference(last).inDays;
    final hour = DateTime.now().hour;
    final nextExam = store.nextUpcomingExam;
    final examDays = nextExam == null ? 999 : store.examDaysRemaining(nextExam);

    if (en) {
      if (examDays >= 0 && examDays <= 3) {
        return _pick([
          '$buddy says: Exam in $examDays day(s)! Quick review now beats panic later 🔥',
          'Heads up $user! $buddy is locking in with you for ${nextExam?['title']} 📚',
        ]);
      }
      if (pending == 0) {
        return _pick([
          'Zero pending tasks! $buddy is proud of you, $user 🎉',
          'All clear! Open Yalla Da7 and set a tiny new win with $buddy ✨',
        ]);
      }
      if (doneToday >= 3) {
        return _pick([
          '$doneToday tasks crushed today! $buddy says take a quick breather 🔥',
          'Unstoppable energy today, $user! $buddy is cheering for you 🏆',
        ]);
      }
      if (inactiveDays >= 2) {
        return _pick([
          '$buddy missed you! Got $pending tasks waiting—let’s knock out one easy win? 🐥',
          'Welcome back $user! Just 15 minutes with $buddy gets the momentum rolling ⚡',
        ]);
      }
      if (store.studyStreak >= 3) {
        return _pick([
          '${store.studyStreak}-day streak burning bright! $buddy won’t let it break 🔥',
          'Keep that ${store.studyStreak}-day streak alive, $user! $pending tasks left 🎯',
        ]);
      }
      if (pending == 1) {
        return _pick([
          'Only 1 task left! Finish it and celebrate with $buddy 💗',
          'One final mission today, $user — $buddy believes in you! 🚀',
        ]);
      }
      return _pick([
        '$pending tasks waiting. Grab a ${store.focusMinutes}-min focus session with $buddy 🎯',
        'One step at a time, $user — $buddy is right beside you ✨',
      ]);
    }

    // Egyptian Arabic — context-aware!
    if (examDays >= 0 && examDays <= 3) {
      final title = (nextExam?['title'] ?? 'امتحانك').toString();
      return _pick([
        'يا $user! امتحان $title باقي عليه ${examDays == 0 ? "النهارده" : examDays == 1 ? "يوم واحد" : "$examDays أيام"}، $buddy بيقولك شد حيلك وراجع أهم النقط 📚🔥',
        'الوقت بيعدي يا وحش! $buddy معاك في مراجعة $title خطوة بخطوة 💪',
      ]);
    }

    if (pending == 0) {
      return _pick([
        'رايق يا $user! مفيش عليك أي مهام دلوقتي، $buddy فخور بيك 😎🎉',
        'قَفّلت اللي عليك كله! افتح Yalla Da7 وحطلك هدف صغنن جديد مع $buddy ✨',
        'يا سلام على الدلع! $buddy بيقولك خد بريك حلو أو حضّر خطة بكرة 🐥☕',
      ]);
    }

    if (doneToday >= 3) {
      return _pick([
        'إيه العظمة دي يا $user؟ خلّصت $doneToday مهام النهارده! $buddy بيسقفلك 👏🔥',
        'أنت في فورمة عالية النهارده! $buddy بيقولك خد 10 دقايق راحة وبعدها قرر تكمّل ولا لأ 🌟',
        'دماغ شغالة نار ما شاء الله! $doneToday مهام خلصوا، $buddy فخور بيك جداً 🏆',
      ]);
    }

    if (inactiveDays >= 2) {
      return _pick([
        'فينك يا $user؟ وحشت $buddy! عندك $pending مهام مستنياك، نبدأ بحاجة خفيفة؟ 🐥💗',
        'عوداً حميداً يا بطل! $buddy مش ناسي لك، يلا نسخن بـ 15 دقيقة تركيز بس ⚡',
        'يا عم سبتنا ليه؟ 😅 $buddy محضّرلك قهوتك الوهمية ومستنيك تبدأ بأسهل مهمة!',
      ]);
    }

    if (store.studyStreak >= 3) {
      return _pick([
        'ستريك ${store.studyStreak} أيام مولّع 🔥 $buddy بيقولك اوعى توقعه النهارده!',
        'الله ينور عليك يا $user! ${store.studyStreak} أيام ورا بعض، كمّل مع $buddy وخليك أسطورة 👑',
      ]);
    }

    if (pending >= 5) {
      return _pick([
        'متتخضش من الـ $pending مهام يا $user! $buddy بيقولك اختار واحدة بس واقطعها حتة حتة 🧩',
        'واحدة واحدة يا بطل، مش لازم كله في نفس اللحظة! $buddy معاك نبدأ بأهم واحدة 🚀',
        'كوباية الشاي أو النسكافيه وابدأ بأسهل مهمة من الـ $pending، و$buddy هيشجعك ☕🐥',
      ]);
    }

    if (pending == 1) {
      return _pick([
        'فاضلك مهمة واحدة بس وتقفل اليوم! $buddy بيقولك خلّصها وريح دماغك 💗',
        'آخر خطوة يا $user! مهمة يتيمة واقفة بينك وبين الروقان، يلا نجيبها مع $buddy 🎯',
      ]);
    }

    if (hour >= 22 || hour < 5) {
      return _pick([
        'سهران بتذاكر يا بطل؟ $buddy معاك، بس متنساش تنام عشان مخك يفتكر المعلومات 🌙✨',
        'جو الليل ده للتركيز التقيل! خد ${store.focusMinutes} دقيقة مع $buddy ونام مرتاح 🌌',
      ]);
    }

    if (hour < 12) {
      return _pick([
        'صباح الفل والانطلاق يا $user! $buddy بيقولك نبدأ يومنا بأول مهمة؟ ☀️🐥',
        'يا صباح الإنجاز! عندك $pending مهام، يلا نجيبهم مع $buddy بدري بدري 🚀',
      ]);
    }

    return _pick([
      'عندك $pending مهام مستنياك يا $user. خد ${store.focusMinutes} دقيقة تركيز مع $buddy وهتلاقيهم خلصوا! 🎯',
      'خطوة صغيرة النهارده بتعمل فرق كبير بكرة — $buddy في ضهرك دايماً ✨',
      'لو كسلان، جرب قاعدة الـ 5 دقايق بس مع $buddy… وهتكمل لوحدك 😉',
    ]);
  }

  static String taskCompletedMessage(AppStore store, String taskTitle, int coins, int xp) {
    final buddy = buddyName(store);
    if (store.languageCode == 'en') {
      return '$buddy is hyped! Finished "$taskTitle" (+$coins Coins, +$xp XP) 🎉';
    }
    return _pick([
      'عاش يا بطل! خلّصت "$taskTitle" وكسبت $coins Coins و$xp XP — $buddy بيسقفلك! 🎉',
      'الله ينور عليك! مهمة "$taskTitle" في الجيب، و$buddy زوّدك $coins Coins و$xp XP 🔥',
      'دحّاح أصلي! "$taskTitle" خلصت خلاص، يلا شوف اللي بعدها مع $buddy 💪',
    ]);
  }

  static String focusCompletedMessage(AppStore store, int minutes, int coins, int xp) {
    final buddy = buddyName(store);
    if (store.languageCode == 'en') {
      return '$buddy cheers: $minutes min focus done! +$coins Coins, +$xp XP 🎯';
    }
    return _pick([
      'إيه التركيز الحديدي ده! $minutes دقيقة مع $buddy وكسبت $coins Coins و$xp XP 🎯🔥',
      'برافو يا وحش! دماغك تستاهل بريك صغير دلوقتي — $buddy فخور بيك 🌟',
      'جلسة $minutes دقيقة في الجون! كمّل على نفس النسق يا بطل مع $buddy 👑',
    ]);
  }
}
