import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/constants/app_enums.dart';
import '../../core/utils/image_upload_helper.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../providers/providers.dart';
import '../../providers/auth_controller.dart';
import '../../widgets/primary_button.dart';

class BusinessVerifyScreen extends ConsumerStatefulWidget {
  /// When embedded as the Profile tab: no back button, and Logout buttons show.
  final bool embedded;
  const BusinessVerifyScreen({super.key, this.embedded = false});
  @override
  ConsumerState<BusinessVerifyScreen> createState() =>
      _BusinessVerifyScreenState();
}

class _BusinessVerifyScreenState extends ConsumerState<BusinessVerifyScreen> {
  final _name = TextEditingController();
  final _cat = TextEditingController();
  final _web = TextEditingController();
  final _gst = TextEditingController();
  final _instagram = TextEditingController();
  bool _saving = false;
  bool _init = false;
  String _photoUrl = '';

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider).valueOrNull;
    if (user != null && !_init) {
      _name.text = user.businessName;
      _cat.text = user.businessCategory;
      _web.text = user.website;
      _gst.text = user.gstNumber;
      _instagram.text = user.igUserId ?? '';
      _photoUrl = user.photoUrl;
      _init = true;
    }
    final role = user?.role.label ?? 'Business';
    final bottomSpace = widget.embedded
        ? 66 + 16 + MediaQuery.of(context).padding.bottom + 12.0
        : 24.0;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: widget.embedded
          ? null
          : AppBar(
              leading: const BackButton(),
              title: Text('$role Verification',
                  style: AppText.h2.copyWith(color: AppColors.primary))),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
            20,
            widget.embedded ? MediaQuery.of(context).padding.top + 16 : 20,
            20,
            bottomSpace),
        children: [
          if (widget.embedded)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('$role Profile',
                      style: AppText.h1.copyWith(fontSize: 26)),
                  IconButton(
                    tooltip: 'Logout',
                    onPressed: _confirmLogout,
                    icon: const Icon(Icons.logout, color: AppColors.danger),
                  ),
                ],
              ),
            ),
          if (user?.verified == true)
            Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12)),
              child: const Row(children: [
                Icon(Icons.verified, color: AppColors.success),
                SizedBox(width: 8),
                Text('Verified',
                    style: TextStyle(
                        color: AppColors.success, fontWeight: FontWeight.w700)),
              ]),
            ),
          Text('Tell us about your ${role.toLowerCase()}', style: AppText.h3),
          const SizedBox(height: 4),
          Text(
              'Add your brand profile details, Instagram handle, and logo before verification.',
              style: AppText.muted),
          const SizedBox(height: 20),
          Center(
            child: Column(children: [
              CircleAvatar(
                radius: 42,
                backgroundColor: AppColors.primarySoft,
                backgroundImage: _photoUrl.isNotEmpty
                    ? CachedNetworkImageProvider(_photoUrl)
                    : null,
                child: _photoUrl.isEmpty
                    ? const Icon(Icons.storefront,
                        size: 34, color: AppColors.primary)
                    : null,
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed:
                    _saving ? null : () => _uploadBusinessPhoto(user?.uid),
                icon: const Icon(Icons.upload_outlined),
                label: Text(_photoUrl.isEmpty
                    ? 'Upload business photo'
                    : 'Change business photo'),
              ),
            ]),
          ),
          const SizedBox(height: 20),
          _field(_name, '$role name', Icons.business),
          _field(_cat, 'Industry / Category', Icons.category),
          _field(_instagram, 'Instagram handle', Icons.alternate_email),
          _field(_web, 'Website (optional)', Icons.link),
          _field(_gst, 'GST / Reg. number (optional)', Icons.receipt_long),
          const SizedBox(height: 20),
          PrimaryButton(
            label: _saving ? 'Saving...' : 'Save & Submit for Verification',
            onTap: _saving ? null : () => _save(user?.uid),
          ),
          if (widget.embedded) ...[
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.danger,
                  side: const BorderSide(color: AppColors.danger),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _confirmLogout,
                icon: const Icon(Icons.logout),
                label: const Text('Logout',
                    style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Logout?'),
        content: const Text(
            'You will need to verify your number again to log back in.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () async {
              Navigator.pop(ctx);
              await ref.read(authControllerProvider.notifier).logout();
              if (mounted) context.go('/role');
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  Future<void> _save(String? uid) async {
    if (uid == null || _name.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Business name is required')));
      return;
    }
    if (_instagram.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Instagram handle is required')));
      return;
    }
    if (_photoUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please upload a business photo')));
      return;
    }
    setState(() => _saving = true);
    await ref.read(firestoreServiceProvider).saveBusinessProfile(uid, {
      'businessName': _name.text.trim(),
      'businessCategory': _cat.text.trim(),
      'website': _web.text.trim(),
      'gstNumber': _gst.text.trim(),
      'igUserId': _instagram.text.trim().replaceAll('@', ''),
      'photoUrl': _photoUrl,
      'verified': _gst.text.trim().isNotEmpty,
      'name': _name.text.trim(),
    });
    setState(() => _saving = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(_gst.text.trim().isNotEmpty
              ? 'Verified ✓'
              : 'Submitted — verification pending'),
          backgroundColor: AppColors.success));
      if (!widget.embedded) Navigator.pop(context);
    }
  }

  Future<void> _uploadBusinessPhoto(String? uid) async {
    if (uid == null) return;
    setState(() => _saving = true);
    try {
      final url = await ImageUploadHelper.pickAndUploadImage(
        storagePath:
            'business-photos/$uid/${DateTime.now().millisecondsSinceEpoch}.jpg',
      );
      if (url != null) {
        await ref
            .read(firestoreServiceProvider)
            .saveBusinessProfile(uid, {'photoUrl': url});
        if (mounted) setState(() => _photoUrl = url);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Photo upload failed: $e')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _field(TextEditingController c, String label, IconData icon) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: TextField(
            controller: c,
            decoration: InputDecoration(
                labelText: label, prefixIcon: Icon(icon, size: 20))),
      );
}
