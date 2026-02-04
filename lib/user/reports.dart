import 'package:a/user/view_daily_details.dart';
import 'package:a/user/view_patient_records.dart';
import 'package:a/user/view_prescription.dart';
import 'package:flutter/material.dart';


class PatientRecordsPage extends StatelessWidget {
  final int pid;

  const PatientRecordsPage({super.key, required this.pid});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Patient Records"),
          bottom: const TabBar(
            tabs: [
              Tab(text: "Prescriptions"),
              Tab(text: "Reports"),
              Tab(text: "Daily Details"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            PrescriptionsTab(pid: pid),
            ReportsTab(pid: pid),
            DailyDetailsTab(patientId: pid.toString()),
          ],
        ),
      ),
    );
  }
}
