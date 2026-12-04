import 'package:expens_manage/core/l10n/app_strings.dart';
import 'package:expens_manage/core/router/app_router.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/shared/widgets/app_scaffold.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// More tab hub linking to Accounts, Categories, and upcoming sections.
class MoreScreen extends StatelessWidget {
  /// Creates a [MoreScreen].
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppBar(title: const Text(AppStrings.tabMore)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: <Widget>[
          Card(
            child: ListTile(
              leading: const Icon(Icons.account_balance_wallet_outlined),
              title: const Text(AppStrings.accountsTitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(AppRoutes.accounts),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Card(
            child: ListTile(
              leading: const Icon(Icons.category_outlined),
              title: const Text(AppStrings.categoriesTitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(AppRoutes.categories),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Card(
            child: ListTile(
              leading: const Icon(Icons.label_outline_rounded),
              title: const Text('Custom Tags'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(AppRoutes.tags),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Card(
            child: ListTile(
              leading: const Icon(Icons.handshake_outlined),
              title: const Text(AppStrings.loansTitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(AppRoutes.loans),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Card(
            child: ListTile(
              leading: const Icon(Icons.savings_outlined),
              title: const Text('Savings Goals'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(AppRoutes.goals),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Card(
            child: ListTile(
              leading: const Icon(Icons.import_export_outlined),
              title: const Text(AppStrings.importExportTitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(AppRoutes.importExport),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Card(
            child: ListTile(
              leading: const Icon(Icons.settings_outlined),
              title: const Text(AppStrings.settingsTitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(AppRoutes.settings),
            ),
          ),
        ],
      ),
    );
  }
}
