
import 'package:flutter/material.dart';
import 'package:food_delivery_app/pages/auth/signup_screen.dart';
import 'package:food_delivery_app/pages/screen/onbording_screen.dart';
import 'package:food_delivery_app/service/auth_service.dart';
import 'package:food_delivery_app/service/snack_bar.dart';
import 'package:food_delivery_app/widgets/my_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  final AuthService _authService = AuthService();

  bool isLoadin = false;
  bool isPasswordHidden = true;

  void _login() async {
    String email = emailController.text.trim();
    String password = passwordController.text.trim();

    if (!mounted) return;

    setState(() {
      isLoadin = true;
    });

    final result = await _authService.login(email, password);
  
  if(result == null)
  {
     // success case
    setState(() {
      isLoadin = false;
    });
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => OnbordingScreen()),
      );
  } else {
       setState(() {
      isLoadin = false;
    });
      showSnackBar(context, "Signup Failed: $result", color:Colors.red);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(15),
          child: Column(
            children: [
              Image.asset(
                "assets/log_in.png",
                width: double.maxFinite,
                height: 500,
                fit: BoxFit.cover,
              ),

              SizedBox(height: 20),

              // Email field
              TextField(
                controller: emailController,
                decoration: InputDecoration(
                  labelText: "Email",
                  border: OutlineInputBorder(),
                ),
              ),

              SizedBox(height: 20),

              // Password field
              TextField(
                controller: passwordController,
                decoration: InputDecoration(
                  labelText: "Password",
                  border: OutlineInputBorder(),
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        isPasswordHidden = !isPasswordHidden;
                      });
                    },
                    icon: Icon(isPasswordHidden
                        ? Icons.visibility_off
                        : Icons.visibility),
                  ),
                ),
                obscureText: isPasswordHidden,
              ),

              SizedBox(height: 20),

              // Login button
              isLoadin
                  ? Center(child: CircularProgressIndicator())
                  : SizedBox(
                      width: double.maxFinite,
                      child: MyButton(onTap: _login, buttontext: "Login"),
                    ),

              SizedBox(height: 20),

              // Signup link
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    "Don't have an account? ",
                    style: TextStyle(fontSize: 18),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                            builder: (_) => SignupScreen()),
                      );
                    },
                    child: Text(
                      "SignUp here!!",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.blueGrey,
                        letterSpacing: -1,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

