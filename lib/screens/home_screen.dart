import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/login_controller/login_controller.dart';
import '../controllers/home_controller/home_controller.dart';
import 'all_token_screen.dart';

class HomeScreen extends StatelessWidget {
  final HomeController controller = Get.put(HomeController(), permanent: true);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus(); // Unfocus text fields when tapping outside
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            "Astana Token",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          centerTitle: true,
          backgroundColor: Colors.green,
          automaticallyImplyLeading: false, // Add this line to remove the back button
          actions: [
            IconButton(
              icon: Icon(Icons.logout),
              color: Colors.white,
              onPressed: () {
                Get.find<LoginController>().logout(); // Call logout function
              },
            ),
          ],
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Welcome Section
                Text(
                  "Welcome to Patriata Token System",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.green.shade800,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 8),
                Text(
                  "Please fill out the form below to generate a token.",
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.black54,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 24),

                // Full Name TextField
                _buildTextField(
                  controller: controller.fullNameController,
                  focusNode: controller.fullNameFocusNode,
                  label: "Full Name",
                  icon: Icons.person,
                ),
                SizedBox(height: 16),

                // No. of Attendees TextField
                _buildTextField(
                  controller: controller.attendeesController,
                  focusNode: controller.attendeesFocusNode,
                  label: "No. of Attendees",
                  icon: Icons.group,
                  keyboardType: TextInputType.number,
                ),
                SizedBox(height: 16),

                // Phone Number TextField
                _buildTextField(
                  controller: controller.phoneController,
                  focusNode: controller.phoneFocusNode,
                  label: "Phone Number",
                  icon: Icons.phone,
                  keyboardType: TextInputType.phone,
                ),
                SizedBox(height: 16),

                // City TextField
                _buildTextField(
                  controller: controller.cityController,
                  focusNode: controller.cityFocusNode,
                  label: "City",
                  icon: Icons.location_city,
                ),
                SizedBox(height: 24),

                // Submit Button
                Obx(() {
                  return SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: controller.isLoading.value
                          ? null
                          : () => onSubmitWithValidation(controller),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        padding: EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: controller.isLoading.value
                          ? CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      )
                          : Text(
                        "Submit",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                }),
                SizedBox(height: 24),

                // View All Tokens Card
                // _buildNavigationCard(
                //   context,
                //   title: "View All Tokens",
                //   icon: Icons.list_alt,
                //   description: "Check all generated tokens.",
                //   onTap: () => Get.to(() => AllTokensScreen()),
                // ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Custom method for handling submit with validation
  void onSubmitWithValidation(HomeController controller) {
    int attendees = int.tryParse(controller.attendeesController.text) ?? 0;
    String phoneNumber = controller.phoneController.text;

    // Validation: Check attendees limit
    if (attendees > 5) {
      Get.snackbar("Error", "The number of attendees should not exceed 5.");
      return;
    }

    // Validation: Check phone number length
    if (phoneNumber.length != 11) {
      Get.snackbar("Error", "Phone number must be 11 digits long.");
      return;
    }

    // Proceed with submission if validations pass
    controller.onSubmit();
  }

  // Custom method for building TextFields
  Widget _buildTextField({
    required TextEditingController controller,
    required FocusNode focusNode,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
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

  // Custom method for building Navigation Cards
  Widget _buildNavigationCard(
      BuildContext context, {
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
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        subtitle: Text(
          description,
          style: TextStyle(
            color: Colors.black54,
          ),
        ),
        trailing: Icon(Icons.arrow_forward_ios, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }
}
