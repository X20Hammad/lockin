// Responsive demo user detail page.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../application/user_providers.dart';
import '../domain/demo_user.dart';

class UserDetailScreen extends ConsumerWidget {
  const UserDetailScreen({super.key, required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(demoUserDetailsProvider(userId));
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Back to users',
              onPressed: () => context.go('/users'),
              icon: const Icon(Icons.arrow_back),
            ),
            const SizedBox(width: 8),
            Text('DEMO USER', style: Theme.of(context).textTheme.labelLarge),
          ],
        ),
        user.when(
          loading: () => const Padding(
            padding: EdgeInsets.symmetric(vertical: 80),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (_, _) => const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text('The demo user could not be loaded.'),
            ),
          ),
          data: (value) {
            if (value == null) {
              return const Card(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text('This demo user no longer exists.'),
                ),
              );
            }
            return LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 900;
                if (wide) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 2, child: _ProfileCard(user: value)),
                      const SizedBox(width: 16),
                      Expanded(flex: 3, child: _DetailColumn(user: value)),
                    ],
                  );
                }
                return Column(
                  children: [
                    _ProfileCard(user: value),
                    const SizedBox(height: 16),
                    _DetailColumn(user: value),
                  ],
                );
              },
            );
          },
        ),
      ],
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.user});
  final DemoManagedUser user;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 36,
            child: Text(
              user.initials,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          const SizedBox(height: 16),
          Text(user.fullName, style: Theme.of(context).textTheme.headlineSmall),
          Text(user.email),
          const SizedBox(height: 12),
          Text('ID: ${user.id}'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(label: Text(_roleLabel(user.role))),
              Chip(label: Text(_statusLabel(user.status))),
            ],
          ),
        ],
      ),
    ),
  );
}

class _DetailColumn extends StatelessWidget {
  const _DetailColumn({required this.user});
  final DemoManagedUser user;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Account information',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              _DetailRow(
                label: 'Registered',
                value: _dateLabel(user.registeredAt),
              ),
              _DetailRow(
                label: 'Last active',
                value: _dateLabel(user.lastActiveAt),
              ),
              _DetailRow(label: 'Status', value: _statusLabel(user.status)),
              _DetailRow(label: 'Role', value: _roleLabel(user.role)),
            ],
          ),
        ),
      ),
      const SizedBox(height: 16),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Demo productivity',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 600 ? 4 : 2;
                  return GridView.count(
                    crossAxisCount: columns,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    childAspectRatio: 1.7,
                    children: [
                      _StatTile(
                        label: 'Tasks',
                        value: '${user.tasksCompleted}',
                      ),
                      _StatTile(
                        label: 'Habits',
                        value: '${user.habitsTracked}',
                      ),
                      _StatTile(label: 'Focus', value: '${user.focusSessions}'),
                      _StatTile(label: 'Books', value: '${user.booksSaved}'),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 16),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Recent fictional activity',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              for (final activity in user.activity)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.history),
                  title: Text(activity.title),
                  subtitle: Text(_dateLabel(activity.timestamp)),
                ),
            ],
          ),
        ),
      ),
    ],
  );
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      children: [
        SizedBox(
          width: 110,
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        Expanded(child: Text(value)),
      ],
    ),
  );
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(value, style: Theme.of(context).textTheme.titleLarge),
          Text(label),
        ],
      ),
    ),
  );
}

String _roleLabel(DemoUserRole role) => switch (role) {
  DemoUserRole.superAdmin => 'Super Admin',
  DemoUserRole.admin => 'Admin',
  DemoUserRole.moderator => 'Moderator',
  DemoUserRole.support => 'Support',
  DemoUserRole.user => 'User',
};

String _statusLabel(DemoUserStatus status) => switch (status) {
  DemoUserStatus.active => 'Active',
  DemoUserStatus.suspended => 'Suspended',
  DemoUserStatus.deactivated => 'Deactivated',
};

String _dateLabel(DateTime value) {
  final local = value.toLocal();
  return '${local.year}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')}';
}
