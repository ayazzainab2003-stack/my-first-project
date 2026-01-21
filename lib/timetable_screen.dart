import 'package:flutter/material.dart';

class TimeTableScreen extends StatelessWidget {
  const TimeTableScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1B2A),
      appBar: AppBar(
        title: const Text("Time Table"),
        backgroundColor: const Color(0xFF1B3B6F),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          dayCard(
            day: "Monday",
            periods: [
              ["8:00 - 9:00", "Maths"],
              ["9:00 - 10:00", "English"],
              ["10:00 - 11:00", "Computer"],
              ["11:00 - 12:00", "Physics"],
            ],
          ),
          dayCard(
            day: "Tuesday",
            periods: [
              ["8:00 - 9:00", "Urdu"],
              ["9:00 - 10:00", "English"],
              ["10:00 - 11:00", "Maths"],
              ["11:00 - 12:00", "Computer"],
            ],
          ),
        ],
      ),
    );
  }
}

Widget dayCard({required String day, required List<List<String>> periods}) {
  return Card(
    color: const Color(0xFF1B3B6F),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    margin: const EdgeInsets.only(bottom: 16),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            day.toUpperCase(),
            style: const TextStyle(
              color: Colors.lightBlueAccent,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Divider(color: Colors.white24),
          ...periods.map(
            (p) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  const Icon(
                    Icons.access_time,
                    color: Colors.white70,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      p[0],
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ),
                  Text(
                    p[1],
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
