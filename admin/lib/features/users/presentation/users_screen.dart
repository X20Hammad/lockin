// Responsive demo user directory for the Admin app.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../auth/application/admin_auth_controller.dart';
import '../../auth/domain/admin_user.dart';
import '../application/user_providers.dart';
import '../data/demo_user_repository.dart';
import '../data/firestore_user_repository.dart';
import '../domain/demo_user.dart';

class UsersScreen extends ConsumerWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const signedInUserId = 'ADM-2001';
    final query = ref.watch(userQueryProvider);
    final users = ref.watch(demoUsersProvider);
    final allUsers = ref.watch(allDemoUsersProvider);
    final auth = ref.watch(adminAuthControllerProvider).value;
    final canManage =
        auth?.user?.hasPermission(AdminPermission.manageUsers) ?? false;
    final trustedUsers = ref.watch(trustedFirestoreUsersProvider);

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 760;
        return ListView(
          padding: EdgeInsets.fromLTRB(
            compact ? 16 : 24,
            8,
            compact ? 16 : 24,
            32,
          ),
          children: [
            trustedUsers.when(
              loading: () => const SizedBox.shrink(),
              error: (_, _) => const Card(
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Text(
                    'Firebase user directory unavailable: trusted access could not load.',
                  ),
                ),
              ),
              data: (realUsers) => Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    realUsers == null
                        ? 'Real Firebase users unavailable: Firebase custom-claim Admin authorization is required.'
                        : 'Real Firebase profiles available: ${realUsers.length} profile${realUsers.length == 1 ? '' : 's'}.',
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'DEMO DATA',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Fictional users and local-session mutations only.',
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      onChanged: (value) =>
                          ref.read(userQueryProvider.notifier).setQuery(value),
                      decoration: const InputDecoration(
                        labelText: 'Search name, email, or user ID',
                        prefixIcon: Icon(Icons.search),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (compact)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _StatusFilter(query: query),
                          const SizedBox(height: 8),
                          _RoleFilter(query: query),
                          const SizedBox(height: 8),
                          _SortFilter(query: query),
                          const SizedBox(height: 8),
                          OutlinedButton.icon(
                            onPressed: () =>
                                ref.read(userQueryProvider.notifier).clear(),
                            icon: const Icon(Icons.clear_all),
                            label: const Text('Clear filters'),
                          ),
                        ],
                      )
                    else
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          SizedBox(
                            width: 180,
                            child: _StatusFilter(query: query),
                          ),
                          SizedBox(
                            width: 170,
                            child: _RoleFilter(query: query),
                          ),
                          SizedBox(
                            width: 190,
                            child: _SortFilter(query: query),
                          ),
                          OutlinedButton.icon(
                            onPressed: () =>
                                ref.read(userQueryProvider.notifier).clear(),
                            icon: const Icon(Icons.clear_all),
                            label: const Text('Clear filters'),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            allUsers.when(
              loading: () => const SizedBox.shrink(),
              error: (_, _) => const SizedBox.shrink(),
              data: (all) => users.when(
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 80),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (_, _) => const Card(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Text('The demo user directory could not load.'),
                  ),
                ),
                data: (items) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '${all.length} total · ${items.length} shown',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 8),
                    if (items.isEmpty)
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(32),
                          child: Center(
                            child: Text('No demo users match these filters.'),
                          ),
                        ),
                      )
                    else if (compact)
                      Column(
                        children: [
                          for (final user in items)
                            _UserCard(
                              user: user,
                              canManage: canManage,
                              signedInUserId: signedInUserId,
                            ),
                        ],
                      )
                    else
                      Card(
                        clipBehavior: Clip.antiAlias,
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minWidth: 980),
                            child: DataTable(
                              columns: const [
                                DataColumn(label: Text('User')),
                                DataColumn(label: Text('Role')),
                                DataColumn(label: Text('Status')),
                                DataColumn(label: Text('Registered')),
                                DataColumn(label: Text('Last active')),
                                DataColumn(label: Text('Actions')),
                              ],
                              rows: [
                                for (final user in items)
                                  DataRow(
                                    cells: [
                                      DataCell(
                                        _UserIdentity(user: user),
                                        onTap: () =>
                                            context.go('/users/${user.id}'),
                                      ),
                                      DataCell(Text(_roleLabel(user.role))),
                                      DataCell(
                                        _StatusChip(status: user.status),
                                      ),
                                      DataCell(
                                        Text(_dateLabel(user.registeredAt)),
                                      ),
                                      DataCell(
                                        Text(_dateLabel(user.lastActiveAt)),
                                      ),
                                      DataCell(
                                        _UserActions(
                                          user: user,
                                          canManage: canManage,
                                          signedInUserId: signedInUserId,
                                        ),
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _StatusFilter extends ConsumerWidget {
  const _StatusFilter({required this.query});
  final UserQuery query;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      DropdownButtonFormField<DemoUserStatus?>(
        initialValue: query.status,
        decoration: const InputDecoration(labelText: 'Status'),
        items: const [
          DropdownMenuItem(value: null, child: Text('All statuses')),
          DropdownMenuItem(value: DemoUserStatus.active, child: Text('Active')),
          DropdownMenuItem(
            value: DemoUserStatus.suspended,
            child: Text('Suspended'),
          ),
          DropdownMenuItem(
            value: DemoUserStatus.deactivated,
            child: Text('Deactivated'),
          ),
        ],
        onChanged: (value) =>
            ref.read(userQueryProvider.notifier).setStatus(value),
      );
}

class _RoleFilter extends ConsumerWidget {
  const _RoleFilter({required this.query});
  final UserQuery query;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      DropdownButtonFormField<DemoUserRole?>(
        initialValue: query.role,
        decoration: const InputDecoration(labelText: 'Role'),
        items: const [
          DropdownMenuItem(value: null, child: Text('All roles')),
          DropdownMenuItem(
            value: DemoUserRole.superAdmin,
            child: Text('Super Admin'),
          ),
          DropdownMenuItem(value: DemoUserRole.admin, child: Text('Admin')),
          DropdownMenuItem(
            value: DemoUserRole.moderator,
            child: Text('Moderator'),
          ),
          DropdownMenuItem(value: DemoUserRole.support, child: Text('Support')),
          DropdownMenuItem(value: DemoUserRole.user, child: Text('User')),
        ],
        onChanged: (value) =>
            ref.read(userQueryProvider.notifier).setRole(value),
      );
}

class _SortFilter extends ConsumerWidget {
  const _SortFilter({required this.query});
  final UserQuery query;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      DropdownButtonFormField<DemoUserSort>(
        initialValue: query.sort,
        decoration: const InputDecoration(labelText: 'Sort'),
        items: const [
          DropdownMenuItem(value: DemoUserSort.name, child: Text('Name')),
          DropdownMenuItem(
            value: DemoUserSort.registered,
            child: Text('Registration'),
          ),
          DropdownMenuItem(
            value: DemoUserSort.activity,
            child: Text('Activity'),
          ),
        ],
        onChanged: (value) {
          if (value != null) {
            ref.read(userQueryProvider.notifier).setSort(value);
          }
        },
      );
}

class _UserCard extends StatelessWidget {
  const _UserCard({
    required this.user,
    required this.canManage,
    required this.signedInUserId,
  });
  final DemoManagedUser user;
  final bool canManage;
  final String signedInUserId;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 8),
    child: ListTile(
      leading: CircleAvatar(child: Text(user.initials)),
      title: Text(user.fullName),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(user.email),
          const SizedBox(height: 4),
          Text('${user.id} · ${_roleLabel(user.role)}'),
        ],
      ),
      isThreeLine: true,
      trailing: _UserActions(
        user: user,
        canManage: canManage,
        signedInUserId: signedInUserId,
      ),
      onTap: () => context.go('/users/${user.id}'),
    ),
  );
}

class _UserIdentity extends StatelessWidget {
  const _UserIdentity({required this.user});
  final DemoManagedUser user;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 230,
    child: Row(
      children: [
        CircleAvatar(child: Text(user.initials)),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                user.fullName,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              Text('${user.email} · ${user.id}'),
            ],
          ),
        ),
      ],
    ),
  );
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});
  final DemoUserStatus status;

  @override
  Widget build(BuildContext context) {
    final label = switch (status) {
      DemoUserStatus.active => 'Active',
      DemoUserStatus.suspended => 'Suspended',
      DemoUserStatus.deactivated => 'Deactivated',
    };
    final color = switch (status) {
      DemoUserStatus.active => Theme.of(context).colorScheme.secondary,
      DemoUserStatus.suspended => Colors.orange,
      DemoUserStatus.deactivated => Theme.of(context).colorScheme.error,
    };
    return Chip(
      label: Text(label),
      side: BorderSide(color: color),
    );
  }
}

