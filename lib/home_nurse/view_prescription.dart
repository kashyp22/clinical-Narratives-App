
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class ViewPrescriptionsPage extends StatefulWidget {
  final String patientId; // pass patient ID

  ViewPrescriptionsPage({required this.patientId});

  @override
  _ViewPrescriptionsPageState createState() => _ViewPrescriptionsPageState();
}

class _ViewPrescriptionsPageState extends State<ViewPrescriptionsPage> {
  List<dynamic> _prescriptions = [];

  @override
  void initState() {
    super.initState();
    _fetchPrescriptions();
  }

  Future<void> _fetchPrescriptions() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String? url = prefs.getString('url'); // Base URL

    if (url == null) {
      Fluttertoast.showToast(
        msg: 'URL not found.',
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      return;
    }

    try {
      final response = await http.post(
        Uri.parse(url + "/nurse_view_prescription/"),
        body: {'pid': widget.patientId},
      );

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data['status'] == 'ok') {
          setState(() {
            _prescriptions = data['prescriptions'];
          });
        } else {
          Fluttertoast.showToast(
            msg: 'Failed to fetch prescriptions.',
            backgroundColor: Colors.red,
            textColor: Colors.white,
          );
        }
      } else {
        Fluttertoast.showToast(
          msg: 'Error: Failed to fetch prescriptions.',
          backgroundColor: Colors.red,
          textColor: Colors.white,
        );
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Error: $e',
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Prescriptions")),
      body: _prescriptions.isEmpty
          ? Center(child: Text("No prescriptions found"))
          : ListView.builder(
        itemCount: _prescriptions.length,
        itemBuilder: (context, index) {
          var prescription = _prescriptions[index];
          return Card(
            child: ListTile(
              title: Text("Doctor: ${prescription['DOCTOR__name']}"),
              subtitle: Text("Findings: ${prescription['findings']}"),
              trailing: Text(prescription['date']),
            ),
          );
        },
      ),
    );
  }
}