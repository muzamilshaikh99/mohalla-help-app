import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Keeps the experience phone-shaped on desktop/web.
class MobileShell extends StatelessWidget {
  final Widget child;

  const MobileShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 520;
        if (!isWide) return child;

        return ColoredBox(
          color: AppColors.forestDeep,
          child: Center(
            child: Container(
              width: 390,
              height: constraints.maxHeight.clamp(640, 844),
              margin: const EdgeInsets.symmetric(vertical: 24),
              decoration: BoxDecoration(
                color: AppColors.parchment,
                borderRadius: BorderRadius.circular(36),
                border: Border.all(color: Colors.white24, width: 8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.35),
                    blurRadius: 40,
                    offset: const Offset(0, 18),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  size: Size(390, constraints.maxHeight.clamp(640, 844)),
                ),
                child: child,
              ),
            ),
          ),
        );
      },
    );
  }
}
