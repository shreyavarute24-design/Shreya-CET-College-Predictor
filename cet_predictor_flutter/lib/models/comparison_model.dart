/// Model for college comparison data
class ComparisonData {
  final String collegeCode;
  final String collegeName;
  final String branch;
  final String category;
  final List<CutoffYearData> yearlyData;

  ComparisonData({
    required this.collegeCode,
    required this.collegeName,
    required this.branch,
    required this.category,
    required this.yearlyData,
  });

  factory ComparisonData.fromJson(String collegeCode, Map<String, dynamic> json, String branch, String category) {
    List<CutoffYearData> yearlyData = [];
    
    // Handle different response formats
    // First check if there's a 'data' field with a list
    if (json.containsKey('data') && json['data'] is List) {
      final dataList = json['data'] as List;
      for (final item in dataList) {
        if (item is Map) {
          yearlyData.add(CutoffYearData.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }

    return ComparisonData(
      collegeCode: collegeCode,
      collegeName: json['college_name'] ?? json['collegeName'] ?? collegeCode,
      branch: branch,
      category: category,
      yearlyData: yearlyData,
    );
  }

  /// Get the latest year cutoff
  double? get latestCutoff {
    if (yearlyData.isEmpty) return null;
    return yearlyData.first.cutoff;
  }

  /// Get average cutoff across years
  double get averageCutoff {
    if (yearlyData.isEmpty) return 0;
    return yearlyData.map((e) => e.cutoff).reduce((a, b) => a + b) / yearlyData.length;
  }

  /// Get trend (positive = cutoff decreasing = harder to get)
  String get trend {
    if (yearlyData.length < 2) return 'Stable';
    final first = yearlyData.last.cutoff;
    final last = yearlyData.first.cutoff;
    final diff = last - first;
    if (diff > 1) return 'Increasing';
    if (diff < -1) return 'Decreasing';
    return 'Stable';
  }
}

/// Model for yearly cutoff data
class CutoffYearData {
  final String year;
  final double cutoff;
  final int? totalSeats;
  final int? filledSeats;

  CutoffYearData({
    required this.year,
    required this.cutoff,
    this.totalSeats,
    this.filledSeats,
  });

  factory CutoffYearData.fromJson(Map<String, dynamic> json) {
    return CutoffYearData(
      year: json['year']?.toString() ?? json['Year']?.toString() ?? '',
      cutoff: _parseDouble(json['cutoff'] ?? json['Cutoff'] ?? json['closing_percentile']),
      totalSeats: json['total_seats'] ?? json['Total Seats'],
      filledSeats: json['filled_seats'] ?? json['Filled Seats'],
    );
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }
}

/// Comparison result with metadata
class ComparisonResult {
  final Map<String, ComparisonData> comparisonData;
  final ComparisonMetadata metadata;

  ComparisonResult({
    required this.comparisonData,
    required this.metadata,
  });

  factory ComparisonResult.fromJson(Map<String, dynamic> json) {
    Map<String, ComparisonData> data = {};
    
    if (json['comparison_data'] != null) {
      final compData = json['comparison_data'] as Map<String, dynamic>;
      final branch = json['metadata']?['branch'] ?? '';
      final category = json['metadata']?['category'] ?? '';
      
      compData.forEach((collegeCode, collegeData) {
        data[collegeCode] = ComparisonData.fromJson(
          collegeCode, 
          collegeData as Map<String, dynamic>,
          branch.toString(),
          category.toString(),
        );
      });
    }

    return ComparisonResult(
      comparisonData: data,
      metadata: ComparisonMetadata.fromJson(json['metadata'] ?? {}),
    );
  }

  /// Get colleges sorted by latest cutoff (highest first)
  List<ComparisonData> get sortedByCutoff {
    final list = comparisonData.values.toList();
    list.sort((a, b) => (b.latestCutoff ?? 0).compareTo(a.latestCutoff ?? 0));
    return list;
  }
}

class ComparisonMetadata {
  final String branch;
  final String category;
  final int collegesCompared;
  final int totalRecords;
  final double timestamp;

  ComparisonMetadata({
    required this.branch,
    required this.category,
    required this.collegesCompared,
    required this.totalRecords,
    required this.timestamp,
  });

  factory ComparisonMetadata.fromJson(Map<String, dynamic> json) {
    return ComparisonMetadata(
      branch: json['branch'] ?? '',
      category: json['category'] ?? '',
      collegesCompared: json['colleges_compared'] ?? 0,
      totalRecords: json['total_records'] ?? 0,
      timestamp: (json['timestamp'] ?? 0).toDouble(),
    );
  }
}

