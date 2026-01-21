import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:file_picker/file_picker.dart';

class AssignmentListScreen extends StatelessWidget {
  final String className;

  const AssignmentListScreen({Key? key, required this.className})
    : super(key: key);

  Future<void> uploadSolution(BuildContext context, String assignmentId) async {
    try {
      final result = await FilePicker.platform.pickFiles();

      if (result == null) return;

      final file = result.files.first;

      final storageRef = FirebaseStorage.instance.ref().child(
        'solutions/$className/$assignmentId/${DateTime.now().millisecondsSinceEpoch}_${file.name}',
      );

      await storageRef.putData(file.bytes!);
      final fileUrl = await storageRef.getDownloadURL();

      await FirebaseFirestore.instance
          .collection('assignments')
          .doc(className)
          .collection('items')
          .doc(assignmentId)
          .collection('submissions')
          .add({'fileUrl': fileUrl, 'submittedAt': Timestamp.now()});

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Assignment uploaded successfully")),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Upload failed: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1B4C),
      appBar: AppBar(
        title: Text(className.replaceAll('_', ' ').toUpperCase()),
        backgroundColor: const Color(0xFF1B32C7),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('assignments')
            .doc(className) // MUST match Firestore doc ID
            .collection('items')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                "No assignments found",
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              final doc = snapshot.data!.docs[index];
              final data = doc.data() as Map<String, dynamic>;

              return Card(
                color: const Color(0xFF243A8F),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  title: Text(
                    data['title'] ?? '',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    "${data['subject']} • Due: ${data['due_date']}",
                    style: const TextStyle(color: Colors.white70),
                  ),
                  trailing: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.lightBlueAccent,
                    ),
                    onPressed: () {
                      uploadSolution(context, doc.id);
                    },
                    child: const Text("Upload"),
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
