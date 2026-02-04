import 'package:flutter/material.dart';
import 'package:a/login.dart';
import 'package:shared_preferences/shared_preferences.dart';

class IpInputPage extends StatefulWidget {
  const IpInputPage({Key? key}) : super(key: key);

  @override
  _IpInputPageState createState() => _IpInputPageState();
}

class _IpInputPageState extends State<IpInputPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _ipController = TextEditingController(text: "192.168.29.71");

  // Simple regex for validating IPv4 address format
  final RegExp _ipRegex = RegExp(
    r'^(?:[0-9]{1,3}\.){3}[0-9]{1,3}$',
  );

  void _confirmIp() async{
    if (_formKey.currentState!.validate()) {
      final ip = _ipController.text.trim();
      SharedPreferences sh = await SharedPreferences.getInstance();
      sh.setString("url", "http://${ip}:8000/myapp");
      sh.setString("img_url", "http://${ip}:8000/media/");
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (context) => LoginPage()));
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Enter IP Address"),
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextFormField(
                controller: _ipController,
                decoration: InputDecoration(
                  labelText: 'Enter IP Address',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.computer),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter an IP address';
                  } else if (!_ipRegex.hasMatch(value)) {
                    return 'Enter a valid IP address';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _confirmIp,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    backgroundColor: Colors.blueAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'Confirm',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
