import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class SendAmbulanceRequestPage extends StatefulWidget {
  @override
  _SendAmbulanceRequestPageState createState() => _SendAmbulanceRequestPageState();
}

class _SendAmbulanceRequestPageState extends State<SendAmbulanceRequestPage> {
  List patients = [];
  String? selectedPatientId;
  String? ambulanceId;
  String message = "";

  @override
  void initState() {
    super.initState();
    loadAmbulanceId();
    fetchPatients();
  }

  Future<void> loadAmbulanceId() async {
    SharedPreferences sh = await SharedPreferences.getInstance();
    ambulanceId = sh.getString("ambulance_id"); // store ambulance id in shared pref earlier
  }

  Future<void> fetchPatients() async {
    SharedPreferences sh = await SharedPreferences.getInstance();
    String baseUrl = sh.getString("url") ?? "";

    var response = await http.post(Uri.parse("$baseUrl/view_patients/"),body:{
      "lid":sh.getString('lid'
      )} );
    if (response.statusCode == 200) {
      var data = json.decode(response.body);
      setState(() {
        patients = data;
      });
    }
  }

  Future<void> sendRequest() async {
    if (selectedPatientId == null || ambulanceId == null) {
      setState(() {
        message = "Please select a patient and ensure ambulance ID is set.";
      });
      return;
    }

    SharedPreferences sh = await SharedPreferences.getInstance();
    String baseUrl = sh.getString("url") ?? "";

    var response = await http.post(
      Uri.parse("$baseUrl/send_ambulance_request/"),
      body: {
        "pid": selectedPatientId!,
        "aid": ambulanceId!,
      },
    );

    if (response.statusCode == 200) {
      var data = json.decode(response.body);
      setState(() {
        message = data["message"];
      });
    } else {
      setState(() {
        message = "Error sending request";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Send Ambulance Request")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            DropdownButtonFormField<String>(
              value: selectedPatientId,
              hint: Text("Select Patient"),
              items: patients.map<DropdownMenuItem<String>>((patient) {
                return DropdownMenuItem<String>(
                  value: patient['id'].toString(),
                  child: Text("${patient['name']} (${patient['phone']})"),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedPatientId = value;
                });
              },
            ),
            SizedBox(height: 20),
            ElevatedButton(onPressed: sendRequest, child: Text("Send Request")),
            SizedBox(height: 20),
            Text(message, style: TextStyle(color: Colors.green)),
          ],
        ),
      ),
    );
  }
}