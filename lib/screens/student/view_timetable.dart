import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ViewTimetableScreen extends StatelessWidget {
  const ViewTimetableScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 5, // Mon-Fri
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Weekly Timetable"),
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: "Mon"),
              Tab(text: "Tue"),
              Tab(text: "Wed"),
              Tab(text: "Thu"),
              Tab(text: "Fri"),
            ],
          ),
        ),
        body: StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance
              .collection('timetables')
              .doc('weekly_schedule')
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (!snapshot.hasData || !snapshot.data!.exists) {
              return const Center(child: Text("No timetable uploaded yet."));
            }

            final data = snapshot.data!.data() as Map<String, dynamic>;

            return TabBarView(
              children: [
                _buildDayView(data['monday']),
                _buildDayView(data['tuesday']),
                _buildDayView(data['wednesday']),
                _buildDayView(data['thursday']),
                _buildDayView(data['friday']),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildDayView(String? schedule) {
    if (schedule == null || schedule.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.weekend, size: 50, color: Colors.grey),
            SizedBox(height: 10),
            Text(
              "No classes scheduled.",
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    // Split lines by comma if teacher entered "Math, Science"
    // Or just display the text as a big block.
    // Let's display it nicely card-style.
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Center(
        child: Card(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.class_, size: 40, color: Colors.teal),
                const SizedBox(height: 20),
                Text(
                  schedule,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
