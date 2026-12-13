import 'package:material_ui/material_ui.dart';

import '../models/entry.dart';
import '../utils/dates.dart';

class EntryTypeLabel extends StatelessWidget {
  const EntryTypeLabel({super.key, required this.entry, this.courseName});

  final Entry entry;
  final String? courseName;

  @override
  Widget build(BuildContext context) {
    return Text(
      [
        ?courseName,
        entry.type.label,
        if (entry.eventDate != null) formatDate(entry.eventDate!),
      ].join(' · '),
    );
  }
}
