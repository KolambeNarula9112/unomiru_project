// ignore_for_file: use_build_context_synchronously
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:pinput/pinput.dart';
import 'package:unomiru/config/colors.dart';
import 'package:unomiru/config/constants.dart';
import 'package:unomiru/config/helper.dart';
import 'package:unomiru/models/account_preference_model.dart';
import 'package:unomiru/services/signup_api_service.dart';
import 'package:unomiru/services/storage_services.dart';
import 'package:unomiru/views/screen/discovery_screen.dart';

class SignUpOTPScreen extends StatefulWidget {
  const SignUpOTPScreen({
    required this.username,
    required this.otpPlatform,
    required this.countryCode,
    required this.phone,
    required this.email,
    required this.token,
    required this.userId,
    super.key,
  });

  final String username;
  final OTPPlatform otpPlatform;
  final String countryCode;
  final String phone;
  final String email;
  final String token;
  final int userId;

  @override
  State<SignUpOTPScreen> createState() => _SignUpOTPScreenState();
}

class _SignUpOTPScreenState extends State<SignUpOTPScreen> {
  final TextEditingController _otpController = TextEditingController();
  bool _isResendButtonEnabled = false;
  bool _isTimerVisible = true;
  Timer? _countdownTimer;
  Duration _remainingTime = const Duration(seconds: 30);
  late String _currentToken;

  @override
  void initState() {
    super.initState();
    _currentToken = widget.token;
    _startCountdownTimer();
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _otpController.dispose();
    super.dispose();
  }

  void _startCountdownTimer({Duration duration = const Duration(seconds: 30)}) {
    _remainingTime = duration;
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingTime.inSeconds > 1) {
        setState(() {
          _remainingTime -= const Duration(seconds: 1);
        });
      } else {
        timer.cancel();
        setState(() {
          _isResendButtonEnabled = true;
          _isTimerVisible = false;
        });
      }
    });
  }

  String _formatTime(Duration duration) {
    final minutes = duration.inMinutes.toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return "$minutes:$seconds";
  }

  Future<void> _submitOTP() async {
    if (_otpController.text.isEmpty) {
      Helper.snacker(context, "Please enter the OTP");
      return;
    } else {
      try {
        final response = await SignUpAPIService.verifyOTP(
          token: widget.token,
          otp: _otpController.text,
        );

        if (response.statusCode == 200) {
          final responseBody = jsonDecode(response.body);

          // Check if the response contains the token
          if (responseBody.containsKey('token')) {
            final String token = responseBody['token'];
            await Constants.saveToken(token);
          }

          StorageServices.setUserData(
            AccountPreferenceModel(
              countryCode: widget.countryCode,
              phoneNumber: widget.phone,
              email: widget.email,
            ),
          );

          Helper.snacker(context, "OTP verified successfully.");
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const DiscoveryScreen()),
            (route) => false,
          );
        } else {
          final message = "${jsonDecode(response.body)['message']}";
          Helper.snacker(context, message);
        }
      } on SocketException catch (_) {
        Helper.snacker(context, "No internet connection. Please try again.");
      } catch (error) {
        debugPrint('Error occurred: $error');
        Helper.snacker(context, "$error");
      }
    }
  }

  Future<void> _resendOTP() async {
    try {
      final response = await SignUpAPIService.resendOTP(
        username: widget.username,
        countryCode: widget.countryCode,
        phoneNumber: widget.phone,
        email: widget.email,
      );

      if (response['success'] != false) {
        Helper.snacker(context, "OTP resent successfully.");

        // Update the token
        setState(() {
          _currentToken = response['token'];
        });

        // Restart the countdown and enable resend button
        setState(() {
          _isResendButtonEnabled = false;
          _isTimerVisible = true;
          _remainingTime = const Duration(seconds: 30);
        });

        _startCountdownTimer();
      } else {
        final message = response['message'];
        Helper.snacker(context, message);
      }
    } catch (error) {
      Helper.snacker(context, "Failed to resend OTP. Please try again.");
    }
  }

  String _buildResendButtonText() {
    if (_isTimerVisible && _remainingTime.inSeconds > 0) {
      return "Resend OTP in ${_remainingTime.inSeconds}s";
    } else {
      return "Resend OTP";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: CustomColors.backgroundColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      backgroundColor: CustomColors.backgroundColor,
      body: SingleChildScrollView(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 4.0),
                Image.asset('assets/logo-without-name.png', height: 70),
                const SizedBox(height: 6.0),
                const Text(
                  "Enter OTP",
                  style: TextStyle(
                    fontSize: 32.0,
                    fontWeight: FontWeight.w500,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 8.0),
                Text(
                  "Enter the OTP sent to your ${(widget.otpPlatform == OTPPlatform.email) ? "email" : "phone number"} \n${(widget.otpPlatform == OTPPlatform.email) ? widget.email : widget.countryCode + widget.phone}!",
                  style: const TextStyle(
                    fontSize: 15.0,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 30.0),
                Pinput(
                  controller: _otpController,
                  pinputAutovalidateMode: PinputAutovalidateMode.onSubmit,
                  showCursor: true,
                  length: 6,
                  onChanged: (value) {
                    // Remove any non-digit characters when the value changes
                    String filteredValue =
                        value.replaceAll(RegExp(r'[^0-9]'), '');
                    if (value != filteredValue) {
                      _otpController.text = filteredValue;
                      _otpController.selection = TextSelection.fromPosition(
                          TextPosition(
                              offset: filteredValue
                                  .length)); // Keep the cursor at the end
                    }
                  },
                  validator: (value) {
                    // Ensure the OTP consists only of digits
                    if (value == null || value.isEmpty) {
                      return 'OTP is required';
                    }
                    if (!RegExp(r'^\d+$').hasMatch(value)) {
                      return 'OTP must be numeric';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20.0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Didn't get the OTP?",
                      style: TextStyle(fontSize: 18.0, color: Colors.black),
                    ),
                    TextButton(
                      onPressed: _isResendButtonEnabled ? _resendOTP : null,
                      child: Text(
                        _buildResendButtonText(),
                        style: TextStyle(
                            color: _isResendButtonEnabled
                                ? Colors.red
                                : Colors.grey,
                            fontSize: 16.0),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20.0),
                ElevatedButton(
                  onPressed: _submitOTP,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: CustomColors.goldenColor,
                    padding: const EdgeInsets.symmetric(vertical: 11.0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                  ),
                  child: const Text(
                    "Sign Up",
                    style: TextStyle(fontSize: 18.0, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 16.0),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
