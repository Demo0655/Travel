/// Single Source of Truth model for customer data.
/// Plain Dart class — no code generation required.
class CustomerModel {
  final String uid;
  final String fullName;
  final String mobileNumber;
  final String email;
  final String profilePhoto;
  final String dob;
  final String gender;
  final String pincode;
  final String state;
  final String city;
  final String addressLine1;
  final String addressLine2;
  final String alternateMobile;
  final String emergencyContact;
  final String agentId;
  final String role;
  final String status;
  final int profileCompletion;

  const CustomerModel({
    required this.uid,
    this.fullName = '',
    this.mobileNumber = '',
    this.email = '',
    this.profilePhoto = '',
    this.dob = '',
    this.gender = '',
    this.pincode = '',
    this.state = '',
    this.city = '',
    this.addressLine1 = '',
    this.addressLine2 = '',
    this.alternateMobile = '',
    this.emergencyContact = '',
    this.agentId = '',
    this.role = 'customer',
    this.status = 'active',
    this.profileCompletion = 0,
  });

  factory CustomerModel.fromJson(Map<String, dynamic> json) {
    return CustomerModel(
      uid: json['uid'] as String? ?? '',
      fullName: json['fullName'] as String? ?? '',
      mobileNumber: json['mobileNumber'] as String? ?? '',
      email: json['email'] as String? ?? '',
      profilePhoto: json['profilePhoto'] as String? ?? '',
      dob: json['dob'] as String? ?? '',
      gender: json['gender'] as String? ?? '',
      pincode: json['pincode'] as String? ?? '',
      state: json['state'] as String? ?? '',
      city: json['city'] as String? ?? '',
      addressLine1: json['addressLine1'] as String? ?? '',
      addressLine2: json['addressLine2'] as String? ?? '',
      alternateMobile: json['alternateMobile'] as String? ?? '',
      emergencyContact: json['emergencyContact'] as String? ?? '',
      agentId: json['agentId'] as String? ?? '',
      role: json['role'] as String? ?? 'customer',
      status: json['status'] as String? ?? 'active',
      profileCompletion: json['profileCompletion'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'fullName': fullName,
      'mobileNumber': mobileNumber,
      'email': email,
      'profilePhoto': profilePhoto,
      'dob': dob,
      'gender': gender,
      'pincode': pincode,
      'state': state,
      'city': city,
      'addressLine1': addressLine1,
      'addressLine2': addressLine2,
      'alternateMobile': alternateMobile,
      'emergencyContact': emergencyContact,
      'agentId': agentId,
      'role': role,
      'status': status,
      'profileCompletion': profileCompletion,
    };
  }

  /// Dynamically calculates profile completion percentage based on 10 specific fields.
  /// Each non-empty field contributes 10% to the total.
  int get calculateProfileCompletion {
    int score = 0;
    if (profilePhoto.isNotEmpty) score += 10;
    if (fullName.isNotEmpty) score += 10;
    if (mobileNumber.isNotEmpty) score += 10;
    if (email.isNotEmpty) score += 10;
    if (dob.isNotEmpty) score += 10;
    if (gender.isNotEmpty) score += 10;
    if (pincode.isNotEmpty) score += 10;
    if (addressLine1.isNotEmpty) score += 10;
    if (city.isNotEmpty) score += 10;
    if (state.isNotEmpty) score += 10;
    return score;
  }

  CustomerModel copyWith({
    String? uid,
    String? fullName,
    String? mobileNumber,
    String? email,
    String? profilePhoto,
    String? dob,
    String? gender,
    String? pincode,
    String? state,
    String? city,
    String? addressLine1,
    String? addressLine2,
    String? alternateMobile,
    String? emergencyContact,
    String? agentId,
    String? role,
    String? status,
    int? profileCompletion,
  }) {
    return CustomerModel(
      uid: uid ?? this.uid,
      fullName: fullName ?? this.fullName,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      email: email ?? this.email,
      profilePhoto: profilePhoto ?? this.profilePhoto,
      dob: dob ?? this.dob,
      gender: gender ?? this.gender,
      pincode: pincode ?? this.pincode,
      state: state ?? this.state,
      city: city ?? this.city,
      addressLine1: addressLine1 ?? this.addressLine1,
      addressLine2: addressLine2 ?? this.addressLine2,
      alternateMobile: alternateMobile ?? this.alternateMobile,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      agentId: agentId ?? this.agentId,
      role: role ?? this.role,
      status: status ?? this.status,
      profileCompletion: profileCompletion ?? this.profileCompletion,
    );
  }

  /// Calculates profile completion % dynamically from field values.
  int calculateCompletion() {
    int score = 0;
    if (profilePhoto.isNotEmpty) score += 10;
    if (fullName.isNotEmpty) score += 10;
    if (mobileNumber.isNotEmpty) score += 10;
    if (email.isNotEmpty) score += 10;
    if (dob.isNotEmpty) score += 10;
    if (gender.isNotEmpty) score += 10;
    if (pincode.isNotEmpty && state.isNotEmpty && city.isNotEmpty && addressLine1.isNotEmpty) {
      score += 20;
    }
    if (emergencyContact.isNotEmpty) score += 10;
    // KYC Documents: reserved 10% — will be activated when documents are uploaded
    return score;
  }
}
