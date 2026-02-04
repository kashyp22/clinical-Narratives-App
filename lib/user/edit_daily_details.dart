import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class EditDailyDetailPage extends StatefulWidget {
  final String detailId;
  final String oldNotes, oldBp, oldSugar, oldHb, oldOxygen, oldPulse;

  EditDailyDetailPage({
    required this.detailId,
    required this.oldNotes,
    required this.oldBp,
    required this.oldSugar,
    required this.oldHb,
    required this.oldOxygen,
    required this.oldPulse,
  });

  @override
  _EditDailyDetailPageState createState() => _EditDailyDetailPageState();
}

class _EditDailyDetailPageState extends State<EditDailyDetailPage> {
  late TextEditingController _notesController;
  late TextEditingController _bpController;
  late TextEditingController _sugarController;
  late TextEditingController _hbController;
  late TextEditingController _oxygenController;
  late TextEditingController _pulseController;

  @override
  void initState() {
    super.initState();
    _notesController = TextEditingController(text: widget.oldNotes);
    _bpController = TextEditingController(text: widget.oldBp);
    _sugarController = TextEditingController(text: widget.oldSugar);
    _hbController = TextEditingController(text: widget.oldHb);
    _oxygenController = TextEditingController(text: widget.oldOxygen);
    _pulseController = TextEditingController(text: widget.oldPulse);
  }

  Future<void> _editDailyDetail() async {
    final prefs = await SharedPreferences.getInstance();
    String? url = prefs.getString('url');

    if (url == null) {
      Fluttertoast.showToast(msg: "Base URL not found");
      return;
    }

    try {
      final response = await http.post(
        Uri.parse(url + "/edit_daily_detail/"),
        body: {
          'did': widget.detailId,
          'notes': _notesController.text,
          'bp': _bpController.text,
          'sugar': _sugarController.text,
          'hb': _hbController.text,
          'oxygen': _oxygenController.text,
          'pulse': _pulseController.text,
        },
      );

      var data = jsonDecode(response.body);
      if (data['status'] == 'ok') {
        Fluttertoast.showToast(msg: "Daily Detail Updated");
        Navigator.pop(context); // go back to list
      } else {
        Fluttertoast.showToast(msg: "Failed to update detail");
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Edit Daily Detail")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(controller: _notesController, decoration: InputDecoration(labelText: "Notes")),
            TextField(controller: _bpController, decoration: InputDecoration(labelText: "BP")),
            TextField(controller: _sugarController, decoration: InputDecoration(labelText: "Sugar")),
            TextField(controller: _hbController, decoration: InputDecoration(labelText: "HB")),
            TextField(controller: _oxygenController, decoration: InputDecoration(labelText: "Oxygen")),
            TextField(controller: _pulseController, decoration: InputDecoration(labelText: "Pulse")),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _editDailyDetail,
              child: Text("Update"),
            ),
          ],
        ),
      ),
    );
  }
}