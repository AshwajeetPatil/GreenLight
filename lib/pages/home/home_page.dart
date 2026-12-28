import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_theme.dart';
import '../../core/localization/app_strings.dart';
import '../../data/local_db_service.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/brand_logo.dart';
import '../../widgets/app_bottom_nav.dart';
import '../../widgets/double_back_exit_wrapper.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late final Box _newsBox;
  late final Box _trendingBox;
  late final Box _schemesBox;
  late final Box _eventsBox;
  late final Box _mandiBox;

  int _newsIndex = 0;
  int _trendingIndex = 0;
  int _schemesIndex = 0;

  String _selectedMandiFilter = 'All';
  final List<String> _mandiFilters = [
    'All',
    'Chandrapur',
    'Akola',
    'Amravati',
    'Nagpur',
  ];

  @override
  void initState() {
    super.initState();
    _newsBox = Hive.box(LocalDbService.newsBoxName);
    _trendingBox = Hive.box(LocalDbService.trendingBoxName);
    _schemesBox = Hive.box(LocalDbService.schemesBoxName);
    _eventsBox = Hive.box(LocalDbService.eventsBoxName);
    _mandiBox = Hive.box(LocalDbService.mandiBoxName);
  }

  Future<void> _launchUrl(String urlString) async {
    final uri = Uri.tryParse(urlString);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _showSchemeDetailsModal(Map<String, dynamic> scheme, bool isDark) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppTheme.darkCard : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        final List eligibility = List.from(scheme['eligibility'] ?? []);
        final List documents = List.from(scheme['documents'] ?? []);

        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white24 : Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                AppStrings.trData(scheme['title'] ?? ''),
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppTheme.darkText : AppTheme.lightText,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                AppStrings.trData(scheme['description'] ?? ''),
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13.5,
                  height: 1.4,
                  color: isDark ? AppTheme.darkSubtext : Colors.grey.shade700,
                ),
              ),
              const Divider(height: 24),
              Row(
                children: [
                  const Icon(
                    Icons.check_circle_outline,
                    color: AppTheme.primaryGreen,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    AppStrings.tr('eligibility_criteria'),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppTheme.darkText : AppTheme.lightText,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ...eligibility.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 4.0, left: 8.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '• ',
                        style: TextStyle(color: AppTheme.primaryGreen),
                      ),
                      Expanded(
                        child: Text(
                          AppStrings.trData(item.toString()),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            color: isDark
                                ? AppTheme.darkSubtext
                                : Colors.grey.shade800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Icon(
                    Icons.description_outlined,
                    color: AppTheme.accentBlue,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    AppStrings.tr('documents_required'),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppTheme.darkText : AppTheme.lightText,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ...documents.map(
                (doc) => Padding(
                  padding: const EdgeInsets.only(bottom: 4.0, left: 8.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '• ',
                        style: TextStyle(color: AppTheme.accentBlue),
                      ),
                      Expanded(
                        child: Text(
                          AppStrings.trData(doc.toString()),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            color: isDark
                                ? AppTheme.darkSubtext
                                : Colors.grey.shade800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryGreen,
                    foregroundColor: Colors.white,
                    shape: const StadiumBorder(),
                    elevation: 0,
                  ),
                  icon: const Icon(Icons.open_in_new, size: 18),
                  label: Text(
                    AppStrings.tr('go_to_portal'),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  onPressed: () {
                    Navigator.pop(ctx);
                    _launchUrl(scheme['link'] ?? '');
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ValueListenableBuilder<String>(
      valueListenable: appLanguageNotifier,
      builder: (context, lang, _) {
        return DoubleBackExitWrapper(
          scaffoldKey: _scaffoldKey,
          child: Scaffold(
            key: _scaffoldKey,
            backgroundColor: isDark ? AppTheme.darkBg : const Color(0xFFF8F9FA),
          appBar: AppBar(
            backgroundColor: const Color(0xFF38B6FF),
            elevation: 0,
            centerTitle: false,
            iconTheme: IconThemeData(
              color: isDark ? Colors.black : Colors.white,
            ),
            title: Text(
              AppStrings.tr('app_title'),
              style: GoogleFonts.leagueSpartan(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.black : Colors.white,
              ),
            ),
          ),
          drawer: const MyAppDrawer(selectedItem: 'Home'),
          bottomNavigationBar: const AppBottomNav(currentIndex: 0),
          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 18.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. News in Farming
                _buildSectionHeader(
                  title: AppStrings.tr('news_farming'),
                  itemCount: _newsBox.length,
                  currentIndex: _newsIndex,
                  isDark: isDark,
                ),
                const SizedBox(height: 10),
                _buildNewsOrTrendingCarousel(
                  box: _newsBox,
                  tagColor: const Color(0xFF22C55E),
                  isDark: isDark,
                  onPageChanged: (i) => setState(() => _newsIndex = i),
                ),
                const SizedBox(height: 26),

                // 2. Trending in Farming
                _buildSectionHeader(
                  title: AppStrings.tr('trending_farming'),
                  itemCount: _trendingBox.length,
                  currentIndex: _trendingIndex,
                  isDark: isDark,
                ),
                const SizedBox(height: 10),
                _buildNewsOrTrendingCarousel(
                  box: _trendingBox,
                  tagColor: const Color(0xFF0088FF),
                  isDark: isDark,
                  onPageChanged: (i) => setState(() => _trendingIndex = i),
                ),
                const SizedBox(height: 26),

                // 3. Current Schemes
                _buildSectionHeader(
                  title: AppStrings.tr('schemes'),
                  itemCount: _schemesBox.length,
                  currentIndex: _schemesIndex,
                  isDark: isDark,
                ),
                const SizedBox(height: 10),
                _buildSchemesCarousel(isDark),
                const SizedBox(height: 26),

                // 4. Weather Info and Warnings
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18.0),
                  child: Text(
                    AppStrings.tr('weather_warnings'),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppTheme.darkText : Colors.black87,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                _buildFullWeatherCard(isDark),
                const SizedBox(height: 26),

                // 4.5 APMC Mandi Price Intelligence
                _buildMandiSection(isDark),
                const SizedBox(height: 26),

                // 5. Upcoming Events
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18.0),
                  child: Text(
                    AppStrings.tr('upcoming_events'),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppTheme.darkText : Colors.black87,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                _buildEventsList(isDark),
                const SizedBox(height: 30),

                // Footer
                Center(
                  child: Column(
                    children: [
                      const BrandLogo(
                        isInitialsOnly: false,
                        fontSize: 26,
                        showSubtitle: false,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        AppStrings.num('v1.0.0'),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          color: isDark
                              ? AppTheme.darkSubtext
                              : AppTheme.lightSubtext,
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
  }

  // --- MANDI PRICE INTELLIGENCE WIDGET (WITH SOURCE FOOTER BENEATH) ---
  Widget _buildMandiSection(bool isDark) {
    final allRates = _mandiBox.values
        .toList()
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();

    final filteredRates = allRates.where((r) {
      if (_selectedMandiFilter == 'All') return true;
      return (r['district'] ?? '').toString().toLowerCase().contains(
            _selectedMandiFilter.toLowerCase(),
          ) ||
          (r['mandi'] ?? '').toString().toLowerCase().contains(
            _selectedMandiFilter.toLowerCase(),
          );
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.tr('mandi_prices'),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppTheme.darkText : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      AppStrings.tr('mandi_sub'),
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
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.primaryGreen.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.storefront_rounded,
                      size: 14,
                      color: AppTheme.primaryGreen,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      AppStrings.tr('live_mandi'),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryGreen,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Filter Chips
        SizedBox(
          height: 38,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            itemCount: _mandiFilters.length,
            itemBuilder: (context, i) {
              final filter = _mandiFilters[i];
              final isSelected = _selectedMandiFilter == filter;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4.0),
                child: ChoiceChip(
                  label: Text(
                    filter == 'All'
                        ? AppStrings.tr('all_mandis')
                        : AppStrings.trData(filter),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.w500,
                      color: isSelected
                          ? Colors.white
                          : (isDark ? AppTheme.darkText : Colors.black87),
                    ),
                  ),
                  selected: isSelected,
                  selectedColor: AppTheme.primaryGreen,
                  backgroundColor: isDark ? AppTheme.darkCard : Colors.white,
                  side: BorderSide(
                    color: isSelected
                        ? Colors.transparent
                        : (isDark ? Colors.white12 : Colors.grey.shade300),
                  ),
                  onSelected: (val) {
                    if (val) setState(() => _selectedMandiFilter = filter);
                  },
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),

        // Rate Cards
        SizedBox(
          height: 224,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            itemCount: filteredRates.length,
            itemBuilder: (context, index) {
              final rate = filteredRates[index];
              final int modalPrice = rate['modalPrice'] ?? 0;
              final int minPrice = rate['minPrice'] ?? 0;
              final int maxPrice = rate['maxPrice'] ?? 0;
              final int change = rate['change'] ?? 0;
              final String trend = rate['trend'] ?? 'stable';
              final String advisory = rate['advisory'] ?? '';

              final double rangeTotal = (maxPrice - minPrice).toDouble();
              final double normalizedPos = rangeTotal > 0
                  ? ((modalPrice - minPrice) / rangeTotal).clamp(0.0, 1.0)
                  : 0.5;

              final Color trendColor = trend == 'rising'
                  ? const Color(0xFF22C55E)
                  : (trend == 'falling'
                        ? Colors.redAccent
                        : Colors.amber.shade700);

              final IconData trendIcon = trend == 'rising'
                  ? Icons.trending_up_rounded
                  : (trend == 'falling'
                        ? Icons.trending_down_rounded
                        : Icons.trending_flat_rounded);

              return Container(
                width: 290,
                margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark ? AppTheme.darkCard : Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isDark ? Colors.white10 : Colors.grey.shade200,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: isDark ? 0.25 : 0.04,
                      ),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            AppStrings.trData(rate['mandi'] ?? ''),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? AppTheme.darkSubtext
                                  : Colors.grey.shade600,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppTheme.darkInput
                                : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            AppStrings.trData(rate['date'] ?? 'Today'),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: isDark
                                  ? AppTheme.darkSubtext
                                  : Colors.grey.shade700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      AppStrings.trData(rate['crop'] ?? ''),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppTheme.darkText : Colors.black87,
                      ),
                    ),
                    Text(
                      AppStrings.trData(rate['variety'] ?? ''),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        color: isDark
                            ? AppTheme.darkSubtext
                            : Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 10),

                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          AppStrings.num('₹$modalPrice'),
                          style: GoogleFonts.leagueSpartan(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: isDark ? AppTheme.darkText : Colors.black87,
                          ),
                        ),
                        Text(
                          ' ${AppStrings.tr('per_qtl')}',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? AppTheme.darkSubtext
                                : Colors.grey.shade600,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: trendColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(trendIcon, size: 14, color: trendColor),
                              const SizedBox(width: 4),
                              Text(
                                AppStrings.num(
                                  change >= 0
                                      ? '+₹$change'
                                      : '-₹${change.abs()}',
                                ),
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                  color: trendColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          AppStrings.num(
                            '${AppStrings.tr('min_label')}: ₹$minPrice',
                          ),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 10.5,
                            color: isDark
                                ? AppTheme.darkSubtext
                                : Colors.grey.shade600,
                          ),
                        ),
                        Text(
                          AppStrings.num(
                            '${AppStrings.tr('max_label')}: ₹$maxPrice',
                          ),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 10.5,
                            color: isDark
                                ? AppTheme.darkSubtext
                                : Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: normalizedPos,
                        minHeight: 5,
                        backgroundColor: isDark
                            ? AppTheme.darkInput
                            : Colors.grey.shade200,
                        valueColor: AlwaysStoppedAnimation<Color>(trendColor),
                      ),
                    ),
                    const Spacer(),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF0F172A)
                            : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        AppStrings.trData(advisory),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? AppTheme.darkText
                              : Colors.grey.shade800,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),

        // Source Footer Beneath the Mandi Cards (Styled Like Google Weather Footer)
        Container(
          width: double.infinity,
          margin: const EdgeInsets.symmetric(horizontal: 18.0),
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
          decoration: BoxDecoration(
            color: isDark ? AppTheme.darkInput : const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isDark ? Colors.white10 : Colors.grey.shade200,
            ),
          ),
          child: Center(
            child: Text(
              AppStrings.tr('mandi_source'),
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: isDark ? AppTheme.darkSubtext : Colors.grey.shade600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required int itemCount,
    required int currentIndex,
    required bool isDark,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: isDark ? AppTheme.darkText : Colors.black87,
              ),
            ),
          ),
          Row(
            children: List.generate(
              itemCount > 0 ? itemCount : 3,
              (i) => Container(
                margin: const EdgeInsets.symmetric(horizontal: 2.5),
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i == currentIndex
                      ? const Color(0xFF22C55E)
                      : (isDark ? Colors.white24 : Colors.grey.shade400),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNewsOrTrendingCarousel({
    required Box box,
    required Color tagColor,
    required bool isDark,
    required Function(int) onPageChanged,
  }) {
    final List items = box.values.toList();

    return CarouselSlider.builder(
      itemCount: items.length,
      options: CarouselOptions(
        height: 295,
        viewportFraction: 0.82,
        enlargeCenterPage: false,
        enableInfiniteScroll: false,
        padEnds: false,
        onPageChanged: (index, reason) => onPageChanged(index),
      ),
      itemBuilder: (context, index, realIndex) {
        final Map article = Map<String, dynamic>.from(items[index] as Map);
        final String tag = AppStrings.trData(article['tag'] ?? 'LATEST');
        final String title = AppStrings.trData(article['title'] ?? '');
        final String source = AppStrings.trData(article['source'] ?? '');
        final String imageUrl = article['imageUrl'] ?? '';
        final String link = article['link'] ?? '';

        return Container(
          margin: const EdgeInsets.only(left: 18.0, right: 4.0, bottom: 6.0),
          decoration: BoxDecoration(
            color: isDark ? AppTheme.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDark ? Colors.white10 : Colors.grey.shade200,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(10.0),
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.network(
                        imageUrl,
                        height: 125,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          height: 125,
                          color: isDark
                              ? AppTheme.darkInput
                              : Colors.grey.shade200,
                          child: const Icon(Icons.image, color: Colors.grey),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: tagColor,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          tag,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppTheme.darkText : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      source,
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
              const Spacer(),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: SizedBox(
                  width: double.infinity,
                  height: 38,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF22C55E),
                      foregroundColor: Colors.white,
                      shape: const StadiumBorder(),
                      elevation: 0,
                    ),
                    onPressed: () {
                      if (link.isNotEmpty) _launchUrl(link);
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          AppStrings.tr('see_article'),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.arrow_forward_rounded, size: 16),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSchemesCarousel(bool isDark) {
    final List items = _schemesBox.values.toList();

    return CarouselSlider.builder(
      itemCount: items.length,
      options: CarouselOptions(
        height: 370,
        viewportFraction: 0.82,
        enlargeCenterPage: false,
        enableInfiniteScroll: false,
        padEnds: false,
        onPageChanged: (index, reason) => setState(() => _schemesIndex = index),
      ),
      itemBuilder: (context, index, realIndex) {
        final Map scheme = Map<String, dynamic>.from(items[index] as Map);
        final String tag = AppStrings.trData(scheme['tag'] ?? 'SCHEME');
        final String title = AppStrings.trData(scheme['title'] ?? '');
        final String desc = AppStrings.trData(scheme['description'] ?? '');
        final String howTo = AppStrings.trData(scheme['howToAvail'] ?? '');
        final String imageUrl = scheme['imageUrl'] ?? '';

        return Container(
          margin: const EdgeInsets.only(left: 18.0, right: 4.0, bottom: 6.0),
          decoration: BoxDecoration(
            color: isDark ? AppTheme.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDark ? Colors.white10 : Colors.grey.shade200,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(10.0),
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.network(
                        imageUrl,
                        height: 120,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          height: 120,
                          color: isDark
                              ? AppTheme.darkInput
                              : Colors.grey.shade200,
                          child: const Icon(Icons.image, color: Colors.grey),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF22C55E),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          tag,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppTheme.darkText : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      desc,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: isDark
                            ? AppTheme.darkSubtext
                            : Colors.grey.shade700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      howTo,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        color: isDark
                            ? AppTheme.darkSubtext
                            : Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: SizedBox(
                  width: double.infinity,
                  height: 38,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF22C55E),
                      foregroundColor: Colors.white,
                      shape: const StadiumBorder(),
                      elevation: 0,
                    ),
                    onPressed: () => _showSchemeDetailsModal(
                      Map<String, dynamic>.from(scheme),
                      isDark,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          AppStrings.tr('view_details'),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.info_outline, size: 16),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFullWeatherCard(bool isDark) {
    final List<Map<String, dynamic>> nineDays = [
      {
        'day': 'Thu',
        'status': '26°',
        'icon': Icons.wb_sunny_rounded,
        'rain': '0%',
      },
      {
        'day': 'Fri',
        'status': '27°',
        'icon': Icons.cloud_outlined,
        'rain': '10%',
      },
      {
        'day': 'Today',
        'status': '28°',
        'icon': Icons.wb_sunny_rounded,
        'rain': '5%',
      },
      {
        'day': 'Sun',
        'status': '29°',
        'icon': Icons.thunderstorm_outlined,
        'rain': '60%',
      },
      {
        'day': 'Mon',
        'status': '25°',
        'icon': Icons.grain_rounded,
        'rain': '80%',
      },
      {
        'day': 'Tue',
        'status': '26°',
        'icon': Icons.grain_rounded,
        'rain': '75%',
      },
      {
        'day': 'Wed',
        'status': '27°',
        'icon': Icons.cloud_queue_rounded,
        'rain': '30%',
      },
      {
        'day': 'Thu',
        'status': '28°',
        'icon': Icons.wb_sunny_rounded,
        'rain': '10%',
      },
      {
        'day': 'Fri',
        'status': '29°',
        'icon': Icons.wb_sunny_rounded,
        'rain': '0%',
      },
    ];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 18.0),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? Colors.white10 : Colors.grey.shade200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.amber.withValues(alpha: 0.15),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
              border: Border(
                bottom: BorderSide(color: Colors.amber.withValues(alpha: 0.3)),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  color: Colors.amber,
                  size: 22,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${AppStrings.tr('warning_label')}: ${AppStrings.tr('weather_warning_text')}',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? Colors.amber.shade200
                          : Colors.amber.shade900,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${AppStrings.tr('today')} • ${AppStrings.tr('location_mh')}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          color: isDark
                              ? AppTheme.darkSubtext
                              : Colors.grey.shade700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppStrings.num('28°'),
                            style: GoogleFonts.leagueSpartan(
                              fontSize: 44,
                              fontWeight: FontWeight.bold,
                              color: isDark ? AppTheme.darkText : Colors.black87,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              AppStrings.num('H: 30°\nL: 19°'),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                color: isDark
                                    ? AppTheme.darkSubtext
                                    : Colors.grey.shade600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.wb_sunny_rounded,
                        color: Colors.amber,
                        size: 30,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          AppStrings.tr('sunny'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: isDark ? AppTheme.darkText : Colors.black87,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          SizedBox(
            height: 110,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              itemCount: nineDays.length,
              itemBuilder: (context, i) {
                final d = nineDays[i];
                final isToday = d['day'] == 'Today';

                return Container(
                  width: 68,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  decoration: BoxDecoration(
                    color: isToday
                        ? AppTheme.primaryGreen.withValues(alpha: 0.12)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isToday
                          ? AppTheme.primaryGreen
                          : Colors.transparent,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        AppStrings.trData(d['day']!),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: isToday
                              ? FontWeight.bold
                              : FontWeight.w600,
                          color: isToday
                              ? AppTheme.primaryGreen
                              : (isDark
                                    ? AppTheme.darkSubtext
                                    : Colors.grey.shade700),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Icon(
                        d['icon'] as IconData,
                        size: 18,
                        color: Colors.amber,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        AppStrings.num(d['status']!),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: isDark ? AppTheme.darkText : Colors.black87,
                        ),
                      ),
                      Text(
                        AppStrings.num(d['rain']!),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 9.5,
                          color: AppTheme.accentBlue,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: isDark ? AppTheme.darkInput : const Color(0xFFF1F5F9),
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(20),
              ),
            ),
            child: Center(
              child: Text(
                AppStrings.tr('powered_by'),
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: isDark ? AppTheme.darkSubtext : Colors.grey.shade600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEventsList(bool isDark) {
    final List events = _eventsBox.values.toList();

    return Column(
      children: events.map((e) {
        final Map event = Map<String, dynamic>.from(e as Map);
        final bool isCurrent = event['status'] == 'CURRENT';

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 6.0),
          padding: const EdgeInsets.all(14.0),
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
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF1E293B)
                          : Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      AppStrings.num(event['date'] ?? ''),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppTheme.darkSubtext : Colors.black87,
                      ),
                    ),
                  ),
                  Text(
                    AppStrings.trData(event['status'] ?? ''),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: isCurrent ? const Color(0xFF22C55E) : Colors.grey,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                AppStrings.trData(event['title'] ?? ''),
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppTheme.darkText : Colors.black87,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${AppStrings.trData(event['venue'] ?? '')}\n${AppStrings.trData(event['timing'] ?? '')}',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  color: isDark ? AppTheme.darkSubtext : Colors.grey.shade600,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
