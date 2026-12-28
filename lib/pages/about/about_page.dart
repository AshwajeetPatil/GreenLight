import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_theme.dart';
import '../../core/localization/app_strings.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/back_to_home_wrapper.dart';
import '../../widgets/brand_logo.dart';

class AboutPage extends StatefulWidget {
  const AboutPage({super.key});

  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final List<Map<String, String>> _experts = const [
    {
      'name': 'Dr. Meera Joshi',
      'role': 'Senior Soil Scientist',
      'degree': 'Ph.D. in Soil Chemistry & Fertility (IARI, New Delhi)',
      'specialty': 'Organic Carbon Restoration, Saline Soil Reclamation & Bio-Fertilizers',
      'experience': '14+ Years with ICAR & State Organic Missions',
      'location': 'Pune, Maharashtra',
      'avatar':
          'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?w=300',
    },
    {
      'name': 'Dr. Rajeshwar Deshmukh',
      'role': 'Principal Agronomist (Cropping Systems)',
      'degree': 'Ph.D. in Agronomy (PDKV, Akola)',
      'specialty': 'Cotton-Soybean Intercropping, Rainfed Dryland Farming & Weed Management',
      'experience': '18+ Years at Krishi Vigyan Kendra (KVK)',
      'location': 'Nagpur, Maharashtra',
      'avatar':
          'https://images.unsplash.com/photo-1560250097-0b93528c311a?w=300',
    },
    {
      'name': 'Prof. Sunita Kulkarni',
      'role': 'Entomologist & Biological Pest Specialist',
      'degree': 'M.Sc. & Ph.D. in Agricultural Entomology (MPKV, Rahuri)',
      'specialty': 'Integrated Pest Management (IPM), Pheromone Trapping & Botanical Extracts',
      'experience': '11+ Years in Biological Control Research',
      'location': 'Nashik, Maharashtra',
      'avatar':
          'https://images.unsplash.com/photo-1580489944761-15a19d654956?w=300',
    },
    {
      'name': 'Er. Vikramaditya Patil',
      'role': 'Protected Cultivation & Drip Specialist',
      'degree': 'M.Tech in Soil & Water Conservation Engineering',
      'specialty': 'Naturally Ventilated Polyhouses, Hydroponics & Precision Micro-Irrigation',
      'experience': '9+ Years in Commercial Horticulture Projects',
      'location': 'Kolhapur, Maharashtra',
      'avatar':
          'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=300',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ValueListenableBuilder<String>(
      valueListenable: appLanguageNotifier,
      builder: (context, lang, _) {
        return BackToHomeWrapper(
          scaffoldKey: _scaffoldKey,
          child: DefaultTabController(
            length: 2,
            child: Scaffold(
              key: _scaffoldKey,
              backgroundColor: isDark ? AppTheme.darkBg : AppTheme.lightBg,
            appBar: AppBar(
              backgroundColor: const Color(0xFF38B6FF),
              elevation: 0,
              iconTheme: IconThemeData(
                color: isDark ? Colors.black : Colors.white,
              ),
              title: Text(
                AppStrings.tr('about'),
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.black : Colors.white,
                ),
              ),
              bottom: TabBar(
                indicatorColor: isDark ? Colors.black : Colors.white,
                indicatorWeight: 3,
                labelColor: isDark ? Colors.black : Colors.white,
                unselectedLabelColor: isDark ? Colors.black54 : Colors.white70,
                labelStyle: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
                tabs: [
                  Tab(text: AppStrings.tr('tab_greenlight')),
                  Tab(text: AppStrings.tr('tab_experts')),
                ],
              ),
            ),
            drawer: const MyAppDrawer(selectedItem: 'About Greenlight'),
            body: TabBarView(
              children: [_buildAboutAppTab(isDark), _buildExpertsTab(isDark)],
            ),
          ),
        ),
        );
      },
    );
  }

  Widget _buildAboutAppTab(bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
              decoration: BoxDecoration(
                color: isDark ? AppTheme.darkCard : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark ? Colors.white10 : Colors.grey.shade200,
                ),
              ),
              child: Column(
                children: [
                  const BrandLogo(
                    isInitialsOnly: false,
                    fontSize: 38,
                    showSubtitle: true,
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryGreen.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      AppStrings.trData('1.0.0 (Prototype)'),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryGreen,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          _infoSection(
            title: AppStrings.tr('our_mission'),
            body: AppStrings.tr('mission_text'),
            icon: Icons.eco_outlined,
            isDark: isDark,
          ),
          _infoSection(
            title: AppStrings.tr('offline_engine'),
            body: AppStrings.tr('offline_text'),
            icon: Icons.offline_bolt_outlined,
            isDark: isDark,
          ),
          _infoSection(
            title: AppStrings.tr('expert_commitment'),
            body: AppStrings.tr('expert_text'),
            icon: Icons.verified_user_outlined,
            isDark: isDark,
          ),
          _infoSection(
            title: AppStrings.tr('demo_mode_badge_title'),
            body: AppStrings.tr('demo_mode_badge_body'),
            icon: Icons.info_outline_rounded,
            isDark: isDark,
          ),
        ],
      ),
    );
  }

  Widget _buildExpertsTab(bool isDark) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _experts.length,
      itemBuilder: (context, index) {
        final exp = _experts[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? AppTheme.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isDark ? Colors.white10 : Colors.grey.shade200,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(30),
                    child: Image.network(
                      exp['avatar']!,
                      width: 56,
                      height: 56,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => CircleAvatar(
                        radius: 28,
                        backgroundColor: AppTheme.primaryGreen.withValues(
                          alpha: 0.2,
                        ),
                        child: const Icon(
                          Icons.person,
                          color: AppTheme.primaryGreen,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                exp['name']!,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: isDark
                                      ? AppTheme.darkText
                                      : AppTheme.lightText,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(
                              Icons.verified,
                              color: AppTheme.primaryGreen,
                              size: 16,
                            ),
                          ],
                        ),
                        Text(
                          AppStrings.trData(exp['role']!),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.primaryGreen,
                          ),
                        ),
                        Text(
                          AppStrings.trData(exp['location']!),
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
                ],
              ),
              const Divider(height: 22),
              _expertMetaRow(
                Icons.school_outlined,
                AppStrings.tr('qualifications'),
                AppStrings.trData(exp['degree']!),
                isDark,
              ),
              const SizedBox(height: 6),
              _expertMetaRow(
                Icons.biotech_outlined,
                AppStrings.tr('expertise'),
                AppStrings.trData(exp['specialty']!),
                isDark,
              ),
              const SizedBox(height: 6),
              _expertMetaRow(
                Icons.workspace_premium_outlined,
                AppStrings.tr('experience'),
                AppStrings.trData(exp['experience']!),
                isDark,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _infoSection({
    required String title,
    required String body,
    required IconData icon,
    required bool isDark,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.white10 : Colors.grey.shade200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppTheme.primaryGreen, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppTheme.darkText : AppTheme.lightText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            body,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13.5,
              height: 1.45,
              color: isDark ? AppTheme.darkSubtext : Colors.grey.shade700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _expertMetaRow(IconData icon, String label, String val, bool isDark) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 15, color: AppTheme.accentBlue),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12.5,
                color: isDark ? AppTheme.darkSubtext : Colors.grey.shade800,
              ),
              children: [
                TextSpan(
                  text: '$label: ',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(text: val),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
