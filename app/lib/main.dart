import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'data/mock/mock_ai_repository.dart';
import 'data/mock/mock_auth_repository.dart';
import 'data/mock/mock_course_repository.dart';
import 'data/mock/mock_entry_repository.dart';
import 'data/mock/mock_store.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'state/ai_state.dart';
import 'state/auth_state.dart';
import 'state/courses_state.dart';
import 'state/entries_state.dart';

void main() {
  final store = MockStore();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthState(MockAuthRepository())),
        ChangeNotifierProvider(create: (_) => CoursesState(MockCourseRepository(store))),
        ChangeNotifierProvider(create: (_) => EntriesState(MockEntryRepository(store))),
        ChangeNotifierProvider(create: (_) => AiState(MockAiRepository())),
      ],
      child: const NotebookApp(),
    ),
  );
}

class NotebookApp extends StatelessWidget {
  const NotebookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My Courses Notebook',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.blue),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = context.select((AuthState auth) => auth.user?.id);
    if (userId == null) return const LoginScreen();
    return HomeScreen(key: ValueKey(userId));
  }
}