class _UserActions extends ConsumerWidget {
  const _UserActions({
    required this.user,
    required this.canManage,
    required this.signedInUserId,
  });
  final DemoManagedUser user;
  final bool canManage;
  final String signedInUserId;

  bool get isSignedInAdmin => user.id == signedInUserId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopupMenuButton<String>(
      tooltip: 'User actions',
      itemBuilder: (_) => [
        const PopupMenuItem(value: 'view', child: Text('View details')),
        if (canManage && !isSignedInAdmin) ...[
          const PopupMenuItem(value: 'status', child: Text('Change status')),
          const PopupMenuItem(value: 'role', child: Text('Change role')),
          const PopupMenuItem(
            value: 'reset',
            child: Text('Reset demo password'),
          ),
          const PopupMenuItem(value: 'delete', child: Text('Delete demo user')),
        ],
      ],
      onSelected: (value) async {
        if (value == 'view') {
          context.go('/users/${user.id}');
        } else if (value == 'status') {
          await _changeStatus(context, ref);
        } else if (value == 'role') {
          await _changeRole(context, ref);
        } else if (value == 'reset') {
          await _resetPassword(context, ref);
        } else if (value == 'delete') {
          await _deleteUser(context, ref);
        }
      },
    );
  }

  Future<void> _changeStatus(BuildContext context, WidgetRef ref) async {
    var status = user.status;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Change demo status'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'This changes local demo state only and does not affect a real account.',
              ),
              const SizedBox(height: 12),
              RadioGroup<DemoUserStatus>(
                groupValue: status,
                onChanged: (value) {
                  if (value != null) {
                    setDialogState(() => status = value);
                  }
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final item in DemoUserStatus.values)
                      RadioListTile<DemoUserStatus>(
                        value: item,
                        title: Text(_statusLabel(item)),
                      ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Apply'),
            ),
          ],
        ),
      ),
    );
    if (confirmed != true) return;
    await ref.read(userRepositoryProvider).updateStatus(user.id, status);
    ref.invalidate(demoUsersProvider);
    ref.invalidate(allDemoUsersProvider);
    ref.invalidate(demoUserDetailsProvider(user.id));
  }

  Future<void> _changeRole(BuildContext context, WidgetRef ref) async {
    var role = user.role;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Change demo role'),
          content: DropdownButtonFormField<DemoUserRole>(
            initialValue: role,
            items: const [
              DropdownMenuItem(
                value: DemoUserRole.superAdmin,
                child: Text('Super Admin'),
              ),
              DropdownMenuItem(value: DemoUserRole.admin, child: Text('Admin')),
              DropdownMenuItem(
                value: DemoUserRole.moderator,
                child: Text('Moderator'),
              ),
              DropdownMenuItem(
                value: DemoUserRole.support,
                child: Text('Support'),
              ),
              DropdownMenuItem(value: DemoUserRole.user, child: Text('User')),
            ],
            onChanged: (value) {
              if (value != null) setDialogState(() => role = value);
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Apply'),
            ),
          ],
        ),
      ),
    );
    if (confirmed != true) return;
    await ref.read(userRepositoryProvider).updateRole(user.id, role);
    ref.invalidate(demoUsersProvider);
    ref.invalidate(allDemoUsersProvider);
    ref.invalidate(demoUserDetailsProvider(user.id));
  }

  Future<void> _resetPassword(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset demo password'),
        content: const Text(
          'This is a simulated reset. No real password or account is changed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Simulate reset'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(userRepositoryProvider).resetPassword(user.id);
  }

  Future<void> _deleteUser(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete demo user'),
        content: Text('Remove ${user.fullName} from this local demo session?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(userRepositoryProvider).deleteUser(user.id);
    ref.invalidate(demoUsersProvider);
    ref.invalidate(allDemoUsersProvider);
  }
}

String _statusLabel(DemoUserStatus status) => switch (status) {
  DemoUserStatus.active => 'Active',
  DemoUserStatus.suspended => 'Suspended',
  DemoUserStatus.deactivated => 'Deactivated',
};

String _roleLabel(DemoUserRole role) => switch (role) {
  DemoUserRole.superAdmin => 'Super Admin',
  DemoUserRole.admin => 'Admin',
  DemoUserRole.moderator => 'Moderator',
  DemoUserRole.support => 'Support',
  DemoUserRole.user => 'User',
};

String _dateLabel(DateTime value) {
  final local = value.toLocal();
  return '${local.year}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')}';
}
