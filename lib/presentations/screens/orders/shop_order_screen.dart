// matrixsphere/apps/shop_sphere/lib/peresentation/screens/order/shop_order_screen.dart
import 'package:flutter/material.dart';
import 'widgets/shop_appbar.dart';
import 'widgets/shop_body.dart';
import 'widgets/shop_main_drawer.dart';
import 'widgets/shop_end_drawer.dart';

class ShopOrderScreen extends StatefulWidget {
  const ShopOrderScreen({super.key});

  @override
  State<ShopOrderScreen> createState() => _ShopOrderScreenState();
}

class _ShopOrderScreenState extends State<ShopOrderScreen> {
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