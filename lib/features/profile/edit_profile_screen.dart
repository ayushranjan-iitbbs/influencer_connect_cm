import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_text_styles.dart';
import '../../providers/providers.dart';
import '../../widgets/primary_button.dart';
import '../onboarding/profile_setup_screen.dart' show kCategories;

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});
  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  late TextEditingController _name, _location, _email, _bio;
  String _gender = 'Male';
  String? _category;
  DateTime? _dob;
  bool _saving = false;
  bool _init = false;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider).valueOrNull;
    if (user != null && !_init) {
      _init = true;
      _name = TextEditingController(text: user.name);
      _location = TextEditingController(text: user.location);
      _email = TextEditingController(text: user.email);
      _bio = TextEditingController(text: user.bio);
      _gender = user.gender.isEmpty ? 'Male' : user.gender;
      _category = user.category.isEmpty ? null : user.category;
      _dob = user.dob;
    }
    if (user == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      appBar: AppBar(leading: const BackButton()),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        _l('Name'), TextField(controller: _name),
        _l('Gender'),
        DropdownButtonFormField(value: _gender,
            items: ['Male', 'Female', 'Other'].map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
            onChanged: (v) => setState(() => _gender = v as String)),
        _l('Location'), TextField(controller: _location),
        _l('Date of Birth'),
        InkWell(
          onTap: () async {
            final d = await showDatePicker(context: context, initialDate: _dob ?? DateTime(2003), firstDate: DateTime(1950), lastDate: DateTime.now());
            if (d != null) setState(() => _dob = d);
          },
          child: InputDecorator(decoration: const InputDecoration(),
              child: Text(_dob == null ? 'Select date' : '${_dob!.month}/${_dob!.day}/${_dob!.year}')),
        ),
        _l('Email'), TextField(controller: _email, decoration: const InputDecoration(hintText: 'Enter your email')),
        _l('Bio'), TextField(controller: _bio, maxLines: 4, decoration: const InputDecoration(hintText: 'Enter your bio')),
        _l('Category'),
        DropdownButtonFormField(value: _category, hint: const Text('Select category'),
            items: kCategories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
            onChanged: (v) => setState(() => _category = v as String)),
        const SizedBox(height: 28),
        PrimaryButton(label: 'Update', loading: _saving, onTap: () async {
          setState(() => _saving = true);
          await ref.read(authServiceProvider).updateUser(user.uid, {
            'name': _name.text.trim(), 'gender': _gender, 'location': _location.text.trim(),
            'email': _email.text.trim(), 'bio': _bio.text.trim(), 'category': _category, 'dob': _dob,
          });
          setState(() => _saving = false);
          if (mounted) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile updated ✓'))); context.pop(); }
        }),
      ]),
    );
  }

  Widget _l(String t) => Padding(padding: const EdgeInsets.fromLTRB(0, 16, 0, 8), child: Text(t, style: AppText.label));
}
