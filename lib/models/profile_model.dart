class UserProfile {
  final String? fullName;
  final String? address;
  final DateTime? dateOfBirth;
  final String? gender;
  final String? email;

  UserProfile({
    this.fullName,
    this.address,
    this.dateOfBirth,
    this.gender,
    this.email,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      fullName: json['FullName'] as String?,
      address: json['Address'] as String?,
      email: json['Email'] as String?,
      gender: json['Gender'] as String?,
      dateOfBirth: json['DateOfBirth'] != null
          ? DateTime.tryParse(json['DateOfBirth'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'FullName': fullName,
      'Address': address,
      'DateOfBirth': dateOfBirth?.toIso8601String(),
      'Gender': gender,
      'Email': email,
    };
  }
}
