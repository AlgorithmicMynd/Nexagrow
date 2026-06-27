import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/services/api_service.dart';
import '../../providers/auth_provider.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  // Profile editing state
  bool _editing = false;
  bool _saving = false;
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _address1Ctrl = TextEditingController();
  final _address2Ctrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _stateCtrl = TextEditingController();
  final _pincodeCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _address1Ctrl.dispose();
    _address2Ctrl.dispose();
    _cityCtrl.dispose();
    _stateCtrl.dispose();
    _pincodeCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    try {
      final data = await ApiService.getMap('/api/profile');
      if (mounted) {
        setState(() {
          _nameCtrl.text = (data['full_name'] as String?) ?? '';
          _phoneCtrl.text = (data['phone'] as String?) ?? '';
          _address1Ctrl.text = (data['address_line1'] as String?) ?? '';
          _address2Ctrl.text = (data['address_line2'] as String?) ?? '';
          _cityCtrl.text = (data['city'] as String?) ?? '';
          _stateCtrl.text = (data['state'] as String?) ?? '';
          _pincodeCtrl.text = (data['pincode'] as String?) ?? '';
        });
      }
    } catch (_) {}
  }

  Future<void> _saveProfile() async {
    setState(() => _saving = true);
    try {
      await ApiService.put('/api/profile', body: {
        'full_name': _nameCtrl.text.trim(),
        'phone': _phoneCtrl.text.trim(),
        'address_line1': _address1Ctrl.text.trim(),
        'address_line2': _address2Ctrl.text.trim(),
        'city': _cityCtrl.text.trim(),
        'state': _stateCtrl.text.trim(),
        'pincode': _pincodeCtrl.text.trim(),
      });
      if (mounted) {
        setState(() => _editing = false);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Profile saved!'),
            backgroundColor: AppColors.success));
      }
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Error: $e'), backgroundColor: AppColors.error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(currentUserProvider);
    final user = userAsync.valueOrNull;
    final displayName = _nameCtrl.text.isNotEmpty
        ? _nameCtrl.text
        : (user?.username.split('@').first ?? 'User');
    final initials =
        displayName.isNotEmpty ? displayName[0].toUpperCase() : 'U';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          if (_editing)
            TextButton(
                onPressed: () {
                  setState(() => _editing = false);
                  _loadProfile();
                },
                child: const Text('Cancel'))
          else
            IconButton(
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => setState(() => _editing = true),
                tooltip: 'Edit Profile'),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Avatar + basic info
            const SizedBox(height: 8),
            CircleAvatar(
              radius: 52,
              backgroundColor: AppColors.leaf100,
              child: Text(initials,
                  style: const TextStyle(
                      fontSize: 38,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary)),
            ),
            const SizedBox(height: 12),
            Text(displayName,
                style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary)),
            Text(user?.username ?? '',
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 14)),
            const SizedBox(height: 28),

            // Editable profile fields
            _editing
                ? _EditingCard(
                    nameCtrl: _nameCtrl,
                    phoneCtrl: _phoneCtrl,
                    address1Ctrl: _address1Ctrl,
                    address2Ctrl: _address2Ctrl,
                    cityCtrl: _cityCtrl,
                    stateCtrl: _stateCtrl,
                    pincodeCtrl: _pincodeCtrl,
                    saving: _saving,
                    onSave: _saveProfile,
                  )
                : _ReadonlyCard(
                    name: _nameCtrl.text,
                    phone: _phoneCtrl.text,
                    address1: _address1Ctrl.text,
                    address2: _address2Ctrl.text,
                    city: _cityCtrl.text,
                    state: _stateCtrl.text,
                    pincode: _pincodeCtrl.text,
                    onEdit: () => setState(() => _editing = true),
                  ),

            const SizedBox(height: 16),

            // Quick links
            _ProfileTile(
                icon: Icons.receipt_long_outlined,
                label: 'My Orders',
                subtitle: 'Track & manage your orders',
                onTap: () => context.go('/orders')),
            _ProfileTile(
                icon: Icons.favorite_border_rounded,
                label: 'Wishlist',
                subtitle: 'Your saved products',
                onTap: () => context.go('/wishlist')),
            _ProfileTile(
                icon: Icons.help_outline_rounded,
                label: 'Help & Support',
                subtitle: 'Contact us anytime',
                onTap: () => _showSupportDialog(context)),
            _ProfileTile(
                icon: Icons.info_outline_rounded,
                label: 'About NexaGrow',
                subtitle: 'Version 1.0.0',
                onTap: () => _showAbout(context)),

            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: const BorderSide(color: AppColors.error),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text('Sign Out'),
                      content: const Text('Are you sure you want to sign out?'),
                      actions: [
                        TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text('Cancel')),
                        TextButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text('Sign Out',
                                style: TextStyle(color: AppColors.error))),
                      ],
                    ),
                  );
                  if (confirm == true && context.mounted) {
                    await ref.read(authNotifierProvider.notifier).signOut();
                    context.go('/login');
                  }
                },
                icon: const Icon(Icons.logout_rounded),
                label: const Text(AppStrings.logout),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  void _showSupportDialog(BuildContext context) {
    showDialog(
        context: context,
        builder: (_) => AlertDialog(
              title: const Text('Help & Support'),
              content: const Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('📧 Email: support@nexagrow.com'),
                    SizedBox(height: 8),
                    Text('📞 Phone: +91 XXXXX XXXXX'),
                    SizedBox(height: 8),
                    Text('⏰ Mon–Sat, 9am–6pm IST'),
                  ]),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Close'))
              ],
            ));
  }

  void _showAbout(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'NexaGrow',
      applicationVersion: '1.0.0',
      applicationLegalese: '© 2025 NexaGrow. All rights reserved.',
      applicationIcon: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Image.asset('assets/images/app_icon.png', width: 48, height: 48),
      ),
      children: [
        const Text('Organic Moringa & Wellness Products. Farm to Home.')
      ],
    );
  }
}

