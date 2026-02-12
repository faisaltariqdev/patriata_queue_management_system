import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../screens/home_screen.dart';
import '../../screens/login_screen.dart';
import '../../screens/admin_screeen.dart'; // Import Admin Screen
import '../../screens/check_patient_screen.dart'; // Import Check Patient Screen

class LoginController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  // Add a loading state
  RxBool isLoading = false.obs;

  // Function to handle login
  void login() async {
    String email = emailController.text;
    String password = passwordController.text;

    // Basic validation
    if (email.isEmpty || password.isEmpty) {
      Get.snackbar("Error", "Please enter both email and password.");
    } else {
      try {
        // Set loading to true
        isLoading.value = true;

        // Perform login action with Firebase Authentication
        UserCredential userCredential = await _auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );

        // Navigate based on the user's email
        if (email == "admin@patriatashareef.com") {
          Get.offAll(AdminScreen()); // Navigate to Admin Screen
        } else if (email == "checkpatient@patriatashareef.com") {
          Get.offAll(CheckPatientScreen()); // Navigate to Check Patient Screen
        } else {
          Get.offAll(HomeScreen()); // Navigate to Home Screen for other users
        }
      } catch (e) {
        Get.snackbar("Wrong Credential", e.toString());
      } finally {
        // Set loading to false after the operation is complete
        isLoading.value = false;
      }
    }
  }

  // Logout function
  void logout() async {
    await FirebaseAuth.instance.signOut();
    Get.offAll(LoginScreen()); // Navigate back to the login screen after logout
    emailController.clear();
    passwordController.clear();
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
