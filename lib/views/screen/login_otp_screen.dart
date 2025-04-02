import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:pinput/pinput.dart';
import 'package:unomiru/config/colors.dart';
import 'package:unomiru/config/constants.dart';
import 'package:unomiru/config/helper.dart';
import 'package:unomiru/models/account_preference_model.dart';
import 'package:unomiru/services/login_api_service.dart';
import 'package:unomiru/services/storage_services.dart';
import 'package:unomiru/views/widgets/bottombar_widget.dart';

class LoginOtpScreen extends StatefulWidget {
  const LoginOtpScreen({
    required this.otpPlatform,
    required this.countryCode,
    required this.phone,
    required this.email,
    required this.initialToken,
    super.key,
  });

  final OTPPlatform otpPlatform;
  final String countryCode;
  final String phone;
  final String email;
  final String initialToken;

  @override
  State<LoginOtpScreen> createState() => _LoginOtpScreenState();
}

class _LoginOtpScreenState extends State<LoginOtpScreen> {
  final TextEditingController _otpController = TextEditingController();
  bool _isResendButtonEnabled = false;
  bool _isTimerVisible = true;
  Timer? _resendButtonTimer;
  late String _currentToken;
  Timer? _countdownTimer;
  Duration _remainingTime = const Duration(seconds: 30);

  @override
  void initState() {
    super.initState();
    _currentToken = widget.initialToken;
    _startResendButtonTimer();
    _startCountdownTimer();
  }

  @override
  void dispose() {
    _resendButtonTimer?.cancel();
    _otpController.dispose();
    _countdownTimer?.cancel();
    super.dispose();
  }

  void _startResendButtonTimer(
      {Duration duration = const Duration(seconds: 30)}) {
    _resendButtonTimer?.cancel();
    _resendButtonTimer = Timer(duration, () {
      if (mounted) {
        setState(() {
          _isResendButtonEnabled = true;
        });
      }
    });
  }

  void _startCountdownTimer({Duration duration = const Duration(seconds: 30)}) {
    _countdownTimer?.cancel();
    _remainingTime = duration;

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingTime.inSeconds > 1) {
        setState(() {
          _remainingTime -= const Duration(seconds: 1);
        });
      } else {
        timer.cancel();
        setState(() {
          _remainingTime = const Duration(seconds: 0);
          _isResendButtonEnabled = true;
          _isTimerVisible = false;
        });
      }
    });
  }

  String _buildResendButtonText() {
    if (_isTimerVisible && _remainingTime.inSeconds > 0) {
      return "Resend OTP in ${_remainingTime.inSeconds}s";
    } else {
      return "Resend OTP";
    }
  }

  // Submit OTP
  Future<void> _submitOTP() async {
    if (_otpController.text.isEmpty) {
      Helper.snacker(context, "Please enter the OTP");
      return;
    } else {
      try {
        final response = await LoginAPIService.verifyOTP(
          token: _currentToken,
          otp: _otpController.text,
        );

        if (response.statusCode == 200) {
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
            MaterialPageRoute(builder: (context) => const BottomBar()),
            (route) => false,
          );
        } else {
          final message = "${jsonDecode(response.body)['message']}";
          Helper.snacker(context, message);
        }
      } on SocketException catch (_) {
        Helper.snacker(context, "No internet connection. Please try again.");
      } catch (error) {
        Helper.snacker(context, "$error");
      }
    }
  }

  // Resend OTP logic
  Future<void> _resendOTP() async {
    final response = await LoginAPIService.resendOTP(email: widget.email);

    if (response['status'] == 200) {
      _countdownTimer?.cancel();
      _resendButtonTimer?.cancel();

      setState(() {
        _currentToken = response['token'];
        _isResendButtonEnabled = false;
        _isTimerVisible = true;
        _remainingTime = const Duration(minutes: 30);
      });

      // Restart the countdown and resend button timers
      _startCountdownTimer(duration: const Duration(seconds: 30));
      _startResendButtonTimer(duration: const Duration(seconds: 30));
    } else {
      Helper.snacker(context, response['message'] ?? "An error occurred.");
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
                    String filteredValue =
                        value.replaceAll(RegExp(r'[^0-9]'), '');
                    if (value != filteredValue) {
                      _otpController.text = filteredValue;
                      _otpController.selection = TextSelection.fromPosition(
                          TextPosition(offset: filteredValue.length));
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
                    "Login",
                    style: TextStyle(fontSize: 18.0, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
