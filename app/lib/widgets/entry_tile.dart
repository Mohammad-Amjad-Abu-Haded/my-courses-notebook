import 'package:material_ui/material_ui.dart';

import '../models/entry.dart';
import 'entry_type_label.dart';

class EntryTile extends StatelessWidget {
  const EntryTile({
    super.key,
    required this.entry,
    this.courseName,
    required this.onTap,
    required this.onBookmarkToggle,
  });

  final Entry entry;
  final String? courseName;
  final VoidCallback onTap;
  final VoidCallback onBookmarkToggle;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(entry.title),
        subtitle: EntryTypeLabel(entry: entry, courseName: courseName),
        trailing: IconButton(
          tooltip: 'Bookmark',
          icon: Icon(entry.isBookmarked ? Icons.bookmark : Icons.bookmark_border),
          onPressed: onBookmarkToggle,
        ),
        onTap: onTap,
      ),
    );
  }
}
