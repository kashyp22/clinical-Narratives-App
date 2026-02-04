import 'dart:convert';
import 'package:a/ambulance/ambulance_home.dart';
import 'package:a/clinical_home_pages.dart';
import 'package:a/home_nurse/homenurse_home.dart';
import 'package:a/user/user_home.dart';
import 'package:a/user/user_reg.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscureText = true;

  void _login() async{
    if (_formKey.currentState!.validate()) {
      // Simulate login process
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Logging in...')),
      );


      String username = _usernameController.text.trim();
      String password = _passwordController.text.trim();

      SharedPreferences sh = await SharedPreferences.getInstance();
      String url = sh.getString('url') ?? '';
      if (url.isEmpty) {
        Fluttertoast.showToast(msg: "Server URL not found in SharedPreferences");
        return;
      }

      final urls = Uri.parse("$url/user_login_post/");
      // print(urlsl);
      print('===================');
      try {
        final response = await http.post(urls, body: {'username': username, 'password': password});
        if (response.statusCode == 200) {
          final responseData = jsonDecode(response.body);
          if (responseData['status'] == 'ok') {
            Fluttertoast.showToast(msg: 'Login Success');
            sh.setString("lid", responseData['lid'].toString());
            if (responseData['type'] == 'user') {
              Navigator.pushReplacement(
                  context, MaterialPageRoute(builder: (context) => UserHomePage()));
            }
            else if (responseData['type'] == 'ambulance') {
              Navigator.pushReplacement(
                  context, MaterialPageRoute(builder: (context) => AmbulanceHomePage()));
            }
            else if (responseData['type'] == 'home_nurse') {
              Navigator.pushReplacement(
                  context, MaterialPageRoute(builder: (context) => HomeNurseHomePage()));
            }
            else {
              Fluttertoast.showToast(msg: 'Group Not Found');
            }
          }else if(responseData['status'] == 'blocked'){
            Fluttertoast.showToast(msg: 'User is Blocked');
          }
          else {
            Fluttertoast.showToast(msg: 'User Not Found');
          }
        } else {
          Fluttertoast.showToast(msg: 'Network Error: ${response.statusCode}');
        }
      } catch (e) {
        Fluttertoast.showToast(msg: "Error: ${e.toString()}");
      }
      // Navigate to home page after successful login
      // Navigator.pushReplacementNamed(context, '/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.lightBlueAccent[200],
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.medical_information,
                  color: Colors.white,
                  size: 100,
                ),
                const SizedBox(height: 15),
                const Text(
                  "Welcome Back!",
                  style: TextStyle(
                    fontSize: 28,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Login to continue",
                  style: TextStyle(color: Colors.white70, fontSize: 15),
                ),
                const SizedBox(height: 40),

                // Login form
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      // Username Field
                      TextFormField(
                        controller: _usernameController,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.white,
                          prefixIcon:
                          const Icon(Icons.person, color: Colors.lightBlueAccent),
                          hintText: "Username",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Please enter your username";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),

                      // Password Field
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscureText,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.white,
                          prefixIcon:
                          const Icon(Icons.lock, color: Colors.lightBlueAccent),
                          hintText: "Password",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                            borderSide: BorderSide.none,
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureText
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              color: Colors.lightBlueAccent,
                            ),
                            onPressed: () {
                              setState(() {
                                _obscureText = !_obscureText;
                              });
                            },
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Please enter your password";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 35),

                      // Login Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _login,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.lightBlueAccent[300],
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            elevation: 5,
                          ),
                          child: const Text(
                            "Login",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.lightBlueAccent
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children:  [
                    Text(
                      "Don’t have an account? ",
                      style: TextStyle(color: Colors.white70),
                    ),
                    TextButton(
                      onPressed: (){
                        Navigator.pushReplacement(
                            context, MaterialPageRoute(builder: (context) => UserRegisterPage()));
                      },
                      child: Text( "Register",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          decoration: TextDecoration.underline,
                        ),)

                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }



}
