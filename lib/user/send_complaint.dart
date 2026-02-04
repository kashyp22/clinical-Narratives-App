import 'dart:convert';


import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;


class SendComplaintPage extends StatefulWidget {
  const SendComplaintPage({Key? key}) : super(key: key);

  @override
  State<SendComplaintPage> createState() => _SendComplaintPageState();
}

class _SendComplaintPageState extends State<SendComplaintPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _complaintController = TextEditingController();

  // void _sendComplaint() {
  //   if (_formKey.currentState!.validate()) {
  //     final complaint = _complaintController.text.trim();
  //
  //     // 🔹 You can call your API here to send the complaint
  //     // Example:
  //     // await ApiService.sendComplaint(complaint);
  //
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(
  //         content: Text('Complaint sent successfully!'),
  //         backgroundColor: Colors.green,
  //       ),
  //     );
  //
  //     _complaintController.clear();
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: ()async{
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => view_reply()),
        );
        return false;
      },
      child: Scaffold(
        backgroundColor: Colors.blue.shade50,
        appBar: AppBar(
          title: const Text("Send Complaint"),
          centerTitle: true,
          backgroundColor: Colors.blueAccent,
        ),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Card(
            elevation: 6,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    const Text(
                      'Submit Your Complaint',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.blueAccent,
                      ),
                    ),
                    const SizedBox(height: 30),

                    // Complaint Text Field
                    TextFormField(
                      controller: _complaintController,
                      maxLines: 5,
                      decoration: InputDecoration(
                        labelText: 'Enter your complaint',
                        prefixIcon: const Icon(Icons.report_problem_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter your complaint';
                        } else if (value.trim().length < 10) {
                          return 'Complaint must be at least 10 characters long';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 30),

                    // Send Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _sendComplaint,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueAccent,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        icon: const Icon(Icons.send),
                        label: const Text(
                          'Send Complaint',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }



  Future<void> _sendComplaint() async {
    String complaintText = _complaintController.text.trim();

    if (complaintText.isEmpty) {
      Fluttertoast.showToast(
        msg: "Complaint cannot be empty.",
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      return;
    }

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String? lid = prefs.getString('lid'); // Get user ID
    String? url = prefs.getString('url'); // Get base URL

    if (lid == null || url == null) {
      Fluttertoast.showToast(
        msg: 'User ID or URL not found.',
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      return;
    }
    try {
      final response = await http.post(
        Uri.parse(url + "/flutt_complaint_send/"),
        body: {
          'complaint': complaintText,
          'lid': lid,
        },
      );



      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data['status'] == 'ok') {
          Fluttertoast.showToast(
            msg: 'Complaint Sent',
            backgroundColor: Colors.green,
            textColor: Colors.white,
          );
          _complaintController.clear();
          // Navigator.pushReplacement(
          //   context,
          //   MaterialPageRoute(builder: (context) => ViewRepliesPage()),
          // );
        } else {
          Fluttertoast.showToast(
            msg: 'Failed to send complaint.',
            backgroundColor: Colors.red,
            textColor: Colors.white,
          );
        }
      } else {
        Fluttertoast.showToast(
          msg: 'Error: Failed to send complaint.',
          backgroundColor: Colors.red,
          textColor: Colors.white,
        );
      }
    } catch (e) {
      // setState(() {
      //   _isLoading = false;
      // });
      Fluttertoast.showToast(
        msg: 'Error: $e',
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
    }
  }

}


class view_reply extends StatefulWidget {
  @override
  _view_replyState createState() => _view_replyState();
}

class _view_replyState extends State<view_reply> {
  List<String> view_replys = [];
  List<String> replies = [];

  List<String> ccid_ = <String>[];
  List<String> date_ = <String>[];
  List<String> reply_ = <String>[];
  List<String> compalint_ = <String>[];

  _view_replyState() {
    load();
  }

  Future<void> load() async {
    List<String> ccid = <String>[];
    List<String> date = <String>[];
    List<String> reply = <String>[];
    List<String> compalint = <String>[];

    try {
      final pref = await SharedPreferences.getInstance();
      String lid = pref.getString("lid").toString();
      String ip = pref.getString("url").toString();
      String url = ip + "/user_view_reply/";

      var data = await http.post(Uri.parse(url), body: {'lid': lid});
      var jsondata = json.decode(data.body);
      String status = jsondata['status'];

      var arr = jsondata["data"];
      for (int i = 0; i < arr.length; i++) {
        ccid.add(arr[i]['id'].toString());
        date.add(arr[i]['date'].toString());
        reply.add(arr[i]['reply'].toString());
        compalint.add(arr[i]['complaint_text'].toString());
      }

      setState(() {
        ccid_ = ccid;
        date_ = date;
        reply_ = reply;
        compalint_ = compalint;
      });
    } catch (e) {
      print("Error ------------------- " + e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Complaints",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.deepPurple, // Consistent theme color
      ),
      body: ListView.builder(
        physics: BouncingScrollPhysics(),
        itemCount: ccid_.length,
        itemBuilder: (BuildContext context, int index) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 10.0),
            child: Card(
              elevation: 5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.0), // Rounded corners
              ),
              clipBehavior: Clip.antiAliasWithSaveLayer,
              child: Container(
                padding: EdgeInsets.all(16.0), // Padding inside the card
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Date Row
                    Row(
                      children: [
                        Icon(Icons.calendar_today, color: Colors.deepPurple, size: 22),
                        SizedBox(width: 12),
                        Text("Date:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        SizedBox(width: 12),
                        Expanded(child: Text(date_[index], style: TextStyle(fontSize: 16))),
                      ],
                    ),
                    SizedBox(height: 12),

                    // view_reply Row
                    Row(
                      children: [
                        Icon(Icons.report_problem, color: Colors.deepPurple, size: 22),
                        SizedBox(width: 12),
                        Text("Complaint:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        SizedBox(width: 12),
                        Expanded(child: Text(compalint_[index], style: TextStyle(fontSize: 16))),
                      ],
                    ),
                    SizedBox(height: 12),

                    // Reply Row
                    Row(
                      children: [
                        Icon(Icons.reply, color: Colors.deepPurple, size: 22),
                        SizedBox(width: 12),
                        Text("Reply:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        SizedBox(width: 12),
                        Expanded(child: Text(reply_[index], style: TextStyle(fontSize: 16))),
                      ],
                    ),
                    SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => SendComplaintPage(),
            ),
          ).then((newview_reply) {
            if (newview_reply != null) {
              setState(() {
                view_replys.add(newview_reply);
                replies.add("Admin Reply for New view_reply");
              });
            }
          });
        },
        child: Icon(Icons.add),
        backgroundColor: Colors.deepPurple, // FAB color
      ),
    );
  }
}
