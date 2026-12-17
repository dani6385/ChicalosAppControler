// matrixsphere/apps/shop_sphere/lib/peresentation/screens/home/widgets/searching_appbar.dart
import 'package:flutter/material.dart';

class SearchingAppBar extends StatelessWidget implements PreferredSizeWidget {
  const SearchingAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: const Text('Searching'),
      actions: [
        Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.shopping_cart_outlined),
            onPressed: () {
              Scaffold.of(context).openEndDrawer();
            },
          ),
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
