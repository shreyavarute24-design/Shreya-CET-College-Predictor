class College {
  final String? collegeCode;
  final String? collegeName;
  final String? city;
  final String? type;
  final double? historicalCutoff;
  final String? branch;
  final String? branchCode;
  final String? quotaCategory;
  final int? rank;
  final double? closeness;
  final String? url;

  College({
    this.collegeCode,
    this.collegeName,
    this.city,
    this.type,
    this.historicalCutoff,
    this.branch,
    this.branchCode,
    this.quotaCategory,
    this.rank,
    this.closeness,
    this.url,
  });

  factory College.fromJson(Map<String, dynamic> json) {
    return College(
      // Backend sends 'College Code' (capital) from directory
      // and 'college_code' (snake) from predictions
      collegeCode: (json['College Code']
          ?? json['college_code']
          ?? json['collegeCode']
          ?? json['code']
          ?? json['id'])
          ?.toString(),

      // Backend sends 'College Name' (capital) from directory
      // and 'college_name' (snake) from predictions
      collegeName: (json['College Name']
          ?? json['college_name']
          ?? json['collegeName']
          ?? json['name'])
          ?.toString(),

      // Backend sends 'City' (capital) from directory
      city: (json['City']
          ?? json['city']
          ?? json['location'])
          ?.toString(),

      // Backend sends 'type' (lowercase)
      type: (json['type']
          ?? json['Type']
          ?? json['college_type'])
          ?.toString(),

      // Backend sends 'historical_cutoff' (snake_case float)
      historicalCutoff: _parseDouble(
          json['historical_cutoff']
              ?? json['display_cutoff']
              ?? json['predicted_cutoff']
              ?? json['Historical Cutoff']
              ?? json['cutoff']),

      // Branch — directory has 'branches' list, predictions have 'branch'
      branch: (json['branch']
          ?? json['Branch']
          ?? json['branch_name']
          // If branches is a list, take the first one
          ?? (json['branches'] is List && (json['branches'] as List).isNotEmpty
              ? (json['branches'] as List).first
              : null))
          ?.toString(),

      branchCode: (json['branch_code']
          ?? json['branchCode'])
          ?.toString(),

      quotaCategory: (json['quota_category']
          ?? json['category']
          ?? json['quotaCategory'])
          ?.toString(),

      rank: json['rank'] is int
          ? json['rank']
          : int.tryParse(json['rank']?.toString() ?? ''),

      closeness: _parseDouble(json['closeness'] ?? json['score']),

      // Backend sends 'URL' (capital) from directory
      url: (json['URL']
          ?? json['url']
          ?? json['website']
          ?? json['college_url'])
          ?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'college_code': collegeCode,
      'college_name': collegeName,
      'city': city,
      'type': type,
      'historical_cutoff': historicalCutoff,
      'branch': branch,
      'branch_code': branchCode,
      'quota_category': quotaCategory,
      'rank': rank,
      'closeness': closeness,
      'url': url,
    };
  }

  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }
}

class PredictionCategory {
  static const String high     = 'HIGH';
  static const String moderate = 'MODERATE';
  static const String backup   = 'BACKUP';
}