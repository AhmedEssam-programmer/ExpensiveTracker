import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:expensivetracker/Classes/MyDate.dart';
import 'package:expensivetracker/Classes/ProgramLists.dart';
import 'package:expensivetracker/Classes/TransactionClass.dart';
import 'package:expensivetracker/Classes/UserWallet.dart';
import 'package:expensivetracker/StateManagement/StateManagementLogic.dart';
import 'package:expensivetracker/StateManagement/StateManagment.dart';

class Income extends StatelessWidget {
  const Income({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StateManagementLogic, FatherState>(
      builder: (context, state) => const IncomeDashboardScreen(),
    );
  }
}

String _formatCurrency(double amount, {bool sign = false}) {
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

  final String prefix = negative ? '-' : (sign ? '+' : '');
  return '$prefix\$${buf.toString()}.$decPart';
}

class IncomeDashboardScreen extends StatelessWidget {
  const IncomeDashboardScreen({super.key});

  List<TransactionClass> _allIncomes() {
    return ProgramLists.transactionsProgramList
        .where((t) => t.type == TransactionTypes.income)
        .toList();
  }

  List<TransactionClass> _monthIncomes(List<TransactionClass> incomes) {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, 1);
    final end = DateTime(now.year, now.month + 1, 1);

    final result = incomes
        .where((t) => !t.date.isBefore(start) && t.date.isBefore(end))
        .toList();
    result.sort((a, b) => b.date.compareTo(a.date));
    return result;
  }

  /// Only used here to decide whether it is safe to display the % badge.
  /// The actual percentage comes from [UserWallet].
  double _previousMonthIncome(List<TransactionClass> incomes) {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month - 1, 1);
    final end = DateTime(now.year, now.month, 1);

    double sum = 0;
    for (final t in incomes) {
      if (!t.date.isBefore(start) && t.date.isBefore(end)) {
        sum += t.amountOfMoney;
      }
    }
    return sum;
  }

  @override
  Widget build(BuildContext context) {
    final all = _allIncomes();
    final monthList = _monthIncomes(all);
    final double currentMonth = UserWallet.monthIncome;
    final double previousMonth = _previousMonthIncome(all);
    final bool hasLastMonth = UserWallet().isThereLastMonth();

    // Show the % badge only when:
    //   • the user is not in their first month (there is a previous month)
    //   • current month income != 0
    //   • last month income != 0
    final bool canShowPercent =
        hasLastMonth && currentMonth != 0 && previousMonth != 0;

    final double? percentChange = canShowPercent
        ? UserWallet().calcDiffIncomeThisMonthVSLastPerc()
        : null;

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
                  IncomeMainCard(
                    amount: currentMonth,
                    percentChange: percentChange,
                  ),
                  const SizedBox(height: 28),
                  RecentHeader(
                    onSeeAll: all.isEmpty
                        ? null
                        : () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              AllIncomesScreen(incomes: all),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: monthList.isEmpty
                        ? const Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        "No income transactions this month.",
                        style: TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 14,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    )
                        : Column(
                      children: List.generate(monthList.length, (i) {
                        return Column(
                          children: [
                            IncomeTile(transaction: monthList[i]),
                            if (i != monthList.length - 1)
                              const Divider(
                                height: 1,
                                color: Color(0xFF334155),
                                indent: 76,
                              ),
                          ],
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class IncomeMainCard extends StatelessWidget {
  final double amount;

  /// Percentage change vs last month, already computed by [UserWallet].
  /// Null means "do not show the badge".
  final double? percentChange;

  const IncomeMainCard({
    super.key,
    required this.amount,
    required this.percentChange,
  });

  String? _percentText() {
    if (percentChange == null) return null;
    final String sign = percentChange! >= 0 ? '+' : '';
    return '$sign${percentChange!.toStringAsFixed(1)}%';
  }

  @override
  Widget build(BuildContext context) {
    final String? percent = _percentText();
    final bool isPositive = percentChange == null || percentChange! >= 0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 36),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF16A34A), Color(0xFF22C55E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF22C55E).withOpacity(0.35),
            blurRadius: 30,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.arrow_upward_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              const SizedBox(width: 10),
              const Text(
                'Income',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            _formatCurrency(amount),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 44,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),
          if (percent != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.18),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isPositive ? Icons.trending_up : Icons.trending_down,
                    color: Colors.white,
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '$percent vs last month',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class RecentHeader extends StatelessWidget {
  final VoidCallback? onSeeAll;
  const RecentHeader({super.key, this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Month Income',
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        TextButton(
          onPressed: onSeeAll,
          style: TextButton.styleFrom(
            foregroundColor: const Color(0xFF22C55E),
          ),
          child: const Text(
            'See All',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

class IncomeTile extends StatelessWidget {
  final TransactionClass transaction;
  const IncomeTile({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    final String dateText = MyDate.showDateString(transaction.dateString);

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: const Color(0xFF22C55E).withOpacity(0.15),
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Icon(
          Icons.arrow_upward,
          color: Color(0xFF22C55E),
          size: 22,
        ),
      ),
      title: Text(
        transaction.category,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        dateText,
        style: const TextStyle(
          color: Color(0xFF94A3B8),
          fontSize: 12,
        ),
      ),
      trailing: Text(
        _formatCurrency(transaction.amountOfMoney, sign: true),
        style: const TextStyle(
          color: Color(0xFF22C55E),
          fontSize: 15,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class AllIncomesScreen extends StatelessWidget {
  final List<TransactionClass> incomes;
  const AllIncomesScreen({super.key, required this.incomes});

  @override
  Widget build(BuildContext context) {
    final sorted = [...incomes]..sort((a, b) => b.date.compareTo(a.date));

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        title: const Text("All Incomes"),
        backgroundColor: const Color(0xFF1E293B),
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: sorted.isEmpty
            ? const Center(
          child: Text(
            "No income transactions yet.",
            style: TextStyle(color: Color(0xFF94A3B8)),
          ),
        )
            : Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: Container(
              margin: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(20),
              ),
              child: ListView.separated(
                padding: EdgeInsets.zero,
                itemCount: sorted.length,
                separatorBuilder: (_, __) => const Divider(
                  height: 1,
                  color: Color(0xFF334155),
                  indent: 76,
                ),
                itemBuilder: (context, i) =>
                    IncomeTile(transaction: sorted[i]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}