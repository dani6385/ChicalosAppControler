// matrixsphere/apps/shop_sphere/lib/peresentation/screens/Cart/shop_Cart_screen.dart
import 'package:flutter/material.dart';
import 'widgets/shop_appbar.dart';
import 'widgets/shop_body.dart';
import 'widgets/shop_main_drawer.dart';
import 'widgets/shop_end_drawer.dart';

class ShopCartScreen extends StatefulWidget {
  const ShopCartScreen({super.key});

  @override
  State<ShopCartScreen> createState() => _ShopCartScreenState();
}

class _ShopCartScreenState extends State<ShopCartScreen> {
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: ShopAppBar(),
      drawerEnableOpenDragGesture: false,
      endDrawerEnableOpenDragGesture: false,
      drawer: ShopMainDrawer(),
      endDrawer: ShopEndDrawer(),
      body: ShopBody(),
    );
  }
}