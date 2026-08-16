import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Shared navy canvas — same blue family as login on every screen.
class MohallaBackground extends StatelessWidget {
  final Widget child;

  const MohallaBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.primaryDeep,
                AppColors.primary,
                Color(0xFF243F5C),
              ],
            ),
          ),
        ),
        Positioned(
          top: -80,
          right: -60,
          child: _Blob(
            size: 220,
            color: AppColors.lantern.withValues(alpha: 0.18),
          ),
        ),
        Positioned(
          bottom: 80,
          left: -70,
          child: _Blob(
            size: 200,
            color: Colors.white.withValues(alpha: 0.06),
          ),
        ),
        child,
      ],
    );
  }
}

/// Light content panel on top of the navy canvas.
class MohallaPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const MohallaPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.parchment,
        borderRadius: BorderRadius.circular(24),
      ),
      child: child,
    );
  }
}

/// Header on navy + parchment sheet pinned to the bottom (no empty gap).
class MohallaSheetLayout extends StatelessWidget {
  final Widget header;
  final Widget body;
  final EdgeInsetsGeometry headerPadding;
  final EdgeInsetsGeometry bodyPadding;

  const MohallaSheetLayout({
    super.key,
    required this.header,
    required this.body,
    this.headerPadding = const EdgeInsets.fromLTRB(24, 12, 24, 0),
    this.bodyPadding = const EdgeInsets.fromLTRB(20, 24, 20, 28),
  });

  @override
  Widget build(BuildContext context) {
    final padding = bodyPadding.resolve(TextDirection.ltr);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(padding: headerPadding, child: header),
        const SizedBox(height: 20),
        Expanded(
          child: Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: AppColors.parchment,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    padding: bodyPadding,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight - padding.vertical,
                      ),
                      child: IntrinsicHeight(child: body),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Blob extends StatelessWidget {
  final double size;
  final Color color;

  const _Blob({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool light;

  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.light = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTypography.sectionTitle(
            color: light ? Colors.white : AppColors.ink,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(
            subtitle!,
            style: GoogleFonts.manrope(
              fontSize: 14,
              color: light ? Colors.white.withValues(alpha: 0.75) : AppColors.muted,
            ),
          ),
        ],
      ],
    );
  }
}
