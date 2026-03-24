import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import '../models/college_model.dart';
import 'dart:convert';

class AppProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  // Connection status
  bool _isBackendConnected = false;
  bool get isBackendConnected => _isBackendConnected;

  // Colleges
  List<College> _allColleges = [];
  List<College> get allColleges => _allColleges;

  // Filtered colleges
  List<College> _filteredColleges = [];
  List<College> get filteredColleges => _filteredColleges;

  // Predictions
  List<College> _predictions = [];
  List<College> get predictions => _predictions;

  List<College> get highChancePredictions =>
      _predictions.where((c) => c.closeness != null && c.closeness! <= 2).toList();

  List<College> get moderateChancePredictions =>
      _predictions.where((c) => c.closeness != null && c.closeness! > 2 && c.closeness! <= 5).toList();

  List<College> get backupPredictions =>
      _predictions.where((c) => c.closeness == null || c.closeness! > 5).toList();

  // Option Form
  List<College> _optionForm = [];
  List<College> get optionForm => _optionForm;

  // Available options
  List<String> _cities = [];
  List<String> get cities => _cities;

  List<String> _branches = [];
  List<String> get branches => _branches;

  final List<String> _categories = ['OPEN', 'OBC', 'SC', 'ST', 'EWS'];
  List<String> get categories => _categories;

  List<String> _collegeTypes = [];
  List<String> get collegeTypes => _collegeTypes;

  // Loading states
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isPredicting = false;
  bool get isPredicting => _isPredicting;

  String? _error;
  String? get error => _error;

  // Search & Filters
  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  String _selectedCity = 'ALL';
  String get selectedCity => _selectedCity;

  String _selectedType = 'ALL';
  String get selectedType => _selectedType;

  AppProvider() {
    _loadOptionForm();
    checkBackendConnection();
  }

  Future<void> checkBackendConnection() async {
    for (int i = 0; i < 5; i++) {
      try {
        await _apiService.checkHealth();
        _isBackendConnected = true;
        notifyListeners();
        if (_allColleges.isEmpty) {
          await loadColleges();
        }
        return;
      } catch (e) {
        _isBackendConnected = false;
        notifyListeners();
        debugPrint('[AppProvider] Backend not ready (attempt ${i + 1}), retrying in 5s...');
        await Future.delayed(const Duration(seconds: 5));
      }
    }
    notifyListeners();
  }

  Future<void> loadColleges() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.getAllColleges();

      // ✅ Handle ALL possible backend response shapes:
      // { "success": true, "colleges": [...] }  ← backend with success flag
      // { "colleges": [...] }                   ← backend without success flag
      // { "data": [...] }                       ← api_service wraps raw List
      // { "results": [...] }                    ← alternate key
      // { "items": [...] }                      ← alternate key
      final raw = response['colleges']
          ?? response['data']
          ?? response['results']
          ?? response['items'];

      if (raw != null && raw is List) {
        // 🔍 DEBUG — prints backend field names so we can fix College.fromJson
        if (raw.isNotEmpty) {
          debugPrint('=== COLLEGE KEYS: ${(raw[0] as Map).keys.toList()}');
          debugPrint('=== FIRST COLLEGE: ${raw[0]}');
        }
        _allColleges = raw
            .map((c) => College.fromJson(c as Map<String, dynamic>))
            .toList();
        _filteredColleges = List.from(_allColleges);
        debugPrint('[AppProvider] loadColleges ✅ ${_allColleges.length} colleges loaded');
        // 🔍 DEBUG — check if names are parsing correctly
        if (_allColleges.isNotEmpty) {
          debugPrint('=== PARSED NAME: ${_allColleges[0].collegeName}');
          debugPrint('=== PARSED CITY: ${_allColleges[0].city}');
          debugPrint('=== PARSED CODE: ${_allColleges[0].collegeCode}');
        }
      } else {
        debugPrint('[AppProvider] loadColleges ⚠️ unexpected keys: ${response.keys.toList()}');
        _error = 'Unexpected data format from server.';
      }
    } catch (e) {
      if (e.toString().contains('waking up') ||
          e.toString().contains('starting up') ||
          e.toString().contains('timeout') ||
          e.toString().contains('TimeoutException')) {
        _error = 'Server is starting up, please try again in a moment...';
      } else {
        _error = 'Failed to load colleges. Check your internet connection.';
      }
      debugPrint('[AppProvider] loadColleges error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadFilters() async {
    try {
      // Cities
      final citiesResponse = await _apiService.getCities();
      final citiesRaw = citiesResponse['cities'] ?? citiesResponse['data'];
      if (citiesRaw != null) {
        _cities = List<String>.from(citiesRaw).toSet().toList()..sort();
      }

      // Branches
      final branchesResponse = await _apiService.getBranches();
      final branchesRaw = branchesResponse['branches'] ?? branchesResponse['data'];
      if (branchesRaw != null) {
        _branches = (branchesRaw as List)
            .map((b) => b.toString())
            .toSet()
            .toList()
          ..sort();
      }

      // College types
      final typesResponse = await _apiService.getCollegeTypes();
      final typesRaw = typesResponse['types'] ?? typesResponse['data'];
      if (typesRaw != null) {
        _collegeTypes = List<String>.from(typesRaw);
      }
    } catch (e) {
      debugPrint('[AppProvider] loadFilters error: $e');
    }
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    _applyFilters();
    notifyListeners();
  }

  void setSelectedCity(String city) {
    _selectedCity = city;
    _applyFilters();
    notifyListeners();
  }

  void setSelectedType(String type) {
    _selectedType = type;
    _applyFilters();
    notifyListeners();
  }

  void _applyFilters() {
    _filteredColleges = _allColleges.where((college) {
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final matches =
            (college.collegeName?.toLowerCase().contains(query) ?? false) ||
                (college.city?.toLowerCase().contains(query) ?? false) ||
                (college.collegeCode?.toLowerCase().contains(query) ?? false);
        if (!matches) return false;
      }
      if (_selectedCity != 'ALL' && college.city != _selectedCity) return false;
      if (_selectedType != 'ALL' && college.type != _selectedType) return false;
      return true;
    }).toList();
  }

  Future<void> getPredictions({
    required int rank,
    required double percentile,
    required String category,
    required String gender,
    List<String> cities = const [],
    required List<String> branchPreferences,
  }) async {
    _isPredicting = true;
    _error = null;
    _predictions = [];
    notifyListeners();

    try {
      final primaryCity = cities.isNotEmpty ? cities.first : null;
      final response = await _apiService.predictColleges(
        rank: rank,
        percentile: percentile,
        category: category,
        gender: gender,
        city: primaryCity,
        branches: branchPreferences,
      );

      if (response['success'] == true) {
        final predictions = response['predictions'] as List;
        var results = predictions.map((p) => College.fromJson(p)).toList();

        if (cities.length > 1) {
          for (final extraCity in cities.skip(1)) {
            try {
              final extra = await _apiService.predictColleges(
                rank: rank, percentile: percentile,
                category: category, gender: gender,
                city: extraCity, branches: branchPreferences,
              );
              if (extra['success'] == true) {
                final extraList = (extra['predictions'] as List)
                    .map((p) => College.fromJson(p))
                    .toList();
                final existingCodes = results.map((c) => c.branchCode).toSet();
                results.addAll(
                    extraList.where((c) => !existingCodes.contains(c.branchCode)));
              }
            } catch (_) {}
          }

          final cityLowers = cities.map((c) => c.trim().toLowerCase()).toList();
          results = results.where((c) {
            final collegeCity = (c.city ?? '').trim().toLowerCase();
            return cityLowers.any(
                    (sel) => collegeCity.contains(sel) || sel.contains(collegeCity));
          }).toList();
        }

        _predictions = results;
      } else {
        _error = response['error'] ?? 'Failed to get predictions';
      }
    } catch (e) {
      _error = 'Failed to connect to server';
    } finally {
      _isPredicting = false;
      notifyListeners();
    }
  }

  void clearPredictions() {
    _predictions = [];
    notifyListeners();
  }

  // ── Option Form ───────────────────────────────────────────────────────────

  void addToOptionForm(College college) {
    if (!_optionForm.any((c) => c.branchCode == college.branchCode)) {
      _optionForm.add(college);
      _saveOptionForm();
      notifyListeners();
    }
  }

  void removeFromOptionForm(String branchCode) {
    _optionForm.removeWhere((c) => c.branchCode == branchCode);
    _updatePriorities();
    _saveOptionForm();
    notifyListeners();
  }

  void moveCollegeUp(int index) {
    if (index > 0) {
      final college = _optionForm[index];
      _optionForm[index] = _optionForm[index - 1];
      _optionForm[index - 1] = college;
      _updatePriorities();
      _saveOptionForm();
      notifyListeners();
    }
  }

  void moveCollegeDown(int index) {
    if (index < _optionForm.length - 1) {
      final college = _optionForm[index];
      _optionForm[index] = _optionForm[index + 1];
      _optionForm[index + 1] = college;
      _updatePriorities();
      _saveOptionForm();
      notifyListeners();
    }
  }

  void reorderOptionForm(int oldIndex, int newIndex) {
    final college = _optionForm.removeAt(oldIndex);
    _optionForm.insert(newIndex, college);
    _updatePriorities();
    _saveOptionForm();
    notifyListeners();
  }

  void autoRankOptionForm() {
    _optionForm.sort((a, b) {
      final cutoffA = a.historicalCutoff ?? 0;
      final cutoffB = b.historicalCutoff ?? 0;
      return cutoffB.compareTo(cutoffA);
    });
    _updatePriorities();
    _saveOptionForm();
    notifyListeners();
  }

  void clearOptionForm() {
    _optionForm = [];
    _saveOptionForm();
    notifyListeners();
  }

  void resetForLogout() {
    _optionForm = [];
    _predictions = [];
    _error = null;
    _saveOptionForm();
    notifyListeners();
  }

  void _updatePriorities() {
    for (int i = 0; i < _optionForm.length; i++) {
      _optionForm[i] = College(
        collegeCode: _optionForm[i].collegeCode,
        collegeName: _optionForm[i].collegeName,
        city: _optionForm[i].city,
        type: _optionForm[i].type,
        historicalCutoff: _optionForm[i].historicalCutoff,
        branch: _optionForm[i].branch,
        branchCode: _optionForm[i].branchCode,
        quotaCategory: _optionForm[i].quotaCategory,
        rank: i + 1,
        closeness: _optionForm[i].closeness,
      );
    }
  }

  Future<void> _loadOptionForm() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedForm = prefs.getString('optionForm');
      if (savedForm != null) {
        final List<dynamic> decoded = jsonDecode(savedForm);
        _optionForm = decoded.map((c) => College.fromJson(c)).toList();
      }
    } catch (e) {
      debugPrint('Error loading option form: $e');
    }
    notifyListeners();
  }

  Future<void> _saveOptionForm() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(_optionForm.map((c) => c.toJson()).toList());
      await prefs.setString('optionForm', encoded);
    } catch (e) {
      debugPrint('Error saving option form: $e');
    }
  }

  bool isInOptionForm(String branchCode) =>
      _optionForm.any((c) => c.branchCode == branchCode);

  void clearError() {
    _error = null;
    notifyListeners();
  }
}