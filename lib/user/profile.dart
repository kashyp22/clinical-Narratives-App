import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ViewProfilePage extends StatefulWidget {
  const ViewProfilePage({super.key});

  @override
  State<ViewProfilePage> createState() => _ViewProfilePageState();
}

class _ViewProfilePageState extends State<ViewProfilePage> {
  Map<String, dynamic>? studentData;
  bool isLoading = true;
  String? img;

  Future<void> fetchProfile() async {
    try {
      SharedPreferences sh = await SharedPreferences.getInstance();
      final apiUrl = sh.getString("url") ?? "";
      final lid = sh.getString("lid") ?? "";
      setState(() {
        img=sh.getString("img_url");
      });

      final response = await http.post(
        Uri.parse(apiUrl + "/flutt_view_profile/"),
        body: {"lid": lid},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data["status"] == "ok") {
          setState(() {
            studentData = data;
            isLoading = false;
          });
        } else {
          throw Exception("Failed to load profile");
        }
      } else {
        throw Exception("Error: ${response.statusCode}");
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  @override
  void initState() {
    super.initState();
    fetchProfile();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: ()async{
        // Navigator.pushReplacement(
        //   context,
        //   MaterialPageRoute(builder: (context) => CollegeHomePage()),
        // );
        return false;
      },
      child: Scaffold(

        backgroundColor: Colors.grey.shade100,
        // appBar: AppBar(
        //   title: const Text("My Profile"),
        //   centerTitle: true,
        //   backgroundColor: Colors.blueAccent,
        // ),
        body: isLoading
            ? const Center(child: CircularProgressIndicator())
            : studentData == null
            ? const Center(child: Text("No profile data found"))
            : SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // 🧑‍🎓 Profile Avatar
              Center(
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 55,
                      backgroundColor:
                      Colors.blueAccent.withOpacity(0.2),
                      backgroundImage:
                      NetworkImage(img!+studentData!['photo']),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      studentData!['name'],
                      style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87),
                    ),
                    Text(
                      studentData!['dob'],
                      style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey.shade700,
                          fontStyle: FontStyle.italic),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 25),

              // 🪪 Personal Information Card
              _buildCard("Personal Information", Colors.blueAccent, [
                _buildInfoTile(Icons.person_outline, "Gender",
                    studentData!['gender']),
                _buildInfoTile(
                    Icons.cake_outlined, "Date of Birth", studentData!['dob']),
                // _buildInfoTile(Icons.home_outlined, "House Name",
                //     studentData!['house_name']),
                _buildInfoTile(
                    Icons.place_outlined, "Place", studentData!['place']),
                _buildInfoTile(Icons.location_city_outlined, "post",
                    studentData!['post']),

                _buildInfoTile(Icons.pin_drop_outlined, "Pincode",
                    studentData!['pin']),
              ]),


              const SizedBox(height: 20),

              // 📞 Contact Info
              _buildCard("Contact Information", Colors.orangeAccent, [
                _buildInfoTile(Icons.email_outlined, "Email",
                    studentData!['email']),
                _buildInfoTile(
                    Icons.phone_outlined, "Phone", studentData!['phone']),
              ]),

              const SizedBox(height: 30),

              // 🖊️ Edit Button
              // ElevatedButton.icon(
              //   onPressed: () {
              //     ScaffoldMessenger.of(context).showSnackBar(
              //       const SnackBar(content: Text("Edit Profile Clicked")),
              //     );
              //   },
              //   icon: const Icon(Icons.edit_outlined),
              //   label: const Text("Edit Profile"),
              //   style: ElevatedButton.styleFrom(
              //     backgroundColor: Colors.blueAccent,
              //     padding: const EdgeInsets.symmetric(
              //         horizontal: 40, vertical: 14),
              //     shape: RoundedRectangleBorder(
              //         borderRadius: BorderRadius.circular(12)),
              //   ),
              // ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCard(String title, Color color, List<Widget> children) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(title,
                  style: TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold, color: color)),
            ),
            const Divider(),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoTile(IconData icon, String title, String value) {
    return ListTile(
      leading: Icon(icon, color: Colors.blueAccent),
      title: Text(title,
          style: const TextStyle(fontWeight: FontWeight.w500, color: Colors.black87)),
      subtitle: Text(value, style: TextStyle(color: Colors.grey.shade700, fontSize: 15)),
    );
  }
}
