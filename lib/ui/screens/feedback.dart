import 'package:flutter/material.dart';
import 'package:notes/models/store.dart';
import 'package:notes/actions/navigation_actions.dart';

class FeedbackScreen extends StatelessWidget {
  const FeedbackScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Feedback')),
      body: Icon(Icons.feedback, size: 100, color: Colors.amber),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          apply(
            PushDialog(
              AlertDialog(
                title: Text('Feedback'),
                content: TextField(
                  decoration: InputDecoration(
                    hintText: 'Enter your feedback',
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => apply(Pop()),
                    child: Text('Submit'),
                  ),
                ],
              ),
            ),
          );
        },
        child: Icon(Icons.send),
      ),
    );
  }
}
