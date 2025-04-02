// ignore_for_file: use_build_context_synchronously

import 'dart:convert';
import 'dart:io';
import 'package:camera/camera.dart';
import 'package:edge_detection/edge_detection.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:unomiru/config/colors.dart';
import 'package:unomiru/config/helper.dart';
import 'package:unomiru/models/sync_model.dart';
import 'package:unomiru/services/sync_preferences.dart';
import 'package:unomiru/services/opportunity_api_services.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

class SyncScannerScreen extends StatefulWidget {
  final SyncModel offilineModel;
  final int index;
  const SyncScannerScreen(
      {super.key, required this.offilineModel, required this.index});

  @override
  State<SyncScannerScreen> createState() => _ScannerPageState();
}

class _ScannerPageState extends State<SyncScannerScreen> {
  final ImagePicker _imagePicker = ImagePicker();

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
  CameraController? _cameraController;
  bool _isFlashOn = false;
  @override
  void initState() {
    super.initState();
    _initializeCamera();
    init();
  }

  Future<void> init() async {
    cardImage = widget.offilineModel.visitngCardBase64;
    selfieImage = widget.offilineModel.selfiePicBase64;
    propertyImage = widget.offilineModel.properPicBase64;
    setState(() {});
    if (cardImage != null) _ocrOpportunity(cardImageBase64: cardImage!);
  }

  Future<void> _initializeCamera() async {
    final cameras = await availableCameras();
    if (cameras.isNotEmpty) {
      _cameraController = CameraController(
        cameras[0], // Use first available camera
        ResolutionPreset.medium,
        enableAudio: false,
      );

      try {
        await _cameraController!.initialize();
      } catch (e) {
        print('Camera initialization error: $e');
      }
    }
  }

