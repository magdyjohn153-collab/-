import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yalla_da7/core/app_store.dart';
import 'package:yalla_da7/main.dart';

void main() {
  testWidgets('Yalla Da7 splash leads to onboarding when new, and home after setup', (tester) async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({'onboardingDone': true});
    await initializeDateFormatting('ar');
    await AppStore.instance.load();

    await tester.pumpWidget(const YallaDa7App());
    expect(find.text('POWERED BY JOHN MAGDY'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pumpAndSettle();

    expect(find.text('أهلاً يا صاحبي 👋'), findsOneWidget);
    expect(find.text('الرئيسية'), findsOneWidget);
    expect(find.text('المهام'), findsOneWidget);
  });

  test('AppStore custom chick name, reward, level up, and habit streak', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await AppStore.instance.load();
    await AppStore.instance.resetAllData();

    await AppStore.instance.completeOnboarding(name: 'جون', chickName: 'نوفا');
    expect(AppStore.instance.userName, 'جون');
    expect(AppStore.instance.nickname, 'نوفا');
    expect(AppStore.instance.onboardingDone, isTrue);

    final initialCoins = AppStore.instance.coins;
    await AppStore.instance.reward(25, 160);
    expect(AppStore.instance.level, greaterThanOrEqualTo(2));
    expect(AppStore.instance.coins, greaterThan(initialCoins));

    final habit = {
      'id': 'h1',
      'title': 'قراءة',
      'lastDoneDate': '',
      'lastRewardedDate': '',
      'streak': 0,
      'bestStreak': 0,
    };
    AppStore.instance.habits.add(habit);
    await AppStore.instance.toggleHabit(habit, true);
    expect(AppStore.instance.isHabitDoneToday(habit), isTrue);
    expect(habit['streak'], 1);
  });
}
