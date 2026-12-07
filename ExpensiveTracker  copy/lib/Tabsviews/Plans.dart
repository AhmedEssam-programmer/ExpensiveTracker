import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:expensivetracker/Classes/Plan.dart';
import 'package:expensivetracker/Classes/ProgramLists.dart';
import 'package:expensivetracker/StateManagement/StateManagementLogic.dart';
import 'package:expensivetracker/StateManagement/StateManagment.dart';

class Plans extends StatelessWidget {
  const Plans({super.key});

  @override
  Widget build(BuildContext context) {
    // -------------------------------------------------------------------
    // FIX #2  (the "list doesn't refresh" bug)
    // -------------------------------------------------------------------
    // Do NOT return `const PlansScreen()` from the BlocBuilder builder.
    //
    // When BlocBuilder emits a new state, it calls this builder again.
    // If the builder returns the *same canonical const instance* every
    // time, Flutter's element reconciliation sees `child.widget == newWidget`
    // and short-circuits — PlansScreen.build() is never called, so the UI
    // stays on the old list.
    //
    // Returning a fresh (non-const) PlansScreen() forces the rebuild.
    // -------------------------------------------------------------------
    return BlocBuilder<StateManagementLogic, FatherState>(
      builder: (context, state) => PlansScreen(),
    );
  }
}

// ------------------------------------------------------------------ helpers
String _formatCurrency(double amount) {
  final bool negative = amount < 0;
  final double abs = amount.abs();
  final String fixed = abs.toStringAsFixed(2);
  final parts = fixed.split('.');
  final String intPart = parts[0];
  final String decPart = parts[1];

  final StringBuffer buf = StringBuffer();
  for (int i = 0; i < intPart.length; i++) {
    if (i > 0 && (intPart.length - i) % 3 == 0) buf.write(',');
    buf.write(intPart[i]);
  }

  return '${negative ? '-' : ''}\$${buf.toString()}.$decPart';
}

String _shortDate(DateTime d) => "${d.day}/${d.month}/${d.year}";

// ------------------------------------------------------------------ screen
class PlansScreen extends StatelessWidget {
  const PlansScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final plans = [...ProgramLists.plansList]
      ..sort((a, b) => b.startDate.compareTo(a.startDate));

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 12),
                  _PlansHeader(
                    onAdd: () => _showAddPlanSheet(context),
                  ),
                  const SizedBox(height: 20),
                  if (plans.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'No plans yet. Tap "Add Plan" to create one.',
                        style: TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 14,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    )
                  else
                    Column(
                      children: plans
                          .map((p) => Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _PlanCard(plan: p),
                      ))
                          .toList(),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showAddPlanSheet(BuildContext context) {
    final StateManagementLogic logic =
    context.read<StateManagementLogic>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) {
        return BlocProvider.value(
          value: logic,
          child: const _AddPlanSheet(),
        );
      },
    );
  }
}

// ------------------------------------------------------------------ header
class _PlansHeader extends StatelessWidget {
  final VoidCallback onAdd;
  const _PlansHeader({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Plans',
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        FilledButton.icon(
          onPressed: onAdd,
          icon: const Icon(Icons.add, size: 18),
          label: const Text('Add Plan'),
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF3B82F6),
            foregroundColor: Colors.white,
          ),
        ),
      ],
    );
  }
}

// ------------------------------------------------------------------ card
class _PlanCard extends StatelessWidget {
  final Plan plan;
  const _PlanCard({required this.plan});

