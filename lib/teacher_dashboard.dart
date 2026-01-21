import 'package:flutter/material.dart';
import 'dashboard_detail_screen.dart';
import 'attendance_class_screen.dart';

class TeacherDashboard extends StatelessWidget {
  const TeacherDashboard({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1B4C),
      appBar: AppBar(
        title: const Text('Teacher Dashboard'),
        backgroundColor: const Color.fromARGB(255, 52, 75, 223),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(100),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
          childAspectRatio: 1.1,
          children: [
            dashboardItem(
              context,
              icon: Icons.assignment_outlined,
              title: 'Assignments',
              collectionName: 'assignments',
            ),

            // ✅ Attendance FIXED
            attendanceItem(context),

            dashboardItem(
              context,
              icon: Icons.calendar_month_outlined,
              title: 'Time Table',
              collectionName: 'timetable',
            ),

            dashboardItem(
              context,
              icon: Icons.notifications_none,
              title: 'Notices',
              collectionName: 'notices',
            ),
          ],
        ),
      ),
    );
  }

  Widget dashboardItem(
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
            builder: (_) => DashboardDetailScreen(
              title: title,
              collectionName: collectionName,
            ),
          ),
        );
      },
      child: dashboardTile(icon, title),
    );
  }

  // 🟢 Attendance item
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
        color: const Color.fromARGB(255, 27, 48, 109),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 6)],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 58, color: Colors.white),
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
