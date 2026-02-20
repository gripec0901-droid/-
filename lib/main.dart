import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
// app.dart 和 main.dart 都在 lib/ 目录下，直接写文件名即可
import 'app.dart';

void main() {
  // 确保Flutter绑定初始化
  WidgetsFlutterBinding.ensureInitialized();

  // 设置状态栏样式
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarBrightness: Brightness.light,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  // 启动应用
  runApp(const SongKouQiApp());
}