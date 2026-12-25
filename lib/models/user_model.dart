import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole { athlete, coach }

enum ConsentStatus { waiting, verified, rejected }

class UserModel {
  final String uid;
  final String name;
  final String? email;
  final String? phone;
  final DateTime? dateOfBirth;
  final String ageGroup;
  final String event;
  final String district;
  final String state;
  final UserRole role;
  final ConsentStatus consentStatus;
  final DateTime? consentVerifiedAt;
  final DateTime? consentRejectedAt;
  final int consentResendCount;
  final String language;
  final String videoPrivacy;
  final DateTime? accountDeletedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserModel({
    required this.uid,
    required this.name,
    this.email,
    this.phone,
    this.dateOfBirth,
    required this.ageGroup,
    required this.event,
    required this.district,
    required this.state,
    this.role = UserRole.athlete,
    this.consentStatus = ConsentStatus.waiting,
    this.consentVerifiedAt,
    this.consentRejectedAt,
    this.consentResendCount = 0,
    this.language = 'en',
    this.videoPrivacy = 'private',
    this.accountDeletedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Age group derived from date of birth, never asked at sign-up.
  static String ageGroupFromDob(DateTime dob) {
    final now = DateTime.now();
    final age = now.year - dob.year -
        (now.month < dob.month ||
                (now.month == dob.month && now.day < dob.day)
            ? 1
            : 0);
    if (age < 16) return 'U16';
    if (age < 18) return 'U18';
    return 'Open';
  }

  bool get isUnder18 {
    if (dateOfBirth == null) return false;
    return ageGroupFromDob(dateOfBirth!) == 'U16' ||
        ageGroupFromDob(dateOfBirth!) == 'U18';
  }

  bool get isLocked {
    if (role == UserRole.coach) return false;
    if (!isUnder18) return false;
    return consentStatus != ConsentStatus.verified;
  }

  factory UserModel.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      uid: doc.id,
      name: data['name'] ?? '',
      email: data['email'],
      phone: data['phone'],
      dateOfBirth: data['dateOfBirth'] != null
          ? (data['dateOfBirth'] as Timestamp).toDate()
          : null,
      ageGroup: data['ageGroup'] ?? 'Open',
      event: data['event'] ?? '',
      district: data['district'] ?? '',
      state: data['state'] ?? '',
      role: UserRole.values.firstWhere(
        (e) => e.toString() == 'UserRole.${data['role'] ?? 'athlete'}',
        orElse: () => UserRole.athlete,
      ),
      consentStatus: ConsentStatus.values.firstWhere(
        (e) => e.toString() == 'ConsentStatus.${data['consentStatus'] ?? 'waiting'}',
        orElse: () => ConsentStatus.waiting,
      ),
      consentVerifiedAt: data['consentVerifiedAt'] != null
          ? (data['consentVerifiedAt'] as Timestamp).toDate()
          : null,
      consentRejectedAt: data['consentRejectedAt'] != null
          ? (data['consentRejectedAt'] as Timestamp).toDate()
          : null,
      consentResendCount: data['consentResendCount'] ?? 0,
      language: data['language'] ?? 'en',
      videoPrivacy: data['videoPrivacy'] ?? 'private',
      accountDeletedAt: data['accountDeletedAt'] != null
          ? (data['accountDeletedAt'] as Timestamp).toDate()
          : null,
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      updatedAt: data['updatedAt'] != null
          ? (data['updatedAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'dateOfBirth': dateOfBirth != null
          ? Timestamp.fromDate(dateOfBirth!)
          : null,
      'ageGroup': ageGroup,
      'event': event,
      'district': district,
      'state': state,
      'role': role.toString().split('.').last,
      'consentStatus': consentStatus.toString().split('.').last,
      'consentVerifiedAt': consentVerifiedAt != null
          ? Timestamp.fromDate(consentVerifiedAt!)
          : null,
      'consentRejectedAt': consentRejectedAt != null
          ? Timestamp.fromDate(consentRejectedAt!)
          : null,
      'consentResendCount': consentResendCount,
      'language': language,
      'videoPrivacy': videoPrivacy,
      'accountDeletedAt': accountDeletedAt != null
          ? Timestamp.fromDate(accountDeletedAt!)
          : null,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }
}
