import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CreateQuizScreen extends StatefulWidget {
  const CreateQuizScreen({super.key});

  @override
  State<CreateQuizScreen> createState() => _CreateQuizScreenState();
}

class _CreateQuizScreenState extends State<CreateQuizScreen> {
  final _questionCtrl = TextEditingController();
  final _opt1Ctrl = TextEditingController();
  final _opt2Ctrl = TextEditingController();
  final _opt3Ctrl = TextEditingController();
  final _opt4Ctrl = TextEditingController();

  // We store the correct option as an integer (1, 2, 3, or 4)
  int _correctOption = 1;
  bool _isLoading = false;

  Future<void> _addQuestion() async {
    if (_questionCtrl.text.isEmpty || _opt1Ctrl.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Fill all fields")));
      return;
    }

    setState(() => _isLoading = true);

    await FirebaseFirestore.instance.collection('quizzes').add({
      'question': _questionCtrl.text,
      'options': [
        _opt1Ctrl.text,
        _opt2Ctrl.text,
        _opt3Ctrl.text,
        _opt4Ctrl.text,
      ],
      'correctIndex': _correctOption - 1, // Store as 0-3 index
      'createdAt': FieldValue.serverTimestamp(),
    });

    setState(() => _isLoading = false);
    Navigator.pop(context);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Question Added!")));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Quiz Question")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _questionCtrl,
              decoration: const InputDecoration(
                labelText: "Question?",
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 20),

            _buildOptionField(1, _opt1Ctrl),
            _buildOptionField(2, _opt2Ctrl),
            _buildOptionField(3, _opt3Ctrl),
            _buildOptionField(4, _opt4Ctrl),

            const SizedBox(height: 20),
            const Text(
              "Select Correct Answer:",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [1, 2, 3, 4].map((i) {
                return Row(
                  children: [
                    Radio<int>(
                      value: i,
                      groupValue: _correctOption,
                      onChanged: (val) => setState(() => _correctOption = val!),
                    ),
                    Text("Opt $i"),
                  ],
                );
              }).toList(),
            ),

            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _addQuestion,
                child: const Text("Post Question"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionField(int num, TextEditingController ctrl) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: ctrl,
        decoration: InputDecoration(
          labelText: "Option $num",
          prefixIcon: const Icon(Icons.circle_outlined),
        ),
      ),
    );
  }
}
