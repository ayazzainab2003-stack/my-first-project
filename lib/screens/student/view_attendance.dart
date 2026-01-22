import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ViewAttendanceScreen extends StatelessWidget {
  const ViewAttendanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(title: const Text("My Attendance")),
      body: StreamBuilder<QuerySnapshot>(
        // Query: Get all attendance records
        // Note: In a real app, you might want to order by 'date'
        stream: FirebaseFirestore.instance.collection('attendance').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator());

          // Filter documents client-side to see if my ID is in the record
          // (For better performance with 1000s of records, use ArrayContains in Firestore)
          final myAttendance = snapshot.data!.docs.where((doc) {
            final records = doc['records'] as Map<String, dynamic>;
            return records.containsKey(uid);
          }).toList();

          if (myAttendance.isEmpty) {
            return const Center(child: Text("No attendance records found."));
          }

          return ListView.builder(
            itemCount: myAttendance.length,
            itemBuilder: (context, index) {
              final doc = myAttendance[index];
              final date = doc['date'];
              final records = doc['records'] as Map<String, dynamic>;
              final isPresent = records[uid] == true;

              return Card(
                color: isPresent ? Colors.green[50] : Colors.red[50],
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading: Icon(
                    isPresent ? Icons.check_circle : Icons.cancel,
                    color: isPresent ? Colors.green : Colors.red,
                  ),
                  title: Text("Date: $date"),
                  trailing: Text(
                    isPresent ? "Present" : "Absent",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isPresent ? Colors.green[800] : Colors.red[800],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
