import 'package:a/user/view_req_status.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fluttertoast/fluttertoast.dart';

class RequestServicePage extends StatefulWidget {
  final String pid;

  const RequestServicePage({super.key, required this.pid});

  @override
  State<RequestServicePage> createState() => _RequestServicePageState();
}

class _RequestServicePageState extends State<RequestServicePage> {

  String? selectedService;

  List<String> services = [
    "Home Palliative Care",
    "Counseling at Home",
    "Home Nursing Care",
    "Physiotherapy at Home"
  ];

  Future<void> submitRequest() async {
    if (selectedService == null) {
      Fluttertoast.showToast(msg: "Please select a service");
      return;
    }

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String ip = prefs.getString("ip") ?? "";
    String url = prefs.getString('url') ?? '';


    var response = await http.post(
      Uri.parse("$url/add_service_request/"),
      body: {
        "pid": widget.pid,
        "request_type": selectedService!,
      },
    );

    var data = response.body;

    Fluttertoast.showToast(
      msg: "Service request submitted",
      backgroundColor: Colors.green,
      textColor: Colors.white,
    );

    // Navigator.pop(context);
    Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) =>
              RequestStatusPage(pid: widget.pid),
        ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Request Service"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            const Text(
              "Select Required Service",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 20),

            DropdownButtonFormField<String>(
              value: selectedService,
              items: services.map((service) {
                return DropdownMenuItem(
                  value: service,
                  child: Text(service),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedService = value;
                });
              },
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: "Service Type",
              ),
            ),

            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: submitRequest,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text("Submit Request"),
            ),
          ],
        ),
      ),
    );
  }
}
