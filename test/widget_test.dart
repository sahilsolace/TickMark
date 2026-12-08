import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:tickmark/controllers/time_tracking_controller.dart';
import 'package:tickmark/models/daily_summary_model.dart';
import 'package:tickmark/theme/app_theme.dart';
import 'package:tickmark/utils/window_close_helper.dart';
import 'package:tickmark/widgets/daily_summary_cards.dart';
import 'package:tickmark/widgets/date_navigation_bar.dart';
import 'package:tickmark/widgets/mini_tracker_widget.dart';

void main() {
  setUp(() {
    Get.reset();
  });

  testWidgets('DailySummaryCards displays summary values correctly', (WidgetTester tester) async {
    final summary = DailySummaryModel(
      workDate: '2026-11-23',
      totalSeconds: 7200,
      billableSeconds: 5400,
      nonBillableSeconds: 1800,
      totalTasks: 3,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: DailySummaryCards(summary: summary),
        ),
      ),
    );

    expect(find.text('Total Hours'), findsOneWidget);
    expect(find.text('Billable Hours'), findsOneWidget);
    expect(find.text('Non-Billable'), findsOneWidget);
    expect(find.text('Total Tasks'), findsOneWidget);
    expect(find.text('02:00:00'), findsOneWidget);
    expect(find.text('01:30:00'), findsOneWidget);
    expect(find.text('00:30:00'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
  });

  testWidgets('DateNavigationBar displays date and controls', (WidgetTester tester) async {
    final now = DateTime.now();
    final testDate = DateTime(now.year, now.month, now.day);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: DateNavigationBar(
            selectedDate: testDate,
            canGoPrevious: true,
            canGoNext: false,
            isToday: true,
            isYesterday: false,
            onPreviousDay: () {},
            onNextDay: () {},
            onToday: () {},
            onSelectDate: (_) {},
          ),
        ),
      ),
    );

    expect(find.text('Today'), findsOneWidget);
    expect(find.text('TODAY'), findsOneWidget);
    expect(find.byIcon(Icons.chevron_left_rounded), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right_rounded), findsOneWidget);
  });

  testWidgets('MiniTrackerWidget displays header and controls', (WidgetTester tester) async {
    Get.testMode = true;
    Get.put<TimeTrackingController>(TimeTrackingController());

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.lightTheme,
        home: MiniTrackerWidget(
          onExpandToFull: () {},
        ),
      ),
    );

    expect(find.text('TickMark'), findsOneWidget);
    expect(find.byIcon(Icons.open_in_full_rounded), findsWidgets);
    expect(find.byIcon(Icons.close), findsOneWidget);
  });

  testWidgets('CloseConfirmationDialog returns false on No and true on Yes', (WidgetTester tester) async {
    bool? result;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () async {
                result = await showDialog<bool>(
                  context: context,
                  builder: (_) => const CloseConfirmationDialog(hasActiveTimer: true),
                );
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.text('Close TickMark'), findsOneWidget);
    expect(find.text('Are you sure you want to close the application?'), findsOneWidget);
    expect(find.text('Yes'), findsOneWidget);
    expect(find.text('No'), findsOneWidget);

    await tester.tap(find.text('No'));
    await tester.pumpAndSettle();
    expect(result, false);

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yes'));
    await tester.pumpAndSettle();
    expect(result, true);
  });

  testWidgets('CloseConfirmationDialog fits in mini mode size without overflow', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(350, 130);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    bool? result;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () async {
                result = await showDialog<bool>(
                  context: context,
                  builder: (_) => const CloseConfirmationDialog(),
                );
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.text('Are you sure you want to close?'), findsOneWidget);
    expect(find.text('Yes'), findsOneWidget);
    expect(find.text('No'), findsOneWidget);

    await tester.tap(find.text('Yes'));
    await tester.pumpAndSettle();
    expect(result, true);
  });
}
