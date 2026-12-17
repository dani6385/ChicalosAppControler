// matrixsphere/apps/shop_sphere/lib/peresentation/screens/home/searching_body.dart
import 'package:flutter/material.dart';

import 'product_search_field.dart';

class SearchingBody extends StatefulWidget {
  final String? initialQuery;

  const SearchingBody({super.key, this.initialQuery});

  @override
  State<SearchingBody> createState() => _SearchingBodyState();
}

class _SearchingBodyState extends State<SearchingBody> {
  late final TextEditingController _searchController;
  final FocusNode _searchFocusNode = FocusNode();

  bool _isSortPanelOpen = false;
  bool _isSearchFocused = false;
  int _selectedSortIndex = 1; // 1: Paling sesuai
  int _selectedCategoryIndex = 0;

  static const List<String> _categories = [
    'Semua',
    'Elektronik',
    'Fashion',
    'Rumah Tangga',
    'Aksesoris',
    'Perlengkapan',
  ];

  static const List<String> _sortOptions = [
    'Terdekat dari lokasi',
    'Paling sesuai',
    'Harga terendah',
    'Harga tertinggi',
    'Terbaru',
    'Ulasan',
    'Terlaris',
  ];

  final List<String> _recentSearches = [
    'Sepatu Lari',
    'Earphone Wireless',
    'Lampu LED',
    'Botol Minum',
  ];

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.initialQuery ?? '');
    _searchFocusNode.addListener(_handleSearchFocusChange);
  }

  void _handleSearchFocusChange() {
    if (!mounted) return;
    setState(() => _isSearchFocused = _searchFocusNode.hasFocus);
  }

  @override
  void dispose() {
    _searchFocusNode.removeListener(_handleSearchFocusChange);
    _searchFocusNode.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _toggleSortPanelOpen() {
    setState(() => _isSortPanelOpen = !_isSortPanelOpen);
  }

  void _showImageSearchOptions(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Pilih Foto dari Galeri'),
                onTap: () => Navigator.pop(sheetContext),
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: const Text('Ambil Gambar Produk'),
                onTap: () => Navigator.pop(sheetContext),
              ),
            ],
          ),
        );
      },
    );
  }

  void _submitSearch(String rawQuery) {
    final query = rawQuery.trim();
    if (query.isEmpty) return;
    setState(() {
      _recentSearches.remove(query);
      _recentSearches.insert(0, query);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          // Kolom pencarian + tombol arah buka/tutup sortir
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            sliver: SliverToBoxAdapter(
              child: Row(
                children: [
                  Expanded(
                    child: ProductSearchField(
                      controller: _searchController,
                      focusNode: _searchFocusNode,
                      onSubmitted: _submitSearch,
                      onImageSearch: (source) => _showImageSearchOptions(context),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    height: 48,
                    width: 48,
                    child: IconButton.outlined(
                      onPressed: _toggleSortPanelOpen,
                      style: IconButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      tooltip: _isSortPanelOpen
                          ? 'Turunkan (Tutup Sortir)'
                          : 'Naikkan (Buka Sortir)',
                      icon: Icon(
                        _isSortPanelOpen
                            ? Icons.keyboard_arrow_down_rounded
                            : Icons.keyboard_arrow_up_rounded,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Pencarian terakhir (muncul saat kursor aktif di kolom pencarian)
          SliverToBoxAdapter(
            child: AnimatedSize(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeInOutCubic,
              alignment: Alignment.topCenter,
              child: (_isSearchFocused && _recentSearches.isNotEmpty)
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Pencarian Terakhir',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              TextButton(
                                onPressed: () =>
                                    setState(() => _recentSearches.clear()),
                                child: const Text('Hapus'),
                              ),
                            ],
                          ),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: _recentSearches
                                .map(
                                  (term) => InputChip(
                                    label: Text(term),
                                    onPressed: () {
                                      _searchController.text = term;
                                      _searchController.selection =
                                          TextSelection.fromPosition(
                                            TextPosition(offset: term.length),
                                          );
                                      _submitSearch(term);
                                    },
                                    onDeleted: () => setState(
                                      () => _recentSearches.remove(term),
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        ],
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ),

          // Kategori cepat
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
            sliver: SliverToBoxAdapter(
              child: Text(
                'Kategori Populer',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 42,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  return ChoiceChip(
                    label: Text(_categories[index]),
                    selected: _selectedCategoryIndex == index,
                    onSelected: (_) {
                      setState(() => _selectedCategoryIndex = index);
                    },
                  );
                },
              ),
            ),
          ),

          // Header hasil produk + tombol buka/tutup sortir
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 6),
            sliver: SliverToBoxAdapter(
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Rekomendasi & Hasil Produk',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _toggleSortPanelOpen,
                    icon: Icon(
                      _isSortPanelOpen
                          ? Icons.keyboard_arrow_down_rounded
                          : Icons.keyboard_arrow_up_rounded,
                      size: 18,
                    ),
                    label: Text(
                      _isSortPanelOpen ? 'Tutup Sortir' : 'Buka Sortir',
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Animasi buka/tutup bar sortir
          SliverToBoxAdapter(
            child: AnimatedSize(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeInOutCubic,
              alignment: Alignment.topCenter,
              child: _isSortPanelOpen
                  ? SizedBox(
                      height: 42,
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        scrollDirection: Axis.horizontal,
                        itemCount: _sortOptions.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final label = _sortOptions[index];
                          return ChoiceChip(
                            label: Text(label),
                            selected: _selectedSortIndex == index,
                            onSelected: (_) {
                              setState(() => _selectedSortIndex = index);
                            },
                          );
                        },
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 12)),

          // Grid produk selalu tampil
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            sliver: SliverToBoxAdapter(
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.72,
                ),
                itemCount: 6,
                itemBuilder: (context, index) {
                  return Card(
                    clipBehavior: Clip.antiAlias,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: colorScheme.outlineVariant),
                    ),
                    child: InkWell(
                      onTap: () {},
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Container(
                              width: double.infinity,
                              color: colorScheme.surfaceContainerHighest
                                  .withValues(alpha: 0.5),
                              child: Icon(
                                Icons.image_outlined,
                                size: 42,
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Nama Produk ${index + 1}',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Rp 125.000',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    color: colorScheme.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.storefront_outlined,
                                      size: 14,
                                      color: theme.textTheme.bodySmall?.color,
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        'Nama Toko',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.bodySmall,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
