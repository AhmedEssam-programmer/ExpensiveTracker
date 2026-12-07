import 'dart:io';
import 'dart:math';

abstract class MyString {

  static bool isDigit(String Character) {
    return Character.codeUnitAt(0) >= 48 && Character.codeUnitAt(0) <= 57;
  }


  static bool isNumber(String Text) {
    for (int i = 0; i < Text.length; i++) {
      if (!isDigit(Text[i])) {
        return false;
      }
    }

    return true;
  }

  static bool isCharacterPunct(String Char) {
    List<String> lPuncts = [
      ".", ",", "!", "?", ";", ":", "'", "\"",
      "-", "–", "—", "(", ")", "[", "]", "{",
      "}", "/", "\\", "|", "@", "#", "\$", "%",
      "^", "&", "*", "+", "=", "<", ">", "~", "`"
    ];

    return lPuncts.contains(Char);
  }

  static bool isCharacterSpace(String Char) {
    return Char == " ";
  }

  static bool isPunctExist(String Text) {
    for (int i = 0; i < Text.length; i++) {
      if (isCharacterPunct(Text[i])) {
        return true;
      }
    }

    return false;
  }

  static bool isSpaceExist(String Text) {
    return Text.contains(" ");
  }

  static bool isVowel(String OldChar) {
    String NewChar = OldChar.toLowerCase();

    return NewChar == "a" || NewChar == "e" || NewChar == "u" ||
        NewChar == "o" || NewChar == "i";
  }

  static bool isNumberExist(String Text)
  {
    for (int i = 0; i < Text.length; i++)
      {
        if(isNumber(Text[i]))
          {
            return true;
          }
      }

    return false;
  }

  static bool inputYesOrNo({String YesStatement = "yes", String NoStatement = "no", bool CaseSens = false}) {
    String? Response;

    while (CaseSens) {
      Response = stdin.readLineSync()!;

      if (Response == YesStatement) {
        return true;
      }

      else if (Response == NoStatement) {
        return false;
      }

      print("Input should be \"$YesStatement\" or \"$NoStatement\"\t");
      //return to the loop
    }

    while (!CaseSens) {
      Response = stdin.readLineSync()!;

      if (Response.toLowerCase() == YesStatement.toLowerCase()) {
        return true;
      }

      else if (Response.toLowerCase() == NoStatement.toLowerCase()) {
        return false;
      }
      print("Input should be \"$YesStatement\" or \"$NoStatement\"\t");
      //return to the loop

    }

    return false;
  }

  static bool containOneOf(final String text, final List <String> elements)
  {
    for(int i = 0; i < text.length; i++)
    {
      if(elements.contains(text[i]))
      {
        return true;
      }
    }

    return false;
  }


  static String inputStringInLength(int requiredLength)
  {
    String text = stdin.readLineSync()!;

    while(text.length != requiredLength)
      {
        print("Error: input must be $requiredLength characters. Try again:");
        text = stdin.readLineSync()!;
      }

      return text;
  }
  static String inputNumberString({int? length})
  {
    String number = "";

    if(length == null)
      {
        number = stdin.readLineSync()!;
      }
    else
      {
        number = inputStringInLength(length);
      }

    while (!isNumber(number))
    {
      print("Error: Input must be number. Try again");
      number = stdin.readLineSync()!;
    }

    return number;
  }

  static String inputTextString()
  {
    String Text = stdin.readLineSync()!;

  while (isNumberExist(Text))
    {
    print("Error: Input can not contain numbers. Try again");
    Text = stdin.readLineSync()!;
    }

    return Text;
  }

  static String inputAlphString()
  {
    String Text = inputTextString();

  while (isPunctExist(Text))
    {
    print("Error: Text should not contain punctuations. Try again:");
    Text = inputTextString();
    }

    return Text;
  }

  static String inputAlphNumString({int? length})
  {
    String text = "";

    if(length == null)
      {
        text = stdin.readLineSync()!;
      }
    else
      {
        text = inputStringInLength(length);
      }


  while (isPunctExist(text) || isSpaceExist(text))
    {
    print("Error: Text should not contain neither special characters nor white spaces. Try again:");
    text = stdin.readLineSync()!;
    }

    return text;
  }

