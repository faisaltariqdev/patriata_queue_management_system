import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class GraphController extends GetxController {
  RxInt totalTokens = 0.obs;
  RxInt checkedPatients = 0.obs;
  RxInt uncheckedPatients = 0.obs;
  RxList<double> targetLinePoints = <double>[].obs;
  RxList<double> progressLinePoints = <double>[].obs;
  RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchTokenCounts();
  }

  void fetchTokenCounts() {
    isLoading.value = true;

    try {
      FirebaseFirestore.instance.collection('tokens').snapshots().listen((regularTokensSnapshot) {
        FirebaseFirestore.instance.collection('reserved_tokens').snapshots().listen((reservedTokensSnapshot) {
          totalTokens.value = regularTokensSnapshot.docs.length + reservedTokensSnapshot.docs.length;

          var checkedRegularTokens = regularTokensSnapshot.docs.where((doc) => doc['isChecked'] == true);
          var checkedReservedTokens = reservedTokensSnapshot.docs.where((doc) => doc['isChecked'] == true);
          checkedPatients.value = checkedRegularTokens.length + checkedReservedTokens.length;

          uncheckedPatients.value = totalTokens.value - checkedPatients.value;

          generateGraphData();

          isLoading.value = false;
        });
      });
    } catch (e) {
      Get.snackbar("Error", "Failed to fetch token counts.");
      isLoading.value = false;
    }
  }

  double get averageTimePerPatient {
    return totalTokens.value > 0 ? 720 / totalTokens.value : 0.0;
  }

  // Calculate estimated time to complete all tokens (in hours)
  double get estimatedCompletionTime {
    return uncheckedPatients.value > 0
        ? (uncheckedPatients.value * averageTimePerPatient) / 60
        : 0.0;
  }

  void generateGraphData() {
    targetLinePoints.value = List.generate(12, (index) {
      return (totalTokens.value / 12) * index;
    });

    double hoursElapsed = DateTime.now().hour % 12;
    double progressValue = checkedPatients.toDouble();
    progressLinePoints.value = [0, progressValue];
  }
}
