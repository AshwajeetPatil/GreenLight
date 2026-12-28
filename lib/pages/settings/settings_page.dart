import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../core/localization/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../data/local_db_service.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/back_to_home_wrapper.dart';
import '../../widgets/brand_logo.dart';
import '../../main.dart';
import '../auth/login_screen.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  void _setLanguage(String lang) async {
    appLanguageNotifier.value = lang;
    final userBox = Hive.box(LocalDbService.userBoxName);
    await userBox.put('language', lang);
    setState(() {});
  }

  void _setRole(String roleKey) async {
    if (roleKey == 'Expert' && appRoleNotifier.value != 'Expert') {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: isDark ? AppTheme.darkCard : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              const Icon(
                Icons.verified_user_outlined,
                color: AppTheme.primaryGreen,
                size: 22,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  AppStrings.tr('expert_demo_dialog_title'),
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppTheme.darkText : AppTheme.lightText,
                  ),
                ),
              ),
            ],
          ),
          content: Text(
            AppStrings.tr('expert_demo_dialog_body'),
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13.5,
              height: 1.45,
              color: isDark ? AppTheme.darkSubtext : Colors.grey.shade700,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(
                AppStrings.tr('cancel'),
                style: GoogleFonts.plusJakartaSans(color: Colors.grey),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryGreen,
                foregroundColor: Colors.white,
                shape: const StadiumBorder(),
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(
                AppStrings.tr('enter_expert_mode'),
                style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    }

    appRoleNotifier.value = roleKey;
    final userBox = Hive.box(LocalDbService.userBoxName);
    await userBox.put('role', roleKey);
    if (mounted) setState(() {});
  }

  Future<void> _showLogoutDialog(bool isDark) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? AppTheme.darkCard : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          AppStrings.tr('logout_btn'),
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.bold,
            color: isDark ? AppTheme.darkText : AppTheme.lightText,
          ),
        ),
        content: Text(
          AppStrings.tr('logout_confirm_msg'),
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13.5,
            height: 1.45,
            color: isDark ? AppTheme.darkSubtext : Colors.grey.shade700,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              AppStrings.tr('cancel'),
              style: GoogleFonts.plusJakartaSans(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryGreen,
              foregroundColor: Colors.white,
              shape: const StadiumBorder(),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              AppStrings.tr('logout_btn'),
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final userBox = Hive.box(LocalDbService.userBoxName);
    await userBox.put('is_logged_in', false);
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  Future<void> _showResetDemoDialog(bool isDark) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? AppTheme.darkCard : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          AppStrings.tr('reset_demo_btn'),
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.bold,
            color: isDark ? AppTheme.darkText : AppTheme.lightText,
          ),
        ),
        content: Text(
          AppStrings.tr('reset_demo_confirm_msg'),
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13.5,
            height: 1.45,
            color: isDark ? AppTheme.darkSubtext : Colors.grey.shade700,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              AppStrings.tr('cancel'),
              style: GoogleFonts.plusJakartaSans(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              shape: const StadiumBorder(),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              AppStrings.tr('reset_demo_btn'),
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await LocalDbService.resetAllDemoData();
    appLanguageNotifier.value = 'English';
    appRoleNotifier.value = 'Farmer';
    appThemeNotifier.value = ThemeMode.system;
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppStrings.tr('demo_reset_done')),
        backgroundColor: AppTheme.primaryGreen,
      ),
    );
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  void _showThemeSelectionDialog(BuildContext context, bool isDark) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? AppTheme.darkCard : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          AppStrings.tr('theme'),
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.bold,
            color: isDark ? AppTheme.darkText : AppTheme.lightText,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _themeRadioTile(
              ThemeMode.system,
              AppStrings.tr('theme_system'),
              isDark,
              ctx,
            ),
            const Divider(height: 1),
            _themeRadioTile(
              ThemeMode.light,
              AppStrings.tr('theme_light'),
              isDark,
              ctx,
            ),
            const Divider(height: 1),
            _themeRadioTile(
              ThemeMode.dark,
              AppStrings.tr('theme_dark'),
              isDark,
              ctx,
            ),
          ],
        ),
      ),
    );
  }

  Widget _themeRadioTile(
    ThemeMode mode,
    String title,
    bool isDark,
    BuildContext dialogCtx,
  ) {
    final bool isSelected = appThemeNotifier.value == mode;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      title: Text(
        title,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 15,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          color: isSelected
              ? AppTheme.primaryGreen
              : (isDark ? AppTheme.darkText : AppTheme.lightText),
        ),
      ),
      trailing: isSelected
          ? const Icon(
              Icons.check_circle_rounded,
              color: AppTheme.primaryGreen,
              size: 22,
            )
          : null,
      onTap: () async {
        appThemeNotifier.value = mode;
        final userBox = Hive.box(LocalDbService.userBoxName);
        final modeStr = switch (mode) {
          ThemeMode.light => 'light',
          ThemeMode.dark => 'dark',
          ThemeMode.system => 'system',
        };
        await userBox.put('theme_mode', modeStr);
        if (dialogCtx.mounted) Navigator.pop(dialogCtx);
        if (mounted) setState(() {});
      },
    );
  }

  void _showInfoDialog(String title, String content, bool isDark) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? AppTheme.darkCard : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          title,
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.bold,
            color: isDark ? AppTheme.darkText : AppTheme.lightText,
          ),
        ),
        content: SingleChildScrollView(
          child: Text(
            AppStrings.num(content),
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13.5,
              height: 1.45,
              color: isDark ? AppTheme.darkSubtext : Colors.grey.shade700,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              AppStrings.tr('close'),
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryGreen,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getThemeLabel() {
    switch (appThemeNotifier.value) {
      case ThemeMode.system:
        return AppStrings.tr('theme_system');
      case ThemeMode.dark:
        return AppStrings.tr('theme_dark');
      case ThemeMode.light:
        return AppStrings.tr('theme_light');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ValueListenableBuilder<String>(
      valueListenable: appLanguageNotifier,
      builder: (context, currentLang, _) {
        return ValueListenableBuilder<String>(
          valueListenable: appRoleNotifier,
          builder: (context, currentRole, _) {
            return BackToHomeWrapper(
              scaffoldKey: _scaffoldKey,
              child: Scaffold(
                key: _scaffoldKey,
                backgroundColor: isDark
                    ? AppTheme.darkBg
                    : const Color(0xFFF8F9FA),
              appBar: AppBar(
                backgroundColor: const Color(0xFF38B6FF),
                elevation: 0,
                iconTheme: IconThemeData(
                  color: isDark ? Colors.black : Colors.white,
                ),
                title: Text(
                  AppStrings.tr('settings'),
                  style: GoogleFonts.leagueSpartan(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.black : Colors.white,
                  ),
                ),
              ),
              drawer: const MyAppDrawer(selectedItem: 'Settings'),
              body: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18.0,
                  vertical: 20.0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. APPEARANCE SECTION
                    _sectionHeader(AppStrings.tr('appearance'), isDark),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF131B2E) : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isDark ? Colors.white10 : Colors.grey.shade200,
                        ),
                      ),
                      child: ListTile(
                        onTap: () => _showThemeSelectionDialog(context, isDark),
                        leading: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryGreen.withValues(
                              alpha: 0.15,
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.palette_outlined,
                            color: AppTheme.primaryGreen,
                            size: 20,
                          ),
                        ),
                        title: Text(
                          AppStrings.tr('theme'),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? AppTheme.darkText
                                : AppTheme.lightText,
                          ),
                        ),
                        subtitle: Text(
                          _getThemeLabel(),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            color: isDark
                                ? AppTheme.darkSubtext
                                : Colors.grey.shade600,
                          ),
                        ),
                        trailing: const Icon(
                          Icons.chevron_right_rounded,
                          size: 20,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // 2. LANGUAGE & PREFERENCES SECTION
                    _sectionHeader(AppStrings.tr('lang_pref'), isDark),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF131B2E) : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isDark ? Colors.white10 : Colors.grey.shade200,
                        ),
                      ),
                      child: Column(
                        children: [
                          _languageOptionTile(
                            'English',
                            'English',
                            currentLang,
                            isDark,
                          ),
                          Divider(
                            height: 1,
                            color: isDark
                                ? Colors.white10
                                : Colors.grey.shade200,
                          ),
                          _languageOptionTile(
                            'हिंदी',
                            'हिंदी',
                            currentLang,
                            isDark,
                          ),
                          Divider(
                            height: 1,
                            color: isDark
                                ? Colors.white10
                                : Colors.grey.shade200,
                          ),
                          _languageOptionTile(
                            'मराठी',
                            'मराठी',
                            currentLang,
                            isDark,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // 3. ACCOUNT ROLE SWITCHER (1-LINE-PER-ROW LIST MATCHING LANGUAGE SELECTOR)
                    _sectionHeader(AppStrings.tr('demo_role_title'), isDark),
                    const SizedBox(height: 4),
                    Text(
                      AppStrings.tr('demo_role_sub'),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        color: isDark
                            ? AppTheme.darkSubtext
                            : Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF131B2E) : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isDark ? Colors.white10 : Colors.grey.shade200,
                        ),
                      ),
                      child: Column(
                        children: [
                          _roleOptionTile(
                            AppStrings.tr('role_farmer'),
                            'Farmer',
                            currentRole,
                            isDark,
                          ),
                          Divider(
                            height: 1,
                            color: isDark
                                ? Colors.white10
                                : Colors.grey.shade200,
                          ),
                          _roleOptionTile(
                            AppStrings.tr('role_buyer'),
                            'Buyer',
                            currentRole,
                            isDark,
                          ),
                          Divider(
                            height: 1,
                            color: isDark
                                ? Colors.white10
                                : Colors.grey.shade200,
                          ),
                          _roleOptionTile(
                            AppStrings.tr('role_learner'),
                            'Learner',
                            currentRole,
                            isDark,
                          ),
                          Divider(
                            height: 1,
                            color: isDark
                                ? Colors.white10
                                : Colors.grey.shade200,
                          ),
                          _roleOptionTile(
                            '🔒 ${AppStrings.tr('role_expert')}',
                            'Expert',
                            currentRole,
                            isDark,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // 4. SUPPORT & LEGAL SECTION
                    _sectionHeader(AppStrings.tr('support_legal'), isDark),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF131B2E) : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isDark ? Colors.white10 : Colors.grey.shade200,
                        ),
                      ),
                      child: Column(
                        children: [
                          ListTile(
                            leading: const Icon(
                              Icons.mail_outline_rounded,
                              size: 20,
                            ),
                            title: Text(
                              AppStrings.tr('contact_us'),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? AppTheme.darkText
                                    : AppTheme.lightText,
                              ),
                            ),
                            trailing: const Icon(
                              Icons.chevron_right_rounded,
                              size: 18,
                              color: Colors.grey,
                            ),
                            onTap: () => _showInfoDialog(
                              AppStrings.tr('contact_us'),
                              AppStrings.tr('contact_info'),
                              isDark,
                            ),
                          ),
                          Divider(
                            height: 1,
                            color: isDark
                                ? Colors.white10
                                : Colors.grey.shade200,
                          ),
                          ListTile(
                            leading: const Icon(
                              Icons.shield_outlined,
                              size: 20,
                            ),
                            title: Text(
                              AppStrings.tr('privacy_policy'),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? AppTheme.darkText
                                    : AppTheme.lightText,
                              ),
                            ),
                            trailing: const Icon(
                              Icons.chevron_right_rounded,
                              size: 18,
                              color: Colors.grey,
                            ),
                            onTap: () => _showInfoDialog(
                              AppStrings.tr('privacy_policy'),
                              AppStrings.tr('privacy_text'),
                              isDark,
                            ),
                          ),
                          Divider(
                            height: 1,
                            color: isDark
                                ? Colors.white10
                                : Colors.grey.shade200,
                          ),
                          ListTile(
                            leading: const Icon(
                              Icons.article_outlined,
                              size: 20,
                            ),
                            title: Text(
                              AppStrings.tr('terms_conditions'),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? AppTheme.darkText
                                    : AppTheme.lightText,
                              ),
                            ),
                            trailing: const Icon(
                              Icons.chevron_right_rounded,
                              size: 18,
                              color: Colors.grey,
                            ),
                            onTap: () => _showInfoDialog(
                              AppStrings.tr('terms_conditions'),
                              AppStrings.tr('terms_text'),
                              isDark,
                            ),
                          ),
                          Divider(
                            height: 1,
                            color: isDark
                                ? Colors.white10
                                : Colors.grey.shade200,
                          ),
                          ListTile(
                            leading: const Icon(
                              Icons.history_rounded,
                              size: 20,
                            ),
                            title: Text(
                              AppStrings.tr('version_history'),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? AppTheme.darkText
                                    : AppTheme.lightText,
                              ),
                            ),
                            trailing: const Icon(
                              Icons.chevron_right_rounded,
                              size: 18,
                              color: Colors.grey,
                            ),
                            onTap: () => _showInfoDialog(
                              AppStrings.tr('version_history'),
                              AppStrings.tr('version_history_text'),
                              isDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // 5. ABOUT GREENLIGHT SPECIFICATION CARD (BENEATH SUPPORT & LEGAL)
                    _sectionHeader(AppStrings.tr('about_gl'), isDark),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF131B2E) : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isDark ? Colors.white10 : Colors.grey.shade200,
                        ),
                      ),
                      child: Column(
                        children: [
                          _specRow(
                            AppStrings.tr('version'),
                            AppStrings.trData('1.0.0 (Prototype)'),
                            isDark,
                          ),
                          Divider(
                            height: 16,
                            color: isDark
                                ? Colors.white10
                                : Colors.grey.shade200,
                          ),
                          _specRow(
                            AppStrings.tr('storage_engine'),
                            AppStrings.trData('Hive Local NoSQL'),
                            isDark,
                          ),
                          Divider(
                            height: 16,
                            color: isDark
                                ? Colors.white10
                                : Colors.grey.shade200,
                          ),
                          _specRow(
                            AppStrings.tr('cloud_services'),
                            AppStrings.trData('Disabled (Zero Cost)'),
                            isDark,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF131B2E) : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppTheme.primaryGreen.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.info_outline_rounded,
                            color: AppTheme.primaryGreen,
                            size: 18,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppStrings.tr('demo_mode_badge_title'),
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: isDark
                                        ? AppTheme.darkText
                                        : AppTheme.lightText,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  AppStrings.tr('demo_mode_badge_body'),
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    height: 1.35,
                                    color: isDark
                                        ? AppTheme.darkSubtext
                                        : Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // 6. LOG OUT / RESET DEMO SECTION
                    _sectionHeader(AppStrings.tr('logout_reset_title'), isDark),
                    const SizedBox(height: 4),
                    Text(
                      AppStrings.tr('logout_reset_sub'),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        color: isDark
                            ? AppTheme.darkSubtext
                            : Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF131B2E) : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isDark ? Colors.white10 : Colors.grey.shade200,
                        ),
                      ),
                      child: Column(
                        children: [
                          ListTile(
                            leading: const Icon(
                              Icons.logout_rounded,
                              size: 20,
                              color: AppTheme.accentBlue,
                            ),
                            title: Text(
                              AppStrings.tr('logout_btn'),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? AppTheme.darkText
                                    : AppTheme.lightText,
                              ),
                            ),
                            trailing: const Icon(
                              Icons.chevron_right_rounded,
                              size: 18,
                              color: Colors.grey,
                            ),
                            onTap: () => _showLogoutDialog(isDark),
                          ),
                          Divider(
                            height: 1,
                            color: isDark
                                ? Colors.white10
                                : Colors.grey.shade200,
                          ),
                          ListTile(
                            leading: const Icon(
                              Icons.restart_alt_rounded,
                              size: 20,
                              color: Colors.redAccent,
                            ),
                            title: Text(
                              AppStrings.tr('reset_demo_btn'),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w600,
                                color: Colors.redAccent,
                              ),
                            ),
                            trailing: const Icon(
                              Icons.chevron_right_rounded,
                              size: 18,
                              color: Colors.grey,
                            ),
                            onTap: () => _showResetDemoDialog(isDark),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 36),

                    // BRAND FOOTER
                    Center(
                      child: Column(
                        children: [
                          const BrandLogo(
                            isInitialsOnly: false,
                            fontSize: 32,
                            showSubtitle: false,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            AppStrings.num('v1.0.0'),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              color: isDark
                                  ? AppTheme.darkSubtext
                                  : Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
            );
          },
        );
      },
    );
  }

  Widget _sectionHeader(String title, bool isDark) {
    return Text(
      title,
      style: GoogleFonts.plusJakartaSans(
        fontSize: 14,
        fontWeight: FontWeight.bold,
        color: isDark ? AppTheme.darkText : Colors.black87,
      ),
    );
  }

  Widget _languageOptionTile(
    String display,
    String langKey,
    String currentLang,
    bool isDark,
  ) {
    final bool isSelected = currentLang == langKey;

    return ListTile(
      dense: true,
      onTap: () => _setLanguage(langKey),
      title: Text(
        display,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 14.5,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          color: isSelected
              ? AppTheme.primaryGreen
              : (isDark ? AppTheme.darkText : AppTheme.lightText),
        ),
      ),
      trailing: isSelected
          ? const Icon(
              Icons.check_circle_rounded,
              color: AppTheme.primaryGreen,
              size: 20,
            )
          : null,
    );
  }

  Widget _roleOptionTile(
    String display,
    String roleKey,
    String currentRole,
    bool isDark,
  ) {
    final bool isSelected = currentRole == roleKey;

    return ListTile(
      dense: true,
      onTap: () => _setRole(roleKey),
      title: Text(
        display,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 14.5,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          color: isSelected
              ? AppTheme.primaryGreen
              : (isDark ? AppTheme.darkText : AppTheme.lightText),
        ),
      ),
      trailing: isSelected
          ? const Icon(
              Icons.check_circle_rounded,
              color: AppTheme.primaryGreen,
              size: 20,
            )
          : null,
    );
  }

  Widget _specRow(String label, String value, bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              color: isDark ? AppTheme.darkSubtext : Colors.grey.shade600,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isDark ? AppTheme.darkText : AppTheme.lightText,
            ),
          ),
        ),
      ],
    );
  }
}
