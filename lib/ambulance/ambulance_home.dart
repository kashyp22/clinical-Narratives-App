
import 'dart:async';
import 'package:a/ambulance/current_location.dart';
import 'package:a/ambulance/view_requests.dart';
import 'package:a/login.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:location/location.dart';




import 'package:shared_preferences/shared_preferences.dart';

class AmbulanceHomePage extends StatefulWidget {
  const AmbulanceHomePage({Key? key}) : super(key: key);

  @override
  State<AmbulanceHomePage> createState() => _AmbulanceHomePageState();
}

class _AmbulanceHomePageState extends State<AmbulanceHomePage> {
  bool isOnline = false;

  String status_ambulance ="Offline";


  final Location _location = Location();

  double? latitude;
  double? longitude;
  String status = "Press button to get location";

  Timer? timer;

  
  Future<void> getCurrentLocation() async {
    try {
      // 1️⃣ Check service
      bool serviceEnabled = await _location.serviceEnabled();
      if (!serviceEnabled) {
        serviceEnabled = await _location.requestService();
        if (!serviceEnabled) {
          setState(() => status = "Location service disabled");
          return;
        }
      }

      // 2️⃣ Check permission
      PermissionStatus permission = await _location.hasPermission();
      if (permission == PermissionStatus.denied) {
        permission = await _location.requestPermission();
        if (permission != PermissionStatus.granted) {
          setState(() => status = "Location permission denied");
          return;
        }
      }

      // 3️⃣ Get location
      LocationData locationData = await _location.getLocation();

      setState(() {
        latitude = locationData.latitude;
        longitude = locationData.longitude;
        status = "Location fetched successfully";
      });
    } catch (e) {
      setState(() => status = "Error: $e");
    }
  }


  Future<void> updatelocation() async {

    SharedPreferences sh = await SharedPreferences.getInstance();

    final String baseUrl = sh.getString("url").toString(); // change this
    final String lid = sh.getString("lid").toString();

    print("helooo");// login id (from shared pref / session)


    final url = "$baseUrl/update_location/";
    print(url);
    print(latitude);
    print(longitude);
    print(lid);

    try {
      final response = await http.post(
        Uri.parse(url),
        body: {
          'lid': lid,
          'lat': latitude.toString(),
          'lon': longitude.toString(),
        },
      );

      print(response);

      if (response.statusCode == 200) {
        setState(() {
         print("location updated");
        });
      } else {
        throw Exception("Server error");
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  Future<void> updateStatus(bool value) async {
    SharedPreferences sh = await SharedPreferences.getInstance();
    final String baseUrl = sh.getString("url").toString();
    final String lid = sh.getString("lid").toString();

    final url = value
        ? "$baseUrl/online_update_status/"
        : "$baseUrl/offline_update_status/";

    try {
      final response = await http.post(
        Uri.parse(url),
        body: {'lid': lid},
      );

      if (response.statusCode == 200) {
        setState(() {
          isOnline = value;
          status_ambulance = value ? "Online" : "Offline";
        });

        // ✅ CONTROL TIMER HERE
        if (value) {

          print("hiii");
          startLocationUpdates(); // ONLINE
        } else {
          stopLocationUpdates();  // OFFLINE
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to update status")),
      );
    }
  }

  // data(){
  //   if(isOnline){
  //     timer = Timer.periodic(Duration(seconds: 5), (timer) {
  //       setState(() {
  //         getCurrentLocation();
  //         updatelocation();
  //       });
  //     });
  //   }
  // }

  void startLocationUpdates() {
    timer?.cancel(); // safety: cancel existing timer

    timer = Timer.periodic(const Duration(seconds: 5), (timer) async {
      await getCurrentLocation();
      await updatelocation();
    });
  }

  void stopLocationUpdates() {
    timer?.cancel();
    timer = null;
  }


  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ambulance Dashboard'),
        backgroundColor: Colors.red.shade700,
        foregroundColor: Colors.white,
        actions: [
          Row(
            children: [
              Text(
                isOnline ? "ONLINE" : "OFFLINE",
                style: const TextStyle(color: Colors.white),
              ),
              Switch(
                value: isOnline,
                onChanged: (val) {
                  updateStatus(val);
                },
                activeColor: Colors.white,
                inactiveThumbColor: Colors.white,
              ),
              const SizedBox(width: 8),
            ],
          ),
        ],
      ),
      drawer: _buildDrawer(context, 'Ambulance'),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.red.shade50, Colors.white],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              _buildAmbulanceStatus(),
              const SizedBox(height: 24),
              // const Text(
              //   'Active Requests',
              //   style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              // ),
              // const SizedBox(height: 16),
              // _buildRequestsList(),
              const SizedBox(height: 24),
              const Text(
                'Services',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              _buildAmbulanceServiceGrid(context),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        icon: const Icon(Icons.my_location),
        label: const Text('Update Location'),
        backgroundColor: Colors.red.shade700,
      ),
    );
  }

