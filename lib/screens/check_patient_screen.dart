import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:patriata/controllers/admin_controller/admin_controller.dart';
import 'package:rxdart/rxdart.dart' as rxdart;
import 'package:intl/intl.dart';

import '../controllers/check_patient_controller/check_patient_conntroller.dart';
import '../controllers/login_controller/login_controller.dart';

class CheckPatientScreen extends StatefulWidget {
  @override
  _CheckPatientScreenState createState() => _CheckPatientScreenState();
}

class _CheckPatientScreenState extends State<CheckPatientScreen> {
  final CheckPatientController checkPatientController = Get.put(CheckPatientController());
  TextEditingController searchController = TextEditingController();
  List<DocumentSnapshot> allTokens = [];
  List<DocumentSnapshot> filteredTokens = [];
  String searchQuery = ''; // Add this line

  @override
  void initState() {
    super.initState();
    checkPatientController.listenToTokenChanges();
  }

  // Method to filter tokens based on search query
  void filterTokens(String query) {
    setState(() {
      searchQuery = query;
      // The filtering will be applied in the build method
    });
  }

  // Helper method to filter tokens
  List<DocumentSnapshot> _filterTokensList(List<DocumentSnapshot> tokens, String query) {
    if (query.isEmpty) {
      return tokens;
    } else {
      final lowerCaseQuery = query.toLowerCase();
      return tokens.where((token) {
        final String fullName = token['fullName']?.toLowerCase() ?? '';
        final String phone = token['phone']?.toLowerCase() ?? '';
        final String tokenNumber = token['tokenNumber']?.toLowerCase() ?? '';
        return fullName.contains(lowerCaseQuery) ||
            phone.contains(lowerCaseQuery) ||
            tokenNumber.contains(lowerCaseQuery);
      }).toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Check Patients",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 22,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.logout, color: Colors.white),
            onPressed: () {
              Get.find<LoginController>().logout(); // Call logout function
            },
          ),
        ],
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            color: Colors.green
          ),
        ),
      ),
      body: Column(
        children: [
          // Search TextField
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: searchController,
              onChanged: (query) {
                filterTokens(query);
              },
              decoration: InputDecoration(
                hintText: "Search by Name, Phone, or Token Number",
                prefixIcon: Icon(Icons.search, color: Colors.green),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.green, width: 2.0),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          // Checked patient count and total tokens count display
          Obx(() {
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_circle, color: Colors.green, size: 24),
                      SizedBox(width: 8),
                      Text(
                        "Checked Patients: ${checkPatientController.checkedCount.value}",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.confirmation_number, color: Colors.green, size: 24),
                      SizedBox(width: 8),
                      Obx(() =>
                          Text(
                            "Total Tokens Generated: ${Get.find<AdminController>().totalTokens}",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: Colors.black,
                            ),
                          ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                setState(() {});
              },
              child: StreamBuilder<List<DocumentSnapshot>>(
                stream: _getCombinedTokenStream(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return Center(child: Text("Error fetching tokens"));
                  }

                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return Center(child: Text("No patients to display"));
                  }

                  allTokens = snapshot.data!;
                  // Apply filtering here
                  filteredTokens = _filterTokensList(allTokens, searchQuery);

                  return ListView.builder(
                    padding: EdgeInsets.all(10.0),
                    itemCount: filteredTokens.length,
                    itemBuilder: (context, index) {
                      final token = filteredTokens[index];
                      return _buildPatientCard(token);
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Stream to combine real-time data from 'tokens' and 'reserved_tokens'
  Stream<List<DocumentSnapshot>> _getCombinedTokenStream() {
    Stream<QuerySnapshot> tokensStream =
    FirebaseFirestore.instance.collection('tokens').snapshots();
    Stream<QuerySnapshot> reservedTokensStream =
    FirebaseFirestore.instance.collection('reserved_tokens').snapshots();

    return rxdart.CombineLatestStream.combine2(
      tokensStream,
      reservedTokensStream,
          (QuerySnapshot tokensSnapshot, QuerySnapshot reservedTokensSnapshot) {
        List<DocumentSnapshot> allDocs = [];
        allDocs.addAll(tokensSnapshot.docs);
        allDocs.addAll(reservedTokensSnapshot.docs);

        allDocs.sort((a, b) {
          int tokenNumberA =
              int.tryParse(a['tokenNumber'].toString().replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
          int tokenNumberB =
              int.tryParse(b['tokenNumber'].toString().replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
          return tokenNumberA.compareTo(tokenNumberB);
        });

        return allDocs;
      },
    );
  }

  // Method to build a detailed card for each patient token
  Widget _buildPatientCard(DocumentSnapshot token) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 8),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Full Name and Token Number in a Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.person, color: Colors.green, size: 20),
                  SizedBox(width: 8),
                  Text(
                    "${token['fullName'] ?? 'N/A'}",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Icon(Icons.confirmation_number, color: Colors.green, size: 20),
                  SizedBox(width: 8),
                  Text(
                    "${token['tokenNumber'] ?? 'N/A'}",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 8),
          _buildInfoRow(Icons.people, "Attendees: ${token['attendees'] ?? 'N/A'}"),
          SizedBox(height: 5),
          _buildInfoRow(Icons.phone, "Phone: ${token['phone'] ?? 'N/A'}"),
          SizedBox(height: 5),
          _buildInfoRow(Icons.location_city, "City: ${token['city'] ?? 'N/A'}"),
          SizedBox(height: 5),
          _buildInfoRow(Icons.access_time, "Time: ${token['time'] != null ? DateFormat('hh:mm a').format(token['time'].toDate()) : 'N/A'}"),
          SizedBox(height: 10),
          //Check Button
          Visibility(
            visible: Get.find<AdminController>().isAdmin == false,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                token['isChecked'] == true
                    ? Icon(Icons.check_circle, color: Colors.green, size: 24)
                    : ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),
                  onPressed: () {
                    checkPatientController.checkPatient(token.reference);
                  },
                  child: Text(
                    "Check",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
          Visibility(
            visible: Get.find<AdminController>().isAdmin,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                token['isChecked'] == true
                    ? ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                  ),
                  onPressed: () {
                    checkPatientController.uncheckPatient(token.reference);
                    setState(() {});
                  },
                  child: Text("Uncheck", style: TextStyle(color: Colors.white)),
                )
                    : ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),
                  onPressed: () {
                    checkPatientController.checkPatient(token.reference);
                    setState(() {});
                  },
                  child: Text("Check", style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ),

        ],
      ),
    );
  }

  // Helper method to build information rows
  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: Colors.green, size: 20),
        SizedBox(width: 8),
        Text(
          text,
          style: TextStyle(color: Colors.black, fontSize: 14),
        ),
      ],
    );
  }
}
