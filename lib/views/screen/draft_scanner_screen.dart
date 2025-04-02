// import 'dart:convert';
// import 'dart:io';
// import 'package:edge_detection/edge_detection.dart';
// import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:permission_handler/permission_handler.dart';
// import 'package:unomiru/config/colors.dart';

// import 'package:unomiru/services/opportunity.dart';
// import 'package:path/path.dart';
// import 'package:path_provider/path_provider.dart';

// class DraftScannerScreen extends StatefulWidget {
//   final OfflineScannerModel offilineModel;
//   const DraftScannerScreen({super.key, required this.offilineModel});

//   @override
//   State<DraftScannerScreen> createState() => _ScannerPageState();
// }

// class _ScannerPageState extends State<DraftScannerScreen> {
//   String? scannedCode;


//   String? pickedImage;
//   String? selfieImage;
//   String? propertyImage;

//   // Controllers for form fields
//   final TextEditingController nameController = TextEditingController();
//   final TextEditingController addressController = TextEditingController();
//   final TextEditingController designationController = TextEditingController();
//   final TextEditingController companyController = TextEditingController();
//   final TextEditingController mobileController = TextEditingController();
//   final TextEditingController emailController = TextEditingController();
//   final ImagePicker _picker = ImagePicker();
//   final ImagePicker _selfie = ImagePicker();
//   final ImagePicker _property = ImagePicker();
//   bool isLoading = false;
//   int currentindex = 0;

  
//   void _pickImage() async {
//     try {
//       final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
//       if (image != null) {
//         setState(() {
//            final data=File(image.path).readAsBytesSync();
//           pickedImage = base64Encode(data);
//         });
//         await ocrOpportunity();
//       }
//     } catch (e) {
//       debugPrint('Error picking image: $e');
//     }
//   }

//   Future<void> _captureImage() async {
//     try {
//       // Request camera permission
//       bool isCameraGranted = await Permission.camera.request().isGranted;

//       if (!isCameraGranted) {
//         debugPrint("Camera permission not granted.");
//         return; // Exit if permission is not granted
//       }

//       // Generate filepath for saving the image
//       String imagePath = join(
//         (await getApplicationSupportDirectory()).path,
//         "${(DateTime.now().millisecondsSinceEpoch / 1000).round()}.jpeg",
//       );

//       // Check if the image path is valid
//       if (imagePath.isEmpty) {
       
//         return;
//       }

//       // Detect edges using the camera
//       bool success = await EdgeDetection.detectEdge(
//         imagePath,
//         canUseGallery: true,
//         androidScanTitle: 'Scanning',
//         androidCropTitle: 'Crop',
//         androidCropBlackWhiteTitle: 'Black White',
//         androidCropReset: 'Reset',
//       );

     

//       // Update the state only if the widget is mounted
//       if (success) {
//         setState(() {
//            final data=File(imagePath).readAsBytesSync();
//           pickedImage =
//             base64Encode(data); // Set pickedImage to the newly captured image
//         });
//         await ocrOpportunity(); // Call ocrOpportunity after setting pickedImage
//       }
//     } catch (e) {
//       debugPrint("Error capturing image: $e"); // Log the error
//     }
//   }

//   Future<void> ocrOpportunity() async {
//     // setState(() {
//     //   isLoading = true; // Start loader before the async call
//     // });

//     // try {
//     //   final responseData = await OpportunityAPIService.ocrOpportunity(
//     //       image: pickedImage!,
//     //       name: nameController.text,
//     //       designation: designationController.text,
//     //       company: companyController.text,
//     //       mobile: mobileController.text,
//     //       email: emailController.text);

//     //   print('Opportunity uploaded successfully!');
//     //   print('Response Data: $responseData'); // Check the response

//     //   // Fill in the fields with the response data
//     //   if (responseData != null) {
//     //     addressController.text = responseData['address'] ?? '';
//     //     nameController.text = responseData['name'] ?? '';
//     //     designationController.text = responseData['designation'] ?? '';
//     //     companyController.text = responseData['company'] ?? '';
//     //     mobileController.text = responseData['phone'] ?? '';
//     //     emailController.text = responseData['email'] ?? '';
//     //   }
//     // } catch (e) {
//     //   print('Error uploading opportunity: $e');
//     // } finally {
//     //   setState(() {
//     //     isLoading =
//     //         false; // Stop loader after the operation finishes (success or failure)
//     //   });
//     // }
//   }

//   Future<void> _submitOpportunity(BuildContext context) async {


//     // Check if all images are provided
//     if (pickedImage == null || selfieImage == null) {
    

//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text("Please upload all required images."),
//           duration: Duration(seconds: 2),
//         ),
//       );
//       return;
//     }

