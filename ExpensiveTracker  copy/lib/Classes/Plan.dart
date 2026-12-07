import 'package:expensivetracker/Classes/MyDate.dart';
import 'package:expensivetracker/Classes/ProgramLists.dart';
import 'package:expensivetracker/Classes/TransactionClass.dart';
import 'package:expensivetracker/DataBase/TransactionDataBase.dart';

import 'MyString.dart';

class Plan
{
  int? id;
  late DateTime startDate;
  late DateTime endDate;
  late double expensesLimit;

  Plan({this.id, required this.startDate, required this.endDate, required this.expensesLimit});

  double calcExpensedInPlanPeriod()
  {
    double sum = 0;

    for (final TransactionClass transaction in ProgramLists.transactionsProgramList)
      {
        if (!transaction.date.isBefore(startDate) && transaction.date.isBefore(endDate) && (transaction.type == TransactionTypes.expense))
          {
            sum += transaction.amountOfMoney;
          }
      }

    return sum;
  }

  factory Plan.fromDataBase(Map <dynamic, dynamic> objVars)
  {
    return Plan(
      id: objVars[PlanColumns.id],
      startDate: MyDate.convertDateStringToTime(objVars[PlanColumns.startDate]),
      endDate: MyDate.convertDateStringToTime(objVars[PlanColumns.endDate]),
      expensesLimit: objVars[PlanColumns.expenseLimit],
    );
  }
}