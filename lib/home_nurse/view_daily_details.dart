import 'dart:convert';
import 'package:a/home_nurse/add_daily_details.dart';
import 'package:a/home_nurse/edit_daily_details.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class DailyDetailsPage extends StatefulWidget {
  final String patientId;

  const DailyDetailsPage({Key? key, required this.patientId}) : super(key: key);

  @override
  _DailyDetailsPageState createState() => _DailyDetailsPageState();
}

class _DailyDetailsPageState extends State<DailyDetailsPage> {
  List<dynamic> details = [];
  bool isLoading = true;
  String lid ="";

  @override
  void initState() {
    super.initState();
    fetchDailyDetails();
  }

  Future<void> fetchDailyDetails() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    lid = prefs.getString('lid').toString();
    String? ip = prefs.getString('url');
    final url = Uri.parse("${ip}/nurse_view_daily_details/");
    final response = await http.post(url, body: {
      "pid": widget.patientId,
    });

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      setState(() {
        details = data["details"];
        isLoading = false;
      });
    } else {
      setState(() {
        isLoading = false;
      });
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
                AddDailyDetailPage(patientId: widget.patientId),
          ),
        );
      },child: Text("Add"),),

      appBar: AppBar(title: const Text("Daily Details")),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
        itemCount: details.length,
        itemBuilder: (context, index) {
          final item = details[index];
          return Card(
            margin: const EdgeInsets.all(8),
            child: ListTile(
              title: Text("${item['patient_name']} - ${item['date']}"),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Notes: ${item['notes']}"),
                  Text("BP: ${item['bp']} | Sugar: ${item['sugar']}"),
                  Text("HB: ${item['hb']} | Oxygen: ${item['oxygen']} | Pulse: ${item['pulse']}"),
                  Text("Added by: ${item['type']} - ${item['name']}"),
                  if (item['phone'] != null) Text("Phone: ${item['phone']}"),

                  lid==item['lid'].toString()?
                    Row(
                      children: [
                        IconButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => EditDailyDetailPage(
                                  detailId: item['id'].toString(),
                                  oldNotes: item['notes'],
                                  oldBp: item['bp'],
                                  oldSugar: item['sugar'],
                                  oldHb: item['hb'],
                                  oldOxygen: item['oxygen'],
                                  oldPulse: item['pulse'],
                                ),
                              ),
                            ).then((_) => fetchDailyDetails()); // refresh after edit
                          },
                          icon: Icon(Icons.edit),
                        ),
                        IconButton(
                          onPressed: () async {
                            final prefs = await SharedPreferences.getInstance();
                            String? url = prefs.getString('url');

                            final response = await http.post(
                              Uri.parse(url! + "/delete_daily_detail/"),
                              body: {'did': item['id'].toString()},
                            );

                            var data = jsonDecode(response.body);
                            if (data['status'] == 'ok') {
                              Fluttertoast.showToast(msg: "Deleted successfully");
                              fetchDailyDetails(); // refresh list
                            } else {
                              Fluttertoast.showToast(msg: "Delete failed");
                            }
                          },
                          icon: Icon(Icons.delete),
                        ),
                      ],
                    ):Text("")
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}