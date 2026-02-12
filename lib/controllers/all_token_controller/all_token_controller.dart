import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class TokenController extends GetxController {
  Future<String> getNextTokenId() async {
    DocumentReference counterRef = FirebaseFirestore.instance.collection('counters').doc('tokenCounter');

    return await FirebaseFirestore.instance.runTransaction((transaction) async {
      DocumentSnapshot counterSnapshot = await transaction.get(counterRef);

      int newCount = (counterSnapshot.data() != null ? counterSnapshot['tokenCount'] : 0) + 1;

      transaction.set(counterRef, {'tokenCount': newCount});

      return 'Token${newCount.toString().padLeft(4, '0')}';
    });
  }

  Future<void> addToken(Map<String, dynamic> tokenData) async {
    String tokenId = await getNextTokenId();
    await FirebaseFirestore.instance.collection('tokens').doc(tokenId).set(tokenData);
  }
}