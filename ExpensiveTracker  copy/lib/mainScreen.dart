import 'package:expensivetracker/Classes/Plan.dart';
import 'package:expensivetracker/Classes/ProgramLists.dart';
import 'package:expensivetracker/Classes/TransactionClass.dart';
import 'package:expensivetracker/Classes/UserWallet.dart';
import 'package:expensivetracker/StateManagement/StateManagementLogic.dart';
import 'package:expensivetracker/StateManagement/StateManagment.dart';
import 'package:expensivetracker/Tabsviews/Dashboard.dart';
import 'package:expensivetracker/Tabsviews/Home.dart';
import 'package:expensivetracker/Tabsviews/Income.dart';
import 'package:expensivetracker/Tabsviews/Expense.dart';
import 'package:expensivetracker/Tabsviews/Plans.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'Tabsviews/Copilot.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => StateManagementLogic()..CreateInContext(),
      child: Builder(
        builder: (innerContext) {
          return DefaultTabController(
            length: 6,
            child: Scaffold(
              appBar: AppBar(
                automaticallyImplyLeading: false,
                title: const Text("Home", style: TextStyle(fontSize: 24)),
                backgroundColor: Colors.grey,
                bottom: const TabBar(
                  isScrollable: true,
                  tabs: [
                    Tab(text: "Home", icon: Icon(Icons.home)),
                    Tab(
                        text: "Dashboard",
                        icon: Icon(Icons.dashboard_customize)),
                    Tab(
                        text: "Income",
                        icon: Icon(Icons.incomplete_circle)),
                    Tab(
                        text: "ExpenseTracker",
                        icon: Icon(Icons.money_off)),
                    Tab(
                        text: "Plans",
                        icon: Icon(Icons.flag_outlined)),

                    Tab(text: "Copilot", icon: Icon(Icons.smart_toy_outlined)),
                  ],
                ),
              ),
              body: TabBarView(
                children: [
                  Home(),
                  Dashboard(),
                  Income(),
                  Expense(),
                  Plans(),
                  Copilot(),
                ],
              ),
              floatingActionButton: FloatingActionButton(
                shape: const CircleBorder(),
                onPressed: () {
                  final StateManagementLogic logic =
                  innerContext.read<StateManagementLogic>();
                  showModalBottomSheet(
                    context: innerContext,
                    isScrollControlled: true,
                    builder: (sheetContext) {
                      return BlocProvider.value(
                        value: logic,
                        child: const _AddTransactionSheet(),
                      );
                    },
                  );
                },
                child: const Icon(Icons.add),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _AddTransactionSheet extends StatefulWidget {
  const _AddTransactionSheet({super.key});

  @override
  State<_AddTransactionSheet> createState() => _AddTransactionSheetState();
}

class _AddTransactionSheetState extends State<_AddTransactionSheet> {
  /// Sentinel value used as the "Custom..." entry in the dropdown.
  static const String _customSentinel = '__custom__';

  /// Default categories seeded by the database at first launch.
  static const List<String> _defaultIncomeCategories = [
    "Salary",
    "Saving",
    "Investment",
    "Gift",
  ];
  static const List<String> _defaultExpenseCategories = [
    "Food",
    "Transportation",
    "Shopping",
    "Housing/Rent",
    "Bills & Utilities",
    "Health",
    "Entertainment",
    "Education",
    "Fitness",
    "Gifts",
  ];

  String selectedType = TransactionTypes.income;
  String? selectedCategory;

  final TextEditingController amountController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController customCategoryController =
  TextEditingController();

  bool isSaving = false;
  bool isAddingCategory = false;

  // ---------------------------------------------------------------- getters
  List<String> get _categories => selectedType == TransactionTypes.income
      ? ProgramLists.incomeCategoriesProgramList
      : ProgramLists.expenseCategoriesProgramList;

  List<String> get _defaultCategories =>
      selectedType == TransactionTypes.income
          ? _defaultIncomeCategories
          : _defaultExpenseCategories;

  List<String> get _customCategories =>
      _categories.where((c) => !_defaultCategories.contains(c)).toList();

  // -------------------------------------------------------------- lifecycle
  @override
  void initState() {
    super.initState();
    _syncSelectedCategory();
  }

  void _syncSelectedCategory() {
    final list = _categories;
    if (list.isEmpty) {
      selectedCategory = null;
    } else if (selectedCategory == null ||
        selectedCategory == _customSentinel ||
        !list.contains(selectedCategory)) {
      selectedCategory = list.first;
    }
  }

  @override
  void dispose() {
    amountController.dispose();
    descriptionController.dispose();
    customCategoryController.dispose();
    super.dispose();
  }

  // -------------------------------------------------------------- dialogs
  Future<bool> _confirmInsufficientBalance(double amount) async {
    final double currentBalance = UserWallet.balance;
    final double missing = amount - currentBalance;

    final bool? shouldContinue = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.orange),
              SizedBox(width: 8),
              Text("Insufficient Balance"),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Your current balance is not enough for this expense.",
              ),
              const SizedBox(height: 12),
              _dialogRow(
                "Current balance",
                "\$${currentBalance.toStringAsFixed(2)}",
                Colors.white70,
              ),
              _dialogRow(
                "Expense amount",
                "\$${amount.toStringAsFixed(2)}",
                Colors.redAccent,
              ),
              const Divider(),
              _dialogRow(
                "Missing amount",
                "\$${missing.toStringAsFixed(2)}",
                Colors.orange,
              ),
              const SizedBox(height: 16),
              const Text(
                "Do you want to add this expense anyway?",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text("Cancel"),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.redAccent,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text("Do It Anyway"),
            ),
          ],
        );
      },
    );

    return shouldContinue ?? false;
  }

  /// Returns the first (there can be at most one because plans can't
  /// overlap) plan whose expenses limit would be exceeded by adding
  /// [amount] today. Returns null if no plan is exceeded.
  Plan? _findExceededPlan(double amount) {
    final DateTime now = DateTime.now();
    for (final Plan plan in ProgramLists.plansList) {
      // Transaction date is DateTime.now() (see _onAddPressed below).
      if (!now.isBefore(plan.startDate) && now.isBefore(plan.endDate)) {
        final double alreadySpent = plan.calcExpensedInPlanPeriod();
        if (plan.expensesLimit < alreadySpent + amount) {
          return plan;
        }
      }
    }
    return null;
  }

  /// Confirmation dialog shown when adding the expense would exceed the
  /// plan's limit. Mirrors [_confirmInsufficientBalance].
  Future<bool> _confirmPlanExceeded(Plan plan, double amount) async {
    final double spent = plan.calcExpensedInPlanPeriod();
    final double limit = plan.expensesLimit;
    final double overflow = (spent + amount) - limit;

    final bool? shouldContinue = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.orange),
              SizedBox(width: 8),
              Text("Plan Limit Exceeded"),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "This expense exceeds one of your plan's expense limit.",
              ),
              const SizedBox(height: 12),
              _dialogRow(
                "Plan period",
                "${_shortDate(plan.startDate)} → ${_shortDate(plan.endDate)}",
                Colors.white70,
              ),
              _dialogRow(
                "Plan limit",
                "\$${limit.toStringAsFixed(2)}",
                Colors.white70,
              ),
              _dialogRow(
                "Already spent",
                "\$${spent.toStringAsFixed(2)}",
                Colors.orange,
              ),
              _dialogRow(
                "This expense",
                "\$${amount.toStringAsFixed(2)}",
                Colors.redAccent,
              ),
              const Divider(),
              _dialogRow(
                "Over by",
                "\$${overflow.toStringAsFixed(2)}",
                Colors.redAccent,
              ),
              const SizedBox(height: 16),
              const Text(
                "Do you want to add this expense anyway?",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text("Cancel"),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.orange,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text("Do It Anyway"),
            ),
          ],
        );
      },
    );

    return shouldContinue ?? false;
  }

  Widget _dialogRow(String label, String value, Color valueColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            value,
            style: TextStyle(color: valueColor, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  String _shortDate(DateTime d) => "${d.day}/${d.month}/${d.year}";

  /// Saves [transaction] while bypassing the plan-limit check inside
  /// [StateManagementLogic.saveTransaction]. We only call this after the
  /// user explicitly pressed "Do It Anyway".
  ///
  /// How it works (no logic class is modified): we temporarily set the
  /// limit of every plan whose period contains the transaction date to
  /// infinity, call the normal [saveTransaction] (so the transaction is
  /// saved to the DB / program list / wallet and a state is emitted),
  /// then restore the original limits.
  Future<bool> _saveBypassingPlanLimit(TransactionClass transaction) async {
    final StateManagementLogic logic =
    context.read<StateManagementLogic>();

    final Map<Plan, double> originals = <Plan, double>{};
    for (final Plan plan in ProgramLists.plansList) {
      if (!transaction.date.isBefore(plan.startDate) &&
          transaction.date.isBefore(plan.endDate)) {
        originals[plan] = plan.expensesLimit;
        plan.expensesLimit = double.infinity;
      }
    }

    try {
      return await logic.saveTransaction(transaction);
    } finally {
      for (final MapEntry<Plan, double> entry in originals.entries) {
        entry.key.expensesLimit = entry.value;
      }
    }
  }

  // ------------------------------------------------- custom category logic
  Future<void> _addCustomCategory(String name) async {
    final trimmed = name.trim();

    if (trimmed.isEmpty) {
      _showSnack("Please enter a category name.");
      return;
    }
    if (trimmed == _customSentinel) {
      _showSnack("That name is reserved. Please pick another one.");
      return;
    }
    if (_categories.contains(trimmed)) {
      _showSnack("Category \"$trimmed\" already exists.");
      return;
    }

    setState(() => isAddingCategory = true);

    try {
      final StateManagementLogic logic =
      context.read<StateManagementLogic>();

      if (selectedType == TransactionTypes.income) {
        await logic.dataBase.insertInIncomeCategoryTable(trimmed);
      } else {
        await logic.dataBase.insertInExpenseCategoryTable(trimmed);
      }

      if (!mounted) return;
      setState(() {
        selectedCategory = trimmed;
        isAddingCategory = false;
      });
      customCategoryController.clear();
    } catch (e) {
      if (!mounted) return;
      setState(() => isAddingCategory = false);
      _showSnack("Failed to add category: $e");
    }
  }

  Future<void> _deleteCustomCategory(String category) async {
    if (_defaultCategories.contains(category)) {
      _showSnack("\"$category\" is a default category and cannot be deleted.");
      return;
    }

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Delete Category"),
        content: Text(
          "Are you sure you want to delete the \"$category\" category?\n"
              "Existing transactions that used it will keep their label.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text("Cancel"),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text("Delete"),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      final StateManagementLogic logic =
      context.read<StateManagementLogic>();
      final String tableName = selectedType == TransactionTypes.income
          ? "Income"
          : "Expense";
      await logic.dataBase.database.rawDelete(
        "DELETE FROM $tableName WHERE category=?",
        [category],
      );
    } catch (_) {
      // If DB delete fails we still want to hide it from the UI.
    }

    if (!mounted) return;

    setState(() {
      if (selectedType == TransactionTypes.income) {
        ProgramLists.incomeCategoriesProgramList.remove(category);
      } else {
        ProgramLists.expenseCategoriesProgramList.remove(category);
      }

      if (selectedCategory == category || selectedCategory == _customSentinel) {
        selectedCategory =
        _categories.isNotEmpty ? _categories.first : null;
      }
    });
  }

  // -------------------------------------------------------- save transaction
  Future<void> _onAddPressed() async {
    final double amount = double.tryParse(amountController.text.trim()) ?? 0;

    if (amount <= 0) {
      _showSnack("Please enter a valid amount.");
      return;
    }
    if (selectedCategory == null ||
        selectedCategory!.isEmpty ||
        selectedCategory == _customSentinel) {
      _showSnack("Please select a category.");
      return;
    }

    // -------- Balance check (expenses only) --------
    if (selectedType == TransactionTypes.expense &&
        amount > UserWallet.balance) {
      final bool shouldContinue = await _confirmInsufficientBalance(amount);
      if (!mounted) return;
      if (!shouldContinue) return;
    }

    // -------- Plan-limit check (expenses only) --------
    bool bypassPlanLimit = false;
    if (selectedType == TransactionTypes.expense) {
      final Plan? exceededPlan = _findExceededPlan(amount);
      if (exceededPlan != null) {
        final bool shouldContinue =
        await _confirmPlanExceeded(exceededPlan, amount);
        if (!mounted) return;
        if (!shouldContinue) return;
        bypassPlanLimit = true;
      }
    }

    setState(() => isSaving = true);

    final TransactionClass transaction = TransactionClass(
      amountOfMoney: amount,
      type: selectedType,
      category: selectedCategory!,
      description: descriptionController.text.trim().isEmpty
          ? "No Description"
          : descriptionController.text.trim(),
      date: DateTime.now(),
    );

    final bool saved;
    if (bypassPlanLimit) {
      saved = await _saveBypassingPlanLimit(transaction);
    } else {
      saved = await context
          .read<StateManagementLogic>()
          .saveTransaction(transaction);
    }

    if (!mounted) return;
    setState(() => isSaving = false);

    if (!saved) {
      _showSnack("Failed to save transaction.");
      return;
    }

    Navigator.pop(context);
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // ----------------------------------------------------------- UI builders
  Widget _buildCategoryDropdown() {
    final items = <DropdownMenuItem<String>>[
      ..._categories.map(
            (c) => DropdownMenuItem<String>(value: c, child: Text(c)),
      ),
      const DropdownMenuItem<String>(
        value: _customSentinel,
        child: Row(
          children: [
            Icon(Icons.add_circle_outline, size: 18),
            SizedBox(width: 6),
            Text("Custom..."),
          ],
        ),
      ),
    ];

    return DropdownButtonFormField<String>(
      value: selectedCategory,
      isExpanded: true,
      decoration: const InputDecoration(
        labelText: "Category",
        border: OutlineInputBorder(),
      ),
      items: items,
      onChanged: (value) {
        if (value == null) return;
        setState(() => selectedCategory = value);
      },
    );
  }

  Widget _buildCustomCategoryEditor() {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: TextField(
              controller: customCategoryController,
              enabled: !isAddingCategory,
              decoration: const InputDecoration(
                labelText: "New custom category name",
                border: OutlineInputBorder(),
                isDense: true,
              ),
              onSubmitted: (v) {
                if (!isAddingCategory) _addCustomCategory(v);
              },
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            height: 48,
            child: FilledButton(
              onPressed: isAddingCategory
                  ? null
                  : () => _addCustomCategory(customCategoryController.text),
              child: isAddingCategory
                  ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
                  : const Text("Add"),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomCategoriesSection() {
    final customs = _customCategories;

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            customs.isEmpty
                ? "No custom categories yet."
                : "Custom categories (tap ✕ to delete):",
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
          if (customs.isNotEmpty) ...[
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: customs.map((c) {
                final bool isSelected = selectedCategory == c;
                return InputChip(
                  label: Text(c),
                  selected: isSelected,
                  deleteIcon: const Icon(Icons.close, size: 16),
                  deleteButtonTooltipMessage: "Delete \"$c\"",
                  onDeleted: () => _deleteCustomCategory(c),
                  onPressed: () => setState(() => selectedCategory = c),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<StateManagementLogic, FatherState>(
      listener: (context, state) {
        if (selectedCategory == _customSentinel) return;

        final list = _categories;
        if (list.isEmpty) {
          if (selectedCategory != null) {
            setState(() => selectedCategory = null);
          }
        } else if (selectedCategory == null ||
            !list.contains(selectedCategory)) {
          setState(() => selectedCategory = list.first);
        }
      },
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                "Add Transaction",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),

              DropdownButtonFormField<String>(
                value: selectedType,
                decoration: const InputDecoration(
                  labelText: "Type",
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                    value: TransactionTypes.income,
                    child: Text("Income"),
                  ),
                  DropdownMenuItem(
                    value: TransactionTypes.expense,
                    child: Text("Expense"),
                  ),
                ],
                onChanged: (value) {
                  if (value == null) return;
                  setState(() {
                    selectedType = value;
                    final list = _categories;
                    selectedCategory = list.isNotEmpty ? list.first : null;
                  });
                },
              ),
              const SizedBox(height: 12),

              _buildCategoryDropdown(),

              if (selectedCategory == _customSentinel)
                _buildCustomCategoryEditor(),

              _buildCustomCategoriesSection(),
              const SizedBox(height: 12),

              TextField(
                controller: amountController,
                keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: "Amount",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(
                  labelText: "Description (optional)",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),

              ElevatedButton(
                onPressed:
                (isSaving || isAddingCategory) ? null : _onAddPressed,
                child: isSaving
                    ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : const Text("Add"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}