//     // try {
//     //   // Assuming you have methods to upload images and get their URLs
//     //   String propertyImageURL =
//     //       base64Encode(File(propertyImage!.path).readAsBytesSync());
//     //   String selfieWithPropertyURL =
//     //       base64Encode(File(selfieImage!.path).readAsBytesSync());
//     //   String visitingCardURL = ''; // Provide URL if applicable

//     //   final responseData = await OpportunityAPIService.updateOpportunity(
//     //     pname: nameController.text,
//     //     address: addressController.text,
//     //     latitude: '40.712776', // Replace with actual latitude
//     //     longitude: '-74.005974', // Replace with actual longitude
//     //     designation: designationController.text,
//     //     companyName: companyController.text,
//     //     mobileNumber: mobileController.text,
//     //     visitingCardURL: visitingCardURL,
//     //     selfieWithPropertyURL: selfieImage!.path,
//     //     propertyImageURL: propertyImage!.path,
//     //   );

//     //   if (responseData['status'] == 200) {
//     //     print('Opportunity updated successfully!');
//     //     ScaffoldMessenger.of(context).showSnackBar(
//     //       SnackBar(
//     //         content: Text("Opportunity updated successfully!"),
//     //         duration: Duration(seconds: 2),
//     //       ),
//     //     );
//     //     Navigator.of(context).pop();
//     //   } else if (responseData['status'] == 500) {
//     //     ScaffoldMessenger.of(context).showSnackBar(
//     //       SnackBar(
//     //         content: Text("Try again later. Please crop your image properly."),
//     //         duration: Duration(seconds: 2),
//     //       ),
//     //     );
//     //   }
//     // } catch (e) {
//     //   print('Error updating opportunity: $e');
//     //   ScaffoldMessenger.of(context).showSnackBar(
//     //     SnackBar(
//     //       content: Text("An error occurred. Try again later."),
//     //       duration: Duration(seconds: 2),
//     //     ),
//     //   );
//     // }
//   }

//   @override
//   void initState() {
//     super.initState();
//     init();
//   }

//   Future<void> init() async {
   
//     pickedImage= widget.offilineModel.visitngCardbase64;
//     selfieImage=widget.offilineModel.selfiePicbase64;
//     propertyImage=widget.offilineModel.properTypicbase64;
//     setState(() {
      
//     });
//   }
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: CustomColors.background,
//       appBar: AppBar(
//         automaticallyImplyLeading: false,
//         backgroundColor: CustomColors.background,
//         elevation: 0,
//         title: Row(
//           children: [
//             // const Icon(Icons.menu_outlined, color: CustomColors.blackColor),
//             GestureDetector(
//               onTap: () {
//                 Navigator.of(context).pop();
//               },
//               child: Icon(
//                 Icons.arrow_back,
//               ),
//             ),
//             const SizedBox(width: 10),
//             Image.asset(
//               'assets/app_logo.png',
//               height: 70,
//               width: 40,
//             ),
//             const Spacer(),
//             const Icon(Icons.search, color: CustomColors.blackColor),
//           ],
//         ),
//       ),
//       body: (currentindex != 0)
//           ? Center(
//               child: Text(
//                 'Coming Soon . . .',
//                 style: TextStyle(
//                   fontSize: 24,
//                   fontWeight: FontWeight.bold,
//                   color: CustomColors.fontColor,
//                 ),
//               ),
//             )
//           : isLoading // ** Updated: Check loading state **
//               ? Center(
//                   child: CircularProgressIndicator(
//                   color: CustomColors.goldenColor,
//                 )) // ** Show loader while loading **

