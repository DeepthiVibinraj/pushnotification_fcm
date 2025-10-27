import 'package:college_admin_app/firebase_options.dart';
import 'package:college_admin_app/pages/admin_auth_screen.dart';
import 'package:college_admin_app/pages/admin_home_screen.dart';
import 'package:college_admin_app/theme/apptheme.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await dotenv.load(fileName: ".env");
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Admin Auth Demo',
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      theme: ThemeData.light().copyWith(
        colorScheme: AppTheme.lightTheme.colorScheme,
        appBarTheme: AppTheme.lightTheme.appBarTheme,
        textTheme: AppTheme.lightTheme.textTheme,
        listTileTheme: AppTheme.lightTheme.listTileTheme,
        scaffoldBackgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      ),
      getPages: [
        GetPage(name: '/', page: () => const AdminAuthScreen()),
        GetPage(name: '/adminHome', page: () => const AdminHome()),
      ],
    );
  }
}
