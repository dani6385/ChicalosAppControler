import 'package:flutter/material.dart';

class ProfileFormData {
  final String displayName;
  final String username;
  final String phoneNumber;
  final String address;
  final String bio;
  final String photoUrl;
  final String bannerUrl;

  const ProfileFormData({
    required this.displayName,
    required this.username,
    required this.phoneNumber,
    required this.address,
    required this.bio,
    this.photoUrl = '',
    this.bannerUrl = '',
  });
}

class ProfileForm extends StatefulWidget {
  final ProfileFormData initialValues;
  final bool isSaving;
  final bool isUploadingImage;
  final Future<void> Function(ProfileFormData data) onSubmit;
  final Future<String?> Function()? onPickAndUploadPhoto;
  final Future<String?> Function()? onPickAndUploadBanner;

  const ProfileForm({
    super.key,
    required this.initialValues,
    required this.onSubmit,
    this.isSaving = false,
    this.isUploadingImage = false,
    this.onPickAndUploadPhoto,
    this.onPickAndUploadBanner,
  });

  @override
  State<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<ProfileForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _usernameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _photoUrlController;
  late final TextEditingController _bannerUrlController;
  late final TextEditingController _addressController;
  late final TextEditingController _bioController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.initialValues.displayName,
    );
    _usernameController = TextEditingController(
      text: widget.initialValues.username,
    );
    _phoneController = TextEditingController(
      text: widget.initialValues.phoneNumber,
    );
    _addressController = TextEditingController(
      text: widget.initialValues.address,
    );
    _bioController = TextEditingController(text: widget.initialValues.bio);
    _photoUrlController = TextEditingController(
      text: widget.initialValues.photoUrl,
    );
    _bannerUrlController = TextEditingController(
      text: widget.initialValues.bannerUrl,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _phoneController.dispose();
    _photoUrlController.dispose();
    _bannerUrlController.dispose();
    _addressController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _handlePickPhoto() async {
    if (widget.onPickAndUploadPhoto == null || _isBusy) return;
    final uploadedUrl = await widget.onPickAndUploadPhoto!.call();
    if (uploadedUrl != null && uploadedUrl.isNotEmpty && mounted) {
      setState(() => _photoUrlController.text = uploadedUrl);
    }
  }

  Future<void> _handlePickBanner() async {
    if (widget.onPickAndUploadBanner == null || _isBusy) return;
    final uploadedUrl = await widget.onPickAndUploadBanner!.call();
    if (uploadedUrl != null && uploadedUrl.isNotEmpty && mounted) {
      setState(() => _bannerUrlController.text = uploadedUrl);
    }
  }

  bool get _isBusy => widget.isSaving || widget.isUploadingImage;

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate() || widget.isSaving) return;
    await widget.onSubmit(
      ProfileFormData(
        displayName: _nameController.text.trim(),
        username: _usernameController.text.trim().toLowerCase(),
        phoneNumber: _phoneController.text.trim(),
        address: _addressController.text.trim(),
        bio: _bioController.text.trim(),
        photoUrl: _photoUrlController.text.trim(),
        bannerUrl: _bannerUrlController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final photoPreview = _photoUrlController.text.trim();
    final bannerPreview = _bannerUrlController.text.trim();

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (widget.isUploadingImage) ...[
            const LinearProgressIndicator(),
            const SizedBox(height: 8),
            const Text(
              'Mengompres & mengupload gambar ke ImgBB...',
              style: TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 12),
          ],

          // Preview & Tombol Upload Foto Profil
          Row(
            children: [
              CircleAvatar(
                radius: 32,
                backgroundImage: photoPreview.isNotEmpty
                    ? NetworkImage(photoPreview)
                    : null,
                child: photoPreview.isEmpty
                    ? const Icon(Icons.person, size: 32)
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isBusy ? null : _handlePickPhoto,
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: const Text('Pilih & Upload Foto Profil'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          // Preview & Tombol Upload Banner
          if (bannerPreview.isNotEmpty) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(
                bannerPreview,
                height: 120,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
            const SizedBox(height: 10),
          ],
          OutlinedButton.icon(
            onPressed: _isBusy ? null : _handlePickBanner,
            icon: const Icon(Icons.panorama_outlined),
            label: const Text('Pilih & Upload Banner Profil'),
          ),
          const SizedBox(height: 18),
          TextFormField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Nama Lengkap',
              prefixIcon: Icon(Icons.person_outline),
              border: OutlineInputBorder(),
            ),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _usernameController,
            decoration: const InputDecoration(
              labelText: 'Username',
              prefixIcon: Icon(Icons.alternate_email),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Nomor Telepon / WhatsApp',
              prefixIcon: Icon(Icons.phone_outlined),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _addressController,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Alamat',
              prefixIcon: Icon(Icons.location_on_outlined),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _bioController,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Bio',
              prefixIcon: Icon(Icons.info_outline),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: widget.isSaving ? null : _handleSave,
              child: widget.isSaving
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    )
                  : const Text('Simpan Perubahan'),
            ),
          ),
        ],
      ),
    );
  }
}
