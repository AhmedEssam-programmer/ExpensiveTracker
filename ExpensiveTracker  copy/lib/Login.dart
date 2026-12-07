import 'package:expensivetracker/mainscreen.dart';
import 'package:expensivetracker/Register.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class Login extends StatefulWidget {
  @override
State<StatefulWidget> createState()=> _Login();

}
class _Login extends State<Login> {
  bool isPassword = true;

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
                      return Register();
                    },
                  ),
                );
                print("Registration");
              },
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [Icon(Icons.app_registration), Text("Register")],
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
              "Login",
              style: TextStyle(
                color: Colors.blueAccent.shade700,
                fontSize: 35,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),


          Text("Email"),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child:
            Expanded(
              child: Container(
                child: TextFormField(
                  style: TextStyle(fontSize: 25, color: Colors.black),
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                    labelText: "Email",
                    hintText: "Ex.mo@gmail.com",
                    prefixIcon: Icon(Icons.email),
                    suffixIcon: Icon(Icons.edit),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: 10),

          Text("Password"),
          Expanded(
            child: Container(

              child: TextFormField(
                style: TextStyle(fontSize: 25, color: Colors.black),
                obscureText: isPassword,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                  labelText: "password",
                  hintText: "Ex.mo@123",
                  prefixIcon: Icon(Icons.email),
                  suffixIcon: IconButton(
                    icon: Icon(
                      isPassword ? Icons.visibility_off : Icons.visibility,
                    ),
                    onPressed: () {
                      setState(() {
                        isPassword = !isPassword;
                      });
                    },
                  ),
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
                shadowColor: Colors.grey,
                elevation: 5,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              onPressed: () {
                Navigator.of(context).push(MaterialPageRoute(
                  builder:(context){
                    return MainScreen();
                  },
                ));
                print("Login");
              },
              child: Text("Login"),
            ),
          ),
/*
          MaterialButton(
            onPressed: (){},
            color: Colors.blueGrey,
            textColor: Colors.black,
            child: Text("Login",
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




