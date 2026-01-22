import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MarkAttendanceScreen extends StatefulWidget {
  const MarkAttendanceScreen({super.key});

  @override
  State<MarkAttendanceScreen> createState() => _MarkAttendanceScreenState();
}

class _MarkAttendanceScreenState extends State<MarkAttendanceScreen> {
  // Store attendance state locally before saving: { 'uid123': true, 'uid456': false }
  final Map<String, bool> _attendanceStatus = {};
  bool _isSaving = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Mark Attendance")),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              // Fetch ONLY users who are students
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .where('role', isEqualTo: 'student')
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData)
                  return const Center(child: CircularProgressIndicator());

                final students = snapshot.data!.docs;

                if (students.isEmpty) {
                  return const Center(child: Text("No students found."));
                }

                return ListView.builder(
                  itemCount: students.length,
                  itemBuilder: (context, index) {
                    final student = students[index];
                    final uid = student['uid'];
                    final name = student['name'];

                    // Default to 'Present' (true) if not set
                    if (!_attendanceStatus.containsKey(uid)) {
                      _attendanceStatus[uid] = true;
                    }

                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      child: ListTile(
                        leading: CircleAvatar(child: Text(name[0])),
                        title: Text(name),
                        trailing: Switch(
                          value: _attendanceStatus[uid]!,
                          activeColor: Colors.green,
                          inactiveTrackColor: Colors.red[100],
                          onChanged: (val) {
                            setState(() {
                              _attendanceStatus[uid] = val;
                            });
                          },
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _saveAttendance,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                ),
                child: _isSaving
                    ? const CircularProgressIndicator()
                    : const Text("Save Attendance"),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _saveAttendance() async {
    setState(() => _isSaving = true);

    // Save to Firestore 'attendance' collection
    // Document ID could be "Date_ClassId" or auto-generated
    final dateKey = DateTime.now().toString().split(' ')[0]; // 2024-01-22

    await FirebaseFirestore.instance.collection('attendance').add({
      'date': dateKey,
      'records': _attendanceStatus, // Map of UID -> Boolean
      'timestamp': FieldValue.serverTimestamp(),
    });

    setState(() => _isSaving = false);

    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Attendance Saved!")));
      Navigator.pop(context);
    }
  }
}
