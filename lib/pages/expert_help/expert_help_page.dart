import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../core/theme/app_theme.dart';
import '../../core/localization/app_strings.dart';
import '../../data/local_db_service.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/app_bottom_nav.dart';
import '../../widgets/back_to_home_wrapper.dart';
import '../crops/my_crops_page.dart';

class ExpertHelpPage extends StatefulWidget {
  const ExpertHelpPage({super.key});

  @override
  State<ExpertHelpPage> createState() => _ExpertHelpPageState();
}

class _ExpertHelpPageState extends State<ExpertHelpPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late final Box _expertBox;
  final TextEditingController _searchCtrl = TextEditingController();
  final Map<String, TextEditingController> _followUpControllers = {};
  String _searchQuery = '';
  String _selectedTopic = 'All';
  bool _onlyMyQuestions = false;

  final List<String> _topics = [
    'All',
    'Soil health',
    'Pest Control',
    'Organic Transition',
    'Irrigation',
  ];

  @override
  void initState() {
    super.initState();
    _expertBox = Hive.box(LocalDbService.expertHelpBoxName);
  }

  TextEditingController _getFollowUpController(String questionKey) {
    return _followUpControllers.putIfAbsent(
      questionKey,
      () => TextEditingController(),
    );
  }

  Future<void> _setDemoRole(String role) async {
    if (role == 'Expert' && appRoleNotifier.value != 'Expert') {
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

    appRoleNotifier.value = role;
    final userBox = Hive.box(LocalDbService.userBoxName);
    await userBox.put('role', role);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    for (final ctrl in _followUpControllers.values) {
      ctrl.dispose();
    }
    _followUpControllers.clear();
    super.dispose();
  }

  void _importExpertChecklistToMyCrops(
    String checklistTitle,
    List<String> stepStrings,
  ) {
    final myCropsBox = Hive.box(LocalDbService.myCropsBoxName);
    final translatedTitle = AppStrings.trData(checklistTitle);
    final tasks = stepStrings
        .map(
          (s) => {
            'title': AppStrings.trData(s),
            'done': false,
            'isSowing':
                s.toLowerCase().contains('sow') ||
                s.contains('पेरा') ||
                s.contains('बुवाई'),
            'completedAt': null,
          },
        )
        .toList();

    myCropsBox.add({
      'name': translatedTitle,
      'variety': 'Expert Prescribed Protocol',
      'acres': '2',
      'sownDate': null,
      'isCuratedByExpert': true,
      'tasks': tasks,
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppStrings.tr('imported_success')),
        backgroundColor: AppTheme.primaryGreen,
        action: SnackBarAction(
          label: AppStrings.tr('my_crops'),
          textColor: Colors.white,
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MyCropsPage()),
            );
          },
        ),
      ),
    );
  }

  void _postFarmerFollowUp(
    int boxIndex,
    Map<String, dynamic> query,
    TextEditingController controller,
  ) {
    final text = controller.text.trim();
    if (text.isEmpty) return;
    final updated = Map<String, dynamic>.from(query);
    final replies = List<Map<String, dynamic>>.from(
      (updated['replies'] as List? ?? []).map(
        (e) => Map<String, dynamic>.from(e as Map),
      ),
    );

    replies.add({
      'author': query['author'] ?? 'You',
      'role': 'Farmer',
      'isExpert': false,
      'timeAgo': 'Just now',
      'text': text,
    });

    updated['replies'] = replies;
    _expertBox.putAt(boxIndex, updated);
    controller.clear();
    setState(() {});
  }

  /// Dynamic Expert Console: Expert can add unlimited steps or delete any step!
  void _showExpertPrescribeSheet(
    int boxIndex,
    Map<String, dynamic> query,
    bool isDark,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppTheme.darkCard : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _ExpertPrescribeSheet(
        isDark: isDark,
        onPublish: (title, diagnosis, steps) {
          final updated = Map<String, dynamic>.from(query);
          final replies = List<Map<String, dynamic>>.from(
            (updated['replies'] as List? ?? []).map(
              (e) => Map<String, dynamic>.from(e as Map),
            ),
          );

          replies.add({
            'author': 'Dr. Meera Joshi',
            'role': 'Soil scientist',
            'isExpert': true,
            'timeAgo': 'Just now',
            'headline': title,
            'text': diagnosis.isEmpty
                ? AppStrings.trData(
                    'Remove and destroy rosette flowers immediately. Install funnel pheromone traps at 5 per acre and spray 5% Neem Seed Kernel Extract (NSKE) in the evening.',
                  )
                : diagnosis,
            'prescribedTitle': title,
            'prescribedSteps': steps,
          });

          updated['replies'] = replies;
          updated['hasExpertReply'] = true;
          _expertBox.putAt(boxIndex, updated);
          setState(() {});
        },
      ),
    );
  }

  void _showAskQuestionDialog(bool isDark) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppTheme.darkCard : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _AskQuestionSheet(
        isDark: isDark,
        topics: _topics.where((t) => t != 'All').toList(),
        onSubmit: (chosenTopic, title, description) {
          _expertBox.add({
            'id': 'q_${DateTime.now().millisecondsSinceEpoch}',
            'initials': 'AP',
            'author': 'Ashwajeet Patil • You',
            'isMine': true,
            'location': 'Ballarpur, Maharashtra',
            'timeAgo': 'Just now',
            'topic': chosenTopic,
            'hasExpertReply': false,
            'title': title,
            'description': description,
            'attachments': [],
            'replies': [],
          });
          setState(() {});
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
        return ValueListenableBuilder<String>(
          valueListenable: appRoleNotifier,
          builder: (context, currentRole, _) {
            final isExpertRole = currentRole == 'Expert';

            final allEntries = List.generate(_expertBox.length, (index) {
              final map = Map<String, dynamic>.from(
                _expertBox.getAt(index) as Map,
              );
              map['_boxIndex'] = index;
              return map;
            });

            final filteredEntries = allEntries.where((q) {
              final isMine = q['isMine'] == true;
              if (_onlyMyQuestions && !isMine) return false;

              final topic = (q['topic'] ?? '').toString();
              if (_selectedTopic != 'All' &&
                  topic.toLowerCase() != _selectedTopic.toLowerCase()) {
                return false;
              }

              if (_searchQuery.trim().isNotEmpty) {
                final s = _searchQuery.toLowerCase();
                final title = AppStrings.trData(q['title'] ?? '').toLowerCase();
                final desc = AppStrings.trData(q['description'] ?? '')
                    .toLowerCase();
                return title.contains(s) ||
                    desc.contains(s) ||
                    topic.toLowerCase().contains(s);
              }
              return true;
            }).toList();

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
                  AppStrings.tr('expert_help'),
                  style: GoogleFonts.leagueSpartan(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.black : Colors.white,
                  ),
                ),
              ),
              drawer: const MyAppDrawer(selectedItem: 'Expert Help'),
              bottomNavigationBar: const AppBottomNav(currentIndex: 3),
              body: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Demo Role Switcher Bar
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: isDark ? AppTheme.darkCard : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppTheme.primaryGreen.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.switch_account_rounded,
                                size: 18,
                                color: AppTheme.primaryGreen,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                AppStrings.tr('demo_mode_label'),
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          Wrap(
                            spacing: 6,
                            children: [
                              ChoiceChip(
                                visualDensity: VisualDensity.compact,
                                label: Text(
                                  AppStrings.tr('role_farmer'),
                                  style: const TextStyle(fontSize: 11),
                                ),
                                selected: !isExpertRole,
                                selectedColor: AppTheme.primaryGreen,
                                labelStyle: TextStyle(
                                  color: !isExpertRole ? Colors.white : null,
                                ),
                                onSelected: (_) => _setDemoRole('Farmer'),
                              ),
                              ChoiceChip(
                                visualDensity: VisualDensity.compact,
                                label: Text(
                                  '🔒 ${AppStrings.tr('role_expert')}',
                                  style: const TextStyle(fontSize: 11),
                                ),
                                selected: isExpertRole,
                                selectedColor: AppTheme.primaryGreen,
                                labelStyle: TextStyle(
                                  color: isExpertRole ? Colors.white : null,
                                ),
                                onSelected: (_) => _setDemoRole('Expert'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // 2. Search Bar
                    TextField(
                      controller: _searchCtrl,
                      onChanged: (v) => setState(() => _searchQuery = v),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        color: isDark ? AppTheme.darkText : Colors.black87,
                      ),
                      decoration: InputDecoration(
                        hintText: AppStrings.tr('search_expert_hint'),
                        hintStyle: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          color: Colors.grey,
                        ),
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          color: AppTheme.primaryGreen,
                        ),
                        filled: true,
                        fillColor: isDark ? AppTheme.darkCard : Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(
                            color: isDark
                                ? Colors.white10
                                : Colors.grey.shade200,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // 3. Browse All vs My Queries Tabs
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () =>
                                setState(() => _onlyMyQuestions = false),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: !_onlyMyQuestions
                                    ? AppTheme.primaryGreen
                                    : (isDark
                                          ? AppTheme.darkCard
                                          : Colors.white),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Center(
                                child: Text(
                                  AppStrings.tr('all_questions_tab'),
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.bold,
                                    color: !_onlyMyQuestions
                                        ? Colors.white
                                        : (isDark
                                              ? AppTheme.darkSubtext
                                              : Colors.black87),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: GestureDetector(
                            onTap: () =>
                                setState(() => _onlyMyQuestions = true),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: _onlyMyQuestions
                                    ? AppTheme.primaryGreen
                                    : (isDark
                                          ? AppTheme.darkCard
                                          : Colors.white),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Center(
                                child: Text(
                                  AppStrings.tr('my_questions_tab'),
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.bold,
                                    color: _onlyMyQuestions
                                        ? Colors.white
                                        : (isDark
                                              ? AppTheme.darkSubtext
                                              : Colors.black87),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // 4. Topic Filter Chips (Translated)
                    SizedBox(
                      height: 36,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _topics.length,
                        itemBuilder: (context, idx) {
                          final t = _topics[idx];
                          final isSel = _selectedTopic == t;
                          return Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChip(
                              visualDensity: VisualDensity.compact,
                              label: Text(
                                t == 'All'
                                    ? AppStrings.tr('all')
                                    : AppStrings.trData(t),
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11.5,
                                  fontWeight: isSel
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  color: isSel
                                      ? Colors.white
                                      : (isDark
                                            ? Colors.white70
                                            : Colors.black87),
                                ),
                              ),
                              selected: isSel,
                              selectedColor: AppTheme.primaryGreen,
                              backgroundColor: isDark
                                  ? AppTheme.darkCard
                                  : Colors.white,
                              onSelected: (_) =>
                                  setState(() => _selectedTopic = t),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 12),

                    // 5. Ask a New Question Button
                    if (!isExpertRole)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: SizedBox(
                          width: double.infinity,
                          height: 46,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryGreen,
                              foregroundColor: Colors.white,
                              shape: const StadiumBorder(),
                            ),
                            icon: const Icon(
                              Icons.add_comment_outlined,
                              size: 18,
                            ),
                            label: Text(
                              AppStrings.tr('ask_new_question'),
                              style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            onPressed: () => _showAskQuestionDialog(isDark),
                          ),
                        ),
                      ),

                    // 6. Queries Feed (Fully Translated)
                    ...List.generate(filteredEntries.length, (i) {
                      final q = filteredEntries[i];
                      final int boxIndex = q['_boxIndex'] as int;
                      final bool isMine = q['isMine'] == true;
                      final List replies = List.from(q['replies'] ?? []);
                      final String questionKey =
                          q['id']?.toString() ?? 'idx_$boxIndex';
                      final followUpCtrl = _getFollowUpController(questionKey);

                      return Container(
                        margin: const EdgeInsets.only(bottom: 18),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isDark ? AppTheme.darkCard : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isDark
                                ? Colors.white10
                                : Colors.grey.shade200,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CircleAvatar(
                                  backgroundColor: AppTheme.primaryGreen
                                      .withValues(alpha: 0.2),
                                  child: Text(
                                    q['initials'] ?? 'RP',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.primaryGreen,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        AppStrings.trData(
                                          q['author'] ?? 'Farmer',
                                        ),
                                        style: GoogleFonts.plusJakartaSans(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14.5,
                                        ),
                                      ),
                                      Text(
                                        AppStrings.num(
                                          '${AppStrings.trData(q['location'] ?? '')} • ${q['timeAgo']}',
                                        ),
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 11.5,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: q['hasExpertReply'] == true
                                        ? AppTheme.primaryGreen.withValues(
                                            alpha: 0.15,
                                          )
                                        : Colors.amber.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    q['hasExpertReply'] == true
                                        ? AppStrings.tr('expert_answered_badge')
                                        : AppStrings.tr('awaiting_expert'),
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.bold,
                                      color: q['hasExpertReply'] == true
                                          ? AppTheme.primaryGreen
                                          : Colors.amber,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),

                            if (q['topic'] != null)
                              Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.accentBlue.withValues(
                                    alpha: 0.12,
                                  ),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  AppStrings.trData(q['topic'].toString()),
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.accentBlue,
                                  ),
                                ),
                              ),

                            Text(
                              AppStrings.trData(q['title'] ?? ''),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 15.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              AppStrings.trData(q['description'] ?? ''),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13.5,
                                height: 1.4,
                                color: isDark
                                    ? AppTheme.darkSubtext
                                    : Colors.grey.shade700,
                              ),
                            ),
                            const Divider(height: 24),

                            // Replies List
                            ...replies.map((rep) {
                              final r = Map<String, dynamic>.from(rep as Map);
                              final bool isExp = r['isExpert'] == true;
                              final String prescribedTitle =
                                  (r['prescribedTitle'] ?? '').toString();
                              final List<String> prescribedSteps =
                                  r['prescribedSteps'] != null
                                  ? List<String>.from(r['prescribedSteps'])
                                  : <String>[];

                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: isExp
                                      ? (isDark
                                            ? const Color(0xFF13261E)
                                            : const Color(0xFFF0FDF4))
                                      : (isDark
                                            ? AppTheme.darkInput
                                            : Colors.grey.shade100),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: isExp
                                        ? AppTheme.primaryGreen.withValues(
                                            alpha: 0.35,
                                          )
                                        : Colors.transparent,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Wrap(
                                      alignment: WrapAlignment.spaceBetween,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      spacing: 6,
                                      children: [
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              isExp
                                                  ? Icons.verified_rounded
                                                  : Icons.person_outline,
                                              size: 16,
                                              color: isExp
                                                  ? AppTheme.primaryGreen
                                                  : Colors.grey,
                                            ),
                                            const SizedBox(width: 6),
                                            Flexible(
                                              child: Text(
                                                '${AppStrings.trData(r['author'] ?? '')} (${AppStrings.trData(r['role'] ?? '')})',
                                                style:
                                                    GoogleFonts.plusJakartaSans(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 12.5,
                                                      color: isExp
                                                          ? AppTheme
                                                                .primaryGreen
                                                          : null,
                                                    ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        Text(
                                          AppStrings.num(r['timeAgo'] ?? ''),
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 11,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      AppStrings.trData(r['text'] ?? ''),
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 13,
                                        height: 1.4,
                                      ),
                                    ),

                                    if (isExp &&
                                        prescribedSteps.isNotEmpty) ...[
                                      const SizedBox(height: 12),
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: isDark
                                              ? AppTheme.darkCard
                                              : Colors.white,
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          border: Border.all(
                                            color: AppTheme.primaryGreen
                                                .withValues(alpha: 0.4),
                                          ),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                const Icon(
                                                  Icons.fact_check_outlined,
                                                  size: 16,
                                                  color: AppTheme.primaryGreen,
                                                ),
                                                const SizedBox(width: 6),
                                                Expanded(
                                                  child: Text(
                                                    '${AppStrings.tr('prescribed_checklist_label')}: ${AppStrings.trData(prescribedTitle)}',
                                                    style:
                                                        GoogleFonts.plusJakartaSans(
                                                          fontSize: 11.5,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color: AppTheme
                                                              .primaryGreen,
                                                        ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 8),
                                            ...prescribedSteps.map(
                                              (step) => Padding(
                                                padding: const EdgeInsets.only(
                                                  bottom: 4.0,
                                                ),
                                                child: Row(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    const Text(
                                                      '• ',
                                                      style: TextStyle(
                                                        color: AppTheme
                                                            .primaryGreen,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),
                                                    Expanded(
                                                      child: Text(
                                                        AppStrings.trData(step),
                                                        style:
                                                            GoogleFonts.plusJakartaSans(
                                                              fontSize: 12,
                                                            ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 10),
                                            SizedBox(
                                              width: double.infinity,
                                              height: 36,
                                              child: ElevatedButton.icon(
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor:
                                                      AppTheme.primaryGreen,
                                                  foregroundColor: Colors.white,
                                                  shape: const StadiumBorder(),
                                                  elevation: 0,
                                                ),
                                                icon: const Icon(
                                                  Icons.download_done_rounded,
                                                  size: 16,
                                                ),
                                                label: Text(
                                                  AppStrings.tr(
                                                    'import_to_my_crops',
                                                  ),
                                                  style:
                                                      GoogleFonts.plusJakartaSans(
                                                        fontSize: 12,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                ),
                                                onPressed: () =>
                                                    _importExpertChecklistToMyCrops(
                                                      prescribedTitle,
                                                      prescribedSteps,
                                                    ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              );
                            }),

                            // Role-Based Reply / Lock Footer
                            if (isExpertRole)
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppTheme.primaryGreen,
                                    side: const BorderSide(
                                      color: AppTheme.primaryGreen,
                                    ),
                                    shape: const StadiumBorder(),
                                  ),
                                  icon: const Icon(
                                    Icons.medical_services_outlined,
                                    size: 16,
                                  ),
                                  label: Text(
                                    AppStrings.tr('prescribe_btn'),
                                    style: GoogleFonts.plusJakartaSans(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                  onPressed: () => _showExpertPrescribeSheet(
                                    boxIndex,
                                    q,
                                    isDark,
                                  ),
                                ),
                              )
                            else if (isMine)
                              Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: followUpCtrl,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 13,
                                      ),
                                      decoration: InputDecoration(
                                        hintText: AppStrings.tr(
                                          'your_followup_hint',
                                        ),
                                        hintStyle: GoogleFonts.plusJakartaSans(
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                        isDense: true,
                                        filled: true,
                                        fillColor: isDark
                                            ? AppTheme.darkInput
                                            : Colors.grey.shade100,
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                              horizontal: 14,
                                              vertical: 10,
                                            ),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                          borderSide: BorderSide.none,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  IconButton(
                                    style: IconButton.styleFrom(
                                      backgroundColor: AppTheme.primaryGreen,
                                      foregroundColor: Colors.white,
                                    ),
                                    icon: const Icon(
                                      Icons.send_rounded,
                                      size: 18,
                                    ),
                                    onPressed: () => _postFarmerFollowUp(
                                      boxIndex,
                                      q,
                                      followUpCtrl,
                                    ),
                                  ),
                                ],
                              )
                            else
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? AppTheme.darkInput
                                      : Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  AppStrings.tr('locked_thread_msg'),
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      );
                    }),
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
}

class _ExpertPrescribeSheet extends StatefulWidget {
  final bool isDark;
  final void Function(String title, String diagnosis, List<String> steps)
  onPublish;

  const _ExpertPrescribeSheet({required this.isDark, required this.onPublish});

  @override
  State<_ExpertPrescribeSheet> createState() => _ExpertPrescribeSheetState();
}

class _ExpertPrescribeSheetState extends State<_ExpertPrescribeSheet> {
  final _diagnosisCtrl = TextEditingController();
  late final TextEditingController _checklistTitleCtrl;
  late final List<TextEditingController> _taskCtrls;

  @override
  void initState() {
    super.initState();
    _checklistTitleCtrl = TextEditingController(
      text: AppStrings.trData('Organic Soil Conversion Plan (Dr. Meera)'),
    );
    _taskCtrls = [
      TextEditingController(
        text: AppStrings.trData(
          'Day 1 (9:00 AM): Collect soil sample for baseline pH & organic carbon test',
        ),
      ),
      TextEditingController(
        text: AppStrings.trData(
          'Day 5 (Morning): Apply 2 tonnes enriched vermicompost + 5kg Trichoderma',
        ),
      ),
      TextEditingController(
        text: AppStrings.trData(
          'Day 15: Sow Sunhemp / Dhaincha green manure cover crop before main sowing',
        ),
      ),
    ];
  }

  @override
  void dispose() {
    _diagnosisCtrl.dispose();
    _checklistTitleCtrl.dispose();
    for (final ctrl in _taskCtrls) {
      ctrl.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.verified_rounded,
                  color: AppTheme.primaryGreen,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    AppStrings.tr('expert_console_title'),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppTheme.darkText : AppTheme.lightText,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _diagnosisCtrl,
              maxLines: 2,
              style: GoogleFonts.plusJakartaSans(fontSize: 13.5),
              decoration: InputDecoration(
                hintText: AppStrings.tr('diagnosis_hint'),
                filled: true,
                fillColor: isDark ? AppTheme.darkInput : AppTheme.lightInput,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              AppStrings.tr('checklist_title_label'),
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _checklistTitleCtrl,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
              ),
              decoration: InputDecoration(
                prefixIcon: const Icon(
                  Icons.lock_outline,
                  size: 18,
                  color: AppTheme.primaryGreen,
                ),
                filled: true,
                fillColor: isDark ? AppTheme.darkInput : AppTheme.lightInput,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              AppStrings.tr('checklist_tasks_label'),
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            ...List.generate(_taskCtrls.length, (idx) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppTheme.primaryGreen.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        AppStrings.num('${idx + 1}'),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryGreen,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _taskCtrls[idx],
                        style: GoogleFonts.plusJakartaSans(fontSize: 13),
                        decoration: InputDecoration(
                          hintText: AppStrings.tr('new_step_hint'),
                          isDense: true,
                          filled: true,
                          fillColor: isDark
                              ? AppTheme.darkInput
                              : AppTheme.lightInput,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    IconButton(
                      icon: const Icon(
                        Icons.close_rounded,
                        color: Colors.redAccent,
                        size: 18,
                      ),
                      visualDensity: VisualDensity.compact,
                      tooltip: AppStrings.tr('delete_step'),
                      onPressed: () {
                        setState(() {
                          final removed = _taskCtrls.removeAt(idx);
                          removed.dispose();
                        });
                      },
                    ),
                  ],
                ),
              );
            }),
            TextButton.icon(
              style: TextButton.styleFrom(padding: EdgeInsets.zero),
              onPressed: () {
                setState(() {
                  _taskCtrls.add(TextEditingController());
                });
              },
              icon: const Icon(
                Icons.add_circle_outline_rounded,
                size: 18,
                color: AppTheme.accentBlue,
              ),
              label: Text(
                AppStrings.tr('add_step_btn'),
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.accentBlue,
                ),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryGreen,
                  foregroundColor: Colors.white,
                  shape: const StadiumBorder(),
                ),
                icon: const Icon(Icons.send_rounded, size: 18),
                label: Text(
                  AppStrings.tr('publish_solution_btn'),
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                onPressed: () {
                  final steps = _taskCtrls
                      .map((c) => c.text.trim())
                      .where((s) => s.isNotEmpty)
                      .toList();
                  final title = _checklistTitleCtrl.text.trim();
                  final diagnosis = _diagnosisCtrl.text.trim();
                  Navigator.pop(context);
                  widget.onPublish(title, diagnosis, steps);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AskQuestionSheet extends StatefulWidget {
  final bool isDark;
  final List<String> topics;
  final void Function(String topic, String title, String description) onSubmit;

  const _AskQuestionSheet({
    required this.isDark,
    required this.topics,
    required this.onSubmit,
  });

  @override
  State<_AskQuestionSheet> createState() => _AskQuestionSheetState();
}

class _AskQuestionSheetState extends State<_AskQuestionSheet> {
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String _chosenTopic = 'Soil health';

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.tr('ask_new_question'),
              style: GoogleFonts.plusJakartaSans(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: isDark ? AppTheme.darkText : AppTheme.lightText,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.primaryGreen.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppTheme.primaryGreen.withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        size: 16,
                        color: AppTheme.primaryGreen,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        AppStrings.tr('posting_rules_title'),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryGreen,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    AppStrings.tr('posting_rules_body'),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11.5,
                      height: 1.4,
                      color: isDark
                          ? AppTheme.darkSubtext
                          : Colors.grey.shade800,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              AppStrings.tr('select_topic'),
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12.5,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: widget.topics.map((t) {
                final isSel = _chosenTopic == t;
                return ChoiceChip(
                  label: Text(
                    AppStrings.trData(t),
                    style: const TextStyle(fontSize: 11.5),
                  ),
                  selected: isSel,
                  selectedColor: AppTheme.primaryGreen,
                  labelStyle: TextStyle(color: isSel ? Colors.white : null),
                  onSelected: (_) => setState(() => _chosenTopic = t),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _titleCtrl,
              decoration: InputDecoration(
                hintText: AppStrings.tr('q_title_hint'),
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
              controller: _descCtrl,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: AppStrings.tr('q_desc_hint'),
                filled: true,
                fillColor: isDark ? AppTheme.darkInput : AppTheme.lightInput,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryGreen,
                  foregroundColor: Colors.white,
                  shape: const StadiumBorder(),
                ),
                onPressed: () {
                  final title = _titleCtrl.text.trim();
                  if (title.isNotEmpty) {
                    final desc = _descCtrl.text.trim();
                    Navigator.pop(context);
                    widget.onSubmit(_chosenTopic, title, desc);
                  }
                },
                child: Text(
                  AppStrings.tr('submit_query_btn'),
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
