
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class EditReportPage extends StatefulWidget {
  final String reportId;
  final String oldDescription;

  EditReportPage({required this.reportId, required this.oldDescription});

  @override
  _EditReportPageState createState() => _EditReportPageState();
}

class _EditReportPageState extends State<EditReportPage> {
  late TextEditingController _descriptionController;

  @override
  void initState() {
    super.initState();
    _descriptionController = TextEditingController(text: widget.oldDescription);
  }

  Future<void> _editReport() async {
    final prefs = await SharedPreferences.getInstance();
    String? url = prefs.getString('url');

    try {
      final response = await http.post(
        Uri.parse(url! + "/edit_report/"),
        body: {
          'rid': widget.reportId,
          'description': _descriptionController.text,
        },
      );

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data['status'] == 'ok') {
          Fluttertoast.showToast(msg: "Report Updated");
          Navigator.pop(context);
        }
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Edit Report")),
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
              onPressed: _editReport,
              child: Text("Update"),
            ),
          ],
        ),
      ),
    );
  }
}