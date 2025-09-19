import 'package:flutter/material.dart';
import 'package:food_delivery_app/pages/auth/login_screen.dart';
import 'package:food_delivery_app/service/auth_service.dart';
import 'package:food_delivery_app/service/snack_bar.dart';
import 'package:food_delivery_app/widgets/my_button.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  final AuthService _authService=AuthService();

  bool isLoadin = false;
    bool isPasswordHidden = true;

  void _signUp()async{
    String email = emailController.text.trim();
    String password = passwordController.text.trim();
   
 
    //validate email formate
        if(!email.contains(".com"))
    {
      showSnackBar(context, "Invalid email, It must contain .com",color:Colors.red);
      return; // HERE!! LOOK
    }

    setState(() {
      isLoadin = true;
    });

     final result = await _authService.signup(email, password);

    if(result == null)
    {
      //success case
         setState(() {
      isLoadin = false;
    });

      showSnackBar(context, "Signup Successful!! Now, Turn to Login.", color:Colors.green);
     Navigator.pushReplacement(
           context,
          MaterialPageRoute(builder: (_)=>LoginScreen()),
        );

    }
    else
    {
         setState(() {
      isLoadin = false;
    });

      showSnackBar(context, "Signup Failed: $result" ,color:Colors.red);
    }

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(  // <-- body: SingleChildScrollView
        child: Padding(
          padding: EdgeInsets.all(15),
          child: Column(
            children: [
              Image.asset(
                "assets/sign_in.jpg",
                width: double.maxFinite,
                height: 500,
                fit: BoxFit.cover,
              ),

              //input fill for email
              TextField(
                controller: emailController,
                decoration: InputDecoration(
                  labelText: "Email",
                  border: OutlineInputBorder(),
                ),
              ),

              SizedBox(height: 20),

              //Password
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
                    icon: Icon( isPasswordHidden ? Icons.visibility_off:Icons.visibility
                    ),
                  ),
                ),
              obscureText: isPasswordHidden,
              ),
            
              SizedBox(height: 20),
                
            isLoadin 
            ? Center(child: CircularProgressIndicator())
            :SizedBox(
                width: double.maxFinite,
                child: MyButton(onTap:_signUp, buttontext: "Signup"),
                ),
              SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                   Text("Already Have an Account? ",
                   style: TextStyle(fontSize: 18),
                   ),

                  GestureDetector(
                  onTap:() {
                     Navigator.pushReplacement(
                      context,
                       MaterialPageRoute(builder: (_)=>LoginScreen()),
                     );
                  },
                  child: 
    
                Text("Login here!!",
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

