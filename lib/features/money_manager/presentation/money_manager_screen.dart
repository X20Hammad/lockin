// Offline personal finance dashboard and CRUD screen.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/lockin_components.dart';
import '../data/money_manager_repository.dart';
import '../domain/money_models.dart';

class MoneyManagerScreen extends ConsumerStatefulWidget {
  const MoneyManagerScreen({super.key});

  @override
  ConsumerState<MoneyManagerScreen> createState() => _MoneyManagerScreenState();
}

class _MoneyManagerScreenState extends ConsumerState<MoneyManagerScreen> {
  final _search = TextEditingController();
  String _filter = 'All';
  String _categoryFilter = 'All';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  String _symbol(String currency) => switch (currency) {
    'USD' => '\$',
    'EUR' => '€',
    'GBP' => '£',
    'INR' => '₹',
    _ => 'Rs ',
  };

  String _format(int minor, String currency) {
    final sign = minor < 0 ? '-' : '';
    final value = minor.abs();
    final whole = value ~/ 100;
    final fraction = value % 100;
    return '$sign${_symbol(currency)}$whole.${fraction.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final transactions = ref.watch(moneyTransactionsProvider);
    final goals = ref.watch(savingsGoalsProvider);
    final budgets = ref.watch(moneyBudgetsProvider);
    final currency = ref.watch(moneyCurrencyProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [LockinEyebrow('Personal finance'), Text('Money Manager')],
        ),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Display currency',
            icon: const Icon(Icons.currency_exchange),
            onSelected: (value) =>
                ref.read(moneyCurrencyProvider.notifier).select(value),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'PKR', child: Text('PKR')),
              PopupMenuItem(value: 'USD', child: Text('USD')),
              PopupMenuItem(value: 'EUR', child: Text('EUR')),
              PopupMenuItem(value: 'GBP', child: Text('GBP')),
              PopupMenuItem(value: 'INR', child: Text('INR')),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showTransactionEditor(context, null),
        icon: const Icon(Icons.add),
        label: const Text('Transaction'),
      ),
      body: transactions.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) =>
            const Center(child: Text('Could not load money records.')),
        data: (items) =>
            _buildDashboard(context, items, goals, budgets, currency),
      ),
    );
  }

  Widget _buildDashboard(
    BuildContext context,
    List<MoneyTransaction> items,
    AsyncValue<List<SavingsGoal>> goals,
    AsyncValue<List<MoneyBudget>> budgets,
    String currency,
  ) {
    final now = DateTime.now();
    final month = MoneyCalculations.monthKey(now);
    final mixedCurrencyCount = items
        .where((item) => item.currencyCode != currency)
        .length;
    final selectedCurrencyItems = items
        .where((item) => item.currencyCode == currency)
        .toList();
    final monthItems = selectedCurrencyItems
        .where((item) => MoneyCalculations.monthKey(item.date) == month)
        .toList();
    final income = MoneyCalculations.income(selectedCurrencyItems);
    final expenses = MoneyCalculations.expenses(selectedCurrencyItems);
    final monthExpenses = MoneyCalculations.expenses(monthItems);
    final filtered = selectedCurrencyItems.where((item) {
      final matchesType =
          _filter == 'All' ||
          (_filter == 'Income' && item.type == MoneyTransactionType.income) ||
          (_filter == 'Expense' && item.type == MoneyTransactionType.expense);
      final matchesCategory =
          _categoryFilter == 'All' || item.category == _categoryFilter;
      final matchesSearch =
          _search.text.trim().isEmpty ||
          (item.description ?? '').toLowerCase().contains(
            _search.text.trim().toLowerCase(),
          ) ||
          item.category.toLowerCase().contains(
            _search.text.trim().toLowerCase(),
          );
      return matchesType && matchesCategory && matchesSearch;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppConstants.spacing16,
        AppConstants.spacing8,
        AppConstants.spacing16,
        100,
      ),
      children: [
        if (mixedCurrencyCount > 0)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.spacing16),
              child: Text(
                '$mixedCurrencyCount transaction(s) use another currency and are excluded from $currency totals without conversion.',
              ),
            ),
          ),
        LockinPanel(
          accent: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Current balance',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: AppConstants.spacing4),
              Text(
                _format(income - expenses, currency),
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: AppConstants.spacing12),
              Row(
                children: [
                  Expanded(child: Text('Income\n${_format(income, currency)}')),
                  Expanded(
                    child: Text('Expenses\n${_format(expenses, currency)}'),
                  ),
                  Expanded(
                    child: Text(
                      'This month\n${_format(monthExpenses, currency)}',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppConstants.spacing12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _showBudget(context, month),
                icon: const Icon(Icons.pie_chart_outline),
                label: const Text('Monthly budget'),
              ),
            ),
            const SizedBox(width: AppConstants.spacing8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _showSavingsGoal(context),
                icon: const Icon(Icons.savings_outlined),
                label: const Text('Savings goal'),
              ),
            ),
          ],
        ),
        const LockinSectionHeading(
          title: 'Spending overview',
          eyebrow: 'Actual records',
        ),
        _BudgetOverview(
          monthKey: month,
          monthExpensesMinor: monthExpenses,
          currency: currency,
        ),
        _CategoryOverview(items: monthItems, currency: currency),
        budgets.when(
          loading: () => const SizedBox.shrink(),
          error: (_, _) => const SizedBox.shrink(),
          data: (items) => items.isEmpty
              ? const SizedBox.shrink()
              : Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppConstants.spacing16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Monthly budgets',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppConstants.spacing8),
                        for (final budget
                            in items
                                .where((item) => item.currencyCode == currency)
                                .take(12))
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(budget.monthKey),
                            trailing: Text(
                              '${(budget.limitMinor / 100).toStringAsFixed(2)} $currency',
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
        ),
        goals.when(
          loading: () => const SizedBox.shrink(),
          error: (_, _) => const SizedBox.shrink(),
          data: (savedGoals) {
            final matching = savedGoals
                .where((goal) => goal.currencyCode == currency)
                .toList(growable: false);
            return matching.isEmpty
                ? const SizedBox.shrink()
                : _SavingsOverview(goals: matching, currency: currency);
          },
        ),
        const LockinSectionHeading(
          title: 'Transactions',
          eyebrow: 'Search and filter',
        ),
        TextField(
          controller: _search,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: 'Search',
            prefixIcon: const Icon(Icons.search),
          ),
        ),
        const SizedBox(height: AppConstants.spacing8),
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: _filter,
                decoration: const InputDecoration(labelText: 'Type'),
                items: const [
                  DropdownMenuItem(value: 'All', child: Text('All')),
                  DropdownMenuItem(value: 'Income', child: Text('Income')),
                  DropdownMenuItem(value: 'Expense', child: Text('Expense')),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _filter = value);
                },
              ),
            ),
            const SizedBox(width: AppConstants.spacing8),
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: _categoryFilter,
                decoration: const InputDecoration(labelText: 'Category'),
                items: [
                  const DropdownMenuItem(value: 'All', child: Text('All')),
                  for (final category in [
                    ...MoneyManagerRepository.expenseCategories,
                    ...MoneyManagerRepository.incomeCategories,
                  ].toSet())
                    DropdownMenuItem(value: category, child: Text(category)),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _categoryFilter = value);
                  }
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: AppConstants.spacing8),
        if (filtered.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(AppConstants.spacing16),
              child: Text('No transactions match the current filters.'),
            ),
          )
        else
          for (final transaction in filtered)
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  child: Icon(
                    transaction.type == MoneyTransactionType.income
                        ? Icons.south_west
                        : Icons.north_east,
                  ),
                ),
                title: Text(transaction.category),
                subtitle: Text(
                  '${transaction.date.year}-${transaction.date.month.toString().padLeft(2, '0')}-${transaction.date.day.toString().padLeft(2, '0')}'
                  '${transaction.description == null ? '' : ' · ${transaction.description}'}',
                ),
                trailing: Text(
                  _format(
                    transaction.type == MoneyTransactionType.income
                        ? transaction.amountMinor
                        : -transaction.amountMinor,
                    transaction.currencyCode,
                  ),
                ),
                onTap: () => _showTransactionEditor(context, transaction),
              ),
            ),
      ],
    );
  }

  Future<void> _showTransactionEditor(
    BuildContext context,
    MoneyTransaction? transaction,
  ) async {
    MoneyTransactionType type =
        transaction?.type ?? MoneyTransactionType.expense;
    var category =
        transaction?.category ?? MoneyManagerRepository.expenseCategories.first;
    var date = transaction?.date ?? DateTime.now();
    final amount = TextEditingController(
      text: transaction == null
          ? ''
          : '${(transaction.amountMinor / 100).toStringAsFixed(2)}',
    );
    final description = TextEditingController(
      text: transaction?.description ?? '',
    );
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: EdgeInsets.only(
            left: AppConstants.spacing16,
            right: AppConstants.spacing16,
            top: AppConstants.spacing16,
            bottom:
                MediaQuery.viewInsetsOf(context).bottom +
                AppConstants.spacing16,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  transaction == null ? 'Add transaction' : 'Edit transaction',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppConstants.spacing12),
                SegmentedButton<MoneyTransactionType>(
                  segments: const [
                    ButtonSegment(
                      value: MoneyTransactionType.income,
                      label: Text('Income'),
                    ),
                    ButtonSegment(
                      value: MoneyTransactionType.expense,
                      label: Text('Expense'),
                    ),
                  ],
                  selected: {type},
                  onSelectionChanged: (values) {
                    setSheetState(() {
                      type = values.first;
                      category = type == MoneyTransactionType.income
                          ? MoneyManagerRepository.incomeCategories.first
                          : MoneyManagerRepository.expenseCategories.first;
                    });
                  },
                ),
                const SizedBox(height: AppConstants.spacing12),
                TextField(
                  controller: amount,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(labelText: 'Amount'),
                ),
                const SizedBox(height: AppConstants.spacing8),
                DropdownButtonFormField<String>(
                  initialValue: category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: [
                    for (final item
                        in type == MoneyTransactionType.income
                            ? MoneyManagerRepository.incomeCategories
                            : MoneyManagerRepository.expenseCategories)
                      DropdownMenuItem(value: item, child: Text(item)),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setSheetState(() => category = value);
                    }
                  },
                ),
                const SizedBox(height: AppConstants.spacing8),
                TextField(
                  controller: description,
                  decoration: const InputDecoration(
                    labelText: 'Description (optional)',
                  ),
                ),
                const SizedBox(height: AppConstants.spacing8),
                OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: date,
                      firstDate: DateTime(2000),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (picked != null) {
                      setSheetState(() => date = picked);
                    }
                  },
                  icon: const Icon(Icons.calendar_today),
                  label: Text(
                    '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
                  ),
                ),
                const SizedBox(height: AppConstants.spacing12),
                FilledButton(
                  onPressed: () => Navigator.pop(sheetContext, true),
                  child: Text(transaction == null ? 'Save' : 'Update'),
                ),
                if (transaction != null)
                  TextButton(
                    onPressed: () async {
                      await ref
                          .read(moneyManagerRepositoryProvider)
                          .deleteTransaction(transaction.id);
                      if (context.mounted) Navigator.pop(sheetContext, true);
                    },
                    child: const Text('Delete transaction'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    if (result != true) return;
    final minor = MoneyCalculations.parseMinorAmount(amount.text);
    if (minor == null || minor <= 0) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Enter a valid positive amount.')),
        );
      }
      return;
    }
    try {
      if (transaction == null) {
        await ref
            .read(moneyManagerRepositoryProvider)
            .createTransaction(
              type: type,
              amountMinor: minor,
              category: category,
              date: date,
              description: description.text,
              currencyCode: ref.read(moneyCurrencyProvider),
            );
      } else {
        await ref
            .read(moneyManagerRepositoryProvider)
            .updateTransaction(
              transaction,
              type: type,
              amountMinor: minor,
              category: category,
              date: date,
              description: description.text,
              currencyCode: transaction.currencyCode,
            );
      }
    } on ArgumentError catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message.toString())));
      }
    }
  }

  Future<void> _showBudget(BuildContext context, String monthKey) async {
    final currency = ref.read(moneyCurrencyProvider);
    final existing = await ref
        .read(moneyManagerRepositoryProvider)
        .getBudget(monthKey, currencyCode: currency);
    final amount = TextEditingController(
      text: existing == null ? '' : '${(existing / 100).toStringAsFixed(2)}',
    );
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Monthly expense budget'),
        content: TextField(
          controller: amount,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'Monthly limit'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (result != true) return;
    final minor = MoneyCalculations.parseMinorAmount(amount.text);
    if (minor == null || minor <= 0) return;
    await ref
        .read(moneyManagerRepositoryProvider)
        .setBudget(
          monthKey: monthKey,
          limitMinor: minor,
          currencyCode: currency,
        );
  }

  Future<void> _showSavingsGoal(BuildContext context) async {
    final title = TextEditingController();
    final target = TextEditingController();
    final description = TextEditingController();
    DateTime? targetDate;
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Create savings goal'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'A manually tracked target. Contributions do not imply a bank transfer.',
                ),
                const SizedBox(height: AppConstants.spacing12),
                TextField(
                  controller: title,
                  decoration: const InputDecoration(labelText: 'Goal name'),
                ),
                TextField(
                  controller: target,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(labelText: 'Target amount'),
                ),
                TextField(
                  controller: description,
                  decoration: const InputDecoration(
                    labelText: 'Description (optional)',
                  ),
                ),
                TextButton.icon(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate:
                          targetDate ??
                          DateTime.now().add(const Duration(days: 30)),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 3650)),
                    );
                    if (picked != null) {
                      setDialogState(() => targetDate = picked);
                    }
                  },
                  icon: const Icon(Icons.calendar_today),
                  label: Text(
                    targetDate == null
                        ? 'Optional target date'
                        : '${targetDate!.year}-${targetDate!.month}-${targetDate!.day}',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
    if (result != true) return;
    final minor = MoneyCalculations.parseMinorAmount(target.text);
    if (minor == null || minor <= 0) return;
    await ref
        .read(moneyManagerRepositoryProvider)
        .createSavingsGoal(
          title: title.text,
          targetMinor: minor,
          targetDate: targetDate,
          description: description.text,
          currencyCode: ref.read(moneyCurrencyProvider),
        );
  }
}

