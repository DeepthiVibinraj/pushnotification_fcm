import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'circulars_screen.dart';

class ParentHome extends StatefulWidget {
  const ParentHome({super.key});

  @override
  State<ParentHome> createState() => _ParentHomeState();
}

class _ParentHomeState extends State<ParentHome> {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  @override
  void initState() {
    super.initState();

    _messaging.requestPermission(alert: true, badge: true, sound: true);

    String className = '5A';
    _messaging.subscribeToTopic(className);

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print(
        'Foreground message: ${message.notification?.title} | ${message.notification?.body}',
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final menuItems = [
      {
        'title': 'Circulars',
        'icon': Icons.notifications,
        'page': const CircularsScreen(),
      },
      {'title': 'Class Info', 'icon': Icons.class_, 'page': null},
      {'title': 'Profile', 'icon': Icons.person, 'page': null},
    ];

    return Scaffold(
      drawer: Drawer(
        child: Column(
          children: [
            SizedBox(
              width: double.infinity,
              child: DrawerHeader(
                decoration: BoxDecoration(color: Colors.green),
                child: Center(
                  child: Text(
                    FirebaseAuth.instance.currentUser?.email ?? 'Parent',

                    style: textTheme.titleLarge?.copyWith(color: Colors.white),
                  ),
                ),
              ),
            ),

            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  ListTile(
                    onTap: () => Get.to(ParentHome()),
                    leading: Icon(Icons.dashboard),
                    title: Text('Dashboard', style: textTheme.titleLarge),
                  ),
                ],
              ),
            ),

            const Divider(),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: InkWell(
                onTap: () async {
                  await FirebaseAuth.instance.signOut();
                },
                child: Row(
                  children: [
                    const Icon(Icons.logout),
                    SizedBox(width: 16),
                    Text('Logout', style: textTheme.titleLarge),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      appBar: AppBar(
        title: const Text('Parent Home'),
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          children: menuItems.map((item) {
            return GestureDetector(
              onTap: () {
                if (item['page'] != null) {
                  Get.to(() => item['page'] as Widget);
                }
              },
              child: Card(
                color: Colors.green[50],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 5,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      item['icon'] as IconData,
                      color: Colors.green,
                      size: 48,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      item['title'] as String,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
