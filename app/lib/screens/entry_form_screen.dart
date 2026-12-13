import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/entry.dart';
import '../state/entries_state.dart';
import '../utils/dates.dart';
import '../utils/image_picking.dart';
import '../utils/validators.dart';
import '../widgets/messages.dart';

class EntryFormScreen extends StatefulWidget {
  const EntryFormScreen({super.key, required this.courseId, this.entry});

  final int courseId;
  final Entry? entry;

  @override
  State<EntryFormScreen> createState() => _EntryFormScreenState();
}

class _EntryFormScreenState extends State<EntryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.entry?.title);
  late final _content = TextEditingController(text: widget.entry?.content);
  late final _date = TextEditingController(text: _eventDate == null ? '' : formatDate(_eventDate!));
  late EntryType _type = widget.entry?.type ?? EntryType.lectureNote;
  late DateTime? _eventDate = widget.entry?.eventDate;
  PickedImage? _image;
  bool _isSaving = false;

  @override
  void dispose() {
    _title.dispose();
    _content.dispose();
    _date.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _eventDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date != null && mounted) _setDate(date);
  }

  void _setDate(DateTime? date) {
    setState(() => _eventDate = date);
    _date.text = date == null ? '' : formatDate(date);
  }

  Future<void> _pickImage() async {
    try {
      final image = await pickImage();
      if (image != null && mounted) setState(() => _image = image);
    } catch (e) {
      if (mounted) showError(context, e);
    }
  }

  Future<void> _save() async {
    if (_isSaving || !_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    final state = context.read<EntriesState>();
    final input = EntryInput(
      title: _title.text.trim(),
      content: _content.text.trim(),
      type: _type,
      eventDate: _eventDate,
    );
    final existing = widget.entry;
    try {
      final saved = await (existing == null ? state.create(widget.courseId, input) : state.update(existing.id, input));
      if (_image != null) await _saveImage(state, saved.id, _image!);
      if (mounted) Navigator.pop(context, saved);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      showError(context, e);
    }
  }

  Future<void> _saveImage(EntriesState state, int entryId, PickedImage image) async {
    try {
      await state.saveAttachment(entryId, image.bytes, image.fileName);
    } catch (_) {
      if (mounted) showMessage(context, 'The entry was saved but the image was not. Add it from the entry details.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.entry == null ? 'Add Entry' : 'Edit Entry')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(labelText: 'Title'),
              maxLength: 150,
              validator: validateRequired,
            ),
            TextFormField(
              controller: _content,
              decoration: const InputDecoration(labelText: 'Content'),
              minLines: 4,
              maxLines: 10,
              maxLength: 20000,
              validator: validateRequired,
            ),
            DropdownButtonFormField<EntryType>(
              initialValue: _type,
              decoration: const InputDecoration(labelText: 'Type'),
              items: [for (final type in EntryType.values) DropdownMenuItem(value: type, child: Text(type.label))],
              onChanged: (value) => _type = value!,
            ),
            TextFormField(
              controller: _date,
              readOnly: true,
              decoration: InputDecoration(
                labelText: 'Event date',
                suffixIcon: _eventDate == null
                    ? const Icon(Icons.event)
                    : IconButton(tooltip: 'Clear date', icon: const Icon(Icons.clear), onPressed: () => _setDate(null)),
              ),
              validator: (_) => _type == EntryType.importantDate && _eventDate == null
                  ? 'Event date is required for important dates'
                  : null,
              onTap: _pickDate,
            ),
            if (widget.entry == null)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.image),
                title: Text(_image?.fileName ?? 'Add image (optional)'),
                trailing: _image == null
                    ? null
                    : IconButton(
                        tooltip: 'Remove image',
                        icon: const Icon(Icons.clear),
                        onPressed: () => setState(() => _image = null),
                      ),
                onTap: _pickImage,
              ),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: _isSaving ? null : _save, child: Text(_isSaving ? 'Saving...' : 'Save')),
          ],
        ),
      ),
    );
  }
}
