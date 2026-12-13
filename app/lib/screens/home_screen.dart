import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/ai_state.dart';
import '../state/courses_state.dart';
import '../state/entries_state.dart';
import 'ai_assistant_screen.dart';
import 'course_form_screen.dart';
import 'courses_screen.dart';
import 'important_dates_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _titles = ['My Courses', 'Important Dates', 'AI Assistant', 'Profile'];
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  void _loadData() {
    if (!mounted) return;
    context.read<AiState>().clear();
    final courses = context.read<CoursesState>()..clear();
    final entries = context.read<EntriesState>()..clear();
    courses.load();
    entries.loadImportantDates();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_titles[_index])),
      body: IndexedStack(
        index: _index,
        children: const [CoursesScreen(), ImportantDatesScreen(), AiAssistantScreen(), ProfileScreen()],
      ),
      floatingActionButton: _index == 0
          ? FloatingActionButton(
              tooltip: 'Add course',
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CourseFormScreen())),
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) => setState(() => _index = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.book), label: 'Courses'),
          NavigationDestination(icon: Icon(Icons.event), label: 'Important Dates'),
          NavigationDestination(icon: Icon(Icons.assistant), label: 'AI Assistant'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