  @override
  Widget build(BuildContext context) {
    final double spent = plan.calcExpensedInPlanPeriod();
    final double limit = plan.expensesLimit;
    final double ratio = limit <= 0 ? 0 : (spent / limit).clamp(0.0, 1.0);
    final bool exceeded = spent > limit;
    final bool expired = plan.endDate.isBefore(DateTime.now());

    final Color barColor = exceeded
        ? const Color(0xFFEF4444)
        : (ratio > 0.8
        ? const Color(0xFFF59E0B)
        : const Color(0xFF22C55E));

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: exceeded
              ? const Color(0xFFEF4444).withOpacity(0.6)
              : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.flag_outlined,
                      color: Color(0xFF3B82F6), size: 20),
                  const SizedBox(width: 8),
                  const Text(
                    'Expense Plan',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (expired) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFF94A3B8).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        'Expired',
                        style: TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline,
                    color: Color(0xFFEF4444), size: 22),
                onPressed: () => _confirmDelete(context, plan),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.calendar_today,
                  color: Color(0xFF94A3B8), size: 14),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${_shortDate(plan.startDate)}   →   ${_shortDate(plan.endDate)}',
                  style: const TextStyle(
                    color: Color(0xFF94A3B8),
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _Stat(
                label: 'Spent',
                value: _formatCurrency(spent),
                color: barColor,
              ),
              _Stat(
                label: 'Limit',
                value: _formatCurrency(limit),
                color: Colors.white,
              ),
              _Stat(
                label: 'Remaining',
                value: _formatCurrency(limit - spent),
                color: exceeded
                    ? const Color(0xFFEF4444)
                    : const Color(0xFF22C55E),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 10,
              backgroundColor: const Color(0xFF0F172A),
              valueColor: AlwaysStoppedAnimation<Color>(barColor),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            exceeded
                ? "Limit exceeded by ${_formatCurrency(spent - limit)}"
                : "${(ratio * 100).toStringAsFixed(0)}% of limit used",
            style: TextStyle(
              color: exceeded
                  ? const Color(0xFFEF4444)
                  : const Color(0xFF94A3B8),
              fontSize: 12,
              fontWeight: exceeded ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Plan plan) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Delete Plan"),
        content: const Text(
          "Are you sure you want to delete this plan?\n"
              "The transactions themselves will not be deleted.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text("Cancel"),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFEF4444)),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text("Delete"),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await context.read<StateManagementLogic>().deletePlan(plan);
    }
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _Stat({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

// ------------------------------------------------------------------ add sheet
class _AddPlanSheet extends StatefulWidget {
  const _AddPlanSheet({super.key});

  @override
  State<_AddPlanSheet> createState() => _AddPlanSheetState();
}

class _AddPlanSheetState extends State<_AddPlanSheet> {
  DateTime? startDate;
  DateTime? endDate;
  final TextEditingController limitController = TextEditingController();
  bool isSaving = false;

  @override
  void dispose() {
    limitController.dispose();
    super.dispose();
  }

  /// Overlap check using [start, end) semantics — same semantics as
  /// [Plan.calcExpensedInPlanPeriod]:
  ///   [s1, e1) and [s2, e2) overlap  ⇔  s1 < e2 && s2 < e1
  bool _overlapsAnyPlan(DateTime newStart, DateTime newEnd) {
    for (final Plan plan in ProgramLists.plansList) {
      if (newStart.isBefore(plan.endDate) && plan.startDate.isBefore(newEnd)) {
        return true;
      }
    }
    return false;
  }

  Future<void> _pickDate({required bool isStart}) async {
    final DateTime now = DateTime.now();
    final DateTime initial = isStart
        ? (startDate ?? now)
        : (endDate ?? (startDate ?? now).add(const Duration(days: 30)));

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 10),
    );

    if (picked == null) return;

    setState(() {
      if (isStart) {
        startDate = picked;
        // Keep the range valid: if end is before the new start, reset it.
        if (endDate != null && endDate!.isBefore(picked)) {
          endDate = null;
        }
      } else {
        endDate = picked;
      }
    });
  }

  // -----------------------------------------------------------------------
  // FIX #1  — proper ALERT dialog for invalid dates
  // -----------------------------------------------------------------------

  Widget _alertRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(child: Text(label)),
          const SizedBox(width: 12),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  /// Shows a modal alert explaining the date problem.
  Future<void> _showInvalidDateAlert({
    required String title,
    required String message,
    List<Widget> details = const <Widget>[],
  }) async {
    if (!mounted) return;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Row(
            children: [
              const Icon(Icons.error_outline,
                  color: Color(0xFFF59E0B), size: 22),
              const SizedBox(width: 8),
              Expanded(child: Text(title)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(message),
              if (details.isNotEmpty) ...[
                const SizedBox(height: 12),
                ...details,
              ],
            ],
          ),
          actions: [
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF3B82F6),
              ),
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text("OK"),
            ),
          ],
        );
      },
    );
  }

  Future<void> _onAddPressed() async {
    // -------- 1) Missing dates --------
    if (startDate == null || endDate == null) {
      await _showInvalidDateAlert(
        title: "Missing Dates",
        message:
        "Please select both a start date and an end date before adding the plan.",
      );
      return;
    }

    // -------- 2) End must be strictly after start --------
    if (!endDate!.isAfter(startDate!)) {
      await _showInvalidDateAlert(
        title: "Invalid Date Range",
        message:
        "The end date must be strictly after the start date. Please pick a valid range.",
        details: [
          _alertRow("Start date", _shortDate(startDate!)),
          _alertRow("End date", _shortDate(endDate!)),
        ],
      );
      return;
    }

    // -------- 3) Limit --------
    final double? limit = double.tryParse(limitController.text.trim());
    if (limit == null || limit <= 0) {
      _showSnack("Please enter a valid expense limit (greater than 0).");
      return;
    }

    // -------- 4) Overlap with existing plans --------
    if (_overlapsAnyPlan(startDate!, endDate!)) {
      final List<Plan> conflicts = ProgramLists.plansList
          .where((p) =>
      startDate!.isBefore(p.endDate) && p.startDate.isBefore(endDate!))
          .toList();

      await _showInvalidDateAlert(
        title: "Date Range Overlaps",
        message:
        "This period overlaps an existing plan. Please choose different dates.",
        details: [
          _alertRow(
            "New period",
            "${_shortDate(startDate!)}  →  ${_shortDate(endDate!)}",
          ),
          for (final Plan c in conflicts)
            _alertRow(
              "Conflicts with",
              "${_shortDate(c.startDate)}  →  ${_shortDate(c.endDate)}",
            ),
        ],
      );
      return;
    }

    setState(() => isSaving = true);

    final Plan plan = Plan(
      startDate: startDate!,
      endDate: endDate!,
      expensesLimit: limit,
    );

    try {
      await context.read<StateManagementLogic>().addPlan(plan);
      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => isSaving = false);
      _showSnack("Failed to add plan: $e");
    }
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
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
              "Add Plan",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            _DateField(
              label: "Start Date",
              value: startDate == null ? null : _shortDate(startDate!),
              onTap: () => _pickDate(isStart: true),
            ),
            const SizedBox(height: 12),

            _DateField(
              label: "End Date",
              value: endDate == null ? null : _shortDate(endDate!),
              onTap: () => _pickDate(isStart: false),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: limitController,
              keyboardType:
              const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: "Expense Limit",
                border: OutlineInputBorder(),
                prefixText: "\$ ",
              ),
            ),
            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: isSaving ? null : _onAddPressed,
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
    );
  }
}

class _DateField extends StatelessWidget {
  final String label;
  final String? value;
  final VoidCallback onTap;

  const _DateField({
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          suffixIcon: const Icon(Icons.calendar_today, size: 18),
        ),
        child: Text(
          value ?? "Select date",
          style: TextStyle(
            color: value == null ? Colors.grey : null,
          ),
        ),
      ),
    );
  }
}