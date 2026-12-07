import 'package:bloc/bloc.dart';
import 'package:expensivetracker/Classes/Plan.dart';
import 'package:expensivetracker/DataBase/TransactionDataBase.dart';

import 'package:expensivetracker/Classes/ProgramLists.dart';
import 'package:expensivetracker/Classes/TransactionClass.dart';
import 'package:expensivetracker/Classes/UserWallet.dart';
import 'StateManagment.dart';

class StateManagementLogic extends Cubit <FatherState>
{
  StateManagementLogic() : super(InitState());
  TransactionDataBase dataBase = TransactionDataBase();

  CreateInContext() async {
    await dataBase.createDatabaseAndTables();
    emit(CreateTablesInDataBaseState());
  }

  Future <bool> saveTransaction(TransactionClass transaction) async {
    /// Check the plans
    if (transaction.type == TransactionTypes.expense) {
      for (final Plan plan in ProgramLists.plansList)
      {
        if (!transaction.date.isBefore(plan.startDate) && transaction.date.isBefore(plan.endDate))
        {
          double expensedInPlanPeriod = plan.calcExpensedInPlanPeriod();

          if (plan.expensesLimit < (expensedInPlanPeriod + transaction.amountOfMoney) )
          {
            return false;
          }
        }
      }
    }

    await dataBase.insertInTransactionsTable(transaction);

    ProgramLists.transactionsProgramList.add(transaction);
    emit(SavingTransactionState());

    UserWallet().saveTransactionInWallet(transaction);

    return true;
    }

  Future <void> deleteTransaction(TransactionClass transaction) async {
    await dataBase.deleteTransaction(transaction.id!);

    UserWallet().deleteTransactionFromWallet(transaction);
    ProgramLists.transactionsProgramList.remove(transaction);
    emit(SavingTransactionState());
  }

  Future <void> addPlan(Plan plan) async {
    await dataBase.insertInPlanTable(plan);

    ProgramLists.plansList.add(plan);
    emit(AddPlan());
  }

  Future <void> deletePlan(Plan plan) async {
    await  dataBase.deletePlan(plan.id!);

    ProgramLists.plansList.remove(plan);
    emit(DeletePlanFromDataBaseState());
  }
}