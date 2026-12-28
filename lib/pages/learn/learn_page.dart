import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_theme.dart';
import '../../core/localization/app_strings.dart';
import '../../data/local_db_service.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/back_to_home_wrapper.dart';

class LearnPage extends StatefulWidget {
  const LearnPage({super.key});

  @override
  State<LearnPage> createState() => _LearnPageState();
}

class _LearnPageState extends State<LearnPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late final Box _learnBox;
  String _selectedLang = 'EN';
  String _selectedCategory = 'All';

  final List<String> _categories = [
    'All',
    'Organic Farming',
    'Hydroponics',
    'Polyhouse',
  ];

  @override
  void initState() {
    super.initState();
    _learnBox = Hive.box(LocalDbService.learnBoxName);

    final currentAppLang = appLanguageNotifier.value;
    if (currentAppLang == 'मराठी') {
      _selectedLang = 'MR';
    } else if (currentAppLang == 'हिंदी') {
      _selectedLang = 'HI';
    } else {
      _selectedLang = 'EN';
    }
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ValueListenableBuilder<String>(
      valueListenable: appLanguageNotifier,
      builder: (context, appLang, _) {
        final localContentLanguage = appLang == 'मराठी' ? 'MR' : 'HI';
        final selectedContentLanguage = _selectedLang == 'EN'
            ? 'EN'
            : localContentLanguage;
        final allItems = _learnBox.values
            .toList()
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
        final filtered = allItems.where((item) {
          final matchesLang =
              item['language'] ==
              (selectedContentLanguage == 'MR'
                  ? 'HI'
                  : selectedContentLanguage);
          final matchesCat =
              _selectedCategory == 'All' ||
              item['category'] == _selectedCategory;
          return matchesLang && matchesCat;
        }).toList();

        return BackToHomeWrapper(
          scaffoldKey: _scaffoldKey,
          child: Scaffold(
            key: _scaffoldKey,
            backgroundColor: isDark ? AppTheme.darkBg : const Color(0xFFF8F9FA),
          appBar: AppBar(
            backgroundColor: const Color(0xFF38B6FF),
            elevation: 0,
            title: Text(
              AppStrings.tr('learn'),
              style: GoogleFonts.leagueSpartan(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.black : Colors.white,
              ),
            ),
            iconTheme: IconThemeData(
              color: isDark ? Colors.black : Colors.white,
            ),
          ),
          drawer: const MyAppDrawer(selectedItem: 'Learn'),
          body: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 12,
                ),
                color: isDark ? AppTheme.darkCard : Colors.white,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      AppStrings.tr('content_language'),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppTheme.darkText : Colors.black87,
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppTheme.darkInput
                            : AppTheme.lightInput,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          _langToggleBtn(
                            'EN',
                            'English',
                            isDark,
                            selectedContentLanguage,
                          ),
                          _langToggleBtn(
                            localContentLanguage,
                            appLang == 'मराठी'
                                ? AppStrings.tr('language_marathi')
                                : AppStrings.tr('language_hindi'),
                            isDark,
                            selectedContentLanguage,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 48,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  itemCount: _categories.length,
                  itemBuilder: (context, i) {
                    final cat = _categories[i];
                    final isSelected = _selectedCategory == cat;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedCategory = cat),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppTheme.primaryGreen
                              : (isDark ? AppTheme.darkCard : Colors.white),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSelected
                                ? Colors.transparent
                                : (isDark
                                      ? Colors.white12
                                      : Colors.grey.shade300),
                          ),
                        ),
                        child: Center(
                          child: Text(
                            AppStrings.trData(cat),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12.5,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: isSelected
                                  ? Colors.white
                                  : (isDark
                                        ? AppTheme.darkText
                                        : Colors.black87),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Text(
                          AppStrings.tr('no_videos'),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            color: isDark
                                ? AppTheme.darkSubtext
                                : Colors.grey.shade600,
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: filtered.length,
                        itemBuilder: (context, i) {
                          final item = filtered[i];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 14),
                            decoration: BoxDecoration(
                              color: isDark ? AppTheme.darkCard : Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: isDark
                                    ? Colors.white10
                                    : Colors.grey.shade200,
                              ),
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(18),
                              onTap: () => _launchUrl(item['link'] ?? ''),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Stack(
                                    children: [
                                      ClipRRect(
                                        borderRadius:
                                            const BorderRadius.vertical(
                                              top: Radius.circular(18),
                                            ),
                                        child: Image.network(
                                          item['thumbnailUrl'] ?? '',
                                          height: 150,
                                          width: double.infinity,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, _, _) => Container(
                                            height: 150,
                                            color: isDark
                                                ? AppTheme.darkInput
                                                : Colors.grey.shade300,
                                            child: const Icon(
                                              Icons.school,
                                              size: 40,
                                              color: Colors.grey,
                                            ),
                                          ),
                                        ),
                                      ),
                                      Positioned(
                                        bottom: 10,
                                        right: 10,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.black87,
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                          ),
                                          child: Text(
                                            AppStrings.num(
                                              item['duration'] ?? '',
                                            ),
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const Positioned.fill(
                                        child: Center(
                                          child: CircleAvatar(
                                            backgroundColor: Colors.black54,
                                            radius: 24,
                                            child: Icon(
                                              Icons.play_arrow_rounded,
                                              color: Colors.white,
                                              size: 30,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(14),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          AppStrings.trData(
                                            item['category'] ?? '',
                                          ),
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            color: AppTheme.primaryGreen,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          selectedContentLanguage == 'MR'
                                              ? AppStrings.trData(
                                                  item['title'] ?? '',
                                                )
                                              : (item['title'] ?? ''),
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold,
                                            color: isDark
                                                ? AppTheme.darkText
                                                : Colors.black87,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
        );
      },
    );
  }

  Widget _langToggleBtn(
    String code,
    String label,
    bool isDark,
    String selectedLanguage,
  ) {
    final isSelected = selectedLanguage == code;
    return GestureDetector(
      onTap: () => setState(() => _selectedLang = code),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryGreen : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected
                ? Colors.white
                : (isDark ? AppTheme.darkSubtext : Colors.black87),
          ),
        ),
      ),
    );
  }
}
