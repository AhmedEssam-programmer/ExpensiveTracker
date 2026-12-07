import 'package:flutter/material.dart';
class Expensivetracker extends StatelessWidget {

  final List<Map<String, dynamic>> transactions;

  const Expensivetracker({super.key, required this.transactions});
  @override
  Widget build(BuildContext context) {
    if (transactions.isEmpty) {
      return const Center(
        child: Text(
          "No data Transaction",
          textAlign: TextAlign.center,
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: transactions.length,
      itemBuilder: (context, i) {
        final item = transactions[i];

        // نحدد نوع المعاملة بناءً على عمود income (لو فيه قيمة يبقى دخل)
        final incomeValue = item['income'] as String? ?? '';
        final isIncome = incomeValue.isNotEmpty;
        final amount = item['Amount'];

        return Card(
          margin: const EdgeInsets.symmetric(vertical: 6),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor:
              isIncome ? Colors.green.shade100 : Colors.red.shade100,
              child: Icon(
                isIncome ? Icons.arrow_upward : Icons.arrow_downward,
                color: isIncome ? Colors.green.shade900 : Colors.red.shade900,
              ),
            ),
            title: Text(isIncome ? "Income" : "Expense"),
            subtitle: Text("Transaction #${item['numberoftransaction']}"),
            trailing: Text(
              "$amount",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isIncome ? Colors.green.shade900 : Colors.red.shade900,
              ),
            ),
          ),
        );
      },
    );
  }
}



