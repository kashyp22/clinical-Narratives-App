// import 'dart:convert';
// import 'package:a/home_nurse/add_report.dart';
// import 'package:a/home_nurse/edit_report_page.dart';
// import 'package:flutter/material.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:http/http.dart' as http;
//
//
// class ViewReportsPage extends StatefulWidget {
//   final String patientId;
//   ViewReportsPage({required this.patientId});
//
//   @override
//   _ViewReportsPageState createState() => _ViewReportsPageState();
// }
//
// class _ViewReportsPageState extends State<ViewReportsPage> {
//   List<dynamic> _reports = [];
//
//   @override
//   void initState() {
//     super.initState();
//     _fetchReports();
//   }
//
//   Future<void> _fetchReports() async {
//     final prefs = await SharedPreferences.getInstance();
//     String? lid = prefs.getString('lid');
//     String? url = prefs.getString('url');
//
//     if (lid == null || url == null) return;
//
//     try {
//       final response = await http.post(
//         Uri.parse(url + "/view_report/"),
//         body: {'pid': widget.patientId, 'lid': lid},
//       );
//
//       if (response.statusCode == 200) {
//         var data = jsonDecode(response.body);
//         if (data['status'] == 'ok') {
//           setState(() {
//             _reports = data['reports'];
//           });
//         }
//       }
//     } catch (e) {
//       Fluttertoast.showToast(msg: "Error: $e");
//     }
//   }
//
//   Future<void> _deleteReport(String rid) async {
//     final prefs = await SharedPreferences.getInstance();
//     String? url = prefs.getString('url');
//
//     try {
//       final response = await http.post(
//         Uri.parse(url! + "/delete_report/"),
//         body: {'rid': rid},
//       );
//
//       if (response.statusCode == 200) {
//         var data = jsonDecode(response.body);
//         if (data['status'] == 'ok') {
//           Fluttertoast.showToast(msg: "Report Deleted");
//           _fetchReports(); // refresh list
//         }
//       }
//     } catch (e) {
//       Fluttertoast.showToast(msg: "Error: $e");
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       floatingActionButton: FloatingActionButton(onPressed: (){
//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (context) =>
//                 AddReportPage(patientId: widget.patientId),
//           ),
//         );
//
//
//       },child: Text("Add"),),
//
//       appBar: AppBar(title: Text("Reports")),
//       body: _reports.isEmpty
//           ? Center(child: Text("No reports found"))
//           : ListView.builder(
//         itemCount: _reports.length,
//         itemBuilder: (context, index) {
//           var report = _reports[index];
//           return Card(
//             child: ListTile(
//               title: Text(report['description']),
//               subtitle: Text("Date: ${report['date']}"),
//               trailing: Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   IconButton(
//                     icon: Icon(Icons.edit, color: Colors.blue),
//                     onPressed: () {
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(
//                           builder: (context) => EditReportPage(
//                             reportId: report['id'].toString(),
//                             oldDescription: report['description'],
//                           ),
//                         ),
//                       ).then((_) => _fetchReports());
//                     },
//                   ),
//                   IconButton(
//                     icon: Icon(Icons.delete, color: Colors.red),
//                     onPressed: () => _deleteReport(report['id'].toString()),
//                   ),
//                 ],
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }
// }

import 'dart:convert';
import 'package:a/home_nurse/add_report.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fluttertoast/fluttertoast.dart';

class ReportPage extends StatefulWidget {
  final String patientId;

  const ReportPage({Key? key, required this.patientId}) : super(key: key);

  @override
  _ReportPageState createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  List<dynamic> reports = [];
  bool isLoading = true;
  String lid = "";

  @override
  void initState() {
    super.initState();
    fetchReports();
  }

  Future<void> fetchReports() async {
    final prefs = await SharedPreferences.getInstance();
    lid = prefs.getString('lid').toString();
    String? ip = prefs.getString('url');

    if (ip == null) {
      Fluttertoast.showToast(msg: "Base URL not found");
      return;
    }

    final url = Uri.parse("${ip}/view_report/");
    final response = await http.post(url, body: {
      "pid": widget.patientId,
    });

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      setState(() {
        reports = data["reports"];
        isLoading = false;
      });
    } else {
      setState(() {
        isLoading = false;
      });
      Fluttertoast.showToast(msg: "Failed to load reports");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
            floatingActionButton: FloatingActionButton(onPressed: (){
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                AddReportPage(patientId: widget.patientId),
          ),
        );


      },child: Text("Add"),),
      appBar: AppBar(title: const Text("Reports")),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : reports.isEmpty
          ? const Center(child: Text("No reports found"))
          : ListView.builder(
        itemCount: reports.length,
        itemBuilder: (context, index) {
          final item = reports[index];
          return Card(
            margin: const EdgeInsets.all(8),
            child: ListTile(
              title: Text("${item['patient_name']} - ${item['date']}"),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Description: ${item['description']}"),
                  if (item['file'] != null)
                    Text("File: ${item['file']}"),
                  Text("Added by: ${item['type']} - ${item['name']}"),
                  if (item['phone'] != null)
                    Text("Phone: ${item['phone']}"),
                ],
              ),
              trailing: lid == item['lid'].toString()
                  ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () {
                      // TODO: Navigate to EditReportPage
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () async {
                      await deleteReport(item['id'].toString());
                    },
                  ),
                ],
              )
                  : null,
            ),
          );
        },
      ),
    );
  }

  Future<void> deleteReport(String reportId) async {
    final prefs = await SharedPreferences.getInstance();
    String? url = prefs.getString('url');

    if (url == null) {
      Fluttertoast.showToast(msg: "Base URL not found");
      return;
    }

    final response = await http.post(
      Uri.parse(url + "/delete_report/"), // <-- create this endpoint in Django
      body: {'rid': reportId},
    );

    var data = jsonDecode(response.body);
    if (data['status'] == 'ok') {
      Fluttertoast.showToast(msg: "Report deleted");
      fetchReports(); // refresh list
    } else {
      Fluttertoast.showToast(msg: "Failed to delete report");
    }
  }
}