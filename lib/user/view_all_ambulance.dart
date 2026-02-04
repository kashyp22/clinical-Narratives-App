import 'package:a/user/send_ambulance_req.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ViewAmbulancesPage extends StatefulWidget {
  @override
  _ViewAmbulancesPageState createState() => _ViewAmbulancesPageState();
}

class _ViewAmbulancesPageState extends State<ViewAmbulancesPage> {
  List ambulances = [];

  @override
  void initState() {
    super.initState();
    fetchAmbulances();
  }

  Future<void> fetchAmbulances() async {
    SharedPreferences sh = await SharedPreferences.getInstance();
    String baseUrl = sh.getString("url") ?? "";

    var response = await http.get(Uri.parse("$baseUrl/user_view_all_ambulances/"));
    if (response.statusCode == 200) {
      var data = json.decode(response.body);
      setState(() {
        ambulances = data["ambulances"];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("All Ambulances")),
      body: ListView.builder(
        itemCount: ambulances.length,
        itemBuilder: (context, index) {
          var amb = ambulances[index];
          return InkWell(
            onTap: ()async{
              SharedPreferences sh = await SharedPreferences.getInstance();
            sh.setString("ambulance_id", amb['id'].toString());
              Navigator.push(context, MaterialPageRoute(builder: (context)=>SendAmbulanceRequestPage()));
            },
            child: ListTile(
              title: Text("${amb['vehicle_name']} (${amb['reg_no']})"),
              subtitle: Text("Driver: ${amb['driver_name']} | Phone: ${amb['phone']}"),
              trailing: Text(amb['status']),
            ),
          );
        },
      ),
    );
  }
}