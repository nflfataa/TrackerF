import 'package:flutter/material.dart';

/// Helper transisi ringan sesuai design.md §9 (Motion).
/// Menghormati MediaQuery.disableAnimationsOf(context) agar aksesibilitas terjaga.
class AppMotion {
  AppMotion._();

  static Duration duration(BuildContext context, int milliseconds) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return Duration.zero;
    }
    return Duration(milliseconds: milliseconds);
  }

  /// Transisi layar masuk/keluar: fade + geser vertikal halus 12 px (320 ms / 260 ms)
  static Route<T> pageRoute<T>(Widget page) {
    return PageRouteBuilder<T>(
      transitionDuration: const Duration(milliseconds: 320),
      reverseTransitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        if (MediaQuery.disableAnimationsOf(context)) return child;
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeIn,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.03),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  /// Transisi konten AnimatedSwitcher: fade + geser vertikal halus
  static Widget switcherTransition(Widget child, Animation<double> animation) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.02),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}
