import 'package:flutter/material.dart';
import 'student_detail_screen.dart';
import 'attendance_class_screen.dart';
import 'timetable_screen.dart';

class StudentDashboard extends StatelessWidget {
  const StudentDashboard({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1B4C),
      appBar: AppBar(
        title: const Text('Student Dashboard'),
        backgroundColor: const Color.fromARGB(255, 27, 50, 199),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(40),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1.1,
          children: [
            // Assignments
            studentItem(
              context,
              icon: Icons.assignment_outlined,
              title: 'Assignments',
              collectionName: 'assignments',
            ),

            // Attendance
            attendanceItem(context),

            // Time Table (CONNECTED CORRECTLY)
            InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const TimeTableScreen()),
                );
              },
              child: dashboardTile(Icons.calendar_month_outlined, 'Time Table'),
            ),

            // Results
            /*  studentItem(
              context,
              icon: Icons.grade_outlined,
              title: 'Results',
              collectionName: 'results',
            ),*/
          ],
        ),
      ),
    );
  }

  // Normal items
  Widget studentItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String collectionName,
  }) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => StudentDetailScreen(
              title: title,
              collectionName: collectionName,
            ),
          ),
        );
      },
      child: dashboardTile(icon, title),
    );
  }

  // Attendance item
  Widget attendanceItem(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AttendanceClassScreen()),
        );
      },
      child: dashboardTile(Icons.check_circle_outline, 'Attendance'),
    );
  }

  Widget dashboardTile(IconData icon, String title) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF243A8F),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 6)],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 36, color: Colors.white),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
