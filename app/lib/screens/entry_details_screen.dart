import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/entry.dart';
import '../state/courses_state.dart';
import '../state/entries_state.dart';
import '../utils/dates.dart';
import '../utils/image_picking.dart';
import '../widgets/entry_type_label.dart';
import '../widgets/messages.dart';
import 'entry_form_screen.dart';

class EntryDetailsScreen extends StatefulWidget {
  const EntryDetailsScreen({super.key, required this.entry});

  final Entry entry;

  @override
  State<EntryDetailsScreen> createState() => _EntryDetailsScreenState();
}

class _EntryDetailsScreenState extends State<EntryDetailsScreen> {
  late Entry _entry = widget.entry;
  bool _isBusy = false;

  Future<void> _change(Future<Entry> Function(EntriesState state) operation) async {
    setState(() => _isBusy = true);
    try {
      final updated = await operation(context.read<EntriesState>());
      if (mounted) setState(() => _entry = updated);
    } catch (e) {
      if (mounted) showError(context, e);
    }
    if (mounted) setState(() => _isBusy = false);
  }

  Future<void> _edit() async {
    final updated = await Navigator.push<Entry>(
      context,
      MaterialPageRoute(
        builder: (_) => EntryFormScreen(courseId: _entry.courseId, entry: _entry),
      ),
    );
    if (updated != null && mounted) setState(() => _entry = updated);
  }

  Future<void> _delete() async {
    final confirmed = await confirm(
      context,
      title: 'Delete entry',
      message: 'Delete "${_entry.title}"?',
      action: 'Delete',
    );
    if (!confirmed || !mounted) return;
    setState(() => _isBusy = true);
    try {
      await context.read<EntriesState>().delete(_entry.id);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isBusy = false);
      showError(context, e);
    }
  }

  Future<void> _pickImage() async {
    try {
      final image = await pickImage();
      if (image == null || !mounted) return;
      await _change((state) => state.saveAttachment(_entry.id, image.bytes, image.fileName));
    } catch (e) {
      if (mounted) showError(context, e);
    }
  }

  Future<void> _removeImage() async {
    final confirmed = await confirm(
      context,
      title: 'Remove image',
      message: 'Remove the attached image?',
      action: 'Remove',
    );
    if (confirmed && mounted) await _change((state) => state.removeAttachment(_entry.id));
  }

  @override
  Widget build(BuildContext context) {
    final courseName = context.watch<CoursesState>().findById(_entry.courseId)?.name;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Entry Details'),
        actions: [
          IconButton(
            tooltip: 'Bookmark',
            icon: Icon(_entry.isBookmarked ? Icons.bookmark : Icons.bookmark_border),
            onPressed: _isBusy ? null : () => _change((state) => state.toggleBookmark(_entry)),
          ),
          IconButton(tooltip: 'Edit entry', icon: const Icon(Icons.edit), onPressed: _isBusy ? null : _edit),
          IconButton(tooltip: 'Delete entry', icon: const Icon(Icons.delete), onPressed: _isBusy ? null : _delete),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(_entry.title, style: Theme.of(context).textTheme.headlineSmall),
          EntryTypeLabel(entry: _entry, courseName: courseName),
          Text('Created ${formatDate(_entry.createdAt)}'),
          const SizedBox(height: 16),
          SelectableText(_entry.content),
          const SizedBox(height: 16),
          if (_entry.attachmentBytes != null) Image.memory(_entry.attachmentBytes!, height: 300),
          Wrap(
            spacing: 8,
            children: [
              ElevatedButton(
                onPressed: _isBusy ? null : _pickImage,
                child: Text(_entry.hasAttachment ? 'Replace image' : 'Add image'),
              ),
              if (_entry.hasAttachment)
                ElevatedButton(onPressed: _isBusy ? null : _removeImage, child: const Text('Remove image')),
            ],
          ),
        ],
      ),
    );
  }
}
