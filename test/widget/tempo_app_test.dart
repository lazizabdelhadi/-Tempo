import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tempo/app/tempo_app.dart';
import '../helpers/fakes.dart';

void main() {
  Widget buildTestApp({
    required InMemoryPreferencesStore prefs,
    required InMemoryCategoryRepository categoryRepo,
    required InMemoryTaskRepository taskRepo,
    required InMemoryEventRepository eventRepo,
    required InMemoryHabitRepository habitRepo,
    required FakeNotificationScheduler notifications,
  }) {
    return TempoApp(
      prefs: prefs,
      categoryRepository: categoryRepo,
      taskRepository: taskRepo,
      eventRepository: eventRepo,
      habitRepository: habitRepo,
      notificationService: notifications,
      onClearDatabase: () async {
        taskRepo.clear();
        eventRepo.clear();
        habitRepo.clear();
        categoryRepo.clearCustom();
      },
    );
  }

  testWidgets(
      'First launch onboarding, Arabic RTL default, English LTR switch, and restart persistence',
      (tester) async {
    final prefs = InMemoryPreferencesStore();
    final categoryRepo = InMemoryCategoryRepository();
    final taskRepo = InMemoryTaskRepository();
    final eventRepo = InMemoryEventRepository();
    final habitRepo = InMemoryHabitRepository();
    final notifications = FakeNotificationScheduler();

    await tester.pumpWidget(
      buildTestApp(
        prefs: prefs,
        categoryRepo: categoryRepo,
        taskRepo: taskRepo,
        eventRepo: eventRepo,
        habitRepo: habitRepo,
        notifications: notifications,
      ),
    );
    await tester.pumpAndSettle();

    // Default language is Arabic (RTL)
    expect(find.text('مرحباً بك في تيمبو'), findsOneWidget);
    final rtlDirection = Directionality.of(
      tester.element(find.text('مرحباً بك في تيمبو')),
    );
    expect(rtlDirection, TextDirection.rtl);

    // Validation prevents empty name
    await tester.ensureVisible(find.text('ابدأ الآن'));
    await tester.tap(find.text('ابدأ الآن'));
    await tester.pumpAndSettle();
    expect(find.text('يرجى إدخال اسمك للمتابعة'), findsOneWidget);

    // Switch to English (LTR) on onboarding
    await tester.ensureVisible(find.text('English'));
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome to Tempo'), findsOneWidget);
    final ltrDirection = Directionality.of(
      tester.element(find.text('Welcome to Tempo')),
    );
    expect(ltrDirection, TextDirection.ltr);

    // Enter name and complete onboarding
    await tester.ensureVisible(find.byType(TextFormField));
    await tester.enterText(find.byType(TextFormField), 'Youssef');
    await tester.ensureVisible(find.text('Get Started'));
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    // Dashboard displays personalized greeting
    expect(find.textContaining('Youssef'), findsOneWidget);

    // Simulate app restart with same persisted preferences & repositories
    await tester.pumpWidget(
      buildTestApp(
        prefs: prefs,
        categoryRepo: categoryRepo,
        taskRepo: taskRepo,
        eventRepo: eventRepo,
        habitRepo: habitRepo,
        notifications: notifications,
      ),
    );
    await tester.pumpAndSettle();

    // Skips onboarding and goes straight to Dashboard
    expect(find.text('Welcome to Tempo'), findsNothing);
    expect(find.textContaining('Youssef'), findsOneWidget);
  });

  testWidgets('Theme switching, navigation tabs, and creating/completing task',
      (tester) async {
    final prefs = InMemoryPreferencesStore();
    await prefs.setUserName('Sara');
    await prefs.setLocaleCode('en');
    await prefs.setOnboardingCompleted(true);

    final categoryRepo = InMemoryCategoryRepository();
    final taskRepo = InMemoryTaskRepository();
    final eventRepo = InMemoryEventRepository();
    final habitRepo = InMemoryHabitRepository();
    final notifications = FakeNotificationScheduler();

    await tester.pumpWidget(
      buildTestApp(
        prefs: prefs,
        categoryRepo: categoryRepo,
        taskRepo: taskRepo,
        eventRepo: eventRepo,
        habitRepo: habitRepo,
        notifications: notifications,
      ),
    );
    await tester.pumpAndSettle();

    // Navigate to Tasks tab and add a task
    await tester.tap(find.text('Tasks'));
    await tester.pumpAndSettle();
    expect(find.text('No matching tasks'), findsOneWidget);

    await tester.tap(find.text('New Task').first);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).first,
      'Finish Flutter architecture',
    );
    await tester.ensureVisible(find.text('Save'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Finish Flutter architecture'), findsOneWidget);

    // Complete task
    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();

    // Navigate to Stats tab and verify real stats appear (not empty state)
    await tester.tap(find.text('Stats'));
    await tester.pumpAndSettle();
    expect(find.text('Not enough data yet'), findsNothing);
    expect(find.text('100%'), findsWidgets);

    // Navigate back Home and open Settings to switch to Light theme
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Light'));
    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();
    expect(prefs.themeMode, ThemeMode.light);
  });
}
