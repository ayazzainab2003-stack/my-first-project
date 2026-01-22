import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart'; // <--- THIS WAS MISSING!

class CreateAssignmentScreen extends StatefulWidget {
  const CreateAssignmentScreen({super.key});

  @override
  State<CreateAssignmentScreen> createState() => _CreateAssignmentScreenState();
}

class _CreateAssignmentScreenState extends State<CreateAssignmentScreen> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _subjectController = TextEditingController();

  DateTime? _dueDate;
  bool _isPosting = false;

  // Function to Pick Date
  // Function to Pick Date
  Future<void> _pickDate() async {
    final now = DateTime.now();

    final picked = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 1)), // Default to tomorrow
      firstDate: now, // Earliest allowed date is today
      lastDate: DateTime(
        2030,
      ), // <--- CHANGE THIS (Was 2026, which is too early)
    );

    if (picked != null) {
      setState(() => _dueDate = picked);
    }
  }

  // Upload Logic (Text Only)
  Future<void> _postAssignment() async {
    if (_titleController.text.isEmpty ||
        _descController.text.isEmpty ||
        _dueDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please fill all fields and pick a date."),
        ),
      );
      return;
    }

    setState(() => _isPosting = true);

    try {
      await FirebaseFirestore.instance.collection('assignments').add({
        'title': _titleController.text.trim(),
        'subject': _subjectController.text.trim(),
        'description': _descController.text.trim(),
        'dueDate': Timestamp.fromDate(_dueDate!),
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Assignment Posted!")));
        Navigator.pop(context); // Return to dashboard
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      if (mounted) setState(() => _isPosting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Post New Assignment")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Subject Field
            TextField(
              controller: _subjectController,
              decoration: const InputDecoration(
                labelText: "Subject (e.g. Math)",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.book),
              ),
            ),
            const SizedBox(height: 16),

            // Title Field
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: "Assignment Title",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            // Description Field
            TextField(
              controller: _descController,
              decoration: const InputDecoration(
                labelText: "Instructions / Details",
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
              maxLines: 6,
            ),
            const SizedBox(height: 20),

            // Date Picker
            ListTile(
              title: Text(
                _dueDate == null
                    ? "Select Due Date"
                    : "Due: ${DateFormat('yyyy-MM-dd').format(_dueDate!)}", // Now this works!
                style: TextStyle(
                  color: _dueDate == null ? Colors.grey : Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
              trailing: const Icon(Icons.calendar_today),
              shape: RoundedRectangleBorder(
                side: const BorderSide(color: Colors.grey),
                borderRadius: BorderRadius.circular(4),
              ),
              onTap: _pickDate,
            ),
            const SizedBox(height: 30),

            // Post Button
            ElevatedButton(
              onPressed: _isPosting ? null : _postAssignment,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(16),
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
              ),
              child: _isPosting
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Post Assignment"),
            ),
          ],
        ),
      ),
    );
  }
}
