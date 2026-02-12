import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:patriata/screens/admin_screeen.dart';
import 'package:patriata/screens/check_patient_screen.dart';
import 'package:patriata/screens/home_screen.dart';
import 'package:patriata/screens/splash_screen.dart';
import 'package:patriata/screens/view_token_web.dart';
import 'package:patriata/values/size_config.dart';
import 'data/data_binding.dart';
//
// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   await Firebase.initializeApp(); // Initialize Firebase
//
//   runApp(MyApp());
// }
//
// class MyApp extends StatefulWidget {
//   @override
//   State<MyApp> createState() => _MyAppState();
// }
//
// class _MyAppState extends State<MyApp> {
//   User? user;
//   Widget initialScreen = SplashScreen();
//
//   @override
//   void initState() {
//     super.initState();
//     user = FirebaseAuth.instance.currentUser;
//     _setInitialScreen();
//   }
//
//   void _setInitialScreen() {
//     if (user != null) {
//       String email = user!.email ?? '';
//
//       if (email == 'admin@patriatashareef.com') {
//         initialScreen = AdminScreen();
//       } else if (email == 'checkpatient@patriatashareef.com') {
//         initialScreen = CheckPatientScreen();
//       } else {
//         initialScreen = HomeScreen();
//       }
//     } else {
//       initialScreen = SplashScreen();
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     SizeConfig().init(context);
//     return GetMaterialApp(
//       debugShowCheckedModeBanner: false,
//       initialBinding: DataBinding(),
//       home: initialScreen,
//     );
//   }
// }


// Add your FirebaseOptions configuration here
const firebaseOptions = FirebaseOptions(
  apiKey: "AIzaSyADxgrbTC9lawvoglJHLZ8eC0xZ8XKFr_Y",
  authDomain: "patriatatokenukapp.firebaseapp.com",
  projectId: "patriatatokenukapp",
  storageBucket: "patriatatokenukapp.firebaseapp.com",
  messagingSenderId: "401061835058",
  appId: "1:401061835058:web:6553784ede5a2d59f3672b",
  measurementId: "G-5KV2Q8LW78",
);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Use Firebase.initializeApp with options for web
  await Firebase.initializeApp(
    options: kIsWeb ? firebaseOptions : null,
  );

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      initialBinding: DataBinding(),
      // Conditionally set the initial screen for web vs. mobile
      home: kIsWeb ? WebTokenDashboardScreen() : _buildMobileScreen(),
    );
  }

  // Mobile screen setup based on user role
  Widget _buildMobileScreen() {
    return FutureBuilder(
      future: FirebaseAuth.instance.authStateChanges().first,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return SplashScreen();
        } else if (snapshot.hasError) {
          return Scaffold(
            body: Center(child: Text('Error initializing Firebase')),
          );
        } else {
          User? user = FirebaseAuth.instance.currentUser;
          return _getInitialScreen(user);
        }
      },
    );
  }

  // Get the initial screen based on user role
  Widget _getInitialScreen(User? user) {
    if (user != null) {
      String email = user.email ?? '';

      if (email == 'admin@patriatashareef.com') {
        return AdminScreen();
      } else if (email == 'checkpatient@patriatashareef.com') {
        return CheckPatientScreen();
      } else {
        return HomeScreen();
      }
    } else {
      return SplashScreen();
    }
  }
}