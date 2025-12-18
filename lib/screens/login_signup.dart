import 'package:deutsch_flashcards/services/auth.dart';
import 'package:deutsch_flashcards/widgets/commons.dart';
import 'package:flutter/material.dart';

class LoginSignupPage extends StatefulWidget {
  const LoginSignupPage({super.key});

  @override
  State<LoginSignupPage> createState() => _LoginSignupPageState();
}

class _LoginSignupPageState extends State<LoginSignupPage> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool errorMsg = false;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Shaders.blacks[0],
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Let\'s Get You Started!',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                  wordSpacing: 5,
                  color: Colors.white,
                ),
              ),
              (errorMsg)
                  ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10.0),
                      child: Text(
                        'Invalid credentials. Check e-mail & password.',
                        style: TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                  : SizedBox(),
              SizedBox(height: 20),
              TxtField(
                controller: emailController,
                hintText: 'Enter your e-mail',
                labelText: 'E-mail',
              ),
              SizedBox(height: 20),
              TxtField(
                controller: passwordController,
                hintText: 'Enter your password',
                labelText: 'Password',
                obscureText: true,
              ),

              InkWell(
                onTap: () async {
                  try {
                    var loginSuccess = await AuthHandler()
                        .signUpWithEmailAndPassword(
                          email: emailController.text,
                          password: passwordController.text,
                        );
                    if (loginSuccess.contains(
                      'firebase_auth/email-already-in-use',
                    )) {
                      print('Account already exists, trying to sign in...');

                      loginSuccess = await AuthHandler()
                          .signinwithEmailAndPassword(
                            email: emailController.text,
                            password: passwordController.text,
                          );
                    }

                    if (loginSuccess != 'success') {
                      errorMsg = true;
                      setState(() {});
                    }
                    print('Look here: $loginSuccess');
                  } catch (e) {
                    print('Error during sign in: $e');
                  }
                },
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                  margin: EdgeInsets.symmetric(vertical: 20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: Colors.deepPurple,
                  ),
                  child: Center(
                    child: Text(
                      'Let\'s Go!',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 4,
                        fontSize: 20,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
