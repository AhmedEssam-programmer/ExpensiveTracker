import 'package:bloc/bloc.dart';
import 'package:expensivetracker/Classes/MyDate.dart';
import 'package:expensivetracker/Classes/ProgramLists.dart';

import 'package:expensivetracker/Classes/TransactionClass.dart';
import 'package:expensivetracker/StateManagement/StateManagment.dart';


class UserWallet extends Cubit<FatherState>
{
  UserWallet() : super(InitState());

  static double balance = 0;
  static double monthIncome = 0;
  static double monthExpense = 0;

  bool isThereLastMonth()
  {
    DateTime currentDate = DateTime.now();
    DateTime? lastMonthStart;
    DateTime? lastMonthEnd;

    if(currentDate.month == 1) {
      lastMonthStart = DateTime(currentDate.year -1, 12, 1);
      lastMonthEnd = DateTime(currentDate.year -1, 12, 31);
    }
    else
      {
        lastMonthStart = DateTime(currentDate.year, currentDate.month - 1, 1);
        lastMonthEnd = DateTime(currentDate.year, currentDate.month - 1,
            MyDate.lastDayInMonth(currentDate.year, currentDate.month - 1)
        );
      }

    bool? isBetween;

    for (TransactionClass transaction in ProgramLists.transactionsProgramList)
      {
        isBetween = !MyDate.convertDateStringToTime(transaction.dateString).isBefore(lastMonthStart)
            &&
            MyDate.convertDateStringToTime(transaction.dateString).isBefore(lastMonthEnd);

        if (isBetween) {
          return true;
        }
      }

    return false;
  }


  double _calculateCurrentBalance(final List <TransactionClass> transactionsProgramList) {
    double balance = 0;

    for (final transaction in transactionsProgramList) {
      if (transaction.type == TransactionTypes.income) {
        balance += transaction.amountOfMoney;
      } else if (transaction.type == TransactionTypes.expense) {
        balance -= transaction.amountOfMoney;
      }
    }

    return balance;
  }

  double _calculateMonthIncome(final List <TransactionClass> transactionsProgramList, {DateTime? endMonthDate})
  {
    double income = 0;
    late DateTime currentDate;

    if (endMonthDate == null) {
      currentDate = DateTime.now();
    }
    else {
      currentDate = endMonthDate;
    }

    final DateTime startMonthDate = DateTime(currentDate.year, currentDate.month, 1);
    final startNextMonthDate = DateTime(currentDate.year, currentDate.month + 1, 1);

    for (final transaction in transactionsProgramList)
    {
      if(transaction.type == TransactionTypes.income && !transaction.date.isBefore(startMonthDate) && transaction.date.isBefore(startNextMonthDate))
      {
        income += transaction.amountOfMoney;
      }
    }

    return income;
  }

  double _calculateMonthExpense(final List <TransactionClass> transactionsProgramList,  {DateTime? endMonthDate})
  {
    double expense = 0;
    late DateTime currentDate;

    if (endMonthDate == null) {
      currentDate = DateTime.now();
    }
    else {
      currentDate = endMonthDate;
    }

    final DateTime startMonthDate = DateTime(currentDate.year, currentDate.month, 1);
    final startNextMonthDate = DateTime(currentDate.year, currentDate.month + 1, 1);

    for (final transaction in transactionsProgramList)
    {
      if(transaction.type == TransactionTypes.expense && !transaction.date.isBefore(startMonthDate) && transaction.date.isBefore(startNextMonthDate))
      {
        expense += transaction.amountOfMoney;
      }
    }

    return expense;
  }

  double calcDiffIncomeThisMonthVSLastPerc()
  {
    double currentMonthIncome = _calculateMonthIncome(ProgramLists.transactionsProgramList);

    DateTime currentDate = DateTime.now();
    DateTime? lastMonthEnd;

    if(currentDate.month == 1) {
      lastMonthEnd = DateTime(currentDate.year -1, 12, 31);
    }
    else
    {
      lastMonthEnd = DateTime(currentDate.year, currentDate.month - 1,
          MyDate.lastDayInMonth(currentDate.year, currentDate.month - 1)
      );
    }

    double lastMonthIncome = _calculateMonthIncome(
        ProgramLists.transactionsProgramList,
        endMonthDate: lastMonthEnd);

    return ( (currentMonthIncome - lastMonthIncome) / currentMonthIncome) * 100;
  }


