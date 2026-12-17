// matrixsphere/apps/shop_sphere/lib/peresentation/screens/Explore/shop_Explore_screen.dart
import 'package:flutter/material.dart';
import 'widgets/shop_appbar.dart';
import 'widgets/shop_body.dart';
import 'widgets/shop_main_drawer.dart';
import 'widgets/shop_end_drawer.dart';

class ShopExploreScreen extends StatefulWidget {
  const ShopExploreScreen({super.key});

  @override
  State<ShopExploreScreen> createState() => _ShopExploreScreenState();
}

class _ShopExploreScreenState extends State<ShopExploreScreen> {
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