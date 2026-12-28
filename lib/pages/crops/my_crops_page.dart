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
import '../expert_help/expert_help_page.dart';

class MyCropsPage extends StatefulWidget {
  const MyCropsPage({super.key});

  @override
  State<MyCropsPage> createState() => _MyCropsPageState();
}

class _MyCropsPageState extends State<MyCropsPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late final Box _myCropsBox;

  @override
  void initState() {
    super.initState();
    _myCropsBox = Hive.box(LocalDbService.myCropsBoxName);
  }

  bool _isSowingTask(Map task) {
    final String titleLower = (task['title'] ?? '')
        .toString()
        .toLowerCase()
        .trim();
    return task['isSowing'] == true ||
        titleLower.startsWith('sow ') ||
        titleLower.startsWith('sowing ') ||
        titleLower.startsWith('transplant');
  }

  void _toggleTask(int cropIndex, int taskIndex, Map<String, dynamic> crop) {
    final updatedCrop = Map<String, dynamic>.from(crop);
    final tasks = List<Map<String, dynamic>>.from(
      (updatedCrop['tasks'] as List).map(
        (e) => Map<String, dynamic>.from(e as Map),
      ),
    );

    final bool newDoneState = !(tasks[taskIndex]['done'] == true);
    tasks[taskIndex]['done'] = newDoneState;

    final nowFormatted = DateFormat('d MMM yyyy, h:mm a')
        .format(DateTime.now());

    if (newDoneState) {
      tasks[taskIndex]['completedAt'] = nowFormatted;
    } else {
      tasks[taskIndex]['completedAt'] = null;
    }

    if (_isSowingTask(tasks[taskIndex])) {
      updatedCrop['sownDate'] = newDoneState ? nowFormatted : null;
    }

    updatedCrop['tasks'] = tasks;
    _myCropsBox.putAt(cropIndex, updatedCrop);
    setState(() {});
  }

  void _deleteTask(int cropIndex, int taskIndex, Map<String, dynamic> crop) {
    final updatedCrop = Map<String, dynamic>.from(crop);
    final tasks = List<Map<String, dynamic>>.from(
      (updatedCrop['tasks'] as List).map(
        (e) => Map<String, dynamic>.from(e as Map),
      ),
    );

    final removed = tasks.removeAt(taskIndex);
    if (_isSowingTask(removed)) {
      updatedCrop['sownDate'] = null;
    }

    updatedCrop['tasks'] = tasks;
    _myCropsBox.putAt(cropIndex, updatedCrop);
    setState(() {});
  }

  void _showAddTaskDialog(
    int cropIndex,
    Map<String, dynamic> crop,
    bool isDark,
  ) {
    showDialog(
      context: context,
      builder: (_) => _AddTaskDialog(
        isDark: isDark,
        onAdd: (title, markAsSowingStep) {
          final updatedCrop = Map<String, dynamic>.from(crop);
          final tasks = List<Map<String, dynamic>>.from(
            (updatedCrop['tasks'] as List? ?? []).map(
              (e) => Map<String, dynamic>.from(e as Map),
            ),
          );

          tasks.add({
            'title': title,
            'done': false,
            'isSowing': markAsSowingStep,
            'completedAt': null,
          });
          updatedCrop['tasks'] = tasks;
          _myCropsBox.putAt(cropIndex, updatedCrop);
          setState(() {});
        },
      ),
    );
  }

  void _showAddManualCropSheet(bool isDark) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppTheme.darkCard : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _AddManualCropSheet(
        isDark: isDark,
        onCreate: (cropData) {
          _myCropsBox.add(cropData);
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
              AppStrings.tr('my_crops'),
              style: GoogleFonts.plusJakartaSans(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.black : Colors.white,
              ),
            ),
          ),
          drawer: const MyAppDrawer(selectedItem: 'My Crops'),
          bottomNavigationBar: const AppBottomNav(currentIndex: 1),
          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: AppTheme.primaryGreen,
            icon: const Icon(Icons.add, color: Colors.white),
            label: Text(
              AppStrings.tr('add_crop_btn'),
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            onPressed: () => _showAddManualCropSheet(isDark),
          ),
          body: ValueListenableBuilder(
            valueListenable: _myCropsBox.listenable(),
            builder: (context, Box box, _) {
              if (box.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.checklist_rounded,
                          size: 68,
                          color: AppTheme.primaryGreen.withValues(alpha: 0.5),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          AppStrings.tr('no_crops_title'),
                          textAlign: TextAlign.center,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: isDark
                                ? AppTheme.darkText
                                : AppTheme.lightText,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          AppStrings.tr('no_crops_sub'),
                          textAlign: TextAlign.center,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13.5,
                            color: isDark
                                ? AppTheme.darkSubtext
                                : Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 80),
                itemCount: box.length,
                itemBuilder: (context, index) {
                  final crop = Map<String, dynamic>.from(
                    box.getAt(index) as Map,
                  );
                  final tasks = List<Map<String, dynamic>>.from(
                    (crop['tasks'] as List? ?? []).map(
                      (e) => Map<String, dynamic>.from(e as Map),
                    ),
                  );

                  final int completedCount = tasks
                      .where((t) => t['done'] == true)
                      .length;
                  final double progress = tasks.isEmpty
                      ? 0.0
                      : completedCount / tasks.length;
                  final bool isCurated = crop['isCuratedByExpert'] == true;
                  final String? sownDate = crop['sownDate'];
                  final String? acres = crop['acres'];

                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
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
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 14, 10, 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryGreen.withValues(
                                    alpha: 0.15,
                                  ),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.eco,
                                  color: AppTheme.primaryGreen,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      AppStrings.trData(crop['name'] ?? 'Crop'),
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: isDark
                                            ? AppTheme.darkText
                                            : AppTheme.lightText,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Wrap(
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      spacing: 6,
                                      runSpacing: 4,
                                      children: [
                                        Text(
                                          acres != null
                                              ? AppStrings.num(
                                                  '$acres ${AppStrings.tr('acres_word')}',
                                                )
                                              : AppStrings.tr('area_not_spec'),
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 12,
                                            color: isDark
                                                ? AppTheme.darkSubtext
                                                : Colors.grey.shade600,
                                          ),
                                        ),
                                        const Text(
                                          '•',
                                          style: TextStyle(color: Colors.grey),
                                        ),
                                        if (sownDate != null)
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(
                                                Icons.check_circle,
                                                size: 13,
                                                color: AppTheme.primaryGreen,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                '${AppStrings.tr('sown')}: ${AppStrings.num(sownDate)}',
                                                style:
                                                    GoogleFonts.plusJakartaSans(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color:
                                                          AppTheme.primaryGreen,
                                                    ),
                                              ),
                                            ],
                                          )
                                        else
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(
                                                Icons.schedule,
                                                size: 13,
                                                color: Colors.orange,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                AppStrings.tr(
                                                  'status_sowing_pending',
                                                ),
                                                style:
                                                    GoogleFonts.plusJakartaSans(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: Colors.orange,
                                                    ),
                                              ),
                                            ],
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: Colors.redAccent,
                                  size: 20,
                                ),
                                tooltip: AppStrings.tr('delete_crop_checklist'),
                                onPressed: () => box.deleteAt(index),
                              ),
                            ],
                          ),
                        ),

                        if (isCurated)
                          Container(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xFF13221C)
                                  : const Color(0xFFF0FDF4),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppTheme.primaryGreen.withValues(
                                  alpha: 0.3,
                                ),
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.verified_user_rounded,
                                  color: AppTheme.primaryGreen,
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    AppStrings.tr('curated_banner'),
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11.5,
                                      height: 1.35,
                                      color: isDark
                                          ? Colors.white70
                                          : Colors.grey.shade800,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                InkWell(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => const ExpertHelpPage(),
                                      ),
                                    );
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppTheme.primaryGreen,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      AppStrings.tr('ask_expert'),
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 10.5,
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
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 6,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    AppStrings.tr('checklist_progress'),
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: isDark
                                          ? AppTheme.darkSubtext
                                          : Colors.grey.shade700,
                                    ),
                                  ),
                                  Text(
                                    AppStrings.num(
                                      '$completedCount / ${tasks.length} ${AppStrings.tr('done_word')} (${(progress * 100).toInt()}%)',
                                    ),
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.primaryGreen,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: progress,
                                  minHeight: 6,
                                  backgroundColor: isDark
                                      ? AppTheme.darkInput
                                      : Colors.grey.shade200,
                                  valueColor:
                                      const AlwaysStoppedAnimation<Color>(
                                        AppTheme.primaryGreen,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const Divider(height: 16),

                        if (tasks.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            child: Text(
                              AppStrings.tr('empty_checklist_hint'),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12.5,
                                color: Colors.grey,
                              ),
                            ),
                          )
                        else
                          ...List.generate(tasks.length, (taskIdx) {
                            final task = tasks[taskIdx];
                            final bool isDone = task['done'] == true;
                            final bool isSowing = task['isSowing'] == true;
                            final String? completedAt = task['completedAt'];

                            return InkWell(
                              onTap: () => _toggleTask(index, taskIdx, crop),
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(14, 6, 8, 6),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Icon(
                                      isDone
                                          ? Icons.check_circle_rounded
                                          : Icons
                                                .radio_button_unchecked_rounded,
                                      color: isDone
                                          ? AppTheme.primaryGreen
                                          : Colors.grey,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            AppStrings.trData(
                                              task['title'] ?? '',
                                            ),
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 13.5,
                                              color: isDone
                                                  ? (isDark
                                                        ? Colors.white38
                                                        : Colors.grey.shade400)
                                                  : (isDark
                                                        ? AppTheme.darkText
                                                        : AppTheme.lightText),
                                              decoration: isDone
                                                  ? TextDecoration.lineThrough
                                                  : TextDecoration.none,
                                            ),
                                          ),
                                          if (isDone && completedAt != null)
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                top: 2.0,
                                              ),
                                              child: Text(
                                                '${AppStrings.tr('done_on')} ${AppStrings.num(completedAt)}',
                                                style:
                                                    GoogleFonts.plusJakartaSans(
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color:
                                                          AppTheme.primaryGreen,
                                                    ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    if (isSowing)
                                      Container(
                                        margin: const EdgeInsets.only(left: 6),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isDone
                                              ? AppTheme.primaryGreen
                                                    .withValues(alpha: 0.15)
                                              : Colors.orange.withValues(
                                                  alpha: 0.15,
                                                ),
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                        ),
                                        child: Text(
                                          isDone
                                              ? AppStrings.tr('sown_badge')
                                              : AppStrings.tr('sown_step'),
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.bold,
                                            color: isDone
                                                ? AppTheme.primaryGreen
                                                : Colors.orange,
                                          ),
                                        ),
                                      ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.close_rounded,
                                        size: 17,
                                        color: Colors.grey,
                                      ),
                                      visualDensity: VisualDensity.compact,
                                      tooltip: AppStrings.tr('remove_task'),
                                      onPressed: () =>
                                          _deleteTask(index, taskIdx, crop),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),

                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                          child: TextButton.icon(
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                            ),
                            onPressed: () =>
                                _showAddTaskDialog(index, crop, isDark),
                            icon: const Icon(
                              Icons.add_task_rounded,
                              size: 16,
                              color: AppTheme.accentBlue,
                            ),
                            label: Text(
                              AppStrings.tr('add_custom_item'),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.accentBlue,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
        );
      },
    );
  }
}

