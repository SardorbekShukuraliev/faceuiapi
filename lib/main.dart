import 'package:face_security_admin/screens/admin_login_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/person_provider.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => PersonProvider()),
      ],
      child: MaterialApp(
        title: 'Face Security System',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            elevation: 0,
          ),
        ),
        home: const AdminLoginScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}