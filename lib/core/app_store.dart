import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../services/notice_service.dart';
import 'chick_phrases.dart';

const uuid = Uuid();

String dateKeyOf(DateTime date) => DateFormat('yyyy-MM-dd').format(date);

class AchievementDef {
  final String id;
  final String title;
  final String description;
  final String icon;
  final int rewardCoins;
  final int rewardXp;

  const AchievementDef({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.rewardCoins,
    required this.rewardXp,
  });
}

const List<AchievementDef> allAchievements = [
  AchievementDef(id: 'first_task', title: 'أول خطوة', description: 'أنجز أول مهمة ليك', icon: '🌱', rewardCoins: 20, rewardXp: 30),
  AchievementDef(id: 'tasks_10', title: 'مكينة إنجاز', description: 'أنجز 10 مهام كاملة', icon: '⚡', rewardCoins: 50, rewardXp: 80),
  AchievementDef(id: 'first_focus', title: 'تركيز ليزر', description: 'خلّص أول جلسة تركيز', icon: '🎯', rewardCoins: 25, rewardXp: 35),
  AchievementDef(id: 'focus_5', title: 'وحش البومودورو', description: 'خلّص 5 جلسات تركيز', icon: '🔥', rewardCoins: 60, rewardXp: 90),
  AchievementDef(id: 'streak_3', title: 'ثبات 3 أيام', description: 'حافظ على ستريك 3 أيام متتالية', icon: '📅', rewardCoins: 40, rewardXp: 60),
  AchievementDef(id: 'streak_7', title: 'أسبوع أسطوري', description: 'حافظ على ستريك 7 أيام متتالية', icon: '👑', rewardCoins: 100, rewardXp: 150),
  AchievementDef(id: 'collector_5', title: 'راعي ستايل', description: 'املك 5 عناصر من المتجر', icon: '🛍️', rewardCoins: 35, rewardXp: 50),
  AchievementDef(id: 'level_5', title: 'المستوى الخامس', description: 'اوصل للمستوى 5 في Yalla Da7', icon: '🏆', rewardCoins: 80, rewardXp: 120),
];

class AppStore extends ChangeNotifier {
  AppStore._();
  static final instance = AppStore._();

  late SharedPreferences prefs;

  final List<Map<String, dynamic>> tasks = [];
  final List<Map<String, dynamic>> memories = [];
  final List<Map<String, dynamic>> events = [];
  final List<Map<String, dynamic>> notes = [];
  final List<Map<String, dynamic>> habits = [];
  final List<Map<String, dynamic>> exams = [];
  final List<Map<String, dynamic>> subjects = [];
  final List<Map<String, dynamic>> flashcards = [];
  final List<Map<String, dynamic>> savedPlan = [];

  final Map<String, int> dailyFocusMinutes = {};
  final Map<String, int> dailyTasksDone = {};

  final Set<String> owned = {'theme_0', 'avatar_0', 'wear_0'};
  final Set<String> achievements = {};

  String equippedWear = 'wear_0';
  String nickname = 'دح';
  String userName = 'صاحبي';
  bool onboardingDone = false;
  String languageCode = 'ar';
  String selectedTheme = 'theme_0';
  String selectedAvatar = 'avatar_0';

  int coins = 120;
  int xp = 0;
  int level = 1;
  int focusMinutes = 25;
  // Persistent background-safe Focus Timer state (survives app exit / relaunch)
  String focusTimerMode = 'focus'; // focus | shortBreak | longBreak
  int focusTimerTotalSeconds = 25 * 60;
  int focusTimerRemainingSeconds = 25 * 60;
  bool focusTimerRunning = false;
  bool focusTimerFinished = false;
  int? focusTimerEndEpochMs;
  String? focusTimerTaskTitle;

  int breakMinutes = 5;
  int dailyGoal = 120;
  int focusSessionsTotal = 0;
  int focusMinutesTotal = 0;
  int studyStreak = 0;
  int bestStreak = 0;
  String lastStudyDate = '';

