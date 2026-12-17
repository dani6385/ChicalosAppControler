import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:matrix_sphere/navigations/app_navigation.dart';
import 'package:shared_services/shared_services.dart';

class ShopEndDrawer extends StatelessWidget {
  final VoidCallback? onOpenLogin;
  final VoidCallback? onLogoutSuccess;
  final String users;

  const ShopEndDrawer({
    super.key,
    this.onOpenLogin,
    this.onLogoutSuccess,
    this.users = 'users',
  });

  Future<void> _handleLogout(BuildContext context) async {
    try {
      await FirebaseAuth.instance.signOut();
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Anda telah keluar dari akun.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
        onLogoutSuccess?.call();
      }
    } catch (e, stack) {
      await rtdbService.logAppError(
        source: 'ShopEndDrawer._handleLogout',
        error: e,
        stackTrace: stack,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal keluar: $e'),
            backgroundColor: Colors.red.shade700,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  String? _extractBannerUrl(Map<String, dynamic> rtdbData) {
    final rawUrl =
        rtdbData['bannerUrl'] ?? rtdbData['banerurl'] ?? rtdbData['banner_url'];
    if (rawUrl is String && rawUrl.trim().isNotEmpty) {
      return rawUrl.trim();
    }
    return null;
  }

  String? _extractAvatarUrl(User? user, Map<String, dynamic> rtdbData) {
    final rawPhoto =
        rtdbData['photoUrl'] ?? rtdbData['photoURL'] ?? rtdbData['avatarUrl'];
    if (rawPhoto is String && rawPhoto.trim().isNotEmpty) {
      return rawPhoto.trim();
    }
    if (user?.photoURL != null && user!.photoURL!.trim().isNotEmpty) {
      return user.photoURL!.trim();
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, authSnapshot) {
          final User? user = authSnapshot.data;
          final bool isLoggedIn = user != null;

          if (!isLoggedIn) {
            return _buildDrawerList(
              context: context,
              user: null,
              isLoggedIn: false,
              rtdbData: const {},
            );
          }

          return StreamBuilder<Map<String, dynamic>?>(
            stream: rtdbService.watchMap('$users/${user.uid}'),
            builder: (context, dbSnapshot) {
              final rtdbData = dbSnapshot.data ?? const <String, dynamic>{};
              return _buildDrawerList(
                context: context,
                user: user,
                isLoggedIn: true,
                rtdbData: rtdbData,
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildDrawerList({
    required BuildContext context,
    required User? user,
    required bool isLoggedIn,
    required Map<String, dynamic> rtdbData,
  }) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        _buildHeader(context, user, isLoggedIn, rtdbData),
        if (!isLoggedIn) ...[
          ListTile(
            leading: const Icon(Icons.login),
            title: const Text('Masuk ke Akun'),
            subtitle: const Text('Login untuk melihat pesanan & profil'),
            onTap: () {
              Navigator.pop(context);
              if (onOpenLogin != null) {
                onOpenLogin!.call();
              } else {
                AppNavigation.pushToNotification(context);
              }
            },
          ),
          const Divider(),
        ] else ...[
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Pengaturan'),
            onTap: () {
              Navigator.pop(context);
              AppNavigation.pushToSettingScreen(context);
            },
          ),
          const Divider(),
          ListTile(
            leading: Icon(Icons.logout, color: Colors.red.shade700),
            title: Text('Keluar', style: TextStyle(color: Colors.red.shade700)),
            onTap: () => _handleLogout(context),
          ),
        ],
      ],
    );
  }

  Widget _buildHeader(
    BuildContext context,
    User? user,
    bool isLoggedIn,
    Map<String, dynamic> rtdbData,
  ) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    final bannerUrl = _extractBannerUrl(rtdbData);
    final avatarUrl = _extractAvatarUrl(user, rtdbData);

    final String displayName = isLoggedIn
        ? ((rtdbData['displayName'] as String?)?.trim().isNotEmpty == true
              ? (rtdbData['displayName'] as String).trim()
              : (user!.displayName?.trim().isNotEmpty == true
                    ? user.displayName!
                    : (user.email ?? user.phoneNumber ?? 'Pengguna')))
        : 'Tamu';

    final String subtitleText = isLoggedIn
        ? (user!.email ??
              user.phoneNumber ??
              'ID: ${user.uid.substring(0, 8)}...')
        : 'Belum login ke akun toko';

    return SizedBox(
      height: 185,
      child: DrawerHeader(
        margin: EdgeInsets.zero,
        padding: EdgeInsets.zero,
        decoration: BoxDecoration(
          color: primaryColor,
          image: bannerUrl != null
              ? DecorationImage(
                  image: NetworkImage(bannerUrl),
                  fit: BoxFit.cover,
                  onError: (_, _) {},
                )
              : null,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: isLoggedIn
                ? () {
                    Navigator.pop(context);
                    AppNavigation.pushToUserProfile(context);
                  }
                : null,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: bannerUrl != null
                      ? [
                          Colors.black.withValues(alpha: 0.25),
                          Colors.black.withValues(alpha: 0.72),
                        ]
                      : [primaryColor.withValues(alpha: 0.85), primaryColor],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: Colors.white,
                    child: avatarUrl != null
                        ? ClipOval(
                            child: Image.network(
                              avatarUrl,
                              width: 56,
                              height: 56,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Icon(
                                Icons.person,
                                size: 32,
                                color: primaryColor,
                              ),
                            ),
                          )
                        : Icon(
                            isLoggedIn ? Icons.person : Icons.person_outline,
                            size: 32,
                            color: primaryColor,
                          ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    subtitleText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
