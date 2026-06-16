import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:travel_booking_app/core/theme/app_colors.dart';

class OtpScreen extends StatefulWidget {
  const OtpScreen({Key? key}) : super(key: key);

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final TextEditingController _otpController = TextEditingController();
  final int _otpLength = 6;
  String _currentOtp = "";

  void _onKeyPress(String value) {
    if (_currentOtp.length < _otpLength) {
      setState(() {
        _currentOtp += value;
        _otpController.text = _currentOtp;
      });
      if (_currentOtp.length == _otpLength) {
        _verifyOtp();
      }
    }
  }

  void _onBackspace() {
    if (_currentOtp.isNotEmpty) {
      setState(() {
        _currentOtp = _currentOtp.substring(0, _currentOtp.length - 1);
        _otpController.text = _currentOtp;
      });
    }
  }

  void _verifyOtp() {
    // Implement OTP verification logic
    context.go('/dashboard');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    Container(
                      height: 140,
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        image: DecorationImage(
                          image: NetworkImage('https://cdn3d.iconscout.com/3d/premium/thumb/travel-bag-with-airplane-4995964-4168864.png'),
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    
                    const Text(
                      'OTP Verification',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Enter the 6 digit code sent to\n+91 98765 43210',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, color: Color(0xFF64748B), height: 1.5),
                    ),
                    const SizedBox(height: 40),

                    // Custom OTP Input Fields
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(_otpLength, (index) {
                        return _buildOtpBox(index);
                      }),
                    ),
                    
                    const SizedBox(height: 40),
                    
                    const Text.rich(
                      TextSpan(
                        text: 'Resend OTP in ',
                        style: TextStyle(color: Color(0xFF64748B), fontSize: 14),
                        children: [
                          TextSpan(
                            text: '00:25',
                            style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Custom Number Pad
            Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: Color(0xFFF8FAFC),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(32),
                  topRight: Radius.circular(32),
                ),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildKeypadButton('1'),
                      _buildKeypadButton('2'),
                      _buildKeypadButton('3'),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildKeypadButton('4'),
                      _buildKeypadButton('5'),
                      _buildKeypadButton('6'),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildKeypadButton('7'),
                      _buildKeypadButton('8'),
                      _buildKeypadButton('9'),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      const SizedBox(width: 60), // Spacer
                      _buildKeypadButton('0'),
                      _buildKeypadButton('<', isBackspace: true),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOtpBox(int index) {
    bool isFilled = index < _currentOtp.length;
    bool isCurrent = index == _currentOtp.length;

    return Container(
      width: 45,
      height: 55,
      decoration: BoxDecoration(
        color: isFilled ? Colors.white : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isCurrent ? AppColors.primary : (isFilled ? AppColors.primary.withOpacity(0.5) : Colors.transparent),
          width: isCurrent ? 2 : 1,
        ),
        boxShadow: isCurrent
            ? [BoxShadow(color: AppColors.primary.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, 4))]
            : [],
      ),
      child: Center(
        child: Text(
          isFilled ? _currentOtp[index] : '',
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
        ),
      ),
    );
  }

  Widget _buildKeypadButton(String label, {bool isBackspace = false}) {
    return GestureDetector(
      onTap: () {
        if (isBackspace) {
          _onBackspace();
        } else {
          _onKeyPress(label);
        }
      },
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Center(
          child: isBackspace
              ? const Icon(Icons.backspace_outlined, color: Color(0xFF1E293B))
              : Text(
                  label,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: Color(0xFF1E293B)),
                ),
        ),
      ),
    );
  }
}
