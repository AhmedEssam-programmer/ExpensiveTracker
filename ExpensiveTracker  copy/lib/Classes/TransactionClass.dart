import 'package:expensivetracker/Classes/MyDate.dart';
import 'package:expensivetracker/Classes/MyString.dart';
import 'package:expensivetracker/DataBase/TransactionDataBase.dart';

class TransactionTypes
{
  static const String income = "income";
  static const String expense = "expense";
}

class TransactionClass {
  int? id;
  late double amountOfMoney;
  late String type;
  late String category;
  late String description;
  late DateTime date;
  late String dateString;

  TransactionClass({
    this.id,
    required this.amountOfMoney,
    required this.type,
    required this.category,
    required this.date,
    this.description = "No Description",
})
  {
    dateString = MyDate.convertToDateString(date);
  }


  factory TransactionClass.fromDataBase(Map <dynamic, dynamic> objVars)
  {
    return TransactionClass(
        id: objVars[TransactionColumns.id],
        amountOfMoney: objVars[TransactionColumns.amountOfMoney],
        type: objVars[TransactionColumns.type],
        category: objVars[TransactionColumns.category],
        description: objVars[TransactionColumns.description],
        date: MyDate.convertDateStringToTime(objVars[TransactionColumns.dateString])
    );
  }
}