  static String inputTextExcept(List <String> lExceptions, {bool NoNumbers = false})
  {

  String Text = "";
  String ErrorMessage = "Error: Input can not contain $lExceptions";

  if(NoNumbers){
  ErrorMessage += " Nor Numbers";
  }

  bool IsFound;

  do {
    IsFound = false;
    Text = stdin.readLineSync()!;

  for (int i = 0; i < Text.length; i++) {
    if (lExceptions.contains(Text[i]) || (NoNumbers && isDigit(Text[i]))) {
      IsFound = true;
      print(ErrorMessage);
      break;
    }
  }
  } while (IsFound == true);

  return Text;
  }


  static String inputStringExceptOneChar(String Exception)
  {
  String Text = "";
  bool IsFound;

  do
  {
    IsFound = false;
    Text = stdin.readLineSync()!;

    for (int i = 0; i < Text.length; i++) {
      if (Text[i] == Exception)
      {
        IsFound = true;
        print("Error: Input can not contain \"$Exception\". Try again:");
        break;
      }
    }
  } while (IsFound == true);

  return Text;
  }

  static List <String> splitMultipleDelims(String text, final List <String> delims) {
    List <String> words = [];
    int startPos = 0;


    for (int i = 0; i < text.length; i++) {
      if (delims.contains(text[i])) {
        if (startPos == i)
          {
            words.add("");
            startPos = i + 1;
          }
        else
          {
            words.add(text.substring(startPos, i));
            startPos = i + 1;
          }
      }
    }

    words.add(text.substring(startPos));
    return words;
  }

  static String myReplaceFirst(String Text, String WhatToRemove, String WhatToInsert, {int StartPos = 0})
  {
    return Text.substring(0, Text.indexOf(WhatToRemove, StartPos)) + WhatToInsert + Text.substring(Text.indexOf(WhatToRemove, StartPos) + WhatToRemove.length, Text.length);
  }

  static String myReplaceEvery(String Text, String WhatToRemove, String WhatToInsert)
  {
    String EditedText = Text;

    while(!EditedText.contains(WhatToRemove))
      {
        EditedText = myReplaceFirst(EditedText, WhatToRemove, WhatToInsert);
      }

    return EditedText;
  }

  static String inputStringIn_X_Words(int X, {String pattern = " "})
  {
    String Text = stdin.readLineSync()!;
    List <String> lWords = Text.split(pattern);

    while(lWords.length != X)
      {
        print("Text must be $X words. Try again: ");
        Text = stdin.readLineSync()!;
        lWords = Text.split(pattern);
      }

      return Text;
  }

  static String inputTextIn_X_Words(int X, {String pattern = " "})
  {
    String Text = inputTextString();
    List <String> lWords = Text.split(pattern);

    while(lWords.length != X)
    {
      print("Text must be $X words. Try again: ");
      Text = stdin.readLineSync()!;
      lWords = Text.split(pattern);
    }

    return Text;
  }

  static String inputAlphNumIn_X_Words(int X, {String pattern = " "})
  {
    String Text = inputAlphNumString();
    List <String> lWords = Text.split(pattern);

    while(lWords.length != X)
    {
      print("Text must be $X words. Try again: ");
      Text = stdin.readLineSync()!;
      lWords = Text.split(pattern);
    }

    return Text;
  }

  static String inputName({int numOfWords = 1, String pattern = " ", bool AcceptNumber = false})
  {
    String text = "";

    if (AcceptNumber)
      {
        text = inputAlphNumIn_X_Words(numOfWords, pattern: pattern);
      }
    else
      {
        text = inputTextIn_X_Words(numOfWords, pattern: pattern);
      }

    // Upper first letter
    return text.replaceFirst(text[0], text[0].toUpperCase());
  }

  static void printChar(String Char, int Repeat, {bool MakeLineAfter = false})
  {
    for (int i = 0; i < Repeat; i++)
      {
        stdout.write(Char);
      }

    if (MakeLineAfter)
      {
        stdout.write('\n');
      }
  }

  static void eraseLastCharacter(String text) => text = text.substring(0, text.length - 1);

}