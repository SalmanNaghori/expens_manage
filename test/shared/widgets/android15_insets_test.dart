import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/theme/app_theme.dart';
import 'package:expens_manage/shared/widgets/app_bottom_bar.dart';
import 'package:expens_manage/shared/widgets/app_scaffold.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'AppScaffold, AppSheetContainer, and AppSpacing respect Android 15 3-button nav insets',
    (WidgetTester tester) async {
      const topStatusBar = 24.0;
      const bottomThreeButtonNav = 48.0;

      late double computedClearance;
      late double computedSheetPadClosed;
      late double computedSheetPadKeyboard;

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 800),
            padding: EdgeInsets.only(
              top: topStatusBar,
              bottom: bottomThreeButtonNav,
            ),
            viewPadding: EdgeInsets.only(
              top: topStatusBar,
              bottom: bottomThreeButtonNav,
            ),
          ),
          child: MaterialApp(
            theme: AppTheme.light(),
            home: Scaffold(
              extendBody: true,
              appBar: AppBar(title: const Text('Audit')),
              body: Builder(
                builder: (BuildContext context) {
                  computedClearance = AppSpacing.shellBottomClearance(context);
                  return const Align(
                    alignment: Alignment.bottomCenter,
                    child: Text('Bottom Action'),
                  );
                },
              ),
              bottomNavigationBar: AppBottomBar(
                selectedIndex: 0,
                onSelectTab: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // AppBottomBar (68) + margin (12) + 3-button nav (48) = 128; + md (16) = 144
      expect(computedClearance, 144.0);
      expect(tester.takeException(), isNull);

      // Verify modal bottom sheet closed (no keyboard) respects 48dp nav bar.
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 800),
            padding: EdgeInsets.only(
              top: topStatusBar,
              bottom: bottomThreeButtonNav,
            ),
            viewPadding: EdgeInsets.only(
              top: topStatusBar,
              bottom: bottomThreeButtonNav,
            ),
          ),
          child: MaterialApp(
            theme: AppTheme.light(),
            home: Scaffold(
              body: AppSheetContainer(
                child: Builder(
                  builder: (BuildContext context) {
                    computedSheetPadClosed = AppSpacing.sheetBottomPadding(
                      context,
                    );
                    return const Text('Sheet Closed');
                  },
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(computedSheetPadClosed, bottomThreeButtonNav + AppSpacing.lg);
      expect(tester.takeException(), isNull);

      // Verify keyboard open (viewInsets.bottom > padding.bottom) lifts sheet.
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 800),
            padding: EdgeInsets.only(top: topStatusBar),
            viewPadding: EdgeInsets.only(
              top: topStatusBar,
              bottom: bottomThreeButtonNav,
            ),
            viewInsets: EdgeInsets.only(bottom: 280),
          ),
          child: MaterialApp(
            theme: AppTheme.dark(),
            home: Material(
              child: AppSheetContainer(
                child: Builder(
                  builder: (BuildContext context) {
                    computedSheetPadKeyboard = AppSpacing.sheetBottomPadding(
                      context,
                    );
                    return const Text('Sheet Form');
                  },
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(computedSheetPadKeyboard, 280 + AppSpacing.lg);
      expect(tester.takeException(), isNull);
    },
  );
}
