import 'package:college_admin_app/pages/circular_screen.dart';
import 'package:college_admin_app/pages/classes_screen.dart';
import 'package:college_admin_app/pages/student_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AdminHome extends StatelessWidget {
  const AdminHome({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final menuItems = [
      {'title': 'Classes', 'icon': Icons.class_, 'page': const ClassesScreen()},
      {
        'title': 'Students',
        'icon': Icons.people,
        'page': const StudentsScreen(),
      },
      {
        'title': 'Circular',
        'icon': Icons.notifications,
        'page': const CircularScreen(),
      },
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Admin Home')),
      drawer: Drawer(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              child: DrawerHeader(
                decoration: BoxDecoration(color: Colors.indigo),
                child: Center(
                  child: Text(
                    FirebaseAuth.instance.currentUser?.email ?? 'Admin',

                    style: const TextStyle(color: Colors.white, fontSize: 24),
                  ),
                ),
              ),
            ),
            ListTile(
              onTap: () => Get.to(AdminHome()),
              leading: Icon(Icons.dashboard),
              title: Text('Dashboard', style: textTheme.titleLarge),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: menuItems.length,
                itemBuilder: (context, index) => ListTile(
                  onTap: () => Get.to(menuItems[index]['page'] as Widget),
                  leading: Icon(menuItems[index]['icon'] as IconData),
                  title: Text(
                    menuItems[index]['title'] as String,
                    style: textTheme.titleLarge,
                  ),
                ),
                padding: EdgeInsets.zero,
              ),
            ),

            const Divider(),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: InkWell(
                onTap: () async {
                  await FirebaseAuth.instance.signOut();
                  Get.offAllNamed('/login');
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
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          children: menuItems.map((item) {
            return GestureDetector(
              onTap: () => Get.to(() => item['page'] as Widget),
              child: Card(
                elevation: 5,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                color: Colors.indigo[50],
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      item['icon'] as IconData,
                      size: 48,
                      color: Colors.indigo,
                    ),
                    const SizedBox(height: 12),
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
