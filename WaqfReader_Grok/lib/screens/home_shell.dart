import 'package:flutter/material.dart';

import '../data/sample_data.dart';
import '../theme/app_theme.dart';
import '../widgets/display_settings_sheet.dart';
import '../widgets/onboarding_tutorial.dart';
import 'index_screen.dart';
import 'mushaf_screen.dart';
import 'my_mushaf_screen.dart';
import 'review_screen.dart';
import 'stats_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, this.autoShowOnboarding});

  /// Overrides automatic first-launch onboarding display (useful in widget tests).
  final bool? autoShowOnboarding;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  final ReaderController _controller = ReaderController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final GlobalKey _surahChipKey = GlobalKey();
  final GlobalKey _settingsActionsKey = GlobalKey();
  final GlobalKey _filterBarKey = GlobalKey();
  final GlobalKey _readingAreaKey = GlobalKey();
  final GlobalKey _bottomNavKey = GlobalKey();

  bool _onboardingPrompted = false;
  int? _spotlightStep;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_maybeAutoShowOnboarding);
    _controller.bootstrap(initialSurah: 1);
  }

  @override
  void dispose() {
    _controller.removeListener(_maybeAutoShowOnboarding);
    _controller.dispose();
    super.dispose();
  }

  void _maybeAutoShowOnboarding() {
    if (_onboardingPrompted || _controller.loadState != ReaderLoadState.ready) {
      return;
    }
    _onboardingPrompted = true;
    final shouldAutoShow =
        widget.autoShowOnboarding ?? !ReaderController.isRunningInWidgetTest();
    if (!shouldAutoShow || _controller.onboardingSeen) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _openTutorial();
      }
    });
  }

  Future<void> _openTutorial() async {
    final action = await showOnboardingTutorialDialog(context, _controller);
    if (!mounted) return;
    if (action == OnboardingAction.startSpotlightTour) {
      _startSpotlightTour();
    }
  }

  void _startSpotlightTour() {
    _controller.closeStopDock();
    _controller.setTab(0);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() => _spotlightStep = 0);
      }
    });
  }

  List<SpotlightStepSpec> _buildSpotlightSteps() => <SpotlightStepSpec>[
        SpotlightStepSpec(
          targetKey: _surahChipKey,
          title: '١. فهرس السور والبحث السريع',
          description:
              'اضغط هنا لفتح فهرس السور الكامل (١١٤ سورة) والبحث باسم السورة أو رقمها.',
        ),
        SpotlightStepSpec(
          targetKey: _filterBarKey,
          title: '٢. تصفية الوقوف واختيار العالم',
          description:
              'اختر إمامًا محددًا (كالداني أو السجاوندي أو الأشموني) أو أخفِ وقوف المصحف المعتادة لإبراز الوقوف الإضافية.',
        ),
        SpotlightStepSpec(
          targetKey: _readingAreaKey,
          maxTargetHeight: 190,
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          title: '٣. رموز الوقف والتمثيل اللوني',
          description:
              'انقر أي دائرة وقف بعد الكلمة لتلوين مقطع الوقف (ذهبي) والابتداء (أخضر) وعرض المعاني وأقوال العلماء والصفحات المصوّرة.',
        ),
        SpotlightStepSpec(
          targetKey: _settingsActionsKey,
          title: '٤. ألوان القراءات والقائمة الإضافية',
          description:
              'غيّر لون تمييز كلمات القراءات وحجم خط المصحف، أو افتح الإحصائيات وأعد تشغيل الجولة التعريفية من القائمة (⋮).',
        ),
        SpotlightStepSpec(
          targetKey: _bottomNavKey,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          title: '٥. مصحف الوقوف · «مصحفي» · المراجعة والإبلاغ',
          description:
              'تنقّل بين مصحف الدراسة، و«مصحفي» العثماني (٦٠٤ صفحات)، وتبويب «مراجعة» لمتابعة المواضع المُبلّغ عنها وتدقيقها.',
        ),
      ];

  void _openDrawer() {
    _scaffoldKey.currentState?.openDrawer();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final dockOpen = _controller.stopDockOpen;
        final tourActive = _spotlightStep != null;
        return PopScope(
          // Android back / edge swipe: close spotlight or dock first, don't exit the app.
          canPop: !dockOpen && !tourActive,
          onPopInvoked: (didPop) {
            if (didPop) return;
            if (_spotlightStep != null) {
              setState(() => _spotlightStep = null);
            } else if (_controller.stopDockOpen) {
              _controller.closeStopDock();
            }
          },
          child: Stack(
            children: [
              Scaffold(
                key: _scaffoldKey,
                drawer: IndexDrawer(
                  controller: _controller,
                  onSurahSelected: () {
                    if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
                      Navigator.of(context).pop();
                    }
                  },
                ),
                backgroundColor: AppColors.parchment,
                body: Column(
                  children: [
                    SafeArea(
                      bottom: false,
                      child: _TopBar(
                        controller: _controller,
                        onOpenDrawer: _openDrawer,
                        onOpenTutorial: _openTutorial,
                        onStartSpotlightTour: _startSpotlightTour,
                        surahChipKey: _surahChipKey,
                        settingsActionsKey: _settingsActionsKey,
                      ),
                    ),
                    Expanded(
                      child: _Body(
                        controller: _controller,
                        filterBarKey: _filterBarKey,
                        readingAreaKey: _readingAreaKey,
                      ),
                    ),
                    _BottomNav(
                      key: _bottomNavKey,
                      controller: _controller,
                    ),
                  ],
                ),
              ),
              if (_spotlightStep != null)
                SpotlightTourOverlay(
                  steps: _buildSpotlightSteps(),
                  stepIndex: _spotlightStep!,
                  onNext: () => setState(() {
                    _spotlightStep = _spotlightStep! + 1;
                  }),
                  onPrev: () => setState(() {
                    _spotlightStep = (_spotlightStep! - 1).clamp(0, 99);
                  }),
                  onClose: () => setState(() => _spotlightStep = null),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.controller,
    this.filterBarKey,
    this.readingAreaKey,
  });

  final ReaderController controller;
  final Key? filterBarKey;
  final Key? readingAreaKey;

  @override
  Widget build(BuildContext context) {
    switch (controller.loadState) {
      case ReaderLoadState.loading:
        return const Center(
          child: CircularProgressIndicator(color: AppColors.forest),
        );
      case ReaderLoadState.error:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  controller.loadError ?? 'تعذّر التحميل',
                  textAlign: TextAlign.center,
                  style: AppText.ui(size: 16, color: AppColors.forestDeep),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => controller.bootstrap(initialSurah: 1),
                  child: const Text('إعادة المحاولة'),
                ),
              ],
            ),
          ),
        );
      case ReaderLoadState.ready:
        final stackIndex = controller.tab.clamp(0, 2);
        return IndexedStack(
          index: stackIndex,
          children: [
            MushafScreen(
              controller: controller,
              filterBarKey: filterBarKey,
              readingAreaKey: readingAreaKey,
            ),
            MyMushafScreen(controller: controller),
            ReviewScreen(controller: controller),
          ],
        );
    }
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.controller,
    required this.onOpenDrawer,
    required this.onOpenTutorial,
    required this.onStartSpotlightTour,
    this.surahChipKey,
    this.settingsActionsKey,
  });

  final ReaderController controller;
  final VoidCallback onOpenDrawer;
  final VoidCallback onOpenTutorial;
  final VoidCallback onStartSpotlightTour;
  final Key? surahChipKey;
  final Key? settingsActionsKey;

  @override
  Widget build(BuildContext context) {
    // Surah name gets the width; title floats centered and yields when names are long.
    return Material(
      color: AppColors.parchment,
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        child: SizedBox(
          height: 48,
          child: Stack(
            alignment: Alignment.center,
            children: [
              IgnorePointer(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 92),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'وقف وابتداء',
                      maxLines: 1,
                      style: AppText.ui(
                        size: 18,
                        weight: FontWeight.w800,
                        color: AppColors.forestDeep.withOpacity(0.88),
                        height: 1.2,
                      ),
                    ),
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: _SurahChip(
                        key: surahChipKey,
                        controller: controller,
                        onTap: onOpenDrawer,
                      ),
                    ),
                  ),
                  Row(
                    key: settingsActionsKey,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        key: const ValueKey<String>('display-settings-btn'),
                        tooltip: 'إعدادات العرض والألوان',
                        onPressed: () =>
                            showDisplaySettingsSheet(context, controller),
                        icon: const Icon(
                          Icons.tune_rounded,
                          color: AppColors.forestDeep,
                        ),
                      ),
                      _OverflowMenu(
                        controller: controller,
                        onOpenTutorial: onOpenTutorial,
                        onStartSpotlightTour: onStartSpotlightTour,
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SurahChip extends StatelessWidget {
  const _SurahChip({
    super.key,
    required this.controller,
    required this.onTap,
  });

  final ReaderController controller;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isMyMushaf = controller.tab == 1;
    final pageSurah = isMyMushaf
        ? controller.mushafPageInfo(controller.currentMushafPage)?.ranges.firstOrNull?.surah
        : null;
    final raw = isMyMushaf
        ? (pageSurah != null ? controller.surahNameForNumber(pageSurah) : 'مصحفي')
        : controller.currentSurahName;
    final name = raw.isEmpty
        ? '…'
        : raw.replaceFirst(RegExp(r'^سورة\s*'), '');

    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 4),
      child: Tooltip(
        message: 'عرض وقوف $name',
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(6),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.menu_book,
                  size: 18,
                  color: AppColors.forestDeep,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    name,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.ui(
                      size: 14,
                      weight: FontWeight.w700,
                      color: AppColors.forestDeep,
                      height: 1.1,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OverflowMenu extends StatelessWidget {
  const _OverflowMenu({
    required this.controller,
    required this.onOpenTutorial,
    required this.onStartSpotlightTour,
  });

  final ReaderController controller;
  final VoidCallback onOpenTutorial;
  final VoidCallback onStartSpotlightTour;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      key: const ValueKey<String>('overflow-menu-btn'),
      tooltip: 'المزيد',
      icon: const Icon(Icons.more_vert, color: AppColors.forestDeep),
      onSelected: (value) {
        if (value == 'tutorial') {
          onOpenTutorial();
        } else if (value == 'spotlight') {
          onStartSpotlightTour();
        } else if (value == 'colors') {
          showDisplaySettingsSheet(context, controller);
        } else if (value == 'size') {
          _showSizeDialog(context);
        } else if (value == 'legend') {
          _showLegend(context);
        } else if (value == 'stats') {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => StopStatsScreen(controller: controller),
            ),
          );
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'tutorial',
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.school_outlined,
                size: 19,
                color: AppColors.forestDeep,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'جولة تعريفية وطريقة الاستخدام',
                  style: AppText.ui(size: 15),
                ),
              ),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'spotlight',
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.touch_app_outlined,
                size: 19,
                color: AppColors.forestDeep,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'جولة تفاعلية على الشاشة',
                  style: AppText.ui(size: 15),
                ),
              ),
            ],
          ),
        ),
        const PopupMenuDivider(),
        PopupMenuItem(
          value: 'colors',
          child: Text('ألوان القراءات والعرض', style: AppText.ui(size: 15)),
        ),
        PopupMenuItem(
          value: 'stats',
          child: Text('إحصائيات الوقوف', style: AppText.ui(size: 15)),
        ),
        PopupMenuItem(
          value: 'size',
          child: Text('حجم الخط', style: AppText.ui(size: 15)),
        ),
        PopupMenuItem(
          value: 'legend',
          child: Text('رموز الوقف', style: AppText.ui(size: 15)),
        ),
      ],
    );
  }

  void _showSizeDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('حجم خط المصحف'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final option in const <(double, String)>[
                (22, 'صغير'),
                (26, 'متوسط'),
                (32, 'كبير'),
              ])
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(option.$2, style: AppText.ui(size: 16)),
                  trailing: controller.quranSize == option.$1
                      ? const Icon(Icons.check, color: AppColors.forest)
                      : null,
                  onTap: () {
                    controller.setQuranSize(option.$1);
                    Navigator.of(dialogContext).pop();
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  void _showLegend(BuildContext context) {
    const rows = <(String, String)>[
      ('ط', 'تام — يحسن الوقف والابتداء بما بعده'),
      ('ج', 'جائز — يجوز الوقف والوصل'),
      ('لا', 'لا تقف — الوصل لازم'),
      ('ز', 'مجوّز — الوقف ممكن والوصل أرجح'),
      ('ص', 'صالح / مرخّص — يجوز الوقف لضرورة، والوصل أولى'),
      ('؟', 'غير محسوم — لا حكم في هذه العيّنة'),
    ];
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('رموز الوقف'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final row in rows)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 36,
                        child: Text(
                          row.$1,
                          textAlign: TextAlign.center,
                          style: AppText.ui(
                            size: 18,
                            weight: FontWeight.w800,
                            color: AppColors.forest,
                            height: 1.2,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          row.$2,
                          style: AppText.ui(size: 14),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(
                'إغلاق',
                style: AppText.ui(
                  color: AppColors.forest,
                  weight: FontWeight.w700,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({super.key, required this.controller});

  final ReaderController controller;

  @override
  Widget build(BuildContext context) {
    final dark = controller.stopDockOpen && controller.panelDark;
    final bg = dark ? AppColors.sheet : AppColors.parchment;
    final line = dark ? AppColors.sheetLine : AppColors.hairline;
    final selected = dark ? AppColors.goldSoft : AppColors.forest;
    final muted = dark ? AppColors.sheetMuted : AppColors.navMuted;
    final indicator =
        dark ? AppColors.sheetRaised : AppColors.chipFill;
    final navIndex = controller.tab.clamp(0, 2);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: bg,
        border: Border(top: BorderSide(color: line)),
      ),
      child: SafeArea(
        top: false,
        child: NavigationBarTheme(
          data: NavigationBarThemeData(
            backgroundColor: bg,
            surfaceTintColor: Colors.transparent,
            indicatorColor: indicator,
            height: 68,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            iconTheme: WidgetStateProperty.resolveWith((states) {
              final on = states.contains(WidgetState.selected);
              return IconThemeData(
                color: on ? selected : muted,
                size: 24,
              );
            }),
            labelTextStyle: WidgetStateProperty.resolveWith((states) {
              final on = states.contains(WidgetState.selected);
              return AppText.ui(
                size: 12,
                weight: on ? FontWeight.w700 : FontWeight.w500,
                color: on ? selected : muted,
                height: 1.2,
              );
            }),
          ),
          child: NavigationBar(
            backgroundColor: bg,
            surfaceTintColor: Colors.transparent,
            indicatorColor: indicator,
            selectedIndex: navIndex,
            onDestinationSelected: controller.setTab,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.menu_book_outlined),
                selectedIcon: Icon(Icons.menu_book),
                label: 'مصحف',
              ),
              NavigationDestination(
                icon: Icon(Icons.auto_stories_outlined),
                selectedIcon: Icon(Icons.auto_stories),
                label: 'مصحفي',
              ),
              NavigationDestination(
                icon: Icon(Icons.check_circle_outline),
                selectedIcon: Icon(Icons.check_circle),
                label: 'مراجعة',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
