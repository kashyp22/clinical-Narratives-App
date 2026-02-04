import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:url_launcher/url_launcher.dart';

class AmbulanceRequestStatusPage extends StatefulWidget {
  @override
  _AmbulanceRequestStatusPageState createState() =>
      _AmbulanceRequestStatusPageState();
}

class _AmbulanceRequestStatusPageState
    extends State<AmbulanceRequestStatusPage> {
  List requests = [];

  @override
  void initState() {
    super.initState();
    fetchRequests();
  }

  Future<void> fetchRequests() async {
    SharedPreferences sh = await SharedPreferences.getInstance();
    String baseUrl = sh.getString("url") ?? "";
    String? lid = sh.getString("lid");

    if (baseUrl.isEmpty || lid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Base URL or Login ID not found")),
      );
      return;
    }

    try {
      var response = await http.post(
        Uri.parse("$baseUrl/User_view_ambulance_request_status/"),
        body: {"lid": lid},
      );

      if (response.statusCode == 200) {
        var data = json.decode(response.body);
        setState(() {
          requests = data["requests"];
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to fetch requests")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  void _showTrackConfirmDialog(String lat,String lon) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Start Tracking"),
          content: Text("Do you want to track this ambulance trip?"),
          actions: [
            TextButton(
              child: Text("Cancel"),
              onPressed: () {
                Navigator.of(context).pop(); // close dialog
              },
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
              child: Text("Yes, Track"),
              onPressed: () {
                Navigator.of(context).pop(); // close dialog
                _startTracking(lat,lon);
              },
            ),
          ],
        );
      },
    );
  }

  void _startTracking(String lat,String lon) async{

    final String googleUrl = 'https://www.google.com/maps/search/?api=1&query=$lat,$lon';
    final Uri uri = Uri.parse(googleUrl);

    if (await canLaunchUrl(uri)) {
    // mode: LaunchMode.externalApplication ensures it opens in the Maps app if available
    await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
    throw 'Could not open the map.';
    }

    // TODO: Replace with actual tracking logic (e.g., navigate to Google Maps or tracking page)
    // ScaffoldMessenger.of(context).showSnackBar(
    //   SnackBar(content: Text("Tracking started for request $rid")),
    // );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Ambulance Request Status")),
      body: requests.isEmpty
          ? Center(child: Text("No requests found"))
          : ListView.builder(
        itemCount: requests.length,
        itemBuilder: (context, index) {
          var req = requests[index];
          return Card(
            margin: EdgeInsets.all(8),
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min, // ✅ prevents overflow
                children: [
                  Text("Patient: ${req['PATIENT__name']}",
                      style: TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16)),
                  SizedBox(height: 6),
                  Text(
                    "Ambulance: ${req['AMBULANCE__vehicle_name']} "
                        "(${req['AMBULANCE__reg_no']})",
                  ),
                  Text(
                    "Driver: ${req['AMBULANCE__driver_name']} | "
                        "Phone: ${req['AMBULANCE__phone']}",
                  ),
                  SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(req['status'],
                              style: TextStyle(color: Colors.blue)),
                          Text(req['date']),
                        ],
                      ),
                      if (req['status'] == "approved")
                        ElevatedButton(
                          onPressed: () =>
                              _showTrackConfirmDialog(req['AMBULANCE__latitude'],req['AMBULANCE__longitude']),
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green),
                          child: Text("Track"),
                        )
                      else
                        Text("Wait for approval",
                            style: TextStyle(color: Colors.grey)),
                    ],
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