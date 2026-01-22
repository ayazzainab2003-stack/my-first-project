import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class TakeQuizScreen extends StatelessWidget {
  const TakeQuizScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Quiz Zone")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('quizzes')
            .orderBy('createdAt')
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator());

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              final doc = snapshot.data!.docs[index];
              final data = doc.data() as Map<String, dynamic>;

              return QuizCard(
                question: data['question'],
                options: List<String>.from(data['options']),
                correctIndex: data['correctIndex'],
              );
            },
          );
        },
      ),
    );
  }
}

// Separate Widget to handle state (Color change on tap)
class QuizCard extends StatefulWidget {
  final String question;
  final List<String> options;
  final int correctIndex;

  const QuizCard({
    super.key,
    required this.question,
    required this.options,
    required this.correctIndex,
  });

  @override
  State<QuizCard> createState() => _QuizCardState();
}

class _QuizCardState extends State<QuizCard> {
  int? _selectedindex;
  bool _answered = false;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 20),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Q: ${widget.question}",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            ...List.generate(4, (index) {
              Color color = Colors.grey.shade200; // Default color

              if (_answered) {
                if (index == widget.correctIndex) {
                  color = Colors
                      .green
                      .shade100; // Correct answer always turns green
                } else if (index == _selectedindex) {
                  color = Colors.red.shade100; // Wrong selection turns red
                }
              }

              return Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: InkWell(
                  onTap: _answered
                      ? null
                      : () {
                          setState(() {
                            _selectedindex = index;
                            _answered = true;
                          });
                        },
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Row(
                      children: [
                        Text("${index + 1}. "),
                        Expanded(child: Text(widget.options[index])),
                        if (_answered && index == widget.correctIndex)
                          const Icon(Icons.check_circle, color: Colors.green),
                        if (_answered &&
                            index == _selectedindex &&
                            index != widget.correctIndex)
                          const Icon(Icons.cancel, color: Colors.red),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
