import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_new_proj/provider/auth_provider.dart';
import 'package:flutter_new_proj/screens/teachar/teachar_dashboard.dart';
import 'package:provider/provider.dart';

// 1. Import the generated Firebase Options (If you have this file)
// If this line gives an error, delete it and remove "options: ..." below.
import 'firebase_options.dart';

// 2. Import our Providers

// 3. Import our Screens
import 'screens/auth/login_screen.dart';
import 'screens/student/student_dashboard.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  // If "DefaultFirebaseOptions" gives an error, remove the "options:..." part
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // The "Brain" that handles Login & Roles
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'LMS Flutter App',
        theme: ThemeData(primarySwatch: Colors.indigo, useMaterial3: true),
        // The Wrapper decides which screen to show
        home: const AuthWrapper(),
      ),
    );
  }
}

// ------------------------------------------------------------------
// The Gatekeeper: Decides where to send the user
// ------------------------------------------------------------------
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    // 1. Loading State
    if (authProvider.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // 2. Not Logged In -> Go to Login
    if (authProvider.user == null) {
      return const LoginScreen();
    }

    // 3. Logged In -> Check Role
    if (authProvider.role == 'teacher') {
      return const TeacherDashboard();
    } else if (authProvider.role == 'student') {
      return const StudentDashboard();
    } else {
      // 4. Fallback (Logged in but no role found)
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text("Error: User role not found."),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => authProvider.logout(),
                child: const Text("Logout & Try Again"),
              ),
            ],
          ),
        ),
      );
    }
  }
}