//               : SingleChildScrollView(
//                   child: Padding(
//                     padding: const EdgeInsets.only(
//                         left: 20, right: 20, top: 20, bottom: 50),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         // Scanner frame
//                         Container(
//                           width: 400,
//                           height: 230,
//                           decoration: BoxDecoration(
//                             border: Border.all(
//                                 color: CustomColors.blackColor.withOpacity(0.5),
//                                 width: 15),
//                           ),
//                           alignment: Alignment.center,
//                           child: pickedImage != null
//                               ? Image.memory(
//                                   base64Decode(pickedImage!),
//                                   width: 400,
//                                   height: 230,
//                                   fit: BoxFit.cover,
//                                 )
//                               : const Text(
//                                   'No Image Selected',
//                                   style: TextStyle(
//                                     fontSize: 18,
//                                     fontWeight: FontWeight.bold,
//                                     color: Colors.grey,
//                                   ),
//                                 ),
//                         ),
//                         Container(
//                           width: 350,
//                           decoration: BoxDecoration(
//                             color: CustomColors.whiteColor,
//                             boxShadow: [
//                               BoxShadow(
//                                 color: CustomColors.blackColor.withOpacity(0.2),
//                                 spreadRadius: 1,
//                                 blurRadius: 8,
//                                 offset: Offset(2, 4),
//                               ),
//                             ],
//                           ),
//                           padding: const EdgeInsets.symmetric(vertical: 10),
//                           child: Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceAround,
//                             children: [
//                               IconButton(
//                                 iconSize: 40,
//                                 icon: Image.asset(
//                                   'assets/gallery.png',
//                                   width: 24,
//                                   height: 24,
//                                 ),
//                                 onPressed: _pickImage,
//                               ),
//                               IconButton(
//                                 iconSize: 40,
//                                 icon: Image.asset(
//                                   'assets/camera.png',
//                                   width: 34,
//                                   height: 34,
//                                 ),
//                                 onPressed: _captureImage,
//                               ),
//                               IconButton(
//                                 iconSize: 40,
//                                 icon: Image.asset(
//                                   'assets/flash.png',
//                                   width: 24,
//                                   height: 24,
//                                 ),
//                                 onPressed: () {
//                                   // Flash functionality
//                                 },
//                               ),
//                             ],
//                           ),
//                         ),
//                         const SizedBox(height: 20),
//                         // Form fields
//                         buildTextField('Name', nameController),
//                         const SizedBox(height: 10),
//                         buildTextField('Address', addressController),
//                         const SizedBox(height: 10),
//                         buildTextField('Designation', designationController),
//                         const SizedBox(height: 10),
//                         buildTextField('Company Name', companyController),
//                         const SizedBox(height: 10),
//                         buildTextField('Mobile Number', mobileController),
//                         const SizedBox(height: 10),
//                         buildTextField('Email Address', emailController),
//                         const SizedBox(height: 30),
//                         // Selfie frame
//                         Container(
//                           width: 400,
//                           height: 230,
//                           decoration: BoxDecoration(
//                             border: Border.all(
//                                 color: CustomColors.blackColor.withOpacity(0.5),
//                                 width: 4),
//                             borderRadius: BorderRadius.circular(15),
//                             gradient: LinearGradient(
//                               colors: [
//                                 CustomColors.whiteColor,
//                                 CustomColors.goldenColor
//                               ],
//                               begin: Alignment.topLeft,
//                               end: Alignment.bottomRight,
//                             ),
//                             boxShadow: [
//                               BoxShadow(
//                                 color: CustomColors.blackColor.withOpacity(0.2),
//                                 spreadRadius: 3,
//                                 blurRadius: 10,
//                               ),
//                             ],
//                           ),
//                           alignment: Alignment.center,
//                           child: GestureDetector(
//                             onTap: _captureSelfie,
//                             child: selfieImage != null
//                                 ? ClipRRect(
//                                     borderRadius: BorderRadius.circular(10),
//                                     child: Image.memory(
//                                        base64Decode(selfieImage!),
//                                       width: 400,
//                                       height: 230,
//                                       fit: BoxFit.cover,
//                                     ),
//                                   )
//                                 : GestureDetector(
//                                     onTap: _captureSelfie,
//                                     child: Column(
//                                       mainAxisAlignment:
//                                           MainAxisAlignment.center,
//                                       children: [
//                                         Icon(Icons.camera_alt,
//                                             color: Colors.grey, size: 50),
//                                         Text(
//                                           'No Selfie Taken',
//                                           style: TextStyle(
//                                             fontSize: 18,
//                                             fontWeight: FontWeight.bold,
//                                             color: Colors.grey,
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                           ),
//                         ),
//                         const SizedBox(height: 30),
//                         Container(
//                           width: 400,
//                           height: 230,
//                           decoration: BoxDecoration(
//                             border: Border.all(
//                                 color: CustomColors.blackColor.withOpacity(0.5),
//                                 width: 4),
//                             borderRadius: BorderRadius.circular(15),
//                             gradient: LinearGradient(
//                               colors: [
//                                 CustomColors.whiteColor,
//                                 CustomColors.goldenColor
//                               ],
//                               begin: Alignment.topLeft,
//                               end: Alignment.bottomRight,
//                             ),
//                             boxShadow: [
//                               BoxShadow(
//                                 color: CustomColors.blackColor.withOpacity(0.2),
//                                 spreadRadius: 3,
//                                 blurRadius: 10,
//                               ),
//                             ],
//                           ),
//                           alignment: Alignment.center,
//                           child: GestureDetector(
//                             onTap: _propertypic,
//                             child: propertyImage != null
//                                 ? ClipRRect(
//                                     borderRadius: BorderRadius.circular(10),
//                                     child: Image.memory(
//                                       base64Decode(propertyImage!),
//                                       width: 400,
//                                       height: 230,
//                                       fit: BoxFit.cover,
//                                     ),
//                                   )
//                                 : GestureDetector(
//                                     onTap: _propertypic,
//                                     child: Column(
//                                       mainAxisAlignment:
//                                           MainAxisAlignment.center,
//                                       children: [
//                                         Icon(Icons.camera_alt,
//                                             color: Colors.grey, size: 50),
//                                         Text(
//                                           'No Property Picture Taken',
//                                           style: TextStyle(
//                                             fontSize: 18,
//                                             fontWeight: FontWeight.bold,
//                                             color: Colors.grey,
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                           ),
//                         ),
//                         const SizedBox(height: 20),