  double calcDiffExpenseThisMonthVSLastPerc()
  {
    double currentMonthExpense = _calculateMonthExpense(ProgramLists.transactionsProgramList);

    DateTime currentDate = DateTime.now();
    DateTime? lastMonthEnd;

    if(currentDate.month == 1) {
      lastMonthEnd = DateTime(currentDate.year -1, 12, 31);
    }
    else
    {
      lastMonthEnd = DateTime(currentDate.year, currentDate.month - 1,
          MyDate.lastDayInMonth(currentDate.year, currentDate.month - 1)
      );
    }

    double lastMonthExpense = _calculateMonthExpense(
        ProgramLists.transactionsProgramList,
        endMonthDate: lastMonthEnd);

    return ( (currentMonthExpense - lastMonthExpense) / currentMonthExpense) * 100;
  }

  void _fillBalanceFromTransactionsProgramList(final List <TransactionClass> transactionsProgramList)
  {
    UserWallet.balance = _calculateCurrentBalance(transactionsProgramList);
    emit(CreateTablesInDataBaseState());
  }

  void _fillMonthIncomeFromTransactionsProgramList(final List <TransactionClass> transactionsProgramList)
  {
    UserWallet.monthIncome = _calculateMonthIncome(transactionsProgramList);
    emit(CreateTablesInDataBaseState());
  }

  void _fillMonthExpenseFromTransactionsProgramList(final List <TransactionClass> transactionsProgramList)
  {
    UserWallet.monthExpense = _calculateMonthExpense(transactionsProgramList);
    emit(CreateTablesInDataBaseState());
  }

  void fillWalletFromTransactionsProgramList(final List <TransactionClass> transactionsProgramList)
  {
    _fillBalanceFromTransactionsProgramList(transactionsProgramList);
    _fillMonthIncomeFromTransactionsProgramList(transactionsProgramList);
    _fillMonthExpenseFromTransactionsProgramList(transactionsProgramList);
  }

  void saveTransactionInWallet(TransactionClass transaction)
  {
    final DateTime currentDate = DateTime.now();
    final DateTime startMonthDate = DateTime(currentDate.year, currentDate.month, 1);
    final startNextMonthDate = DateTime(currentDate.year, currentDate.month + 1, 1);

    if (transaction.type == TransactionTypes.income) {
      balance += transaction.amountOfMoney;
      emit(SavingTransactionState());
    }

    else {
      balance -= transaction.amountOfMoney;
      emit(SavingTransactionState());
    }

    if(transaction.type == TransactionTypes.income && !transaction.date.isBefore(startMonthDate) && transaction.date.isBefore(startNextMonthDate))
    {
      monthIncome += transaction.amountOfMoney;
      emit(SavingTransactionState());

    }

    else if (transaction.type == TransactionTypes.expense && !transaction.date.isBefore(startMonthDate) && transaction.date.isBefore(startNextMonthDate))
    {
      monthExpense += transaction.amountOfMoney;
      emit(SavingTransactionState());
    }
  }

  void deleteTransactionFromWallet(TransactionClass transaction)
  {
    final DateTime currentDate = DateTime.now();
    final DateTime startMonthDate = DateTime(currentDate.year, currentDate.month, 1);
    final startNextMonthDate = DateTime(currentDate.year, currentDate.month + 1, 1);

    if (transaction.type == TransactionTypes.income) {
      balance -= transaction.amountOfMoney;
      emit(SavingTransactionState());
    }
    else {
      balance += transaction.amountOfMoney;
      emit(SavingTransactionState());
    }

    if(transaction.type == TransactionTypes.income && !transaction.date.isBefore(startMonthDate) && transaction.date.isBefore(startNextMonthDate))
    {
      monthIncome -= transaction.amountOfMoney;
      emit(SavingTransactionState());
    }
    else if (transaction.type == TransactionTypes.expense && !transaction.date.isBefore(startMonthDate) && transaction.date.isBefore(startNextMonthDate))
    {
      monthExpense -= transaction.amountOfMoney;
      emit(SavingTransactionState());
    }
  }
}
