import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class PrescriptionsTab extends StatefulWidget {
  final int pid;
  const PrescriptionsTab({super.key, required this.pid});

  @override
  State<PrescriptionsTab> createState() => _PrescriptionsTabState();
}

class _PrescriptionsTabState extends State<PrescriptionsTab> {
  List data = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  Future<void> fetchData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String ip = prefs.getString("url") ?? "";

    var res = await http.post(
      Uri.parse("${ip}/view_prescriptions/"),
      body: {"pid": widget.pid.toString()},
    );

    setState(() {
      data = json.decode(res.body);
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,   // ✅ background set to white
      appBar: AppBar(
        title: const Text("Prescriptions"),   // ✅ added AppBar
        backgroundColor: Colors.blue,         // optional: customize color
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
        itemCount: data.length,
        itemBuilder: (context, i) {
          final p = data[i];
          return Card(
            margin: const EdgeInsets.all(8),
            child: ListTile(
              title: Text("Doctor: ${p['DOCTOR__name']}"),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Findings: ${p['findings']}"),
                  Text("Date: ${p['date']}"),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}