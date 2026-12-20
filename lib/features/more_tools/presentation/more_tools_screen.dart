// Entry point for optional Lockin Study Hub and Money Manager tools.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/router/route_names.dart';
import '../../../core/widgets/lockin_components.dart';

class MoreToolsScreen extends ConsumerWidget {
  const MoreToolsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [LockinEyebrow('Additional tools'), Text('More Tools')],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.spacing16),
        children: [
          LockinPanel(
            accent: true,
            child: const Text(
              'Choose an optional tool. Lockin continues to work normally if you do not use them.',
            ),
          ),
          const SizedBox(height: AppConstants.spacing16),
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(AppConstants.spacing16),
              leading: const CircleAvatar(
                child: Icon(Icons.menu_book_outlined),
              ),
              title: const Text('Study Hub'),
              subtitle: const Text(
                'Search Open Library and maintain an offline reading library.',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(RoutePaths.studyHub),
            ),
          ),
          const SizedBox(height: AppConstants.spacing8),
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(AppConstants.spacing16),
              leading: const CircleAvatar(
                child: Icon(Icons.account_balance_wallet_outlined),
              ),
              title: const Text('Money Manager'),
              subtitle: const Text(
                'Track income, expenses, budgets, and manually managed savings.',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(RoutePaths.moneyManager),
            ),
          ),
        ],
      ),
    );
  }
}
