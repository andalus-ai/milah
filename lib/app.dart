import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'features/map/presentation/map_screen.dart';

class MilahApp extends StatelessWidget {
  const MilahApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Milah Maps',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const MapScreen(),
    );
  }
}