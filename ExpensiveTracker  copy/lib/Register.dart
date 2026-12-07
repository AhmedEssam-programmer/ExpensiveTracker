import 'package:expensivetracker/mainScreen.dart';
import 'package:expensivetracker/Login.dart';
import 'package:flutter/material.dart';

class Register extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.grey,
        title: Text("Expensive Tracker"),
        leading: Icon(Icons.attach_money, color: Colors.green.shade900),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 15),
            child: InkWell(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) {
                      return Login();
                    },
                  ),
                );
                print("login");
              },
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [Icon(Icons.login), Text("Login")],
              ),
            ),
          ),
        ],
      ),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              "Register",
              style: TextStyle(
                color: Colors.blueAccent.shade700,
                fontSize: 35,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),

          Text("username"),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Expanded(
              child: Container(
                child: TextFormField(
                  style: TextStyle(fontSize: 25, color: Colors.black),
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                    labelText: "username",
                    hintText: "Ex.Ahmed,...",
                    prefixIcon: Icon(Icons.person),
                    suffixIcon: Icon(Icons.edit),
                  ),
                ),
              ),
            ),
          ),
          Text("Email"),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Expanded(
              child: Container(
                child: TextFormField(
                  style: TextStyle(fontSize: 25, color: Colors.black),
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                    labelText: "Email",
                    hintText: "Enter Email address",
                    prefixIcon: Icon(Icons.email),
                    suffixIcon: Icon(Icons.edit),
                  ),
                ),
              ),
            ),
          ),

          Text("Password"),
          Expanded(
            child: Container(
              child: TextFormField(
                style: TextStyle(fontSize: 25, color: Colors.black12),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25),
                    borderSide: BorderSide.none,
                  ),
                  labelText: "password",
                  hintText: "Enter password ",
                  prefixIcon: Icon(Icons.password),
                  suffixIcon: Icon(Icons.remove_red_eye),
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(30.0),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) {
                      return MainScreen();
                    },
                  ),
                );
                print("Register");
              },
              child: Text("Register"),
            ),
          ),
          /*
          MaterialButton(
            onPressed: () {},

            color: Colors.blueGrey,
            textColor: Colors.black,
            child: Text("Register",
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),),
          ),
*/
        ],
      ),
    );
  }
}
