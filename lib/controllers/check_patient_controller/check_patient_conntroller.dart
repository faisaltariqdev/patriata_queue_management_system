import 'dart:async';

import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:patriata/controllers/admin_controller/admin_controller.dart';

class CheckPatientController extends GetxController {
  RxList<DocumentSnapshot> tokens = <DocumentSnapshot>[].obs;
  RxInt checkedCount = 0.obs;
  RxBool isLoading = false.obs;

  late StreamSubscription<QuerySnapshot> _tokensSubscription;
  late StreamSubscription<QuerySnapshot> _reservedTokensSubscription;

  @override
  void onInit() {
    super.onInit();
    listenToTokenChanges();
    Get.find<AdminController>().isAdmin == false;
  }

  @override
  void onClose() {
    _tokensSubscription.cancel();
    _reservedTokensSubscription.cancel();
    super.onClose();
  }

  // Listen for real-time updates from both collections
  void listenToTokenChanges() {
    isLoading.value = true;

    // Initialize empty lists to store tokens
    List<DocumentSnapshot> tokensList = [];
    List<DocumentSnapshot> reservedTokensList = [];

    // Listen to changes in the 'tokens' collection
    _tokensSubscription = FirebaseFirestore.instance.collection('tokens').snapshots().listen((tokensSnapshot) {
      tokensList = tokensSnapshot.docs;
      _updateTokens(tokensList, reservedTokensList);
    });

    // Listen to changes in the 'reserved_tokens' collection
    _reservedTokensSubscription = FirebaseFirestore.instance.collection('reserved_tokens').snapshots().listen((reservedTokensSnapshot) {
      reservedTokensList = reservedTokensSnapshot.docs;
      _updateTokens(tokensList, reservedTokensList);
    });
  }

  // Update tokens list whenever there's a change in either collection
  void _updateTokens(List<DocumentSnapshot> tokensList, List<DocumentSnapshot> reservedTokensList) {
    List<DocumentSnapshot> allDocs = [];
    allDocs.addAll(tokensList);
    allDocs.addAll(reservedTokensList);

    // Sort the tokens by token number
    allDocs.sort((a, b) {
      int tokenNumberA = int.tryParse(a['tokenNumber'].toString().replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
      int tokenNumberB = int.tryParse(b['tokenNumber'].toString().replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
      return tokenNumberA.compareTo(tokenNumberB);
    });

    // Update the observable list
    tokens.value = allDocs;

    // Update the checked count
    checkedCount.value = tokens.where((token) => token['isChecked'] == true).length;

    isLoading.value = false;
  }

  // Mark a patient as checked
  Future<void> checkPatient(DocumentReference tokenRef) async {
    try {
      await tokenRef.update({'isChecked': true});
      // No need to manually refresh tokens; the listener will handle updates
      Get.snackbar("Success", "Patient checked successfully.");
    } catch (e) {
      Get.snackbar("Error", "Failed to update patient status.");
    }
  }


  // Mark a patient as unchecked
  Future<void> uncheckPatient(DocumentReference tokenRef) async {
    try {
      await tokenRef.update({'isChecked': false});
      Get.snackbar("Success", "Patient unchecked successfully.");
    } catch (e) {
      Get.snackbar("Error", "Failed to update patient status.");
    }
  }
}
