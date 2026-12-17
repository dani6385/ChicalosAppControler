import 'package:flutter/material.dart';

class ProductSearchField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode? focusNode;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onImageSearch;
  final VoidCallback? onClear;
  final String hintText;

  const ProductSearchField({
    super.key,
    required this.controller,
    this.focusNode,
    this.onSubmitted,
    this.onImageSearch,
    this.onClear,
    this.hintText = 'Cari produk di Shop Sphere...',
  });

  Future<void> _defaultImageSearchSheet(BuildContext context) async {
    final selectedSource = await showModalBottomSheet<String>(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Pilih Foto dari Galeri'),
                subtitle: const Text(
                  'Jika belum ada/tidak dipilih, buka kamera',
                ),
                onTap: () => Navigator.pop(sheetContext, 'gallery'),
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: const Text('Ambil Foto (Kamera)'),
                onTap: () => Navigator.pop(sheetContext, 'camera'),
              ),
            ],
          ),
        );
      },
    );

    if (selectedSource == null) return;
    onImageSearch?.call(selectedSource);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return TextField(
      controller: controller,
      focusNode: focusNode,
      textInputAction: TextInputAction.search,
      onSubmitted: onSubmitted,
      decoration: InputDecoration(
        hintText: hintText,
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              onPressed: onClear ?? controller.clear,
              icon: const Icon(Icons.close_rounded),
              tooltip: 'Hapus teks',
            ),
            IconButton(
              onPressed: () => _defaultImageSearchSheet(context),
              icon: const Icon(Icons.image_search_rounded),
              tooltip: 'Cari produk pakai gambar',
            ),
          ],
        ),
        filled: true,
        fillColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
