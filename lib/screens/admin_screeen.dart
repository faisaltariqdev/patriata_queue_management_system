import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/login_controller/login_controller.dart';
import '../controllers/admin_controller/admin_controller.dart';
import 'check_patient_screen.dart';
import 'all_token_screen.dart';
import 'admin_reserved_token_screen.dart';
import 'graph_tokenShow.dart';
import 'home_screen.dart';

class AdminScreen extends StatelessWidget {
  final AdminController adminController = Get.put(AdminController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Admin Panel",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 22,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.green,
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            color: Colors.white,
            onPressed: () {
              Get.defaultDialog(
                title: "Logout",
                middleText: "Are you sure you want to logout?",
                textCancel: "Cancel",
                textConfirm: "Logout",
                confirmTextColor: Colors.white,
                onConfirm: () {
                  Get.back();
                  Get.find<LoginController>().logout();
                },
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Column(
            children: [
              Obx(() {
                if (adminController.isLoading.value) {
                  return SizedBox(
                    height: 100, // Fixed height for loading indicator
                    child: Center(child: CircularProgressIndicator()),
                  );
                } else {
                  return Row(
                    children: [
                      Expanded(
                        child: _buildInfoCard(
                          icon: Icons.confirmation_number,
                          title: "Total Tokens",
                          value: "${adminController.totalTokens}",
                        ),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: _buildInfoCard(
                          icon: Icons.check_circle,
                          title: "Checked Patients",
                          value: "${adminController.checkedPatients}",
                        ),
                      ),
                    ],
                  );
                }
              }),
              SizedBox(height: 20),
              _buildNavigationCard(
                context: context,
                title: "View All Tokens",
                icon: Icons.list_alt,
                description: "Check all generated tokens.",
                onTap: () => Get.to(() => AllTokensScreen()),
              ),
              SizedBox(height: 10),
              _buildNavigationCard(
                context: context,
                title: "Reserve Token",
                icon: Icons.save_alt,
                description: "Reserve a specific token.",
                onTap: () => Get.to(() => AdminReserveTokenScreen()),
              ),
              SizedBox(height: 10),
              _buildNavigationCard(
                context: context,
                title: "Patient Register",
                icon: Icons.person_add,
                description: "Generate tokens for patients.",
                onTap: () => Get.to(() => HomeScreen()),
              ),
              SizedBox(height: 10),
              _buildNavigationCard(
                context: context,
                title: "Patient Verify",
                icon: Icons.check,
                description: "Token-based patient verification",
                onTap: () {
                  adminController.isAdmin = true;
                  Get.to(() => CheckPatientScreen());
                },
              ),
              SizedBox(height: 10),
              _buildNavigationCard(
                context: context,
                title: "Token Progress Tracker",
                icon: Icons.bar_chart,
                description: "Monitor real-time token verification progress",
                onTap: () {
                  adminController.isAdmin = true;
                  Get.to(() => TokenProgressChart());
                },
              ),
              SizedBox(height: 20), // Added spacing
              _buildActionButton(
                label: "Download Excel File",
                onPressed: adminController.isLoading.value
                    ? null
                    : () async {
                  await adminController.downloadExcelFile();
                },
                isLoading: adminController.isLoading.value,
                color: Colors.green,
              ),
              SizedBox(height: 14),
              // _buildActionButton(
              //   label: "Reset Tokens",
              //   onPressed: adminController.isLoading.value
              //       ? null
              //       : adminController.resetTokens,
              //   isLoading: adminController.isLoading.value,
              //   color: Colors.redAccent,
              // ),

              _buildActionButton(
                label: "Reset Tokens",
                onPressed: adminController.isLoading.value
                    ? null
                    : () => _showResetConfirmationDialog(context),
                isLoading: adminController.isLoading.value,
                color: Colors.redAccent,
              ),
            ],
          ),
        ),
      ),
    );
  }



  void _showResetConfirmationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12), // Border radius of 12
          ),
          backgroundColor: Colors.white, // Background color white
          child: Container(
            padding: EdgeInsets.all(16), // Add padding for content
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "Confirm Reset",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 10),
                Text("Are you sure you want to reset the tokens?"),
                SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop(); // Close the dialog
                      },
                      child: Text("No",style: TextStyle(color: Colors.black),),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop(); // Close the dialog
                        adminController.resetTokens(); // Call the resetTokens method
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent, // Button color for "Yes"
                      ),
                      child: Text("Yes",style: TextStyle(color: Colors.black),),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }


  Widget _buildInfoCard({required IconData icon, required String title, required String value}) {
    return Card(
      color: Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.green, size: 40),
            SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(color: Colors.green.shade800, fontSize: 16),
            ),
            SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                color: Colors.green.shade900,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavigationCard({
    required BuildContext context,
    required String title,
    required IconData icon,
    required String description,
    required VoidCallback onTap,
  }) {
    return Card(
      color: Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(icon, color: Colors.green, size: 30),
        title: Text(
          title,
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
        ),
        subtitle: Text(
          description,
          style: TextStyle(color: Colors.black54),
        ),
        trailing: Icon(Icons.arrow_forward_ios, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }

  Widget _buildActionButton({
    required String label,
    required VoidCallback? onPressed,
    required bool isLoading,
    required Color color,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          padding: EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: isLoading
            ? CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
        )
            : Text(
          label,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
    );
  }
}