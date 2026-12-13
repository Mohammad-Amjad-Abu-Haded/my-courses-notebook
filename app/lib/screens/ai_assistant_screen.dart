import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/ai_state.dart';
import '../state/courses_state.dart';
import '../utils/validators.dart';

class AiAssistantScreen extends StatefulWidget {
  const AiAssistantScreen({super.key});

  @override
  State<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends State<AiAssistantScreen> {
  final _formKey = GlobalKey<FormState>();
  final _question = TextEditingController();
  int? _selectedCourseId;

  @override
  void dispose() {
    _question.dispose();
    super.dispose();
  }

  void _ask(int? courseId) {
    if (!_formKey.currentState!.validate()) return;
    context.read<AiState>().ask(_question.text.trim(), courseId: courseId);
  }

  @override
  Widget build(BuildContext context) {
    final courses = context.watch<CoursesState>();
    final state = context.watch<AiState>();
    final courseId = _selectedCourseId == null ? null : courses.findById(_selectedCourseId!)?.id;
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<int?>(
            key: ValueKey(courseId),
            initialValue: courseId,
            decoration: const InputDecoration(labelText: 'Scope'),
            items: [
              const DropdownMenuItem(value: null, child: Text('All courses')),
              for (final course in courses.courses) DropdownMenuItem(value: course.id, child: Text(course.name)),
            ],
            onChanged: (value) => setState(() => _selectedCourseId = value),
          ),
          TextFormField(
            controller: _question,
            decoration: const InputDecoration(labelText: 'Question'),
            minLines: 1,
            maxLines: 4,
            maxLength: 500,
            validator: validateRequired,
          ),
          ElevatedButton(onPressed: state.isLoading ? null : () => _ask(courseId), child: const Text('Ask')),
          const SizedBox(height: 16),
          if (state.isLoading) const Center(child: CircularProgressIndicator()),
          if (state.error != null) Text(state.error!),
          if (state.answer != null)
            Card(
              child: ListTile(title: const Text('Answer'), subtitle: Text(state.answer!)),
            ),
        ],
      ),
    );
  }
}
