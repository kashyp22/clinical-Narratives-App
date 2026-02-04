import 'dart:convert';
import 'package:a/login.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class UserRegisterPage extends StatefulWidget {
  const UserRegisterPage({super.key});

  @override
  State<UserRegisterPage> createState() => _UserRegisterPageState();
}

class _UserRegisterPageState extends State<UserRegisterPage> {
  final _formKey = GlobalKey<FormState>();

  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  final emailController = TextEditingController();
  final nameController = TextEditingController();
  final placeController = TextEditingController();
  final postController = TextEditingController();
  final pinController = TextEditingController();
  final phoneController = TextEditingController();

  String gender = "Male";
  bool isLoading = false;

  Future<void> registerUser() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String url = prefs.getString("url") ?? "";

      var response = await http.post(
        Uri.parse("$url/register_user/"),
        body: {
          "username": usernameController.text,
          "password": passwordController.text,
          "email": emailController.text,
          "name": nameController.text,
          "gender": gender,
          "place": placeController.text,
          "post": postController.text,
          "pin": pinController.text,
          "phone": phoneController.text,
        },
      );

      var data = json.decode(response.body);

      setState(() => isLoading = false);

      if (data['status'] == "success") {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Registration successful")),
        );
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (context) => LoginPage()));


      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data['message'])),
        );
      }
    } catch (e) {
      setState(() => isLoading = false);
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("User Registration"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [

              buildField(usernameController, "Username"),
              buildField(passwordController, "Password", isPassword: true),
              buildField(emailController, "Email",
                  keyboard: TextInputType.emailAddress),
              buildField(nameController, "Name"),

              DropdownButtonFormField(
                value: gender,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: "Gender",
                ),
                items: const [
                  DropdownMenuItem(value: "Male", child: Text("Male")),
                  DropdownMenuItem(value: "Female", child: Text("Female")),
                  DropdownMenuItem(value: "Other", child: Text("Other")),
                ],
                onChanged: (value) {
                  setState(() => gender = value!);
                },
              ),

              const SizedBox(height: 12),

              buildField(placeController, "Place"),
              buildField(postController, "Post"),
              buildField(pinController, "PIN",
                  keyboard: TextInputType.number),
              buildField(phoneController, "Phone",
                  keyboard: TextInputType.phone),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isLoading ? null : registerUser,
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("Register"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildField(
      TextEditingController controller,
      String label, {
        bool isPassword = false,
        TextInputType keyboard = TextInputType.text,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        obscureText: isPassword,
        keyboardType: keyboard,
        validator: (value) =>
        value!.isEmpty ? "Enter $label" : null,
        decoration: InputDecoration(
          border: const OutlineInputBorder(),
          labelText: label,
        ),
      ),
    );
  }
}
