// Offline personal finance dashboard and CRUD screen.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/application/interaction_preferences.dart';
import '../../../core/theme/lockin_colors.dart';
import '../../../core/theme/lockin_dimensions.dart';
import '../../../core/theme/lockin_layout.dart';
import '../../../core/theme/lockin_spacing.dart';
import '../../../core/theme/lockin_typography.dart';
import '../../../core/widgets/lockin_components.dart';
import '../../../core/widgets/lockin_motion.dart';
import '../../../core/widgets/lockin_page.dart';
import '../data/money_manager_repository.dart';
import '../domain/money_models.dart';
import 'widgets/money_manager_overviews.dart';
import 'widgets/money_manager_savings_goal_row.dart';
import 'widgets/money_manager_summary.dart';
import 'widgets/money_manager_transaction_row.dart';
import 'widgets/money_manager_widgets.dart';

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
    final haptics = ref.watch(interactionPreferencesProvider).hapticsEnabled;

    final slivers = <Widget>[
      const SliverToBoxAdapter(child: LockinPageHeader(title: 'Money Manager')),
      ...transactions.when(
        loading: () => const [
          SliverToBoxAdapter(child: MoneyManagerLoadingSkeleton()),
        ],
        error: (_, _) => const [
          SliverToBoxAdapter(
            child: LockinEmptyState(
              icon: Icons.error_outline,
              title: 'Could not load money records.',
              danger: true,
            ),
          ),
        ],
        data: (items) => _dashboardSlivers(
          context,
          items,
          goals,
          budgets,
          currency,
          haptics,
        ),
      ),
      const SliverPadding(
        padding: EdgeInsets.only(bottom: LockinSpacing.space8),
      ),
    ];

    return LockinPage(
      contentWidth: LockinPageContentWidth.reading,
      bottomClearance: LockinPageBottomClearance.fullScreen,
      scrollable: false,
      appBarActions: [
        PopupMenuButton<String>(
          tooltip: 'Display currency',
          icon: const Icon(
            Icons.currency_exchange,
            size: LockinDimensions.iconNavigation,
          ),
          onSelected: (value) {
            lockinHaptic(enabled: haptics, kind: LockinHapticKind.selection);
            ref.read(moneyCurrencyProvider.notifier).select(value);
          },
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'PKR', child: Text('PKR')),
            PopupMenuItem(value: 'USD', child: Text('USD')),
            PopupMenuItem(value: 'EUR', child: Text('EUR')),
            PopupMenuItem(value: 'GBP', child: Text('GBP')),
            PopupMenuItem(value: 'INR', child: Text('INR')),
          ],
        ),
        IconButton(
          key: const ValueKey<String>('money-add-transaction'),
          tooltip: 'Add transaction',
          onPressed: () {
            lockinHaptic(enabled: haptics, kind: LockinHapticKind.light);
            _showTransactionEditor(context, null);
          },
          icon: const Icon(Icons.add, size: LockinDimensions.iconNavigation),
        ),
      ],
      // The expanded scroll view is a direct child of LockinPage's
      // scrollable:false content column, filling the remaining height.
      body: Expanded(
        child: CustomScrollView(
          key: const ValueKey<String>('money_manager_scroll'),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: slivers,
        ),
      ),
    );
  }

  List<Widget> _dashboardSlivers(
    BuildContext context,
    List<MoneyTransaction> items,
    AsyncValue<List<SavingsGoal>> goals,
    AsyncValue<List<MoneyBudget>> budgets,
    String currency,
    bool haptics,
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

    return [
      SliverToBoxAdapter(
        child: MoneyManagerSummaryHeader(
          notice: mixedCurrencyCount > 0
              ? '$mixedCurrencyCount transaction(s) use another currency and are excluded from $currency totals without conversion.'
              : null,
          balanceText: _format(income - expenses, currency),
          incomeText: '+${_format(income, currency)}',
          expensesText: '-${_format(expenses, currency)}',
          monthText: '-${_format(monthExpenses, currency)}',
          onBudget: () {
            lockinHaptic(enabled: haptics, kind: LockinHapticKind.light);
            _showBudget(context, month);
          },
          onSavingsGoal: () {
            lockinHaptic(enabled: haptics, kind: LockinHapticKind.light);
            _showSavingsGoal(context);
          },
        ),
      ),
      const SliverToBoxAdapter(child: LockinFormSectionLabel('Budgets')),
      const SliverToBoxAdapter(child: SizedBox(height: LockinSpacing.space3)),
      SliverToBoxAdapter(
        child: MoneyManagerBudgetOverview(
          monthKey: month,
          monthExpensesMinor: monthExpenses,
          currency: currency,
        ),
      ),
      SliverToBoxAdapter(
        child: MoneyManagerCategoryOverview(
          items: monthItems,
          currency: currency,
        ),
      ),
      ..._budgetListSlivers(budgets, currency),
      ..._savingsSlivers(goals, currency),
      const SliverToBoxAdapter(child: SizedBox(height: LockinSpacing.space8)),
      const SliverToBoxAdapter(child: LockinFormSectionLabel('Transactions')),
      const SliverToBoxAdapter(child: SizedBox(height: LockinSpacing.space3)),
      SliverToBoxAdapter(
        child: TextField(
          controller: _search,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            labelText: 'Search',
            prefixIcon: Icon(Icons.search),
          ),
        ),
      ),
      const SliverToBoxAdapter(child: SizedBox(height: LockinSpacing.space2)),
      SliverToBoxAdapter(child: _buildFilters(haptics)),
      const SliverToBoxAdapter(child: SizedBox(height: LockinSpacing.space2)),
      if (filtered.isEmpty)
        SliverToBoxAdapter(
          child: LockinEmptyState(
            icon: Icons.receipt_long_outlined,
            title: 'No transactions match the current filters.',
            actionLabel: 'Add transaction',
            onAction: () {
              lockinHaptic(enabled: haptics, kind: LockinHapticKind.light);
              _showTransactionEditor(context, null);
            },
          ),
        )
      else
        SliverList.separated(
          itemCount: filtered.length,
          itemBuilder: (context, index) {
            final transaction = filtered[index];
            final amountText = _format(
              transaction.type == MoneyTransactionType.income
                  ? transaction.amountMinor
                  : -transaction.amountMinor,
              transaction.currencyCode,
            );
            final signedAmountText =
                transaction.type == MoneyTransactionType.income
                ? '+$amountText'
                : amountText;
            return MoneyManagerTransactionRow(
              key: ValueKey<String>('money-transaction-${transaction.id}'),
              transaction: transaction,
              amountText: signedAmountText,
              onTap: () {
                lockinHaptic(
                  enabled: haptics,
                  kind: LockinHapticKind.selection,
                );
                _showTransactionEditor(context, transaction);
              },
            );
          },
          separatorBuilder: (_, _) => const MoneyManagerRowDivider(),
        ),
    ];
  }

  List<Widget> _budgetListSlivers(
    AsyncValue<List<MoneyBudget>> budgets,
    String currency,
  ) {
    return budgets.when(
      loading: () => const <Widget>[],
      error: (_, _) => const <Widget>[],
      data: (items) {
        final matching = items
            .where((item) => item.currencyCode == currency)
            .take(12)
            .toList(growable: false);
        if (matching.isEmpty) return const <Widget>[];
        return [
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(top: LockinSpacing.space4),
              child: MoneyManagerSubheading(title: 'Monthly budgets'),
            ),
          ),
          const SliverToBoxAdapter(
            child: SizedBox(height: LockinSpacing.space2),
          ),
          SliverList.separated(
            itemCount: matching.length,
            itemBuilder: (context, index) => MoneyManagerMonthlyBudgetRow(
              key: ValueKey<String>(
                'money-budget-${matching[index].monthKey}-${matching[index].currencyCode}',
              ),
              budget: matching[index],
              currency: currency,
            ),
            separatorBuilder: (_, _) => const MoneyManagerRowDivider(),
          ),
        ];
      },
    );
  }

  List<Widget> _savingsSlivers(
    AsyncValue<List<SavingsGoal>> goals,
    String currency,
  ) {
    return goals.when(
      loading: () => const <Widget>[],
      error: (_, _) => const <Widget>[],
      data: (savedGoals) {
        final matching = savedGoals
            .where((goal) => goal.currencyCode == currency)
            .toList(growable: false);
        if (matching.isEmpty) return const <Widget>[];
        return [
          const SliverToBoxAdapter(
            child: SizedBox(height: LockinSpacing.space8),
          ),
          const SliverToBoxAdapter(
            child: LockinFormSectionLabel('Savings goals'),
          ),
          const SliverToBoxAdapter(
            child: SizedBox(height: LockinSpacing.space3),
          ),
          SliverList.separated(
            itemCount: matching.length,
            itemBuilder: (context, index) => MoneyManagerSavingsGoalRow(
              key: ValueKey<String>('money-goal-${matching[index].id}'),
              goal: matching[index],
              currency: currency,
            ),
            separatorBuilder: (_, _) => const MoneyManagerRowDivider(),
          ),
        ];
      },
    );
  }

  Widget _buildFilters(bool haptics) {
    final stackFilters =
        MediaQuery.textScalerOf(context).scale(1) >= 1.5 ||
        MediaQuery.sizeOf(context).width <= 320;
    final typeField = DropdownButtonFormField<String>(
      initialValue: _filter,
      isExpanded: true,
      decoration: const InputDecoration(labelText: 'Type'),
      items: const [
        DropdownMenuItem(value: 'All', child: Text('All')),
        DropdownMenuItem(value: 'Income', child: Text('Income')),
        DropdownMenuItem(value: 'Expense', child: Text('Expense')),
      ],
      onChanged: (value) {
        if (value != null) {
          lockinHaptic(enabled: haptics, kind: LockinHapticKind.selection);
          setState(() => _filter = value);
        }
      },
    );
    final categoryField = DropdownButtonFormField<String>(
      initialValue: _categoryFilter,
      isExpanded: true,
      decoration: const InputDecoration(labelText: 'Category'),
      items: [
        const DropdownMenuItem(value: 'All', child: Text('All')),
        for (final category in {
          ...MoneyManagerRepository.expenseCategories,
          ...MoneyManagerRepository.incomeCategories,
        })
          DropdownMenuItem(value: category, child: Text(category)),
      ],
      onChanged: (value) {
        if (value != null) {
          lockinHaptic(enabled: haptics, kind: LockinHapticKind.selection);
          setState(() => _categoryFilter = value);
        }
      },
    );
    if (stackFilters) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          typeField,
          const SizedBox(height: LockinSpacing.space2),
          categoryField,
        ],
      );
    }
    return Row(
      children: [
        Expanded(child: typeField),
        const SizedBox(width: LockinSpacing.space2),
        Expanded(child: categoryField),
      ],
    );
  }

  Future<void> _showTransactionEditor(
    BuildContext context,
    MoneyTransaction? transaction,
  ) async {
    final haptics = ref.read(interactionPreferencesProvider).hapticsEnabled;
    final messenger = ScaffoldMessenger.of(context);
    MoneyTransactionType type =
        transaction?.type ?? MoneyTransactionType.expense;
    var category =
        transaction?.category ?? MoneyManagerRepository.expenseCategories.first;
    var date = transaction?.date ?? DateTime.now();
    final amount = TextEditingController(
      text: transaction == null
          ? ''
          : (transaction.amountMinor / 100).toStringAsFixed(2),
    );
    final description = TextEditingController(
      text: transaction?.description ?? '',
    );
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) {
          final colors = Theme.of(context).extension<LockinColors>()!;
          final typography = Theme.of(context).extension<LockinTypography>()!;
          return Padding(
            padding: EdgeInsets.fromLTRB(
              LockinSpacing.space5,
              LockinSpacing.space4,
              LockinSpacing.space5,
              MediaQuery.viewInsetsOf(context).bottom + LockinSpacing.space5,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: LockinLayout.formMaxWidth,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        transaction == null
                            ? 'Add transaction'
                            : 'Edit transaction',
                        style: typography.titleL.copyWith(color: colors.ink),
                      ),
                      const SizedBox(height: LockinSpacing.space3),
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
                                : MoneyManagerRepository
                                      .expenseCategories
                                      .first;
                          });
                        },
                      ),
                      const SizedBox(height: LockinSpacing.space3),
                      TextField(
                        controller: amount,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(labelText: 'Amount'),
                      ),
                      const SizedBox(height: LockinSpacing.space2),
                      DropdownButtonFormField<String>(
                        initialValue: category,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Category',
                        ),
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
                      const SizedBox(height: LockinSpacing.space2),
                      TextField(
                        controller: description,
                        decoration: const InputDecoration(
                          labelText: 'Description (optional)',
                        ),
                      ),
                      const SizedBox(height: LockinSpacing.space2),
                      OutlinedButton.icon(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: date,
                            firstDate: DateTime(2000),
                            lastDate: DateTime.now().add(
                              const Duration(days: 365),
                            ),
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
                      const SizedBox(height: LockinSpacing.space3),
                      FilledButton(
                        onPressed: () {
                          lockinHaptic(
                            enabled: haptics,
                            kind: LockinHapticKind.light,
                          );
                          Navigator.pop(sheetContext, true);
                        },
                        child: Text(transaction == null ? 'Save' : 'Update'),
                      ),
                      if (transaction != null)
                        TextButton(
                          style: TextButton.styleFrom(
                            foregroundColor: colors.danger,
                          ),
                          onPressed: () async {
                            await ref
                                .read(moneyManagerRepositoryProvider)
                                .deleteTransaction(transaction.id);
                            if (context.mounted) {
                              lockinHaptic(
                                enabled: haptics,
                                kind: LockinHapticKind.selection,
                              );
                              Navigator.pop(sheetContext, true);
                            }
                          },
                          child: const Text('Delete transaction'),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
    if (result != true) return;
    final minor = MoneyCalculations.parseMinorAmount(amount.text);
    if (minor == null || minor <= 0) {
      if (mounted) {
        messenger.showSnackBar(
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
        messenger.showSnackBar(
          SnackBar(content: Text(error.message.toString())),
        );
      }
    }
  }

  Future<void> _showBudget(BuildContext context, String monthKey) async {
    final haptics = ref.read(interactionPreferencesProvider).hapticsEnabled;
    final currency = ref.read(moneyCurrencyProvider);
    final existing = await ref
        .read(moneyManagerRepositoryProvider)
        .getBudget(monthKey, currencyCode: currency);
    if (!context.mounted) return;
    final amount = TextEditingController(
      text: existing == null ? '' : (existing / 100).toStringAsFixed(2),
    );
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        constraints: const BoxConstraints(maxWidth: LockinLayout.formMaxWidth),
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
            onPressed: () {
              lockinHaptic(enabled: haptics, kind: LockinHapticKind.light);
              Navigator.pop(dialogContext, true);
            },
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
    final haptics = ref.read(interactionPreferencesProvider).hapticsEnabled;
    final title = TextEditingController();
    final target = TextEditingController();
    final description = TextEditingController();
    DateTime? targetDate;
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          scrollable: true,
          constraints: const BoxConstraints(
            maxWidth: LockinLayout.formMaxWidth,
          ),
          title: const Text('Create savings goal'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'A manually tracked target. Contributions do not imply a bank transfer.',
              ),
              const SizedBox(height: LockinSpacing.space3),
              TextField(
                controller: title,
                decoration: const InputDecoration(labelText: 'Goal name'),
              ),
              const SizedBox(height: LockinSpacing.space3),
              TextField(
                controller: target,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(labelText: 'Target amount'),
              ),
              const SizedBox(height: LockinSpacing.space3),
              TextField(
                controller: description,
                decoration: const InputDecoration(
                  labelText: 'Description (optional)',
                ),
              ),
              const SizedBox(height: LockinSpacing.space2),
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
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                lockinHaptic(enabled: haptics, kind: LockinHapticKind.light);
                Navigator.pop(dialogContext, true);
              },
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
