class UserProfile {
  final String? uid;
  final String? fullName;
  final String? email;
  final String? phone;
  final int? cetRank;
  final double? cetPercentile;
  final String? category;
  final String? gender;
  final List<String> preferredCities;
  final List<String> preferredBranches;
  final bool onboardingComplete;

  UserProfile({
    this.uid,
    this.fullName,
    this.email,
    this.phone,
    this.cetRank,
    this.cetPercentile,
    this.category,
    this.gender,
    this.preferredCities = const [],
    this.preferredBranches = const [],
    this.onboardingComplete = false,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      uid: json['uid'],
      fullName: json['fullName'],
      email: json['email'],
      phone: json['phone'],
      cetRank: json['cetRank'] is int ? json['cetRank'] : int.tryParse(json['cetRank']?.toString() ?? ''),
      cetPercentile: _parseDouble(json['cetPercentile']),
      category: json['category'] ?? 'OPEN',
      gender: json['gender'],
      preferredCities: List<String>.from(json['preferredCities'] ?? []),
      preferredBranches: List<String>.from(json['preferredBranches'] ?? []),
      onboardingComplete: json['onboardingComplete'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'cetRank': cetRank,
      'cetPercentile': cetPercentile,
      'category': category,
      'gender': gender,
      'preferredCities': preferredCities,
      'preferredBranches': preferredBranches,
      'onboardingComplete': onboardingComplete,
    };
  }

  bool get isProfileComplete =>
      cetRank != null &&
      cetPercentile != null &&
      preferredBranches.isNotEmpty &&
      gender != null;

  UserProfile copyWith({
    String? uid,
    String? fullName,
    String? email,
    String? phone,
    int? cetRank,
    double? cetPercentile,
    String? category,
    String? gender,
    List<String>? preferredCities,
    List<String>? preferredBranches,
    bool? onboardingComplete,
  }) {
    return UserProfile(
      uid: uid ?? this.uid,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      cetRank: cetRank ?? this.cetRank,
      cetPercentile: cetPercentile ?? this.cetPercentile,
      category: category ?? this.category,
      gender: gender ?? this.gender,
      preferredCities: preferredCities ?? this.preferredCities,
      preferredBranches: preferredBranches ?? this.preferredBranches,
      onboardingComplete: onboardingComplete ?? this.onboardingComplete,
    );
  }

  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }
}

