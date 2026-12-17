// matrixsphere/apps/shop_sphere/lib/peresentation/screens/home/Wishlist_main_drawer.dart
import 'package:flutter/material.dart';

class WishlistMainDrawer extends StatelessWidget {
  const WishlistMainDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: const [
          DrawerHeader(
            child: Text('Main Menu'),
          ),
        ],
      ),
    );
  }
}