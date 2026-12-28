import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../core/localization/app_strings.dart';
import '../../data/local_db_service.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/app_bottom_nav.dart';
import '../../widgets/back_to_home_wrapper.dart';

class CommunityPage extends StatefulWidget {
  const CommunityPage({super.key});

  @override
  State<CommunityPage> createState() => _CommunityPageState();
}

class _CommunityPageState extends State<CommunityPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late final Box _communityBox;
  final TextEditingController _msgController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  bool _isSearching = false;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _communityBox = Hive.box(LocalDbService.communityBoxName);
  }

  @override
  void dispose() {
    _msgController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final text = _msgController.text.trim();
    if (text.isEmpty) return;

    final now = DateTime.now();
    final timeString = DateFormat('h:mm a').format(now);
    final dateKey = DateFormat('yyyy-MM-dd').format(now);

    _communityBox.add({
      'day': 'Today',
      'date': dateKey,
      'username': 'You',
      'time': timeString,
      'message': text,
      'likes': 0,
      'isLiked': false,
    });

    _msgController.clear();
    setState(() {});

    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _toggleLike(int index, Map<String, dynamic> msg) {
    final updated = Map<String, dynamic>.from(msg);
    final bool currentlyLiked = updated['isLiked'] == true;
    int currentLikes = (updated['likes'] ?? 0) as int;

    if (currentlyLiked) {
      updated['isLiked'] = false;
      updated['likes'] = (currentLikes - 1).clamp(0, 999);
    } else {
      updated['isLiked'] = true;
      updated['likes'] = currentLikes + 1;
    }

    _communityBox.putAt(index, updated);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final rawList = _communityBox.values.toList();
    final List<MapEntry<int, Map<String, dynamic>>> messages = [];
    for (int i = 0; i < rawList.length; i++) {
      final map = Map<String, dynamic>.from(rawList[i] as Map);
      if (_searchQuery.isEmpty ||
          (map['message'] ?? '').toString().toLowerCase().contains(
            _searchQuery.toLowerCase(),
          ) ||
          (map['username'] ?? '').toString().toLowerCase().contains(
            _searchQuery.toLowerCase(),
          )) {
        messages.add(MapEntry(i, map));
      }
    }

    return ValueListenableBuilder<String>(
      valueListenable: appLanguageNotifier,
      builder: (context, lang, _) => BackToHomeWrapper(
        scaffoldKey: _scaffoldKey,
        child: Scaffold(
          key: _scaffoldKey,
          backgroundColor: isDark ? AppTheme.darkBg : AppTheme.lightBg,
        appBar: AppBar(
          backgroundColor: const Color(0xFF38B6FF),
          elevation: 0,
          iconTheme: IconThemeData(color: isDark ? Colors.black : Colors.white),
          title: _isSearching
              ? TextField(
                  autofocus: true,
                  onChanged: (val) => setState(() => _searchQuery = val),
                  style: GoogleFonts.plusJakartaSans(
                    color: isDark ? Colors.black : Colors.white,
                    fontSize: 16,
                  ),
                  decoration: InputDecoration(
                    hintText: AppStrings.tr('search_community'),
                    hintStyle: GoogleFonts.plusJakartaSans(
                      color: isDark ? Colors.black54 : Colors.white70,
                    ),
                    border: InputBorder.none,
                  ),
                )
              : Text(
                  AppStrings.tr('community'),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.black : Colors.white,
                  ),
                ),
          actions: [
            IconButton(
              icon: Icon(_isSearching ? Icons.close : Icons.search_rounded),
              onPressed: () {
                setState(() {
                  _isSearching = !_isSearching;
                  _searchQuery = '';
                });
              },
            ),
          ],
        ),
        drawer: const MyAppDrawer(selectedItem: 'Community'),
        bottomNavigationBar: const AppBottomNav(currentIndex: 2),
        body: Column(
          children: [
            // Sub-header Banner (Cleanly Spaced with 24 Online Badge on Right)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              decoration: BoxDecoration(
                color: isDark ? AppTheme.darkCard : Colors.white,
                border: Border(
                  bottom: BorderSide(
                    color: isDark ? Colors.white10 : Colors.grey.shade200,
                  ),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 16.0),
                      child: Text(
                        AppStrings.tr('community_sub'),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          height: 1.35,
                          color: isDark
                              ? AppTheme.darkSubtext
                              : AppTheme.lightSubtext,
                        ),
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryGreen.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                            color: AppTheme.primaryGreen,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          AppStrings.tr('online_count'),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11.5,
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

            // Messages Feed
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  final entry = messages[index];
                  final msg = entry.value;
                  final String dateKey = _messageDateKey(msg);
                  final bool isFirstOfDay =
                      index == 0 ||
                      _messageDateKey(messages[index - 1].value) != dateKey;
                  final int likes = (msg['likes'] ?? 0) as int;
                  final bool isLiked = msg['isLiked'] == true;
                  final bool isMe = msg['username'] == 'You';

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (isFirstOfDay)
                        _buildDateDivider(_formatDateDivider(dateKey), isDark),
                      InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => _toggleLike(entry.key, msg),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 8.0,
                            horizontal: 4.0,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  Text(
                                    AppStrings.trData(
                                      msg['username'] ?? 'Farmer',
                                    ),
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                      color: isMe
                                          ? AppTheme.primaryGreen
                                          : (isDark
                                                ? Colors.white
                                                : Colors.black87),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    msg['time'] ?? '',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      color: isDark
                                          ? AppTheme.darkSubtext
                                          : Colors.grey.shade500,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                msg['message'] ?? '',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14.5,
                                  height: 1.4,
                                  color: isDark
                                      ? Colors.white.withValues(alpha: 0.9)
                                      : const Color(0xFF1E293B),
                                ),
                              ),
                              if (likes > 0) ...[
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isLiked
                                        ? AppTheme.primaryGreen.withValues(
                                            alpha: 0.2,
                                          )
                                        : (isDark
                                              ? AppTheme.darkInput
                                              : Colors.grey.shade200),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.thumb_up_alt_outlined,
                                        size: 12,
                                        color: isLiked
                                            ? AppTheme.primaryGreen
                                            : Colors.grey,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '$likes',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: isLiked
                                              ? AppTheme.primaryGreen
                                              : null,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),

            // Message Input Bar
            SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                decoration: BoxDecoration(
                  color: isDark ? AppTheme.darkBg : AppTheme.lightBg,
                  border: Border(
                    top: BorderSide(
                      color: isDark ? Colors.white10 : Colors.grey.shade200,
                    ),
                  ),
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isDark ? AppTheme.darkCard : Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: isDark ? Colors.white12 : Colors.grey.shade300,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _msgController,
                          onSubmitted: (_) => _sendMessage(),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14.5,
                            color: isDark
                                ? AppTheme.darkText
                                : AppTheme.lightText,
                          ),
                          decoration: InputDecoration(
                            hintText: AppStrings.tr('message_placeholder'),
                            hintStyle: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              color: isDark
                                  ? AppTheme.darkSubtext
                                  : Colors.grey.shade500,
                            ),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      InkWell(
                        onTap: _sendMessage,
                        borderRadius: BorderRadius.circular(24),
                        child: SizedBox(
                          width: 44,
                          height: 44,
                          child: Center(
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: const BoxDecoration(
                                color: AppTheme.primaryGreen,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.arrow_upward_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  String _messageDateKey(Map<String, dynamic> msg) {
    final stored = msg['date']?.toString();
    if (stored != null && stored.isNotEmpty) return stored;
    final now = DateTime.now();
    final target = msg['day'] == 'Yesterday'
        ? now.subtract(const Duration(days: 1))
        : now;
    return DateFormat('yyyy-MM-dd').format(target);
  }

  String _formatDateDivider(String dateKey) {
    final now = DateTime.now();
    final todayKey = DateFormat('yyyy-MM-dd').format(now);
    final yesterdayKey = DateFormat(
      'yyyy-MM-dd',
    ).format(now.subtract(const Duration(days: 1)));
    final parsed = DateTime.tryParse(dateKey);
    final formattedDate = parsed != null
        ? DateFormat('MMMM d').format(parsed)
        : dateKey;

    if (dateKey == todayKey) {
      return AppStrings.num('${AppStrings.tr('today')} • $formattedDate');
    } else if (dateKey == yesterdayKey) {
      return AppStrings.num('${AppStrings.tr('yesterday')} • $formattedDate');
    }
    return AppStrings.num(formattedDate);
  }

  Widget _buildDateDivider(String label, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Row(
        children: [
          Expanded(
            child: Divider(
              color: isDark ? Colors.white12 : Colors.grey.shade300,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: isDark ? AppTheme.darkSubtext : Colors.grey.shade600,
              ),
            ),
          ),
          Expanded(
            child: Divider(
              color: isDark ? Colors.white12 : Colors.grey.shade300,
            ),
          ),
        ],
      ),
    );
  }
}