  Widget _buildAmbulanceStatus() {
    return Card(
      elevation: 4,
      color: Colors.green.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green.shade700, size: 40),
            const SizedBox(width: 16),
             Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Status: $status_ambulance',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 4),

                  isOnline? Text('Ready to accept requests'):Text("Not Accepting Request")
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRequestsList() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 3,
      itemBuilder: (context, index) {
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.red.shade100,
              child: Icon(Icons.person, color: Colors.red.shade700),
            ),
            title: Text('Emergency Request #${index + 1}'),
            subtitle: const Text('Location: 2.5 km away'),
            trailing: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade700,
                foregroundColor: Colors.white,
              ),
              child: const Text('Accept'),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAmbulanceServiceGrid(BuildContext context) {
    final services = [
      {'icon': Icons.toggle_on, 'title': 'Manage Status', 'color': Colors.green},
      {'icon': Icons.list_alt, 'title': 'View Requests', 'color': Colors.blue},
      {'icon': Icons.update, 'title': 'Update Status', 'color': Colors.orange},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.2,
      ),
      itemCount: services.length,
      itemBuilder: (context, index) {
        return _buildServiceCard(
          services[index]['icon'] as IconData,
          services[index]['title'] as String,
          services[index]['color'] as Color,
              () {
            switch(services[index]['title'])
            {
              case "View Requests":
                Navigator.push(context, MaterialPageRoute(builder: (context)=>AmbulanceRequestsPage()));
                break;
              case "Update Status":
                Navigator.push(context, MaterialPageRoute(builder: (context)=>LocationPage()));
                break;


            }

              },
        );
      },
    );
  }
}







Widget _buildServiceCard(
    IconData icon, String title, Color color, VoidCallback onTap) {
  return Card(
    elevation: 3,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: color),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    ),
  );
}

Widget _buildDrawer(BuildContext context, String userType) {
  return Drawer(
    child: ListView(
      padding: EdgeInsets.zero,
      children: [
        DrawerHeader(
          decoration: BoxDecoration(
            color: userType == 'User'
                ? Colors.blue.shade700
                : userType == 'Ambulance'
                ? Colors.red.shade700
                : Colors.teal.shade700,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              const CircleAvatar(
                radius: 30,
                backgroundColor: Colors.white,
                child: Icon(Icons.person, size: 40),
              ),
              const SizedBox(height: 12),
              Text(
                '$userType Dashboard',
                style: const TextStyle(color: Colors.white, fontSize: 20),
              ),
            ],
          ),
        ),
        ListTile(
          leading: const Icon(Icons.person),
          title: const Text('User'),
          onTap: () => Navigator.pushReplacementNamed(context, '/user'),
        ),
        ListTile(
          leading: const Icon(Icons.local_hospital),
          title: const Text('Ambulance'),
          onTap: () => Navigator.pushReplacementNamed(context, '/ambulance'),
        ),
        ListTile(
          leading: const Icon(Icons.local_hospital),
          title: const Text('Home Nurse'),
          onTap: () => Navigator.pushReplacementNamed(context, '/nurse'),
        ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.settings),
          title: const Text('Settings'),
          onTap: () {},
        ),
        ListTile(
          leading: const Icon(Icons.logout),
          title: const Text('Logout'),
          onTap: () {

            Navigator.push(context, MaterialPageRoute(builder: (context)=>LoginPage()));

          },
        ),
      ],
    ),
  );
}