import 'package:flutter/material.dart';
import 'views/login_page.dart';
import 'views/home_page.dart';
import 'service/auth_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Bookora',
      theme: ThemeData(primarySwatch: Colors.deepPurple),
      home: FutureBuilder<bool>(
        future: AuthService().isLoggedIn(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const CircularProgressIndicator();
          if (snapshot.data == true) {
            return const HomePage(); // Người dùng đã login
          } else {
            return const LoginScreen(); // Chưa login
          }
        },
      ),
    );
  }
}
