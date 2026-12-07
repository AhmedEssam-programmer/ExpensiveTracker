import 'dart:math';

import 'package:sqflite/sqflite.dart';
import 'package:bloc/bloc.dart';
import 'package:expensivetracker/Classes/Plan.dart';
import 'package:expensivetracker/Classes/ProgramLists.dart';

import 'package:expensivetracker/Classes/TransactionClass.dart';
import 'package:expensivetracker/Classes/UserWallet.dart';
import 'package:expensivetracker/StateManagement/StateManagment.dart';

import '../Classes/MyDate.dart';



/// --------------------- Tables Columns --------------------------------------
class TransactionColumns {
  static const String id = "transaction_id";
  static const String amountOfMoney = "transaction_cost";
  static const String type = "transaction_type";
  static const String category = "transaction_category";
  static const String description = "transaction_description";
  static const String dateString = "transaction_date";
}
class CategoryColumns {
  static const String id = "category_id";
  static const String category = "category";
}
class PlanColumns
{
  static const String id = "plan_id";
  static const String startDate = "start_date";
  static const String endDate = "end_date";
  static const String expenseLimit = "expense_limit";
}
/// --------------------- End Of Tables Columns --------------------------------------


class TransactionDataBase extends Cubit<FatherState>{
  TransactionDataBase() : super(InitState());

  late Database database;

  /// -------------- Tables Names ----------------
  final String _transactionsTableName = "Transactions";
  final String _expenseCategoryTableName = "Expense";
  final String _incomeCategoryTableName = "Income";
  final String _planTableName = "Plan";
  final String _dataBaseExtension = ".sqlite";
  late final String _dataBaseName = _transactionsTableName + _dataBaseExtension;

  /// -------------- Default Categories ----------------
  final List <String> _defaultExpenseCategoriesList =
  [
    "Food",
    "Transportation",
    "Shopping",
    "Housing/Rent",
    "Bills & Utilities",
    "Health",
    "Entertainment",
    "Education",
    "Fitness",
    "Gifts"
  ];

  final List <String> _defaultIncomeCategoriesList = [
    "Salary",
    "Saving",
    "Investment",
    "Gift",
  ];

  /// ===============================================================================================
  ///
  Future<void> createDatabaseAndTables() async {
    database = await openDatabase(
        _dataBaseName,
        version: 1,
        onCreate: (Database db, int version) async {
          /// ***** Main DataBase Table *****
          await db.execute(
              'CREATE TABLE $_transactionsTableName ('
                  '${TransactionColumns.id} INTEGER PRIMARY KEY, ${TransactionColumns.amountOfMoney} REAL, ${TransactionColumns.type} TEXT,'
                  '${TransactionColumns.category} Text, ${TransactionColumns.description} TEXT, ${TransactionColumns.dateString} TEXT)'
          );
          emit(CreateTablesInDataBaseState());

          /// ****** Expense and Income Categories Tables ********
          await db.execute('CREATE TABLE $_expenseCategoryTableName ( ${CategoryColumns.id} INTEGER PRIMARY KEY, ${CategoryColumns.category} TEXT)');
          await db.execute('CREATE TABLE $_incomeCategoryTableName ( ${CategoryColumns.id} INTEGER PRIMARY KEY, ${CategoryColumns.category} TEXT)');
          emit(CreateTablesInDataBaseState());

          /// ******* Plans Table **********
          await db.execute('CREATE TABLE $_planTableName ( ${PlanColumns.id} INTEGER PRIMARY KEY, ${PlanColumns.startDate} TEXT,'
              '${PlanColumns.endDate} TEXT, ${PlanColumns.expenseLimit} REAL)');
          emit(CreateTablesInDataBaseState());

          /// -------------------------------- Fill Categories ------------------------------------------
          for (final String category in _defaultExpenseCategoriesList)
            {
              await insertInExpenseCategoryTable(category, passedDataBase: db);
            }
          emit(CreateTablesInDataBaseState());

          for (final String category in _defaultIncomeCategoriesList)
          {
            await insertInIncomeCategoryTable(category, passedDataBase: db);
          }
          emit(CreateTablesInDataBaseState());
        },
        onOpen: (Database inOpen_db)
        async {
          /// ----- Fill Program Lists ------
          await ProgramLists().fillAllListsFromDataBase(inOpen_db);

          /// ----- Fill User Wallet------
          UserWallet().fillWalletFromTransactionsProgramList(ProgramLists.transactionsProgramList);
        }
        );
  }

