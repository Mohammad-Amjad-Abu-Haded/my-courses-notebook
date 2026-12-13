import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/entry.dart';
import '../state/courses_state.dart';
import '../state/entries_state.dart';
import '../widgets/empty_view.dart';
import '../widgets/entry_tile.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';
import '../widgets/messages.dart';
import 'entry_details_screen.dart';

class ImportantDatesScreen extends StatelessWidget {
  const ImportantDatesScreen({super.key});

  Future<void> _toggleBookmark(BuildContext context, Entry entry) async {
    try {
      await context.read<EntriesState>().toggleBookmark(entry);
    } catch (e) {
      if (context.mounted) showError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<EntriesState>();
    final courses = context.watch<CoursesState>();
    if (state.isLoadingDates) return const LoadingView();
    if (state.datesError != null) return ErrorView(message: state.datesError!, onRetry: state.loadImportantDates);
    if (state.importantDates.isEmpty) return const EmptyView(message: 'No important dates yet.');
    return ListView(
      padding: const EdgeInsets.all(8),
      children: [
        for (final entry in state.importantDates)
          EntryTile(
            entry: entry,
            courseName: courses.findById(entry.courseId)?.name,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => EntryDetailsScreen(entry: entry))),
            onBookmarkToggle: () => _toggleBookmark(context, entry),
          ),
      ],
    );
  }
}
