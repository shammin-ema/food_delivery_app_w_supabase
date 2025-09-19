 
 import 'package:flutter/material.dart';
import 'package:food_delivery_app/pages/auth/login_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
   final supabase = Supabase.instance.client;

   //sign up function 
   Future<String?> signup(String email, String password) async {
     try {
          final response = await supabase.auth.signUp(
            password: password,
            email: email,
          );
             if (response.user != null)
          {
               return null; // indicates success 
          }
      return "An unknown error occurred";
     }
     
     // for showing error message on user
     on AuthException catch(e)
     {
      return e.message;
     }
     catch(e){
      return "Error:$e";
     }
   }

   //login function


   Future<String?> login(String email, String password) async {

     try {
          final response = await supabase.auth.signInWithPassword(
            password: password,
            email: email,
          );
             if (response.user != null)
          {
               return null; // indicates success 
          }
      return "Invalid email or password!";
     }
     
     // for showing error message on user
     on AuthException catch(e)
     {
      return e.message;
     }
     catch(e){
      return "Error:$e";
     }
   }

// function to logout
Future<void>logout(BuildContext context)async{
  try{
    await supabase.auth.signOut();
    if(!context.mounted)return;
    Navigator.of(
      context,
      
      ).pushReplacement(MaterialPageRoute(builder: (_)=>LoginScreen()));
  } catch (e) {
      print("Logout error $e");
  }
}

 }
 