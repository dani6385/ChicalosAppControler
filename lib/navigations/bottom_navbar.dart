import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:shared_ui/shared_ui.dart';

/// Custom Bottom Navigation Bar for the main application shell.
///
/// Menyediakan item navigasi utama dengan pemisahan warna yang jelas
/// antara tab yang sedang aktif (selected) dan tidak aktif (unselected).
class BottomNavbar extends StatelessWidget {
  final StatefulNavigationShell navigationShell;
  final int currentIndex;
  final Function(int) onTap;

  const BottomNavbar({
    super.key,
    required this.navigationShell,
    required this.currentIndex,
    required this.onTap,
  });

  Color? get selectedIconColor => null;

  @override
  Widget build(BuildContext context) {
    
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    // 1. Konfigurasi warna tab yang TIDAK TERPILIH (unselected)
    final Color unselectedColor = colorScheme.onSurfaceVariant;
    // 2. Konfigurasi warna tab yang TERPILIH (selected)
    // Menggunakan kBrandPrimary dari shared_ui agar selaras dengan tema aplikasi
    final Color selectedColor = kBrandPrimary;
    // 3. Warna latar belakang khusus untuk tab yang sedang aktif (selected)
    final Color selectedBackgroundColor = kBrandPrimary.withValues(alpha: 0.14);
    // Daftar tab harus sesuai urutan StatefulShellBranch pada app_branches.dart
    final List<GButton> tabs = [
      GButton(
        icon: Icons.home,
        text: 'Home',
        iconColor: unselectedColor,
        iconActiveColor: selectedColor,
        backgroundColor: selectedBackgroundColor,
      ),
      GButton(
        icon: Icons.explore,
        text: 'Explore',
        iconColor: unselectedColor,
        iconActiveColor: selectedColor,
        backgroundColor: selectedBackgroundColor,
      ),
      GButton(
        icon: Icons.list,
        text: 'Wishlist',
        iconColor: unselectedColor,
        iconActiveColor: selectedColor,
        backgroundColor: selectedBackgroundColor,
      ),
      GButton(
        icon: Icons.card_travel,
        text: 'Cart',
        iconColor: unselectedColor,
        iconActiveColor: selectedColor,
        backgroundColor: selectedBackgroundColor,
      ),
      GButton(
        icon: Icons.border_outer_rounded,
        text: 'Order',
        iconColor: unselectedColor,
        iconActiveColor: selectedColor,
        backgroundColor: selectedBackgroundColor,
      ),
    ];

    return CustomBottomNavBar(
      currentIndex: currentIndex,
      selectedIndex: currentIndex,
      onTap: onTap,
      tabs: tabs,
      items: const [],
      selectedIconColor: selectedIconColor,
      unselectedIconColor: selectedIconColor,
    );
  }
}