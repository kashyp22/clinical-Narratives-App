// import 'dart:convert';
// import 'package:a/user/user_view_prediction.dart';
// import 'package:a/user/view_daily_details.dart';
// import 'package:a/user/view_prescription.dart';
// import 'package:a/user/view_report.dart';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'package:shared_preferences/shared_preferences.dart';
//
// import 'add_patients.dart';
// import 'edit_patients.dart';
// import 'add_request.dart';
// import 'view_req_status.dart';
//
// class ViewPatientsPage extends StatefulWidget {
//   const ViewPatientsPage({super.key});
//
//   @override
//   State<ViewPatientsPage> createState() => _ViewPatientsPageState();
// }
//
// class _ViewPatientsPageState extends State<ViewPatientsPage> {
//   List patients = [];
//   bool isLoading = true;
//
//   @override
//   void initState() {
//     super.initState();
//     fetchPatients();
//   }
//
//   Future<void> fetchPatients() async {
//     try {
//       SharedPreferences prefs = await SharedPreferences.getInstance();
//       String lid = prefs.getString("lid") ?? "";
//       String url = prefs.getString("url") ?? "";
//
//       var response = await http.post(
//         Uri.parse("$url/view_patients/"),
//         body: {'lid': lid},
//       );
//
//       if (response.statusCode == 200) {
//         setState(() {
//           patients = json.decode(response.body);
//           isLoading = false;
//         });
//       }
//     } catch (e) {
//       setState(() => isLoading = false);
//     }
//   }
//
//   Future<void> deletePatient(int id) async {
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//     String url = prefs.getString("url") ?? "";
//
//     var response = await http.post(
//       Uri.parse("$url/delete_patient/$id/"),
//     );
//
//     var data = json.decode(response.body);
//
//     if (data['status'] == "success") {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Patient deleted successfully")),
//       );
//       fetchPatients();
//     }
//   }
//
//   void confirmDelete(int id) {
//     showDialog(
//       context: context,
//       builder: (_) => AlertDialog(
//         title: const Text("Delete Patient"),
//         content: const Text("Are you sure you want to delete this patient?"),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text("Cancel"),
//           ),
//           ElevatedButton(
//             style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
//             onPressed: () {
//               Navigator.pop(context);
//               deletePatient(id);
//             },
//             child: const Text("Delete"),
//           ),
//         ],
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("View Patients"),
//         centerTitle: true,
//       ),
//       floatingActionButton: FloatingActionButton(
//         onPressed: () {
//           Navigator.push(
//               context,
//               MaterialPageRoute(builder: (_) => const AddPatientPage()));
//         },
//         child: const Icon(Icons.add),
//       ),
//       body: isLoading
//           ? const Center(child: CircularProgressIndicator())
//           : patients.isEmpty
//           ? const Center(child: Text("No patients found"))
//           : ListView.builder(
//         itemCount: patients.length,
//         padding: const EdgeInsets.all(10),
//         itemBuilder: (context, index) {
//           final p = patients[index];
//
//           return Card(
//             elevation: 5,
//             shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(12)),
//             margin: const EdgeInsets.symmetric(vertical: 8),
//             child: Padding(
//               padding: const EdgeInsets.all(12),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   /// HEADER
//                   Row(
//                     children: [
//                       const Icon(Icons.person,
//                           size: 30, color: Colors.blue),
//                       const SizedBox(width: 10),
//                       Expanded(
//                         child: Text(
//                           p['name'],
//                           style: const TextStyle(
//                               fontSize: 18,
//                               fontWeight: FontWeight.bold),
//                         ),
//                       ),
//                     ],
//                   ),
//                   const Divider(),
//
//                   infoRow("Age", p['age'].toString()),
//                   infoRow("Gender", p['gender']),
//                   infoRow("Phone", p['phone'].toString()),
//                   infoRow("Email", p['email']),
//                   infoRow("Address", p['address']),
//
//                   const SizedBox(height: 10),
//
//                   /// EDIT & DELETE
//                   Wrap(
//                     spacing: 10,
//                     alignment: WrapAlignment.end,
//                     children: [
//                       ElevatedButton.icon(
//                         icon: const Icon(Icons.edit, size: 18),
//                         label: const Text("Edit"),
//                         onPressed: () async {
//                           final result = await Navigator.push(
//                             context,
//                             MaterialPageRoute(
//                               builder: (_) =>
//                                   EditPatientPage(patient: p),
//                             ),
//                           );
//                           if (result == true) fetchPatients();
//                         },
//                       ),
//                       ElevatedButton.icon(
//                         icon: const Icon(Icons.delete, size: 18),
//                         label: const Text("Delete"),
//                         style: ElevatedButton.styleFrom(
//                             backgroundColor: Colors.red),
//                         onPressed: () =>
//                             confirmDelete(p['id']),
//                       ),
//                     ],
//                   ),
//
//                   const SizedBox(height: 10),
//
//                   /// REQUEST BUTTON
//                   Align(
//                     alignment: Alignment.centerRight,
//                     child: p['requested']
//                         ? ElevatedButton.icon(
//                       icon: const Icon(Icons.check_circle),
//                       label:
//                       const Text("Request Status"),
//                       onPressed: () {
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (_) =>
//                                 RequestStatusPage(
//                                     pid: p['id'].toString()),
//                           ),
//                         );
//                       },
//                     )
//                         : ElevatedButton.icon(
//                       icon: const Icon(Icons.send),
//                       label: const Text("Request"),
//                       style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.orange),
//                       onPressed: () {
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (_) =>
//                                 RequestServicePage(
//                                     pid: p['id'].toString()),
//                           ),
//                         );
//                       },
//                     ),
//                   ),
//
//                   const SizedBox(height: 12),
//
//                   /// EXTRA ACTIONS (NO OVERFLOW)
//                   Wrap(
//                     spacing: 12,
//                     runSpacing: 10,
//                     alignment: WrapAlignment.spaceAround,
//                     children: [
//                       actionIcon(
//                           Icons.medical_services, "Prescription",p['id']),
//                       actionIcon(
//                           Icons.description, "Disease Prediction and Reports",p['id']),
//                       actionIcon(
//                           Icons.list_alt, "Daily Details",p['id']),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }
//
//   Widget infoRow(String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 3),
//       child: Row(
//         children: [
//           SizedBox(
//             width: 90,
//             child: Text(
//               "$label:",
//               style: const TextStyle(fontWeight: FontWeight.w600),
//             ),
//           ),
//           Expanded(child: Text(value)),
//         ],
//       ),
//     );
//   }
//
//   Widget actionIcon(IconData icon, String title, int pid) {
//     return Column(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         InkWell(
//           onTap: (){
//             switch(title){
//               case "Prescription":
//                 Navigator.push(context, MaterialPageRoute(builder: (context)=>PrescriptionsTab(pid:pid)));
//                 break;
//               case "Disease Prediction and Reports":
//                 Navigator.push(context, MaterialPageRoute(builder: (context)=>user_view_prediction(patientId:pid)));
//                 break;
//               case "Daily Details":
//                 Navigator.push(context, MaterialPageRoute(builder: (context)=>DailyDetailsTab(patientId:pid.toString())));
//                 break;
//             }
//
//           },
//           child: CircleAvatar(
//             radius: 22,
//             backgroundColor: Colors.blue.shade50,
//             child: Icon(icon, color: Colors.blue),
//           ),
//         ),
//         const SizedBox(height: 5),
//         Text(title, style: const TextStyle(fontSize: 12)),
//       ],
//     );
//   }
// }


