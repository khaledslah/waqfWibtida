import 'dart:math' as math;
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';

import '../data/sample_data.dart';
import '../models/waqf_models.dart';
import '../screens/mushaf_screen.dart';
import '../theme/app_theme.dart';
import 'stop_badge.dart';

/// Outcome returned when the welcome onboarding modal closes.
enum OnboardingAction {
  dismissed,
  startSpotlightTour,
}

/// Shows the 5-slide illustrated welcome tutorial dialog and records that the
/// user has seen onboarding.
Future<OnboardingAction> showOnboardingTutorialDialog(
  BuildContext context,
  ReaderController controller,
) async {
  final result = await showDialog<OnboardingAction>(
    context: context,
    barrierDismissible: true,
    barrierColor: const Color(0xAA0D1A13),
    builder: (dialogContext) {
      return OnboardingTutorialDialog(controller: controller);
    },
  );
  await controller.markOnboardingSeen();
  return result ?? OnboardingAction.dismissed;
}

class OnboardingTutorialDialog extends StatefulWidget {
  const OnboardingTutorialDialog({super.key, required this.controller});

  final ReaderController controller;

  @override
  State<OnboardingTutorialDialog> createState() =>
      _OnboardingTutorialDialogState();
}

class _OnboardingTutorialDialogState extends State<OnboardingTutorialDialog> {
  final PageController _pageController = PageController();
  int _page = 0;

  static const int _slideCount = 5;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goTo(int index) {
    final target = index.clamp(0, _slideCount - 1);
    if (_pageController.hasClients) {
      _pageController.animateToPage(
        target,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      );
    }
    setState(() => _page = target);
  }

  void _close(OnboardingAction action) {
    Navigator.of(context).pop(action);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final maxH = math.min(590.0, size.height * 0.88);
    final isLast = _page == _slideCount - 1;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Dialog(
        key: const ValueKey<String>('onboarding-tutorial-dialog'),
        backgroundColor: AppColors.parchment,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: AppColors.gold.withOpacity(0.65), width: 1.4),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 430, maxHeight: maxH),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header: step badge + skip button
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.forestDeep.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: AppColors.gold.withOpacity(0.45),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.auto_awesome,
                            size: 13,
                            color: AppColors.gold,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'جولة تعريفية • ${arabicDigits(_page + 1)} / ${arabicDigits(_slideCount)}',
                            style: AppText.ui(
                              size: 11.5,
                              weight: FontWeight.w700,
                              color: AppColors.forestDeep,
                              height: 1.1,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    if (!isLast)
                      TextButton(
                        key: const ValueKey<String>('onboarding-skip-btn'),
                        onPressed: () => _close(OnboardingAction.dismissed),
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          foregroundColor: AppColors.muted,
                        ),
                        child: Text(
                          'تخطي',
                          style: AppText.ui(
                            size: 13,
                            weight: FontWeight.w600,
                            color: AppColors.muted,
                          ),
                        ),
                      )
                    else
                      IconButton(
                        tooltip: 'إغلاق',
                        onPressed: () => _close(OnboardingAction.dismissed),
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 20,
                          color: AppColors.muted,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),

