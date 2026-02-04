import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ViewHomeNursePage extends StatefulWidget {
  const ViewHomeNursePage({super.key});

  @override
  State<ViewHomeNursePage> createState() => _ViewHomeNursePageState();
}

class _ViewHomeNursePageState extends State<ViewHomeNursePage> {

  List nurses = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchNurses();
  }

  Future<void> fetchNurses() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String ip = prefs.getString("ip") ?? "";

      var response = await http.post(
        Uri.parse("http://$ip:5000/user_view_home_nurse/"),
      );

      if (response.statusCode == 200) {
        setState(() {
          nurses = json.decode(response.body);
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      setState(() => isLoading = false);
      print("Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Home Nurses"),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : nurses.isEmpty
          ? const Center(
        child: Text(
          "No nurses available",
          style: TextStyle(fontSize: 16),
        ),
      )
          : ListView.builder(
        itemCount: nurses.length,
        itemBuilder: (context, index) {

          final n = nurses[index];

          return Card(
            elevation: 4,
            margin: const EdgeInsets.symmetric(
                horizontal: 10, vertical: 6),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Row(
                    children: [
                      const Icon(Icons.medical_services, size: 28),
                      const SizedBox(width: 10),
                      Text(
                        n['name'],
                        style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),

                  const Divider(),

                  infoRow("Gender", n['gender']),
                  infoRow("Phone", n['phone'].toString()),
                  infoRow("Email", n['email']),
                  infoRow("Place", n['place']),
                  infoRow("Post", n['post']),
                  infoRow("PIN", n['pin']),
                  infoRow("Qualification", n['qualification']),
                  infoRow("Experience", "${n['experience']} years"),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(
              "$label :",
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
