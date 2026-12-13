import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/course.dart';
import '../state/courses_state.dart';
import '../utils/course_colors.dart';
import '../utils/validators.dart';
import '../widgets/messages.dart';

class CourseFormScreen extends StatefulWidget {
  const CourseFormScreen({super.key, this.course});

  final Course? course;

  @override
  State<CourseFormScreen> createState() => _CourseFormScreenState();
}

class _CourseFormScreenState extends State<CourseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.course?.name);
  late final _code = TextEditingController(text: widget.course?.code);
  late final _instructor = TextEditingController(text: widget.course?.instructor);
  late final _description = TextEditingController(text: widget.course?.description);
  late String _color = courseColors.containsKey(widget.course?.color) ? widget.course!.color : courseColors.keys.first;
  bool _isSaving = false;

  @override
  void dispose() {
    _name.dispose();
    _code.dispose();
    _instructor.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving || !_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    final state = context.read<CoursesState>();
    final input = CourseInput(
      name: _name.text.trim(),
      code: _code.text.trim(),
      instructor: _instructor.text.trim(),
      description: _description.text.trim(),
      color: _color,
    );
    try {
      final course = widget.course;
      await (course == null ? state.create(input) : state.update(course.id, input));
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      showError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.course == null ? 'Add Course' : 'Edit Course')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Name'),
              maxLength: 100,
              validator: validateRequired,
            ),
            TextFormField(
              controller: _code,
              decoration: const InputDecoration(labelText: 'Code'),
              maxLength: 30,
              validator: validateRequired,
            ),
            TextFormField(
              controller: _instructor,
              decoration: const InputDecoration(labelText: 'Instructor'),
              maxLength: 100,
              validator: validateRequired,
            ),
            TextFormField(
              controller: _description,
              decoration: const InputDecoration(labelText: 'Description (optional)'),
              maxLength: 1000,
              maxLines: 3,
            ),
            DropdownButtonFormField<String>(
              initialValue: _color,
              decoration: const InputDecoration(labelText: 'Color'),
              items: [
                for (final color in courseColors.entries)
                  DropdownMenuItem(
                    value: color.key,
                    child: Row(
                      children: [
                        CircleAvatar(radius: 8, backgroundColor: colorFromHex(color.key)),
                        const SizedBox(width: 8),
                        Text(color.value),
                      ],
                    ),
                  ),
              ],
              onChanged: (value) => _color = value!,
            ),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: _isSaving ? null : _save, child: Text(_isSaving ? 'Saving...' : 'Save')),
          ],
        ),
      ),
    );
  }
}