class _BudgetOverview extends ConsumerWidget {
  const _BudgetOverview({
    required this.monthKey,
    required this.monthExpensesMinor,
    required this.currency,
  });

  final String monthKey;
  final int monthExpensesMinor;
  final String currency;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FutureBuilder<int?>(
      future: ref
          .read(moneyManagerRepositoryProvider)
          .getBudget(monthKey, currencyCode: currency),
      builder: (context, snapshot) {
        final limit = snapshot.data;
        if (limit == null) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(AppConstants.spacing16),
              child: Text('No monthly budget set.'),
            ),
          );
        }
        final remaining = limit - monthExpensesMinor;
        final consumed = limit == 0
            ? 0.0
            : (monthExpensesMinor / limit).clamp(0, 1).toDouble();
        final exceeded = remaining < 0;
        final warning = !exceeded && consumed >= 0.8;
        final statusColor = exceeded
            ? Theme.of(context).colorScheme.error
            : warning
            ? Theme.of(context).colorScheme.tertiary
            : Theme.of(context).colorScheme.secondary;
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.spacing16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  exceeded
                      ? 'Budget exceeded'
                      : warning
                      ? 'Near budget limit'
                      : 'Budget on track',
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppConstants.spacing8),
                LinearProgressIndicator(value: consumed, color: statusColor),
                const SizedBox(height: AppConstants.spacing8),
                Text(
                  '${(monthExpensesMinor / 100).toStringAsFixed(2)} spent'
                  ' · ${(remaining.abs() / 100).toStringAsFixed(2)} $currency'
                  '${exceeded ? ' over budget' : ' remaining'}',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CategoryOverview extends ConsumerWidget {
  const _CategoryOverview({required this.items, required this.currency});

  final List<MoneyTransaction> items;
  final String currency;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final totals = <String, int>{};
    for (final item in items.where(
      (item) => item.type == MoneyTransactionType.expense,
    )) {
      totals[item.category] = (totals[item.category] ?? 0) + item.amountMinor;
    }
    if (totals.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(AppConstants.spacing16),
          child: Text('No expense data this month.'),
        ),
      );
    }
    final max = totals.values.fold<int>(
      0,
      (maximum, value) => value > maximum ? value : maximum,
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacing16),
        child: Column(
          children: [
            for (final entry in totals.entries)
              Padding(
                padding: const EdgeInsets.only(bottom: AppConstants.spacing8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(entry.key)),
                        Text(
                          '${(entry.value / 100).toStringAsFixed(2)} $currency',
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    LinearProgressIndicator(value: entry.value / max),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SavingsOverview extends ConsumerWidget {
  const _SavingsOverview({required this.goals, required this.currency});

  final List<SavingsGoal> goals;
  final String currency;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const LockinSectionHeading(
          title: 'Savings goals',
          eyebrow: 'Manual tracking',
        ),
        for (final goal in goals)
          FutureBuilder<int>(
            future: ref
                .read(moneyManagerRepositoryProvider)
                .contributedAmount(goal.id),
            builder: (context, snapshot) {
              final contributed = snapshot.data ?? 0;
              final progress = (contributed / goal.targetMinor)
                  .clamp(0, 1)
                  .toDouble();
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppConstants.spacing16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        goal.title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppConstants.spacing8),
                      LinearProgressIndicator(value: progress),
                      const SizedBox(height: AppConstants.spacing8),
                      Text(
                        '${(contributed / 100).toStringAsFixed(2)} / ${(goal.targetMinor / 100).toStringAsFixed(2)} $currency',
                      ),
                      StreamBuilder<List<SavingsContribution>>(
                        stream: ref
                            .read(moneyManagerRepositoryProvider)
                            .watchContributions(goal.id),
                        builder: (context, snapshot) {
                          final contributions =
                              snapshot.data ?? const <SavingsContribution>[];
                          if (contributions.isEmpty) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(
                              top: AppConstants.spacing8,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Contribution history',
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelMedium,
                                ),
                                for (final contribution in contributions.take(
                                  5,
                                ))
                                  Text(
                                    '${contribution.date.year}-${contribution.date.month.toString().padLeft(2, '0')}-${contribution.date.day.toString().padLeft(2, '0')} · ${(contribution.amountMinor / 100).toStringAsFixed(2)} $currency'
                                    '${contribution.note == null ? '' : ' · ${contribution.note}'}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall,
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                      Row(
                        children: [
                          TextButton(
                            onPressed: () =>
                                _showContribution(context, ref, goal),
                            child: const Text('Add contribution'),
                          ),
                          TextButton(
                            onPressed: () => _showEditGoal(context, ref, goal),
                            child: const Text('Edit'),
                          ),
                          TextButton(
                            onPressed: () => ref
                                .read(moneyManagerRepositoryProvider)
                                .deleteSavingsGoal(goal.id),
                            child: const Text('Delete'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }

  Future<void> _showEditGoal(
    BuildContext context,
    WidgetRef ref,
    SavingsGoal goal,
  ) async {
    final title = TextEditingController(text: goal.title);
    final target = TextEditingController(
      text: (goal.targetMinor / 100).toStringAsFixed(2),
    );
    final description = TextEditingController(text: goal.description ?? '');
    var targetDate = goal.targetDate;
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Edit savings goal'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: title,
                decoration: const InputDecoration(labelText: 'Goal name'),
              ),
              TextField(
                controller: target,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(labelText: 'Target amount'),
              ),
              TextField(
                controller: description,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
              TextButton(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: targetDate ?? DateTime.now(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 3650)),
                  );
                  if (picked != null) {
                    setDialogState(() => targetDate = picked);
                  }
                },
                child: Text(
                  targetDate == null
                      ? 'Set target date'
                      : 'Target: ${targetDate!.year}-${targetDate!.month}-${targetDate!.day}',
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
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    if (result != true) return;
    final minor = MoneyCalculations.parseMinorAmount(target.text);
    if (minor == null || minor <= 0) return;
    await ref
        .read(moneyManagerRepositoryProvider)
        .updateSavingsGoal(
          goal,
          title: title.text,
          targetMinor: minor,
          targetDate: targetDate,
          description: description.text,
        );
  }

  Future<void> _showContribution(
    BuildContext context,
    WidgetRef ref,
    SavingsGoal goal,
  ) async {
    final amount = TextEditingController();
    final note = TextEditingController();
    var date = DateTime.now();
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add contribution'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: amount,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(labelText: 'Amount'),
              ),
              TextField(
                controller: note,
                decoration: const InputDecoration(labelText: 'Note (optional)'),
              ),
              TextButton(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: date,
                    firstDate: DateTime(2000),
                    lastDate: DateTime.now(),
                  );
                  if (picked != null) {
                    setDialogState(() => date = picked);
                  }
                },
                child: const Text('Choose date'),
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
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    if (result != true) return;
    final minor = MoneyCalculations.parseMinorAmount(amount.text);
    if (minor == null || minor <= 0) return;
    await ref
        .read(moneyManagerRepositoryProvider)
        .addContribution(
          goalId: goal.id,
          amountMinor: minor,
          date: date,
          note: note.text,
        );
  }
}
