import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:travel_booking_app/core/theme/app_colors.dart';
import 'package:travel_booking_app/core/widgets/custom_text_field.dart';
import 'package:travel_booking_app/core/widgets/primary_button.dart';
import 'package:travel_booking_app/features/profile/data/models/customer_model.dart';
import 'package:travel_booking_app/features/profile/data/providers/customer_provider.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
  String _gender = 'Male';
  String _profilePhotoUrl = '';
  
  bool _isInitialized = false;
  bool _isSaving = false;
  bool _isUploadingImage = false;

  final ImagePicker _picker = ImagePicker();
  final cloudinary = CloudinaryPublic('dszifueob', 'travel_booking_app', cache: false);

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _dobController.dispose();
    super.dispose();
  }

  void _initializeData(CustomerModel? customer) {
    if (customer == null || _isInitialized) return;
    
    _nameController.text = customer.fullName;
    _phoneController.text = customer.mobileNumber;
    _emailController.text = customer.email;
    _dobController.text = customer.dob;
    _profilePhotoUrl = customer.profilePhoto;
    
    if (customer.gender.isNotEmpty && ['Male', 'Female', 'Other'].contains(customer.gender)) {
      _gender = customer.gender;
    }
    
    _isInitialized = true;
  }

  Future<void> _pickAndUploadImage() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
      if (image == null) return;

      setState(() => _isUploadingImage = true);

      // Upload to Cloudinary
      CloudinaryResponse response = await cloudinary.uploadFile(
        CloudinaryFile.fromFile(image.path, resourceType: CloudinaryResourceType.Image),
      );

      setState(() {
        _profilePhotoUrl = response.secureUrl;
        _isUploadingImage = false;
      });
      
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Image uploaded successfully!')));
    } catch (e) {
      setState(() => _isUploadingImage = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Upload failed: Ensure Cloudinary credentials are valid. Error: $e')));
    }
  }

  Future<void> _saveProfile(CustomerModel currentCustomer) async {
    setState(() => _isSaving = true);
    
    try {
      // Create updated model using the controllers
      final updatedModel = currentCustomer.copyWith(
        fullName: _nameController.text.trim(),
        mobileNumber: _phoneController.text.trim(),
        email: _emailController.text.trim(),
        dob: _dobController.text.trim(),
        gender: _gender,
        profilePhoto: _profilePhotoUrl,
      );

      // Call the provider utility to save and calculate percentage
      await updateCustomerProfile(updatedModel);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile saved successfully!')));
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to save: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final customerAsyncValue = ref.watch(customerProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () => context.pop(),
        ),
        title: const Text('Edit Profile', style: TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.bold, fontSize: 18)),
      ),
      body: customerAsyncValue.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
        data: (customer) {
          if (customer == null) {
            return const Center(child: Text('Profile data not found. Please log in again.'));
          }

          // Safe initialization during build phase
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _initializeData(customer);
          });

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                Center(
                  child: Column(
                    children: [
                      Stack(
                        children: [
                          Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: AppColors.primary, width: 2),
                              color: Colors.grey.shade200,
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(50),
                              child: _isUploadingImage 
                                ? const Center(child: CircularProgressIndicator())
                                : _profilePhotoUrl.isNotEmpty
                                  ? CachedNetworkImage(
                                      imageUrl: _profilePhotoUrl,
                                      fit: BoxFit.cover,
                                      placeholder: (context, url) => const Icon(Icons.person, color: Colors.grey, size: 50),
                                      errorWidget: (context, url, error) => const Icon(Icons.error),
                                    )
                                  : const Icon(Icons.person, color: Colors.grey, size: 50),
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: GestureDetector(
                              onTap: _isUploadingImage ? null : _pickAndUploadImage,
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: const BoxDecoration(
                                  color: AppColors.primary,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.camera_alt, color: Colors.white, size: 16),
                              ),
                            ),
                          )
                        ],
                      ),
                      const SizedBox(height: 12),
                      GestureDetector(
                        onTap: _isUploadingImage ? null : _pickAndUploadImage,
                        child: Text(
                          _isUploadingImage ? 'Uploading...' : 'Change Photo', 
                          style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 14)
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                _buildLabel('Full Name'),
                CustomTextField(controller: _nameController, hintText: 'Full Name'),
                const SizedBox(height: 16),

                _buildLabel('Mobile Number'),
                CustomTextField(controller: _phoneController, hintText: 'Mobile Number', keyboardType: TextInputType.phone),
                const SizedBox(height: 16),

                _buildLabel('Email Address'),
                CustomTextField(
                  controller: _emailController, 
                  hintText: 'Email Address', 
                  keyboardType: TextInputType.emailAddress,
                  // Email shouldn't generally be editable here without Firebase re-auth, but allowing for now.
                ),
                const SizedBox(height: 16),

                _buildLabel('Date of Birth'),
                CustomTextField(controller: _dobController, hintText: 'Date of Birth (e.g., 15 May 1995)', suffixIcon: const Icon(Icons.calendar_today_outlined, color: Colors.grey)),
                const SizedBox(height: 16),

                _buildLabel('Gender'),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _gender,
                      isExpanded: true,
                      icon: const Icon(Icons.keyboard_arrow_down, color: Colors.grey),
                      items: ['Male', 'Female', 'Other'].map((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(value, style: const TextStyle(fontSize: 14, color: Colors.black87)),
                        );
                      }).toList(),
                      onChanged: (newValue) {
                        setState(() {
                          _gender = newValue!;
                        });
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 40),
                PrimaryButton(
                  text: _isSaving ? 'Saving...' : 'Save Changes',
                  onPressed: _isSaving ? () {} : () => _saveProfile(customer),
                ),
                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, left: 4.0),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(text, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
      ),
    );
  }
}
