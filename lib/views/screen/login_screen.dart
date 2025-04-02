import 'dart:convert';
import 'dart:io';
import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:unomiru/config/colors.dart';
import 'package:unomiru/config/constants.dart';
import 'package:unomiru/config/helper.dart';
import 'package:unomiru/config/systemui.dart';
import 'package:unomiru/services/login_api_service.dart';
import 'package:unomiru/views/screen/login_otp_screen.dart';
import 'package:unomiru/views/screen/signup_screen.dart';
import 'package:unomiru/views/widgets/comingsoon_widget.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isLoading = false;
  final TextEditingController _emailController = TextEditingController();
  String _selectedCountryCode = '+91';
  final TextEditingController _phoneNumberController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }

    if (!value.contains('@')) {
      return 'Invalid email format. Missing "@" symbol';
    }

    final parts = value.split('@');
    if (parts.length != 2 || parts[0].isEmpty || parts[1].isEmpty) {
      return 'Invalid email format. Missing domain';
    }

    final domainParts = parts[1].split('.');
    if (domainParts.length < 2 || domainParts.any((part) => part.isEmpty)) {
      return 'Invalid email format. Missing domain';
    }

    // Additional regular expression for further validation if needed
    final emailRegex =
        RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Please enter a valid email address';
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    CustomSystemUI.defaultUI();
    return Scaffold(
      appBar: AppBar(
        backgroundColor: CustomColors.backgroundColor,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      backgroundColor: CustomColors.backgroundColor,
      body: Stack(
        children: [
          SingleChildScrollView(
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Image.asset('assets/logo-without-name.png', height: 60),
                      const SizedBox(height: 10.0),
                      const Text(
                        "Your VR 360 Adventure Starts Here!",
                        style: TextStyle(
                          fontSize: 20.0,
                          color: Colors.black,
                        ),
                      ),
                      const Text(
                        "Discover the World as it is",
                        style: TextStyle(
                          fontSize: 20.0,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 15.0),
                      const Text(
                        "Log In",
                        style: TextStyle(
                            fontSize: 26.0,
                            fontWeight: FontWeight.w500,
                            color: CustomColors.fontColor),
                      ),
                      const SizedBox(height: 16.0),
                      TextFormField(
                        autofocus: false,
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration:
                            const InputDecoration(labelText: 'Email Address'),
                        validator: _validateEmail,
                        onTapOutside: (_) => FocusScope.of(context).unfocus(),
                      ),
                      const SizedBox(height: 50.0),
                      // const Align(
                      //   alignment: Alignment.center,
                      //   child: Text("- Or -"),
                      // ),
                      // const SizedBox(height: 21.0),
                      // InkWell(
                      //   onTap: () => showComingSoonDialog(context),
                      //   child: Row(
                      //     children: [
                      //       CountryCodePicker(
                      //         enabled: false,
                      //         initialSelection: 'IN',
                      //         countryFilter: const ['FR', 'CA', 'IN', 'US'],
                      //         showCountryOnly: false,
                      //         alignLeft: false,
                      //         searchDecoration:
                      //             const InputDecoration(labelText: 'Country'),
                      //         dialogSize: const Size(300, 300),
                      //         onChanged: (CountryCode? countryCode) {
                      //           final String? code = countryCode?.dialCode;
                      //           if (code != null) {
                      //             setState(() {
                      //               _selectedCountryCode = code;
                      //             });
                      //           }
                      //         },
                      //       ),
                      //       Expanded(
                      //         child: TextField(
                      //           enabled: false,
                      //           autofocus: false,
                      //           controller: _phoneNumberController,
                      //           decoration: const InputDecoration(
                      //             labelText: 'Phone number',
                      //           ),
                      //           keyboardType: TextInputType.phone,
                      //           onTapOutside: (_) =>
                      //               FocusScope.of(context).unfocus(),
                      //         ),
                      //       ),
                      //     ],
                      //   ),
                      // ),
                      // const SizedBox(height: 16.0),
                      // const SizedBox(height: 70.0),
                      ElevatedButton(
                        onPressed: _submitForm,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: CustomColors.goldenColor,
                          padding: const EdgeInsets.symmetric(vertical: 11.0),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.0),
                          ),
                        ),
                        child: const Text(
                          "Send OTP",
                          style: TextStyle(fontSize: 18.0, color: Colors.white),
                        ),
                      ),
                      const SizedBox(
                        height: 15,
                      ),
                      const SizedBox(height: 30.0),
                      const Center(
                        child: Text(
                          "Don't have an account?",
                          style: TextStyle(color: Colors.black54),
                        ),
                      ),
                      const SizedBox(height: 10.0),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                                builder: (context) => const SignUpScreen()),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: CustomColors.lightGoldenColor,
                          foregroundColor: CustomColors.blackColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: const BorderSide(
                                color: CustomColors.blackColor),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: const Text("Sign Up"),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (_isLoading)
            Container(
              height: double.infinity,
              width: double.infinity,
              color: CustomColors.lightGoldenColor.withOpacity(0.8),
              child: const Center(
                  child: CircularProgressIndicator(
                      color: CustomColors.goldenColor)),
            ),
        ],
      ),
    );
  }

  Future<void> _submitForm() async {
    if (_emailController.text.isEmpty) {
      Helper.snacker(context, "Email is required!");
      return;
    } else {
      setState(() => _isLoading = true);
      try {
        final response = await LoginAPIService.login(
          email: _emailController.text,
        );
        if (response.statusCode == 200) {
          final responseBody = jsonDecode(response.body);
          final String token = responseBody['token'];

          // Save the token
          await Constants.saveToken(token);

          final message = "OTP sent to ${_emailController.text}.";
          Helper.snacker(context, message);

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => LoginOtpScreen(
                otpPlatform: OTPPlatform.email,
                countryCode: _selectedCountryCode,
                phone: _phoneNumberController.text,
                email: _emailController.text,
                initialToken: token,
              ),
            ),
          );
        } else if (response.statusCode == 403) {
          Helper.snacker(context,
              "Your account has been deactivated; please register again to reactivate your access.");
        } else {
          final message = "${jsonDecode(response.body)['message']}";
          Helper.snacker(context, message);
        }
      } on SocketException catch (_) {
        Helper.snacker(context, "No internet connection. Please try again.");
      } catch (error) {
        debugPrint("Error occurred: $error");
        Helper.snacker(context, "$error");
      } finally {
        setState(() => _isLoading = false);
      }
    }
  }
}
