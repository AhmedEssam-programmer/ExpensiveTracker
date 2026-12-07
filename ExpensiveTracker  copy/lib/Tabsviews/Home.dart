import 'package:expensivetracker/Classes/MyDate.dart';
import 'package:expensivetracker/Classes/ProgramLists.dart';
import 'package:expensivetracker/Classes/TransactionClass.dart';
import 'package:expensivetracker/Classes/UserWallet.dart';
import 'package:expensivetracker/StateManagement/StateManagementLogic.dart';
import 'package:expensivetracker/StateManagement/StateManagment.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<StateManagementLogic, FatherState>(
      listener: (context, state) {},
      builder: (context, state) {
        final double balance = UserWallet.balance;
        final double monthIncome = UserWallet.monthIncome;
        final double monthExpense = UserWallet.monthExpense;

        final List<TransactionClass> allTransactions =
            ProgramLists.transactionsProgramList;

        final int count = allTransactions.length < 5
            ? allTransactions.length
            : 5;

        final List<TransactionClass> recent = [];
        for (int i = 0; i < count; i++) {
          recent.add(allTransactions[allTransactions.length - 1 - i]);
        }

        return Container(
          color: const Color(0xFF0F172A),
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 900),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 32),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E293B),
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.5),
                              blurRadius: 50,
                              offset: const Offset(0, 25),
                            ),
                          ],
                        ),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            if (constraints.maxWidth < 600) {
                              return Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  TotalBalanceCard(balance: balance),
                                  const SizedBox(height: 24),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: SideItem(
                                          income: false,
                                          amount: monthExpense,
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: SideItem(
                                          income: true,
                                          amount: monthIncome,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              );
                            }
                            return Row(
                              children: [
                                Expanded(
                                  child: SideItem(
                                    income: false,
                                    amount: monthExpense,
                                  ),
                                ),
                                const SizedBox(width: 20),
                                Expanded(
                                  flex: 12,
                                  child: TotalBalanceCard(balance: balance),
                                ),
                                const SizedBox(width: 20),
                                Expanded(
                                  child: SideItem(
                                    income: true,
                                    amount: monthIncome,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 28),
                      const RecentHeader(),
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
                            "No transactions yet. Tap + to add one.",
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
                                TransactionTile(transaction: recent[i]),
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
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class RecentHeader extends StatelessWidget {
  const RecentHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Recent Transactions',
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}

class TransactionTile extends StatelessWidget {
  final TransactionClass transaction;

  const TransactionTile({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    final bool isIncome = transaction.type == TransactionTypes.income;
    final Color color =
    isIncome ? const Color(0xFF22C55E) : const Color(0xFFEF4444);

    final String amountText = isIncome
        ? '+\$${transaction.amountOfMoney.toStringAsFixed(2)}'
        : '-\$${transaction.amountOfMoney.toStringAsFixed(2)}';

    final String dateText = MyDate.showDateString(transaction.dateString);

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(
          isIncome ? Icons.arrow_upward : Icons.arrow_downward,
          color: color,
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
        amountText,
        style: TextStyle(
          color: color,
          fontSize: 15,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class TotalBalanceCard extends StatelessWidget {
  final double balance;

  const TotalBalanceCard({super.key, required this.balance});

  @override
  Widget build(BuildContext context) {
    final String balanceText = balance < 0
        ? '-\$${balance.abs().toStringAsFixed(2)}'
        : '\$${balance.toStringAsFixed(2)}';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF3B82F6), Color(0xFF8B5CF6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF3B82F6).withOpacity(0.4),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Total Balance',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            balanceText,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 36,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class SideItem extends StatelessWidget {
  final bool income;
  final double amount;

  const SideItem({super.key, required this.income, required this.amount});

  @override
  Widget build(BuildContext context) {
    final Color color =
    income ? const Color(0xFF22C55E) : const Color(0xFFEF4444);

    final String label =
    income ? 'Current Month Income' : 'Current Month Expenses';

    final String amountText =
        (income ? '+' : '-') + '\$${amount.toStringAsFixed(2)}';

    return Column(
      crossAxisAlignment:
      income ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF94A3B8),
            fontSize: 13,
            fontWeight: FontWeight.w600,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          amountText,
          style: TextStyle(
            color: color,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}