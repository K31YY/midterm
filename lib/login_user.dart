import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:my_app/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:my_app/app_dashbord.dart';
import 'package:my_app/sing_up_user.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginUser extends StatefulWidget {
  const LoginUser({super.key});

  @override
  State<LoginUser> createState() => _LoginUserState();
}

class _LoginUserState extends State<LoginUser> {
  bool isPassword = true;
  final txt = FocusNode();
  void togglePassword() {
    setState(() {
      isPassword = !isPassword;
      if (txt.hasPrimaryFocus) return;
      txt.canRequestFocus =false;
    });
  }

  final _keyForm = GlobalKey<FormState>();
  TextEditingController controllerEmail = TextEditingController();
  TextEditingController controllerPassword = TextEditingController();

  Future<void> loginUser(String email, String password) async {
    try {
      EasyLoading.show(status: 'Please wait...');//Logging in...
      await Future.delayed(Duration(seconds: 1));
      UserCredential userCredential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(email: email, password: password);
      User? user = userCredential.user;
      if (user != null) {
        // User is logged in
        // Save user information login
        final sp = await SharedPreferences.getInstance();
        DocumentSnapshot uaerData = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();
        Map<String, dynamic> data = uaerData.data() as Map<String, dynamic>;

        sp.setString('UID', user.uid);
        sp.setString('FULLNAME', data['fullname']);
        sp.setString('EMAIL', data['email']);

        EasyLoading.dismiss();
        if (!mounted) return;
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const AppDashbord(),
          ),
          (route) => false,
        );
      } else {
        EasyLoading.showError('Login failed');
      }
    } catch (ex) {
      EasyLoading.showError('Error: $ex');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Login User')),
      body: 
      Form(
        key: _keyForm,
        child:ListView(
          children: <Widget>[
            Container(
              alignment: Alignment.center,
              margin: EdgeInsets.fromLTRB(10, 30, 10, 20),
              child: Image.asset(
                'assets/images/person_icon.png',
                width: 120,
                height: 120,
              ),
            ),
            Container(
              margin: EdgeInsets.all(10),
              child: TextFormField(
                validator: (value){
                  if (value == null || value.isEmpty) {
                    return 'Please enter your email';
                  }
                  if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                    return 'Please enter a valid email address';
                  }
                  return null;
                },
                controller: controllerEmail,
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email),
                ),
              ),
            ),
            Container(
              margin: EdgeInsets.all(10),
              child: TextFormField(
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your password';
                  }
                  if (value.length < 6) {
                    return 'Password must be at least 6 characters long';
                  }
                  return null;
                },
                controller: controllerPassword,
                obscureText: isPassword,
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Password',
                  prefixIcon: Icon(Icons.lock),
                  suffixIcon: Padding(padding: EdgeInsets.fromLTRB(10, 0, 10, 0),
                  child: GestureDetector(
                    onTap: togglePassword,
                    child: Icon(
                      isPassword ? Icons.visibility_rounded : Icons.visibility_off_rounded,
                      color: AppColors.bgColor,
                    ),
                  ),
                  ),
                ),
              ),
            ),
            Container(
              height: 55,
              margin: EdgeInsets.fromLTRB(10, 20, 10, 10),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.bgColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
                onPressed: () {
                  if (_keyForm.currentState!.validate()) {}
                  String email = controllerEmail.text.trim();
                  String password = controllerPassword.text.trim();
                  loginUser(email, password);
                },
                child: Text('LOGIN', style: TextStyle(color: AppColors.white)),
              ),
            ),
            Container(
              margin: EdgeInsets.all(10),
              child: TextButton(
                onPressed: () {},
                child: Text(
                  'Forgot Password?',
                  style: TextStyle(color: AppColors.bgColor),
                ),
              ),
            ),
            SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text('Does not have account?'),
                SizedBox(width: 10),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => SingUpUser()),
                      );
                    },
                  child: Text(
                    'Sign Up',
                    style: TextStyle(color: AppColors.bgColor),
                  ),
                ),
              ],
            ),
          ],
        ),),
    );
  }
}
