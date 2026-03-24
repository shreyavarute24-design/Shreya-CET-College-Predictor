import 'dart:convert';
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

/// Notifier to broadcast server wake-up status across the app
class ServerStatusNotifier extends ChangeNotifier {
  static final ServerStatusNotifier _instance = ServerStatusNotifier._internal();
  factory ServerStatusNotifier() => _instance;
  ServerStatusNotifier._internal();

  bool _isWakingUp = false;
  int _attempt = 0;
  int _maxAttempts = 0;

  bool get isWakingUp => _isWakingUp;
  int get attempt => _attempt;
  int get maxAttempts => _maxAttempts;
  String get statusMessage => _isWakingUp
      ? 'Server waking up... (attempt $_attempt/$_maxAttempts)'
      : '';

  void setWakingUp(bool value, {int attempt = 0, int maxAttempts = 0}) {
    _isWakingUp = value;
    _attempt = attempt;
    _maxAttempts = maxAttempts;
    notifyListeners();
  }
}

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  final http.Client _client = http.Client();
  final ServerStatusNotifier serverStatus = ServerStatusNotifier();

  // ✅ Once server responds successfully, drop retries from 5 → 2 for speed
  bool _serverAwake = false;

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // ─── Retry wrapper with cold-start awareness ───────────────────────────────
  // Render.com free tier sleeps after inactivity. Cold start takes 30-90 s.
  // Retries with exponential back-off and broadcasts state for UI banner.
  Future<T> _withRetry<T>(Future<T> Function() fn) async {
    final maxAttempts = _serverAwake ? 2 : ApiConfig.maxRetries;

    for (int attempt = 1; attempt <= maxAttempts; attempt++) {
      try {
        final result = await fn();
        // ✅ success — mark server awake, clear wake-up banner
        _serverAwake = true;
        serverStatus.setWakingUp(false);
        return result;
      } catch (e) {
        final isLast = attempt >= maxAttempts;
        final isWakeUp = e is ApiException && e.isTimeout;

        if (isLast) {
          serverStatus.setWakingUp(false);
          rethrow;
        }

        // Broadcast to UI
        serverStatus.setWakingUp(true, attempt: attempt, maxAttempts: maxAttempts);

        // ✅ Exponential back-off for wake-up errors: 3s, 6s, 12s, 24s capped at 30s
        // Flat 3s for other transient errors
        final delaySeconds = isWakeUp
            ? (ApiConfig.retryDelay.inSeconds * attempt).clamp(3, 30)
            : ApiConfig.retryDelay.inSeconds;

        debugPrint('[ApiService] attempt $attempt/$maxAttempts failed — retrying in ${delaySeconds}s… $e');
        await Future.delayed(Duration(seconds: delaySeconds));
      }
    }
    // unreachable — rethrow happens inside loop
    throw ApiException('Unexpected retry loop exit');
  }

  // ─── HTTP helpers ──────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> get(String endpoint) async {
    return _withRetry(() async {
      try {
        final url = Uri.parse('${ApiConfig.fullBaseUrl}$endpoint');
        final response = await _client
            .get(url, headers: _headers)
            .timeout(ApiConfig.connectionTimeout);
        return _handleResponse(response);
      } on TimeoutException {
        _serverAwake = false;
        throw ApiException(
          'Server is waking up, please wait a moment and try again...',
          isTimeout: true,
        );
      } on ApiException {
        rethrow;
      } catch (e) {
        throw ApiException('Failed to connect: $e');
      }
    });
  }

  Future<Map<String, dynamic>> post(String endpoint,
      {Map<String, dynamic>? body}) async {
    return _withRetry(() async {
      try {
        final url = Uri.parse('${ApiConfig.fullBaseUrl}$endpoint');
        final response = await _client
            .post(
          url,
          headers: _headers,
          body: body != null ? jsonEncode(body) : null,
        )
            .timeout(ApiConfig.connectionTimeout);
        return _handleResponse(response);
      } on TimeoutException {
        _serverAwake = false;
        throw ApiException(
          'Server is waking up, please wait a moment and try again...',
          isTimeout: true,
        );
      } on ApiException {
        rethrow;
      } catch (e) {
        throw ApiException('Failed to connect: $e');
      }
    });
  }

  Map<String, dynamic> _handleResponse(http.Response response) {
    final body = response.body.trim();

    // ✅ Empty body → server cold-starting
    if (body.isEmpty) {
      _serverAwake = false;
      throw ApiException(
        'Server is waking up, please wait a moment and try again...',
        isTimeout: true,
      );
    }

    // ✅ HTML error page → Render.com sends HTML during cold start
    if (body.startsWith('<') || body.contains('<!DOCTYPE')) {
      _serverAwake = false;
      throw ApiException(
        'Server is starting up, please wait a moment and try again...',
        isTimeout: true,
      );
    }

    dynamic raw;
    try {
      raw = jsonDecode(body);
    } catch (_) {
      throw ApiException('Invalid response from server. Please try again.');
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      // ✅ Some endpoints return a raw List — wrap it
      if (raw is List) return {'data': raw, 'success': true};
      return raw as Map<String, dynamic>;
    }

    // ✅ 502 / 503 → server still starting
    if (response.statusCode == 502 || response.statusCode == 503) {
      _serverAwake = false;
      throw ApiException(
        'Server is waking up, please wait a moment and try again...',
        isTimeout: true,
        statusCode: response.statusCode,
      );
    }

    final data = raw is Map ? raw : {};
    final error = data['error'] ?? data['message'] ?? 'Unknown error';
    throw ApiException(error.toString(), statusCode: response.statusCode);
  }

  // ─── API methods ───────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> checkHealth() => get(ApiConfig.health);

  Future<Map<String, dynamic>> predictColleges({
    required int rank,
    required double percentile,
    required String category,
    required String gender,
    String? city,
    required List<String> branches,
  }) =>
      post(ApiConfig.predict, body: {
        'rank': rank,
        'percentile': percentile,
        'category': category,
        'gender': gender,
        // ✅ Only send city if non-null/non-empty to avoid backend validation errors
        if (city != null && city.isNotEmpty) 'city': city,
        'branches': branches,
      });

  Future<Map<String, dynamic>> getAllColleges(
      {Map<String, String>? filters}) async {
    String endpoint = ApiConfig.collegeDirectory;
    if (filters != null && filters.isNotEmpty) {
      final q = filters.entries
          .where((e) => e.value.isNotEmpty)
          .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
          .join('&');
      if (q.isNotEmpty) endpoint = '$endpoint?$q';
    }
    return get(endpoint);
  }

  Future<Map<String, dynamic>> searchColleges(String query,
      {Map<String, String>? filters}) async {
    // ✅ Encode query to handle spaces and special chars correctly
    String endpoint = '${ApiConfig.collegeSearch}?q=${Uri.encodeComponent(query)}';
    if (filters != null) {
      final q = filters.entries
          .where((e) => e.value.isNotEmpty)
          .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
          .join('&');
      if (q.isNotEmpty) endpoint = '$endpoint&$q';
    }
    return get(endpoint);
  }

  Future<Map<String, dynamic>> getCollegeByCode(String code) =>
      get('${ApiConfig.colleges}/$code');

  // ✅ Compare — debug logs so you can see exactly what's sent/received
  Future<Map<String, dynamic>> compareColleges({
    required List<String> collegeCodes,
    required String branch,
    required String category,
  }) async {
    debugPrint('[ApiService] compareColleges → codes=$collegeCodes branch=$branch category=$category');
    final result = await post(ApiConfig.collegeCompare, body: {
      'college_codes': collegeCodes,
      'branch': branch,
      'category': category,
    });
    debugPrint('[ApiService] compareColleges ← keys=${result.keys.toList()}');
    return result;
  }

  Future<ComparisonApiResponse> getComparisonData({
    required List<String> collegeCodes,
    required String branch,
    required String category,
  }) async {
    try {
      final response = await compareColleges(
          collegeCodes: collegeCodes, branch: branch, category: category);
      if (response['success'] == true || response['comparison_data'] != null) {
        return ComparisonApiResponse(success: true, data: response);
      }
      return ComparisonApiResponse(
          success: false,
          error: response['error'] ?? 'Failed to compare colleges');
    } catch (e) {
      return ComparisonApiResponse(success: false, error: e.toString());
    }
  }

  Future<Map<String, dynamic>> getRecommendations({
    required int rank,
    required String category,
    Map<String, String>? preferences,
  }) =>
      post(ApiConfig.recommendations,
          body: {'rank': rank, 'category': category, ...?preferences});

  Future<Map<String, dynamic>> getCities() => get(ApiConfig.collegeCities);

  Future<Map<String, dynamic>> getBranches(
      {List<String>? collegeCodes}) async {
    String endpoint = ApiConfig.collegeBranches;
    if (collegeCodes != null && collegeCodes.isNotEmpty) {
      endpoint = '$endpoint?college_codes=${collegeCodes.join(',')}';
    }
    return get(endpoint);
  }

  Future<Map<String, dynamic>> getCategories({String? branch}) async {
    String endpoint = ApiConfig.collegeCategories;
    if (branch != null) endpoint = '$endpoint?branch=${Uri.encodeComponent(branch)}';
    return get(endpoint);
  }

  Future<Map<String, dynamic>> getCollegeTypes() =>
      get(ApiConfig.collegeTypes);

  Future<Map<String, dynamic>> getCutoffTrends(
      String collegeCode, String branch, String category) =>
      get('${ApiConfig.colleges}/$collegeCode/trends'
          '?branch=${Uri.encodeComponent(branch)}'
          '&category=${Uri.encodeComponent(category)}');

  Future<Map<String, dynamic>> getCollegeStats(String collegeCode) =>
      get('${ApiConfig.colleges}/$collegeCode/stats');

  // Chatbot
  Future<Map<String, dynamic>> sendChatMessage(String message,
      {List<Map<String, String>>? history}) =>
      post(ApiConfig.chatbotChat,
          body: {'message': message, 'history': history ?? []});

  Future<Map<String, dynamic>> getChatbotGreeting() =>
      get(ApiConfig.chatbotGreeting);

  Future<Map<String, dynamic>> getQuickReplies() =>
      get(ApiConfig.chatbotQuickReplies);

  // Resources
  Future<Map<String, dynamic>> getResourcesSummary() =>
      get(ApiConfig.resourcesSummary);

  Future<Map<String, dynamic>> getDocuments() =>
      get(ApiConfig.resourcesDocuments);

  Future<Map<String, dynamic>> getScholarships() =>
      get(ApiConfig.resourcesScholarships);
}

// ─── Exceptions ───────────────────────────────────────────────────────────────

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final bool isTimeout;

  ApiException(this.message, {this.statusCode, this.isTimeout = false});

  @override
  String toString() => message;
}

class ComparisonApiResponse {
  final bool success;
  final Map<String, dynamic>? data;
  final String? error;

  ComparisonApiResponse({required this.success, this.data, this.error});
}