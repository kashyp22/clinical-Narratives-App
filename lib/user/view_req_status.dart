import 'dart:convert';
import 'package:a/user/add_request.dart';
import 'package:a/user/view_assined_doctors_and_nurse.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class RequestStatusPage extends StatefulWidget {
  final String pid;

  const RequestStatusPage({super.key, required this.pid});

  @override
  State<RequestStatusPage> createState() => _RequestStatusPageState();
}

class _RequestStatusPageState extends State<RequestStatusPage> {

  List requests = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchStatus();
  }

  Future<void> fetchStatus() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String url = prefs.getString('url') ?? '';
    

    var response = await http.post(
      Uri.parse("$url/view_request_status/"),
      body: {
        "pid": widget.pid,
      },
    );

    if (response.statusCode == 200) {
      setState(() {
        requests = json.decode(response.body);
        isLoading = false;
      });
    } else {
      setState(() => isLoading = false);
    }
  }

  Color getStatusColor(String status) {
    if (status == "assigned") return Colors.green;
    if (status == "Rejected") return Colors.red;
    return Colors.orange; // Pending
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Request Status"),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          RequestServicePage(pid: widget.pid),
                    ));
        },
        icon: const Icon(Icons.local_hospital),
        label: const Text('New request'),
        backgroundColor: Colors.green.shade700,
      ),
      // floatingActionButton: FloatingActionButton.extended(onPressed: (){
      //   Navigator.push(
      //       context,
      //       MaterialPageRoute(
      //         builder: (context) =>
      //             RequestServicePage(pid: widget.pid),
      //       ));
      // },child: Text("New Request"),),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : requests.isEmpty
          ? const Center(child: Text("No requests found"))
          : ListView.builder(
        itemCount: requests.length,
        itemBuilder: (context, index) {
          final r = requests[index];

          return Card(
            elevation: 4,
            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Row(
                    children: [
                      const Icon(Icons.medical_services),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          r['request_type'],
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const Divider(),

                  Row(
                    children: [
                      const Text(
                        "Status : ",
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        r['status'],
                        style: TextStyle(
                          color: getStatusColor(r['status']),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 6),

                  Text(
                    "Date : ${r['date']}",
                    style: const TextStyle(color: Colors.grey),
                  ),

                  r['status']=="assigned"?
                      ElevatedButton(onPressed: (){
                        Navigator.push(context, MaterialPageRoute(builder: (context)=>AssignedStaffPage(requestId: r['id'].toString())));


                      }, child: Text("View Assined Professionals")):
                      Text("No Assined Profesionals wait to Approve")
                  
                  
                  
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