class _AddTaskDialog extends StatefulWidget {
  final bool isDark;
  final void Function(String title, bool markAsSowingStep) onAdd;

  const _AddTaskDialog({required this.isDark, required this.onAdd});

  @override
  State<_AddTaskDialog> createState() => _AddTaskDialogState();
}

class _AddTaskDialogState extends State<_AddTaskDialog> {
  final _taskCtrl = TextEditingController();
  bool _markAsSowingStep = false;

  @override
  void dispose() {
    _taskCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    return AlertDialog(
      backgroundColor: isDark ? AppTheme.darkCard : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: Text(
        AppStrings.tr('add_custom_item'),
        style: GoogleFonts.plusJakartaSans(
          fontSize: 17,
          fontWeight: FontWeight.bold,
          color: isDark ? AppTheme.darkText : AppTheme.lightText,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _taskCtrl,
            autofocus: true,
            style: GoogleFonts.plusJakartaSans(
              color: isDark ? AppTheme.darkText : AppTheme.lightText,
            ),
            decoration: InputDecoration(
              hintText: AppStrings.tr('task_hint'),
              hintStyle: GoogleFonts.plusJakartaSans(
                color: Colors.grey,
                fontSize: 13,
              ),
              filled: true,
              fillColor: isDark ? AppTheme.darkInput : AppTheme.lightInput,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 10),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            activeColor: AppTheme.primaryGreen,
            title: Text(
              '${AppStrings.tr('mark_sowing_milestone')} (${AppStrings.tr('sown_step')})',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12.5,
                color: isDark ? AppTheme.darkSubtext : Colors.grey.shade700,
              ),
            ),
            value: _markAsSowingStep,
            onChanged: (val) =>
                setState(() => _markAsSowingStep = val ?? false),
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
            final title = _taskCtrl.text.trim();
            if (title.isNotEmpty) {
              Navigator.pop(context);
              widget.onAdd(title, _markAsSowingStep);
            }
          },
          child: Text(
            AppStrings.tr('add_btn'),
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}

class _AddManualCropSheet extends StatefulWidget {
  final bool isDark;
  final void Function(Map<String, dynamic> cropData) onCreate;

  const _AddManualCropSheet({required this.isDark, required this.onCreate});

  @override
  State<_AddManualCropSheet> createState() => _AddManualCropSheetState();
}

class _AddManualCropSheetState extends State<_AddManualCropSheet> {
  final _nameCtrl = TextEditingController();
  final _varietyCtrl = TextEditingController();
  final _acresCtrl = TextEditingController();
  final _firstTaskCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _varietyCtrl.dispose();
    _acresCtrl.dispose();
    _firstTaskCtrl.dispose();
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
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.tr('add_sown_crop_title'),
              style: GoogleFonts.plusJakartaSans(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: isDark ? AppTheme.darkText : AppTheme.lightText,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _nameCtrl,
              style: GoogleFonts.plusJakartaSans(
                color: isDark ? AppTheme.darkText : AppTheme.lightText,
              ),
              decoration: InputDecoration(
                hintText: AppStrings.tr('crop_name_hint'),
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
              controller: _varietyCtrl,
              style: GoogleFonts.plusJakartaSans(
                color: isDark ? AppTheme.darkText : AppTheme.lightText,
              ),
              decoration: InputDecoration(
                hintText: AppStrings.tr('variety_hint'),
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
              controller: _acresCtrl,
              keyboardType: TextInputType.number,
              style: GoogleFonts.plusJakartaSans(
                color: isDark ? AppTheme.darkText : AppTheme.lightText,
              ),
              decoration: InputDecoration(
                hintText: AppStrings.tr('area_hint'),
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
              controller: _firstTaskCtrl,
              style: GoogleFonts.plusJakartaSans(
                color: isDark ? AppTheme.darkText : AppTheme.lightText,
              ),
              decoration: InputDecoration(
                hintText: AppStrings.tr('optional_first_task'),
                filled: true,
                fillColor: isDark ? AppTheme.darkInput : AppTheme.lightInput,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 20),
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
                  if (_nameCtrl.text.trim().isNotEmpty) {
                    final acres = _acresCtrl.text.trim();
                    final firstTask = _firstTaskCtrl.text.trim();
                    final List<Map<String, dynamic>> initialTasks =
                        firstTask.isNotEmpty
                        ? [
                            {
                              'title': firstTask,
                              'done': false,
                              'isSowing': firstTask.toLowerCase().contains(
                                'sow',
                              ),
                              'completedAt': null,
                            },
                          ]
                        : [];

                    final data = {
                      'name': _nameCtrl.text.trim(),
                      'variety': _varietyCtrl.text.trim().isEmpty
                          ? 'Custom'
                          : _varietyCtrl.text.trim(),
                      'acres': acres.isEmpty ? null : acres,
                      'sownDate': null,
                      'isCuratedByExpert': false,
                      'tasks': initialTasks,
                    };
                    Navigator.pop(context);
                    widget.onCreate(data);
                  }
                },
                child: Text(
                  AppStrings.tr('create_checklist_btn'),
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
