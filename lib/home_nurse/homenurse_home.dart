import 'package:a/home_nurse/view_assigned_patients_details.dart';
import 'package:a/home_nurse/view_feedback.dart';
import 'package:a/home_nurse/view_patients_summary.dart';
import 'package:a/login.dart';
import 'package:flutter/material.dart';

class HomeNurseHomePage extends StatefulWidget {
  const HomeNurseHomePage({Key? key}) : super(key: key);

  @override
  State<HomeNurseHomePage> createState() => _HomeNurseHomePageState();
}

class _HomeNurseHomePageState extends State<HomeNurseHomePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home Nurse Dashboard'),
        backgroundColor: Colors.teal.shade700,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () {},
          ),
        ],
      ),
      drawer: _buildDrawer(context, 'Home Nurse'),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.teal.shade50, Colors.white],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Welcome\' Nurse',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              // const SizedBox(height: 8),
              // Text(
              //   'You have 3 assigned patients',
              //   style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
              // ),
              // const SizedBox(height: 24),
              // _buildPatientsList(),
              const SizedBox(height: 24),
              const Text(
                'Services',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              _buildNurseServiceGrid(context),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        icon: const Icon(Icons.phone),
        label: const Text('Contact Doctor'),
        backgroundColor: Colors.teal.shade700,
      ),
    );
  }

  Widget _buildPatientsList() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 3,
      itemBuilder: (context, index) {
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 3,
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.teal.shade100,
              child: Text('P${index + 1}'),
            ),
            title: Text('Patient ${index + 1}'),
            subtitle: const Text('Visit scheduled at 10:00 AM'),
            trailing: IconButton(
              icon: const Icon(Icons.arrow_forward_ios),
              onPressed: () {},
            ),
          ),
        );
      },
    );
  }

  Widget _buildNurseServiceGrid(BuildContext context) {
    final services = [
      {'icon': Icons.person, 'title': 'Patient Details', 'color': Colors.blue},
      // {'icon': Icons.description, 'title': 'Prescriptions', 'color': Colors.purple},
      // {'icon': Icons.assignment, 'title': 'Manage Reports', 'color': Colors.indigo},
      {'icon': Icons.analytics, 'title': 'Patient Summary', 'color': Colors.orange},
      {'icon': Icons.star, 'title': 'Feedback & Rating', 'color': Colors.amber},
      {'icon': Icons.calendar_today, 'title': 'Log out', 'color': Colors.green},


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
              case "Patient Details":
                Navigator.push(context, MaterialPageRoute(builder: (context)=>ViewAssignedPatientsPage()));
                break;
              case "Patient Summary":
                Navigator.push(context, MaterialPageRoute(builder: (context)=>View_patient_summary()));
                break;
              case "Feedback & Rating":
                Navigator.push(context, MaterialPageRoute(builder: (context)=>FeedbackPage()));
                break;
              case "Log out":
                Navigator.push(context, MaterialPageRoute(builder: (context)=>LoginPage()));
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
          onTap: () {},
        ),
      ],
    ),
  );
}