

import 'package:sqflite/sqflite.dart';

class Expensivedatabase {
  Database? db;

  createDatabseAndTable() async {
    db = await openDatabase(
      'comp.db',
      version: 1,
      onCreate: (d, i) async {
        // لازم القوس ")" في الآخر يقفل الجدول، وإلا SQL هيفشل
        await d.execute("CREATE TABLE totalincome"
            "(numberoftransaction INTEGER PRIMARY KEY AUTOINCREMENT,"
            "income TEXT,"
            "expenses TEXT,"
            "Amount INTEGER)");
        print("Table Created !");
      },
      onOpen: (d) {
        print("Database open");
      },
    );
  }

  InsertIncome({
    required String income,
    required String expensses,
    required int amount,
  }) async {
    await db!.transaction((txn) async {
      // لازم await قبل rawInsert وإلا الـ transaction ممكن تقفل
      // قبل ما عملية الإضافة تخلص فعليًا في القرص
      await txn.rawInsert(
        "INSERT INTO totalincome(income,expenses,Amount) values (?,?,?)",
        [income, expensses, amount],
      );
      print("Totalincome Inserted");
    });
  }

  // ✅ جديد: يجيب كل الصفوف المخزّنة في الجدول، الأحدث أولًا
  Future<List<Map<String, dynamic>>> getAllTransactions() async {
    if (db == null) return [];
    final result = await db!.query(
      'totalincome',
      orderBy: 'numberoftransaction DESC',
    );
    return result;
  }

  // اختياري: مسح صف عن طريق رقمه لو حبيت تعمل ميزة حذف بعدين
  Future<void> deleteTransaction(int id) async {
    if (db == null) return;
    await db!.delete(
      'totalincome',
      where: 'numberoftransaction = ?',
      whereArgs: [id],
    );
  }
}






















/*
import 'package:sqflite/sqflite.dart';



class Expensivedatabase {

  Database? db;
  createDatabseAndTable()async{
    db=await openDatabase(
      'comp.db',
      version:1,
      onCreate:(d,i)async{
        await d.execute("CREATE TABLE totalincome"
            "(numberoftransaction INTEGER PRIMARY KEY AUTOINCREMENT,"
            "income TEXT,"
            "expenses TEXT,"
            "Amount INTEGER)"
        );
        print("Table Created !");

      },
      onOpen: (d){
        print("Database open");
      }

    );

  }
  InsertIncome({required String income,
    required String expenses,
    required int amount})async{
    await db!.transaction(
        (txn)async{
          await txn.rawInsert("INSERT INTO totalincome(income,expenses,Amount) values "
              "(?,?,?)",
            [income,expenses,amount]
          );
          print("Totalincome Inserted");
        }
    );
  }

  Future<List<Map<String, dynamic>>> getAllTransactions() async {
    if (db == null) return [];
    final result = await db!.query(
      'totalincome',
      orderBy: 'numberoftransaction DESC',
    );
    return result;
  }

  // اختياري: مسح صف عن طريق رقمه لو حبيت تعمل ميزة حذف بعدين
  Future<void> deleteTransaction(int id) async {
    if (db == null) return;
    await db!.delete(
      'totalincome',
      where: 'numberoftransaction = ?',
      whereArgs: [id],
    );
  }
}

*/
