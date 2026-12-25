import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../core/app_store.dart';
import '../core/chick_phrases.dart';

class NoticeService {
  NoticeService._();
  static final instance = NoticeService._();

  final FlutterLocalNotificationsPlugin plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  static const int dailyNudgeId = 7101;
  static const NotificationDetails _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'yalla_smart_nudges',
      'تذكيرات Yalla Da7 الذكية',
      channelDescription: 'تذكيرات مذاكرة وتشجيع باسم الكتكوت الذي اخترته',
      importance: Importance.high,
      priority: Priority.high,
      category: AndroidNotificationCategory.reminder,
    ),
  );

  String get _buddy => AppStore.instance.nickname.trim().isEmpty
      ? 'دح'
      : AppStore.instance.nickname.trim();

  Future<void> initialize() async {
    if (_initialized) return;
    try {
      tzdata.initializeTimeZones();
      tz.setLocalLocation(tz.getLocation('Africa/Cairo'));
      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      await plugin.initialize(const InitializationSettings(android: android));
      await plugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
      _initialized = true;
    } catch (_) {}
  }

  Future<void> show(String title, String body) async {
    if (!_initialized || !AppStore.instance.notificationsEnabled) return;
    try {
      await plugin.show(
        DateTime.now().millisecondsSinceEpoch & 0x0fffffff,
        title,
        body,
        _details,
      );
    } catch (_) {}
  }

  Future<void> scheduleEventReminder(
    String eventId,
    String title,
    DateTime startsAt,
  ) async {
    if (!_initialized || !AppStore.instance.notificationsEnabled) return;
    final remindAt = startsAt.subtract(const Duration(minutes: 30));
    if (remindAt.isBefore(DateTime.now())) return;
    try {
      final scheduled = tz.TZDateTime.from(remindAt, tz.local);
      await plugin.zonedSchedule(
        7200 + (eventId.hashCode & 0x0fffffff),
        '$_buddy بيفكّرك بميعادك 🐥',
        'فاضل 30 دقيقة على: $title',
        scheduled,
        _details,
        androidScheduleMode: AndroidScheduleMode.inexact,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (_) {}
  }

  Future<void> cancelEventReminder(String eventId) async {
    if (!_initialized) return;
    try {
      await plugin.cancel(7200 + (eventId.hashCode & 0x0fffffff));
    } catch (_) {}
  }

  Future<void> scheduleExamReminder(
    String examId,
    String title,
    DateTime examDate,
  ) async {
    if (!_initialized || !AppStore.instance.notificationsEnabled) return;
    final dayBefore = DateTime(examDate.year, examDate.month, examDate.day, 19, 0)
        .subtract(const Duration(days: 1));
    if (dayBefore.isBefore(DateTime.now())) return;
    try {
      final scheduled = tz.TZDateTime.from(dayBefore, tz.local);
      await plugin.zonedSchedule(
        8200 + (examId.hashCode & 0x0fffffff),
        '$_buddy: امتحان بكرة يا بطل 📚',
        'راجع أهم النقط النهارده لامتحان: $title',
        scheduled,
        _details,
        androidScheduleMode: AndroidScheduleMode.inexact,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (_) {}
  }

  Future<void> cancelExamReminder(String examId) async {
    if (!_initialized) return;
    try {
      await plugin.cancel(8200 + (examId.hashCode & 0x0fffffff));
    } catch (_) {}
  }


  static const int focusTimerId = 9301;

  Future<void> scheduleFocusTimerReminder(
    DateTime endsAt, {
    required bool isFocusSession,
    String? taskTitle,
  }) async {
    if (!_initialized || !AppStore.instance.notificationsEnabled) return;
    if (!endsAt.isAfter(DateTime.now())) return;
    try {
      final en = AppStore.instance.languageCode == 'en';
      final title = isFocusSession
          ? (en ? '$_buddy: Focus session done! 🎯' : '$_buddy: خلصت جلسة التركيز 🎯')
          : (en ? '$_buddy: Break is over! ☕' : '$_buddy: خلصت الراحة! ☕');
      final body = taskTitle != null && taskTitle.isNotEmpty
          ? (en ? 'Task: $taskTitle' : 'المهمة: $taskTitle')
          : (en ? 'Tap to claim your progress.' : 'افتح التطبيق لتسجيل إنجازك.');
      final scheduled = tz.TZDateTime.from(endsAt, tz.local);
      await plugin.zonedSchedule(
        focusTimerId,
        title,
        body,
        scheduled,
        _details,
        androidScheduleMode: AndroidScheduleMode.inexact,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (_) {}
  }

  Future<void> cancelFocusTimerReminder() async {
    if (!_initialized) return;
    try {
      await plugin.cancel(focusTimerId);
    } catch (_) {}
  }

  Future<void> syncSmartNudge(AppStore store) async {
    if (!_initialized) return;
    try {
      if (!store.notificationsEnabled) {
        await plugin.cancelAll();
        return;
      }
      final buddy = store.nickname.trim().isEmpty ? 'دح' : store.nickname.trim();
      final pending = store.pendingTasksCount;
      final localNow = DateTime.now();
      final last = DateTime.fromMillisecondsSinceEpoch(store.previousActiveAt);
      final inactiveDays = localNow.difference(last).inDays;
      final completedToday = store.completedTodayCount;

      final body = ChickPhrases.smartDailyMessage(store);

      final parts = store.wakeTime.split(':');
      final hour = int.tryParse(parts.first) ?? 7;
      final minute = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;
      final tzNow = tz.TZDateTime.now(tz.local);
      var scheduled = tz.TZDateTime(tz.local, tzNow.year, tzNow.month, tzNow.day, hour, minute);
      if (!scheduled.isAfter(tzNow)) {
        scheduled = scheduled.add(const Duration(days: 1));
      }
      await plugin.zonedSchedule(
        dailyNudgeId,
        '$buddy بيفكّرك 🐥',
        body,
        scheduled,
        _details,
        androidScheduleMode: AndroidScheduleMode.inexact,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (_) {}
  }
}
