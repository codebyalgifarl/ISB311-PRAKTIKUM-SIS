import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:tugas_week8/pages/add_todo.dart';
import 'package:tugas_week8/pages/data_todo.dart';
import 'package:tugas_week8/pages/home_page.dart';
import 'package:tugas_week8/pages/login_page.dart';
import 'package:tugas_week8/pages/register_page.dart';
import 'package:tugas_week8/pages/update_todo.dart';
import 'package:tugas_week8/pages/welcome_page.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        appBarTheme: const AppBarTheme(
          foregroundColor: Colors.white, // judul & ikon AppBar jadi putih
        ),
      ),
      initialRoute: 'welcome_screen',
      routes: {
        'welcome_screen': (context) => const WelcomeScreen(),
        'register_screen': (context) => const RegistrationScreen(),
        'login_screen': (context) => const LoginScreen(),
        'home_screen': (context) => const HomeScreen(),
        'data_todo': (context) => const DataMhs(),
        'add_todo': (context) => const AddTodo(),
        'update_todo': (context) => const UpdateTodo(),
      },
    );
  }
}