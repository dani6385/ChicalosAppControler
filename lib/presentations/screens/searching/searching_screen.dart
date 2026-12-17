// matrixsphere/apps/shop_sphere/lib/peresentation/screens/Wishlist/shop_Wishlist_screen.dart
import 'package:flutter/material.dart';
import 'widgets/searching_appbar.dart';
import 'widgets/searching_body.dart';
import 'widgets/searching_main_drawer.dart';
import 'widgets/searching_end_drawer.dart';

class SearchingScreen extends StatefulWidget {
  const SearchingScreen({super.key, required String initialQuery});

  @override
  State<SearchingScreen> createState() => _SearchingScreenState();
}

class _SearchingScreenState extends State<SearchingScreen> {
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: SearchingAppBar(),
      drawerEnableOpenDragGesture: false,
      endDrawerEnableOpenDragGesture: false,
      drawer: SearchingMainDrawer(),
      endDrawer: SearchingEndDrawer(),
      body: SearchingBody(),
    );
  }
}