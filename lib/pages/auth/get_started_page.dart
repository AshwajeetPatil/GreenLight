import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:greenlight/pages/auth/language_select_page.dart';

import '../../core/localization/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/brand_logo.dart';
import '../../widgets/double_back_exit_wrapper.dart';

class GetStartedPage extends StatelessWidget {
  const GetStartedPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return DoubleBackExitWrapper(
      child: Scaffold(
        body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28.0, vertical: 20.0),
          child: Column(
            children: [
              const SizedBox(height: 40),
              const BrandLogo(isInitialsOnly: false, fontSize: 44),
              const Spacer(),
              _featureRow(
                icon: Icons.search_rounded,
                text: AppStrings.tr('intro_crop_info'),
                isDark: isDark,
              ),
              const SizedBox(height: 24),
              _featureRow(
                icon: Icons.chat_bubble_outline_rounded,
                text: AppStrings.tr('intro_expert_advice'),
                isDark: isDark,
              ),
              const SizedBox(height: 24),
              _featureRow(
                icon: Icons.access_time_rounded,
                text: AppStrings.tr('intro_crop_tracking'),
                isDark: isDark,
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryGreen,
                    foregroundColor: Colors.white,
                    shape: const StadiumBorder(),
                    elevation: 0,
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const LanguageSelectPage(),
                      ),
                    );
                  },
                  child: Text(
                    AppStrings.tr('get_started'),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    ),
    );
  }

  Widget _featureRow({
    required IconData icon,
    required String text,
    required bool isDark,
  }) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.primaryGreen, size: 24),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 15,
              fontWeight: FontWeight.w400,
              color: isDark ? AppTheme.darkSubtext : AppTheme.lightSubtext,
            ),
          ),
        ),
      ],
    );
  }
}
