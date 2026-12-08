import 'package:flutter_test/flutter_test.dart';
import 'package:tempo/app/tempo_app.dart';
import 'helpers/fakes.dart';

void main() {
  testWidgets('TempoApp boots into onboarding on fresh install', (tester) async {
    await tester.pumpWidget(
      TempoApp(
        prefs: InMemoryPreferencesStore(),
        categoryRepository: InMemoryCategoryRepository(),
        taskRepository: InMemoryTaskRepository(),
        eventRepository: InMemoryEventRepository(),
        habitRepository: InMemoryHabitRepository(),
        notificationService: FakeNotificationScheduler(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('مرحباً بك في تيمبو'), findsOneWidget);
  });
}
