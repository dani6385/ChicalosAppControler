// matrixsphere/apps/shop_sphere/lib/peresentation/screens/home/shop_end_drawer.dart
import 'package:flutter/material.dart';

class ShopEndDrawer extends StatelessWidget {
  const ShopEndDrawer({super.key});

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