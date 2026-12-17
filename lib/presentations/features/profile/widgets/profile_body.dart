import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ProfileBody extends StatelessWidget {
  final User? user;
  final Map<String, dynamic> profileData;
  final VoidCallback? onEditProfile;
  final VoidCallback? onLogout;

  const ProfileBody({
    super.key,
    required this.user,
    required this.profileData,
    this.onEditProfile,
    this.onLogout,
  });

  String _readString(List<String> keys, {String fallback = '-'}) {
    for (final key in keys) {
      final val = profileData[key];
      if (val is String && val.trim().isNotEmpty) {
        return val.trim();
      }
    }
    return fallback;
  }

  @override
  Widget build(BuildContext context) {
    final fullName = _readString([
      'fullName',
      'name',
      'displayName',
      'username',
    ], fallback: user?.displayName ?? 'Pengguna');
    final username = _readString(['username'], fallback: '-');
    final email = user?.email ?? _readString(['email'], fallback: '-');
    final phone = _readString([
      'phoneNumber',
      'phone',
      'wa',
    ], fallback: user?.phoneNumber ?? '-');
    final address = _readString(['address', 'alamat'], fallback: '-');
    final bio = _readString(['bio'], fallback: '-');

    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    fullName,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (onEditProfile != null)
                  FilledButton.tonalIcon(
                    onPressed: onEditProfile,
                    style: FilledButton.styleFrom(
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                    ),
                    icon: const Icon(Icons.edit, size: 16),
                    label: const Text('Edit Profil'),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF1B1B1E),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Informasi Pribadi',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),
                  const Divider(height: 1, color: Colors.white12),
                  const SizedBox(height: 12),
                  _DetailRow(label: 'Username', value: username),
                  _DetailRow(label: 'Email', value: email),
                  _DetailRow(label: 'No. Telepon', value: phone),
                  _DetailRow(label: 'Alamat', value: address),
                  _DetailRow(label: 'Bio', value: bio, isLast: true),
                ],
              ),
            ),
            if (onLogout != null) ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: onLogout,
                  icon: Icon(Icons.logout, color: Colors.red.shade400),
                  label: Text(
                    'Keluar dari Akun',
                    style: TextStyle(color: Colors.red.shade400),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isLast;

  const _DetailRow({
    required this.label,
    required this.value,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Colors.grey.shade300,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(fontSize: 13, color: Colors.grey.shade400),
            ),
          ),
        ],
      ),
    );
  }
}
