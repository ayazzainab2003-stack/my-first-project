import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EditTimetableScreen extends StatefulWidget {
  const EditTimetableScreen({super.key});

  @override
  State<EditTimetableScreen> createState() => _EditTimetableScreenState();
}

class _EditTimetableScreenState extends State<EditTimetableScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers for each day
  final TextEditingController _monCtrl = TextEditingController();
  final TextEditingController _tueCtrl = TextEditingController();
  final TextEditingController _wedCtrl = TextEditingController();
  final TextEditingController _thuCtrl = TextEditingController();
  final TextEditingController _friCtrl = TextEditingController();

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchCurrentTimetable();
  }

  // 1. Fetch existing data so the teacher can edit it
  Future<void> _fetchCurrentTimetable() async {
    try {
      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('timetables')
          .doc('weekly_schedule')
          .get();

      if (doc.exists) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        _monCtrl.text = data['monday'] ?? '';
        _tueCtrl.text = data['tuesday'] ?? '';
        _wedCtrl.text = data['wednesday'] ?? '';
        _thuCtrl.text = data['thursday'] ?? '';
        _friCtrl.text = data['friday'] ?? '';
      }
    } catch (e) {
      print("Error fetching timetable: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // 2. Save changes to Firebase
  Future<void> _saveTimetable() async {
    setState(() => _isLoading = true);

    await FirebaseFirestore.instance
        .collection('timetables')
        .doc('weekly_schedule')
        .set({
          'monday': _monCtrl.text,
          'tuesday': _tueCtrl.text,
          'wednesday': _wedCtrl.text,
          'thursday': _thuCtrl.text,
          'friday': _friCtrl.text,
          'updatedAt': FieldValue.serverTimestamp(),
        });

    setState(() => _isLoading = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Timetable Updated Successfully!")),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading)
      return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      appBar: AppBar(title: const Text("Edit Time Table")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildDayInput("Monday", _monCtrl),
              _buildDayInput("Tuesday", _tueCtrl),
              _buildDayInput("Wednesday", _wedCtrl),
              _buildDayInput("Thursday", _thuCtrl),
              _buildDayInput("Friday", _friCtrl),

              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _saveTimetable,
                  icon: const Icon(Icons.save),
                  label: const Text("Save Schedule"),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.all(16),
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDayInput(String day, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: day,
          border: const OutlineInputBorder(),
          helperText: "e.g. 9:00 Math, 10:00 Physics",
        ),
        maxLines: 2,
      ),
    );
  }
}
