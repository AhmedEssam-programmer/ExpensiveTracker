import 'package:bloc/bloc.dart';
import 'package:sqflite/sqflite.dart';
import 'package:expensivetracker/Classes/Plan.dart';

import 'package:expensivetracker/StateManagement/StateManagment.dart';
import 'package:expensivetracker/Classes/TransactionClass.dart';
import 'package:expensivetracker/DataBase/TransactionDataBase.dart';


class ProgramLists extends Cubit<FatherState>
{
  ProgramLists() : super(InitState());

  static List <TransactionClass> transactionsProgramList = [];
  static List <String> expenseCategoriesProgramList = [];
  static List <String> incomeCategoriesProgramList = [];
  static List <Plan> plansList = [];
  late List<Map> _filledListFormDataBase;
  final TransactionDataBase _dataBase = TransactionDataBase();

  Future<void> fillTransactionsProgramListFromDataBase(Database inOpen_db) async
  {
    _filledListFormDataBase = await _dataBase.getAllTransactionsTable(inOpen_db);
    transactionsProgramList = _filledListFormDataBase.map(
            (row) => TransactionClass.fromDataBase(row)
    ).toList();
    emit(CreateTablesInDataBaseState());
  }

  Future<void> fillExpenseCategoriesProgramListFromDataBase(Database inOpen_db) async
  {
    _filledListFormDataBase = await _dataBase.getAllExpenseCategoryTable(inOpen_db);
    expenseCategoriesProgramList = _filledListFormDataBase.map(
            (row) => row[CategoryColumns.category].toString()
    ).toList();
    emit(CreateTablesInDataBaseState());
  }

  Future<void> fillIncomeCategoriesProgramListFromDataBase(Database inOpen_db) async
  {
    _filledListFormDataBase = await _dataBase.getAllIncomeCategoryTable(inOpen_db);
    incomeCategoriesProgramList = _filledListFormDataBase.map(
            (row) => row[CategoryColumns.category].toString()
    ).toList();
    emit(CreateTablesInDataBaseState());
  }

  Future <void> fillPlansListFromDataBase(Database inOpen_db) async {
    _filledListFormDataBase = await _dataBase.getAllPlansTable(inOpen_db);
    plansList = _filledListFormDataBase.map(
        (row) => Plan.fromDataBase(row)
    ).toList();
    emit(CreateTablesInDataBaseState());
  }

  Future<void> fillAllListsFromDataBase(Database inOpen_db) async
  {
    await fillTransactionsProgramListFromDataBase(inOpen_db);
    await fillExpenseCategoriesProgramListFromDataBase(inOpen_db);
    await fillIncomeCategoriesProgramListFromDataBase(inOpen_db);
    await fillPlansListFromDataBase(inOpen_db);
  }


}
