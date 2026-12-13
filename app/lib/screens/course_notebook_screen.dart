import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/course.dart';
import '../models/entry.dart';
import '../state/entries_state.dart';
import '../widgets/empty_view.dart';
import '../widgets/entry_tile.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';
import '../widgets/messages.dart';
import 'entry_details_screen.dart';
import 'entry_form_screen.dart';

class CourseNotebookScreen extends StatefulWidget {
  const CourseNotebookScreen({super.key, required this.course});

  final Course course;

  @override
  State<CourseNotebookScreen> createState() => _CourseNotebookScreenState();
}

class _CourseNotebookScreenState extends State<CourseNotebookScreen> {
  Timer? _searchTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<EntriesState>().openCourse(widget.course.id);
    });
  }

  @override
  void dispose() {
    _searchTimer?.cancel();
    super.dispose();
  }

  void _search(String value) {
    final state = context.read<EntriesState>();
    _searchTimer?.cancel();
    _searchTimer = Timer(const Duration(milliseconds: 300), () => state.setQuery(value.trim()));
  }

  Future<void> _toggleBookmark(Entry entry) async {
    try {
      await context.read<EntriesState>().toggleBookmark(entry);
    } catch (e) {
      if (mounted) showError(context, e);
    }
  }

  void _open(Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  Widget _buildEntries(EntriesState state) {
    if (state.isLoading || state.courseId != widget.course.id) return const LoadingView();
    if (state.error != null) return ErrorView(message: state.error!, onRetry: state.loadEntries);
    if (state.entries.isEmpty) {
      return EmptyView(
        message: state.hasFilters ? 'No entries match your search.' : 'No entries yet. Add your first entry.',
      );
    }
    return ListView(
      padding: const EdgeInsets.all(8),
      children: [
        for (final entry in state.entries)
          EntryTile(
            entry: entry,
            onTap: () => _open(EntryDetailsScreen(entry: entry)),
            onBookmarkToggle: () => _toggleBookmark(entry),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<EntriesState>();
    return Scaffold(
      appBar: AppBar(title: Text(widget.course.name)),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add entry',
        onPressed: () => _open(EntryFormScreen(courseId: widget.course.id)),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.course.description.isNotEmpty)
                  Text(widget.course.description, maxLines: 2, overflow: TextOverflow.ellipsis),
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Search title or content',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: _search,
                ),
                DropdownButtonFormField<EntryType?>(
                  initialValue: null,
                  decoration: const InputDecoration(labelText: 'Type'),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('All')),
                    for (final type in EntryType.values) DropdownMenuItem(value: type, child: Text(type.label)),
                  ],
                  onChanged: state.setType,
                ),
                const SizedBox(height: 8),
                FilterChip(
                  label: const Text('Bookmarked only'),
                  selected: state.bookmarkedOnly,
                  onSelected: state.setBookmarkedOnly,
                ),
              ],
            ),
          ),
          Expanded(child: _buildEntries(state)),
        ],
      ),
    );
  }
}
