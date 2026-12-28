import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../core/theme/app_theme.dart';
import '../../core/localization/app_strings.dart';
import '../../data/local_db_service.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/back_to_home_wrapper.dart';

class CropListPage extends StatefulWidget {
  const CropListPage({super.key});

  @override
  State<CropListPage> createState() => _CropListPageState();
}

class _CropListPageState extends State<CropListPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late final Box _cropsBox;
  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';
  String _selectedFilter = 'All';

  final List<String> _filters = [
    'All',
    'Kharif',
    'Rabi',
    'Cash Crops',
    'Vegetables',
  ];

  @override
  void initState() {
    super.initState();
    _cropsBox = Hive.box(LocalDbService.cropsBoxName);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showCropDetailSheet(Map<String, dynamic> crop, bool isDark) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppTheme.darkCard : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.85,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          expand: false,
          builder: (_, scrollCtrl) {
            return ListView(
              controller: scrollCtrl,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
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
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.network(
                    crop['imageUrl'] ?? '',
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      height: 180,
                      color: isDark ? AppTheme.darkInput : Colors.grey.shade200,
                      child: const Icon(
                        Icons.agriculture,
                        size: 48,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        AppStrings.trData(crop['name'] ?? ''),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: isDark
                              ? AppTheme.darkText
                              : AppTheme.lightText,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryGreen.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        AppStrings.trData(crop['season'] ?? ''),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryGreen,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    _specBadge(
                      Icons.timer_outlined,
                      AppStrings.trData(crop['duration'] ?? ''),
                      isDark,
                    ),
                    _specBadge(
                      Icons.thermostat_outlined,
                      AppStrings.trData(crop['temp'] ?? ''),
                      isDark,
                    ),
                    _specBadge(
                      Icons.water_drop_outlined,
                      AppStrings.trData(crop['water'] ?? ''),
                      isDark,
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryGreen,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 0,
                    ),
                    icon: const Icon(
                      Icons.playlist_add_check_rounded,
                      size: 22,
                    ),
                    label: Text(
                      AppStrings.tr('add_to_my_crops_btn'),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    onPressed: () {
                      Navigator.pop(ctx);
                      _promptAreaAndAddCrop(crop, isDark);
                    },
                  ),
                ),

                const Divider(height: 32),

                _sectionBlock(
                  AppStrings.tr('soil_req'),
                  AppStrings.trData(crop['soil'] ?? ''),
                  Icons.landscape_outlined,
                  isDark,
                ),
                _sectionBlock(
                  AppStrings.tr('sowing_window'),
                  AppStrings.trData(crop['sowing'] ?? ''),
                  Icons.calendar_today_outlined,
                  isDark,
                ),
                _sectionBlock(
                  AppStrings.tr('fert_dosage'),
                  AppStrings.trData(crop['fertilizer'] ?? ''),
                  Icons.science_outlined,
                  isDark,
                ),
                _sectionBlock(
                  AppStrings.tr('pests_diseases'),
                  AppStrings.trData(crop['diseases'] ?? ''),
                  Icons.bug_report_outlined,
                  isDark,
                ),
                _sectionBlock(
                  AppStrings.tr('ipm_label'),
                  AppStrings.trData(crop['management'] ?? ''),
                  Icons.shield_outlined,
                  isDark,
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _promptAreaAndAddCrop(Map<String, dynamic> crop, bool isDark) {
    showDialog(
      context: context,
      builder: (_) => _AddCropAreaDialog(
        crop: crop,
        isDark: isDark,
        onAdd: (acres) {
          final myCropsBox = Hive.box(LocalDbService.myCropsBoxName);
          final defaultTasks = List.from(
            crop['defaultTasks'] ??
                [
                  {
                    'title': 'Field preparation & basal fertilizer',
                    'done': false,
                  },
                  {
                    'title': 'Sow seeds at recommended spacing',
                    'done': false,
                    'isSowing': true,
                  },
                  {'title': 'First weeding & irrigation', 'done': false},
                ],
          );

          myCropsBox.add({
            'name': (crop['name'] ?? 'Crop').toString(),
            'variety': 'Recommended Variety',
            'acres': acres.isEmpty ? null : acres,
            'sownDate': null,
            'isCuratedByExpert': true,
            'tasks': defaultTasks,
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '${AppStrings.trData(crop['name'] ?? '')} — ${AppStrings.tr('status_sowing_pending')}',
              ),
              backgroundColor: AppTheme.primaryGreen,
            ),
          );
        },
      ),
    );
  }

  Widget _specBadge(IconData icon, String label, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkInput : AppTheme.lightInput,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppTheme.primaryGreen),
          const SizedBox(width: 5),
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isDark ? AppTheme.darkText : AppTheme.lightText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionBlock(
    String title,
    String content,
    IconData icon,
    bool isDark,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: AppTheme.primaryGreen),
              const SizedBox(width: 8),
              Text(
                title,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppTheme.darkText : AppTheme.lightText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.only(left: 24.0),
            child: Text(
              content,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13.5,
                height: 1.4,
                color: isDark ? AppTheme.darkSubtext : Colors.grey.shade700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ValueListenableBuilder<String>(
      valueListenable: appLanguageNotifier,
      builder: (context, lang, _) {
        final allCrops = _cropsBox.values
            .toList()
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();

        final filteredCrops = allCrops.where((crop) {
          final name = (crop['name'] ?? '').toString().toLowerCase();
          final localizedName = AppStrings.trData(crop['name'] ?? '')
              .toLowerCase();
          final season = (crop['season'] ?? '').toString();
          final localizedSeason = AppStrings.trData(season).toLowerCase();
          final category = (crop['category'] ?? '').toString();
          final q = _searchQuery.toLowerCase();

          final matchesSearch =
              name.contains(q) ||
              localizedName.contains(q) ||
              season.toLowerCase().contains(q) ||
              localizedSeason.contains(q);
          final matchesFilter =
              _selectedFilter == 'All' ||
              season == _selectedFilter ||
              category == _selectedFilter;

          return matchesSearch && matchesFilter;
        }).toList();

        return BackToHomeWrapper(
          scaffoldKey: _scaffoldKey,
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
              AppStrings.tr('crops_encyclopedia'),
              style: GoogleFonts.plusJakartaSans(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.black : Colors.white,
              ),
            ),
          ),
          drawer: const MyAppDrawer(selectedItem: 'Crops'),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                child: Container(
                  decoration: BoxDecoration(
                    color: isDark ? AppTheme.darkCard : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark ? Colors.white12 : Colors.grey.shade200,
                    ),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (val) => setState(() => _searchQuery = val),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      color: isDark ? AppTheme.darkText : AppTheme.lightText,
                    ),
                    decoration: InputDecoration(
                      hintText: AppStrings.tr('search_crops_hint'),
                      hintStyle: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        color: isDark
                            ? AppTheme.darkSubtext
                            : Colors.grey.shade500,
                      ),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: AppTheme.primaryGreen,
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 44,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 4,
                  ),
                  itemCount: _filters.length,
                  itemBuilder: (context, i) {
                    final f = _filters[i];
                    final isSelected = _selectedFilter == f;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedFilter = f),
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
                                      ? Colors.white10
                                      : Colors.grey.shade300),
                          ),
                        ),
                        child: Center(
                          child: Text(
                            AppStrings.trData(f),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12.5,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.w500,
                              color: isSelected
                                  ? Colors.white
                                  : (isDark
                                        ? AppTheme.darkSubtext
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
              Expanded(
                child: ListView.builder(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  itemCount: filteredCrops.length,
                  itemBuilder: (context, i) {
                    final crop = filteredCrops[i];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: isDark ? AppTheme.darkCard : Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: isDark ? Colors.white10 : Colors.grey.shade200,
                        ),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () => _showCropDetailSheet(crop, isDark),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: Image.network(
                                  crop['imageUrl'] ?? '',
                                  width: 84,
                                  height: 84,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => Container(
                                    width: 84,
                                    height: 84,
                                    color: isDark
                                        ? AppTheme.darkInput
                                        : Colors.grey.shade200,
                                    child: const Icon(
                                      Icons.eco,
                                      color: Colors.grey,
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
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            AppStrings.trData(
                                              crop['name'] ?? '',
                                            ),
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              color: isDark
                                                  ? AppTheme.darkText
                                                  : AppTheme.lightText,
                                            ),
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppTheme.primaryGreen
                                                .withValues(alpha: 0.12),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: Text(
                                            AppStrings.trData(
                                              crop['season'] ?? '',
                                            ),
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold,
                                              color: AppTheme.primaryGreen,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${AppStrings.tr('duration_label')}: ${AppStrings.trData(crop['duration'] ?? '')}',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12,
                                        color: isDark
                                            ? AppTheme.darkSubtext
                                            : Colors.grey.shade600,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${AppStrings.tr('soil_label')}: ${AppStrings.trData(crop['soil'] ?? '')}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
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
                              const SizedBox(width: 6),
                              Icon(
                                Icons.chevron_right_rounded,
                                color: isDark
                                    ? AppTheme.darkSubtext
                                    : Colors.grey,
                              ),
                            ],
                          ),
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
}

class _AddCropAreaDialog extends StatefulWidget {
  final Map<String, dynamic> crop;
  final bool isDark;
  final void Function(String acres) onAdd;

  const _AddCropAreaDialog({
    required this.crop,
    required this.isDark,
    required this.onAdd,
  });

  @override
  State<_AddCropAreaDialog> createState() => _AddCropAreaDialogState();
}

class _AddCropAreaDialogState extends State<_AddCropAreaDialog> {
  final _acresController = TextEditingController();

  @override
  void dispose() {
    _acresController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    return AlertDialog(
      backgroundColor: isDark ? AppTheme.darkCard : Colors.white,
      title: Text(
        '${AppStrings.tr('track_crop')} ${AppStrings.trData(widget.crop['name'] ?? '')}',
        style: GoogleFonts.plusJakartaSans(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: isDark ? AppTheme.darkText : AppTheme.lightText,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.tr('enter_land_area'),
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              color: isDark ? AppTheme.darkSubtext : Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _acresController,
            keyboardType: TextInputType.number,
            autofocus: true,
            style: GoogleFonts.plusJakartaSans(
              color: isDark ? AppTheme.darkText : AppTheme.lightText,
            ),
            decoration: InputDecoration(
              hintText: AppStrings.tr('area_hint'),
              hintStyle: GoogleFonts.plusJakartaSans(
                color: isDark ? AppTheme.darkSubtext : Colors.grey.shade500,
              ),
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
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            AppStrings.tr('cancel'),
            style: GoogleFonts.plusJakartaSans(color: Colors.grey),
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primaryGreen,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          onPressed: () {
            final acres = _acresController.text.trim();
            Navigator.pop(context);
            widget.onAdd(acres);
          },
          child: Text(
            AppStrings.tr('add_crop_btn'),
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
