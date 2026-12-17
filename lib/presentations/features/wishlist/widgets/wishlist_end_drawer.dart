// matrixsphere/apps/shop_sphere/lib/peresentation/screens/home/Wishlist_end_drawer.dart
import 'package:flutter/material.dart';

class WishlistEndDrawer extends StatelessWidget {
  const WishlistEndDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: const [
          DrawerHeader(
            child: Text('End Drawer'),
          ),
        ],
      ),
    );
  }
}