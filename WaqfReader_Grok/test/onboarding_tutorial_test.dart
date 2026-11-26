import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:waqf_reader_grok/screens/home_shell.dart';
import 'package:waqf_reader_grok/theme/app_theme.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets(
    'First-launch onboarding slides walk through 5 slides and launch spotlight tour',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: const Directionality(
            textDirection: TextDirection.rtl,
            child: HomeShell(autoShowOnboarding: true),
          ),
        ),
      );
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 120));
      });
      await tester.pumpAndSettle();

      // Slide 1 appears automatically on first launch.
      expect(
        find.byKey(const ValueKey<String>('onboarding-tutorial-dialog')),
        findsOneWidget,
      );
      expect(find.textContaining('مرحبًا بك في «وقف وابتداء»'), findsOneWidget);

      // Step through slides 1 -> 5.
      for (var i = 0; i < 4; i++) {
        await tester.tap(
          find.byKey(const ValueKey<String>('onboarding-next-btn')),
        );
        await tester.pumpAndSettle();
      }
      expect(
        find.textContaining('ابدأ التصفح أو جرّب الجولة التفاعلية'),
        findsOneWidget,
      );

      // Tap "ابدأ جولة تفاعلية سريعة في الشاشة" -> closes dialog, starts spotlight tour.
      await tester.tap(
        find.byKey(const ValueKey<String>('onboarding-start-tour-btn')),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey<String>('onboarding-tutorial-dialog')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey<String>('spotlight-tour-overlay')),
        findsOneWidget,
      );
      expect(find.textContaining('١. فهرس السور'), findsOneWidget);

      // Walk through all 5 spotlight steps and finish.
      for (var step = 0; step < 4; step++) {
        await tester.tap(
          find.byKey(const ValueKey<String>('spotlight-next-btn')),
        );
        await tester.pumpAndSettle();
      }
      expect(find.textContaining('٥. مصحف الوقوف'), findsOneWidget);
      expect(find.text('إنهاء الجولة'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey<String>('spotlight-next-btn')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('spotlight-tour-overlay')),
        findsNothing,
      );

      // SharedPreferences saved onboardingSeenV1 = true.
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('onboardingSeenV1'), isTrue);

      // Can reopen anytime from top-bar overflow menu.
      await tester.tap(
        find.byKey(const ValueKey<String>('overflow-menu-btn')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('جولة تعريفية وطريقة الاستخدام'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('onboarding-tutorial-dialog')),
        findsOneWidget,
      );

      await tester.tap(
        find.byKey(const ValueKey<String>('onboarding-skip-btn')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('onboarding-tutorial-dialog')),
        findsNothing,
      );
    },
  );
}
