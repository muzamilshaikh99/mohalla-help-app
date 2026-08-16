import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_colors.dart';

class BrandMark extends StatelessWidget {
  final bool compact;
  final bool light;

  const BrandMark({super.key, this.compact = false, this.light = false});

  @override
  Widget build(BuildContext context) {
    final titleColor = light ? Colors.white : AppColors.ink;
    final subColor = light
        ? Colors.white.withValues(alpha: 0.78)
        : AppColors.muted;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: compact ? 36 : 48,
              height: compact ? 36 : 48,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.lantern, AppColors.lanternSoft],
                ),
                borderRadius: BorderRadius.circular(compact ? 10 : 14),
              ),
              child: Icon(
                Icons.diversity_3_rounded,
                color: AppColors.forestDeep,
                size: compact ? 20 : 26,
              ),
            ),
            SizedBox(width: compact ? 10 : 12),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: 'Mohalla',
                    style: GoogleFonts.fraunces(
                      fontSize: compact ? 22 : 30,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                      color: titleColor,
                      height: 1,
                    ),
                  ),
                  TextSpan(
                    text: ' Help',
                    style: GoogleFonts.fraunces(
                      fontSize: compact ? 22 : 30,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.5,
                      color: light ? AppColors.lanternSoft : AppColors.sage,
                      height: 1,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (!compact) ...[
          const SizedBox(height: 10),
          Text(
            'Your street. Your people. Real help.',
            style: GoogleFonts.manrope(
              fontSize: 14,
              color: subColor,
              height: 1.35,
            ),
          ),
        ],
      ],
    );
  }
}
