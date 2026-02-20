# 这个脚本用于正确地重新生成损坏的 Flutter 文件

Write-Host "正在重新生成 color_extensions.dart..."
$colorContent = @"
import 'package:flutter/material.dart';

extension ColorExtension on Color {
  Color darken(double amount) {
    assert(amount >= 0 && amount <= 1);
    final hsl = HSLColor.fromColor(this);
    final hslDark = hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0));
    return hslDark.toColor();
  }

  Color lighten(double amount) {
    assert(amount >= 0 && amount <= 1);
    final hsl = HSLColor.fromColor(this);
    final hslLight = hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0));
    return hslLight.toColor();
  }
}
"@
$utf8NoBom = New-Object System.Text.UTF8Encoding $false
[System.IO.File]::WriteAllText('f:\Work\2026\songkouqi\songkouqi\new_songkouqi\songkouqi\lib\utils\color_extensions.dart', $colorContent, $utf8NoBom)
Write-Host "color_extensions.dart 已生成"

Write-Host "文件生成完成！现在请运行 flutter build 来测试。"