// ── Read-only profile view ────────────────────────────────────────────────────
class _ReadonlyCard extends StatelessWidget {
  final String name, phone, address1, address2, city, state, pincode;
  final VoidCallback onEdit;
  const _ReadonlyCard(
      {required this.name,
      required this.phone,
      required this.address1,
      required this.address2,
      required this.city,
      required this.state,
      required this.pincode,
      required this.onEdit});

  @override
  Widget build(BuildContext context) {
    final hasAddress = address1.isNotEmpty || city.isNotEmpty;
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          Row(children: [
            const Text('Personal Info',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const Spacer(),
            GestureDetector(
                onTap: onEdit,
                child: const Text('Edit',
                    style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                        fontSize: 13))),
          ]),
          const Divider(height: 20),
          if (phone.isNotEmpty) _row(Icons.phone_outlined, 'Phone', phone),
          const SizedBox(height: 12),
          if (hasAddress) ...[
            const Align(
                alignment: Alignment.centerLeft,
                child: Text('Default Address',
                    style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: AppColors.textSecondary))),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  color: AppColors.leaf50,
                  borderRadius: BorderRadius.circular(10)),
              child:
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Icon(Icons.location_on_outlined,
                    color: AppColors.primary, size: 18),
                const SizedBox(width: 8),
                Expanded(
                    child: Text(
                  [
                    address1,
                    if (address2.isNotEmpty) address2,
                    if (city.isNotEmpty || state.isNotEmpty)
                      '$city${city.isNotEmpty && state.isNotEmpty ? ", " : ""}$state',
                    if (pincode.isNotEmpty) pincode
                  ].where((s) => s.isNotEmpty).join('\n'),
                  style: const TextStyle(
                      fontSize: 13, color: AppColors.textPrimary, height: 1.5),
                )),
              ]),
            ),
          ] else
            const Text('No address saved yet. Tap Edit to add one.',
                style: TextStyle(color: AppColors.textLight, fontSize: 13)),
        ]),
      ),
    );
  }

  Widget _row(IconData icon, String label, String value) => Row(children: [
        Icon(icon, size: 18, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        Text('$label: ',
            style:
                const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
        Text(value,
            style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13)),
      ]);
}

// ── Editing form ──────────────────────────────────────────────────────────────
class _EditingCard extends StatelessWidget {
  final TextEditingController nameCtrl,
      phoneCtrl,
      address1Ctrl,
      address2Ctrl,
      cityCtrl,
      stateCtrl,
      pincodeCtrl;
  final bool saving;
  final VoidCallback onSave;
  const _EditingCard(
      {required this.nameCtrl,
      required this.phoneCtrl,
      required this.address1Ctrl,
      required this.address2Ctrl,
      required this.cityCtrl,
      required this.stateCtrl,
      required this.pincodeCtrl,
      required this.saving,
      required this.onSave});

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Edit Profile',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          const Divider(height: 20),
          _field(nameCtrl, 'Full Name', Icons.person_outline),
          const SizedBox(height: 12),
          _field(phoneCtrl, 'Phone Number', Icons.phone_outlined,
              type: TextInputType.phone),
          const SizedBox(height: 20),
          const Text('Shipping Address',
              style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: AppColors.textSecondary)),
          const SizedBox(height: 10),
          _field(address1Ctrl, 'Address Line 1', Icons.location_on_outlined),
          const SizedBox(height: 12),
          _field(address2Ctrl, 'Address Line 2 (optional)',
              Icons.location_on_outlined),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
                child: _field(cityCtrl, 'City', Icons.location_city_outlined)),
            const SizedBox(width: 12),
            Expanded(
                child: _field(pincodeCtrl, 'Pincode', Icons.pin_drop_outlined,
                    type: TextInputType.number, maxLength: 6)),
          ]),
          const SizedBox(height: 12),
          _field(stateCtrl, 'State', Icons.map_outlined),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: saving ? null : onSave,
              icon: saving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.save_outlined, size: 18),
              label: Text(saving ? 'Saving…' : 'Save Changes'),
              style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14)),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _field(TextEditingController ctrl, String label, IconData icon,
          {TextInputType? type, int? maxLength}) =>
      TextFormField(
        controller: ctrl,
        keyboardType: type,
        maxLength: maxLength,
        decoration: InputDecoration(
            labelText: label,
            prefixIcon: Icon(icon, size: 18),
            counterText: maxLength != null ? '' : null),
      );
}

// ── Profile tile ──────────────────────────────────────────────────────────────
class _ProfileTile extends StatelessWidget {
  final IconData icon;
  final String label, subtitle;
  final VoidCallback onTap;
  const _ProfileTile(
      {required this.icon,
      required this.label,
      required this.subtitle,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
              color: AppColors.leaf50, borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: AppColors.primary, size: 22),
        ),
        title: Text(label,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        subtitle: Text(subtitle,
            style:
                const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        trailing: const Icon(Icons.chevron_right, color: AppColors.textLight),
        onTap: onTap,
      ),
    );
  }
}
