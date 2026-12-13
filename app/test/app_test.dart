import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_courses_notebook/data/mock/mock_ai_repository.dart';
import 'package:my_courses_notebook/data/mock/mock_auth_repository.dart';
import 'package:my_courses_notebook/data/mock/mock_course_repository.dart';
import 'package:my_courses_notebook/data/mock/mock_entry_repository.dart';
import 'package:my_courses_notebook/data/mock/mock_store.dart';
import 'package:my_courses_notebook/main.dart';
import 'package:my_courses_notebook/state/ai_state.dart';
import 'package:my_courses_notebook/state/auth_state.dart';
import 'package:my_courses_notebook/state/courses_state.dart';
import 'package:my_courses_notebook/state/entries_state.dart';
import 'package:provider/provider.dart';

Widget buildApp() {
  final store = MockStore();
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => AuthState(MockAuthRepository())),
      ChangeNotifierProvider(create: (_) => CoursesState(MockCourseRepository(store))),
      ChangeNotifierProvider(create: (_) => EntriesState(MockEntryRepository(store))),
      ChangeNotifierProvider(create: (_) => AiState(MockAiRepository())),
    ],
    child: const NotebookApp(),
  );
}

Future<void> settle(WidgetTester tester) async {
  await tester.pumpAndSettle();
  await tester.pump(const Duration(seconds: 1));
  await tester.pumpAndSettle();
}

Future<void> login(WidgetTester tester) async {
  await tester.pumpWidget(buildApp());
  await tester.enterText(find.byType(TextFormField).at(0), 'student@test.com');
  await tester.enterText(find.byType(TextFormField).at(1), 'Password123');
  await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
  await settle(tester);
}

Future<void> addCourse(WidgetTester tester, {String name = 'Flutter Development'}) async {
  await tester.tap(find.byTooltip('Add course'));
  await settle(tester);
  await tester.enterText(find.byType(TextFormField).at(0), name);
  await tester.enterText(find.byType(TextFormField).at(1), 'CS410');
  await tester.enterText(find.byType(TextFormField).at(2), 'Dr. Sara Ahmad');
  await tester.tap(find.widgetWithText(ElevatedButton, 'Save'));
  await settle(tester);
}

Future<void> addEntry(WidgetTester tester, String title, String content) async {
  await tester.tap(find.byTooltip('Add entry'));
  await settle(tester);
  await tester.enterText(find.byType(TextFormField).at(0), title);
  await tester.enterText(find.byType(TextFormField).at(1), content);
  await tester.tap(find.widgetWithText(ElevatedButton, 'Save'));
  await settle(tester);
}

void main() {
  testWidgets('login form validates its fields', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.enterText(find.byType(TextFormField).at(0), 'wrong');
    await tester.enterText(find.byType(TextFormField).at(1), 'short');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pump();
    expect(find.text('Enter a valid email'), findsOneWidget);
    expect(find.text('Password must be at least 8 characters'), findsOneWidget);
  });

  testWidgets('login shows an empty course list and logout returns to login', (tester) async {
    await login(tester);
    expect(find.text('No courses yet. Add your first course.'), findsOneWidget);
    await addCourse(tester);
    expect(find.byTooltip('Edit course'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.person));
    await settle(tester);
    await tester.tap(find.widgetWithText(ElevatedButton, 'Logout'));
    await settle(tester);
    await tester.tap(find.widgetWithText(TextButton, 'Logout'));
    await settle(tester);
    expect(find.widgetWithText(ElevatedButton, 'Login'), findsOneWidget);
  });

  testWidgets('register opens the home screen', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.tap(find.text('Create an account'));
    await settle(tester);
    final values = ['Student', 'new@test.com', 'Password123', 'Password123'];
    for (var i = 0; i < values.length; i++) {
      await tester.enterText(find.byType(TextFormField).at(i), values[i]);
    }
    await tester.tap(find.widgetWithText(ElevatedButton, 'Register'));
    await settle(tester);
    expect(find.text('My Courses'), findsOneWidget);
  });

  testWidgets('entries can be searched, filtered, added and deleted', (tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await login(tester);
    await addCourse(tester);
    await tester.tap(find.text('Flutter Development'));
    await settle(tester);
    await addEntry(tester, 'Lecture 2: State management', 'Provider and ChangeNotifier share state between screens.');

    await tester.enterText(find.byType(TextFormField).first, 'provider');
    await settle(tester);
    expect(find.text('Lecture 2: State management'), findsOneWidget);
    expect(find.text('Project proposal'), findsNothing);

    await tester.tap(find.text('Bookmarked only'));
    await settle(tester);
    expect(find.text('No entries match your search.'), findsOneWidget);

    await tester.tap(find.text('Bookmarked only'));
    await tester.enterText(find.byType(TextFormField).first, '');
    await settle(tester);

    await tester.tap(find.byTooltip('Add entry'));
    await settle(tester);
    await tester.enterText(find.byType(TextFormField).at(0), 'My new note');
    await tester.enterText(find.byType(TextFormField).at(1), 'Some text');
    await tester.tap(find.text('Lecture note'));
    await settle(tester);
    await tester.tap(find.text('Important date').last);
    await settle(tester);
    await tester.tap(find.text('Save'));
    await settle(tester);
    expect(find.text('Event date is required for important dates'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.event));
    await settle(tester);
    await tester.tap(find.text('OK'));
    await settle(tester);
    await tester.tap(find.text('Save'));
    await settle(tester);
    expect(find.text('My new note'), findsOneWidget);

    await tester.tap(find.text('My new note'));
    await settle(tester);
    await tester.tap(find.byTooltip('Delete entry'));
    await settle(tester);
    await tester.tap(find.text('Delete'));
    await settle(tester);
    expect(find.text('My new note'), findsNothing);
  });

  testWidgets('assistant shows the placeholder answer', (tester) async {
    await login(tester);
    await tester.tap(find.byIcon(Icons.assistant));
    await settle(tester);
    await tester.enterText(find.byType(TextFormField).first, 'What is next?');
    await tester.tap(find.text('Ask'));
    await settle(tester);
    expect(find.text('AI assistant will be connected in a later phase.'), findsOneWidget);
  });
}
