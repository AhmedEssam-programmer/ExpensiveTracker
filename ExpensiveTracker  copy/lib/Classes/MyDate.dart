import 'MyString.dart';

abstract class MyDate
{
  static bool isLeapYear(int year)
  {
    return (year % 400 == 0) || (year % 4 == 0 && year % 100 != 0);
  }


  static String convertToDateString(DateTime time)
  {
    final hour12 = time.hour % 12 == 0 ? 12 : time.hour % 12;
    final minute = time.minute.toString().padLeft(2, '0');
    final ampm = time.hour < 12 ? 'AM' : 'PM';
    final clock = '$hour12:$minute $ampm';

    return '${time.day}/${time.month}/${time.year}, $clock';
  }

  static DateTime convertDateStringToTime(String dateString)
  {
    List<String> splitDate = MyString.splitMultipleDelims(dateString, ['/', ',']);

    // splitDate[3] is like " 3:45 PM" (leading space from the ", ")
    final timePart = splitDate[3].trim();      // "3:45 PM"
    final parts = timePart.split(' ');          // ["3:45", "PM"]
    final hm = parts[0].split(':');             // ["3", "45"]

    int hour = int.parse(hm[0]);
    final int minute = int.parse(hm[1]);
    final bool isPM = parts[1].toUpperCase() == 'PM';

    if (isPM && hour != 12) hour += 12;
    if (!isPM && hour == 12) hour = 0;          // 12 AM -> 00

    return DateTime(
        int.parse(splitDate[2]),  // year
        int.parse(splitDate[1]),  // month
        int.parse(splitDate[0]),  // day
        hour,
        minute,
    );
  }

  static String showDateString(String transactionDateString)
  {
    List <String> splitDate = MyString.splitMultipleDelims(transactionDateString, ['/', ',']);

    DateTime transactionDate = DateTime(int.parse(splitDate[2]), int.parse(splitDate[1]), int.parse(splitDate[0]));

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final callDay = DateTime(transactionDate.year, transactionDate.month, transactionDate.day);
    final diffDays = today.difference(callDay).inDays;

    if (diffDays == 0) return "Today,${splitDate[3]}";
    else if (diffDays == 1) return "Yesterday,${splitDate[3]}";
    else return transactionDateString;
  }

  static int lastDayInMonth(int year, int month)
  {
    final List <int> daysInMonths = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];

    return isLeapYear(year) && month == 2 ? 29 : daysInMonths[month - 1];
  }



}