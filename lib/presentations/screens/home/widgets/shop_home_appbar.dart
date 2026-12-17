// matrixsphere/apps/shop_sphere/lib/peresentation/screens/home/widgets/Home_appbar.dart
import 'package:flutter/material.dart';
import 'package:matrix_sphere/navigations/app_navigation.dart';

class ShopAppBar extends StatelessWidget implements PreferredSizeWidget {
  const ShopAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: const Text('Home'),
      leading: Builder(
        builder: (context) => IconButton(
          icon: const Icon(Icons.home_rounded),
          onPressed: () {
            Scaffold.of(context).openDrawer();
          },
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.chat_bubble_outline_rounded),
          tooltip: 'Chat',
          onPressed: () {
            AppNavigation.pushToChatScreen(context);
          },
        ),
        Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.shopping_cart_outlined),
            onPressed: () {
              AppNavigation.pushToChatScreen(context);
            },
          ),
        ),
        Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu_open_rounded),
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
