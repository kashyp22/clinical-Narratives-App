import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class AmbulanceRequestsPage extends StatefulWidget {
  @override
  _AmbulanceRequestsPageState createState() => _AmbulanceRequestsPageState();
}

class _AmbulanceRequestsPageState extends State<AmbulanceRequestsPage> {
  List<dynamic> _requests = [];

  @override
  void initState() {
    super.initState();
    _fetchRequests();
  }

  Future<void> _fetchRequests() async {
    final prefs = await SharedPreferences.getInstance();
    String? lid = prefs.getString('lid'); // ambulance login id
    String? url = prefs.getString('url'); // base url

    if (lid == null || url == null) {
      Fluttertoast.showToast(msg: "Login ID or URL not found");
      return;
    }

    try {
      final response = await http.post(
        Uri.parse(url + "/view_ambulance_requests/"),
        body: {'lid': lid},
      );

      var data = jsonDecode(response.body);
      if (data['status'] == 'ok') {
        setState(() {
          _requests = data['requests'];
        });
      } else {
        Fluttertoast.showToast(msg: "Failed to fetch requests");
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Error: $e");
    }
  }

  Future<void> _updateRequestStatus(String rid, String action) async {
    final prefs = await SharedPreferences.getInstance();
    String? url = prefs.getString('url');

    if (url == null) {
      Fluttertoast.showToast(msg: "Base URL not found");
      return;
    }

    try {
      final response = await http.post(
        Uri.parse(url + "/${action}_ambulance_request/"),
        body: {'rid': rid},
      );

      var data = jsonDecode(response.body);
      if (data['status'] == 'ok') {
        Fluttertoast.showToast(msg: "Request $action successfully");
        _fetchRequests(); // refresh list
      } else {
        Fluttertoast.showToast(msg: "Failed to $action request");
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Error: $e");
    }
  }

  void _showConfirmDialog(String rid) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Confirm Trip Completion"),
          content: Text("Are you sure you want to mark this trip as completed?"),
          actions: [
            TextButton(
              child: Text("Cancel"),
              onPressed: () {
                Navigator.of(context).pop(); // close dialog
              },
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
              child: Text("Yes, Complete"),
              onPressed: () {
                Navigator.of(context).pop(); // close dialog
                _updateRequestStatus(rid, "complete_trip"); // call backend
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Ambulance Requests")),
      body: _requests.isEmpty
          ? Center(child: Text("No requests found"))
          : ListView.builder(
        itemCount: _requests.length,
        itemBuilder: (context, index) {
          var req = _requests[index];
          return Card(
            child: ListTile(
              title: Text("Patient: ${req['PATIENT__name']}"),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Phone: ${req['PATIENT__phone']}"),
                  Text("Ambulance: ${req['AMBULANCE__vehicle_name']} (${req['AMBULANCE__reg_no']})"),
                  Text("Driver: ${req['AMBULANCE__driver_name']}"),
                  Text("Status: ${req['status']}"),
                  Text("Date: ${req['date']}"),
                  SizedBox(height: 10),
                  Row(
                    children: [
                      // Show Approve/Reject only if status is "pending"
                      if (req['status'] == "pending") ...[
                        ElevatedButton(
                          onPressed: () => _updateRequestStatus(req['id'].toString(), "approve"),
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                          child: Text("Approve"),
                        ),
                        SizedBox(width: 10),
                        ElevatedButton(
                          onPressed: () => _updateRequestStatus(req['id'].toString(), "reject"),
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                          child: Text("Reject"),
                        ),
                      ],

                      // Show Trip Completed only if status is "approved"
// Inside your ListView.builder Row
                      if (req['status'] == "approved") ...[
                        ElevatedButton(
                          onPressed: () {
                            _showConfirmDialog(req['id'].toString());
                          },
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                          child: Text("Trip Completed"),
                        ),
                      ],                    ],
                  )
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

