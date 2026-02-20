// 正确导入
import 'package:flutter/material.dart';
import 'screens/home_screen.dart'; // 从 lib/ 下的 screens 目录导入

class SongKouQiApp extends StatelessWidget {
  const SongKouQiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '松口气',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3B82F6)),
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
        ),
      ),
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}