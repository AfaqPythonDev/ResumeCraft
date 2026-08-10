import 'package:uuid/uuid.dart';

class Certification {
  String id;
  String name;
  String issuingOrganization;
  String issueDate;  // ISO yyyy-MM
  String expiryDate; // ISO yyyy-MM
  String credentialUrl;

  Certification({
    String? id,
    this.name = '',
    this.issuingOrganization = '',
    this.issueDate = '',
    this.expiryDate = '',
    this.credentialUrl = '',
  }) : id = id ?? const Uuid().v4();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'issuing_organization': issuingOrganization,
      'issue_date': issueDate,
      'expiry_date': expiryDate,
      'credential_url': credentialUrl,
    };
  }

  factory Certification.fromJson(Map<String, dynamic> json) {
    return Certification(
      id: json['id'] as String?,
      name: json['name'] as String? ?? '',
      issuingOrganization: json['issuing_organization'] as String? ?? json['issuingOrganization'] as String? ?? '',
      issueDate: json['issue_date'] as String? ?? json['issueDate'] as String? ?? '',
      expiryDate: json['expiry_date'] as String? ?? json['expiryDate'] as String? ?? '',
      credentialUrl: json['credential_url'] as String? ?? json['credentialUrl'] as String? ?? '',
    );
  }
}
