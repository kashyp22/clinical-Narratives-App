import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class NotificationsPage extends StatefulWidget {
  @override
  _NotificationsPageState createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  List<dynamic> _notifications = [];

  @override
  void initState() {
    super.initState();
    _fetchNotifications();
  }

  Future<void> _fetchNotifications() async {
    final prefs = await SharedPreferences.getInstance();
    String? url = prefs.getString('url');

    if (url == null) {
      Fluttertoast.showToast(msg: "Base URL not found");
      return;
    }

    try {
      final response = await http.post(Uri.parse(url + "/view_notifications/"));
      var data = jsonDecode(response.body);

      if (data['status'] == 'ok') {
        setState(() {
          _notifications = data['notifications'];
        });
      } else {
        Fluttertoast.showToast(msg: "Failed to fetch notifications");
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Notifications")),
      body: _notifications.isEmpty
          ? Center(child: Text("No notifications"))
          : ListView.builder(
        itemCount: _notifications.length,
        itemBuilder: (context, index) {
          var n = _notifications[index];
          return Card(
            child: ListTile(
              title: Text(n['message']),
              subtitle: Text("Date: ${n['date']}"),
            ),
          );
        },
      ),
    );
  }
}