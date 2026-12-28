import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../core/theme/app_theme.dart';
import '../../core/localization/app_strings.dart';
import '../../data/local_db_service.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/back_to_home_wrapper.dart';

class FeedbackPage extends StatefulWidget {
  const FeedbackPage({super.key});

  @override
  State<FeedbackPage> createState() => _FeedbackPageState();
}

class _FeedbackPageState extends State<FeedbackPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late final Box _feedbackBox;
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _contactCtrl = TextEditingController();
  final TextEditingController _feedbackCtrl = TextEditingController();

  int _rating = 5;
  String _selectedCategory = 'Feature Request';
  bool _allowContact = true;

  final List<String> _categories = [
    'Feature Request',
    'Bug / Issue',
    'Crop Info & Mandi',
    'Expert Help',
    'General Feedback',
  ];

  @override
  void initState() {
    super.initState();
    _feedbackBox = Hive.box(LocalDbService.feedbackBoxName);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _contactCtrl.dispose();
    _feedbackCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ValueListenableBuilder<String>(
      valueListenable: appLanguageNotifier,
      builder: (context, lang, _) {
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
              AppStrings.tr('feedback'),
              style: GoogleFonts.plusJakartaSans(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.black : Colors.white,
              ),
            ),
          ),
          drawer: const MyAppDrawer(selectedItem: 'Feedback'),
          body: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.tr('feedback_title'),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppTheme.darkText : AppTheme.lightText,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  AppStrings.tr('feedback_sub'),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13.5,
                    color: isDark ? AppTheme.darkSubtext : Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 18),

                // 1. Star Rating Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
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
                      Text(
                        AppStrings.tr('rate_experience'),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                          color: isDark ? AppTheme.darkText : Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: List.generate(5, (index) {
                          return IconButton(
                            visualDensity: VisualDensity.compact,
                            icon: Icon(
                              index < _rating
                                  ? Icons.star_rounded
                                  : Icons.star_border_rounded,
                              color: Colors.amber,
                              size: 34,
                            ),
                            onPressed: () =>
                                setState(() => _rating = index + 1),
                          );
                        }),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // 2. Feedback Category Selector Chips
                Text(
                  AppStrings.tr('feedback_category'),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppTheme.darkText : Colors.black87,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _categories.map((cat) {
                    final isSel = _selectedCategory == cat;
                    return ChoiceChip(
                      label: Text(
                        AppStrings.trData(cat),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          fontWeight: isSel ? FontWeight.bold : FontWeight.w500,
                          color: isSel
                              ? Colors.white
                              : (isDark ? AppTheme.darkText : Colors.black87),
                        ),
                      ),
                      selected: isSel,
                      selectedColor: AppTheme.primaryGreen,
                      backgroundColor: isDark
                          ? AppTheme.darkCard
                          : Colors.white,
                      onSelected: (_) =>
                          setState(() => _selectedCategory = cat),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),

                // 3. Contact Details Fields
                Text(
                  AppStrings.tr('contact_info_optional'),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppTheme.darkText : Colors.black87,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _nameCtrl,
                  style: GoogleFonts.plusJakartaSans(
                    color: isDark ? AppTheme.darkText : AppTheme.lightText,
                  ),
                  decoration: InputDecoration(
                    hintText: AppStrings.tr('your_name'),
                    prefixIcon: const Icon(
                      Icons.person_outline,
                      color: AppTheme.primaryGreen,
                      size: 20,
                    ),
                    filled: true,
                    fillColor: isDark ? AppTheme.darkCard : Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: isDark ? Colors.white10 : Colors.grey.shade300,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _contactCtrl,
                  style: GoogleFonts.plusJakartaSans(
                    color: isDark ? AppTheme.darkText : AppTheme.lightText,
                  ),
                  decoration: InputDecoration(
                    hintText: AppStrings.tr('phone_or_email'),
                    prefixIcon: const Icon(
                      Icons.phone_outlined,
                      color: AppTheme.primaryGreen,
                      size: 20,
                    ),
                    filled: true,
                    fillColor: isDark ? AppTheme.darkCard : Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: isDark ? Colors.white10 : Colors.grey.shade300,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // 4. Message Box
                Text(
                  AppStrings.tr('feedback_details'),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppTheme.darkText : Colors.black87,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _feedbackCtrl,
                  maxLines: 4,
                  style: GoogleFonts.plusJakartaSans(
                    color: isDark ? AppTheme.darkText : AppTheme.lightText,
                  ),
                  decoration: InputDecoration(
                    hintText: AppStrings.tr('feedback_hint'),
                    filled: true,
                    fillColor: isDark ? AppTheme.darkCard : Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(
                        color: isDark ? Colors.white10 : Colors.grey.shade300,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),

                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  activeColor: AppTheme.primaryGreen,
                  title: Text(
                    AppStrings.tr('allow_contact'),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      color: isDark
                          ? AppTheme.darkSubtext
                          : Colors.grey.shade700,
                    ),
                  ),
                  value: _allowContact,
                  onChanged: (val) =>
                      setState(() => _allowContact = val ?? true),
                ),
                const SizedBox(height: 12),

                // 5. Submit Button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryGreen,
                      foregroundColor: Colors.white,
                      shape: const StadiumBorder(),
                    ),
                    icon: const Icon(Icons.send_rounded, size: 18),
                    label: Text(
                      AppStrings.tr('submit_feedback'),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    onPressed: () {
                      FocusScope.of(context).unfocus();
                      if (_feedbackCtrl.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(AppStrings.tr('err_empty_feedback')),
                            backgroundColor: Colors.redAccent,
                          ),
                        );
                        return;
                      }
                      _feedbackBox.add({
                        'category': _selectedCategory,
                        'rating': _rating,
                        'name': _nameCtrl.text.trim().isEmpty
                            ? 'You'
                            : _nameCtrl.text.trim(),
                        'contact': _contactCtrl.text.trim(),
                        'allowContact': _allowContact,
                        'message': _feedbackCtrl.text.trim(),
                        'createdAt': DateTime.now().toIso8601String(),
                      });
                      _feedbackCtrl.clear();
                      setState(() {});
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(AppStrings.tr('feedback_thanks')),
                          backgroundColor: AppTheme.primaryGreen,
                        ),
                      );
                    },
                  ),
                ),

                // Recent Submissions Preview (Persisted in Hive)
                ValueListenableBuilder(
                  valueListenable: _feedbackBox.listenable(),
                  builder: (context, Box box, _) {
                    if (box.isEmpty) return const SizedBox.shrink();
                    final history = box.values
                        .map((e) => Map<String, dynamic>.from(e as Map))
                        .toList()
                        .reversed
                        .toList();
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 24),
                        Text(
                          AppStrings.tr('submitted_feedback'),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: isDark ? AppTheme.darkText : Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...history.map(
                          (item) => Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isDark ? AppTheme.darkCard : Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: AppTheme.primaryGreen.withValues(
                                  alpha: 0.35,
                                ),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppTheme.primaryGreen.withValues(
                                          alpha: 0.15,
                                        ),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        AppStrings.trData(item['category']),
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: AppTheme.primaryGreen,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      '★ ${item['rating']}/5',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.amber,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  item['message'],
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        );
      },
    );
  }
}