  void _toggleFlash() {
    if (_cameraController != null) {
      setState(() {
        _isFlashOn = !_isFlashOn;
        _cameraController!
            .setFlashMode(_isFlashOn ? FlashMode.torch : FlashMode.off);
      });
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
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
            const Spacer(),
            const Icon(Icons.search, color: CustomColors.blackColor),
          ],
        ),
      ),
      body: isLoading // ** Updated: Check loading state **
          ? const Center(
              child: CircularProgressIndicator(
              color: CustomColors.goldenColor,
            )) // ** Show loader while loading **

          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.only(
                    left: 20, right: 20, top: 20, bottom: 50),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Scanner frame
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
                    Container(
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
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          IconButton(
                            iconSize: 40,
                            icon: Image.asset(
                              'assets/gallery.png',
                              width: 24,
                              height: 24,
                            ),
                            onPressed: () =>
                                _pickCardImage(context, ImageSource.gallery),
                          ),
                          IconButton(
                            iconSize: 40,
                            icon: Image.asset(
                              'assets/camera.png',
                              width: 34,
                              height: 34,
                            ),
                            onPressed: () =>
                                _pickCardImage(context, ImageSource.camera),
                          ),
                          IconButton(
                            iconSize: 40,
                            icon: Image.asset(
                              'assets/flash.png',
                              width: 24,
                              height: 24,
                            ),
                            onPressed: () {
                              // Flash functionality
                            },
                          ),
                        ],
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
                      // Selfie frame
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
                      child: GestureDetector(
                        onTap: () =>
                            _pickSelfieImage(context, ImageSource.camera),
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
                    ),
                    Container(
                      width: 350,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(15),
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
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment
                            .spaceAround, // Aligns items in a row with space between
                        children: [
                          TextButton(
                            onPressed: () => _pickSelfieFromGallery(context),
                            child: Image.asset(
                              'assets/gallery.png',
                              width: 24,
                              height: 24,
                            ),
                          ),
                          TextButton(
                            onPressed: () =>
                                _pickSelfieImage(context, ImageSource.camera),
                            child: const Icon(
                              Icons.camera_alt,
                              color: Colors.grey,
                              size: 24,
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
                      child: GestureDetector(
                        onTap: () =>
                            _pickPropertyImage(context, ImageSource.camera),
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
                    ),
                    Container(
                      width: 350,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(15),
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
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment
                            .spaceAround, // Aligns items in a row with space between
                        children: [
                          TextButton(
                            onPressed: () =>
                                _pickSelfiePropertyFromGallery(context),
                            child: Image.asset(
                              'assets/gallery.png',
                              width: 24,
                              height: 24,
                            ),
                          ),
                          TextButton(
                            onPressed: () =>
                                _pickPropertyImage(context, ImageSource.camera),
                            child: const Icon(
                              Icons.camera_alt,
                              color: Colors.grey,
                              size: 24,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Reset and Submit buttons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        SizedBox(
                          height: 45,
                          width: 100,
                          child: GestureDetector(
                            onTap: () => _onDeleteClicked(context),
                            child: Container(
                              decoration: BoxDecoration(
                                color: CustomColors.background,
                                borderRadius: BorderRadius.circular(45),
                                border: Border.all(
                                  color: CustomColors
                                      .goldenColor, // Set the border color to red
                                  width: 2, // Set the border width
                                ),
                              ),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 10),
                              child: const Center(
                                child: Text(
                                  'Delete',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: CustomColors.opportunity,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 45,
                          width: 100,
                          child: GestureDetector(
                            onTap: () => _submitOpportunity(context),
                            child: Container(
                              decoration: BoxDecoration(
                                color: CustomColors.goldenColor,
                                borderRadius: BorderRadius.circular(45),
                              ),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 10),
                              child: const Center(
                                child: Text(
                                  'Sync',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: CustomColors.whiteColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
    );
  }

  // Function to build each TextFormField with an icon
  Widget buildTextField(String label, TextEditingController controller) {
    return TextFormField(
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
        suffixIcon: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Image.asset(
            'assets/edit.png',
            height: 20,
            width: 20,
          ),
        ),
      ),
    );
  }

  // Function to reset the form
  void _onDeleteClicked(BuildContext context) {
    SyncPreferences.deleteSingleSync(index: widget.index);
    Helper.snacker(context, "Deleted successfully!");
    Navigator.pop(context);
  }

  Future<bool> _requestPermission() async {
    final status = await Permission.camera.request();
    return status == PermissionStatus.granted;
  }

  Future<XFile?> pickImage(BuildContext context, ImageSource source) async {
    try {
      if (await _requestPermission() == false) {
        Helper.snacker(
            context, "Permission denied. Please enable camera permission.");
        return null;
      }

      final XFile? image = await _imagePicker.pickImage(source: source);
      if (image == null) return null;
      return image;
    } catch (e) {
      Helper.snacker(context, "Error capturing image: $e");
      return null;
    }
  }

  Future<void> _pickCardImage(BuildContext context, ImageSource source) async {
    try {
      if (await _requestPermission() == false) {
        Helper.snacker(
            context, "Permission denied. Please enable camera permission.");
        return;
      }

      String imagePath =
          "${(await getApplicationSupportDirectory()).path}/ ${(DateTime.now().millisecondsSinceEpoch / 1000).round()}.jpeg";

      if (imagePath.isEmpty) {
        Helper.snacker(context, "Failed to generate image path.");
        return;
      }

      // Detect edges using the camera
      bool croppedImage = await EdgeDetection.detectEdge(
        imagePath,
        canUseGallery: true,
        androidScanTitle: 'Scanning',
        androidCropTitle: 'Crop',
        androidCropBlackWhiteTitle: 'Black White',
        androidCropReset: 'Reset',
      );

      if (croppedImage) {
        setState(() {
          final data = File(imagePath).readAsBytesSync();
          cardImage = base64Encode(data);
        });

        // Perform OCR on the image
        _ocrOpportunity(cardImageBase64: cardImage!);
      }
    } catch (e) {
      Helper.snacker(context, "Error capturing image: $e");
    }
  }

  Future<void> _pickSelfieImage(
      BuildContext context, ImageSource source) async {
    final XFile? image = await pickImage(context, source);
    if (image != null) {
      setState(() {
        final data = File(image.path).readAsBytesSync();
        selfieImage = base64Encode(data);
      });
    }
  }

  Future<void> _pickPropertyImage(
      BuildContext context, ImageSource source) async {
    final XFile? image = await pickImage(context, source);
    if (image != null) {
      setState(() {
        final data = File(image.path).readAsBytesSync();
        propertyImage = base64Encode(data);
      });
    }
  }

  Future<void> _pickSelfieFromGallery(BuildContext context) async {
    final XFile? image = await pickImage(context, ImageSource.gallery);
    if (image != null) {
      setState(() {
        final data = File(image.path).readAsBytesSync();
        selfieImage = base64Encode(data);
      });
    }
  }

  Future<void> _pickSelfiePropertyFromGallery(BuildContext context) async {
    final XFile? image = await pickImage(context, ImageSource.gallery);
    if (image != null) {
      setState(() {
        final data = File(image.path).readAsBytesSync();
        propertyImage = base64Encode(data);
      });
    }
  }

  Future<void> _ocrOpportunity({required String cardImageBase64}) async {
    setState(() => isLoading = true);

    try {
      final request = await OpportunityAPIService.ocrOpportunity(
          cardImageBase64: cardImageBase64);

      final response = await request.send();
      if (response.statusCode == 200) {
        final responseData = await response.stream.bytesToString();
        final data = jsonDecode(responseData);
        if (data['address'] != null) addressController.text = data['address'];
        if (data['name'] != null) nameController.text = data['name'];
        if (data['designation'] != null)
          designationController.text = data['designation'];
        if (data['company'] != null) companyController.text = data['company'];
        if (data['phone'] != null) mobileController.text = data['phone'];
        if (data['email'] != null) emailController.text = data['email'];
      } else {
        throw 'Failed to upload image: ${response.statusCode}, ${response.request}, ${response.reasonPhrase}';
      }
    } on SocketException {
      setState(() => isOffline = true);
    } catch (e) {
      debugPrint("Error uploading image: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> _submitOpportunity(BuildContext context) async {
    if (isOffline) {
      Helper.snacker(
          context, "No internet connection. Please try again later.");
      Navigator.pop(context);
      return;
    }
    try {
      setState(() => isLoading = true);

      if (cardImage == null) throw 'Please select visiting card image';
      if (selfieImage == null) throw 'Please select selfie image';
      if (propertyImage == null) throw 'Please select property image';

      final request = await OpportunityAPIService.submitOpportunity(
        pname: nameController.text,
        address: addressController.text,
        latitude: '40.712776',
        longitude: '-74.005974',
        designation: designationController.text,
        companyName: companyController.text,
        mobileNumber: mobileController.text,
        visitingImageBase64: cardImage!,
        selfieImageBase64: selfieImage!,
        propertyImageBase64: propertyImage!,
        pemail: emailController.text,
        clickeAt: widget.offilineModel.clickedAt,
      );

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        Helper.snacker(context, "Opportunity synced successfully!");
        SyncPreferences.deleteSingleSync(index: widget.index);
        Navigator.pop(context);
      } else {
        throw 'Failed to update opportunity: ${response.statusCode}';
      }
    } on SocketException {
      Helper.snacker(
          context, "No internet connection. Please try again later.");
      Navigator.pop(context);
    } catch (e) {
      Helper.snacker(context, "Error updating opportunity: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }
}
