// import 'package:flutter/material.dart';
//
// void main() {
//   runApp(const ClinicalNarrationApp());
// }
//
// class ClinicalNarrationApp extends StatelessWidget {
//   const ClinicalNarrationApp({Key? key}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'Clinical Narration',
//       theme: ThemeData(
//         primarySwatch: Colors.blue,
//         useMaterial3: true,
//       ),
//       home: const UserHomePage(),
//       routes: {
//         '/user': (context) => const UserHomePage(),
//         '/ambulance': (context) => const AmbulanceHomePage(),
//         '/nurse': (context) => const HomeNurseHomePage(),
//       },
//     );
//   }
// }
//
// // USER HOME PAGE
// class UserHomePage extends StatelessWidget {
//   const UserHomePage({Key? key}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('User Dashboard'),
//         backgroundColor: Colors.blue.shade700,
//         foregroundColor: Colors.white,
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.notifications),
//             onPressed: () {},
//           ),
//         ],
//       ),
//       drawer: _buildDrawer(context, 'User'),
//       body: Container(
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//             colors: [Colors.blue.shade50, Colors.white],
//           ),
//         ),
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.all(16),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               const Text(
//                 'Welcome Back!',
//                 style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
//               ),
//               const SizedBox(height: 8),
//               Text(
//                 'Manage your healthcare needs',
//                 style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
//               ),
//               const SizedBox(height: 24),
//               _buildQuickActions(context),
//               const SizedBox(height: 24),
//               const Text(
//                 'Services',
//                 style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//               ),
//               const SizedBox(height: 16),
//               _buildUserServiceGrid(context),
//             ],
//           ),
//         ),
//       ),
//       floatingActionButton: FloatingActionButton.extended(
//         onPressed: () {},
//         icon: const Icon(Icons.chat),
//         label: const Text('Chatbot'),
//         backgroundColor: Colors.blue.shade700,
//       ),
//     );
//   }
//
//   Widget _buildQuickActions(BuildContext context) {
//     return Card(
//       elevation: 4,
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text(
//               'Quick Actions',
//               style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 16),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceAround,
//               children: [
//                 _buildQuickActionButton(
//                   Icons.local_hospital,
//                   'Request Nurse',
//                   Colors.green,
//                   () {},
//                 ),
//                 _buildQuickActionButton(
//                   Icons.local_hospital,
//                   'Emergency',
//                   Colors.red,
//                   () {},
//                 ),
//                 _buildQuickActionButton(
//                   Icons.phone,
//                   'Contact Doctor',
//                   Colors.blue,
//                   () {},
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildQuickActionButton(
//       IconData icon, String label, Color color, VoidCallback onTap) {
//     return InkWell(
//       onTap: onTap,
//       child: Column(
//         children: [
//           CircleAvatar(
//             radius: 30,
//             backgroundColor: color.withOpacity(0.2),
//             child: Icon(icon, color: color, size: 30),
//           ),
//           const SizedBox(height: 8),
//           Text(label, style: const TextStyle(fontSize: 12)),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildUserServiceGrid(BuildContext context) {
//     final services = [
//       {'icon': Icons.people, 'title': 'Manage Patients', 'color': Colors.blue},
//       {'icon': Icons.person, 'title': 'View Home Nurses', 'color': Colors.teal},
//       {'icon': Icons.pending_actions, 'title': 'Request Status', 'color': Colors.orange},
//       {'icon': Icons.description, 'title': 'Prescriptions', 'color': Colors.purple},
//       {'icon': Icons.assignment, 'title': 'Reports', 'color': Colors.indigo},
//       {'icon': Icons.calendar_today, 'title': 'Daily Details', 'color': Colors.green},
//       {'icon': Icons.local_hospital, 'title': 'Nearest Ambulance', 'color': Colors.red},
//       {'icon': Icons.location_on, 'title': 'Track Ambulance', 'color': Colors.pink},
//       {'icon': Icons.star, 'title': 'Feedback & Rating', 'color': Colors.amber},
//       {'icon': Icons.report_problem, 'title': 'Complaints', 'color': Colors.deepOrange},
//     ];
//
//     return GridView.builder(
//       shrinkWrap: true,
//       physics: const NeverScrollableScrollPhysics(),
//       gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//         crossAxisCount: 2,
//         crossAxisSpacing: 16,
//         mainAxisSpacing: 16,
//         childAspectRatio: 1.2,
//       ),
//       itemCount: services.length,
//       itemBuilder: (context, index) {
//         return _buildServiceCard(
//           services[index]['icon'] as IconData,
//           services[index]['title'] as String,
//           services[index]['color'] as Color,
//           () {},
//         );
//       },
//     );
//   }
// }
//
// // AMBULANCE HOME PAGE
// class AmbulanceHomePage extends StatelessWidget {
//   const AmbulanceHomePage({Key? key}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Ambulance Dashboard'),
//         backgroundColor: Colors.red.shade700,
//         foregroundColor: Colors.white,
//         actions: [
//           Switch(
//             value: true,
//             onChanged: (val) {},
//             activeColor: Colors.white,
//           ),
//           const SizedBox(width: 8),
//         ],
//       ),
//       drawer: _buildDrawer(context, 'Ambulance'),
//       body: Container(
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//             colors: [Colors.red.shade50, Colors.white],
//           ),
//         ),
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.all(16),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               _buildAmbulanceStatus(),
//               const SizedBox(height: 24),
//               const Text(
//                 'Active Requests',
//                 style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//               ),
//               const SizedBox(height: 16),
//               _buildRequestsList(),
//               const SizedBox(height: 24),
//               const Text(
//                 'Services',
//                 style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//               ),
//               const SizedBox(height: 16),
//               _buildAmbulanceServiceGrid(context),
//             ],
//           ),
//         ),
//       ),
//       floatingActionButton: FloatingActionButton.extended(
//         onPressed: () {},
//         icon: const Icon(Icons.my_location),
//         label: const Text('Update Location'),
//         backgroundColor: Colors.red.shade700,
//       ),
//     );
//   }
//
//   Widget _buildAmbulanceStatus() {
//     return Card(
//       elevation: 4,
//       color: Colors.green.shade50,
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Row(
//           children: [
//             Icon(Icons.check_circle, color: Colors.green.shade700, size: 40),
//             const SizedBox(width: 16),
//             const Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     'Status: Available',
//                     style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                   ),
//                   SizedBox(height: 4),
//                   Text('Ready to accept requests'),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildRequestsList() {
//     return ListView.builder(
//       shrinkWrap: true,
//       physics: const NeverScrollableScrollPhysics(),
//       itemCount: 3,
//       itemBuilder: (context, index) {
//         return Card(
//           margin: const EdgeInsets.only(bottom: 12),
//           child: ListTile(
//             leading: CircleAvatar(
//               backgroundColor: Colors.red.shade100,
//               child: Icon(Icons.person, color: Colors.red.shade700),
//             ),
//             title: Text('Emergency Request #${index + 1}'),
//             subtitle: const Text('Location: 2.5 km away'),
//             trailing: ElevatedButton(
//               onPressed: () {},
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.red.shade700,
//                 foregroundColor: Colors.white,
//               ),
//               child: const Text('Accept'),
//             ),
//           ),
//         );
//       },
//     );
//   }
//
//   Widget _buildAmbulanceServiceGrid(BuildContext context) {
//     final services = [
//       {'icon': Icons.toggle_on, 'title': 'Manage Status', 'color': Colors.green},
//       {'icon': Icons.list_alt, 'title': 'View Requests', 'color': Colors.blue},
//       {'icon': Icons.update, 'title': 'Update Status', 'color': Colors.orange},
//     ];
//
//     return GridView.builder(
//       shrinkWrap: true,
//       physics: const NeverScrollableScrollPhysics(),
//       gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//         crossAxisCount: 2,
//         crossAxisSpacing: 16,
//         mainAxisSpacing: 16,
//         childAspectRatio: 1.2,
//       ),
//       itemCount: services.length,
//       itemBuilder: (context, index) {
//         return _buildServiceCard(
//           services[index]['icon'] as IconData,
//           services[index]['title'] as String,
//           services[index]['color'] as Color,
//           () {},
//         );
//       },
//     );
//   }
// }
//
// // HOME NURSE HOME PAGE
// class HomeNurseHomePage extends StatelessWidget {
//   const HomeNurseHomePage({Key? key}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Home Nurse Dashboard'),
//         backgroundColor: Colors.teal.shade700,
//         foregroundColor: Colors.white,
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.notifications),
//             onPressed: () {},
//           ),
//         ],
//       ),
//       drawer: _buildDrawer(context, 'Home Nurse'),
//       body: Container(
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//             colors: [Colors.teal.shade50, Colors.white],
//           ),
//         ),
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.all(16),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               const Text(
//                 'Today\'s Schedule',
//                 style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
//               ),
//               const SizedBox(height: 8),
//               Text(
//                 'You have 3 assigned patients',
//                 style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
//               ),
//               const SizedBox(height: 24),
//               _buildPatientsList(),
//               const SizedBox(height: 24),
//               const Text(
//                 'Services',
//                 style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//               ),
//               const SizedBox(height: 16),
//               _buildNurseServiceGrid(context),
//             ],
//           ),
//         ),
//       ),
//       floatingActionButton: FloatingActionButton.extended(
//         onPressed: () {},
//         icon: const Icon(Icons.phone),
//         label: const Text('Contact Doctor'),
//         backgroundColor: Colors.teal.shade700,
//       ),
//     );
//   }
//
//   Widget _buildPatientsList() {
//     return ListView.builder(
//       shrinkWrap: true,
//       physics: const NeverScrollableScrollPhysics(),
//       itemCount: 3,
//       itemBuilder: (context, index) {
//         return Card(
//           margin: const EdgeInsets.only(bottom: 12),
//           elevation: 3,
//           child: ListTile(
//             leading: CircleAvatar(
//               backgroundColor: Colors.teal.shade100,
//               child: Text('P${index + 1}'),
//             ),
//             title: Text('Patient ${index + 1}'),
//             subtitle: const Text('Visit scheduled at 10:00 AM'),
//             trailing: IconButton(
//               icon: const Icon(Icons.arrow_forward_ios),
//               onPressed: () {},
//             ),
//           ),
//         );
//       },
//     );
//   }
//
//   Widget _buildNurseServiceGrid(BuildContext context) {
//     final services = [
//       {'icon': Icons.person, 'title': 'Patient Details', 'color': Colors.blue},
//       {'icon': Icons.description, 'title': 'Prescriptions', 'color': Colors.purple},
//       {'icon': Icons.assignment, 'title': 'Manage Reports', 'color': Colors.indigo},
//       {'icon': Icons.calendar_today, 'title': 'Daily Details', 'color': Colors.green},
//       {'icon': Icons.analytics, 'title': 'Prediction Results', 'color': Colors.orange},
//       {'icon': Icons.star, 'title': 'Feedback & Rating', 'color': Colors.amber},
//     ];
//
//     return GridView.builder(
//       shrinkWrap: true,
//       physics: const NeverScrollableScrollPhysics(),
//       gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//         crossAxisCount: 2,
//         crossAxisSpacing: 16,
//         mainAxisSpacing: 16,
//         childAspectRatio: 1.2,
//       ),
//       itemCount: services.length,
//       itemBuilder: (context, index) {
//         return _buildServiceCard(
//           services[index]['icon'] as IconData,
//           services[index]['title'] as String,
//           services[index]['color'] as Color,
//           () {},
//         );
//       },
//     );
//   }
// }
//
// // SHARED WIDGETS
// Widget _buildServiceCard(
//     IconData icon, String title, Color color, VoidCallback onTap) {
//   return Card(
//     elevation: 3,
//     child: InkWell(
//       onTap: onTap,
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(icon, size: 40, color: color),
//             const SizedBox(height: 12),
//             Text(
//               title,
//               textAlign: TextAlign.center,
//               style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
//             ),
//           ],
//         ),
//       ),
//     ),
//   );
// }
//
// Widget _buildDrawer(BuildContext context, String userType) {
//   return Drawer(
//     child: ListView(
//       padding: EdgeInsets.zero,
//       children: [
//         DrawerHeader(
//           decoration: BoxDecoration(
//             color: userType == 'User'
//                 ? Colors.blue.shade700
//                 : userType == 'Ambulance'
//                     ? Colors.red.shade700
//                     : Colors.teal.shade700,
//           ),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             mainAxisAlignment: MainAxisAlignment.end,
//             children: [
//               const CircleAvatar(
//                 radius: 30,
//                 backgroundColor: Colors.white,
//                 child: Icon(Icons.person, size: 40),
//               ),
//               const SizedBox(height: 12),
//               Text(
//                 '$userType Dashboard',
//                 style: const TextStyle(color: Colors.white, fontSize: 20),
//               ),
//             ],
//           ),
//         ),
//         ListTile(
//           leading: const Icon(Icons.person),
//           title: const Text('User'),
//           onTap: () => Navigator.pushReplacementNamed(context, '/user'),
//         ),
//         ListTile(
//           leading: const Icon(Icons.local_hospital),
//           title: const Text('Ambulance'),
//           onTap: () => Navigator.pushReplacementNamed(context, '/ambulance'),
//         ),
//         ListTile(
//           leading: const Icon(Icons.local_hospital),
//           title: const Text('Home Nurse'),
//           onTap: () => Navigator.pushReplacementNamed(context, '/nurse'),
//         ),
//         const Divider(),
//         ListTile(
//           leading: const Icon(Icons.settings),
//           title: const Text('Settings'),
//           onTap: () {},
//         ),
//         ListTile(
//           leading: const Icon(Icons.logout),
//           title: const Text('Logout'),
//           onTap: () {},
//         ),
//       ],
//     ),
//   );
// }