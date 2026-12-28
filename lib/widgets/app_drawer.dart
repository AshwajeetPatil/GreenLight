import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme/app_theme.dart';
import '../core/localization/app_strings.dart';
import 'brand_logo.dart';
import '../pages/home/home_page.dart';
import '../pages/crops/my_crops_page.dart';
import '../pages/crops/crop_list_page.dart';
import '../pages/marketplace/local_market_page.dart';
import '../pages/learn/learn_page.dart';
import '../pages/recommendations/recommendation_page.dart';
import '../pages/community/community_page.dart';
import '../pages/expert_help/expert_help_page.dart';
import '../pages/about/about_page.dart';
import '../pages/feedback/feedback_page.dart';
import '../pages/settings/settings_page.dart';

class MyAppDrawer extends StatelessWidget {
  final String selectedItem;
  final double itemSpacing;

  const MyAppDrawer({
    super.key,
    required this.selectedItem,
    this.itemSpacing = 2.0,
  });

  void _navigateTo(BuildContext context, Widget page, String title) {
    Navigator.pop(context);
    if (selectedItem == title) return;

    if (title == "Home") {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomePage()),
        (route) => false,
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => page),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ValueListenableBuilder<String>(
      valueListenable: appLanguageNotifier,
      builder: (context, lang, _) {
        return Drawer(
          backgroundColor: isDark ? AppTheme.darkBg : Colors.white,
          child: SafeArea(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                Container(
                  height: 80,
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.only(left: 20.0),
                  child: const BrandLogo(
                    isInitialsOnly: false,
                    fontSize: 32,
                    showSubtitle: false,
                  ),
                ),
                Divider(
                  color: isDark ? Colors.white12 : Colors.grey.shade200,
                  thickness: 1,
                  height: 1,
                ),
                const SizedBox(height: 8),

                _drawerItem(
                  context,
                  icon: Icons.home_outlined,
                  title: "Home",
                  label: AppStrings.tr('home'),
                  onTap: () => _navigateTo(context, const HomePage(), "Home"),
                ),
                SizedBox(height: itemSpacing),
                _drawerItem(
                  context,
                  icon: Icons.eco_outlined,
                  title: "My Crops",
                  label: AppStrings.tr('my_crops'),
                  onTap: () => _navigateTo(context, const MyCropsPage(), "My Crops"),
                ),
                SizedBox(height: itemSpacing),
                _drawerItem(
                  context,
                  icon: Icons.agriculture_outlined,
                  title: "Crops",
                  label: AppStrings.tr('crops'),
                  onTap: () => _navigateTo(context, const CropListPage(), "Crops"),
                ),
                SizedBox(height: itemSpacing),
                _drawerItem(
                  context,
                  icon: Icons.storefront_outlined,
                  title: "Direct Market",
                  label: AppStrings.tr('direct_market'),
                  onTap: () => _navigateTo(context, const LocalMarketPage(), "Direct Market"),
                ),
                SizedBox(height: itemSpacing),
                _drawerItem(
                  context,
                  icon: Icons.school_outlined,
                  title: "Learn",
                  label: AppStrings.tr('learn'),
                  onTap: () => _navigateTo(context, const LearnPage(), "Learn"),
                ),
                SizedBox(height: itemSpacing),
                _drawerItem(
                  context,
                  icon: Icons.lightbulb_outline,
                  title: "Recommendations",
                  label: AppStrings.tr('recommendations'),
                  onTap: () => _navigateTo(context, const RecommendationPage(), "Recommendations"),
                ),
                SizedBox(height: itemSpacing),
                _drawerItem(
                  context,
                  icon: Icons.groups_outlined,
                  title: "Community",
                  label: AppStrings.tr('community'),
                  onTap: () => _navigateTo(context, const CommunityPage(), "Community"),
                ),
                SizedBox(height: itemSpacing),
                _drawerItem(
                  context,
                  icon: Icons.support_agent_outlined,
                  title: "Expert Help",
                  label: AppStrings.tr('expert_help'),
                  onTap: () => _navigateTo(context, const ExpertHelpPage(), "Expert Help"),
                ),
                SizedBox(height: itemSpacing),
                _drawerItem(
                  context,
                  icon: Icons.info_outlined,
                  title: "About Greenlight",
                  label: AppStrings.tr('about'),
                  onTap: () => _navigateTo(context, const AboutPage(), "About Greenlight"),
                ),
                SizedBox(height: itemSpacing),
                _drawerItem(
                  context,
                  icon: Icons.feedback_outlined,
                  title: "Feedback",
                  label: AppStrings.tr('feedback'),
                  onTap: () => _navigateTo(context, const FeedbackPage(), "Feedback"),
                ),
                SizedBox(height: itemSpacing),
                _drawerItem(
                  context,
                  icon: Icons.settings_outlined,
                  title: "Settings",
                  label: AppStrings.tr('settings'),
                  onTap: () => _navigateTo(context, const SettingsPage(), "Settings"),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _drawerItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String label,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bool isSelected = selectedItem == title;

    final Color activeTileColor = isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9);
    final Color activeTextColor = isDark ? Colors.white : AppTheme.primaryGreen;
    final Color inactiveTextColor = isDark ? AppTheme.darkSubtext : Colors.black87;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        tileColor: isSelected ? activeTileColor : Colors.transparent,
        hoverColor: Colors.transparent,
        focusColor: Colors.transparent,
        leading: Icon(
          icon,
          color: isSelected ? AppTheme.primaryGreen : inactiveTextColor,
          size: 22,
        ),
        title: Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 15,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? activeTextColor : inactiveTextColor,
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}