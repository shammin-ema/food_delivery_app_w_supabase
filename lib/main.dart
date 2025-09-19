import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:food_delivery_app/pages/auth/login_screen.dart';
import 'package:food_delivery_app/pages/screen/app_main_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
void main() async{
    
    WidgetsFlutterBinding.ensureInitialized();
    await Supabase.initialize(url:"https://sxefkpzmebiepoubuhpb.supabase.co" ,
               anonKey: "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InN4ZWZrcHptZWJpZXBvdWJ1aHBiIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTcyMzg5MTMsImV4cCI6MjA3MjgxNDkxM30.Ty6rXa46ImrtPDe5NK7jEYztt5MHUlqAeeEyP6_qYkU");

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
  
  //initialize the  riverpod_flutter
    return ProviderScope(
      child: MaterialApp(
        
       debugShowCheckedModeBanner: false,
       home: AuthCheck(),
      
      
      ),
    );
  }
}


class AuthCheck  extends StatelessWidget {
  final supabase = Supabase.instance.client;
   AuthCheck ({super.key});

  @override
  Widget build(BuildContext context) {

    return StreamBuilder(
      stream: supabase.auth.onAuthStateChange,
      builder: (context, snapshot)
      {
        final session = supabase.auth.currentSession;
        if(session!=null)
        {
          return AppMainScreen(); // if logged in, go to home
        }
        else
        {
                   return LoginScreen();  //otherwise show login screen
        }

      },
    );
  }
}
