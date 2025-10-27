import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'parent_home.dart';

class ParentAuthScreen extends StatefulWidget {
  const ParentAuthScreen({super.key});

  @override
  State<ParentAuthScreen> createState() => _ParentAuthScreenState();
}

class _ParentAuthScreenState extends State<ParentAuthScreen> {
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;
  final _messaging = FirebaseMessaging.instance;

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();

  bool _isLogin = true;
  bool _loading = false;
  String? _error;

  final List<Map<String, String>> _children = [];
  final _childNameController = TextEditingController();
  final _childClassController = TextEditingController();

  void _addChild() {
    if (_childNameController.text.isEmpty || _childClassController.text.isEmpty)
      return;
    setState(() {
      _children.add({
        'studentName': _childNameController.text.trim(),
        'class': _childClassController.text.trim(),
      });
    });
    _childNameController.clear();
    _childClassController.clear();
  }

  Future<void> _submit() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final name = _nameController.text.trim();

    if (email.isEmpty || password.isEmpty || (!_isLogin && name.isEmpty)) {
      setState(() => _error = "Please fill all fields.");
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      UserCredential userCredential;

      if (_isLogin) {
        userCredential = await _auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
      } else {
        userCredential = await _auth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );

        final token = await _messaging.getToken();
        print('=======================$token');

        await _firestore
            .collection('parents')
            .doc(userCredential.user!.uid)
            .set({
              'uid': userCredential.user!.uid,
              'name': name,
              'email': email,
              'children': _children,
              'deviceToken': token,
              'role': 'parent',
              'createdAt': FieldValue.serverTimestamp(),
            });
      }

      final doc = await _firestore
          .collection('parents')
          .doc(userCredential.user!.uid)
          .get();
      final children = doc['children'] as List<dynamic>;

      for (var child in children) {
        final topic = child['class'];
        await _messaging.subscribeToTopic(topic);
        print('Subscribed to topic: $topic');
      }

      Get.offAll(() => const ParentHome());
    } on FirebaseAuthException catch (e) {
      setState(() => _error = e.message);
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Card(
            elevation: 8,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _isLogin ? 'Parent Login' : 'Parent Signup',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (!_isLogin)
                    TextField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Parent Name',
                      ),
                    ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _emailController,
                    decoration: const InputDecoration(labelText: 'Email'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Password'),
                  ),
                  if (!_isLogin) ...[
                    const SizedBox(height: 20),
                    const Text(
                      'Add Children Details',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _childNameController,
                            decoration: const InputDecoration(
                              labelText: 'Student Name',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _childClassController,
                            decoration: const InputDecoration(
                              labelText: 'Class',
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: _addChild,
                          icon: const Icon(Icons.add_circle_outline),
                        ),
                      ],
                    ),
                    Column(
                      children: _children
                          .map(
                            (c) => ListTile(
                              title: Text(c['studentName']!),
                              subtitle: Text('Class: ${c['class']}'),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                  const SizedBox(height: 20),
                  if (_error != null)
                    Text(_error!, style: const TextStyle(color: Colors.red)),
                  _loading
                      ? const CircularProgressIndicator()
                      : ElevatedButton(
                          onPressed: _submit,
                          child: Text(_isLogin ? 'Login' : 'Register'),
                        ),
                  TextButton(
                    onPressed: () => setState(() => _isLogin = !_isLogin),
                    child: Text(
                      _isLogin
                          ? "Don't have an account? Register"
                          : "Already have an account? Login",
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
