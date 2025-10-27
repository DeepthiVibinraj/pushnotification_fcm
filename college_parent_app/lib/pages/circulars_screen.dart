import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CircularsScreen extends StatelessWidget {
  const CircularsScreen({super.key});

  Future<List<String>> _getParentClasses() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final doc = await FirebaseFirestore.instance
        .collection('parents')
        .doc(uid)
        .get();

    final children = doc['children'] as List<dynamic>? ?? [];
    return children.map((c) => c['class'] as String).toList();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> _getCircularsStream(
    List<String> classList,
  ) {
    if (classList.isEmpty) {
      return const Stream.empty();
    }

    return FirebaseFirestore.instance
        .collection('circulars')
        .where('class', whereIn: classList)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Circulars')),
      body: FutureBuilder<List<String>>(
        future: _getParentClasses(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final classList = snapshot.data ?? [];

          if (classList.isEmpty) {
            return const Center(
              child: Text('No classes found for your children.'),
            );
          }

          return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _getCircularsStream(classList),
            builder: (context, snapshot2) {
              if (snapshot2.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot2.hasError) {
                return Center(child: Text('Error: ${snapshot2.error}'));
              }

              final circulars = snapshot2.data?.docs ?? [];
              if (circulars.isEmpty) {
                return const Center(child: Text('No circulars available.'));
              }

              return ListView.builder(
                itemCount: circulars.length,
                itemBuilder: (context, index) {
                  final c = circulars[index].data();
                  return Card(
                    margin: const EdgeInsets.all(8),
                    child: ListTile(
                      title: Text(c['title'] ?? ''),
                      subtitle: Text(
                        'Class: ${c['class'] ?? ''}\n${c['description'] ?? ''}',
                        style: const TextStyle(height: 1.5),
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
