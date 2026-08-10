class UserProfile {
  String fullName;
  String jobTitle;
  String email;
  String phone;
  String cityCountry;
  String linkedIn;
  String website;
  String summary;
  String photoUrl;

  UserProfile({
    this.fullName = '',
    this.jobTitle = '',
    this.email = '',
    this.phone = '',
    this.cityCountry = '',
    this.linkedIn = '',
    this.website = '',
    this.summary = '',
    this.photoUrl = '',
  });

  Map<String, dynamic> toJson() {
    return {
      'full_name': fullName,
      'job_title': jobTitle,
      'email': email,
      'phone': phone,
      'address': cityCountry,
      'linkedin': linkedIn,
      'website': website,
      'summary': summary,
      'photo_url': photoUrl,
    };
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      fullName: json['full_name'] as String? ?? json['fullName'] as String? ?? '',
      jobTitle: json['job_title'] as String? ?? json['jobTitle'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      cityCountry: json['address'] as String? ?? json['cityCountry'] as String? ?? '',
      linkedIn: json['linkedin'] as String? ?? json['linkedIn'] as String? ?? '',
      website: json['website'] as String? ?? '',
      summary: json['summary'] as String? ?? '',
      photoUrl: json['photo_url'] as String? ?? json['photoUrl'] as String? ?? '',
    );
  }

  UserProfile copyWith({
    String? fullName,
    String? jobTitle,
    String? email,
    String? phone,
    String? cityCountry,
    String? linkedIn,
    String? website,
    String? summary,
    String? photoUrl,
  }) {
    return UserProfile(
      fullName: fullName ?? this.fullName,
      jobTitle: jobTitle ?? this.jobTitle,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      cityCountry: cityCountry ?? this.cityCountry,
      linkedIn: linkedIn ?? this.linkedIn,
      website: website ?? this.website,
      summary: summary ?? this.summary,
      photoUrl: photoUrl ?? this.photoUrl,
    );
  }
}
