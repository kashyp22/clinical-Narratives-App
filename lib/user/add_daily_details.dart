// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:http/http.dart' as http;
//
// class AddDailyDetailPage extends StatefulWidget {
//   final String patientId;
//   AddDailyDetailPage({required this.patientId});
//
//   @override
//   _AddDailyDetailPageState createState() => _AddDailyDetailPageState();
// }
//
// class _AddDailyDetailPageState extends State<AddDailyDetailPage> {
//   final TextEditingController _notesController = TextEditingController();
//   final TextEditingController _bpController = TextEditingController();
//   final TextEditingController _sugarController = TextEditingController();
//   final TextEditingController _hbController = TextEditingController();
//   final TextEditingController _oxygenController = TextEditingController();
//   final TextEditingController _pulseController = TextEditingController();
//
//   Future<void> _addDailyDetail() async {
//     final prefs = await SharedPreferences.getInstance();
//     String? lid = prefs.getString('lid');
//     String? url = prefs.getString('url');
//
//     if (lid == null || url == null) {
//       Fluttertoast.showToast(msg: "User ID or URL not found");
//       return;
//     }
//
//     try {
//       final response = await http.post(
//         Uri.parse(url + "/add_daily_detail/"),
//         body: {
//           'pid': widget.patientId,
//           'lid': lid,
//           'notes': _notesController.text,
//           'bp': _bpController.text,
//           'sugar': _sugarController.text,
//           'hb': _hbController.text,
//           'oxygen': _oxygenController.text,
//           'pulse': _pulseController.text,
//         },
//       );
//
//       var data = jsonDecode(response.body);
//       if (data['status'] == 'ok') {
//         Fluttertoast.showToast(msg: "Daily Detail Added");
//         Navigator.pop(context);
//       } else {
//         Fluttertoast.showToast(msg: "Failed to add detail");
//       }
//     } catch (e) {
//       Fluttertoast.showToast(msg: "Error: $e");
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text("Add Daily Detail")),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           children: [
//             TextField(controller: _notesController, decoration: InputDecoration(labelText: "Notes")),
//             TextField(controller: _bpController, decoration: InputDecoration(labelText: "BP")),
//             TextField(controller: _sugarController, decoration: InputDecoration(labelText: "Sugar")),
//             TextField(controller: _hbController, decoration: InputDecoration(labelText: "HB")),
//             TextField(controller: _oxygenController, decoration: InputDecoration(labelText: "Oxygen")),
//             TextField(controller: _pulseController, decoration: InputDecoration(labelText: "Pulse")),
//             SizedBox(height: 20),
//             ElevatedButton(onPressed: _addDailyDetail, child: Text("Submit")),
//           ],
//         ),
//       ),
//     );
//   }
// }


import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class AddDailyDetailPage extends StatefulWidget {
  final String patientId;
  const AddDailyDetailPage({required this.patientId, Key? key}) : super(key: key);

  @override
  _AddDailyDetailPageState createState() => _AddDailyDetailPageState();
}

class _AddDailyDetailPageState extends State<AddDailyDetailPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _notesController = TextEditingController();
  final TextEditingController _bpController = TextEditingController();
  final TextEditingController _sugarController = TextEditingController();
  final TextEditingController _hbController = TextEditingController();
  final TextEditingController _oxygenController = TextEditingController();
  final TextEditingController _pulseController = TextEditingController();

  bool _isLoading = false;

  // Dropdown values
  String? _cp;       // chest pain type
  String? _slope;    // slope of ST segment
  String? _thal;     // thalassemia
  String? _exang;    // exercise-induced angina

  Future<void> _addDailyDetail() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final prefs = await SharedPreferences.getInstance();
    String? lid = prefs.getString('lid');
    String? url = prefs.getString('url');

    if (lid == null || url == null) {
      Fluttertoast.showToast(msg: "User ID or URL not found");
      setState(() => _isLoading = false);
      return;
    }

    try {
      final response = await http.post(
        Uri.parse("$url/add_daily_detail/"),
        body: {
          'pid': widget.patientId,
          'lid': lid,
          'notes': _notesController.text,
          'bp': _bpController.text,
          'sugar': _sugarController.text,
          'hb': _hbController.text,
          'oxygen': _oxygenController.text,
          'pulse': _pulseController.text,
          'cp': _cp ?? "",
          'slope': _slope ?? "",
          'thal': _thal ?? "",
          'exang': _exang ?? "",
        },
      );

      var data = jsonDecode(response.body);
      if (data['status'] == 'ok') {
        Fluttertoast.showToast(msg: "Daily Detail Added");
        Navigator.pop(context);
      } else {
        Fluttertoast.showToast(msg: "Failed to add detail");
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Error: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(),
      ),
      validator: (value) =>
      value == null || value.isEmpty ? "Please enter $label" : null,
    );
  }

  Widget _buildDropdown({
    required String label,
    required List<String> items,
    required String? value,
    required void Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(),
      ),
      items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
      onChanged: onChanged,
      validator: (val) => null, // optional, so no strict validation
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Daily Detail")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildTextField(controller: _notesController, label: "Notes"),
              const SizedBox(height: 12),
              _buildTextField(
                  controller: _bpController,
                  label: "BP",
                  keyboardType: TextInputType.number),
              const SizedBox(height: 12),
              _buildTextField(
                  controller: _sugarController,
                  label: "Sugar",
                  keyboardType: TextInputType.number),
              const SizedBox(height: 12),
              _buildTextField(
                  controller: _hbController,
                  label: "HB",
                  keyboardType: TextInputType.number),
              const SizedBox(height: 12),
              _buildTextField(
                  controller: _oxygenController,
                  label: "Oxygen",
                  keyboardType: TextInputType.number),
              const SizedBox(height: 12),
              _buildTextField(
                  controller: _pulseController,
                  label: "Pulse",
                  keyboardType: TextInputType.number),
              const SizedBox(height: 20),

              // Dropdowns for optional categorical fields
              _buildDropdown(
                label: "Chest Pain Type (cp)",
                items: ["0 - Typical angina", "1 - Atypical angina", "2 - Non-anginal pain", "3 - Asymptomatic"],
                value: _cp,
                onChanged: (val) => setState(() => _cp = val),
              ),
              const SizedBox(height: 12),
              _buildDropdown(
                label: "Slope of ST Segment",
                items: ["0 - Upsloping", "1 - Flat", "2 - Downsloping"],
                value: _slope,
                onChanged: (val) => setState(() => _slope = val),
              ),
              const SizedBox(height: 12),
              _buildDropdown(
                label: "Thalassemia (thal)",
                items: ["1 - Normal", "2 - Fixed defect", "3 - Reversible defect"],
                value: _thal,
                onChanged: (val) => setState(() => _thal = val),
              ),
              const SizedBox(height: 12),
              _buildDropdown(
                label: "Exercise-induced Angina (exang)",
                items: ["0 - No", "1 - Yes"],
                value: _exang,
                onChanged: (val) => setState(() => _exang = val),
              ),
              const SizedBox(height: 20),

              _isLoading
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                onPressed: _addDailyDetail,
                child: const Text("Submit"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}