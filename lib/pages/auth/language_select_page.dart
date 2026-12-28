import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../core/localization/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../data/local_db_service.dart';
import 'login_screen.dart';

class LanguageSelectPage extends StatefulWidget {
  const LanguageSelectPage({super.key});

  @override
  State<LanguageSelectPage> createState() => _LanguageSelectPageState();
}

class _LanguageSelectPageState extends State<LanguageSelectPage> {
  String _selectedLang = 'English';

  void _confirmAndContinue() async {
    appLanguageNotifier.value = _selectedLang;
    final userBox = Hive.box(LocalDbService.userBoxName);
    await userBox.put('language', _selectedLang);
    await userBox.put('has_selected_language', true);

    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final languages = [
      {
        'code': 'English',
        'title': 'English',
        'sub': AppStrings.trFor('language_default', _selectedLang),
      },
      {
        'code': 'हिंदी',
        'title': 'हिंदी',
        'sub': AppStrings.trFor('language_hindi', _selectedLang),
      },
      {
        'code': 'मराठी',
        'title': 'मराठी',
        'sub': AppStrings.trFor('language_marathi', _selectedLang),
      },
    ];

    final buttonLabel = AppStrings.trFor('continue', _selectedLang);

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBg : AppTheme.lightBg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              Text(
                AppStrings.trFor('language_select_title', _selectedLang),
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                  height: 1.15,
                  color: isDark ? AppTheme.darkText : AppTheme.lightText,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                AppStrings.trFor('language_select_sub', _selectedLang),
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13.5,
                  color: isDark ? AppTheme.darkSubtext : Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 16),
              Divider(
                color: isDark ? Colors.white12 : Colors.grey.shade300,
                thickness: 1,
              ),
              const SizedBox(height: 16),

              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: 1.1,
                  children: languages.map((lang) {
                    final isSelected = _selectedLang == lang['code'];
                    return _languageCard(
                      title: lang['title']!,
                      sub: lang['sub']!,
                      isSelected: isSelected,
                      onTap: () =>
                          setState(() => _selectedLang = lang['code']!),
                      isDark: isDark,
                    );
                  }).toList(),
                ),
              ),

              // Bottom Continue Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryGreen,
                    foregroundColor: Colors.white,
                    shape: const StadiumBorder(),
                    elevation: 0,
                  ),
                  onPressed: _confirmAndContinue,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        buttonLabel,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.arrow_forward_rounded, size: 20),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }

  Widget _languageCard({
    required String title,
    required String sub,
    required bool isSelected,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark ? const Color(0xFF132B20) : const Color(0xFFF0FDF4))
              : (isDark ? AppTheme.darkCard : Colors.white),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? AppTheme.primaryGreen
                : (isDark ? Colors.white10 : Colors.grey.shade200),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.04),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: isSelected
                          ? AppTheme.primaryGreen
                          : (isDark ? AppTheme.darkText : AppTheme.lightText),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    sub,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isSelected
                          ? AppTheme.primaryGreen
                          : (isDark
                                ? AppTheme.darkSubtext
                                : Colors.grey.shade600),
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Positioned(
                top: 10,
                right: 10,
                child: Icon(
                  Icons.check_circle,
                  color: AppTheme.primaryGreen,
                  size: 22,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
