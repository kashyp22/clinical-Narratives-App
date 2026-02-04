import 'package:a/login.dart';
import 'package:a/user/Chatbot.dart';
import 'package:a/user/send_complaint.dart';
import 'package:a/user/send_feedback.dart';
import 'package:a/user/view_all_ambulance.dart';
import 'package:a/user/view_ambulance_req_status.dart';
import 'package:a/user/view_patients.dart';
import 'package:flutter/material.dart';

class UserHomePage extends StatefulWidget {
  const UserHomePage({Key? key}) : super(key: key);

  @override
  State<UserHomePage> createState() => _UserHomePageState();
}

class _UserHomePageState extends State<UserHomePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('User Dashboard'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () {},
          ),
        ],
      ),
      drawer: _buildDrawer(context, 'User'),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.blue.shade50, Colors.white],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Welcome Back!',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Manage your healthcare needs',
                style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
              ),
              const SizedBox(height: 24),
              _buildQuickActions(context),
              const SizedBox(height: 24),
              const Text(
                'Services',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              _buildUserServiceGrid(context),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (context)=>ChatScreen()));
        },
        icon: const Icon(Icons.chat),
        label: const Text('Chatbot'),
        backgroundColor: Colors.blue.shade700,
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Quick Actions',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildQuickActionButton(
                  Icons.local_hospital,
                  'Request Nurse',
                  Colors.green,
                      () {},
                ),
                _buildQuickActionButton(
                  Icons.local_hospital,
                  'Emergency',
                  Colors.red,
                      () {},
                ),
                _buildQuickActionButton(
                  Icons.phone,
                  'Contact Doctor',
                  Colors.blue,
                      () {},
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionButton(
      IconData icon, String label, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: color.withOpacity(0.2),
            child: Icon(icon, color: color, size: 30),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildUserServiceGrid(BuildContext context) {
    final services = [
      {'icon': Icons.people, 'title': 'Manage Patients', 'color': Colors.blue},
      // {'icon': Icons.person, 'title': 'Nurses', 'color': Colors.teal},
      // {'icon': Icons.pending_actions, 'title': 'Request Status', 'color': Colors.orange},
      // {'icon': Icons.description, 'title': 'Prescriptions', 'color': Colors.purple},
      // {'icon': Icons.assignment, 'title': 'Reports', 'color': Colors.indigo},
      // {'icon': Icons.calendar_today, 'title': 'Daily Details', 'color': Colors.green},
      {'icon': Icons.local_hospital, 'title': 'Nearest Ambulance', 'color': Colors.red},
      {'icon': Icons.location_on, 'title': 'Ambulance status', 'color': Colors.pink},
      {'icon': Icons.star, 'title': 'Feedback', 'color': Colors.amber},
      {'icon': Icons.report_problem, 'title': 'Complaints', 'color': Colors.deepOrange},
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
              switch(services[index]['title']){
                case "Manage Patients":
                  Navigator.push(context, MaterialPageRoute(builder: (context)=>ViewPatientsPage()));
                  break;
                case "Nearest Ambulance":
                  Navigator.push(context, MaterialPageRoute(builder: (context)=>ViewAmbulancesPage()));
                  break;
                case "Ambulance status":
                  Navigator.push(context, MaterialPageRoute(builder: (context)=>AmbulanceRequestStatusPage()));
                  break;
                case "Feedback":
                  Navigator.push(context, MaterialPageRoute(builder: (context)=>SendFeedbackPage()));
                  break;
                case "Complaints":
                  Navigator.push(context, MaterialPageRoute(builder: (context)=>view_reply()));
                  break;
                case "Manage Patients":
                  Navigator.push(context, MaterialPageRoute(builder: (context)=>ViewPatientsPage()));
                  break;
              }


              },
        );
      },
    );
  }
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