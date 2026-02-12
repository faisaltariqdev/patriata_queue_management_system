//
// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:rxdart/rxdart.dart';  // Import rxdart for StreamZip
//
// class WebTokenDashboardScreen extends StatelessWidget {
//   // Stream to get real-time token data from both 'tokens' and 'reserved_tokens' collections in Firestore
//   Stream<List<QueryDocumentSnapshot>> fetchTokensStream() {
//     var tokensStream = FirebaseFirestore.instance.collection('tokens').snapshots();
//     var reservedTokensStream = FirebaseFirestore.instance.collection('reserved_tokens').snapshots();
//
//     // Combine both streams
//     return CombineLatestStream.list([tokensStream, reservedTokensStream]).map((snapshots) {
//       var tokens = snapshots[0].docs;
//       var reservedTokens = snapshots[1].docs;
//       return [...tokens, ...reservedTokens];
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(
//           "Astana Aliya Patriata Shareef UK",
//           style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
//         ),
//         backgroundColor: Colors.green,
//         centerTitle: true,
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           children: [
//             _buildHeader(),
//             SizedBox(height: 20),
//             Expanded(child: _buildTokenList()),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildHeader() {
//     return StreamBuilder<List<QueryDocumentSnapshot>>(
//       stream: fetchTokensStream(),
//       builder: (context, snapshot) {
//         if (!snapshot.hasData) return Center(child: CircularProgressIndicator());
//
//         var tokens = snapshot.data!;
//         var totalTokens = tokens.length;
//         var checkedTokens = tokens.where((token) => token['isChecked'] == true).length;
//         var uncheckedTokens = totalTokens - checkedTokens;
//
//         return Row(
//           mainAxisAlignment: MainAxisAlignment.spaceAround,
//           children: [
//             _buildStatCard("Total Tokens", totalTokens, Colors.blue),
//             _buildStatCard("Checked Tokens", checkedTokens, Colors.green),
//             _buildStatCard("Unchecked Tokens", uncheckedTokens, Colors.orange),
//           ],
//         );
//       },
//     );
//   }
//
//   Widget _buildStatCard(String title, int count, Color color) {
//     return Card(
//       color: color,
//       elevation: 4,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
//         child: Column(
//           children: [
//             Text(
//               title,
//               style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
//             ),
//             SizedBox(height: 8),
//             Text(
//               count.toString(),
//               style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildTokenList() {
//     return StreamBuilder<List<QueryDocumentSnapshot>>(
//       stream: fetchTokensStream(),
//       builder: (context, snapshot) {
//         if (!snapshot.hasData) return Center(child: CircularProgressIndicator());
//
//         var tokens = snapshot.data!;
//
//         // Filter out checked tokens and sort the unchecked ones by token number in ascending order
//         var uncheckedTokens = tokens
//             .where((token) => token['isChecked'] == false)
//             .toList()
//           ..sort((a, b) {
//             int tokenNumberA = int.tryParse(a['tokenNumber'].toString().replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
//             int tokenNumberB = int.tryParse(b['tokenNumber'].toString().replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
//             return tokenNumberA.compareTo(tokenNumberB);
//           });
//
//         return Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               "Upcoming Tokens",
//               style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Colors.green[700]),
//             ),
//             SizedBox(height: 10),
//             Expanded(
//               child: ListView.builder(
//                 itemCount: uncheckedTokens.length,
//                 itemBuilder: (context, index) {
//                   var token = uncheckedTokens[index];
//                   bool isReserved = token.reference.parent.id == 'reserved_tokens';
//                   return _buildTokenCard(token, isReserved);
//                 },
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }
//
//   Widget _buildTokenCard(DocumentSnapshot token, bool isReserved) {
//     return Card(
//       margin: EdgeInsets.symmetric(vertical: 8),
//       elevation: 3,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text(
//                   "${token['tokenNumber'] ?? 'N/A'}",
//                   style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
//                 ),
//                 _buildStatusBadge("Unchecked"),
//               ],
//             ),
//             // SizedBox(height: 8),
//             // Text(
//             //   "${token['fullName'] ?? 'N/A'}",
//             //   style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.grey[800]),
//             // ),
//             SizedBox(height: 8),
//             _buildInfoRow(Icons.location_city, "City:", token['city']),
//             _buildInfoRow(Icons.people, "Attendees:", token['attendees'].toString()),
//             // if (isReserved)
//             //   Padding(
//             //     padding: const EdgeInsets.only(top: 8.0),
//             //     child: Text(
//             //       "Reserved Token",
//             //       style: TextStyle(
//             //           color: Colors.red, fontWeight: FontWeight.bold, fontStyle: FontStyle.italic),
//             //     ),
//             //   ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildStatusBadge(String status,) {
//     Color badgeColor =  Colors.orange;
//     return Container(
//       padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
//       decoration: BoxDecoration(
//         color: badgeColor,
//         borderRadius: BorderRadius.circular(8),
//       ),
//       child: Text(
//         status,
//         style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
//       ),
//     );
//   }
//
//   Widget _buildInfoRow(IconData icon, String label, String value) {
//     return Row(
//       children: [
//         Icon(icon, size: 16, color: Colors.grey[600]),
//         SizedBox(width: 5),
//         Text(
//           "$label ",
//           style: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey[700]),
//         ),
//         Flexible(
//           child: Text(
//             value,
//             style: TextStyle(color: Colors.grey[800]),
//             overflow: TextOverflow.ellipsis,
//           ),
//         ),
//       ],
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rxdart/rxdart.dart'; // Import rxdart for CombineLatestStream

class WebTokenDashboardScreen extends StatelessWidget {
  // Stream to get real-time token data from both 'tokens' and 'reserved_tokens' collections in Firestore
  Stream<List<QueryDocumentSnapshot>> fetchTokensStream() {
    var tokensStream = FirebaseFirestore.instance.collection('tokens').snapshots();
    var reservedTokensStream = FirebaseFirestore.instance.collection('reserved_tokens').snapshots();

    // Combine both streams
    return CombineLatestStream.list([tokensStream, reservedTokensStream]).map((snapshots) {
      var tokens = snapshots[0].docs;
      var reservedTokens = snapshots[1].docs;
      return [...tokens, ...reservedTokens];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Astana Aliya Patriata Shareef UK",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.green,
        centerTitle: true,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                _buildHeader(constraints.maxWidth),
                SizedBox(height: 20),
                Expanded(child: _buildTokenList(constraints.maxWidth)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(double maxWidth) {
    return StreamBuilder<List<QueryDocumentSnapshot>>(
      stream: fetchTokensStream(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return Center(child: CircularProgressIndicator());

        var tokens = snapshot.data!;
        var totalTokens = tokens.length;
        var checkedTokens = tokens.where((token) => token['isChecked'] == true).length;
        var uncheckedTokens = totalTokens - checkedTokens;

        bool isMobile = maxWidth < 600;

        return isMobile
            ? Column(
          children: [
            _buildStatCard("Total Tokens", totalTokens, Colors.blue, maxWidth),
            _buildStatCard("Checked Tokens", checkedTokens, Colors.green, maxWidth),
            _buildStatCard("Unchecked Tokens", uncheckedTokens, Colors.orange, maxWidth),
          ],
        )
            : Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildStatCard("Total Tokens", totalTokens, Colors.blue, maxWidth),
            _buildStatCard("Checked Tokens", checkedTokens, Colors.green, maxWidth),
            _buildStatCard("Unchecked Tokens", uncheckedTokens, Colors.orange, maxWidth),
          ],
        );
      },
    );
  }

  Widget _buildStatCard(String title, int count, Color color, double maxWidth) {
    return Card(
      color: color,
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
            horizontal: maxWidth < 600 ? 16.0 : 24.0, vertical: maxWidth < 600 ? 12.0 : 16.0),
        child: Column(
          children: [
            Text(
              title,
              style: TextStyle(color: Colors.white, fontSize: maxWidth < 600 ? 16 : 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              count.toString(),
              style: TextStyle(color: Colors.white, fontSize: maxWidth < 600 ? 20 : 24, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTokenList(double maxWidth) {
    return StreamBuilder<List<QueryDocumentSnapshot>>(
      stream: fetchTokensStream(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return Center(child: CircularProgressIndicator());

        var tokens = snapshot.data!;

        // Filter out checked tokens and sort the unchecked ones by token number in ascending order
        var uncheckedTokens = tokens
            .where((token) => token['isChecked'] == false)
            .toList()
          ..sort((a, b) {
            int tokenNumberA = int.tryParse(a['tokenNumber'].toString().replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
            int tokenNumberB = int.tryParse(b['tokenNumber'].toString().replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
            return tokenNumberA.compareTo(tokenNumberB);
          });

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Upcoming Tokens",
              style: TextStyle(
                  fontSize: maxWidth < 600 ? 18 : 20,
                  fontWeight: FontWeight.w900,
                  color: Colors.green[700]),
            ),
            SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: uncheckedTokens.length,
                itemBuilder: (context, index) {
                  var token = uncheckedTokens[index];
                  bool isReserved = token.reference.parent.id == 'reserved_tokens';
                  return _buildTokenCard(token, isReserved, maxWidth);
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTokenCard(DocumentSnapshot token, bool isReserved, double maxWidth) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 8),
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: EdgeInsets.all(maxWidth < 600 ? 12.0 : 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "${token['tokenNumber'] ?? 'N/A'}",
                  style: TextStyle(fontSize: maxWidth < 600 ? 16 : 18, fontWeight: FontWeight.bold, color: Colors.black87),
                ),
                _buildStatusBadge("Unchecked"),
              ],
            ),
            SizedBox(height: 8),
            _buildInfoRow(Icons.location_city, "City:", token['city'], maxWidth),
            _buildInfoRow(Icons.people, "Attendees:", token['attendees'].toString(), maxWidth),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.orange,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status,
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value, double maxWidth) {
    return Row(
      children: [
        Icon(icon, size: 24, color: Colors.green),
        SizedBox(width: 5),
        Text(
          "$label",
          style: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey[700] ,fontSize: 14),
        ),
        Flexible(
          child: Text(
            value,
            style: TextStyle(color: Colors.grey[800],fontSize: 14),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
