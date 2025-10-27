import 'package:college_admin_app/pages/notification_service.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class CircularScreen extends StatefulWidget {
  const CircularScreen({super.key});

  @override
  State<CircularScreen> createState() => _CircularScreenState();
}

class _CircularScreenState extends State<CircularScreen> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  String? selectedClass;

  Future<void> _sendCircular() async {
    if (selectedClass == null ||
        _titleController.text.isEmpty ||
        _descController.text.isEmpty)
      return;

    await FirebaseFirestore.instance.collection('circulars').add({
      'title': _titleController.text.trim(),
      'description': _descController.text.trim(),
      'class': selectedClass,
      'createdAt': FieldValue.serverTimestamp(),
    });

    await FirebaseMessaging.instance.subscribeToTopic(selectedClass!);

    print('====================== Sending circular to class: $selectedClass');
    await NotificationService.sendTopicNotification(
      topic: selectedClass!,
      title: 'New Circular',
      body: 'Circular for class $selectedClass is published!',
    );

    _titleController.clear();
    _descController.clear();

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Circular Sent!')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Send Circular')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            StreamBuilder(
              stream: FirebaseFirestore.instance
                  .collection('classes')
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const CircularProgressIndicator();
                final classes = snapshot.data!.docs;
                return DropdownButtonFormField<String>(
                  value: selectedClass,
                  hint: const Text('Select Class'),
                  items: classes
                      .map(
                        (c) => DropdownMenuItem<String>(
                          value: c['className'],
                          child: Text(c['className']),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    setState(() => selectedClass = val);
                    print('---------------------- Selected class: $val');
                  },
                );
              },
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Circular Title',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _descController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Circular Description',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: _sendCircular, child: const Text('Send')),
          ],
        ),
      ),
    );
  }
}