  String wakeTime = '07:00';
  String sleepTime = '23:00';
  bool notificationsEnabled = true;
  bool hapticsEnabled = true;
  int lastActiveAt = 0;
  int previousActiveAt = 0;

  bool _loaded = false;

  Future<void> load() async {
    prefs = await SharedPreferences.getInstance();
    tasks.clear();
    memories.clear();
    events.clear();
    notes.clear();
    habits.clear();
    exams.clear();
    subjects.clear();
    flashcards.clear();
    savedPlan.clear();
    dailyFocusMinutes.clear();
    dailyTasksDone.clear();
    owned
      ..clear()
      ..addAll({'theme_0', 'avatar_0', 'wear_0'});
    achievements.clear();

    _loadList('tasks', tasks);
    _loadList('memories', memories);
    _loadList('events', events);
    _loadList('notes', notes);
    _loadList('habits', habits);
    _loadList('exams', exams);
    _loadList('subjects', subjects);
    _loadList('flashcards', flashcards);
    _loadList('savedPlan', savedPlan);
    _loadIntMap('dailyFocusMinutes', dailyFocusMinutes);
    _loadIntMap('dailyTasksDone', dailyTasksDone);

    equippedWear = prefs.getString('equippedWear') ?? equippedWear;
    owned.addAll(prefs.getStringList('owned') ?? []);
    achievements.addAll(prefs.getStringList('achievements') ?? []);
    nickname = prefs.getString('nickname') ?? nickname;
    userName = prefs.getString('userName') ?? userName;
    onboardingDone = prefs.getBool('onboardingDone') ?? false;
    languageCode = prefs.getString('languageCode') ?? 'ar';
    selectedTheme = prefs.getString('selectedTheme') ?? selectedTheme;
    selectedAvatar = prefs.getString('selectedAvatar') ?? selectedAvatar;
    coins = prefs.getInt('coins') ?? coins;
    xp = prefs.getInt('xp') ?? xp;
    level = prefs.getInt('level') ?? level;
    focusMinutes = (prefs.getInt('focusMinutes') ?? focusMinutes).clamp(5, 90);
    breakMinutes = (prefs.getInt('breakMinutes') ?? breakMinutes).clamp(1, 30);
    dailyGoal = (prefs.getInt('dailyGoal') ?? dailyGoal).clamp(30, 600);
    focusSessionsTotal = prefs.getInt('focusSessionsTotal') ?? 0;
    focusMinutesTotal = prefs.getInt('focusMinutesTotal') ?? 0;
    studyStreak = prefs.getInt('studyStreak') ?? 0;
    bestStreak = prefs.getInt('bestStreak') ?? 0;
    lastStudyDate = prefs.getString('lastStudyDate') ?? '';
    wakeTime = prefs.getString('wakeTime') ?? wakeTime;
    sleepTime = prefs.getString('sleepTime') ?? sleepTime;
    notificationsEnabled = prefs.getBool('notificationsEnabled') ?? true;
    hapticsEnabled = prefs.getBool('hapticsEnabled') ?? true;

    final nowMs = DateTime.now().millisecondsSinceEpoch;
    previousActiveAt = prefs.getInt('lastActiveAt') ?? nowMs;
    lastActiveAt = previousActiveAt;
    _loaded = true;
    _refreshStreakValidity();
  }

  void _refreshStreakValidity() {
    if (lastStudyDate.isEmpty) {
      studyStreak = 0;
      return;
    }
    final last = DateTime.tryParse(lastStudyDate);
    if (last == null) {
      studyStreak = 0;
      return;
    }
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    final diff = todayDate.difference(DateTime(last.year, last.month, last.day)).inDays;
    if (diff > 1) {
      studyStreak = 0;
    }
  }

