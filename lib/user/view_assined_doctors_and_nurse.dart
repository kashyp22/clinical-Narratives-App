import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AssignedStaffPage extends StatefulWidget {
  final String requestId;

  const AssignedStaffPage({super.key, required this.requestId});

  @override
  State<AssignedStaffPage> createState() => _AssignedStaffPageState();
}

class _AssignedStaffPageState extends State<AssignedStaffPage> {

  List assigned = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchAssigned();
  }

  Future<void> fetchAssigned() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String url = prefs.getString("url") ?? "";

    var response = await http.post(
      Uri.parse("${url}/view_assigned_staff/"),
      body: {
        "request_id": widget.requestId,
      },
    );

    if (response.statusCode == 200) {
      setState(() {
        assigned = json.decode(response.body);
        isLoading = false;
      });
    } else {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Assigned Staff"),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : assigned.isEmpty
          ? const Center(child: Text("No staff assigned yet"))
          : ListView.builder(
        itemCount: assigned.length,
        itemBuilder: (context, index) {
          final a = assigned[index];

          return Card(
            elevation: 4,
            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Text(
                    "Assignment Status : ${a['status']}",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),

                  const Divider(),

                  // Doctor
                  const Text(
                    "Doctor Details",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text("Name : ${a['DOCTOR__name']}"),
                  Text("Phone : ${a['DOCTOR__phone']}"),
                  Text("Email : ${a['DOCTOR__email']}"),

                  const SizedBox(height: 10),

                  // Nurse
                  const Text(
                    "Nurse Details",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  a['NURSE__name'] == null
                      ? const Text("Nurse not assigned")
                      : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Name : ${a['NURSE__name']}"),
                      Text("Phone : ${a['NURSE__phone']}"),
                      Text("Email : ${a['NURSE__email']}"),
                    ],
                  ),

                  const SizedBox(height: 6),

                  Text(
                    "Assigned on : ${a['date']}",
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
