// matrixsphere/apps/shop_sphere/lib/peresentation/screens/Cart/Wishlist_Cart_screen.dart
import 'package:flutter/material.dart';
import 'widgets/wishlist_appbar.dart';
import 'widgets/wishlist_body.dart';
import 'widgets/wishlist_main_drawer.dart';
import 'widgets/wishlist_end_drawer.dart';

class WishlistScreen extends StatefulWidget {
  const WishlistScreen({super.key});

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: WishlistAppBar(),
      drawerEnableOpenDragGesture: false,
      endDrawerEnableOpenDragGesture: false,
      drawer: WishlistMainDrawer(),
      endDrawer: WishlistEndDrawer(),
      body: WishlistBody(),
    );
  }
}