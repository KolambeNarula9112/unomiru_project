// ignore_for_file: use_build_context_synchronously

import 'dart:io';
import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:unomiru/config/colors.dart';
import 'package:unomiru/config/constants.dart';
import 'package:unomiru/config/helper.dart';
import 'package:unomiru/config/systemui.dart';
import 'package:unomiru/services/signup_api_service.dart';
import 'package:unomiru/views/screen/login_screen.dart';
import 'package:unomiru/views/screen/signup_otp_screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  bool _isLoading = false;
  final TextEditingController _usernameController = TextEditingController();
  String _selectedCountryCode = '+91';
  final TextEditingController _phoneNumberController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  // OTPPlatform _selectedPlatform = OTPPlatform.phone;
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

  String? _validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Phone number is required';
    }

    final minLength = _selectedCountryCode == '+91' ? 10 : 8;
    final maxLength = _selectedCountryCode == '+91' ? 10 : 15;

    if (value.length < minLength || value.length > maxLength) {
      return 'Invalid phone number length';
    }

    if (!RegExp(r'^\d+$').hasMatch(value)) {
      return 'Phone number can only contain digits';
    }
    return null;
  }

  String? _validateFullName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Full name is required';
    }

    // Regular expression to allow only letters and spaces
    if (!RegExp(r"^[a-zA-Z\s]+$").hasMatch(value)) {
      return 'Full name can only contain letters and spaces';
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
        scrolledUnderElevation: 0,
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
                      Image.asset('assets/logo-without-name.png', height: 70),
                      const SizedBox(height: 6.0),
                      const Text(
                        "Get Started",
                        style: TextStyle(
                          fontSize: 32.0,
                          fontWeight: FontWeight.w500,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 6.0),
                      const Text(
                        "Create an account to start your VR 360 Adventure!",
                        style: TextStyle(
                          fontSize: 15.0,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 32.0),
                      TextFormField(
                        autofocus: false,
                        controller: _usernameController,
                        keyboardType: TextInputType.text,
                        decoration:
                            const InputDecoration(labelText: 'Full Name'),
                        validator:
                            _validateFullName, // Apply the full name validator here
                        onTapOutside: (_) => FocusScope.of(context).unfocus(),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(
                              r'^[a-zA-Z\s]*$')), // Only allow letters and spaces
                        ],
                      ),

                      const SizedBox(height: 16.0),
                      Row(
                        children: [
                          // Radio(
                          //   value: (_selectedPlatform == OTPPlatform.phone) ? 0 : 1,
                          //   groupValue: 0,
                          //   fillColor: WidgetStateProperty.all(CustomColors.goldenColor),
                          //   onChanged: (int? value) {
                          //     setState(() {
                          //       if (value == 1) {
                          //         _selectedPlatform = OTPPlatform.phone;
                          //       }
                          //     });
                          //   },
                          // ),
                          CountryCodePicker(
                            initialSelection: 'IN',
                            countryFilter: const ['FR', 'CA', 'IN', 'US', 'AE'],
                            showCountryOnly: false,
                            alignLeft: false,
                            hideSearch: true,
                            searchDecoration:
                                const InputDecoration(labelText: 'Country'),
                            dialogSize: const Size(300, 250),
                            onChanged: (CountryCode? countryCode) {
                              final String? code = countryCode?.dialCode;
                              if (code != null) {
                                setState(() {
                                  _selectedCountryCode = code;
                                });
                              }
                            },
                          ),
                          Expanded(
                            child: TextFormField(
                              autofocus: false,
                              controller: _phoneNumberController,
                              decoration: const InputDecoration(
                                labelText: 'Phone number',
                                counterText: '',
                              ),
                              keyboardType: TextInputType
                                  .phone, // This will show only number pad
                              onTapOutside: (_) =>
                                  FocusScope.of(context).unfocus(),
                              validator: _validatePhone,
                              maxLength: Helper.kPhoneNumberTextFieldMaxLength(
                                  _selectedCountryCode),
                              inputFormatters: [
                                FilteringTextInputFormatter
                                    .digitsOnly, // Allow only digits
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16.0),
                      // Row(
                      // children: [
                      // Radio(
                      //   value: (_selectedPlatform == OTPPlatform.email) ? 0 : 1,
                      //   groupValue: 0,
                      //   fillColor: WidgetStateProperty.all(CustomColors.goldenColor),
                      //   onChanged: (int? value) {
                      //     setState(() {
                      //       if (value == 1) {
                      //         _selectedPlatform = OTPPlatform.email;
                      //       }
                      //     });
                      //   },
                      // ),
                      // Expanded(
                      //   child:
                      TextFormField(
                        autofocus: false,
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Your Email',
                        ),
                        validator: _validateEmail,
                        onTapOutside: (_) => FocusScope.of(context).unfocus(),
                      ),

                      const SizedBox(height: 70.0),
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
                      const SizedBox(height: 16.0),
                      Center(
                        child: TextButton(
                          onPressed: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => const LoginScreen()),
                            );
                          },
                          child: const Text(
                            "Already have an account? Login",
                            style: TextStyle(color: Colors.black),
                          ),
                        ),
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
    if (!_formKey.currentState!.validate()) {
      // The form is invalid, so we don't proceed with the submission.
      return;
    }

    if (_usernameController.text.isEmpty) {
      Helper.snacker(context, "Full Name is required!");
      return;
    } else if (_phoneNumberController.text.isEmpty) {
      Helper.snacker(context, "Phone number is required!");
      return;
    } else if (_emailController.text.isEmpty) {
      Helper.snacker(context, "Email is required!");
      return;
    } else {
      setState(() => _isLoading = true);
      try {
        final response = await SignUpAPIService.signUp(
          username: _usernameController.text,
          countryCode: _selectedCountryCode,
          phoneNumber: _phoneNumberController.text,
          email: _emailController.text,
        );

        final message = response['message'];
        if (response['status'] == 200) {
          Helper.snacker(context, message);
          final token = response['token'];
          final userId = response['user_id'];
          await Constants.saveToken(token);

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => SignUpOTPScreen(
                username: _usernameController.text,
                otpPlatform: OTPPlatform.email,
                countryCode: _selectedCountryCode,
                phone: _phoneNumberController.text,
                email: _emailController.text,
                token: token,
                userId: userId,
              ),
            ),
          );
        } else {
          Helper.snacker(context, message);
        }
      } on SocketException catch (_) {
        Helper.snacker(context, "No internet connection. Please try again.");
      } catch (error) {
        Helper.snacker(context, "$error");
      } finally {
        setState(() => _isLoading = false);
      }
    }
  }
}
