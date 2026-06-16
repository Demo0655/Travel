import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:go_router/go_router.dart';
import 'package:travel_booking_app/core/services/auth_service.dart';
import 'package:travel_booking_app/core/widgets/custom_text_field.dart';
import 'package:travel_booking_app/core/widgets/glass_panel.dart';
import 'package:travel_booking_app/core/widgets/animations/fade_in_slide.dart';

class PartnerLoginScreen extends ConsumerStatefulWidget {
  const PartnerLoginScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<PartnerLoginScreen> createState() => _PartnerLoginScreenState();
}

class _PartnerLoginScreenState extends ConsumerState<PartnerLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  // Signup-only fields
  final _agencyNameController = TextEditingController();
  final _partnerNameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _stateController = TextEditingController();
  final _cityController = TextEditingController();
  final _pincodeController = TextEditingController();

  bool _isLogin = true;
  bool _rememberMe = false;
  bool _isLoading = false;
  bool _isGoogleLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _agencyNameController.dispose();
    _partnerNameController.dispose();
    _mobileController.dispose();
    _stateController.dispose();
    _cityController.dispose();
    _pincodeController.dispose();
    super.dispose();
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_isLogin && _passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Passwords do not match'), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _isLoading = true);
    String? error;
    UserCredential? credential;

    try {
      if (_isLogin) {
        credential = await AuthService.loginWithEmail(
          _emailController.text.trim(),
          _passwordController.text.trim(),
        );
      } else {
        credential = await AuthService.signUpPartner(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
          partnerName: _partnerNameController.text.trim(),
          agencyName: _agencyNameController.text.trim(),
          mobileNumber: _mobileController.text.trim(),
          state: _stateController.text.trim(),
          city: _cityController.text.trim(),
          pincode: _pincodeController.text.trim(),
        );
      }
    } catch (e) {
      error = e.toString();
    }

    if (error == null && credential != null) {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(credential.user!.uid)
          .get();
      if (doc.exists && doc.data()?['role'] == 'agent') {
        if (mounted) context.go('/agent-dashboard');
      } else {
        await AuthService.signOut();
        error = 'Access Denied. You are not authorized to access the Partner Portal.';
      }
    }

    if (mounted) setState(() => _isLoading = false);
    if (error != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: Colors.red),
      );
    }
  }

  void _googleLogin() async {
    setState(() => _isGoogleLoading = true);
    String? error;
    UserCredential? credential;
    try {
      credential = await AuthService.signInWithGoogle(expectedRole: 'agent');
    } catch (e) {
      error = e.toString();
    }

    if (error == null && credential != null) {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(credential.user!.uid)
          .get();
      if (doc.exists && doc.data()?['role'] == 'agent') {
        if (mounted) context.go('/agent-dashboard');
      } else {
        await AuthService.signOut();
        error = 'Access Denied. You are not authorized to access the Partner Portal.';
      }
    }

    if (mounted) setState(() => _isGoogleLoading = false);
    if (error != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: Colors.red),
      );
    }
  }

  void _showForgotPasswordDialog() {
    final resetEmailController = TextEditingController(text: _emailController.text);
    bool isResetting = false;
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: const Text('Reset Password', style: TextStyle(fontWeight: FontWeight.bold)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Enter your email address to receive a password reset link.',
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: resetEmailController,
                  hintText: 'Email Address',
                  prefixIcon: Icons.email_outlined,
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: isResetting ? null : () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: isResetting ? null : () async {
                  if (resetEmailController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please enter an email address'), backgroundColor: Colors.red),
                    );
                    return;
                  }
                  setModalState(() => isResetting = true);
                  try {
                    await AuthService.sendPasswordResetEmail(resetEmailController.text.trim());
                    if (context.mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Password reset link sent successfully.', style: TextStyle(color: Colors.white)),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }
                  } catch (e) {
                    setModalState(() => isResetting = false);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
                      );
                    }
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange.shade800,
                  foregroundColor: Colors.white,
                ),
                child: isResetting
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Send Reset Link'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Row(
            children: [
          // Left Panel
          Expanded(
            flex: 5,
            child: Container(
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: NetworkImage('https://images.unsplash.com/photo-1507525428034-b723cf961d3e?q=80&w=2073&auto=format&fit=crop'),
                  fit: BoxFit.cover,
                ),
              ),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [
                      Colors.orange.shade900.withValues(alpha: 0.6),
                      Colors.black.withValues(alpha: 0.8),
                    ],
                  ),
                ),
                padding: const EdgeInsets.all(60),
                child: FadeInSlide(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                        child: const Icon(Icons.handshake, color: Colors.orange, size: 40),
                      ),
                      const SizedBox(height: 32),
                      const Text('Partner Portal', style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Colors.white)),
                      const SizedBox(height: 12),
                      Text(_isLogin ? 'Welcome Back!' : 'Join Our Network!', style: const TextStyle(fontSize: 24, color: Colors.white70)),
                      const SizedBox(height: 40),
                      const Text(
                        'Access your dashboard, manage bookings, customers and grow your business with us.',
                        style: TextStyle(fontSize: 16, color: Colors.white, height: 1.5),
                      ),
                      const SizedBox(height: 48),
                      _buildBenefitItem(Icons.assignment, 'Manage Bookings', 'View and manage all your bookings'),
                      const SizedBox(height: 24),
                      _buildBenefitItem(Icons.people, 'Earn Commissions', 'Track earnings and commissions'),
                      const SizedBox(height: 24),
                      _buildBenefitItem(Icons.trending_up, 'Grow Your Business', 'Expand your network and income'),
                      const Spacer(),
                      GlassPanel(
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          children: const [
                            Icon(Icons.shield, color: Colors.white, size: 32),
                            SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Secure & Trusted Platform', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                  SizedBox(height: 4),
                                  Text('Your data is protected with enterprise-grade security and encryption.', style: TextStyle(color: Colors.white70, fontSize: 12)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Right Panel (Form)
          Expanded(
            flex: 5,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 500),
                  child: FadeInSlide(
                    delay: const Duration(milliseconds: 200),
                    child: Container(
                      padding: const EdgeInsets.all(48),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 20, offset: const Offset(0, 10)),
                        ],
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Center(
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(color: Colors.orange.withValues(alpha: 0.1), shape: BoxShape.circle),
                                child: Icon(_isLogin ? Icons.handshake : Icons.business_center, color: Colors.orange, size: 32),
                              ),
                            ),
                            const SizedBox(height: 24),
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 300),
                              child: Text(
                                _isLogin ? 'Partner Login' : 'Partner Registration',
                                key: ValueKey(_isLogin),
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                              ),
                            ),
                            const SizedBox(height: 8),
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 300),
                              child: Text(
                                _isLogin ? 'Login to access your Partner Portal' : 'Register to join our partner network',
                                key: ValueKey('sub_$_isLogin'),
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: Color(0xFF64748B)),
                              ),
                            ),
                            const SizedBox(height: 32),

                            // Signup-only fields
                            AnimatedSize(
                              duration: const Duration(milliseconds: 350),
                              alignment: Alignment.topCenter,
                              curve: Curves.easeInOut,
                              child: !_isLogin
                                  ? Column(
                                      crossAxisAlignment: CrossAxisAlignment.stretch,
                                      children: [
                                        const Text('Agency Name', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                        const SizedBox(height: 8),
                                        CustomTextField(
                                          controller: _agencyNameController,
                                          hintText: 'Enter your agency/company name',
                                          prefixIcon: Icons.business,
                                          validator: (v) => !_isLogin && (v == null || v.isEmpty) ? 'Agency name is required' : null,
                                        ),
                                        const SizedBox(height: 20),
                                        const Text('Your Name', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                        const SizedBox(height: 8),
                                        CustomTextField(
                                          controller: _partnerNameController,
                                          hintText: 'Enter your full name',
                                          prefixIcon: Icons.person_outline,
                                          validator: (v) => !_isLogin && (v == null || v.isEmpty) ? 'Name is required' : null,
                                        ),
                                        const SizedBox(height: 20),
                                        const Text('Mobile Number', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                        const SizedBox(height: 8),
                                        CustomTextField(
                                          controller: _mobileController,
                                          hintText: 'Enter your mobile number',
                                          prefixIcon: Icons.phone_outlined,
                                          keyboardType: TextInputType.phone,
                                          validator: (v) => !_isLogin && (v == null || v.isEmpty) ? 'Mobile is required' : null,
                                        ),
                                        const SizedBox(height: 20),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                                children: [
                                                  const Text('State', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                                  const SizedBox(height: 8),
                                                  CustomTextField(
                                                    controller: _stateController,
                                                    hintText: 'State',
                                                    prefixIcon: Icons.map_outlined,
                                                    validator: (v) => !_isLogin && (v == null || v.isEmpty) ? 'Required' : null,
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                                children: [
                                                  const Text('City', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                                  const SizedBox(height: 8),
                                                  CustomTextField(
                                                    controller: _cityController,
                                                    hintText: 'City',
                                                    prefixIcon: Icons.location_city,
                                                    validator: (v) => !_isLogin && (v == null || v.isEmpty) ? 'Required' : null,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 20),
                                        const Text('Pincode', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                        const SizedBox(height: 8),
                                        CustomTextField(
                                          controller: _pincodeController,
                                          hintText: 'Enter pincode',
                                          prefixIcon: Icons.pin_drop_outlined,
                                          keyboardType: TextInputType.number,
                                          validator: (v) => !_isLogin && (v == null || v.isEmpty) ? 'Pincode is required' : null,
                                        ),
                                        const SizedBox(height: 20),
                                      ],
                                    )
                                  : const SizedBox.shrink(),
                            ),

                            const Text('Email Address', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                            const SizedBox(height: 8),
                            CustomTextField(
                              controller: _emailController,
                              hintText: 'Enter your email address',
                              prefixIcon: Icons.email_outlined,
                              keyboardType: TextInputType.emailAddress,
                              validator: (v) => v == null || v.isEmpty || !v.contains('@') ? 'Valid email required' : null,
                            ),
                            const SizedBox(height: 20),

                            const Text('Password', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                            const SizedBox(height: 8),
                            CustomTextField(
                              controller: _passwordController,
                              hintText: 'Enter your password',
                              prefixIcon: Icons.lock_outline,
                              obscureText: true,
                              onFieldSubmitted: _isLogin ? (_) => _submit() : null,
                              validator: (v) => v == null || v.length < 6 ? 'Password must be at least 6 characters' : null,
                            ),
                            const SizedBox(height: 16),

                            // Confirm password for signup
                            AnimatedSize(
                              duration: const Duration(milliseconds: 350),
                              alignment: Alignment.topCenter,
                              child: !_isLogin
                                  ? Column(
                                      crossAxisAlignment: CrossAxisAlignment.stretch,
                                      children: [
                                        const Text('Confirm Password', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                        const SizedBox(height: 8),
                                        CustomTextField(
                                          controller: _confirmPasswordController,
                                          hintText: 'Re-enter your password',
                                          prefixIcon: Icons.lock_outline,
                                          obscureText: true,
                                          onFieldSubmitted: (_) => _submit(),
                                          validator: (v) => !_isLogin && v != _passwordController.text ? 'Passwords do not match' : null,
                                        ),
                                        const SizedBox(height: 16),
                                      ],
                                    )
                                  : const SizedBox.shrink(),
                            ),

                            AnimatedSize(
                              duration: const Duration(milliseconds: 300),
                              child: _isLogin
                                  ? Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          children: [
                                            Checkbox(
                                              value: _rememberMe,
                                              onChanged: (v) => setState(() => _rememberMe = v ?? false),
                                              activeColor: Colors.orange.shade800,
                                            ),
                                            const Text('Remember me', style: TextStyle(color: Color(0xFF475569))),
                                          ],
                                        ),
                                        TextButton(
                                          onPressed: _showForgotPasswordDialog,
                                          child: const Text('Forgot Password?', style: TextStyle(color: Colors.orange)),
                                        ),
                                      ],
                                    )
                                  : const SizedBox(height: 8),
                            ),
                            const SizedBox(height: 24),

                            SizedBox(
                              height: 50,
                              child: ElevatedButton(
                                onPressed: _isLoading ? null : _submit,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.orange.shade800,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                child: _isLoading
                                    ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                    : Text(_isLogin ? 'Login as Partner' : 'Register as Partner', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                              ),
                            ),

                            const SizedBox(height: 24),
                            Row(
                              children: const [
                                Expanded(child: Divider()),
                                Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('or continue with', style: TextStyle(color: Colors.grey))),
                                Expanded(child: Divider()),
                              ],
                            ),
                            const SizedBox(height: 24),

                            SizedBox(
                              height: 50,
                              child: OutlinedButton(
                                onPressed: _isGoogleLoading ? null : _googleLogin,
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(color: Colors.grey.shade300),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                child: _isGoogleLoading
                                    ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
                                    : const Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(Icons.g_mobiledata, size: 32, color: Colors.blue),
                                          SizedBox(width: 8),
                                          Text('Continue with Google', style: TextStyle(color: Color(0xFF1E293B), fontSize: 16, fontWeight: FontWeight.bold)),
                                        ],
                                      ),
                              ),
                            ),

                            const SizedBox(height: 32),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(_isLogin ? 'New Partner? ' : 'Already have an account? ', style: const TextStyle(color: Color(0xFF64748B))),
                                GestureDetector(
                                  onTap: () => setState(() => _isLogin = !_isLogin),
                                  child: Text(
                                    _isLogin ? 'Register Now' : 'Login',
                                    style: TextStyle(color: Colors.orange.shade800, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ),
            ),
          ),
          ),
          ],
        ),
          Positioned(
            top: 24,
            left: 24,
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white, size: 28),
              onPressed: () => context.go('/web-portal'),
              tooltip: 'Back to Home',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBenefitItem(IconData icon, String title, String desc) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.1), shape: BoxShape.circle),
          child: Icon(icon, color: Colors.white, size: 24),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 4),
              Text(desc, style: const TextStyle(color: Colors.white70, fontSize: 13)),
            ],
          ),
        ),
      ],
    );
  }
}
