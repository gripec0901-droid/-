import 'dart:ui';
import 'package:flutter/material.dart';

// ===================== 全局 Liquid glass 样式类（统一参数） =====================
class LiquidGlassStyle {
  // 主页样式
  static BoxDecoration homeGlassDecoration({bool isPressed = false}) {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(24),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: const [
          Color(0x80FFFFFF),
          Color(0x40FFFFFF),
          Color(0x20FFFFFF),
        ],
      ),
      border: Border.all(
        color: const Color(0xFFFFFFFF).withOpacity(0.4),
        width: 1,
      ),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF000000).withOpacity(0.1),
          blurRadius: 20,
          offset: const Offset(0, 10),
        ),
        BoxShadow(
          color: const Color(0xFFFFFFFF).withOpacity(0.2),
          blurRadius: 10,
          offset: const Offset(0, -5),
        ),
      ],
    );
  }

  // 记心情页面样式
  static BoxDecoration checkinGlassDecoration({bool isFocused = false}) {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(20),
      gradient: RadialGradient(
        center: Alignment.center,
        radius: 1.5,
        colors: const [
          Color(0x80FFFFFF),
          Color(0x40FFFFFF),
          Color(0x20FFFFFF),
        ],
      ),
      border: Border.all(
        color: isFocused
            ? const Color(0xFFFFD700).withOpacity(0.6)
            : const Color(0xFFFFFFFF).withOpacity(0.5),
        width: 1.5,
      ),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF000000).withOpacity(0.15),
          blurRadius: 15,
          offset: const Offset(0, 8),
        ),
        BoxShadow(
          color: const Color(0xFFFFFFFF).withOpacity(0.3),
          blurRadius: 8,
          offset: const Offset(0, -3),
        ),
      ],
    );
  }

  // 聊一聊页面样式
  static BoxDecoration comfortGlassDecoration({bool isPressed = false}) {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(16),
      gradient: LinearGradient(
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
        colors: const [
          Color(0x80FFFFFF),
          Color(0x40FFFFFF),
          Color(0x20FFFFFF),
        ],
      ),
      border: Border.all(
        color: const Color(0xFFFFFFFF).withOpacity(0.5),
        width: 1.5,
      ),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF000000).withOpacity(0.12),
          blurRadius: 18,
          offset: const Offset(0, 9),
        ),
        BoxShadow(
          color: const Color(0xFFFFFFFF).withOpacity(0.25),
          blurRadius: 9,
          offset: const Offset(0, -4),
        ),
      ],
    );
  }

  // 通用 Liquid glass 模糊组件
  static Widget glassBlur({
    required Widget child,
    required double blur,
    required double opacity,
    BorderRadius? borderRadius,
  }) {
    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Opacity(
          opacity: opacity,
          child: child,
        ),
      ),
    );
  }
}