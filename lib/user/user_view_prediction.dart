import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class user_view_prediction extends StatefulWidget {
  final int patientId;

  const user_view_prediction({Key? key, required this.patientId}) : super(key: key);

  @override
  _user_view_predictionState createState() => _user_view_predictionState();
}

class _user_view_predictionState extends State<user_view_prediction> {
  List<dynamic> reports = [];
  Map<String, dynamic>? prediction; // consolidated prediction
  bool isLoading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    fetchPrediction();
  }

  Future<void> fetchPrediction() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final url = prefs.getString('url');

      final response = await http.post(
        Uri.parse("$url/predict_for_patient/"),
        body: {"pid": widget.patientId.toString()},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          reports = data["Reports"];
          prediction = data["Prediction"];
          isLoading = false;
        });
      } else {
        setState(() {
          error = "No data found";
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        error = e.toString();
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Patient Prediction Report")),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : error != null
          ? Center(child: Text(error!))
          : SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🔹 Reports Section
            const Text("Reports",
                style: TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            ...reports.map((r) => Card(
              elevation: 4,
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Report #${r["ReportID"]}",
                        style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold)),
                    Text("Date: ${r["ReportDate"]}"),
                    const SizedBox(height: 6),
                    Text("Description: ${r["Description"]}"),
                    Text("Prediction: ${r["prediction"]}"),
                  ],
                ),
              ),
            )),

            // const Divider(height: 30),
            //
            // // 🔹 Consolidated Prediction Section
            // const Text("Consolidated Prediction",
            //     style: TextStyle(
            //         fontSize: 18, fontWeight: FontWeight.bold)),
            // const SizedBox(height: 10),
            // prediction == null
            //     ? const Text("No prediction available")
            //     : Card(
            //   color: Colors.blue.shade50,
            //   child: Padding(
            //     padding: const EdgeInsets.all(12),
            //     child: Column(
            //       crossAxisAlignment: CrossAxisAlignment.start,
            //       children: [
            //         // Text("All Symptoms: ${prediction!["All Reported Symptoms"]}"),
            //         // Text("Matched Symptom: ${prediction!["Matched Symptom"]}"),
            //         Text("Disease Prediction: ${prediction!["Disease Prediction"]}",
            //             style: const TextStyle(
            //                 fontWeight: FontWeight.bold)),
            //         // Text("Recommended Medicines: ${prediction!["Recommended Medicines"]}"),
            //         // Text("Advice: ${prediction!["Advice"]}"),
            //         // Text("Confidence: ${prediction!["Confidence"]}",
            //         //     style: const TextStyle(
            //         //         color: Colors.green)),
            //       ],
            //     ),
            //   ),
            // ),
          ],
        ),
      ),
    );
  }
}