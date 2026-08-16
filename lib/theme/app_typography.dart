import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Strong display type for page titles — bold, tight, product-grade.
class AppTypography {
  static TextStyle pageTitle({Color color = AppColors.ink}) {
    return GoogleFonts.fraunces(
      fontSize: 34,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.8,
      height: 1.02,
      color: color,
    );
  }

  static TextStyle sectionTitle({Color color = AppColors.ink}) {
    return GoogleFonts.fraunces(
      fontSize: 24,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.4,
      height: 1.1,
      color: color,
    );
  }

  static TextStyle cardTitle({Color color = AppColors.ink}) {
    return GoogleFonts.fraunces(
      fontSize: 20,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.3,
      height: 1.15,
      color: color,
    );
  }
}
