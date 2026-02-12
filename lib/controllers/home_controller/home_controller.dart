import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HomeController extends GetxController {
  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController attendeesController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController cityController = TextEditingController();

  final FocusNode fullNameFocusNode = FocusNode();
  final FocusNode attendeesFocusNode = FocusNode();
  final FocusNode phoneFocusNode = FocusNode();
  final FocusNode cityFocusNode = FocusNode();

  // Firestore instance
  CollectionReference collRef = FirebaseFirestore.instance.collection('tokens');

  // Firestore instance for counter
  DocumentReference counterRef = FirebaseFirestore.instance.collection('metadata').doc('counters');

  // Add a loading state
  RxBool isLoading = false.obs;

  //Method to generate a unique token number using a transaction
  // Future<String> generateUniqueToken() async {
  //   return FirebaseFirestore.instance.runTransaction((transaction) async {
  //     // Get the current counter value
  //     DocumentSnapshot snapshot = await transaction.get(counterRef);
  //
  //     if (!snapshot.exists) {
  //       // If the document doesn't exist, create it and set the first token number
  //       transaction.set(counterRef, {'lastToken': 1});
  //       return 'Token0001';
  //     }
  //
  //     // Get the last token number and increment it
  //     int lastToken = snapshot['lastToken'];
  //     int newToken = lastToken + 1;
  //
  //
  //
  //
  //
  //     // Update the counter in Firestore
  //     transaction.update(counterRef, {'lastToken': newToken});
  //
  //
  //
  //     // Return the new token string
  //     return 'Token${newToken.toString().padLeft(4, '0')}';
  //   });
  // }


  Future<String> generateUniqueToken() async {
    return FirebaseFirestore.instance.runTransaction((transaction) async {
      DocumentSnapshot snapshot = await transaction.get(counterRef);

      if (!snapshot.exists) {
        transaction.set(counterRef, {'lastToken': 1});
        return 'Token0001';
      }

      // Ensure `lastToken` is treated as an integer
      int lastToken = snapshot['lastToken'] is int ? snapshot['lastToken'] : int.tryParse(snapshot['lastToken'].toString()) ?? 1;
      int newToken = lastToken + 1;

      // Fetch reserved tokens
      QuerySnapshot reservedSnapshot = await FirebaseFirestore.instance.collection('reserved_tokens').get();
      List<int> reservedTokens = reservedSnapshot.docs
          .map((doc) => int.tryParse(doc['tokenNumber'].replaceAll(RegExp(r'[^0-9]'), '')) ?? 0)
          .toList();

      // Skip reserved tokens
      while (reservedTokens.contains(newToken)) {
        newToken += 1; // Skip to the next available token
      }

      transaction.update(counterRef, {'lastToken': newToken});
      return 'Token${newToken.toString().padLeft(4, '0')}';
    });
  }






  // Method to handle the submit button click
  void onSubmit() async {
    String fullName = fullNameController.text;
    String attendees = attendeesController.text;
    String phone = phoneController.text;
    String city = cityController.text;

    // Basic validation
    if (fullName.isEmpty || attendees.isEmpty || phone.isEmpty || city.isEmpty) {
      Get.snackbar("Error", "Please fill all the fields.");
    } else {
      try {
        // Show loading indicator
        isLoading.value = true;
        // Simulate a 3-second delay
        await Future.delayed(Duration(seconds: 1));
        // Generate a unique token number
        String uniqueTokenId = await generateUniqueToken();

        // Add a new document to the 'tokens' collection in Firestore
        await collRef.add({
          'fullName': fullName,
          'attendees': int.tryParse(attendees) ?? 0, // Store as integer if possible
          'phone': phone,
          'city': city,
          'time': FieldValue.serverTimestamp(), // Add timestamp
          'isChecked' : false,
          'tokenNumber': uniqueTokenId, // Add unique token ID
        });

        Get.snackbar("Success", "${uniqueTokenId} generated successfully!",duration: Duration(seconds: 3));

        // Clear fields after submission
        fullNameController.clear();
        attendeesController.clear();
        phoneController.clear();
        cityController.clear();
      } catch (e) {
        print("Failed to save data: $e"); // Log the exact error message
        Get.snackbar("Error", "Failed to save data. Please check your internet connection and try again.");
      } finally {
        // Hide loading indicator
        isLoading.value = false;
      }
    }
  }

  // Dispose controllers and focus nodes when no longer needed
  @override
  void onClose() {
    fullNameFocusNode.unfocus();
    attendeesFocusNode.unfocus();
    phoneFocusNode.unfocus();
    cityFocusNode.unfocus();

    fullNameController.dispose();
    attendeesController.dispose();
    phoneController.dispose();
    cityController.dispose();
    fullNameFocusNode.dispose();
    attendeesFocusNode.dispose();
    phoneFocusNode.dispose();
    cityFocusNode.dispose();
    super.onClose();
  }
}
