import 'dart:convert';
import 'package:a/home_nurse/prediction.dart';
import 'package:a/home_nurse/view_daily_details.dart';
import 'package:a/home_nurse/view_prescription.dart';
import 'package:a/home_nurse/view_report.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

class View_patient_summary extends StatefulWidget {
  @override
  _View_patient_summaryState createState() => _View_patient_summaryState();
}

class _View_patient_summaryState extends State<View_patient_summary> {
  List<dynamic> _patients = [];
  String img="";

  @override
  void initState() {
    super.initState();
    _fetchAssignedPatients();
  }

  Future<void> _fetchAssignedPatients() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String? lid = prefs.getString('lid'); // Nurse login ID
    String? url = prefs.getString('url'); // Base URL
    img = prefs.getString('img_url').toString(); // Base URL

    if (lid == null || url == null) {
      Fluttertoast.showToast(msg: 'User ID or URL not found.');
      return;
    }
    try {
      final response = await http.post(
        Uri.parse(url + "/home_nurse_view_assigned_patients/"),
        body: {'lid': lid},
      );
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data['status'] == 'ok') {
          setState(() {
            _patients = data['patients'];
          });
        } else {
          Fluttertoast.showToast(msg: 'Failed to fetch patients.');
        }
      } else {
        Fluttertoast.showToast(msg: 'Error: Failed to fetch patients.');
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Error: $e');
    }
  }

  Future<void> _callDoctor(String phone) async {
    final Uri launchUri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    } else {
      Fluttertoast.showToast(msg: "Could not launch dialer");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Assigned Patients")),
      body: _patients.isEmpty
          ? Center(child: Text("No patients assigned"))
          : ListView.builder(
        itemCount: _patients.length,
        itemBuilder: (context, index) {
          var patient = _patients[index];
          String patientId = patient['REQUEST__PATIENT__id'].toString();

          return Card(
            margin: EdgeInsets.all(12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Patient Header
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundImage: NetworkImage(
                            img+patient['REQUEST__PATIENT__image']
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(patient['REQUEST__PATIENT__name'],
                                style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold)),
                            Text("Age: ${patient['REQUEST__PATIENT__age']} | Gender: ${patient['REQUEST__PATIENT__gender']}"),
                            Text("Phone: ${patient['REQUEST__PATIENT__phone']}"),
                          ],
                        ),
                      ),
                      // Chip(
                      //   label: Text(patient['REQUEST__status']),
                      //   backgroundColor: Colors.green.shade100,
                      // ),
                      
                      TextButton(onPressed: (){

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PredictionPage(patientId: patient['REQUEST__PATIENT__id']),
                          ),
                        );
                      }, child: Row(
                        children: [
                          Text("Summary",style: TextStyle(color: Colors.grey),),
                          Icon(Icons.navigate_next)
                        ],
                      ))
                    ],
                  ),

                  // Divider(height: 20),
                  //
                  // // Doctor Details Section
                  // Text("Doctor Details",
                  //     style: TextStyle(
                  //         fontSize: 16, fontWeight: FontWeight.bold)),
                  // SizedBox(height: 6),
                  // Text("Name: ${patient['DOCTOR__name']}"),
                  // Text("Gender: ${patient['DOCTOR__gender']}"),
                  // Text("Email: ${patient['DOCTOR__email']}"),
                  // Row(
                  //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  //   children: [
                  //     Text("Phone: ${patient['DOCTOR__phone']}"),
                  //     IconButton(
                  //       icon: Icon(Icons.call, color: Colors.green),
                  //       onPressed: () {
                  //         _callDoctor(patient['DOCTOR__phone'].toString());
                  //       },
                  //     ),
                  //   ],
                  // ),
                  //
                  // Divider(height: 20),
                  //
                  // // Action Buttons
                  // Row(
                  //   mainAxisAlignment: MainAxisAlignment.spaceAround,
                  //   children: [
                  //     _buildActionButton(
                  //       icon: Icons.description,
                  //       label: "Prescriptions",
                  //       color: Colors.purple,
                  //       onTap: () {
                  //         Navigator.push(
                  //           context,
                  //           MaterialPageRoute(
                  //             builder: (context) =>
                  //                 ViewPrescriptionsPage(patientId: patientId),
                  //           ),
                  //         );
                  //       },
                  //     ),
                  //     _buildActionButton(
                  //       icon: Icons.assignment,
                  //       label: "Reports",
                  //       color: Colors.indigo,
                  //       onTap: () {
                  //         Navigator.push(
                  //           context,
                  //           MaterialPageRoute(
                  //             builder: (context) =>
                  //                 ReportPage(patientId: patientId),
                  //           ),
                  //         );
                  //       },
                  //     ),
                  //     _buildActionButton(
                  //       icon: Icons.analytics,
                  //       label: "Daily Reports",
                  //       color: Colors.orange,
                  //       onTap: () {
                  //         Navigator.push(
                  //           context,
                  //           MaterialPageRoute(
                  //             builder: (context) =>
                  //                 DailyDetailsPage(patientId: patientId),
                  //           ),
                  //         );
                  //       },
                  //     ),
                  //   ],
                  // ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildActionButton(
      {required IconData icon,
        required String label,
        required Color color,
        required VoidCallback onTap}) {
    return Column(
      children: [
        IconButton(icon: Icon(icon, color: color, size: 28), onPressed: onTap),
        Text(label, style: TextStyle(fontSize: 12)),
      ],
    );
  }
}