import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:travel_booking_app/core/theme/app_colors.dart';
import 'package:travel_booking_app/core/widgets/custom_text_field.dart';
import 'package:travel_booking_app/core/widgets/primary_button.dart';

class AddAddressScreen extends StatefulWidget {
  const AddAddressScreen({Key? key}) : super(key: key);

  @override
  State<AddAddressScreen> createState() => _AddAddressScreenState();
}

class _AddAddressScreenState extends State<AddAddressScreen> {
  final TextEditingController _pincodeController = TextEditingController(text: '110001');
  final TextEditingController _cityController = TextEditingController(text: 'New Delhi');
  final TextEditingController _address1Controller = TextEditingController(text: 'Connaught Place');
  final TextEditingController _address2Controller = TextEditingController(text: 'Near Palika Bazaar');
  String _state = 'Delhi';

  @override
  Widget build(BuildContext context) {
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
        title: const Text('Add Address', style: TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.bold, fontSize: 18)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            _buildLabel('Pincode'),
            Row(
              children: [
                Expanded(
                  child: CustomTextField(controller: _pincodeController, hintText: 'Pincode', keyboardType: TextInputType.number),
                ),
                const SizedBox(width: 16),
                TextButton(
                  onPressed: () {},
                  child: const Text('Fetch', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                )
              ],
            ),
            const SizedBox(height: 16),

            _buildLabel('State'),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _state,
                  isExpanded: true,
                  icon: const Icon(Icons.keyboard_arrow_down, color: Colors.grey),
                  items: ['Delhi', 'Maharashtra', 'Karnataka', 'Gujarat'].map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value, style: const TextStyle(fontSize: 14, color: Colors.black87)),
                    );
                  }).toList(),
                  onChanged: (newValue) {
                    setState(() {
                      _state = newValue!;
                    });
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),

            _buildLabel('City'),
            CustomTextField(controller: _cityController, hintText: 'City'),
            const SizedBox(height: 16),

            _buildLabel('Address Line 1'),
            CustomTextField(controller: _address1Controller, hintText: 'Address Line 1'),
            const SizedBox(height: 16),

            _buildLabel('Address Line 2 (Optional)'),
            CustomTextField(controller: _address2Controller, hintText: 'Address Line 2'),
            const SizedBox(height: 40),

            PrimaryButton(
              text: 'Save Address',
              onPressed: () {
                context.pop();
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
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
