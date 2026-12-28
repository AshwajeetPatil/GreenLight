import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/theme/app_theme.dart';
import '../core/localization/app_strings.dart';

class BrandLogo extends StatelessWidget {
  final bool isInitialsOnly; // true for 'GL', false for 'GreenLight'
  final double fontSize;
  final bool showSubtitle;

  const BrandLogo({
    super.key,
    this.isInitialsOnly = false,
    this.fontSize = 38,
    this.showSubtitle = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (isInitialsOnly) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'G',
            style: GoogleFonts.leagueSpartan(
              fontSize: fontSize,
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryGreen,
            ),
          ),
          Text(
            'L',
            style: GoogleFonts.leagueSpartan(
              fontSize: fontSize,
              fontWeight: FontWeight.bold,
              color: AppTheme.accentBlue,
            ),
          ),
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Green',
              style: GoogleFonts.leagueSpartan(
                fontSize: fontSize,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryGreen,
              ),
            ),
            Text(
              'Light',
              style: GoogleFonts.leagueSpartan(
                fontSize: fontSize,
                fontWeight: FontWeight.bold,
                color: AppTheme.accentBlue,
              ),
            ),
          ],
        ),
        if (showSubtitle) ...[
          const SizedBox(height: 2),
          Text(
            AppStrings.tr('brand_subtitle'),
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: isDark ? AppTheme.darkSubtext : AppTheme.lightSubtext,
            ),
          ),
        ],
      ],
    );
  }
}
