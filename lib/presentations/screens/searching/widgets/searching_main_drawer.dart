// matrixsphere/apps/shop_sphere/lib/peresentation/screens/home/searching_main_drawer.dart
import 'package:flutter/material.dart';

class SearchingMainDrawer extends StatelessWidget {
  const SearchingMainDrawer({super.key});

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