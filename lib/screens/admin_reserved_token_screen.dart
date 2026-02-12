import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/admin_controller/admin_controller.dart';

class AdminReserveTokenScreen extends StatelessWidget {
  final AdminController adminController = Get.put(AdminController());

  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController attendeesController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController tokenNumberController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Reserve Token",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.green,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Instructional text
              Text(
                "Reserve a Token for Specific Users",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.green.shade800,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 8),
              Text(
                "Please enter the details below to reserve a token. The reserved token will be skipped when issuing new tokens to other users.",
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.black54,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 24),
              _buildTextField(
                controller: tokenNumberController,
                label: "Token Number to Reserve (e.g., 10)",
                icon: Icons.confirmation_number,
                keyboardType: TextInputType.number,
              ),
              // SizedBox(height: 16),
              // _buildTextField(
              //   controller: fullNameController,
              //   label: "Full Name",
              //   icon: Icons.person,
              // ),
              // SizedBox(height: 16),
              // _buildTextField(
              //   controller: attendeesController,
              //   label: "No. of Attendees",
              //   icon: Icons.group,
              //   keyboardType: TextInputType.number,
              // ),
              // SizedBox(height: 16),
              // _buildTextField(
              //   controller: phoneController,
              //   label: "Phone Number",
              //   icon: Icons.phone,
              //   keyboardType: TextInputType.phone,
              // ),
              // SizedBox(height: 16),
              // _buildTextField(
              //   controller: cityController,
              //   label: "City",
              //   icon: Icons.location_city,
              // ),
              SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    int tokenNumber = int.tryParse(tokenNumberController.text) ?? -1;
                    String fullName = "Atiq Malik".trim();
                    String attendees = "5".trim();
                    String phone = "07772994658".trim();
                    String city = "Derby".trim();

                    if (tokenNumber > 0 && fullName.isNotEmpty && phone.isNotEmpty && city.isNotEmpty) {
                      adminController.reserveToken(tokenNumber, fullName, attendees, phone, city);
                      // Clear fields after submitting
                      fullNameController.clear();
                      attendeesController.clear();
                      phoneController.clear();
                      cityController.clear();
                      tokenNumberController.clear();
                    } else {
                      Get.snackbar("Error", "Please fill all fields correctly.");
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    "Reserve Token",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Method to build custom styled TextFields
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.green),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.green, width: 1.5),
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      keyboardType: keyboardType,
      textInputAction: TextInputAction.next,
    );
  }
}
