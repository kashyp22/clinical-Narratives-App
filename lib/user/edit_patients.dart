import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class EditPatientPage extends StatefulWidget {
  final Map patient;

  const EditPatientPage({super.key, required this.patient});

  @override
  State<EditPatientPage> createState() => _EditPatientPageState();
}

class _EditPatientPageState extends State<EditPatientPage> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController nameController;
  late TextEditingController ageController;
  late TextEditingController phoneController;
  late TextEditingController emailController;
  late TextEditingController addressController;

  String gender = "";
  bool isLoading = false;

  @override
  void initState() {
    super.initState();

    nameController = TextEditingController(text: widget.patient['name']);
    ageController =
        TextEditingController(text: widget.patient['age'].toString());
    phoneController =
        TextEditingController(text: widget.patient['phone'].toString());
    emailController = TextEditingController(text: widget.patient['email']);
    addressController =
        TextEditingController(text: widget.patient['address']);
    gender = widget.patient['gender'];
  }

  Future<void> updatePatient() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String ip = prefs.getString("ip") ?? "";

      String url = prefs.getString('url') ?? '';


      var response = await http.post(
        Uri.parse(
            "$url/edit_patient/${widget.patient['id']}/"),
        body: {
          "name": nameController.text,
          "age": ageController.text,
          "gender": gender,
          "phone": phoneController.text,
          "email": emailController.text,
          "address": addressController.text,
        },
      );

      var data = json.decode(response.body);

      setState(() => isLoading = false);

      if (data['status'] == "success") {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Patient updated successfully")),
        );
        Navigator.pop(context, true);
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
        title: const Text("Edit Patient"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [

              buildField(nameController, "Name"),
              buildField(ageController, "Age",
                  keyboard: TextInputType.number),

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

              buildField(phoneController, "Phone",
                  keyboard: TextInputType.phone),
              buildField(emailController, "Email",
                  keyboard: TextInputType.emailAddress),
              buildField(addressController, "Address", maxLines: 3),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isLoading ? null : updatePatient,
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("Update Patient"),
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
        TextInputType keyboard = TextInputType.text,
        int maxLines = 1,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboard,
        maxLines: maxLines,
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
