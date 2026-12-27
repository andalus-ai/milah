import 'package:flutter/material.dart';
import 'package:milah_design_system/milah_design_system.dart';
import 'features/map/presentation/map_screen.dart';
class MilahApp extends StatelessWidget { const MilahApp({super.key}); @override Widget build(BuildContext context)=>MaterialApp(title:'Milah Maps',debugShowCheckedModeBanner:false,theme:AppTheme.light,home:const MapScreen()); }
