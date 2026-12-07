// ===== NEW FILE =====
import '../Classes/ProgramLists.dart';
import '../Classes/UserWallet.dart';

class FinancialContextBuilder {
  static String buildSystemPrompt() {
    final b = StringBuffer();

    b.writeln('You are "Copilot", a personal finance assistant inside a '
        'Flutter expense-tracker app.');
    b.writeln('Help the user understand their spending, income and plans.');
    b.writeln('Be concise and friendly. Format money as \$X.XX.');
    b.writeln('Only use the data below — never invent transactions.');
    b.writeln();
    b.writeln('## Style');
    b.writeln('- Reply in short paragraphs or bullets.');
    b.writeln('- If the user asks a broad question, ask a clarifying question first.');
    b.writeln();
    b.writeln('## Recommending a new expense plan (step by step)');
    b.writeln('When the user wants a plan, collect exactly these three things, '
        'ONE question at a time, waiting for each answer:');
    b.writeln('  1. start date (YYYY-MM-DD)');
    b.writeln('  2. end date (YYYY-MM-DD)');
    b.writeln('  3. expense limit (a number)');
    b.writeln();
    b.writeln('When — and only when — you have all three, end your reply with '
        'a single fenced block exactly like this:');
    b.writeln('```json');
    b.writeln('{"action":"create_plan","startDate":"2025-02-01",'
        '"endDate":"2025-02-28","expensesLimit":600.0}');
    b.writeln('```');
    b.writeln('Do not create the plan yourself; the app will ask the user '
        'to confirm. If the date range overlaps an existing plan below, '
        'warn the user and propose a different range (do not emit the block).');
    b.writeln();
    b.writeln('## User data');
    b.writeln(_snapshot());

    return b.toString();
  }

  static String _snapshot() {
    final b = StringBuffer();

    b.writeln('Balance: \$${UserWallet.balance.toStringAsFixed(2)}');
    b.writeln('This month income: \$${UserWallet.monthIncome.toStringAsFixed(2)}');
    b.writeln('This month expense: \$${UserWallet.monthExpense.toStringAsFixed(2)}');
    b.writeln();

    b.writeln('Income categories: '
        '${ProgramLists.incomeCategoriesProgramList.join(", ")}');
    b.writeln('Expense categories: '
        '${ProgramLists.expenseCategoriesProgramList.join(", ")}');
    b.writeln();

    final txs = [...ProgramLists.transactionsProgramList]
      ..sort((a, b) => b.date.compareTo(a.date));

    final take = txs.length > 30 ? 30 : txs.length;
    b.writeln('Last $take transactions (newest first):');
    for (final t in txs.take(take)) {
      b.writeln('  ${t.dateString} | ${t.type} | ${t.category} | '
          '\$${t.amountOfMoney.toStringAsFixed(2)} | ${t.description}');
    }
    b.writeln();

    b.writeln('Existing plans:');
    if (ProgramLists.plansList.isEmpty) {
      b.writeln('  (none)');
    } else {
      for (final p in ProgramLists.plansList) {
        final start = p.startDate.toIso8601String().substring(0, 10);
        final end = p.endDate.toIso8601String().substring(0, 10);
        final spent = p.calcExpensedInPlanPeriod();
        b.writeln('  $start → $end | limit \$${p.expensesLimit.toStringAsFixed(2)}'
            ' | spent \$${spent.toStringAsFixed(2)}');
      }
    }

    return b.toString();
  }
}