import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ReportsTab extends StatefulWidget {
  final int pid;
  const ReportsTab({super.key, required this.pid});

  @override
  State<ReportsTab> createState() => _ReportsTabState();
}

class _ReportsTabState extends State<ReportsTab> {
  List data = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  Future<void> fetchData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String ip = prefs.getString("ip") ?? "";

    var res = await http.post(
      Uri.parse("http://$ip:5000/view_reports/"),
      body: {"pid": widget.pid.toString()},
    );

    setState(() {
      data = json.decode(res.body);
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());

    return ListView.builder(
      itemCount: data.length,
      itemBuilder: (context, i) {
        final r = data[i];
        return Card(
          margin: const EdgeInsets.all(8),
          child: ListTile(
            title: Text("Nurse: ${r['NURSE__name'] ?? 'N/A'}"),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Description: ${r['description']}"),
                Text("Date: ${r['date']}"),
              ],
            ),
          ),
        );
      },
    );
  }
}
