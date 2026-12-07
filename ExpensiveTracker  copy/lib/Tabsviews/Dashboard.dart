import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:expensivetracker/Classes/MyDate.dart';
import 'package:expensivetracker/Classes/ProgramLists.dart';
import 'package:expensivetracker/Classes/TransactionClass.dart';
import 'package:expensivetracker/Classes/UserWallet.dart';
import 'package:expensivetracker/StateManagement/StateManagementLogic.dart';
import 'package:expensivetracker/StateManagement/StateManagment.dart';

class Dashboard extends StatelessWidget {
  const Dashboard({super.key});

  @override
  Widget build(BuildContext context) {
    // Rebuild whenever the shared StateManagementLogic emits a new state
    // (e.g. after a transaction is saved), so we always show real data.
    return BlocBuilder<StateManagementLogic, FatherState>(
      builder: (context, state) => const DashboardScreen(),
    );
  }
}

/// ===== Models =====
class MonthlyIncome {
  final String month;
  final double amount;
  const MonthlyIncome(this.month, this.amount);
}

/// ===== Dashboard Screen =====
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  /// All income transactions currently in memory (source of truth).
  List<TransactionClass> _allIncomes() {
    return ProgramLists.transactionsProgramList
        .where((t) => t.type == TransactionTypes.income)
        .toList();
  }

  /// Last 5 income transactions, most recent first.
  List<TransactionClass> _recentIncomes(List<TransactionClass> incomes) {
    final sorted = [...incomes]..sort((a, b) => b.date.compareTo(a.date));
    return sorted.take(5).toList();
  }

  /// Aggregates income transactions into the last 12 months (oldest -> newest).
  List<MonthlyIncome> _monthlyIncome(List<TransactionClass> incomes) {
    const monthNames = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final now = DateTime.now();
    final List<MonthlyIncome> result = [];

    for (int i = 11; i >= 0; i--) {
      final monthStart = DateTime(now.year, now.month - i, 1);
      final monthEnd = DateTime(now.year, now.month - i + 1, 1);

      double sum = 0;
      for (final t in incomes) {
        if (!t.date.isBefore(monthStart) && t.date.isBefore(monthEnd)) {
          sum += t.amountOfMoney;
        }
      }

      result.add(MonthlyIncome(monthNames[monthStart.month - 1], sum));
    }
    return result;
  }

  /// Income total for the previous calendar month (for the % comparison badge).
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
    final incomes = _allIncomes();
    final recent = _recentIncomes(incomes);
    final monthly = _monthlyIncome(incomes);

    final double currentMonth = UserWallet.monthIncome;
    final double previousMonth = _previousMonthIncome(incomes);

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

                  // ===== Income Card =====
                  IncomeMainCard(
                    amount: currentMonth,
                    previousMonthAmount: previousMonth,
                  ),
                  const SizedBox(height: 28),

                  // ===== Chart =====
                  IncomeChartCard(data: monthly),
                  const SizedBox(height: 28),

                  // ===== Recent Income =====
                  RecentHeader(
                    onSeeAll: () {
                      // Switch to the "Income" tab (index 2) in MainScreen.
                      DefaultTabController.of(context).animateTo(2);
                    },
                  ),
                  const SizedBox(height: 16),
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: recent.isEmpty
                        ? const Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        "No income transactions yet.",
                        style: TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 14,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    )
                        : Column(
                      children: List.generate(recent.length, (i) {
                        return Column(
                          children: [
                            IncomeTile(transaction: recent[i]),
                            if (i != recent.length - 1)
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

/// ===== Currency helper =====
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

/// ===== Chart card =====
class IncomeChartCard extends StatelessWidget {
  final List<MonthlyIncome> data;
  const IncomeChartCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final double maxValue = data.isEmpty
        ? 0
        : data.map((e) => e.amount).reduce((a, b) => a > b ? a : b);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Income Overview',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Last 12 months',
                    style: TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF22C55E).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.trending_up,
                        color: Color(0xFF22C55E), size: 14),
                    SizedBox(width: 4),
                    Text(
                      'Income',
                      style: TextStyle(
                        color: Color(0xFF22C55E),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Chart (taller so the highest-bar badge never overflows)
          SizedBox(
            height: 230,
            child: _BarChart(data: data, maxValue: maxValue),
          ),
        ],
      ),
    );
  }
}

/// ===== Custom bar chart =====
class _BarChart extends StatelessWidget {
  final List<MonthlyIncome> data;
  final double maxValue;
  const _BarChart({required this.data, required this.maxValue});

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty || maxValue <= 0) {
      return const Center(
        child: Text(
          'No data yet',
          style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        // Reserve room for the badge above the tallest bar.
        const double barAreaHeight = 160;
        const double labelReserve = 40;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: data.map((item) {
            final double ratio =
            maxValue == 0 ? 0 : (item.amount / maxValue).clamp(0.0, 1.0);
            final bool isHighest =
                item.amount == maxValue && item.amount > 0;

            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // Value badge for the highest bar only.
                    SizedBox(
                      height: labelReserve,
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: isHighest
                            ? Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFF22C55E),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            _formatCurrency(item.amount),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        )
                            : const SizedBox.shrink(),
                      ),
                    ),
                    const SizedBox(height: 4),

                    // Bar
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: ratio),
                      duration: const Duration(milliseconds: 900),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, _) {
                        return Container(
                          height: barAreaHeight * value,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              colors: isHighest
                                  ? [
                                const Color(0xFF16A34A),
                                const Color(0xFF22C55E),
                              ]
                                  : [
                                const Color(0xFF22C55E)
                                    .withOpacity(0.35),
                                const Color(0xFF22C55E)
                                    .withOpacity(0.75),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(6),
                            boxShadow: isHighest
                                ? [
                              BoxShadow(
                                color: const Color(0xFF22C55E)
                                    .withOpacity(0.5),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ]
                                : null,
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 8),

                    // Month label
                    Text(
                      item.month,
                      style: TextStyle(
                        color: isHighest
                            ? Colors.white
                            : const Color(0xFF94A3B8),
                        fontSize: 10,
                        fontWeight:
                        isHighest ? FontWeight.bold : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

/// ===== Main income card =====
class IncomeMainCard extends StatelessWidget {
  final double amount;
  final double previousMonthAmount;

  const IncomeMainCard({
    super.key,
    required this.amount,
    required this.previousMonthAmount,
  });

  /// Percent change vs last month, formatted like "+12.5%" or "-3.4%".
  /// Returns null when there's no previous data to compare against.
  String? _percentChange() {
    if (previousMonthAmount <= 0) return null;
    final double change =
        (amount - previousMonthAmount) / previousMonthAmount * 100;
    final String sign = change >= 0 ? '+' : '';
    return '$sign${change.toStringAsFixed(1)}%';
  }

  @override
  Widget build(BuildContext context) {
    final String? percent = _percentChange();
    final bool isPositive =
        percent == null || !percent.startsWith('-');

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
                child: const Icon(Icons.arrow_upward_rounded,
                    color: Colors.white, size: 22),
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
              padding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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

/// ===== Recent header =====
class RecentHeader extends StatelessWidget {
  final VoidCallback? onSeeAll;
  const RecentHeader({super.key, this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Recent Income',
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

/// ===== Single income row (real transaction) =====
class IncomeTile extends StatelessWidget {
  final TransactionClass transaction;
  const IncomeTile({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    final String dateText = MyDate.showDateString(transaction.dateString);

    return ListTile(
      contentPadding:
      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
        style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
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