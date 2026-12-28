import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_theme.dart';
import '../../core/localization/app_strings.dart';
import '../../data/local_db_service.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/back_to_home_wrapper.dart';

class RecommendationPage extends StatefulWidget {
  const RecommendationPage({super.key});

  @override
  State<RecommendationPage> createState() => _RecommendationPageState();
}

class _RecommendationPageState extends State<RecommendationPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late final Box _recBox;
  late final Box _userBox;
  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';
  String _selectedCategory = 'All';
  String _sortBy = 'Top Rated';

  final List<String> _categories = [
    'All',
    'Bio-Pesticides',
    'Fertilizers & Soil',
    'Seeds',
    'Traps & Tools',
  ];

  final List<String> _sortOptions = [
    'Top Rated',
    'Most Purchased',
    'Price: Low to High',
    'Price: High to Low',
  ];

  final Map<String, int> _defaultPrices = {
    'rec_1': 420,
    'rec_2': 480,
    'rec_3': 260,
    'rec_4': 340,
    'rec_5': 290,
    'rec_6': 310,
    'rec_7': 390,
    'rec_8': 550,
    'rec_9': 280,
    'rec_10': 499,
  };

  @override
  void initState() {
    super.initState();
    _recBox = Hive.box(LocalDbService.recommendationsBoxName);
    _userBox = Hive.box(LocalDbService.userBoxName);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  int _getPrice(Map<String, dynamic> item) {
    if (item['price'] != null && item['price'] is num) {
      return (item['price'] as num).toInt();
    }
    final id = item['id']?.toString() ?? '';
    return _defaultPrices[id] ?? 350;
  }

  String _mapCategoryGroup(String rawCat) {
    final c = rawCat.toLowerCase();
    if (c.contains('pesticide') || c.contains('fungicide')) {
      return 'Bio-Pesticides';
    } else if (c.contains('fertilizer') ||
        c.contains('inoculant') ||
        c.contains('growth') ||
        c.contains('soil')) {
      return 'Fertilizers & Soil';
    } else if (c.contains('seed')) {
      return 'Seeds';
    } else if (c.contains('pest management') ||
        c.contains('trap') ||
        c.contains('tool')) {
      return 'Traps & Tools';
    }
    return 'All';
  }

  /// Tracks outbound purchase intent so we can badge verified buyers without payment gateways
  Future<void> _handleBuyClick(Map<String, dynamic> item) async {
    final String prodId = item['id']?.toString() ?? item['name'].toString();
    final List<String> clickedIds = List<String>.from(
      _userBox.get('clicked_buy_ids', defaultValue: <String>[]),
    );
    if (!clickedIds.contains(prodId)) {
      clickedIds.add(prodId);
      await _userBox.put('clicked_buy_ids', clickedIds);
    }

    final uri = Uri.tryParse(item['buyUrl'] ?? '');
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  /// Dedicated Popup Dialog for Writing a Review (Supports Star-Only OR Written Review)
  void _showWriteReviewDialog(
    int boxIndex,
    Map<String, dynamic> currentMap,
    bool isDark,
    VoidCallback onReviewAdded,
  ) {
    final String prodId =
        currentMap['id']?.toString() ?? currentMap['name'].toString();
    final List<String> clickedIds = List<String>.from(
      _userBox.get('clicked_buy_ids', defaultValue: <String>[]),
    );
    final bool hasClickedBuy = clickedIds.contains(prodId);

    showDialog(
      context: context,
      builder: (_) => _WriteReviewDialog(
        currentMap: currentMap,
        isDark: isDark,
        hasClickedBuy: hasClickedBuy,
        onSubmit: (userName, selectedStars, commentText, batchText) {
          final latestMap = Map<String, dynamic>.from(
            _recBox.getAt(boxIndex) as Map,
          );
          final List<Map<String, dynamic>> existingReviews =
              List<Map<String, dynamic>>.from(
                (latestMap['reviews'] as List? ?? []).map(
                  (e) => Map<String, dynamic>.from(e as Map),
                ),
              );

          final double oldRating = (latestMap['rating'] as num? ?? 4.8)
              .toDouble();
          final int oldCount =
              (latestMap['reviewCount'] as num? ?? existingReviews.length)
                  .toInt();

          final bool isVerified = hasClickedBuy || batchText.isNotEmpty;

          existingReviews.insert(0, {
            'user': userName.isEmpty ? 'Ashwajeet Patil' : userName,
            'rating': selectedStars,
            'comment': commentText.isEmpty
                ? AppStrings.tr('star_only_review').replaceAll(
                    '{stars}',
                    AppStrings.num('$selectedStars'),
                  )
                : commentText,
            'verified': isVerified,
            'helpful': 0,
            'isHelpfulByMe': false,
            'date': 'Today',
          });

          final int newCount = oldCount + 1;
          final double newAvg =
              ((oldRating * oldCount) + selectedStars) / newCount;

          latestMap['reviews'] = existingReviews;
          latestMap['reviewCount'] = newCount;
          latestMap['rating'] = double.parse(newAvg.toStringAsFixed(1));
          _recBox.putAt(boxIndex, latestMap);

          onReviewAdded();
          setState(() {});

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              behavior: SnackBarBehavior.floating,
              backgroundColor: AppTheme.primaryGreen,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              content: Row(
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      AppStrings.tr('review_success'),
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// Full-Height Read-Only Reviews Explorer (With Star Filter Chips & "+ Write a Review" Button at Bottom)
  void _showReviewsBottomSheet(
    int boxIndex,
    Map<String, dynamic> item,
    bool isDark,
  ) {
    String selectedStarFilter = 'All'; // 'All', '5', '4', '3', '1-2'

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppTheme.darkCard : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final currentMap = Map<String, dynamic>.from(
            _recBox.getAt(boxIndex) as Map,
          );
          final List<Map<String, dynamic>> allReviews =
              List<Map<String, dynamic>>.from(
                (currentMap['reviews'] as List? ?? []).map(
                  (e) => Map<String, dynamic>.from(e as Map),
                ),
              );
          final double rating = (currentMap['rating'] as num? ?? 4.8)
              .toDouble();
          final int reviewCount =
              (currentMap['reviewCount'] as num? ?? allReviews.length).toInt();

          // Filter reviews by star rating so even 100+ reviews are easy to read
          final filteredReviews = allReviews.where((r) {
            final int stars = (r['rating'] as num? ?? 5).toInt();
            if (selectedStarFilter == 'All') return true;
            if (selectedStarFilter == '1-2') return stars <= 2;
            return stars.toString() == selectedStarFilter;
          }).toList();

          return DraggableScrollableSheet(
            initialChildSize: 0.78,
            minChildSize: 0.5,
            maxChildSize: 0.94,
            expand: false,
            builder: (_, scrollCtrl) {
              return Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: Column(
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
                    const SizedBox(height: 14),

                    // Product Title & Overall Rating Summary Banner
                    Text(
                      AppStrings.trData(
                        currentMap['name'] ?? AppStrings.tr('product_reviews'),
                      ),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppTheme.darkText : AppTheme.lightText,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppTheme.darkInput
                            : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Text(
                            AppStrings.num(rating.toStringAsFixed(1)),
                            style: GoogleFonts.leagueSpartan(
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                              color: isDark
                                  ? AppTheme.darkText
                                  : Colors.black87,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: List.generate(
                                    5,
                                    (s) => Icon(
                                      s < rating.round()
                                          ? Icons.star_rounded
                                          : Icons.star_border_rounded,
                                      size: 18,
                                      color: Colors.amber,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  AppStrings.tr('review_summary').replaceAll(
                                    '{count}',
                                    AppStrings.num('$reviewCount'),
                                  ),
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    color: isDark
                                        ? AppTheme.darkSubtext
                                        : Colors.grey.shade700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Star Rating Filter Chips (Solves 100+ Reviews Clutter)
                    SizedBox(
                      height: 36,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children:
                            [
                              {
                                'key': 'All',
                                'label': AppStrings.tr('all_reviews_count')
                                    .replaceAll(
                                      '{count}',
                                      AppStrings.num('${allReviews.length}'),
                                    ),
                              },
                              {'key': '5', 'label': '5 ★'},
                              {'key': '4', 'label': '4 ★'},
                              {'key': '3', 'label': '3 ★'},
                              {
                                'key': '1-2',
                                'label': AppStrings.tr('critical_reviews'),
                              },
                            ].map((f) {
                              final isSel = selectedStarFilter == f['key'];
                              return Padding(
                                padding: const EdgeInsets.only(right: 6.0),
                                child: ChoiceChip(
                                  visualDensity: VisualDensity.compact,
                                  label: Text(
                                    f['label']!,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11.5,
                                      fontWeight: isSel
                                          ? FontWeight.bold
                                          : FontWeight.w500,
                                      color: isSel
                                          ? Colors.white
                                          : (isDark
                                                ? AppTheme.darkText
                                                : Colors.black87),
                                    ),
                                  ),
                                  selected: isSel,
                                  selectedColor: AppTheme.primaryGreen,
                                  backgroundColor: isDark
                                      ? AppTheme.darkInput
                                      : Colors.grey.shade100,
                                  onSelected: (_) => setSheetState(
                                    () => selectedStarFilter = f['key']!,
                                  ),
                                ),
                              );
                            }).toList(),
                      ),
                    ),
                    const Divider(height: 20),

                    // Scrollable Reviews List
                    Expanded(
                      child: filteredReviews.isEmpty
                          ? Center(
                              child: Text(
                                AppStrings.tr('no_reviews_filter'),
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  color: Colors.grey,
                                ),
                              ),
                            )
                          : ListView.builder(
                              controller: scrollCtrl,
                              itemCount: filteredReviews.length,
                              itemBuilder: (context, rIdx) {
                                final rev = filteredReviews[rIdx];
                                final int stars = (rev['rating'] as num? ?? 5)
                                    .toInt();
                                final bool isVerified =
                                    rev['verified'] !=
                                    false; // Seed reviews are verified
                                final int helpfulCount =
                                    (rev['helpful'] as num? ?? 2).toInt();

                                return Container(
                                  margin: const EdgeInsets.only(bottom: 10),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? AppTheme.darkInput
                                        : const Color(0xFFF8FAFC),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: isDark
                                          ? Colors.white10
                                          : Colors.grey.shade200,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Wrap(
                                              crossAxisAlignment:
                                                  WrapCrossAlignment.center,
                                              spacing: 6,
                                              children: [
                                                Text(
                                                  AppStrings.trData(
                                                    rev['user'] ?? 'Farmer',
                                                  ),
                                                  style:
                                                      GoogleFonts.plusJakartaSans(
                                                        fontSize: 13,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color: isDark
                                                            ? AppTheme.darkText
                                                            : Colors.black87,
                                                      ),
                                                ),
                                                if (isVerified)
                                                  Container(
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 6,
                                                          vertical: 2,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color: AppTheme
                                                          .primaryGreen
                                                          .withValues(
                                                            alpha: 0.15,
                                                          ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            6,
                                                          ),
                                                    ),
                                                    child: Row(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        const Icon(
                                                          Icons
                                                              .verified_rounded,
                                                          size: 11,
                                                          color: AppTheme
                                                              .primaryGreen,
                                                        ),
                                                        const SizedBox(
                                                          width: 3,
                                                        ),
                                                        Text(
                                                          AppStrings.tr(
                                                            'verified_farmer',
                                                          ),
                                                          style:
                                                              GoogleFonts.plusJakartaSans(
                                                                fontSize: 9.5,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                                color: AppTheme
                                                                    .primaryGreen,
                                                              ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                          Row(
                                            children: List.generate(
                                              5,
                                              (s) => Icon(
                                                s < stars
                                                    ? Icons.star_rounded
                                                    : Icons.star_border_rounded,
                                                size: 14,
                                                color: Colors.amber,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        AppStrings.trData(rev['comment'] ?? ''),
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 13,
                                          height: 1.35,
                                          color: isDark
                                              ? AppTheme.darkSubtext
                                              : Colors.grey.shade800,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            AppStrings.trData(
                                              rev['date'] ??
                                                  'Verified Crop Season',
                                            ),
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 10.5,
                                              color: Colors.grey,
                                            ),
                                          ),
                                          InkWell(
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                            onTap: () {
                                              final bool isHelpfulByMe =
                                                  rev['isHelpfulByMe'] == true;
                                              rev['isHelpfulByMe'] =
                                                  !isHelpfulByMe;
                                              rev['helpful'] = isHelpfulByMe
                                                  ? (helpfulCount - 1).clamp(
                                                      0,
                                                      999999,
                                                    )
                                                  : helpfulCount + 1;
                                              currentMap['reviews'] =
                                                  allReviews;
                                              _recBox.putAt(
                                                boxIndex,
                                                currentMap,
                                              );
                                              setSheetState(() {});
                                            },
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 3,
                                                  ),
                                              decoration: BoxDecoration(
                                                color:
                                                    rev['isHelpfulByMe'] == true
                                                    ? AppTheme.primaryGreen
                                                          .withValues(
                                                            alpha: 0.15,
                                                          )
                                                    : (isDark
                                                          ? AppTheme.darkCard
                                                          : Colors.white),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                border: Border.all(
                                                  color:
                                                      rev['isHelpfulByMe'] ==
                                                          true
                                                      ? AppTheme.primaryGreen
                                                      : (isDark
                                                            ? Colors.white12
                                                            : Colors
                                                                  .grey
                                                                  .shade300),
                                                ),
                                              ),
                                              child: Row(
                                                children: [
                                                  const Icon(
                                                    Icons.thumb_up_alt_outlined,
                                                    size: 12,
                                                    color:
                                                        AppTheme.primaryGreen,
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Text(
                                                    AppStrings.tr(
                                                      'helpful_count',
                                                    ).replaceAll(
                                                      '{count}',
                                                      AppStrings.num(
                                                        '$helpfulCount',
                                                      ),
                                                    ),
                                                    style:
                                                        GoogleFonts.plusJakartaSans(
                                                          fontSize: 10.5,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          color: isDark
                                                              ? AppTheme
                                                                    .darkText
                                                              : Colors.black87,
                                                        ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),
                    const SizedBox(height: 10),

                    // Dedicated Bottom Button to Open the Write Review Dialog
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
                        icon: const Icon(Icons.rate_review_outlined, size: 18),
                        label: Text(
                          AppStrings.tr('write_review_rate_product'),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        onPressed: () {
                          _showWriteReviewDialog(
                            boxIndex,
                            currentMap,
                            isDark,
                            () => setSheetState(() {}),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ValueListenableBuilder<String>(
      valueListenable: appLanguageNotifier,
      builder: (context, lang, _) {
        final allItems = List.generate(_recBox.length, (i) {
          final map = Map<String, dynamic>.from(_recBox.getAt(i) as Map);
          map['_boxIndex'] = i;
          map['_price'] = _getPrice(map);
          map['_catGroup'] = _mapCategoryGroup(
            map['category']?.toString() ?? '',
          );
          return map;
        });

        var filtered = allItems.where((item) {
          final name = (item['name'] ?? '').toString().toLowerCase();
          final cat = (item['category'] ?? '').toString().toLowerCase();
          final desc = (item['description'] ?? '').toString().toLowerCase();
          final localizedName = AppStrings.trData(item['name'] ?? '')
              .toLowerCase();
          final localizedCategory = AppStrings.trData(item['category'] ?? '')
              .toLowerCase();
          final q = _searchQuery.toLowerCase();

          final matchesSearch =
              q.isEmpty ||
              name.contains(q) ||
              localizedName.contains(q) ||
              cat.contains(q) ||
              localizedCategory.contains(q) ||
              desc.contains(q);
          final matchesCat =
              _selectedCategory == 'All' ||
              item['_catGroup'] == _selectedCategory;
          return matchesSearch && matchesCat;
        }).toList();

        if (_sortBy == 'Top Rated') {
          filtered.sort((a, b) {
            final cmp = (b['rating'] as num).compareTo(a['rating'] as num);
            if (cmp != 0) return cmp;
            return ((b['reviewCount'] ?? 0) as num).compareTo(
              (a['reviewCount'] ?? 0) as num,
            );
          });
        } else if (_sortBy == 'Most Purchased') {
          filtered.sort(
            (a, b) => ((b['purchasedCount'] ?? 0) as num).compareTo(
              (a['purchasedCount'] ?? 0) as num,
            ),
          );
        } else if (_sortBy == 'Price: Low to High') {
          filtered.sort(
            (a, b) => (a['_price'] as int).compareTo(b['_price'] as int),
          );
        } else if (_sortBy == 'Price: High to Low') {
          filtered.sort(
            (a, b) => (b['_price'] as int).compareTo(a['_price'] as int),
          );
        }

        return BackToHomeWrapper(
          scaffoldKey: _scaffoldKey,
          child: Scaffold(
            key: _scaffoldKey,
            backgroundColor: isDark ? AppTheme.darkBg : const Color(0xFFF8F9FA),
          appBar: AppBar(
            backgroundColor: const Color(0xFF38B6FF),
            elevation: 0,
            title: Text(
              AppStrings.tr('recommendations'),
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
          drawer: const MyAppDrawer(selectedItem: 'Recommendations'),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Search Bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() => _searchQuery = val),
                  style: GoogleFonts.plusJakartaSans(
                    color: isDark ? AppTheme.darkText : Colors.black87,
                  ),
                  decoration: InputDecoration(
                    hintText: AppStrings.tr('search_rec_hint'),
                    hintStyle: GoogleFonts.plusJakartaSans(
                      color: isDark ? AppTheme.darkSubtext : Colors.grey,
                      fontSize: 13.5,
                    ),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: AppTheme.primaryGreen,
                    ),
                    filled: true,
                    fillColor: isDark ? AppTheme.darkCard : Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(
                        color: isDark ? Colors.white10 : Colors.grey.shade200,
                      ),
                    ),
                  ),
                ),
              ),

              // 2. Category Tabs
              SizedBox(
                height: 38,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  itemCount: _categories.length,
                  itemBuilder: (context, idx) {
                    final cat = _categories[idx];
                    final isSel = _selectedCategory == cat;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedCategory = cat),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: isSel
                              ? AppTheme.primaryGreen
                              : (isDark ? AppTheme.darkCard : Colors.white),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: isSel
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
                              fontSize: 12,
                              fontWeight: isSel
                                  ? FontWeight.bold
                                  : FontWeight.w500,
                              color: isSel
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
              const SizedBox(height: 6),

              // 3. Sort Chips Row
              SizedBox(
                height: 38,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Row(
                    children: [
                      Text(
                        '${AppStrings.tr('sort_by')}: ',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: isDark
                              ? AppTheme.darkSubtext
                              : Colors.grey.shade700,
                        ),
                      ),
                      ..._sortOptions.map((sortType) {
                        final isSelected = _sortBy == sortType;
                        return Padding(
                          padding: const EdgeInsets.only(left: 6.0),
                          child: ChoiceChip(
                            visualDensity: VisualDensity.compact,
                            label: Text(
                              AppStrings.trData(sortType),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.w500,
                                color: isSelected
                                    ? Colors.white
                                    : (isDark
                                          ? Colors.white70
                                          : Colors.black87),
                              ),
                            ),
                            selected: isSelected,
                            selectedColor: AppTheme.accentBlue,
                            backgroundColor: isDark
                                ? AppTheme.darkCard
                                : Colors.white,
                            onSelected: (val) {
                              if (val) setState(() => _sortBy = sortType);
                            },
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),

              // 4. Product List
              Expanded(
                child: ListView.builder(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(16, 2, 16, 24),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final item = filtered[index];
                    final int boxIndex = item['_boxIndex'] as int;
                    final int price = item['_price'] as int;
                    final int rank = index + 1;

                    final Color rankBadgeColor = rank == 1
                        ? const Color(0xFFF59E0B)
                        : (rank == 2
                              ? const Color(0xFF38B6FF)
                              : (rank == 3
                                    ? const Color(0xFF22C55E)
                                    : Colors.blueGrey));

                    return Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isDark ? AppTheme.darkCard : Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: rank == 1
                              ? const Color(0xFFF59E0B).withValues(alpha: 0.45)
                              : (isDark
                                    ? Colors.white10
                                    : Colors.grey.shade200),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: Image.network(
                                  item['imageUrl'] ?? '',
                                  width: 88,
                                  height: 96,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => Container(
                                    width: 88,
                                    height: 96,
                                    color: isDark
                                        ? AppTheme.darkInput
                                        : Colors.grey.shade200,
                                    child: const Icon(
                                      Icons.eco_rounded,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 6,
                                left: 6,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: rankBadgeColor,
                                    borderRadius: BorderRadius.circular(8),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Colors.black26,
                                        blurRadius: 4,
                                      ),
                                    ],
                                  ),
                                  child: Text(
                                    '#$rank',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 12),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        AppStrings.trData(
                                          item['category'] ?? '',
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: AppTheme.primaryGreen,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppTheme.primaryGreen.withValues(
                                          alpha: 0.14,
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        AppStrings.num('₹$price'),
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w800,
                                          color: AppTheme.primaryGreen,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  AppStrings.trData(item['name'] ?? ''),
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.bold,
                                    color: isDark
                                        ? AppTheme.darkText
                                        : Colors.black87,
                                  ),
                                ),
                                const SizedBox(height: 4),

                                InkWell(
                                  borderRadius: BorderRadius.circular(8),
                                  onTap: () => _showReviewsBottomSheet(
                                    boxIndex,
                                    item,
                                    isDark,
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 2.0,
                                    ),
                                    child: Wrap(
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        const Icon(
                                          Icons.star_rounded,
                                          size: 16,
                                          color: Colors.amber,
                                        ),
                                        const SizedBox(width: 3),
                                        Text(
                                          AppStrings.num(
                                            '${item['rating']} (${item['reviewCount']} ${AppStrings.tr('reviews_word')})',
                                          ),
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            decoration:
                                                TextDecoration.underline,
                                            color: AppTheme.accentBlue,
                                          ),
                                        ),
                                        if (item['purchasedCount'] != null) ...[
                                          const Text(' • '),
                                          Text(
                                            AppStrings.num(
                                              '${item['purchasedCount']} ${AppStrings.tr('bought_word')}',
                                            ),
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: AppTheme.primaryGreen,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),

                                Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  children: [
                                    SizedBox(
                                      height: 32,
                                      child: ElevatedButton.icon(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              AppTheme.primaryGreen,
                                          foregroundColor: Colors.white,
                                          shape: const StadiumBorder(),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                          ),
                                          elevation: 0,
                                        ),
                                        icon: const Icon(
                                          Icons.open_in_new_rounded,
                                          size: 13,
                                        ),
                                        label: Text(
                                          AppStrings.tr('buy_now'),
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        onPressed: () => _handleBuyClick(item),
                                      ),
                                    ),
                                    SizedBox(
                                      height: 32,
                                      child: OutlinedButton.icon(
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: isDark
                                              ? AppTheme.darkText
                                              : Colors.black87,
                                          side: BorderSide(
                                            color: isDark
                                                ? Colors.white24
                                                : Colors.grey.shade300,
                                          ),
                                          shape: const StadiumBorder(),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                          ),
                                        ),
                                        icon: const Icon(
                                          Icons.reviews_outlined,
                                          size: 13,
                                          color: Colors.amber,
                                        ),
                                        label: Text(
                                          AppStrings.tr('reviews_word'),
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        onPressed: () =>
                                            _showReviewsBottomSheet(
                                              boxIndex,
                                              item,
                                              isDark,
                                            ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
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
}

class _WriteReviewDialog extends StatefulWidget {
  final Map<String, dynamic> currentMap;
  final bool isDark;
  final bool hasClickedBuy;
  final void Function(
    String userName,
    int selectedStars,
    String commentText,
    String batchText,
  )
  onSubmit;

  const _WriteReviewDialog({
    required this.currentMap,
    required this.isDark,
    required this.hasClickedBuy,
    required this.onSubmit,
  });

  @override
  State<_WriteReviewDialog> createState() => _WriteReviewDialogState();
}

class _WriteReviewDialogState extends State<_WriteReviewDialog> {
  final _nameCtrl = TextEditingController();
  final _commentCtrl = TextEditingController();
  final _batchCtrl = TextEditingController();
  int _selectedStars = 5;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _commentCtrl.dispose();
    _batchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    return AlertDialog(
      backgroundColor: isDark ? AppTheme.darkCard : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      title: Text(
        AppStrings.tr('rate_review_product'),
        style: GoogleFonts.plusJakartaSans(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: isDark ? AppTheme.darkText : AppTheme.lightText,
        ),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.trData(widget.currentMap['name'] ?? ''),
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppTheme.primaryGreen,
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (idx) {
                      return GestureDetector(
                        onTap: () => setState(() => _selectedStars = idx + 1),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4.0),
                          child: Icon(
                            idx < _selectedStars
                                ? Icons.star_rounded
                                : Icons.star_border_rounded,
                            color: Colors.amber,
                            size: 36,
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    AppStrings.tr('stars_out_of_five').replaceAll(
                      '{stars}',
                      AppStrings.num('$_selectedStars'),
                    ),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11.5,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _nameCtrl,
              style: GoogleFonts.plusJakartaSans(fontSize: 13.5),
              decoration: InputDecoration(
                hintText: AppStrings.tr('your_name_optional'),
                isDense: true,
                filled: true,
                fillColor: isDark ? AppTheme.darkInput : AppTheme.lightInput,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _batchCtrl,
              style: GoogleFonts.plusJakartaSans(fontSize: 13),
              decoration: InputDecoration(
                hintText: AppStrings.tr('order_batch_hint'),
                prefixIcon: const Icon(
                  Icons.verified_outlined,
                  size: 17,
                  color: AppTheme.primaryGreen,
                ),
                isDense: true,
                filled: true,
                fillColor: isDark ? AppTheme.darkInput : AppTheme.lightInput,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _commentCtrl,
              maxLines: 3,
              style: GoogleFonts.plusJakartaSans(fontSize: 13.5),
              decoration: InputDecoration(
                hintText: AppStrings.tr('review_experience_hint'),
                isDense: true,
                filled: true,
                fillColor: isDark ? AppTheme.darkInput : AppTheme.lightInput,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            AppStrings.tr('cancel'),
            style: GoogleFonts.plusJakartaSans(color: Colors.grey),
          ),
        ),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primaryGreen,
            foregroundColor: Colors.white,
            shape: const StadiumBorder(),
          ),
          icon: const Icon(Icons.check_circle_outline, size: 17),
          label: Text(
            AppStrings.tr('submit_review'),
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold),
          ),
          onPressed: () {
            final name = _nameCtrl.text.trim();
            final comment = _commentCtrl.text.trim();
            final batch = _batchCtrl.text.trim();
            Navigator.pop(context);
            widget.onSubmit(name, _selectedStars, comment, batch);
          },
        ),
      ],
    );
  }
}
