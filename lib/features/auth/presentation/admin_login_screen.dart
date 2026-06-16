import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:go_router/go_router.dart';
import 'package:travel_booking_app/core/services/auth_service.dart';
import 'package:travel_booking_app/core/widgets/custom_text_field.dart';
import 'package:travel_booking_app/core/widgets/glass_panel.dart';
import 'package:travel_booking_app/core/widgets/animations/fade_in_slide.dart';

class AdminLoginScreen extends ConsumerStatefulWidget {
  const AdminLoginScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends ConsumerState<AdminLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _rememberMe = false;
  bool _isLoading = false;
  bool _isGoogleLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    String? error;
    UserCredential? credential;

    try {
      credential = await AuthService.loginWithEmail(
        _emailController.text.trim(),
        _passwordController.text.trim(),
      );
    } catch (e) {
      error = e.toString();
    }

    if (error == null && credential != null) {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(credential.user!.uid)
          .get();
      final role = doc.data()?['role'];
      if (doc.exists && (role == 'admin' || role == 'super_admin')) {
        if (mounted) context.go('/admin-dashboard');
      } else {
        await AuthService.signOut();
        error = 'Access Denied. You are not authorized to access the Admin Portal.';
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
      // For admin portal: Google sign-in ONLY for existing admin accounts
      credential = await AuthService.signInWithGoogle(expectedRole: 'admin');
    } catch (e) {
      error = e.toString();
    }

    if (error == null && credential != null) {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(credential.user!.uid)
          .get();
      final role = doc.data()?['role'];
      if (doc.exists && (role == 'admin' || role == 'super_admin')) {
        if (mounted) context.go('/admin-dashboard');
      } else {
        await AuthService.signOut();
        error = 'Access Denied. Admin accounts must be created by the Super Admin.';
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
                  'Enter your admin email address to receive a password reset link.',
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: resetEmailController,
                  hintText: 'Admin Email Address',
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
                onPressed: isResetting
                    ? null
                    : () async {
                        if (resetEmailController.text.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Please enter an email address'),
                              backgroundColor: Colors.red,
                            ),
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
                                content: Text(
                                  'Password reset link sent successfully.',
                                  style: TextStyle(color: Colors.white),
                                ),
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
                  backgroundColor: Colors.purple.shade700,
                  foregroundColor: Colors.white,
                ),
                child: isResetting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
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
                  image: NetworkImage(
                      'https://images.unsplash.com/photo-1436491865332-7a61a109cc05?q=80&w=2074&auto=format&fit=crop'),
                  fit: BoxFit.cover,
                ),
              ),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [
                      Colors.purple.shade900.withValues(alpha: 0.7),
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
                        child: const Icon(Icons.shield, color: Colors.purple, size: 40),
                      ),
                      const SizedBox(height: 32),
                      const Text('Admin Portal',
                          style: TextStyle(
                              fontSize: 48, fontWeight: FontWeight.bold, color: Colors.white)),
                      const SizedBox(height: 12),
                      const Text('Welcome Back!',
                          style: TextStyle(fontSize: 24, color: Colors.white70)),
                      const SizedBox(height: 40),
                      const Text(
                        'Securely login to access the complete administration panel and manage the entire travel management system.',
                        style: TextStyle(fontSize: 16, color: Colors.white, height: 1.5),
                      ),
                      const SizedBox(height: 48),
                      _buildBenefitItem(Icons.analytics, 'System Overview',
                          'Get real-time insights and analytics'),
                      const SizedBox(height: 24),
                      _buildBenefitItem(Icons.group, 'User Management',
                          'Manage users, agents and customers'),
                      const SizedBox(height: 24),
                      _buildBenefitItem(Icons.inventory, 'Booking Management',
                          'Monitor and manage all bookings'),
                      const SizedBox(height: 24),
                      _buildBenefitItem(Icons.settings, 'System Settings',
                          'Configure system settings and preferences'),
                      const Spacer(),
                      GlassPanel(
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          children: const [
                            Icon(Icons.security, color: Colors.white, size: 32),
                            SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Secure & Protected',
                                      style: TextStyle(
                                          color: Colors.white, fontWeight: FontWeight.bold)),
                                  SizedBox(height: 4),
                                  Text(
                                      'Admin access is restricted. Only authorized personnel can login.',
                                      style: TextStyle(color: Colors.white70, fontSize: 12)),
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

          // Right Panel (Login Form — admin never shows signup)
          Expanded(
            flex: 5,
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
                        BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 20,
                            offset: const Offset(0, 10)),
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
                              decoration: BoxDecoration(
                                  color: Colors.purple.withValues(alpha: 0.1),
                                  shape: BoxShape.circle),
                              child: const Icon(Icons.shield, color: Colors.purple, size: 32),
                            ),
                          ),
                          const SizedBox(height: 24),
                          const Text('Admin Login',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1E293B))),
                          const SizedBox(height: 8),
                          const Text('Authorized Personnel Only',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Color(0xFF64748B))),
                          const SizedBox(height: 12),
                          // Admin-only badge
                          Center(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.purple.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: Colors.purple.withValues(alpha: 0.3)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.lock, color: Colors.purple.shade700, size: 14),
                                  const SizedBox(width: 6),
                                  Text('Admin accounts are created by Super Admin only',
                                      style: TextStyle(
                                          color: Colors.purple.shade700,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w500)),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 32),

                          const Text('Email Address',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          const SizedBox(height: 8),
                          CustomTextField(
                            controller: _emailController,
                            hintText: 'Enter your admin email',
                            prefixIcon: Icons.email_outlined,
                            keyboardType: TextInputType.emailAddress,
                            validator: (v) => v == null || v.isEmpty || !v.contains('@')
                                ? 'Valid email required'
                                : null,
                          ),
                          const SizedBox(height: 20),

                          const Text('Password',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          const SizedBox(height: 8),
                          CustomTextField(
                            controller: _passwordController,
                            hintText: 'Enter your password',
                            prefixIcon: Icons.lock_outline,
                            obscureText: true,
                            onFieldSubmitted: (_) => _submit(),
                            validator: (v) =>
                                v == null || v.length < 6 ? 'Password must be at least 6 characters' : null,
                          ),
                          const SizedBox(height: 16),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Checkbox(
                                    value: _rememberMe,
                                    onChanged: (v) =>
                                        setState(() => _rememberMe = v ?? false),
                                    activeColor: Colors.purple.shade700,
                                  ),
                                  const Text('Remember me',
                                      style: TextStyle(color: Color(0xFF475569))),
                                ],
                              ),
                              TextButton(
                                onPressed: _showForgotPasswordDialog,
                                child: Text('Forgot Password?',
                                    style: TextStyle(color: Colors.purple.shade700)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),

                          SizedBox(
                            height: 50,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _submit,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.purple.shade700,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                              ),
                              child: _isLoading
                                  ? const SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                          color: Colors.white, strokeWidth: 2))
                                  : const Text('Login as Admin',
                                      style: TextStyle(
                                          fontSize: 16, fontWeight: FontWeight.bold)),
                            ),
                          ),

                          const SizedBox(height: 24),
                          Row(
                            children: const [
                              Expanded(child: Divider()),
                              Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 16),
                                  child: Text('or continue with',
                                      style: TextStyle(color: Colors.grey))),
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
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                              ),
                              child: _isGoogleLoading
                                  ? const SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(strokeWidth: 2))
                                  : const Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.g_mobiledata, size: 32, color: Colors.blue),
                                        SizedBox(width: 8),
                                        Text('Continue with Google',
                                            style: TextStyle(
                                                color: Color(0xFF1E293B),
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold)),
                                      ],
                                    ),
                            ),
                          ),

                          const SizedBox(height: 32),
                          // Instead of a signup link, show a contact info
                          Center(
                            child: Text(
                              'Need admin access? Contact your Super Admin.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  color: Colors.grey.shade500, fontSize: 12),
                            ),
                          ),
                        ],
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
          decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1), shape: BoxShape.circle),
          child: Icon(icon, color: Colors.white, size: 24),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 4),
              Text(desc, style: const TextStyle(color: Colors.white70, fontSize: 13)),
            ],
          ),
        ),
      ],
    );
  }
}
