import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/course.dart';
import '../state/courses_state.dart';
import '../state/entries_state.dart';
import '../widgets/course_tile.dart';
import '../widgets/empty_view.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';
import '../widgets/messages.dart';
import 'course_form_screen.dart';
import 'course_notebook_screen.dart';

class CoursesScreen extends StatelessWidget {
  const CoursesScreen({super.key});

  Future<void> _delete(BuildContext context, Course course) async {
    final confirmed = await confirm(
      context,
      title: 'Delete course',
      message: 'Delete "${course.name}" and all its entries?',
      action: 'Delete',
    );
    if (!confirmed || !context.mounted) return;
    final entries = context.read<EntriesState>();
    try {
      await context.read<CoursesState>().delete(course.id);
      entries.loadImportantDates(silent: true);
    } catch (e) {
      if (context.mounted) showError(context, e);
    }
  }

  void _open(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<CoursesState>();
    if (state.isLoading) return const LoadingView();
    if (state.error != null) return ErrorView(message: state.error!, onRetry: state.load);
    if (state.courses.isEmpty) return const EmptyView(message: 'No courses yet. Add your first course.');
    return ListView(
      padding: const EdgeInsets.all(8),
      children: [
        for (final course in state.courses)
          CourseTile(
            course: course,
            onTap: () => _open(context, CourseNotebookScreen(course: course)),
            onEdit: () => _open(context, CourseFormScreen(course: course)),
            onDelete: () => _delete(context, course),
          ),
      ],
    );
  }
}
