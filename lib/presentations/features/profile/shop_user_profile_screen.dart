import 'dart:async';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:matrix_sphere/navigations/app_navigation.dart';
import 'package:shared_services/shared_services.dart';
import 'shop_edit_profile_screen.dart';
import 'widgets/profile_appbar.dart';
import 'widgets/profile_body.dart';

enum _ProfileMediaTarget { avatar, banner }

class ShopUserProfileScreen extends StatefulWidget {
  final String usersPath;

  const ShopUserProfileScreen({super.key, this.usersPath = 'users'});

  @override
  State<ShopUserProfileScreen> createState() => _ShopUserProfileScreenState();
}

class _ShopUserProfileScreenState extends State<ShopUserProfileScreen> {
  static const String _appKey = 'shop_sphere';
  static const String _appTitle = 'Shop Sphere';
  static const String _packageName = 'com.shop.sphere';
  static const String _routeName = '/profile';

  bool _isUploadingMedia = false;
  String? _uploadingLabel;

  @override
  void initState() {
    super.initState();
    AppTelemetryService.instance.setCurrentRoute(_routeName);
    unawaited(
      AppTelemetryService.instance.recordLog(
        app: MatrixAppSource.shopSphere,
        level: TelemetryLogLevel.info,
        message: 'ShopUserProfileScreen dibuka',
      ),
    );
  }

  String? _extractBannerUrl(Map<String, dynamic> data) {
    final raw = data['bannerUrl'] ?? data['banerurl'] ?? data['banner_url'];
    if (raw is String && raw.trim().isNotEmpty) {
      return raw.trim();
    }
    return null;
  }

  String? _extractAvatarUrl(User? user, Map<String, dynamic> data) {
    final raw = data['photoUrl'] ?? data['photoURL'] ?? data['avatarUrl'];
    if (raw is String && raw.trim().isNotEmpty) {
      return raw.trim();
    }
    if (user?.photoURL != null && user!.photoURL!.trim().isNotEmpty) {
      return user.photoURL!.trim();
    }
    return null;
  }

  String _resolveDisplayName(User user, Map<String, dynamic> data) {
    final rtdbName = data['displayName'];
    if (rtdbName is String && rtdbName.trim().isNotEmpty) {
      return rtdbName.trim();
    }
    if (user.displayName != null && user.displayName!.trim().isNotEmpty) {
      return user.displayName!.trim();
    }
    if (user.email != null && user.email!.trim().isNotEmpty) {
      return user.email!.trim();
    }
    if (user.phoneNumber != null && user.phoneNumber!.trim().isNotEmpty) {
      return user.phoneNumber!.trim();
    }
    return 'Pengguna';
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade700 : Colors.green.shade700,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _reportFailure({
    required String reason,
    required Object error,
    StackTrace? stackTrace,
    bool fatal = false,
    Map<String, dynamic> extra = const {},
  }) async {
    final effectiveStack = stackTrace ?? StackTrace.current;

    await crashlyticsService.recordError(
      error,
      effectiveStack,
      reason: reason,
      fatal: fatal,
    );

    await AppTelemetryService.instance.recordCrash(
      app: MatrixAppSource.shopSphere,
      error: error,
      stackTrace: effectiveStack,
      reason: reason,
      fatal: fatal,
      extra: extra,
    );

    try {
      await crashReportRtdbService.saveReport(
        appKey: _appKey,
        appTitle: _appTitle,
        packageName: _packageName,
        reason: reason,
        message: error.toString(),
        stackTrace: effectiveStack,
        fatal: fatal,
      );
    } catch (_) {}

    await rtdbService.logAppError(
      source: 'ShopUserProfileScreen:$reason',
      error: error,
      stackTrace: effectiveStack,
    );
  }

  Future<void> _logout(BuildContext context) async {
    try {
      await crashlyticsService.log('ShopUserProfileScreen: mulai logout');
      await AppTelemetryService.instance.recordLog(
        app: MatrixAppSource.shopSphere,
        level: TelemetryLogLevel.info,
        message: 'Pengguna melakukan logout dari Shop Sphere',
      );

      await FirebaseAuth.instance.signOut();
      await crashlyticsService.setUserIdentifier('');

      if (!context.mounted) return;
      AppNavigation.goToHome(context);
    } catch (e, stack) {
      await _reportFailure(
        reason: 'shop_user_profile_logout_failed',
        error: e,
        stackTrace: stack,
        fatal: false,
      );
      if (!context.mounted) return;
      _showSnackBar('Gagal keluar: $e', isError: true);
    }
  }

  void _openEditPage(
    BuildContext context,
    User user,
    Map<String, dynamic> data,
  ) {
    unawaited(
      crashlyticsService.log('ShopUserProfileScreen: buka ShopEditProfile'),
    );
    unawaited(
      AppTelemetryService.instance.recordLog(
        app: MatrixAppSource.shopSphere,
        level: TelemetryLogLevel.info,
        message: 'Membuka halaman edit profil',
        extra: {'uid': user.uid},
      ),
    );

    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute(
        builder: (_) =>
            ShopAddOrEditProfileScreen(user: user, initialData: data),
      ),
    );
  }

