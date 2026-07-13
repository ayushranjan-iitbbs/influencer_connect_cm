import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../providers/providers.dart';
import '../../widgets/primary_button.dart';
import '../../data/services/seed_service.dart';

const kCategories = [
  'Actor/Actress', 'Fashion', 'Food', 'Travel', 'Tech', 'Fitness',
  'Beauty', 'Comedy', 'Education', 'Gaming', 'Finance', 'Lifestyle'
];

class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});
  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final _name = TextEditingController();
  final _location = TextEditingController();
  String _gender = 'Male';
  String? _category;
  DateTime? _dob;
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Complete your profile', style: AppText.h3)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _label('Name'),
          TextField(controller: _name, decoration: const InputDecoration(hintText: 'Your full name')),
          _label('Gender'),
          DropdownButtonFormField<String>(
            value: _gender,
            items: const ['Male', 'Female', 'Other']
                .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                .toList(),
            onChanged: (v) => setState(() => _gender = v!),
          ),
          _label('Location'),
          TextField(controller: _location, decoration: const InputDecoration(hintText: 'City, State')),
          _label('Date of Birth'),
          InkWell(
            onTap: _pickDob,
            child: InputDecorator(
              decoration: const InputDecoration(),
              child: Text(_dob == null ? 'Select date' : '${_dob!.month}/${_dob!.day}/${_dob!.year}'),
            ),
          ),
          _label('Category'),
          DropdownButtonFormField<String>(
            value: _category,
            hint: const Text('Select category'),
            items: kCategories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
            onChanged: (v) => setState(() => _category = v),
          ),
          const SizedBox(height: 32),
          PrimaryButton(label: 'Save & Continue', loading: _saving, onTap: _save),
          const SizedBox(height: 12),
          // Optional: seed Firestore once for demo content.
          Center(
            child: TextButton(
              onPressed: () async {
                await SeedService(ref.read(firestoreProvider)).seedAll();
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Sample campaigns & content seeded.')));
                }
              },
              child: const Text('(Dev) Seed sample content'),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.fromLTRB(0, 18, 0, 8),
        child: Text(t, style: AppText.label),
      );

  Future<void> _pickDob() async {
    final d = await showDatePicker(
      context: context,
      initialDate: DateTime(2003, 3, 6),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (d != null) setState(() => _dob = d);
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty || _category == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Name and category are required'),
              backgroundColor: AppColors.danger));
      return;
    }
    setState(() => _saving = true);
    final uid = ref.read(sessionUidProvider)!;
    await ref.read(authServiceProvider).updateUser(uid, {
      'name': _name.text.trim(),
      'gender': _gender,
      'location': _location.text.trim(),
      'dob': _dob,
      'category': _category,
    });
    setState(() => _saving = false);
    if (mounted) context.go('/home');
  }
}
