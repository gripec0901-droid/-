import 'package:flutter/material.dart';

class PageRouter {
  static Route<T> fadeIn<T>(Widget page) {
    return PageRouteBuilder<T>(
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: animation,
          child: child,
        );
      },
    );
  }

  static void navigate(BuildContext context, Widget page) {
    Navigator.push(context, fadeIn(page));
  }

  static void navigateReplacement(BuildContext context, Widget page) {
    Navigator.pushReplacement(context, fadeIn(page));
  }

  static void popUntilFirst(BuildContext context) {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }
}