//                         // Reset and Submit buttons
//                         Row(
//                           mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                           children: [
//                             SizedBox(
//                               height: 45,
//                               width: 100,
//                               child: GestureDetector(
//                                 onTap: () => resetForm(),
//                                 child: Container(
//                                   decoration: BoxDecoration(
//                                     color: CustomColors.background,
//                                     borderRadius: BorderRadius.circular(45),
//                                     border: Border.all(
//                                       color: CustomColors
//                                           .goldenColor, // Set the border color to red
//                                       width: 2, // Set the border width
//                                     ),
//                                   ),
//                                   padding: const EdgeInsets.symmetric(
//                                       horizontal: 10, vertical: 10),
//                                   child: Center(
//                                     child: const Text(
//                                       'Reset',
//                                       style: TextStyle(
//                                         fontSize: 12,
//                                         color: CustomColors.opportunity,
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                             ),

//                             // SizedBox(
//                             //   height: 45,
//                             //   width: 100,
//                             //   child: ElevatedButton(
//                             //     onPressed: () {
//                             //       resetForm();
//                             //     },
//                             //     style: ElevatedButton.styleFrom(
//                             //       backgroundColor: CustomColors.background,
//                             //       padding: const EdgeInsets.symmetric(
//                             //           horizontal: 10, vertical: 10),
//                             //   shape: RoundedRectangleBorder(
//                             //     borderRadius: BorderRadius.circular(45),
//                             //     side: BorderSide(
//                             //         color: CustomColors.goldenColor),
//                             //   ),
//                             // ),
//                             //     child: const Text(
//                             //       'Reset',
//                             //       style: TextStyle(
//                             //         fontSize: 12,
//                             //         color: CustomColors.opportunity,
//                             //         fontWeight: FontWeight.bold,
//                             //       ),
//                             //     ),
//                             //   ),
//                             // ),
//                             SizedBox(
//                               height: 45,
//                               width: 100,
//                               child: GestureDetector(
//                                 onTap: () => _submitOpportunity(context),
//                                 child: Container(
//                                   decoration: BoxDecoration(
//                                     color: CustomColors.goldenColor,
//                                     borderRadius: BorderRadius.circular(45),
//                                   ),
//                                   padding: const EdgeInsets.symmetric(
//                                       horizontal: 10, vertical: 10),
//                                   child: Center(
//                                     child: const Text(
//                                       'Submit',
//                                       style: TextStyle(
//                                         fontSize: 12,
//                                         color: CustomColors.whiteColor,
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                         const SizedBox(height: 20),
//                       ],
//                     ),
//                   ),
//                 ),
//       // bottomNavigationBar: CustomNavBar(
//       //   onChange: (index) {
//       //     setState(() {
//       //       currentindex = index;
//       //     });
//       //   },
//       // ),
//     );
//   }

//   // Function to reset the form
//   void resetForm() {
//     nameController.clear();
//     addressController.clear();
//     designationController.clear();
//     companyController.clear();
//     mobileController.clear();
//     emailController.clear();
//   }

//   // Function to build each TextFormField with an icon
//   Widget buildTextField(String label, TextEditingController controller) {
//     return TextFormField(
//       controller: controller,
//       decoration: InputDecoration(
//         labelText: label,
//         labelStyle: const TextStyle(color: Colors.grey),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(10),
//           borderSide: const BorderSide(color: Colors.grey),
//         ),
//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(10),
//           borderSide: const BorderSide(color: Colors.grey),
//         ),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(10),
//           borderSide: const BorderSide(color: Colors.amber),
//         ),
//         suffixIcon: Padding(
//           padding: const EdgeInsets.all(10.0),
//           child: Image.asset(
//             'assets/edit.png',
//             height: 20,
//             width: 20,
//           ),
//         ),
//       ),
//     );
//   }

//   Future _captureSelfie() async {
//     final XFile? image = await _selfie.pickImage(source: ImageSource.camera);

//     if (image != null) {
//       setState(() {
//         final data=File(image.path).readAsBytesSync();
//         selfieImage =base64Encode(data);
//       });
//     }
//   }

//   Future _propertypic() async {
//     final ImagePicker picker = ImagePicker();
//     final XFile? image = await _property.pickImage(source: ImageSource.camera);

//     if (image != null) {
//       setState(() {
//          final data=File(image.path).readAsBytesSync();
//         propertyImage = base64Encode(data);
//       });
//     }
//   }
// }
