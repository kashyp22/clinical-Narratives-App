import 'dart:convert';
import 'package:a/home_nurse/edit_report_page.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;


class ViewReportsPage extends StatefulWidget {
  final String patientId;
  ViewReportsPage({required this.patientId});

  @override
  _ViewReportsPageState createState() => _ViewReportsPageState();
}

class _ViewReportsPageState extends State<ViewReportsPage> {
  List<dynamic> _reports = [];

  @override
  void initState() {
    super.initState();
    _fetchReports();
  }

  Future<void> _fetchReports() async {
    final prefs = await SharedPreferences.getInstance();
    String? lid = prefs.getString('lid');
    String? url = prefs.getString('url');

    if (lid == null || url == null) return;

    try {
      final response = await http.post(
        Uri.parse(url + "/view_report/"),
        body: {'pid': widget.patientId, 'lid': lid},
      );

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data['status'] == 'ok') {
          setState(() {
            _reports = data['reports'];
          });
        }
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Error: $e");
    }
  }

  Future<void> _deleteReport(String rid) async {
    final prefs = await SharedPreferences.getInstance();
    String? url = prefs.getString('url');

    try {
      final response = await http.post(
        Uri.parse(url! + "/delete_report/"),
        body: {'rid': rid},
      );

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data['status'] == 'ok') {
          Fluttertoast.showToast(msg: "Report Deleted");
          _fetchReports(); // refresh list
        }
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Reports")),
      body: _reports.isEmpty
          ? Center(child: Text("No reports found"))
          : ListView.builder(
        itemCount: _reports.length,
        itemBuilder: (context, index) {
          var report = _reports[index];
          return Card(
            child: ListTile(
              title: Text(report['description']),
              subtitle: Text("Date: ${report['date']}"),
              // trailing: Row(
              //   mainAxisSize: MainAxisSize.min,
              //   children: [
              //     IconButton(
              //       icon: Icon(Icons.edit, color: Colors.blue),
              //       onPressed: () {
              //         Navigator.push(
              //           context,
              //           MaterialPageRoute(
              //             builder: (context) => EditReportPage(
              //               reportId: report['id'].toString(),
              //               oldDescription: report['description'],
              //             ),
              //           ),
              //         ).then((_) => _fetchReports());
              //       },
              //     ),
              //     IconButton(
              //       icon: Icon(Icons.delete, color: Colors.red),
              //       onPressed: () => _deleteReport(report['id'].toString()),
              //     ),
              //   ],
              // ),
            ),
          );
        },
      ),
    );
  }
}