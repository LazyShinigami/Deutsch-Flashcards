import 'package:deutsch_flashcards/services/auth.dart';
import 'package:deutsch_flashcards/screens/homepage.dart';
import 'package:deutsch_flashcards/screens/login_signup.dart';
import 'package:flutter/material.dart';

class Root extends StatefulWidget {
  const Root({super.key});

  @override
  State<Root> createState() => _RootState();
}

class _RootState extends State<Root> {
  final auth = AuthHandler().userStream;
  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: auth,
      builder: (context, snapshot) {
        if (snapshot.data != null) {
          return Homepage(userData: snapshot.data);
        } else {
          return LoginSignupPage();
        }
      },
    );
  }
}
