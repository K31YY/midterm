import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:my_app/app_dashbord.dart';
import 'package:my_app/login_user.dart';

class AppAuth extends StatelessWidget {
  const AppAuth({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, data) {
        if (data.connectionState == ConnectionState.waiting) {
          return  Center(child: CircularProgressIndicator());
        } 
        if (data.hasData) {
          return  const AppDashbord();
        }
        return const LoginUser();
      },
    );
  }
}