                // Slides
                Expanded(
                  child: ScrollConfiguration(
                    behavior: ScrollConfiguration.of(context).copyWith(
                      dragDevices: const <PointerDeviceKind>{
                        PointerDeviceKind.touch,
                        PointerDeviceKind.mouse,
                        PointerDeviceKind.stylus,
                        PointerDeviceKind.invertedStylus,
                        PointerDeviceKind.trackpad,
                      },
                    ),
                    child: PageView(
                      controller: _pageController,
                      onPageChanged: (idx) => setState(() => _page = idx),
                      children: [
                        const _SlidePage(
                          title: 'مرحبًا بك في «وقف وابتداء»',
                          subtitle:
                              'دليلك التفاعلي لمواضع الوقف والابتداء في جميع سور القرآن الكريم (١١٤ سورة) وفق أقوال أئمة الفن الخمسة.',
                          illustration: _WelcomeBadgesCard(),
                        ),
                        const _SlidePage(
                          title: 'التمثيل اللوني للوقف والابتداء',
                          subtitle:
                              'انقر أي رمز وقف لتظليل جملة الوقف باللون الذهبي وجملة الابتداء باللون الأخضر مع بيان المعنى، واسحب أفقيًا عند تعدد الأوجه.',
                          illustration: _WaqfIbtidaWashCard(),
                        ),
                        _SlidePage(
                          title: 'القراءات وتصفّح الكتب المصوّرة',
                          subtitle:
                              'تتلون كلمات القراءات بإطار منقّط قابل للتخصيص، ومن أي قولٍ لعالم يمكنك فتح كتابه المصوّر وتقليب صفحاته السابقة والتالية والتبديل للنص الرقمي.',
                          illustration: _QiraatAndBookCard(
                            controller: widget.controller,
                          ),
                        ),
                        const _SlidePage(
                          title: '«مصحفي» العثماني (٦٠٤ صفحات)',
                          subtitle:
                              'من أي وقف أو قول عالم، اضغط «أضف لمصحفي» لإدراجه في مصحفك العثماني الخاص مع تظليل الوقف والابتداء وحفظه تلقائيًا.',
                          illustration: _MyMushafPreviewCard(),
                        ),
                        const _SlidePage(
                          title: 'ابدأ التصفح أو جرّب الجولة التفاعلية',
                          subtitle:
                              'يمكنك الدخول مباشرة إلى المصحف، أو تشغيل جولة تفاعلية سريعة تشير إلى الأزرار الحقيقية على الشاشة خطوة بخطوة.',
                          illustration: _QuickTipsCard(),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                // Progress dots
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < _slideCount; i++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: i == _page ? 20 : 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: i == _page
                              ? AppColors.forestDeep
                              : AppColors.gold.withOpacity(0.38),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                  ],
                ),

                const SizedBox(height: 14),

                // Footer controls
                if (!isLast)
                  Row(
                    children: [
                      if (_page > 0)
                        OutlinedButton(
                          key: const ValueKey<String>('onboarding-prev-btn'),
                          onPressed: () => _goTo(_page - 1),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.forestDeep,
                            side: const BorderSide(color: AppColors.hairline),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                          ),
                          child: Text(
                            'السابق',
                            style: AppText.ui(
                              size: 13,
                              weight: FontWeight.w700,
                              color: AppColors.forestDeep,
                            ),
                          ),
                        )
                      else
                        TextButton.icon(
                          key: const ValueKey<String>(
                            'onboarding-quick-tour-link',
                          ),
                          onPressed: () =>
                              _close(OnboardingAction.startSpotlightTour),
                          icon: const Icon(
                            Icons.touch_app_outlined,
                            size: 16,
                            color: AppColors.forest,
                          ),
                          label: Text(
                            'جولة تفاعلية',
                            style: AppText.ui(
                              size: 12.5,
                              weight: FontWeight.w700,
                              color: AppColors.forest,
                            ),
                          ),
                        ),
                      const Spacer(),
                      FilledButton.icon(
                        key: const ValueKey<String>('onboarding-next-btn'),
                        onPressed: () => _goTo(_page + 1),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.forestDeep,
                          foregroundColor: AppColors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 10,
                          ),
                        ),
                        icon: Text(
                          'التالي',
                          style: AppText.ui(
                            size: 13.5,
                            weight: FontWeight.w700,
                            color: AppColors.white,
                          ),
                        ),
                        label: const Icon(
                          Icons.chevron_left_rounded,
                          size: 18,
                          textDirection: TextDirection.ltr,
                        ),
                      ),
                    ],
                  )
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FilledButton.icon(
                        key: const ValueKey<String>(
                          'onboarding-start-tour-btn',
                        ),
                        onPressed: () =>
                            _close(OnboardingAction.startSpotlightTour),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.forestDeep,
                          foregroundColor: AppColors.white,
                          padding: const EdgeInsets.symmetric(vertical: 11),
                        ),
                        icon: const Icon(
                          Icons.touch_app_rounded,
                          size: 18,
                          color: AppColors.goldSoft,
                        ),
                        label: Text(
                          'ابدأ جولة تفاعلية سريعة في الشاشة',
                          style: AppText.ui(
                            size: 13.5,
                            weight: FontWeight.w700,
                            color: AppColors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton(
                        key: const ValueKey<String>('onboarding-finish-btn'),
                        onPressed: () => _close(OnboardingAction.dismissed),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.forestDeep,
                          side: BorderSide(
                            color: AppColors.forestDeep.withOpacity(0.35),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                        child: Text(
                          'الدخول للمصحف مباشرة',
                          style: AppText.ui(
                            size: 13,
                            weight: FontWeight.w700,
                            color: AppColors.forestDeep,
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SlidePage extends StatelessWidget {
  const _SlidePage({
    required this.title,
    required this.subtitle,
    required this.illustration,
  });

  final String title;
  final String subtitle;
  final Widget illustration;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            illustration,
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppText.ui(
                size: 18,
                weight: FontWeight.w800,
                color: AppColors.forestDeep,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: AppText.ui(
                size: 13.5,
                color: AppColors.ink.withOpacity(0.84),
                height: 1.65,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PreviewFrame extends StatelessWidget {
  const _PreviewFrame({required this.child, this.dark = false});

  final Widget child;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: dark ? AppColors.sheet : AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: dark
              ? AppColors.sheetLine
              : AppColors.gold.withOpacity(0.55),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _WelcomeBadgesCard extends StatelessWidget {
  const _WelcomeBadgesCard();

  @override
  Widget build(BuildContext context) {
    const badges = <(StopSymbol, String, String)>[
      (StopSymbol.tam, 'ط', 'تام'),
      (StopSymbol.jaiz, 'ج', 'جائز'),
      (StopSymbol.mujawwaz, 'ز', 'مجوّز'),
      (StopSymbol.mujawwaz, 'ص', 'صالح'),
      (StopSymbol.la, 'لا', 'لا تقف'),
    ];
    const scholars = <String>[
      'الداني',
      'السجاوندي',
      'ابن الأنباري',
      'النحاس',
      'الأشموني',
    ];

    return _PreviewFrame(
      child: Column(
        children: [
          Text(
            'بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ',
            textAlign: TextAlign.center,
            style: AppText.quran(
              size: 22,
              color: AppColors.forestDeep,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              for (final b in badges)
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    StopBadge(
                      symbol: b.$1,
                      verdictLabel: b.$2,
                      compact: true,
                      core: 28,
                      semanticsLabel: b.$3,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      b.$3,
                      style: AppText.ui(
                        size: 11,
                        weight: FontWeight.w700,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final s in scholars)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.chipFill,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    s,
                    style: AppText.ui(
                      size: 11,
                      weight: FontWeight.w700,
                      color: AppColors.forestDeep,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WaqfIbtidaWashCard extends StatelessWidget {
  const _WaqfIbtidaWashCard();

  Widget _segmentPill(String text, {required bool isWaqf}) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: isWaqf ? AppColors.demoWaqfWash : AppColors.demoIbtidaWash,
        borderRadius: BorderRadius.circular(6),
        border: Border(
          bottom: BorderSide(
            color:
                isWaqf ? AppColors.demoWaqfMarker : AppColors.demoIbtidaMarker,
            width: 2.4,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        child: Text(
          text,
          style: AppText.quran(
            size: 20,
            color: AppColors.ink,
            height: 1.35,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _PreviewFrame(
      child: Column(
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 4,
            runSpacing: 8,
            children: [
              _segmentPill('ذَٰلِكَ ٱلْكِتَـٰبُ لَا رَيْبَ', isWaqf: true),
              const StopBadge(
                symbol: StopSymbol.jaiz,
                verdictLabel: 'ج',
                selected: true,
                compact: true,
                core: 24,
                semanticsLabel: 'وقف جائز',
              ),
              _segmentPill('فِيهِ هُدًى لِّلْمُتَّقِينَ', isWaqf: false),
            ],
          ),
          const SizedBox(height: 12),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _LegendDot(
                color: AppColors.demoWaqfMarker,
                label: 'مقطع الوقف',
              ),
              SizedBox(width: 16),
              _LegendDot(
                color: AppColors.demoIbtidaMarker,
                label: 'مقطع الابتداء',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: AppText.ui(
            size: 11.5,
            weight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
      ],
    );
  }
}

class _QiraatAndBookCard extends StatelessWidget {
  const _QiraatAndBookCard({required this.controller});

  final ReaderController controller;

  @override
  Widget build(BuildContext context) {
    final qColor = controller.qiraatHighlightColor;
    final qWash = controller.qiraatHighlightWash;

    return _PreviewFrame(
      child: Column(
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 6,
            runSpacing: 8,
            children: [
              Text(
                'صِرَٰطَ ٱلَّذِينَ أَنْعَمْتَ عَلَيْهِمْ',
                style: AppText.quran(
                  size: 19,
                  color: AppColors.ink,
                  height: 1.35,
                ),
              ),
              CustomPaint(
                foregroundPainter: QiraatDottedOutlinePainter(color: qColor),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: qWash,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    child: QiraatWordText(
                      word: 'غَيْرُ',
                      size: 19,
                      color: qColor,
                    ),
                  ),
                ),
              ),
              Text(
                'ٱلْمَغْضُوبِ',
                style: AppText.quran(
                  size: 19,
                  color: AppColors.ink,
                  height: 1.35,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: AppColors.sheet,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.menu_book_rounded,
                  size: 15,
                  color: AppColors.goldSoft,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    'الكتاب المصوّر: تقليب الصفحات 〈 ص ٤٨١ 〉 + النص الرقمي',
                    style: AppText.ui(
                      size: 11.2,
                      weight: FontWeight.w600,
                      color: AppColors.sheetText,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MyMushafPreviewCard extends StatelessWidget {
  const _MyMushafPreviewCard();

  @override
  Widget build(BuildContext context) {
    return _PreviewFrame(
      child: Column(
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Text(
                'سورة البقرة',
                style: AppText.ui(
                  size: 12,
                  weight: FontWeight.w700,
                  color: AppColors.forestDeep,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.parchment,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AppColors.gold.withOpacity(0.5)),
                ),
                child: Text(
                  '<  ص ٥ / ٦٠٤  >',
                  textDirection: TextDirection.ltr,
                  style: AppText.ui(
                    size: 11,
                    weight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.forestDeep,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.bookmark_added,
                      size: 13,
                      color: AppColors.goldSoft,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      'وقوفي (١)',
                      style: AppText.ui(
                        size: 11,
                        weight: FontWeight.w700,
                        color: AppColors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 16, color: AppColors.hairline),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: AppColors.goldSoft.withOpacity(0.18),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.goldSoft.withOpacity(0.6),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.bookmark_add_outlined,
                  size: 15,
                  color: AppColors.forestDeep,
                ),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    'أضف لمصحفي — يحفظ الوقف وتظليله في صفحته العثمانية',
                    textAlign: TextAlign.center,
                    style: AppText.ui(
                      size: 11,
                      weight: FontWeight.w700,
                      color: AppColors.forestDeep,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickTipsCard extends StatelessWidget {
  const _QuickTipsCard();

  @override
  Widget build(BuildContext context) {
    const tips = <(IconData, String)>[
      (
        Icons.outlined_flag_rounded,
        'أبلغ عن أي خطأ أو ملحوظة علمية عبر زر العَلَم (إبلاغ) لإدراج الموضع في قائمة المراجعة.',
      ),
      (
        Icons.menu_book_outlined,
        'اضغط رقم الصفحة أمام قول أي إمام لتصفّح كتابه الأصلي المصوّر وتقليب صفحاته.',
      ),
      (
        Icons.touch_app_outlined,
        'اضغط مطوّلًا على أي كلمة أو رقم آية لنسخ الآية أو مشاركتها، وأعد فتح الجولة من القائمة (⋮).',
      ),
    ];

    return _PreviewFrame(
      dark: true,
      child: Column(
        children: [
          for (var i = 0; i < tips.length; i++) ...[
            if (i > 0)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 7),
                child: Divider(height: 1, color: AppColors.sheetLine),
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(tips[i].$1, size: 18, color: AppColors.goldSoft),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    tips[i].$2,
                    style: AppText.ui(
                      size: 12,
                      color: AppColors.sheetText,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Configuration for one step of the live screen spotlight coach-mark tour.
class SpotlightStepSpec {
  const SpotlightStepSpec({
    required this.targetKey,
    required this.title,
    required this.description,
    this.maxTargetHeight,
    this.padding = const EdgeInsets.all(6),
  });

  final GlobalKey targetKey;
  final String title;
  final String description;
  final double? maxTargetHeight;
  final EdgeInsets padding;
}

/// Interactive spotlight overlay that highlights live UI controls step by step.
class SpotlightTourOverlay extends StatefulWidget {
  const SpotlightTourOverlay({
    super.key,
    required this.steps,
    required this.stepIndex,
    required this.onNext,
    required this.onPrev,
    required this.onClose,
  });

  final List<SpotlightStepSpec> steps;
  final int stepIndex;
  final VoidCallback onNext;
  final VoidCallback onPrev;
  final VoidCallback onClose;

  @override
  State<SpotlightTourOverlay> createState() => _SpotlightTourOverlayState();
}

class _SpotlightTourOverlayState extends State<SpotlightTourOverlay> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
  }

  Rect? _measureTarget(
    BuildContext overlayContext,
    Size fallbackSize,
    SpotlightStepSpec spec,
  ) {
    final targetCtx = spec.targetKey.currentContext;
    if (targetCtx == null) return null;
    final targetBox = targetCtx.findRenderObject();
    if (targetBox is! RenderBox || !targetBox.hasSize) {
      return null;
    }
    final overlayBox = overlayContext.findRenderObject();
    final overlayOrigin = (overlayBox is RenderBox && overlayBox.hasSize)
        ? overlayBox.localToGlobal(Offset.zero)
        : Offset.zero;
    final overlaySize = (overlayBox is RenderBox && overlayBox.hasSize)
        ? overlayBox.size
        : fallbackSize;

    final topLeft = targetBox.localToGlobal(Offset.zero) - overlayOrigin;
    final rawHeight = spec.maxTargetHeight != null
        ? math.min(targetBox.size.height, spec.maxTargetHeight!)
        : targetBox.size.height;
    final raw = Rect.fromLTWH(
      topLeft.dx,
      topLeft.dy,
      targetBox.size.width,
      rawHeight,
    );
    final padded = Rect.fromLTRB(
      raw.left - spec.padding.left,
      raw.top - spec.padding.top,
      raw.right + spec.padding.right,
      raw.bottom + spec.padding.bottom,
    );
    final bounds = Offset.zero & overlaySize;
    return padded.intersect(bounds);
  }

  @override
  Widget build(BuildContext context) {
    final steps = widget.steps;
    final onNext = widget.onNext;
    final onPrev = widget.onPrev;
    final onClose = widget.onClose;
    if (steps.isEmpty) return const SizedBox.shrink();
    final idx = widget.stepIndex.clamp(0, steps.length - 1);
    final spec = steps[idx];
    final isLast = idx == steps.length - 1;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Material(
        key: const ValueKey<String>('spotlight-tour-overlay'),
        type: MaterialType.transparency,
        child: LayoutBuilder(
          builder: (overlayContext, constraints) {
            final size = constraints.biggest;
            final spotlightRect = _measureTarget(overlayContext, size, spec);
            double? cardTop;
            double? cardBottom;
            if (spotlightRect == null) {
              cardTop = math.max(16.0, size.height * 0.25);
            } else {
              final spaceBelow = size.height - spotlightRect.bottom;
              final spaceAbove = spotlightRect.top;
              if (spaceBelow >= 245) {
                cardTop = spotlightRect.bottom + 14;
              } else if (spaceAbove >= 245) {
                cardBottom = size.height - spotlightRect.top + 14;
              } else {
                cardBottom = 16.0;
              }
            }

            return Stack(
              children: [
                Positioned.fill(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: isLast ? onClose : onNext,
                    child: CustomPaint(
                      painter: _SpotlightScrimPainter(
                        spotlight: spotlightRect,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 16,
                  right: 16,
                  top: cardTop != null ? math.max(16, cardTop) : null,
                  bottom: cardBottom != null ? math.max(16, cardBottom) : null,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 400),
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                        decoration: BoxDecoration(
                          color: AppColors.sheet,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.goldSoft.withOpacity(0.8),
                            width: 1.3,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.35),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.goldSoft.withOpacity(0.18),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    'خطوة ${arabicDigits(idx + 1)} من ${arabicDigits(steps.length)}',
                                    style: AppText.ui(
                                      size: 11,
                                      weight: FontWeight.w700,
                                      color: AppColors.goldSoft,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                InkWell(
                                  key: const ValueKey<String>(
                                    'spotlight-close-btn',
                                  ),
                                  onTap: onClose,
                                  borderRadius: BorderRadius.circular(999),
                                  child: const Padding(
                                    padding: EdgeInsets.all(4),
                                    child: Icon(
                                      Icons.close_rounded,
                                      size: 18,
                                      color: AppColors.sheetMuted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              spec.title,
                              style: AppText.ui(
                                size: 15.5,
                                weight: FontWeight.w800,
                                color: AppColors.sheetText,
                                height: 1.25,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              spec.description,
                              style: AppText.ui(
                                size: 13,
                                color: AppColors.sheetMuted,
                                height: 1.55,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                if (idx > 0)
                                  TextButton(
                                    key: const ValueKey<String>(
                                      'spotlight-prev-btn',
                                    ),
                                    onPressed: onPrev,
                                    child: Text(
                                      'السابق',
                                      style: AppText.ui(
                                        size: 12.5,
                                        weight: FontWeight.w700,
                                        color: AppColors.sheetMuted,
                                      ),
                                    ),
                                  ),
                                const Spacer(),
                                FilledButton(
                                  key: const ValueKey<String>(
                                    'spotlight-next-btn',
                                  ),
                                  onPressed: isLast ? onClose : onNext,
                                  style: FilledButton.styleFrom(
                                    backgroundColor: AppColors.goldSoft,
                                    foregroundColor: AppColors.forestDeep,
                                    visualDensity: VisualDensity.compact,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 8,
                                    ),
                                  ),
                                  child: Text(
                                    isLast ? 'إنهاء الجولة' : 'التالي',
                                    style: AppText.ui(
                                      size: 13,
                                      weight: FontWeight.w800,
                                      color: AppColors.forestDeep,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SpotlightScrimPainter extends CustomPainter {
  const _SpotlightScrimPainter({required this.spotlight});

  final Rect? spotlight;

  @override
  void paint(Canvas canvas, Size size) {
    final full = Path()..addRect(Offset.zero & size);
    final scrimPaint = Paint()..color = const Color(0xBD0E1B14);

    if (spotlight == null || spotlight!.isEmpty) {
      canvas.drawPath(full, scrimPaint);
      return;
    }

    final rrect = RRect.fromRectAndRadius(
      spotlight!,
      const Radius.circular(12),
    );
    final hole = Path()..addRRect(rrect);
    final combined = Path.combine(PathOperation.difference, full, hole);
    canvas.drawPath(combined, scrimPaint);

    final glowPaint = Paint()
      ..color = AppColors.goldSoft.withOpacity(0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5;
    canvas.drawRRect(rrect.inflate(2), glowPaint);

    final ringPaint = Paint()
      ..color = AppColors.goldSoft
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawRRect(rrect, ringPaint);
  }

  @override
  bool shouldRepaint(covariant _SpotlightScrimPainter oldDelegate) =>
      oldDelegate.spotlight != spotlight;
}
