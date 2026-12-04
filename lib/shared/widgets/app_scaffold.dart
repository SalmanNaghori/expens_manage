import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Standard [Scaffold] wrapper for standalone/pushed screens that owns system
/// window insets cleanly without double-padding the top status bar when an
/// [appBar] is present.
class AppScaffold extends StatelessWidget {
  /// Creates an [AppScaffold].
  const AppScaffold({
    super.key,
    this.appBar,
    required this.body,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.resizeToAvoidBottomInset = true,
    this.applyBottomSafeArea = true,
  });

  final PreferredSizeWidget? appBar;
  final Widget body;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;
  final bool resizeToAvoidBottomInset;
  final bool applyBottomSafeArea;

  @override
  Widget build(BuildContext context) {
    final content = applyBottomSafeArea && bottomNavigationBar == null
        ? SafeArea(top: appBar == null, child: body)
        : body;

    return Scaffold(
      appBar: appBar,
      body: content,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar != null
          ? SafeArea(top: false, child: bottomNavigationBar!)
          : null,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
    );
  }
}

/// Reusable modal bottom sheet content wrapper that lifts cleanly above the
/// soft keyboard and respects Android 15 3-button / gesture navigation insets.
class AppSheetContainer extends StatelessWidget {
  /// Creates an [AppSheetContainer].
  const AppSheetContainer({
    super.key,
    required this.child,
    this.horizontalPadding = AppSpacing.lg,
  });

  final Widget child;
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        0,
        horizontalPadding,
        AppSpacing.sheetBottomPadding(context),
      ),
      child: SingleChildScrollView(child: child),
    );
  }
}
