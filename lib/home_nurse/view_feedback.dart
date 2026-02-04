
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;



class FeedbackPage extends StatefulWidget {
  @override
  _FeedbackPageState createState() => _FeedbackPageState();
}

class _FeedbackPageState extends State<FeedbackPage> {
  List<dynamic> _feedbacks = [];

  @override
  void initState() {
    super.initState();
    _fetchFeedbacks();
  }

  Future<void> _fetchFeedbacks() async {
    final prefs = await SharedPreferences.getInstance();
    String? url = prefs.getString('url');

    if (url == null) {
      Fluttertoast.showToast(msg: "Base URL not found");
      return;
    }

    try {
      final response = await http.post(Uri.parse(url + "/nurse_view_feedback/"));
      var data = jsonDecode(response.body);

      if (data['status'] == 'ok') {
        setState(() {
          _feedbacks = data['feedbacks'];
        });
      } else {
        Fluttertoast.showToast(msg: "Failed to fetch feedbacks");
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Feedbacks")),
      body: _feedbacks.isEmpty
          ? Center(child: Text("No feedbacks"))
          : ListView.builder(
        itemCount: _feedbacks.length,
        itemBuilder: (context, index) {
          var f = _feedbacks[index];
          return Card(
            child: ListTile(
              title: Text("User: ${f['USER__username']}"),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Rating: ${f['rating']}"),
                  Text("Comments: ${f['comments']}"),
                  Text("Date: ${f['date']}"),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}