  Future<ImageSource?> _showSourcePickerSheet(
    BuildContext context,
    _ProfileMediaTarget target,
  ) async {
    final title = target == _ProfileMediaTarget.avatar
        ? 'Ubah Foto Profil'
        : 'Ubah Banner Profil';

    return showModalBottomSheet<ImageSource>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Pilih dari Galeri'),
              onTap: () => Navigator.of(sheetContext).pop(ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Ambil Foto Kamera'),
              onTap: () => Navigator.of(sheetContext).pop(ImageSource.camera),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _pickAndUploadMedia({
    required BuildContext context,
    required User user,
    required _ProfileMediaTarget target,
  }) async {
    if (_isUploadingMedia) return;

    final ImageSource? source = await _showSourcePickerSheet(context, target);
    if (source == null) return;

    final bool isAvatar = target == _ProfileMediaTarget.avatar;
    final String label = isAvatar ? 'foto profil' : 'banner profil';

    setState(() {
      _isUploadingMedia = true;
      _uploadingLabel = 'Mengunggah $label...';
    });

    try {
      await crashlyticsService.log(
        'ShopUserProfileScreen: pilih $label via $source',
      );
      await AppTelemetryService.instance.recordLog(
        app: MatrixAppSource.shopSphere,
        level: TelemetryLogLevel.info,
        message: 'Memilih $label dari ${source.name}',
        extra: {'uid': user.uid, 'target': target.name},
      );

      final File? pickedFile = source == ImageSource.camera
          ? await imagePickerService.captureFromCamera(
              imageQuality: 80,
              maxWidth: isAvatar ? 1024 : 1600,
              maxHeight: isAvatar ? 1024 : 900,
            )
          : await imagePickerService.pickSingleImage(
              source: ImageSource.gallery,
              imageQuality: 80,
              maxWidth: isAvatar ? 1024 : 1600,
              maxHeight: isAvatar ? 1024 : 900,
            );

      if (pickedFile == null) {
        return;
      }

      final String prefix = isAvatar ? 'avatar' : 'banner';
      final String fileName =
          '${_appKey}_${prefix}_${user.uid}_${DateTime.now().millisecondsSinceEpoch}.jpg';

      final ImgbbUploadResult uploadResult = await imgbbService.uploadFile(
        pickedFile,
        fileName: fileName,
      );

      final String imageUrl = uploadResult.displayUrl.isNotEmpty
          ? uploadResult.displayUrl
          : uploadResult.url;
      final String nowIso = DateTime.now().toIso8601String();

      if (isAvatar) {
        try {
          await user.updatePhotoURL(imageUrl);
        } catch (_) {}

        await rtdbService
            .updateData('${widget.usersPath}/${user.uid}', <String, Object?>{
              'photoUrl': imageUrl,
              'photoURL': imageUrl,
              'avatarUrl': imageUrl,
              'avatarThumbUrl': uploadResult.thumbUrl,
              'updatedAt': nowIso,
            });
      } else {
        await rtdbService
            .updateData('${widget.usersPath}/${user.uid}', <String, Object?>{
              'bannerUrl': imageUrl,
              'banner_url': imageUrl,
              'bannerThumbUrl': uploadResult.thumbUrl,
              'updatedAt': nowIso,
            });
      }

      await AppTelemetryService.instance.recordLog(
        app: MatrixAppSource.shopSphere,
        level: TelemetryLogLevel.info,
        message: 'Berhasil mengunggah dan menyimpan $label',
        extra: {
          'uid': user.uid,
          'target': target.name,
          'imgbb_id': uploadResult.id,
        },
      );

      _showSnackBar('Berhasil memperbarui $label.');
    } catch (e, stack) {
      await _reportFailure(
        reason: 'shop_user_profile_upload_${target.name}_failed',
        error: e,
        stackTrace: stack,
        fatal: false,
        extra: {'uid': user.uid, 'target': target.name},
      );
      _showSnackBar('Gagal mengunggah $label: $e', isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _isUploadingMedia = false;
          _uploadingLabel = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          StreamBuilder<User?>(
            stream: FirebaseAuth.instance.authStateChanges(),
            builder: (context, authSnapshot) {
              final User? user = authSnapshot.data;

              if (user == null) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.person_off_outlined, size: 56),
                        const SizedBox(height: 12),
                        const Text(
                          'Anda belum masuk ke akun.',
                          style: TextStyle(fontSize: 16),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () => AppNavigation.pushToLogin(context),
                          icon: const Icon(Icons.login),
                          label: const Text('Masuk ke Akun'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return StreamBuilder<Map<String, dynamic>?>(
                stream: rtdbService.watchMap('${widget.usersPath}/${user.uid}'),
                builder: (context, dbSnapshot) {
                  unawaited(crashlyticsService.setUserIdentifier(user.uid));
                  unawaited(
                    crashlyticsService.setCustomKey('app_name', _appKey),
                  );
                  unawaited(
                    crashlyticsService.setCustomKey('app_key', _appKey),
                  );
                  unawaited(
                    crashlyticsService.setCustomKey('app_label', _appTitle),
                  );

                  if (dbSnapshot.connectionState == ConnectionState.waiting &&
                      !dbSnapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (dbSnapshot.hasError) {
                    unawaited(
                      _reportFailure(
                        reason: 'shop_user_profile_watch_user_error',
                        error: dbSnapshot.error!,
                        stackTrace: dbSnapshot.stackTrace,
                        fatal: false,
                        extra: {'uid': user.uid},
                      ),
                    );
                  }

                  final Map<String, dynamic> data =
                      dbSnapshot.data ?? const <String, dynamic>{};
                  final String displayName = _resolveDisplayName(user, data);
                  final String subtitle =
                      user.email ??
                      user.phoneNumber ??
                      'ID: ${user.uid.substring(0, 8)}...';

                  return CustomScrollView(
                    slivers: [
                      ProfileAppbar(
                        displayName: displayName,
                        subtitle: subtitle,
                        avatarUrl: _extractAvatarUrl(user, data),
                        bannerUrl: _extractBannerUrl(data),
                        onEditTap: () => _openEditPage(context, user, data),
                      ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                          child: Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: _isUploadingMedia
                                      ? null
                                      : () => _pickAndUploadMedia(
                                          context: context,
                                          user: user,
                                          target: _ProfileMediaTarget.avatar,
                                        ),
                                  icon: const Icon(Icons.portrait_outlined),
                                  label: const Text('Foto Profil'),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: _isUploadingMedia
                                      ? null
                                      : () => _pickAndUploadMedia(
                                          context: context,
                                          user: user,
                                          target: _ProfileMediaTarget.banner,
                                        ),
                                  icon: const Icon(Icons.image_outlined),
                                  label: const Text('Banner'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      ProfileBody(
                        user: user,
                        profileData: data,
                        onEditProfile: () => _openEditPage(context, user, data),
                        onLogout: () => _logout(context),
                      ),
                    ],
                  );
                },
              );
            },
          ),
          if (_isUploadingMedia)
            Container(
              color: Colors.black45,
              child: Center(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 20,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(),
                        const SizedBox(height: 12),
                        Text(_uploadingLabel ?? 'Memproses gambar...'),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
