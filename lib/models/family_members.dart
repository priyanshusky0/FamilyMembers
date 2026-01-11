class FamilyMember {
  final String id;
  final String fullName;
  final String relation;
  final DateTime dateOfBirth;
  final String gender;
  final String? bloodGroup;
  final List<String> knownAllergies;
  final List<String> chronicConditions;
  final String? emergencyContact;
  final String? healthId;
  final String? insuranceName;
  final String? tpaName;
  final DateTime dateAdded;
  final String phoneNumber;
  final String inviteCode;
  final bool isInvitePending;

  FamilyMember({
    required this.id,
    required this.fullName,
    required this.relation,
    required this.dateOfBirth,
    required this.gender,
    this.bloodGroup,
    this.knownAllergies = const [],
    this.chronicConditions = const [],
    this.emergencyContact,
    this.healthId,
    this.insuranceName,
    this.tpaName,
    required this.dateAdded,
    required this.phoneNumber,
    required this.inviteCode,
    this.isInvitePending = true,
  });

  int get age {
    final now = DateTime.now();
    int age = now.year - dateOfBirth.year;
    if (now.month < dateOfBirth.month ||
        (now.month == dateOfBirth.month && now.day < dateOfBirth.day)) {
      age--;
    }
    return age;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'relation': relation,
      'dateOfBirth': dateOfBirth.toIso8601String(),
      'gender': gender,
      'bloodGroup': bloodGroup,
      'knownAllergies': knownAllergies,
      'chronicConditions': chronicConditions,
      'emergencyContact': emergencyContact,
      'healthId': healthId,
      'insuranceName': insuranceName,
      'tpaName': tpaName,
      'dateAdded': dateAdded.toIso8601String(),
      'phoneNumber': phoneNumber,
      'inviteCode': inviteCode,
    };
  }

  factory FamilyMember.fromJson(Map<String, dynamic> json) {
    return FamilyMember(
      id: json['id'],
      fullName: json['fullName'],
      relation: json['relation'],
      dateOfBirth: DateTime.parse(json['dateOfBirth']),
      gender: json['gender'],
      bloodGroup: json['bloodGroup'],
      knownAllergies: List<String>.from(json['knownAllergies'] ?? []),
      chronicConditions: List<String>.from(json['chronicConditions'] ?? []),
      emergencyContact: json['emergencyContact'],
      healthId: json['healthId'],
      insuranceName: json['insuranceName'],
      tpaName: json['tpaName'],
      dateAdded: DateTime.parse(json['dateAdded']),
      phoneNumber: json['phoneNumber'] ?? '',
      inviteCode: json['inviteCode'] ?? '',
    );
  }
}