import 'package:flutter/material.dart';

import 'navigations/app_router.dart';

void main() {
  runApp(const ChicalosControler());
}

class ChicalosControler extends StatelessWidget {
  const ChicalosControler({super.key});

  @override
  Widget build(BuildContext context) {
    // Menggunakan MaterialApp.router agar navigasi dikendalikan sepenuhnya oleh go_router
    return MaterialApp.router(
      title: 'ChicalosControler',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      themeMode: ThemeMode.system,
      routerConfig: appRouter,
    );
  }
}
