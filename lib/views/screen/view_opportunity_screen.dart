// ignore_for_file: use_build_context_synchronously

import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:unomiru/config/colors.dart';
import 'package:unomiru/models/opportunity_model.dart';
import 'package:http/http.dart' as http;

/// Handle offline, online & updates scanner screen
class ViewOpportunityScreen extends StatefulWidget {
  const ViewOpportunityScreen({this.opportunityData, super.key});
  final OpportunityModel? opportunityData;

  @override
  State<ViewOpportunityScreen> createState() => _ScannerPageState();
}

class _ScannerPageState extends State<ViewOpportunityScreen> {
  String? cardImage;
  String? selfieImage;
  String? propertyImage;

  // Controllers for form fields
  final TextEditingController nameController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController designationController = TextEditingController();
  final TextEditingController companyController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

  bool isLoading = false;
  bool isOffline = false; // ** Updated: Check if offline mode **

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    if (widget.opportunityData != null) {
      if (widget.opportunityData!.pname != null) {
        nameController.text = widget.opportunityData!.pname!;
      }
      if (widget.opportunityData!.address != null) {
        addressController.text = widget.opportunityData!.address!;
      }
      if (widget.opportunityData!.designation != null) {
        designationController.text = widget.opportunityData!.designation!;
      }
      if (widget.opportunityData!.mobileNumber != null) {
        mobileController.text = widget.opportunityData!.mobileNumber!;
      }
      if (widget.opportunityData!.companyName != null) {
        companyController.text = widget.opportunityData!.companyName!;
      }
      if (widget.opportunityData!.pemail != null) {
        emailController.text = widget.opportunityData!.pemail!;
      }

      debugPrint(
          "Visiting card URL: ${widget.opportunityData!.visitingCardURL}");
      debugPrint(
          "Selfie with property URL: ${widget.opportunityData!.selfieWithPropertyURL}");
      debugPrint(
          "Property image URL: ${widget.opportunityData!.propertyImageURL}");

      if (widget.opportunityData!.visitingCardURL != null) {
        cardImage = await _networkImageToBase64(
            widget.opportunityData!.visitingCardURL!);
      }
      if (widget.opportunityData!.selfieWithPropertyURL != null) {
        selfieImage = await _networkImageToBase64(
            widget.opportunityData!.selfieWithPropertyURL!);
      }
      if (widget.opportunityData!.propertyImageURL != null) {
        propertyImage = await _networkImageToBase64(
            widget.opportunityData!.propertyImageURL!);
      }
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomColors.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: CustomColors.background,
        elevation: 0,
        title: Row(
          children: [
            GestureDetector(
              onTap: () {
                Navigator.of(context).pop();
              },
              child: const Icon(
                Icons.arrow_back,
              ),
            ),
            const SizedBox(width: 10),
            Image.asset(
              'assets/app_logo.png',
              height: 70,
              width: 40,
            ),
            const SizedBox(width: 50),
            const Text("View Details"),
            // const Spacer(),
            // const Icon(Icons.search, color: CustomColors.blackColor),
          ],
        ),
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: CustomColors.goldenColor),
            )
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.only(
                    left: 20, right: 20, top: 20, bottom: 50),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 400,
                      height: 230,
                      decoration: BoxDecoration(
                        border: Border.all(
                            color: CustomColors.blackColor.withOpacity(0.5),
                            width: 15),
                      ),
                      alignment: Alignment.center,
                      child: cardImage != null
                          ? Image.memory(
                              base64Decode(cardImage!),
                              width: 400,
                              height: 230,
                              fit: BoxFit.cover,
                            )
                          : const Text(
                              'No Image Selected',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey,
                              ),
                            ),
                    ),
                    Align(
                      alignment: Alignment.center,
                      child: Container(
                        width: 350,
                        decoration: BoxDecoration(
                          color: CustomColors.whiteColor,
                          boxShadow: [
                            BoxShadow(
                              color: CustomColors.blackColor.withOpacity(0.2),
                              spreadRadius: 1,
                              blurRadius: 8,
                              offset: const Offset(2, 4),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Form fields
                    if (isOffline == false) ...[
                      buildTextField('Name', nameController),
                      const SizedBox(height: 10),
                      buildTextField('Address', addressController),
                      const SizedBox(height: 10),
                      buildTextField('Designation', designationController),
                      const SizedBox(height: 10),
                      buildTextField('Company Name', companyController),
                      const SizedBox(height: 10),
                      buildTextField('Mobile Number', mobileController),
                      const SizedBox(height: 10),
                      buildTextField('Email Address', emailController),
                      const SizedBox(height: 30),
                    ],
                    Container(
                      width: 400,
                      height: 230,
                      decoration: BoxDecoration(
                        border: Border.all(
                            color: CustomColors.blackColor.withOpacity(0.5),
                            width: 4),
                        borderRadius: BorderRadius.circular(15),
                        gradient: const LinearGradient(
                          colors: [
                            CustomColors.whiteColor,
                            CustomColors.goldenColor
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: CustomColors.blackColor.withOpacity(0.2),
                            spreadRadius: 3,
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: selfieImage != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.memory(
                                base64Decode(selfieImage!),
                                width: 400,
                                height: 230,
                                fit: BoxFit.cover,
                              ),
                            )
                          : const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.camera_alt,
                                    color: Colors.grey, size: 50),
                                Text(
                                  'No Selfie Taken',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                    ),
                    const SizedBox(height: 30),
                    Container(
                      width: 400,
                      height: 230,
                      decoration: BoxDecoration(
                        border: Border.all(
                            color: CustomColors.blackColor.withOpacity(0.5),
                            width: 4),
                        borderRadius: BorderRadius.circular(15),
                        gradient: const LinearGradient(
                          colors: [
                            CustomColors.whiteColor,
                            CustomColors.goldenColor
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: CustomColors.blackColor.withOpacity(0.2),
                            spreadRadius: 3,
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: propertyImage != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.memory(
                                base64Decode(propertyImage!),
                                width: 400,
                                height: 230,
                                fit: BoxFit.cover,
                              ),
                            )
                          : const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.camera_alt,
                                    color: Colors.grey, size: 50),
                                Text(
                                  'No Property Picture Taken',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
    );
  }

  static Future<String?> _networkImageToBase64(String imageUrl) async {
    try {
      final response = await http.get(Uri.parse(imageUrl));
      if (response.statusCode == 200) {
        Uint8List bytes = response.bodyBytes;
        String base64String = base64Encode(bytes);
        return base64String;
      } else {
        return null;
      }
    } catch (e) {
      debugPrint("Error converting image to base64: $e");
      return null;
    }
  }

  // Function to build each TextFormField with an icon
  Widget buildTextField(String label, TextEditingController controller) {
    return TextFormField(
      readOnly: true,
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.grey),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.grey),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.grey),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.amber),
        ),
      ),
    );
  }
}
