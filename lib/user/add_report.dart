import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class AddReportPage extends StatefulWidget {
  final String patientId;
  AddReportPage({required this.patientId});

  @override
  _AddReportPageState createState() => _AddReportPageState();
}

class _AddReportPageState extends State<AddReportPage> {
  final TextEditingController _descriptionController = TextEditingController();

  Future<void> _addReport() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String? lid = prefs.getString('lid');
    String? url = prefs.getString('url');

    if (lid == null || url == null) {
      Fluttertoast.showToast(msg: "User ID or URL not found");
      return;
    }

    try {
      final response = await http.post(
        Uri.parse(url + "/add_report/"),
        body: {
          'pid': widget.patientId,
          'lid': lid,
          'description': _descriptionController.text,
        },
      );

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data['status'] == 'ok') {
          Fluttertoast.showToast(msg: "Report Added");
          Navigator.pop(context); // go back to reports list
        } else {
          Fluttertoast.showToast(msg: "Failed to add report");
        }
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Add Report")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _descriptionController,
              decoration: InputDecoration(labelText: "Description"),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _addReport,
              child: Text("Submit"),
            ),
          ],
        ),
      ),
    );
  }
}