  void _loadList(String key, List<Map<String, dynamic>> target) {
    final raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        for (final item in decoded) {
          if (item is Map) target.add(Map<String, dynamic>.from(item));
        }
      }
    } catch (_) {}
  }

  void _loadIntMap(String key, Map<String, int> target) {
    final raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        decoded.forEach((k, v) {
          if (v is num) target[k.toString()] = v.toInt();
        });
      }
    } catch (_) {}
  }

  Future<void> markActiveNow() async {
    lastActiveAt = DateTime.now().millisecondsSinceEpoch;
    await prefs.setInt('lastActiveAt', lastActiveAt);
  }

  Future<void> completeOnboarding({
    required String name,
    required String chickName,
  }) async {
    if (name.trim().isNotEmpty) userName = name.trim();
    if (chickName.trim().isNotEmpty) nickname = chickName.trim();
    onboardingDone = true;
    await save();
  }

  Future<void> save({bool syncNotice = true}) async {
    if (!_loaded) return;
    await prefs.setString('tasks', jsonEncode(tasks));
    await prefs.setString('memories', jsonEncode(memories));
    await prefs.setString('events', jsonEncode(events));
    await prefs.setString('notes', jsonEncode(notes));
    await prefs.setString('habits', jsonEncode(habits));
    await prefs.setString('exams', jsonEncode(exams));
    await prefs.setString('subjects', jsonEncode(subjects));
    await prefs.setString('flashcards', jsonEncode(flashcards));
    await prefs.setString('savedPlan', jsonEncode(savedPlan));
    await prefs.setString('dailyFocusMinutes', jsonEncode(dailyFocusMinutes));
    await prefs.setString('dailyTasksDone', jsonEncode(dailyTasksDone));
    await prefs.setString('equippedWear', equippedWear);
    await prefs.setStringList('owned', owned.toList());
    await prefs.setStringList('achievements', achievements.toList());
    await prefs.setString('nickname', nickname);
    await prefs.setString('userName', userName);
    await prefs.setBool('onboardingDone', onboardingDone);
    await prefs.setString('languageCode', languageCode);
    await prefs.setString('selectedTheme', selectedTheme);
    await prefs.setString('selectedAvatar', selectedAvatar);
    await prefs.setInt('coins', coins);
    await prefs.setInt('xp', xp);
    await prefs.setInt('level', level);
    await prefs.setInt('focusMinutes', focusMinutes);
    await prefs.setInt('breakMinutes', breakMinutes);
    await prefs.setInt('dailyGoal', dailyGoal);
    await prefs.setInt('focusSessionsTotal', focusSessionsTotal);
    await prefs.setInt('focusMinutesTotal', focusMinutesTotal);
    await prefs.setInt('studyStreak', studyStreak);
    await prefs.setInt('bestStreak', bestStreak);
    await prefs.setString('lastStudyDate', lastStudyDate);
    await prefs.setString('wakeTime', wakeTime);
    await prefs.setString('sleepTime', sleepTime);
    await prefs.setBool('notificationsEnabled', notificationsEnabled);
    await prefs.setBool('hapticsEnabled', hapticsEnabled);
    await prefs.setInt('lastActiveAt', lastActiveAt);
    notifyListeners();
    if (syncNotice) {
      await NoticeService.instance.syncSmartNudge(this);
    }
  }

  int get xpForNextLevel => level * 150;
  double get levelProgress => (xp / xpForNextLevel).clamp(0.0, 1.0);
  int get completedTasksCount => tasks.where((t) => t['done'] == true).length;
  int get pendingTasksCount => tasks.where((t) => t['done'] != true).length;

  int get completedTodayCount {
    final today = DateTime.now();
    return tasks.where((t) {
      final stamp = t['completedAt'];
      if (stamp is! int) return false;
      final d = DateTime.fromMillisecondsSinceEpoch(stamp);
      return d.year == today.year && d.month == today.month && d.day == today.day;
    }).length;
  }

  int get focusMinutesToday => dailyFocusMinutes[dateKeyOf(DateTime.now())] ?? 0;

  double get dailyGoalProgress =>
      dailyGoal <= 0 ? 0.0 : (focusMinutesToday / dailyGoal).clamp(0.0, 1.0);

  bool get dailyChallengeClaimed =>
      prefs.getString('challengeClaimedOn') == dateKeyOf(DateTime.now());

  Future<bool> claimDailyChallenge() async {
    if (dailyChallengeClaimed || completedTodayCount < 3) return false;
    await prefs.setString('challengeClaimedOn', dateKeyOf(DateTime.now()));
    await reward(25, 35);
    return true;
  }

  Future<void> _recordStudyActivity() async {
    final today = DateTime.now();
    final todayStr = dateKeyOf(today);
    if (lastStudyDate == todayStr) return;
    if (lastStudyDate.isNotEmpty) {
      final prev = DateTime.tryParse(lastStudyDate);
      if (prev != null) {
        final todayDate = DateTime(today.year, today.month, today.day);
        final diff = todayDate.difference(DateTime(prev.year, prev.month, prev.day)).inDays;
        studyStreak = diff == 1 ? studyStreak + 1 : 1;
      } else {
        studyStreak = 1;
      }
    } else {
      studyStreak = 1;
    }
    lastStudyDate = todayStr;
    if (studyStreak > bestStreak) bestStreak = studyStreak;
  }

  Future<List<AchievementDef>> _checkAchievements() async {
    final unlockedNow = <AchievementDef>[];
    final checks = <String, bool>{
      'first_task': completedTasksCount >= 1,
      'tasks_10': completedTasksCount >= 10,
      'first_focus': focusSessionsTotal >= 1,
      'focus_5': focusSessionsTotal >= 5,
      'streak_3': studyStreak >= 3 || bestStreak >= 3,
      'streak_7': studyStreak >= 7 || bestStreak >= 7,
      'collector_5': owned.length >= 5,
      'level_5': level >= 5,
    };
    for (final def in allAchievements) {
      if (!achievements.contains(def.id) && (checks[def.id] == true)) {
        achievements.add(def.id);
        coins += def.rewardCoins;
        xp += def.rewardXp;
        unlockedNow.add(def);
      }
    }
    return unlockedNow;
  }

  Future<List<AchievementDef>> reward(int amount, int experience) async {
    coins += amount;
    xp += experience;
    while (xp >= level * 150) {
      xp -= level * 150;
      level++;
      coins += 30;
    }
    final newlyUnlocked = await _checkAchievements();
    while (xp >= level * 150) {
      xp -= level * 150;
      level++;
      coins += 30;
    }
    await save();
    return newlyUnlocked;
  }

  Future<List<AchievementDef>> toggleTaskDone(
    Map<String, dynamic> task,
    bool value,
  ) async {
    task['done'] = value;
    final todayKey = dateKeyOf(DateTime.now());
    if (value) {
      task['completedAt'] = DateTime.now().millisecondsSinceEpoch;
      dailyTasksDone[todayKey] = (dailyTasksDone[todayKey] ?? 0) + 1;
      await _recordStudyActivity();
      if (task['rewarded'] != true) {
        task['rewarded'] = true;
        final difficulty = (task['difficulty'] ?? 'متوسطة').toString();
        final c = difficulty == 'سهلة' ? 10 : difficulty == 'صعبة' ? 35 : 20;
        final x = difficulty == 'سهلة' ? 15 : difficulty == 'صعبة' ? 50 : 30;
        final unlocked = await reward(c, x);
        await NoticeService.instance.show(
          '$nickname فخور بيك! 🐥',
          ChickPhrases.taskCompletedMessage(this, (task['title'] ?? '').toString(), c, x),
        );
        return unlocked;
      }
    } else {
      final stamp = task['completedAt'];
      if (stamp is int) {
        final d = DateTime.fromMillisecondsSinceEpoch(stamp);
        final key = dateKeyOf(d);
        final prev = dailyTasksDone[key] ?? 0;
        if (prev > 0) dailyTasksDone[key] = prev - 1;
      }
      task.remove('completedAt');
    }
    await save();
    return [];
  }

  Future<List<AchievementDef>> completeFocusSession(int minutes) async {
    focusSessionsTotal++;
    focusMinutesTotal += minutes;
    final key = dateKeyOf(DateTime.now());
    dailyFocusMinutes[key] = (dailyFocusMinutes[key] ?? 0) + minutes;
    await _recordStudyActivity();
    final earnedCoins = (minutes * 0.6).round().clamp(10, 50);
    final earnedXp = (minutes * 0.9).round().clamp(15, 80);
    final unlocked = await reward(earnedCoins, earnedXp);
    await NoticeService.instance.show(
      '$nickname بيقولك برافو! 🐥',
      ChickPhrases.focusCompletedMessage(this, minutes, earnedCoins, earnedXp),
    );
    return unlocked;
  }

  bool isHabitDoneToday(Map<String, dynamic> habit) {
    return (habit['lastDoneDate'] ?? '').toString() == dateKeyOf(DateTime.now());
  }

  Future<void> toggleHabit(Map<String, dynamic> habit, bool done) async {
    final today = DateTime.now();
    final todayStr = dateKeyOf(today);
    final yesterdayStr = dateKeyOf(today.subtract(const Duration(days: 1)));
    final lastDone = (habit['lastDoneDate'] ?? '').toString();
    final lastRewarded = (habit['lastRewardedDate'] ?? '').toString();

    if (done) {
      if (lastDone == todayStr) return;
      final currentStreak = (habit['streak'] as num?)?.toInt() ?? 0;
      final newStreak = lastDone == yesterdayStr ? currentStreak + 1 : 1;
      habit['streak'] = newStreak;
      final best = (habit['bestStreak'] as num?)?.toInt() ?? 0;
      if (newStreak > best) habit['bestStreak'] = newStreak;
      habit['lastDoneDate'] = todayStr;
      habit['doneToday'] = true;
      await _recordStudyActivity();
      if (lastRewarded != todayStr) {
        habit['lastRewardedDate'] = todayStr;
        await reward(5, 8);
        return;
      }
    } else {
      if (lastDone == todayStr) {
        final currentStreak = (habit['streak'] as num?)?.toInt() ?? 1;
        habit['streak'] = (currentStreak - 1).clamp(0, 99999);
        habit['lastDoneDate'] = yesterdayStr;
        habit['doneToday'] = false;
      }
    }
    await save();
  }

  int examDaysRemaining(Map<String, dynamic> exam) {
    final d = DateTime.tryParse((exam['date'] ?? '').toString());
    if (d == null) return 0;
    final now = DateTime.now();
    final todayDate = DateTime(now.year, now.month, now.day);
    final examDate = DateTime(d.year, d.month, d.day);
    return examDate.difference(todayDate).inDays;
  }

  Map<String, dynamic>? get nextUpcomingExam {
    final upcoming = exams.where((e) => examDaysRemaining(e) >= 0).toList();
    if (upcoming.isEmpty) return null;
    upcoming.sort((a, b) => examDaysRemaining(a).compareTo(examDaysRemaining(b)));
    return upcoming.first;
  }

  List<String> get subjectNames {
    final names = <String>{};
    for (final s in subjects) {
      final n = (s['name'] ?? '').toString().trim();
      if (n.isNotEmpty) names.add(n);
    }
    for (final t in tasks) {
      final n = (t['subject'] ?? '').toString().trim();
      if (n.isNotEmpty) names.add(n);
    }
    return names.toList()..sort();
  }

  Future<String> backup() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(
      '${dir.path}/yalla_da7_backup_${DateTime.now().millisecondsSinceEpoch}.json',
    );
    final data = {
      'version': 3,
      'exportedAt': DateTime.now().toIso8601String(),
      'tasks': tasks,
      'events': events,
      'notes': notes,
      'habits': habits,
      'exams': exams,
      'subjects': subjects,
      'flashcards': flashcards,
      'savedPlan': savedPlan,
      'dailyFocusMinutes': dailyFocusMinutes,
      'dailyTasksDone': dailyTasksDone,
      'equippedWear': equippedWear,
      'owned': owned.toList(),
      'achievements': achievements.toList(),
      'nickname': nickname,
      'userName': userName,
      'onboardingDone': onboardingDone,
      'languageCode': languageCode,
      'selectedTheme': selectedTheme,
      'selectedAvatar': selectedAvatar,
      'coins': coins,
      'xp': xp,
      'level': level,
      'focusMinutes': focusMinutes,
      'breakMinutes': breakMinutes,
      'dailyGoal': dailyGoal,
      'focusSessionsTotal': focusSessionsTotal,
      'focusMinutesTotal': focusMinutesTotal,
      'studyStreak': studyStreak,
      'bestStreak': bestStreak,
      'lastStudyDate': lastStudyDate,
      'wakeTime': wakeTime,
      'sleepTime': sleepTime,
      'notificationsEnabled': notificationsEnabled,
      'hapticsEnabled': hapticsEnabled,
      'lastActiveAt': lastActiveAt,
    };
    await file.writeAsString(const JsonEncoder.withIndent('  ').convert(data));
    return file.path;
  }

  Future<void> restore(String path) async {
    final raw = await File(path).readAsString();
    final data = jsonDecode(raw) as Map<String, dynamic>;

    void restoreList(String key, List<Map<String, dynamic>> target) {
      target.clear();
      final list = data[key];
      if (list is List) {
        for (final item in list) {
          if (item is Map) target.add(Map<String, dynamic>.from(item));
        }
      }
    }

    restoreList('tasks', tasks);
    restoreList('memories', memories);
    restoreList('events', events);
    restoreList('notes', notes);
    restoreList('habits', habits);
    restoreList('exams', exams);
    restoreList('subjects', subjects);
    restoreList('flashcards', flashcards);
    restoreList('savedPlan', savedPlan);

    dailyFocusMinutes.clear();
    if (data['dailyFocusMinutes'] is Map) {
      (data['dailyFocusMinutes'] as Map).forEach((k, v) {
        if (v is num) dailyFocusMinutes[k.toString()] = v.toInt();
      });
    }
    dailyTasksDone.clear();
    if (data['dailyTasksDone'] is Map) {
      (data['dailyTasksDone'] as Map).forEach((k, v) {
        if (v is num) dailyTasksDone[k.toString()] = v.toInt();
      });
    }

    owned
      ..clear()
      ..addAll({'theme_0', 'avatar_0', 'wear_0'})
      ..addAll(((data['owned'] as List?) ?? []).map((e) => e.toString()));
    achievements
      ..clear()
      ..addAll(((data['achievements'] as List?) ?? []).map((e) => e.toString()));

    nickname = (data['nickname'] ?? 'دح').toString();
    userName = (data['userName'] ?? 'صاحبي').toString();
    onboardingDone = data['onboardingDone'] == true;
    languageCode = (data['languageCode'] ?? 'ar').toString();
    selectedTheme = (data['selectedTheme'] ?? 'theme_0').toString();
    selectedAvatar = (data['selectedAvatar'] ?? 'avatar_0').toString();
    equippedWear = (data['equippedWear'] ?? 'wear_0').toString();
    coins = (data['coins'] as num?)?.toInt() ?? 120;
    xp = (data['xp'] as num?)?.toInt() ?? 0;
    level = (data['level'] as num?)?.toInt() ?? 1;
    focusMinutes = ((data['focusMinutes'] as num?)?.toInt() ?? 25).clamp(5, 90);
    breakMinutes = ((data['breakMinutes'] as num?)?.toInt() ?? 5).clamp(1, 30);
    dailyGoal = ((data['dailyGoal'] as num?)?.toInt() ?? 120).clamp(30, 600);
    focusSessionsTotal = (data['focusSessionsTotal'] as num?)?.toInt() ?? 0;
    focusMinutesTotal = (data['focusMinutesTotal'] as num?)?.toInt() ?? 0;
    studyStreak = (data['studyStreak'] as num?)?.toInt() ?? 0;
    bestStreak = (data['bestStreak'] as num?)?.toInt() ?? 0;
    lastStudyDate = (data['lastStudyDate'] ?? '').toString();
    wakeTime = (data['wakeTime'] ?? '07:00').toString();
    sleepTime = (data['sleepTime'] ?? '23:00').toString();
    notificationsEnabled = data['notificationsEnabled'] != false;
    hapticsEnabled = data['hapticsEnabled'] != false;
    lastActiveAt =
        (data['lastActiveAt'] as num?)?.toInt() ?? DateTime.now().millisecondsSinceEpoch;
    _refreshStreakValidity();
    await save();
  }


  int effectiveFocusRemainingSeconds() {
    if (!focusTimerRunning || focusTimerEndEpochMs == null) {
      return focusTimerRemainingSeconds.clamp(0, focusTimerTotalSeconds);
    }
    final diffMs = focusTimerEndEpochMs! - DateTime.now().millisecondsSinceEpoch;
    return (diffMs / 1000).ceil().clamp(0, focusTimerTotalSeconds);
  }

  bool reconcileFocusTimer() {
    if (!focusTimerRunning || focusTimerEndEpochMs == null) return false;
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    if (nowMs >= focusTimerEndEpochMs!) {
      focusTimerRemainingSeconds = 0;
      focusTimerRunning = false;
      focusTimerFinished = true;
      focusTimerEndEpochMs = null;
      return true;
    }
    focusTimerRemainingSeconds = ((focusTimerEndEpochMs! - nowMs) / 1000).ceil();
    return false;
  }

  Future<void> saveFocusTimerState({
    required String mode,
    required int totalSeconds,
    required int remainingSeconds,
    required bool running,
    required bool finished,
    int? endEpochMs,
    String? taskTitle,
  }) async {
    focusTimerMode = mode;
    focusTimerTotalSeconds = totalSeconds;
    focusTimerRemainingSeconds = remainingSeconds;
    focusTimerRunning = running;
    focusTimerFinished = finished;
    focusTimerEndEpochMs = endEpochMs;
    focusTimerTaskTitle = taskTitle;
    final p = await SharedPreferences.getInstance();
    await p.setString('focusTimerMode', mode);
    await p.setInt('focusTimerTotalSeconds', totalSeconds);
    await p.setInt('focusTimerRemainingSeconds', remainingSeconds);
    await p.setBool('focusTimerRunning', running);
    await p.setBool('focusTimerFinished', finished);
    if (endEpochMs != null) {
      await p.setInt('focusTimerEndEpochMs', endEpochMs);
    } else {
      await p.remove('focusTimerEndEpochMs');
    }
    if (taskTitle != null && taskTitle.isNotEmpty) {
      await p.setString('focusTimerTaskTitle', taskTitle);
    } else {
      await p.remove('focusTimerTaskTitle');
    }
    notifyListeners();
  }

  Future<void> resetAllData() async {
    tasks.clear();
    events.clear();
    notes.clear();
    habits.clear();
    exams.clear();
    subjects.clear();
    flashcards.clear();
    savedPlan.clear();
    dailyFocusMinutes.clear();
    dailyTasksDone.clear();
    owned
      ..clear()
      ..addAll({'theme_0', 'avatar_0', 'wear_0'});
    achievements.clear();
    equippedWear = 'wear_0';
    selectedTheme = 'theme_0';
    selectedAvatar = 'avatar_0';
    coins = 120;
    xp = 0;
    level = 1;
    focusSessionsTotal = 0;
    focusMinutesTotal = 0;
    studyStreak = 0;
    bestStreak = 0;
    lastStudyDate = '';
    onboardingDone = false;
    await prefs.remove('challengeClaimedOn');
    await save();
  }
}