  /// -------------------------------------------------- Inserts --------------------------------------------
  Future<void> insertInTransactionsTable(TransactionClass transaction) async {
      await database.transaction((txn) async {
        int id = await txn.rawInsert(
            'INSERT INTO $_transactionsTableName(${TransactionColumns.amountOfMoney}, ${TransactionColumns.type}, '
                '${TransactionColumns.category}, ${TransactionColumns.description}, ${TransactionColumns.dateString}) '
                'VALUES(?, ?, ?, ?, ?)',
            [transaction.amountOfMoney, transaction.type, transaction.category, transaction.description, transaction.dateString]
        );
        transaction.id = id;
        emit(InsertTransactionInDataBaseState());
      });
  }

  Future<void> insertInExpenseCategoryTable(String category, {Database? passedDataBase}) async {
    if(passedDataBase == null) {
        await database.transaction((txn) async {
          int id1 = await txn.rawInsert(
              'INSERT INTO $_expenseCategoryTableName(${CategoryColumns.category}) VALUES(?)',
              [category]
          );
          emit(InsertExpenseCategoryInDataBaseState());

          ProgramLists.expenseCategoriesProgramList.add(category);
          emit(InsertExpenseCategoryInDataBaseState());
        });
      }

    else {
      await passedDataBase.transaction((txn) async {
        int id1 = await txn.rawInsert(
            'INSERT INTO $_expenseCategoryTableName(${CategoryColumns.category}) VALUES(?)',
            [category]
        );
        emit(InsertExpenseCategoryInDataBaseState());

        ProgramLists.expenseCategoriesProgramList.add(category);
        emit(InsertExpenseCategoryInDataBaseState());

      });
    }
  }

  Future<void> insertInIncomeCategoryTable(String category, {Database? passedDataBase}) async {
    if(passedDataBase == null)
      {
        await database.transaction((txn) async {
          int id1 = await txn.rawInsert(
              'INSERT INTO $_incomeCategoryTableName(${CategoryColumns.category}) '
                  'VALUES(?)',
              [category]
          );
          emit(InsertIncomeCategoryInDataBaseState());

          ProgramLists.incomeCategoriesProgramList.add(category);
          emit(InsertIncomeCategoryInDataBaseState());
        });
      }

    else {
      await passedDataBase.transaction((txn) async {
        int id1 = await txn.rawInsert(
            'INSERT INTO $_incomeCategoryTableName(${CategoryColumns.category}) '
                'VALUES(?)',
            [category]
        );
        emit(InsertIncomeCategoryInDataBaseState());

        ProgramLists.incomeCategoriesProgramList.add(category);
        emit(InsertIncomeCategoryInDataBaseState());
      });
    }
  }

  Future<void> insertInPlanTable(Plan plan) async {
    await database.transaction((txn) async {
      int id = await txn.rawInsert(
          'INSERT INTO $_planTableName(${PlanColumns.startDate}, ${PlanColumns.endDate}, ${PlanColumns.expenseLimit})'
              'VALUES(?, ?, ?)',
          [MyDate.convertToDateString(plan.startDate), MyDate.convertToDateString(plan.endDate), plan.expensesLimit]
      );
      plan.id = id;
      emit(InsertTransactionInDataBaseState());
    });
  }

  /// -------------------------------------------------- Getters --------------------------------------------
  Future<List<Map<String, Object?>>> getAllTransactionsTable(Database passedDataBase) async {
    return await passedDataBase.rawQuery("SELECT * FROM $_transactionsTableName");
  }

  Future<List<Map<String, Object?>>> getAllExpenseCategoryTable(Database passedDataBase) async {
    return await passedDataBase.rawQuery("SELECT * FROM $_expenseCategoryTableName");
  }

  Future<List<Map<String, Object?>>> getAllIncomeCategoryTable(Database passedDataBase) async {
    return await passedDataBase.rawQuery("SELECT * FROM $_incomeCategoryTableName");
  }

  Future<List<Map<String, Object?>>> getAllPlansTable(Database passedDataBase) async {
    return await passedDataBase.rawQuery("SELECT * FROM $_planTableName");
  }

/// -------------------------------------------------- Delete --------------------------------------------
  Future<void> deleteTransaction(int id)
  async {
    await database.rawDelete("DELETE FROM $_transactionsTableName WHERE ${TransactionColumns.id}=?",
        [id]
    );
    emit(DeleteTransactionFromDataBaseState());
  }

  Future<void> deletePlan(int id)
  async {
    await database.rawDelete("DELETE FROM $_planTableName WHERE ${PlanColumns.id}=?",
        [id]
    );
    emit(DeletePlan());
  }


}