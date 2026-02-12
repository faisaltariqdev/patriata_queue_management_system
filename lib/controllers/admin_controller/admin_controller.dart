import 'dart:io';

import 'package:excel/excel.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class AdminController extends GetxController {
  RxInt totalTokens = 0.obs; // Reactive variable to hold total tokens
  RxInt checkedPatients = 0.obs; // Reactive variable to hold checked patients count
  RxBool isLoading = false.obs; // Reactive variable to show loading state
  RxList<int> reservedTokens = <int>[].obs; // List to store reserved token numbers
  // RxBool isAdmin = false.obs;
  bool isAdmin = false;

  @override
  void onInit() {
    super.onInit();
    listenTotalTokens(); // Listen to total tokens in real-time
    listenCheckedPatients(); // Listen to checked patients count in real-time
  }

  // Listen to changes in the 'tokens' and 'reserved_tokens' collections to get total tokens in real-time
  void listenTotalTokens() {
    isLoading.value = true;

    try {
      FirebaseFirestore.instance.collection('tokens').snapshots().listen((regularTokensSnapshot) {
        FirebaseFirestore.instance.collection('reserved_tokens').snapshots().listen((reservedTokensSnapshot) {
          totalTokens.value = regularTokensSnapshot.docs.length + reservedTokensSnapshot.docs.length;
          isLoading.value = false;
        });
      });
    } catch (e) {
      Get.snackbar("Error", "Failed to fetch total tokens.");
      isLoading.value = false;
    }
  }

  // Listen to changes in the 'tokens' and 'reserved_tokens' collections to get checked patients count in real-time
  void listenCheckedPatients() {
    isLoading.value = true;

    try {
      FirebaseFirestore.instance
          .collection('tokens')
          .where('isChecked', isEqualTo: true)
          .snapshots()
          .listen((checkedRegularTokensSnapshot) {
        FirebaseFirestore.instance
            .collection('reserved_tokens')
            .where('isChecked', isEqualTo: true)
            .snapshots()
            .listen((checkedReservedTokensSnapshot) {
          checkedPatients.value =
              checkedRegularTokensSnapshot.docs.length + checkedReservedTokensSnapshot.docs.length;
          isLoading.value = false;
        });
      });
    } catch (e) {
      Get.snackbar("Error", "Failed to fetch checked patients count.");
      isLoading.value = false;
    }
  }

  // Method to reset the counter and delete all tokens
  Future<void> resetTokens() async {
    isLoading.value = true;

    try {
      // Delete all documents in the 'tokens' collection using a WriteBatch
      WriteBatch batch = FirebaseFirestore.instance.batch();

      QuerySnapshot regularTokensSnapshot = await FirebaseFirestore.instance.collection('tokens').get();
      for (QueryDocumentSnapshot doc in regularTokensSnapshot.docs) {
        batch.delete(doc.reference);
      }

      // Delete all documents in the 'reserved_tokens' collection
      QuerySnapshot reservedTokensSnapshot = await FirebaseFirestore.instance.collection('reserved_tokens').get();
      for (QueryDocumentSnapshot doc in reservedTokensSnapshot.docs) {
        batch.delete(doc.reference);
      }

      // Commit the batch delete operation
      await batch.commit();

      // Reset the counter in the metadata
      await FirebaseFirestore.instance.collection('metadata').doc('counters').set({'lastToken': 0});

      // Update UI
      totalTokens.value = 0;
      checkedPatients.value = 0;
      Get.snackbar("Success", "All tokens have been reset.");
    } catch (e) {
      Get.snackbar("Error", "Failed to reset tokens. Please try again.");
    } finally {
      isLoading.value = false;
    }
  }

  // Method to reserve a token with details
  // Future<void> reserveToken(int tokenNumber, String fullName, String attendees, String phone, String city) async {
  //   isLoading.value = true;
  //   try {
  //     // Format the tokenNumber as "Token0001", "Token0002", etc.
  //     String formattedTokenNumber = 'Token${tokenNumber.toString().padLeft(4, '0')}';
  //
  //     // Add the reserved token details to Firestore
  //     await FirebaseFirestore.instance.collection('reserved_tokens').add({
  //       'tokenNumber': formattedTokenNumber, // Save the formatted token number
  //       'fullName': fullName,
  //       'attendees': int.tryParse(attendees) ?? 0, // Parse attendees as an integer
  //       'phone': phone,
  //       'city': city,
  //       'isChecked': false,
  //       'time': FieldValue.serverTimestamp(),
  //     });
  //
  //     reservedTokens.add(tokenNumber); // Update local list with the original number
  //     Get.snackbar("Success", "Token number $formattedTokenNumber reserved successfully.");
  //   } catch (e) {
  //     Get.snackbar("Error", "Failed to reserve token.");
  //   } finally {
  //     isLoading.value = false;
  //   }
  // }
  Future<void> reserveToken(int tokenNumber, String fullName, String attendees, String phone, String city) async {
    isLoading.value = true;
    try {
      // Format the tokenNumber as "Token0001", "Token0002", etc.
      String formattedTokenNumber = 'Token${tokenNumber.toString().padLeft(4, '0')}';

      // Step 1: Check if the token number already exists in `tokens` collection
      var tokenQuery = FirebaseFirestore.instance
          .collection('tokens')
          .where('tokenNumber', isEqualTo: formattedTokenNumber)
          .get();

      // Step 2: Check if the token number already exists in `reserved_tokens` collection
      var reservedTokenQuery = FirebaseFirestore.instance
          .collection('reserved_tokens')
          .where('tokenNumber', isEqualTo: formattedTokenNumber)
          .get();

      // Wait for both queries to complete
      var results = await Future.wait([tokenQuery, reservedTokenQuery]);

      // Check if either collection contains the token number
      if (results[0].docs.isNotEmpty || results[1].docs.isNotEmpty) {
        Get.snackbar("Duplicate Token", "Token number $formattedTokenNumber is already generate. Please choose another token.");
        return;
      }

      // Step 3: Add the reserved token details to Firestore since it's not a duplicate
      await FirebaseFirestore.instance.collection('reserved_tokens').add({
        'tokenNumber': formattedTokenNumber, // Save the formatted token number
        'fullName': fullName,
        'attendees': int.tryParse(attendees) ?? 0, // Parse attendees as an integer
        'phone': phone,
        'city': city,
        'isChecked': false,
        'time': FieldValue.serverTimestamp(),
      });

      reservedTokens.add(tokenNumber); // Update local list with the original number
      Get.snackbar("Success", "Token number $formattedTokenNumber reserved successfully.");
    } catch (e) {
      Get.snackbar("Error", "Failed to reserve token.");
    } finally {
      isLoading.value = false;
    }
  }



  // Fetch reserved tokens
  void fetchReservedTokens() async {
    try {
      QuerySnapshot snapshot = await FirebaseFirestore.instance.collection('reserved_tokens').get();
      reservedTokens.value = snapshot.docs.map((doc) => int.tryParse(doc['tokenNumber'].replaceAll(RegExp(r'[^0-9]'), '')) ?? 0).toList();
    } catch (e) {
      Get.snackbar("Error", "Failed to fetch reserved tokens.");
    }
  }

  RxBool isLoadingd = false.obs;

  Future<void> downloadExcelFile() async {
    try {
      // Step 1: Request storage permission
      if (Platform.isAndroid) {
        var status = await Permission.storage.request();
        if (!status.isGranted) {
          Get.snackbar("Permission Denied", "Storage permission is required to save the file.");
          return;
        }
      }

      // Step 2: Fetch data from both `tokens` and `reserved_tokens` collections
      QuerySnapshot tokensSnapshot = await FirebaseFirestore.instance.collection('tokens').get();
      QuerySnapshot reservedTokensSnapshot = await FirebaseFirestore.instance.collection('reserved_tokens').get();

      // Combine data from both collections
      List<Map<String, dynamic>> allTokens = [
        ...tokensSnapshot.docs.map((doc) => doc.data() as Map<String, dynamic>),
        ...reservedTokensSnapshot.docs.map((doc) => doc.data() as Map<String, dynamic>)
      ];

      // Step 3: Sort tokens by token number
      allTokens.sort((a, b) {
        int tokenNumberA = int.tryParse(a['tokenNumber'].toString().replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
        int tokenNumberB = int.tryParse(b['tokenNumber'].toString().replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
        return tokenNumberA.compareTo(tokenNumberB);
      });

      // Step 4: Create Excel file
      var excel = Excel.createExcel();
      var sheet = excel['Tokens'];

      // Add headers
      sheet.appendRow(['Token Number', 'Full Name', 'Attendees', 'Phone', 'City', 'Date', 'Time']);

      // Add data rows
      for (var token in allTokens) {
        var tokenNumber = token['tokenNumber'] ?? '';
        var fullName = token['fullName'] ?? '';
        var attendees = token['attendees'] ?? '';
        var phone = token['phone'] ?? '';
        var city = token['city'] ?? '';
        var date = token['time'] != null ? DateFormat('dd MMM yyyy').format(token['time'].toDate()) : 'N/A';
        var time = token['time'] != null ? DateFormat('hh:mm a').format(token['time'].toDate()) : 'N/A';

        sheet.appendRow([tokenNumber, fullName, attendees, phone, city, date, time]);
      }

      // Step 5: Save the file to the Downloads folder
      Directory? downloadsDirectory;
      if (Platform.isAndroid) {
        downloadsDirectory = Directory('/storage/emulated/0/Download'); // Path for Downloads folder on Android
      } else {
        downloadsDirectory = await getApplicationDocumentsDirectory(); // For iOS or emulator
      }

      String filePath = '${downloadsDirectory.path}/All_Tokens.xlsx';
      File file = File(filePath);
      file.createSync(recursive: true);
      file.writeAsBytesSync(excel.save()!);

      Get.snackbar("Success", "Excel file saved to $filePath");
    } catch (e) {
      Get.snackbar("Error", "Failed to download Excel file: ${e.toString()}");
    }
  }


// Future<void> downloadExcelFile() async {
  //   isLoading.value = true;
  //
  //   try {
  //     // Step 1: Request storage permission on Android
  //     if (Platform.isAndroid) {
  //       var status = await Permission.storage.request();
  //       if (!status.isGranted) {
  //         Get.snackbar("Permission Denied", "Storage permission is required to save the file.");
  //         isLoading.value = false;
  //         return;
  //       }
  //     }
  //
  //     // Step 2: Fetch data from Firebase
  //     QuerySnapshot snapshot = await FirebaseFirestore.instance.collection('tokens').get();
  //     List<Map<String, dynamic>> reservedTokenData = snapshot.docs.map((doc) => doc.data() as Map<String, dynamic>).toList();
  //
  //     // Step 3: Create Excel file and add data
  //     var excel = Excel.createExcel();
  //     var sheet = excel['Sheet1'];
  //     sheet.appendRow(['Token Number', 'Full Name', 'Attendees', 'Phone', 'City']); // Add headers
  //
  //     // Add data rows
  //     for (var item in reservedTokenData) {
  //       sheet.appendRow([
  //         item['tokenNumber'] ?? '',
  //         item['fullName'] ?? '',
  //         item['attendees'] ?? '',
  //         item['phone'] ?? '',
  //         item['city'] ?? '',
  //       ]);
  //     }
  //
  //     // Step 4: Get the Downloads directory and save the file
  //     Directory? downloadsDirectory;
  //     if (Platform.isAndroid) {
  //       downloadsDirectory = Directory('/storage/emulated/0/Download'); // Path for the Downloads folder on Android
  //     } else {
  //       downloadsDirectory = await getApplicationDocumentsDirectory(); // For iOS or testing in emulator
  //     }
  //
  //     String filePath = '${downloadsDirectory.path}/All_Patient_Tokens.xlsx';
  //     File file = File(filePath);
  //     file.createSync(recursive: true);
  //     file.writeAsBytesSync(excel.save()!);
  //
  //     // Show success message with file path
  //     Get.snackbar("Success", "Excel file saved to $filePath");
  //   } catch (e) {
  //     Get.snackbar("Error", "Failed to download Excel file: ${e.toString()}");
  //   } finally {
  //     isLoading.value = false;
  //   }
  // }

}
