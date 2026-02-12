import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:rxdart/rxdart.dart';

class AllTokensScreen extends StatefulWidget {
  @override
  _AllTokensScreenState createState() => _AllTokensScreenState();
}

class _AllTokensScreenState extends State<AllTokensScreen> {
  TextEditingController searchController = TextEditingController();
  List<Map<String, dynamic>> allTokens = [];
  List<Map<String, dynamic>> filteredTokens = [];
  String searchQuery = ''; // Add this line

  @override
  void initState() {
    super.initState();
  }

  // Method to filter tokens based on search query
  void filterTokens(String query) {
    setState(() {
      searchQuery = query;
      // The actual filtering will be applied in the build method
    });
  }

  // Helper method to filter tokens
  List<Map<String, dynamic>> _filterTokensList(List<Map<String, dynamic>> tokens, String query) {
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
          "All Tokens",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 22,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          color: Colors.green,
        ),
        iconTheme: IconThemeData(
          color: Colors.white,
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
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                setState(() {});
              },
              child: StreamBuilder<List<Map<String, dynamic>>>(
                stream: fetchTokensFromFirestore(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return Center(child: Text("Error fetching tokens"));
                  }

                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return Center(child: Text("No tokens available"));
                  }

                  allTokens = snapshot.data!;
                  // Apply filtering here
                  filteredTokens = _filterTokensList(allTokens, searchQuery);

                  return ListView.builder(
                    padding: EdgeInsets.all(10.0),
                    itemCount: filteredTokens.length,
                    itemBuilder: (context, index) {
                      final token = filteredTokens[index];
                      return _buildTokenCard(token);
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

  // Method to build a beautifully styled card for each token
  // Method to build a beautifully styled card for each token
  Widget _buildTokenCard(Map<String, dynamic> token) {
    return Card(
      color: Colors.white,
      margin: EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        title: Row(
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
                    fontSize: 18,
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
                    fontSize: 18,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 8),
            _buildInfoRow(Icons.people, "Attendees: ${token['attendees'] ?? 'N/A'}"),
            SizedBox(height: 8),
            _buildInfoRow(Icons.phone, "Phone: ${token['phone'] ?? 'N/A'}"),
            SizedBox(height: 8),
            _buildInfoRow(Icons.location_city, "City: ${token['city'] ?? 'N/A'}"),
            SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.access_time, color: Colors.green, size: 20),
                SizedBox(width: 8),
                Flexible(
                  child: Text(
                    "Time: ${token['time'] != null ? DateFormat('hh:mm a').format(token['time'].toDate()) : 'N/A'}",
                    style: TextStyle(color: Colors.black),
                  ),
                ),
                SizedBox(width: 8),
                Icon(Icons.calendar_today, color: Colors.green, size: 20),
                SizedBox(width: 4),
                Flexible(
                  child: Text(
                    "Date: ${token['time'] != null ? DateFormat('dd MMM yyyy').format(token['time'].toDate()) : 'N/A'}",
                    style: TextStyle(color: Colors.black),
                  ),
                ),
              ],
            ),
            SizedBox(height: 10),
          ],
        ),
      ),
    );
  }


  // Helper method to build information rows
  // Helper method to build information rows
  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: Colors.green, size: 20),
        SizedBox(width: 8),
        Text(
          text,
          style: TextStyle(color: Colors.black),
        ),
      ],
    );
  }


  // Fetch tokens from both 'tokens' and 'reserved_tokens' collections as a stream
  Stream<List<Map<String, dynamic>>> fetchTokensFromFirestore() {
    Stream<QuerySnapshot> tokensStream = FirebaseFirestore.instance.collection('tokens').snapshots();
    Stream<QuerySnapshot> reservedTokensStream = FirebaseFirestore.instance.collection('reserved_tokens').snapshots();

    return CombineLatestStream.combine2(
      tokensStream,
      reservedTokensStream,
          (QuerySnapshot tokenSnapshot, QuerySnapshot reservedTokenSnapshot) {
        List<Map<String, dynamic>> allTokens = [];

        // Combine the regular tokens
        allTokens.addAll(tokenSnapshot.docs.map((doc) {
          var data = doc.data() as Map<String, dynamic>;
          data['source'] = 'tokens';
          return data;
        }).toList());

        // Combine the reserved tokens
        allTokens.addAll(reservedTokenSnapshot.docs.map((doc) {
          var data = doc.data() as Map<String, dynamic>;
          data['source'] = 'reserved_tokens';
          return data;
        }).toList());

        // Sort tokens by numeric value extracted from tokenNumber
        allTokens.sort((a, b) {
          int tokenNumberA = int.tryParse(a['tokenNumber'].toString().replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
          int tokenNumberB = int.tryParse(b['tokenNumber'].toString().replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
          return tokenNumberA.compareTo(tokenNumberB);
        });

        // Apply filtering here based on the current search query
        return _filterTokensList(allTokens, searchQuery);
      },
    );
  }
}
