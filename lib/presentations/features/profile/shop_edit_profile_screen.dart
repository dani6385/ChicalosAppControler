import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_services/shared_services.dart';

import 'widgets/profile_form.dart';

class ShopAddOrEditProfileScreen extends StatefulWidget {
  final User user;
  final Map<String, dynamic> initialData;
  final String usersPath;

  const ShopAddOrEditProfileScreen({
    super.key,
    required this.user,
    this.initialData = const <String, dynamic>{},
    this.usersPath = 'users',
  });

  @override
  State<ShopAddOrEditProfileScreen> createState() =>
      _ShopAddOrEditProfileScreenState();
}

class _ShopAddOrEditProfileScreenState
    extends State<ShopAddOrEditProfileScreen> {
  bool _isSaving = false;
  bool _isUploadingImage = false;

  Future<String?> _uploadMedia({required bool isBanner}) async {
    try {
      final File? file = await imagePickerService.pickSingleImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: isBanner ? 1600 : 1024,
        maxHeight: isBanner ? 900 : 1024,
      );
      if (file == null) return null;

      if (mounted) setState(() => _isUploadingImage = true);

      final prefix = isBanner ? 'banner' : 'avatar';
      final fileName =
          'shop_sphere_${prefix}_${widget.user.uid}_${DateTime.now().millisecondsSinceEpoch}.jpg';

      final ImgbbUploadResult result = await imgbbService.uploadFile(
        file,
        fileName: fileName,
      );

      return result.displayUrl.isNotEmpty ? result.displayUrl : result.url;
    } catch (e, stack) {
      await crashlyticsService.recordError(
        e,
        stack,
        reason: 'shop_profile_form_upload_failed',
      );
      await rtdbService.logAppError(
        source: 'ShopAddOrEditProfileScreen._uploadMedia',
        error: e,
        stackTrace: stack,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal upload gambar: $e')),
        );
      }
      return null;
    } finally {
      if (mounted) setState(() => _isUploadingImage = false);
    }
  }

  Future<void> _saveProfile(ProfileFormData formData) async {
    setState(() => _isSaving = true);
    try {
      final nowIso = DateTime.now().toIso8601String();
      final uid = widget.user.uid;

      if (formData.displayName.isNotEmpty) {
        try {
          await widget.user.updateDisplayName(formData.displayName);
        } catch (_) {}
      }

      if (formData.photoUrl.isNotEmpty) {
        try {
          await widget.user.updatePhotoURL(formData.photoUrl);
        } catch (_) {}
      }

      final payload = <String, Object?>{
        'uid': uid,
        'email': widget.user.email ?? '',
        'displayName': formData.displayName,
        'username': formData.username,
        'phoneNumber': formData.phoneNumber,
        'address': formData.address,
        'bio': formData.bio,
        if (formData.photoUrl.isNotEmpty) 'photoUrl': formData.photoUrl,
        if (formData.photoUrl.isNotEmpty) 'photoURL': formData.photoUrl,
        if (formData.bannerUrl.isNotEmpty) 'bannerUrl': formData.bannerUrl,
        'updatedAt': nowIso,
        'createdAt': widget.initialData['createdAt'] ?? nowIso,
      };

      await rtdbService.updateData('${widget.usersPath}/$uid', payload);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data profil berhasil disimpan.')),
      );
      Navigator.of(context).pop(true);
    } catch (e, stack) {
      await crashlyticsService.recordError(
        e,
        stack,
        reason: 'shop_profile_form_save_failed',
      );
      await rtdbService.logAppError(
        source: 'ShopAddOrEditProfileScreen._saveProfile',
        error: e,
        stackTrace: stack,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan profil: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.initialData;
    final initialPhoto =
        (data['photoUrl'] ?? data['photoURL'] ?? widget.user.photoURL ?? '')
            .toString();
    final initialBanner =
        (data['bannerUrl'] ?? data['banerurl'] ?? '').toString();

    return Scaffold(
      appBar: AppBar(title: const Text('Lengkapi / Edit Profil')),
      body: ProfileForm(
        initialValues: ProfileFormData(
          displayName: (data['displayName'] ?? widget.user.displayName ?? '')
              .toString(),
          username: (data['username'] ?? '').toString(),
          phoneNumber:
              (data['phoneNumber'] ?? widget.user.phoneNumber ?? '').toString(),
          address: (data['address'] ?? '').toString(),
          bio: (data['bio'] ?? '').toString(),
          photoUrl: initialPhoto,
          bannerUrl: initialBanner,
        ),
        isSaving: _isSaving,
        isUploadingImage: _isUploadingImage,
        onPickAndUploadPhoto: () => _uploadMedia(isBanner: false),
        onPickAndUploadBanner: () => _uploadMedia(isBanner: true),
        onSubmit: _saveProfile,
      ),
    );
  }
}