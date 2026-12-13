import 'package:material_ui/material_ui.dart';

import '../models/course.dart';
import '../utils/course_colors.dart';

class CourseTile extends StatelessWidget {
  const CourseTile({
    super.key,
    required this.course,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  final Course course;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(backgroundColor: colorFromHex(course.color)),
        title: Text(course.name),
        subtitle: Text('${course.code} · ${course.instructor}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(tooltip: 'Edit course', icon: const Icon(Icons.edit), onPressed: onEdit),
            IconButton(tooltip: 'Delete course', icon: const Icon(Icons.delete), onPressed: onDelete),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}
