import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:patriata/screens/login_screen.dart';
import 'home_screen.dart'; // Replace with your home screen file

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  double _opacity = 0.0;

  @override
  void initState() {
    super.initState();

    // Start the animation
    Future.delayed(Duration(milliseconds: 500), () {
      setState(() {
        _opacity = 1.0;
      });
    });

    // Navigate to the Home Screen after 5 seconds
    Future.delayed(Duration(seconds: 5), () {
      Get.off(LoginScreen()); // Use Get.off to remove SplashScreen from the stack
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: AnimatedOpacity(
          opacity: _opacity,
          duration: Duration(seconds: 2), // Fade in duration
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Image.asset('assets/images/astanalogo.png', width: 120, height: 120),
              SizedBox(height: 20,),
              Text("Astana Aliya Patriata Shreef UK",textAlign: TextAlign.center,style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500
              ),)
            ],
          ),
        ),
      ),
    );
  }
}
