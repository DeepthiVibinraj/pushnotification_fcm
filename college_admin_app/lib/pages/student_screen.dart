import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class StudentsScreen extends StatefulWidget {
  const StudentsScreen({super.key});

  @override
  State<StudentsScreen> createState() => _StudentsScreenState();
}

class _StudentsScreenState extends State<StudentsScreen> {
  final _studentName = TextEditingController();
  final _className = TextEditingController();
  final _email = TextEditingController();
  final _parentName = TextEditingController();
  final _contact = TextEditingController();

  Future<void> _addStudent() async {
    if (_studentName.text.isEmpty ||
        _className.text.isEmpty ||
        _email.text.isEmpty)
      return;

    await FirebaseFirestore.instance.collection('students').add({
      'studentName': _studentName.text.trim(),
      'class': _className.text.trim(),
      'email': _email.text.trim(),
      'parentName': _parentName.text.trim(),
      'contact': _contact.text.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });

    _studentName.clear();
    _className.clear();
    _email.clear();
    _parentName.clear();
    _contact.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Students')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildTextField(_studentName, 'Student Name'),
            _buildTextField(_className, 'Class'),
            _buildTextField(_email, 'Email'),
            _buildTextField(_parentName, 'Parent Name'),
            _buildTextField(_contact, 'Contact Number'),
            const SizedBox(height: 10),
            ElevatedButton(onPressed: _addStudent, child: const Text('Add')),
            const SizedBox(height: 20),
            StreamBuilder(
              stream: FirebaseFirestore.instance
                  .collection('students')
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const CircularProgressIndicator();
                }
                final students = snapshot.data!.docs;
                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: students.length,
                  itemBuilder: (context, index) {
                    final s = students[index];
                    return Card(
                      child: ListTile(
                        title: Text(s['studentName']),
                        subtitle: Text(
                          'Class: ${s['class']} | Parent: ${s['parentName']}',
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}
