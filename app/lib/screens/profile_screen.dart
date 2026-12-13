import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/auth_state.dart';
import '../utils/validators.dart';
import '../widgets/messages.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _fullName = TextEditingController(text: context.read<AuthState>().user?.fullName);
  bool _isSaving = false;

  @override
  void dispose() {
    _fullName.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving || !_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      await context.read<AuthState>().updateProfile(_fullName.text.trim());
      if (mounted) showMessage(context, 'Profile updated');
    } catch (e) {
      if (mounted) showError(context, e);
    }
    if (mounted) setState(() => _isSaving = false);
  }

  Future<void> _logout() async {
    final confirmed = await confirm(context, title: 'Logout', message: 'Do you want to log out?', action: 'Logout');
    if (confirmed && mounted) await context.read<AuthState>().logout();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthState>().user;
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            leading: const CircleAvatar(child: Icon(Icons.account_circle)),
            title: Text(user?.fullName ?? ''),
            subtitle: Text(user?.email ?? ''),
          ),
          TextFormField(
            controller: _fullName,
            decoration: const InputDecoration(labelText: 'Full name'),
            maxLength: 50,
            validator: validateRequired,
          ),
          ElevatedButton(onPressed: _isSaving ? null : _save, child: Text(_isSaving ? 'Saving...' : 'Save')),
          const SizedBox(height: 8),
          ElevatedButton(onPressed: _logout, child: const Text('Logout')),
        ],
      ),
    );
  }
}