import 'dart:convert';
import 'package:a/user/user_view_prediction.dart';
import 'package:a/user/view_daily_details.dart';
import 'package:a/user/view_prescription.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'add_patients.dart';
import 'edit_patients.dart';
import 'add_request.dart';
import 'view_req_status.dart';

class ViewPatientsPage extends StatefulWidget {
  const ViewPatientsPage({super.key});

  @override
  State<ViewPatientsPage> createState() => _ViewPatientsPageState();
}

class _ViewPatientsPageState extends State<ViewPatientsPage> {
  List patients = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchPatients();
  }

  Future<void> fetchPatients() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String lid = prefs.getString("lid") ?? "";
      String url = prefs.getString("url") ?? "";

      var response = await http.post(
        Uri.parse("$url/view_patients/"),
        body: {'lid': lid},
      );

      if (response.statusCode == 200) {
        setState(() {
          patients = json.decode(response.body);
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  Future<void> deletePatient(int id) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String url = prefs.getString("url") ?? "";

    var response = await http.post(
      Uri.parse("$url/delete_patient/$id/"),
    );

    var data = json.decode(response.body);

    if (data['status'] == "success") {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Patient deleted successfully")),
      );
      fetchPatients();
    }
  }

  void confirmDelete(int id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete Patient"),
        content: const Text("Are you sure you want to delete this patient?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton.icon(
            icon: const Icon(Icons.delete, color: Colors.white),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(context);
              deletePatient(id);
            },
            label: const Text("Delete"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("View Patients"),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddPatientPage()));
        },
        child: const Icon(Icons.person_add),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : patients.isEmpty
          ? const Center(child: Text("No patients found"))
          : ListView.builder(
        itemCount: patients.length,
        padding: const EdgeInsets.all(10),
        itemBuilder: (context, index) {
          final p = patients[index];

          return Card(
            elevation: 5,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// HEADER
                  Row(
                    children: [
                      const CircleAvatar(
                        radius: 22,
                        backgroundColor: Colors.blue,
                        child: Icon(Icons.person,
                            size: 28, color: Colors.white),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          p['name'],
                          style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const Divider(),

                  infoRow(Icons.cake, "Age", p['age'].toString()),
                  infoRow(Icons.wc, "Gender", p['gender']),
                  infoRow(Icons.phone, "Phone", p['phone'].toString()),
                  infoRow(Icons.email, "Email", p['email']),
                  infoRow(Icons.home, "Address", p['address']),

                  const SizedBox(height: 10),

                  /// EDIT & DELETE
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      ElevatedButton.icon(
                        icon: const Icon(Icons.edit, size: 18),
                        label: const Text("Edit"),
                        onPressed: () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  EditPatientPage(patient: p),
                            ),
                          );
                          if (result == true) fetchPatients();
                        },
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.delete, size: 18),
                        label: const Text("Delete"),
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red),
                        onPressed: () => confirmDelete(p['id']),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  /// REQUEST BUTTON
                  Align(
                    alignment: Alignment.centerRight,
                    child: p['requested']
                        ? ElevatedButton.icon(
                      icon: const Icon(Icons.check_circle),
                      label: const Text("Request Status"),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => RequestStatusPage(
                                pid: p['id'].toString()),
                          ),
                        );
                      },
                    )
                        : ElevatedButton.icon(
                      icon: const Icon(Icons.send),
                      label: const Text("Request"),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => RequestServicePage(
                                pid: p['id'].toString()),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 12),

                  /// EXTRA ACTIONS
                  Wrap(
                    spacing: 20,
                    runSpacing: 10,
                    alignment: WrapAlignment.spaceAround,
                    children: [
                      actionIcon(Icons.medical_services,
                          "Prescription", p['id']),
                      actionIcon(Icons.analytics,
                          "Disease Prediction", p['id']),
                      actionIcon(Icons.list_alt,
                          "Daily Details", p['id']),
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

  Widget infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, color: Colors.blue, size: 20),
          const SizedBox(width: 8),
          Text("$label:",
              style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(width: 6),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Widget actionIcon(IconData icon, String title, int pid) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: () {
            switch (title) {
              case "Prescription":
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => PrescriptionsTab(pid: pid)));
                break;
              case "Disease Prediction":
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) =>
                            user_view_prediction(patientId: pid)));
                break;
              case "Daily Details":
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) =>
                            DailyDetailsTab(patientId: pid.toString())));
                break;
            }
          },
          child: CircleAvatar(
            radius: 28,
            backgroundColor: Colors.blue.shade50,
            child: Icon(icon, color: Colors.blue, size: 26),
          ),
        ),
        const SizedBox(height: 5),
        Text(title,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
      ],
    );
  }
}