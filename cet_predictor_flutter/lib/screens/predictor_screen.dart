import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/app_provider.dart';
import '../models/college_model.dart';
import 'option_form_screen.dart';

class PredictorScreen extends StatefulWidget {
  const PredictorScreen({super.key});
  @override
  State<PredictorScreen> createState() => _PredictorScreenState();
}

class _PredictorScreenState extends State<PredictorScreen>
    with SingleTickerProviderStateMixin {
  final _rankCtrl       = TextEditingController();
  final _percentileCtrl = TextEditingController();
  String       _selectedCategory = 'OPEN';
  String       _selectedGender   = '';
  List<String> _selectedCities   = [];
  List<String> _selectedBranches = [];
  bool         _showResults      = false;

  late AnimationController _animCtrl;
  late Animation<double>   _fadeAnim;

  // ── Design tokens ──────────────────────────────────────────────────────────
  static const _bg          = Color(0xFF0D0F14);
  static const _surface     = Color(0xFF161922);
  static const _surfaceHigh = Color(0xFF1E2332);
  static const _border      = Color(0xFF252A36);
  static const _accent      = Color(0xFF4F7EFF);
  static const _accentSoft  = Color(0x1A4F7EFF);
  static const _purple      = Color(0xFF7C3AED);
  static const _green       = Color(0xFF22C55E);
  static const _orange      = Color(0xFFF97316);
  static const _warn        = Color(0xFFF59E0B);
  static const _pink        = Color(0xFFEC4899);
  static const _red         = Color(0xFFEF4444);
  static const _textPrimary = Color(0xFFF0F2FF);
  static const _textMuted   = Color(0xFF6B7280);

  final _categories = ['OPEN', 'OBC', 'SC', 'ST', 'EWS', 'VJNT', 'NT1', 'NT2', 'NT3'];
  final _genders    = ['Male', 'Female'];
  final _branches   = [
    'Computer Engineering', 'Information Technology',
    'Electronics & Telecommunication', 'Electronics Engineering',
    'Mechanical Engineering', 'Civil Engineering',
    'Electrical Engineering', 'Chemical Engineering',
    'Production Engineering', 'Instrumentation Engineering',
    'Automobile Engineering',
  ];
  static const _cleanCities = [
    'Ahmednagar', 'Akola', 'Amravati', 'Aurangabad', 'Baramati',
    'Beed', 'Buldhana', 'Chandrapur', 'Dhule', 'Gondia',
    'Ichalkaranji', 'Jalgaon', 'Jalna', 'Karad', 'Kolhapur',
    'Kopargaon', 'Latur', 'Mumbai', 'Nagpur', 'Nanded',
    'Nashik', 'Navi Mumbai', 'Osmanabad', 'Parbhani', 'Pune',
    'Ratnagiri', 'Sangli', 'Satara', 'Solapur', 'Thane',
    'Wardha', 'Washim', 'Yavatmal',
  ];

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 400));
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadProfileData();
      context.read<AppProvider>().loadFilters();
    });
    _animCtrl.forward();
  }

  void _loadProfileData() {
    final profile = context.read<AuthProvider>().userProfile;
    if (profile == null) return;
    if (profile.cetRank != null && _rankCtrl.text.isEmpty)
      _rankCtrl.text = profile.cetRank.toString();
    if (profile.cetPercentile != null && _percentileCtrl.text.isEmpty)
      _percentileCtrl.text = profile.cetPercentile.toString();
    if (_selectedCategory.isEmpty && profile.category != null)
      setState(() => _selectedCategory = profile.category!);
    if (_selectedGender.isEmpty && profile.gender != null)
      setState(() => _selectedGender = profile.gender!);
    if (_selectedBranches.isEmpty && profile.preferredBranches.isNotEmpty)
      setState(() => _selectedBranches = List.from(profile.preferredBranches));
    if (_selectedCities.isEmpty && profile.preferredCities.isNotEmpty)
      setState(() => _selectedCities = List.from(profile.preferredCities));
  }

  @override
  void dispose() {
    _rankCtrl.dispose();
    _percentileCtrl.dispose();
    _animCtrl.dispose();
    super.dispose();
  }

  Future<void> _predict() async {
    if (_rankCtrl.text.isEmpty || _percentileCtrl.text.isEmpty) {
      _toast('Please enter your rank and percentile');
      return;
    }
    if (_selectedGender.isEmpty) { _toast('Please select your gender'); return; }
    if (_selectedBranches.isEmpty) { _toast('Please select at least one branch'); return; }

    final app = context.read<AppProvider>();
    await app.getPredictions(
      rank:              int.tryParse(_rankCtrl.text) ?? 0,
      percentile:        double.tryParse(_percentileCtrl.text) ?? 0,
      category:          _selectedCategory,
      gender:            _selectedGender,
      cities:            _selectedCities,
      branchPreferences: _selectedBranches,
    );
    if (mounted) {
      _animCtrl.reset();
      _animCtrl.forward();
      setState(() => _showResults = true);
    }
  }

  void _toast(String msg) => ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(msg, style: const TextStyle(color: _textPrimary)),
      backgroundColor: _surfaceHigh,
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: _border)),
    ),
  );

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _surface,
        elevation: 0,
        leading: _showResults
            ? IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: _textPrimary, size: 18),
          onPressed: () {
            _animCtrl.reset();
            _animCtrl.forward();
            setState(() => _showResults = false);
          },
        )
            : null,
        title: Text(
            _showResults ? 'Prediction Results' : 'College Predictor',
            style: const TextStyle(
                color: _textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700)),
        bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Container(height: 1, color: _border)),
      ),
      body: FadeTransition(
        opacity: _fadeAnim,
        child: _showResults ? _buildResults() : _buildForm(),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // FORM
  // ─────────────────────────────────────────────────────────────────────────

  Widget _buildForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      physics: const BouncingScrollPhysics(),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [

        // ── Hero banner ────────────────────────────────────────────────────
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF1A2766), Color(0xFF2A1A5E), Color(0xFF0D1A4A)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _accent.withOpacity(0.25)),
            boxShadow: [
              BoxShadow(
                  color: _accent.withOpacity(0.12),
                  blurRadius: 24,
                  offset: const Offset(0, 8))
            ],
          ),
          child: Row(children: [
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: _accent.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                        border:
                        Border.all(color: _accent.withOpacity(0.3)),
                      ),
                      child: const Text('Maharashtra CET',
                          style: TextStyle(
                              color: _accent,
                              fontSize: 10,
                              fontWeight: FontWeight.w600)),
                    ),
                    const SizedBox(height: 10),
                    const Text('Find Your\nPerfect College',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            height: 1.2,
                            letterSpacing: -0.3)),
                    const SizedBox(height: 6),
                    const Text(
                        'AI-powered predictions based\non your rank & preferences',
                        style: TextStyle(
                            color: Color(0xAABBCCFF),
                            fontSize: 11,
                            height: 1.4)),
                  ]),
            ),
            const SizedBox(width: 16),
            Container(
              width: 58, height: 58,
              decoration: BoxDecoration(
                color: _accent.withOpacity(0.15),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: _accent.withOpacity(0.25), width: 1.5),
              ),
              child: const Icon(Icons.auto_graph_rounded,
                  color: Colors.white, size: 30),
            ),
          ]),
        ),
        const SizedBox(height: 20),

        // ── Rank & Percentile ─────────────────────────────────────────────
        _section(
          icon: Icons.numbers_rounded,
          iconColor: _accent,
          title: 'Rank & Percentile',
          child: Row(children: [
            Expanded(
                child: _inputField(_rankCtrl, 'CET Rank', 'e.g. 5000',
                    keyboardType: TextInputType.number)),
            const SizedBox(width: 12),
            Expanded(
                child: _inputField(
                    _percentileCtrl, 'Percentile', 'e.g. 99.5',
                    keyboardType: const TextInputType.numberWithOptions(
                        decimal: true))),
          ]),
        ),
        const SizedBox(height: 14),

        // ── Gender ────────────────────────────────────────────────────────
        _section(
          icon: Icons.wc_rounded,
          iconColor: _pink,
          title: 'Gender',
          child: Row(
              children: _genders
                  .map((g) => Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                      right: g == _genders.first ? 10 : 0),
                  child: _genderTile(g),
                ),
              ))
                  .toList()),
        ),
        const SizedBox(height: 14),

        // ── Category ──────────────────────────────────────────────────────
        _section(
          icon: Icons.category_rounded,
          iconColor: _orange,
          title: 'Category',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _categories
                .map((c) => _pill(
              label: c,
              selected: _selectedCategory == c,
              onTap: () =>
                  setState(() => _selectedCategory = c),
              activeColor: _orange,
            ))
                .toList(),
          ),
        ),
        const SizedBox(height: 14),

        // ── Cities ────────────────────────────────────────────────────────
        _section(
          icon: Icons.location_city_rounded,
          iconColor: _green,
          title: 'Preferred Cities',
          subtitle: _selectedCities.isEmpty
              ? 'All cities'
              : '${_selectedCities.length} selected',
          subtitleColor: _selectedCities.isEmpty ? _textMuted : _green,
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Picker trigger button
                GestureDetector(
                  onTap: () => _showCityPicker(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 13),
                    decoration: BoxDecoration(
                      color: _bg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: _selectedCities.isNotEmpty
                              ? _green.withOpacity(0.5)
                              : _border,
                          width:
                          _selectedCities.isNotEmpty ? 1.5 : 1),
                    ),
                    child: Row(children: [
                      Icon(Icons.location_on_rounded,
                          color: _selectedCities.isNotEmpty
                              ? _green
                              : _textMuted,
                          size: 17),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _selectedCities.isEmpty
                              ? 'All cities (tap to filter)'
                              : _selectedCities.join(', '),
                          style: TextStyle(
                              color: _selectedCities.isEmpty
                                  ? _textMuted
                                  : _textPrimary,
                              fontSize: 13),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(Icons.keyboard_arrow_down_rounded,
                          color: _selectedCities.isNotEmpty
                              ? _green
                              : _textMuted,
                          size: 20),
                    ]),
                  ),
                ),

                // Selected city chips
                if (_selectedCities.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      ..._selectedCities.map((city) => Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: _green.withOpacity(0.10),
                          borderRadius:
                          BorderRadius.circular(20),
                          border: Border.all(
                              color: _green.withOpacity(0.35)),
                        ),
                        child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(city,
                                  style: const TextStyle(
                                      color: _green,
                                      fontSize: 12,
                                      fontWeight:
                                      FontWeight.w600)),
                              const SizedBox(width: 5),
                              GestureDetector(
                                onTap: () => setState(() =>
                                    _selectedCities.remove(city)),
                                child: const Icon(
                                    Icons.close_rounded,
                                    color: _green,
                                    size: 13),
                              ),
                            ]),
                      )),
                      // Clear all
                      GestureDetector(
                        onTap: () =>
                            setState(() => _selectedCities.clear()),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: _red.withOpacity(0.07),
                            borderRadius:
                            BorderRadius.circular(20),
                            border: Border.all(
                                color: _red.withOpacity(0.3)),
                          ),
                          child: const Text('Clear all',
                              style: TextStyle(
                                  color: _red, fontSize: 12)),
                        ),
                      ),
                    ],
                  ),
                ],
              ]),
        ),
        const SizedBox(height: 14),

        // ── Branches ──────────────────────────────────────────────────────
        _section(
          icon: Icons.engineering_rounded,
          iconColor: _purple,
          title: 'Preferred Branches',
          subtitle: _selectedBranches.isEmpty
              ? 'Select one or more'
              : '${_selectedBranches.length} selected',
          subtitleColor:
          _selectedBranches.isEmpty ? _textMuted : _purple,
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Picker trigger
                GestureDetector(
                  onTap: () => _showBranchPicker(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 13),
                    decoration: BoxDecoration(
                      color: _bg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: _selectedBranches.isNotEmpty
                              ? _purple.withOpacity(0.5)
                              : _border,
                          width: _selectedBranches.isNotEmpty
                              ? 1.5
                              : 1),
                    ),
                    child: Row(children: [
                      Icon(Icons.schema_rounded,
                          color: _selectedBranches.isNotEmpty
                              ? _purple
                              : _textMuted,
                          size: 17),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _selectedBranches.isEmpty
                              ? 'Tap to select branches'
                              : _selectedBranches.join(', '),
                          style: TextStyle(
                              color: _selectedBranches.isEmpty
                                  ? _textMuted
                                  : _textPrimary,
                              fontSize: 13),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(Icons.keyboard_arrow_down_rounded,
                          color: _selectedBranches.isNotEmpty
                              ? _purple
                              : _textMuted,
                          size: 20),
                    ]),
                  ),
                ),

                // Selected branch chips
                if (_selectedBranches.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      ..._selectedBranches.map((b) => Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: _purple.withOpacity(0.10),
                          borderRadius:
                          BorderRadius.circular(20),
                          border: Border.all(
                              color:
                              _purple.withOpacity(0.35)),
                        ),
                        child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(b,
                                  style: const TextStyle(
                                      color: _purple,
                                      fontSize: 12,
                                      fontWeight:
                                      FontWeight.w600)),
                              const SizedBox(width: 5),
                              GestureDetector(
                                onTap: () => setState(() =>
                                    _selectedBranches.remove(b)),
                                child: const Icon(
                                    Icons.close_rounded,
                                    color: _purple,
                                    size: 13),
                              ),
                            ]),
                      )),
                      GestureDetector(
                        onTap: () => setState(
                                () => _selectedBranches.clear()),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: _red.withOpacity(0.07),
                            borderRadius:
                            BorderRadius.circular(20),
                            border: Border.all(
                                color: _red.withOpacity(0.3)),
                          ),
                          child: const Text('Clear all',
                              style: TextStyle(
                                  color: _red, fontSize: 12)),
                        ),
                      ),
                    ],
                  ),
                ],
              ]),
        ),
        const SizedBox(height: 28),

        // ── Predict button ────────────────────────────────────────────────
        Consumer<AppProvider>(
          builder: (_, app, __) => _PrimaryButton(
            label: 'Predict Colleges',
            icon: Icons.auto_graph_rounded,
            isLoading: app.isPredicting,
            onTap: app.isPredicting ? null : _predict,
          ),
        ),
      ]),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // BOTTOM SHEET — Cities
  // ─────────────────────────────────────────────────────────────────────────

  void _showCityPicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _MultiSelectSheet(
        title: 'Select Cities',
        icon: Icons.location_on_outlined,
        activeColor: _green,
        items: _cleanCities,
        selected: List.from(_selectedCities),
        onDone: (selected) =>
            setState(() => _selectedCities = selected),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // BOTTOM SHEET — Branches
  // ─────────────────────────────────────────────────────────────────────────

  void _showBranchPicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _MultiSelectSheet(
        title: 'Select Branches',
        icon: Icons.schema_outlined,
        activeColor: _purple,
        items: _branches,
        selected: List.from(_selectedBranches),
        onDone: (selected) =>
            setState(() => _selectedBranches = selected),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // RESULTS
  // ─────────────────────────────────────────────────────────────────────────

  Widget _buildResults() {
    return Consumer<AppProvider>(builder: (_, app, __) {
      if (app.error != null) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 72, height: 72,
                    decoration: BoxDecoration(
                        color: _red.withOpacity(0.1),
                        shape: BoxShape.circle),
                    child: const Icon(Icons.error_outline_rounded,
                        color: _red, size: 36),
                  ),
                  const SizedBox(height: 16),
                  Text(app.error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: _textPrimary, fontSize: 15)),
                  const SizedBox(height: 24),
                  _PrimaryButton(
                    label: 'Try Again',
                    icon: Icons.refresh_rounded,
                    isLoading: false,
                    onTap: () => setState(() => _showResults = false),
                  ),
                ]),
          ),
        );
      }

      final all = app.predictions;
      List<College> high, moderate, backup;
      final hasCloseness = all.any((c) => c.closeness != null);
      if (hasCloseness) {
        high     = app.highChancePredictions;
        moderate = app.moderateChancePredictions;
        backup   = app.backupPredictions;
      } else {
        final t = (all.length * 0.3).ceil();
        final m = (all.length * 0.4).ceil();
        high     = all.take(t).toList();
        moderate = all.skip(t).take(m).toList();
        backup   = all.skip(t + m).toList();
      }

      return Column(children: [
        // ── Results summary banner ──────────────────────────────────────
        Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF1A2766), Color(0xFF2A1A5E)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border(bottom: BorderSide(color: _border)),
          ),
          child: Row(children: [
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${all.length} Colleges Found',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w700)),
                    const SizedBox(height: 3),
                    Text(
                      _selectedCities.isEmpty
                          ? 'All Maharashtra · ${_selectedCategory}'
                          : '${_selectedCities.join(", ")} · ${_selectedCategory}',
                      style: const TextStyle(
                          color: Color(0xAABBCCFF), fontSize: 11),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ]),
            ),
            const SizedBox(width: 10),
            _resultBadge(high.length, 'Top', _green),
            const SizedBox(width: 6),
            _resultBadge(moderate.length, 'Good', _warn),
            const SizedBox(width: 6),
            _resultBadge(backup.length, 'Safe', _red),
          ]),
        ),

        // ── College list ────────────────────────────────────────────────
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            physics: const BouncingScrollPhysics(),
            children: [
              if (high.isNotEmpty)
                _resultGroup('🏆 Top Choices', high, _green),
              if (moderate.isNotEmpty)
                _resultGroup('⭐ Good Match', moderate, _warn),
              if (backup.isNotEmpty)
                _resultGroup('🛡️ Safe Options', backup, _red),
            ],
          ),
        ),
      ]);
    });
  }

  Widget _resultBadge(int count, String label, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.3))),
    child: Column(children: [
      Text('$count',
          style: TextStyle(
              color: color,
              fontSize: 15,
              fontWeight: FontWeight.w800)),
      Text(label,
          style: TextStyle(
              color: color.withOpacity(0.8), fontSize: 9)),
    ]),
  );

  Widget _resultGroup(
      String title, List<College> colleges, Color color) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(children: [
          Container(
              width: 4,
              height: 18,
              decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(2))),
          const SizedBox(width: 10),
          Text(title,
              style: const TextStyle(
                  color: _textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w700)),
          const SizedBox(width: 8),
          Container(
            padding:
            const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(8)),
            child: Text('${colleges.length}',
                style: TextStyle(
                    color: color,
                    fontSize: 11,
                    fontWeight: FontWeight.w700)),
          ),
        ]),
      ),
      ...colleges.map((c) => _collegeCard(c)),
      const SizedBox(height: 6),
    ]);
  }

  Widget _collegeCard(College college) {
    return Consumer<AppProvider>(builder: (_, app, __) {
      final inForm = app.isInOptionForm(college.branchCode ?? '');
      final cutoff = college.historicalCutoff;

      return Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _border),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.12),
                blurRadius: 8,
                offset: const Offset(0, 3))
          ],
        ),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                // Avatar
                Container(
                  width: 42, height: 42,
                  decoration: BoxDecoration(
                      color: _accentSoft,
                      borderRadius: BorderRadius.circular(11),
                      border:
                      Border.all(color: _accent.withOpacity(0.3))),
                  child: Center(
                    child: Text(
                      (college.collegeName?.isNotEmpty == true
                          ? college.collegeName![0]
                          : 'C')
                          .toUpperCase(),
                      style: const TextStyle(
                          color: _accent,
                          fontSize: 16,
                          fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(college.collegeName ?? 'Unknown',
                            style: const TextStyle(
                                color: _textPrimary,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                height: 1.3),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 3),
                        Text(college.branch ?? '',
                            style: const TextStyle(
                                color: _textMuted, fontSize: 11),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                      ]),
                ),
                const SizedBox(width: 8),
                // Add/remove button
                GestureDetector(
                  onTap: () => _toggleOptionForm(app, college, inForm),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 36, height: 36,
                    decoration: BoxDecoration(
                      color: inForm
                          ? _green.withOpacity(0.12)
                          : _accentSoft,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: inForm
                              ? _green.withOpacity(0.4)
                              : _accent.withOpacity(0.3)),
                    ),
                    child: Icon(
                        inForm
                            ? Icons.check_rounded
                            : Icons.add_rounded,
                        color: inForm ? _green : _accent,
                        size: 18),
                  ),
                ),
              ]),
              const SizedBox(height: 10),
              // Info chips
              Wrap(spacing: 6, runSpacing: 6, children: [
                if (college.city != null && college.city!.isNotEmpty)
                  _chip(Icons.location_on_rounded, college.city!,
                      false),
                if (college.type != null && college.type!.isNotEmpty)
                  _chip(Icons.account_balance_rounded, college.type!,
                      false),
                if (cutoff != null)
                  _chip(Icons.percent_rounded,
                      '${cutoff.toStringAsFixed(1)}%', true),
              ]),
            ]),
      );
    });
  }

  void _toggleOptionForm(
      AppProvider app, College college, bool inForm) {
    ScaffoldMessenger.of(context).clearSnackBars();
    if (inForm) {
      app.removeFromOptionForm(college.branchCode ?? '');
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: const Text('Removed from Option Form',
            style: TextStyle(color: _textPrimary)),
        backgroundColor: _surfaceHigh,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        duration: const Duration(seconds: 2),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: _border)),
      ));
    } else {
      app.addToOptionForm(college);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: const Text('Added to Option Form ✓',
            style: TextStyle(color: _textPrimary)),
        backgroundColor: _surfaceHigh,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        duration: const Duration(seconds: 3),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: _accent)),
        action: SnackBarAction(
          label: 'View →',
          textColor: _accent,
          onPressed: () {
            ScaffoldMessenger.of(context).clearSnackBars();
            Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => const OptionFormScreen()));
          },
        ),
      ));
    }
  }

  Widget _chip(IconData icon, String text, bool highlight) =>
      Container(
        padding:
        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: highlight ? _accentSoft : _bg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
              color:
              highlight ? _accent.withOpacity(0.3) : _border),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon,
              size: 11,
              color: highlight ? _accent : _textMuted),
          const SizedBox(width: 4),
          Text(text,
              style: TextStyle(
                  fontSize: 11,
                  color: highlight ? _accent : _textMuted,
                  fontWeight: highlight
                      ? FontWeight.w700
                      : FontWeight.normal)),
        ]),
      );

  // ─────────────────────────────────────────────────────────────────────────
  // SHARED HELPERS
  // ─────────────────────────────────────────────────────────────────────────

  /// Consistent section card matching the profile screen style
  Widget _section({
    required IconData icon,
    required Color iconColor,
    required String title,
    String? subtitle,
    Color subtitleColor = _textMuted,
    required Widget child,
  }) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      // Section header
      Row(children: [
        Container(
          width: 32, height: 32,
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.12),
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: iconColor.withOpacity(0.25)),
          ),
          child: Icon(icon, color: iconColor, size: 16),
        ),
        const SizedBox(width: 10),
        Text(title,
            style: const TextStyle(
                color: _textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w700)),
        if (subtitle != null) ...[
          const SizedBox(width: 8),
          Container(
            padding:
            const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: subtitleColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(subtitle,
                style: TextStyle(
                    color: subtitleColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w600)),
          ),
        ],
      ]),
      const SizedBox(height: 10),
      // Card
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _border),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.12),
                blurRadius: 10,
                offset: const Offset(0, 3))
          ],
        ),
        child: child,
      ),
    ]);
  }

  Widget _inputField(
      TextEditingController ctrl,
      String label,
      String hint, {
        TextInputType keyboardType = TextInputType.text,
      }) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label,
            style: const TextStyle(
                color: _textMuted,
                fontSize: 11,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          keyboardType: keyboardType,
          style: const TextStyle(color: _textPrimary, fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle:
            const TextStyle(color: _textMuted, fontSize: 13),
            filled: true,
            fillColor: _surfaceHigh,
            contentPadding: const EdgeInsets.symmetric(
                horizontal: 14, vertical: 13),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: _border)),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide:
                const BorderSide(color: _accent, width: 1.5)),
          ),
        ),
      ]);

  Widget _genderTile(String g) {
    final sel   = _selectedGender == g;
    final icon  = g == 'Male' ? Icons.male_rounded : Icons.female_rounded;
    final color = g == 'Male' ? _accent : _pink;
    return GestureDetector(
      onTap: () => setState(() => _selectedGender = g),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: sel ? color.withOpacity(0.12) : _surfaceHigh,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: sel ? color : _border, width: sel ? 1.5 : 1),
        ),
        child: Column(children: [
          Icon(icon, color: sel ? color : _textMuted, size: 24),
          const SizedBox(height: 4),
          Text(g,
              style: TextStyle(
                  color: sel ? color : _textMuted,
                  fontSize: 12,
                  fontWeight:
                  sel ? FontWeight.w700 : FontWeight.w400)),
        ]),
      ),
    );
  }

  Widget _pill({
    required String label,
    required bool selected,
    required VoidCallback onTap,
    required Color activeColor,
  }) =>
      GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected
                ? activeColor.withOpacity(0.12)
                : _surfaceHigh,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
                color: selected ? activeColor : _border,
                width: selected ? 1.5 : 1),
          ),
          child: Text(label,
              style: TextStyle(
                  color: selected ? activeColor : _textMuted,
                  fontSize: 12,
                  fontWeight: selected
                      ? FontWeight.w700
                      : FontWeight.w400)),
        ),
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// MULTI-SELECT BOTTOM SHEET
// ─────────────────────────────────────────────────────────────────────────────

class _MultiSelectSheet extends StatefulWidget {
  final String title;
  final IconData icon;
  final Color activeColor;
  final List<String> items;
  final List<String> selected;
  final void Function(List<String>) onDone;

  const _MultiSelectSheet({
    required this.title,
    required this.icon,
    required this.activeColor,
    required this.items,
    required this.selected,
    required this.onDone,
  });

  @override
  State<_MultiSelectSheet> createState() => _MultiSelectSheetState();
}

class _MultiSelectSheetState extends State<_MultiSelectSheet> {
  static const _bg      = Color(0xFF0D0F14);
  static const _surface = Color(0xFF161922);
  static const _border  = Color(0xFF252A36);
  static const _txt     = Color(0xFFF0F2FF);
  static const _mut     = Color(0xFF6B7280);
  static const _red     = Color(0xFFEF4444);

  late List<String> _selected;
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _selected = List.from(widget.selected);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _query.isEmpty
        ? widget.items
        : widget.items
        .where((i) =>
        i.toLowerCase().contains(_query.toLowerCase()))
        .toList();

    return Container(
      constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.82),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius:
        const BorderRadius.vertical(top: Radius.circular(22)),
        border: Border(
            top: BorderSide(color: _border),
            left: BorderSide(color: _border),
            right: BorderSide(color: _border)),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        // Drag handle
        const SizedBox(height: 10),
        Container(
          width: 38, height: 4,
          decoration: BoxDecoration(
              color: _mut.withOpacity(0.3),
              borderRadius: BorderRadius.circular(2)),
        ),
        const SizedBox(height: 14),

        // Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Row(children: [
            Container(
              width: 34, height: 34,
              decoration: BoxDecoration(
                color: widget.activeColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                    color: widget.activeColor.withOpacity(0.25)),
              ),
              child: Icon(widget.icon,
                  color: widget.activeColor, size: 17),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(widget.title,
                  style: const TextStyle(
                      color: _txt,
                      fontSize: 16,
                      fontWeight: FontWeight.w700)),
            ),
            if (_selected.isNotEmpty)
              GestureDetector(
                onTap: () => setState(() => _selected.clear()),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: _red.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: _red.withOpacity(0.3)),
                  ),
                  child: const Text('Clear',
                      style:
                      TextStyle(color: _red, fontSize: 12)),
                ),
              ),
          ]),
        ),
        const SizedBox(height: 12),

        // Search
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: TextField(
            controller: _searchCtrl,
            style: const TextStyle(color: _txt, fontSize: 13),
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              hintText: 'Search…',
              hintStyle:
              const TextStyle(color: _mut, fontSize: 13),
              prefixIcon: const Icon(Icons.search_rounded,
                  color: _mut, size: 18),
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                icon: const Icon(Icons.close_rounded,
                    color: _mut, size: 16),
                onPressed: () =>
                    setState(() {
                      _searchCtrl.clear();
                      _query = '';
                    }),
              )
                  : null,
              filled: true,
              fillColor: _bg,
              contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12, vertical: 10),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: _border)),
              focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(
                      color: widget.activeColor, width: 1.5)),
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Divider(height: 1, color: _border),

        // Selected count bar
        if (_selected.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 18, vertical: 8),
            color: widget.activeColor.withOpacity(0.06),
            child: Row(children: [
              Icon(Icons.check_circle_rounded,
                  color: widget.activeColor, size: 14),
              const SizedBox(width: 6),
              Text('${_selected.length} selected',
                  style: TextStyle(
                      color: widget.activeColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600)),
            ]),
          ),

        // List
        Flexible(
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: 8),
            shrinkWrap: true,
            itemCount: filtered.length,
            itemBuilder: (_, i) {
              final item     = filtered[i];
              final isSelected = _selected.contains(item);
              return InkWell(
                onTap: () => setState(() => isSelected
                    ? _selected.remove(item)
                    : _selected.add(item)),
                child: Container(
                  color: isSelected
                      ? widget.activeColor.withOpacity(0.07)
                      : Colors.transparent,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 18, vertical: 14),
                  child: Row(children: [
                    Icon(widget.icon,
                        size: 17,
                        color: isSelected
                            ? widget.activeColor
                            : _mut),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(item,
                          style: TextStyle(
                              color: isSelected ? widget.activeColor : _txt,
                              fontSize: 14,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w400)),
                    ),
                    if (isSelected)
                      Icon(Icons.check_rounded,
                          color: widget.activeColor, size: 18),
                  ]),
                ),
              );
            },
          ),
        ),

        // Done button
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 16),
            child: GestureDetector(
              onTap: () {
                widget.onDone(_selected);
                Navigator.pop(context);
              },
              child: Container(
                height: 50,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                      colors: [
                        widget.activeColor,
                        widget.activeColor.withOpacity(0.7)
                      ]),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                        color:
                        widget.activeColor.withOpacity(0.35),
                        blurRadius: 14,
                        offset: const Offset(0, 5))
                  ],
                ),
                child: Center(
                  child: Text(
                    _selected.isEmpty
                        ? 'Done  ·  All items'
                        : 'Done  ·  ${_selected.length} selected',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// PRIMARY BUTTON
// ─────────────────────────────────────────────────────────────────────────────

class _PrimaryButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final bool isLoading;
  final VoidCallback? onTap;

  static const _accent  = Color(0xFF4F7EFF);
  static const _purple  = Color(0xFF7C3AED);

  const _PrimaryButton({
    required this.label,
    required this.icon,
    required this.isLoading,
    required this.onTap,
  });

  @override
  State<_PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<_PrimaryButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap?.call();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(
          height: 54,
          decoration: BoxDecoration(
            gradient: LinearGradient(
                colors: widget.isLoading
                    ? [
                  _PrimaryButton._accent.withOpacity(0.5),
                  _PrimaryButton._purple.withOpacity(0.5)
                ]
                    : [
                  _PrimaryButton._accent,
                  _PrimaryButton._purple
                ]),
            borderRadius: BorderRadius.circular(16),
            boxShadow: widget.isLoading
                ? []
                : [
              BoxShadow(
                  color: _PrimaryButton._accent.withOpacity(0.4),
                  blurRadius: 20,
                  offset: const Offset(0, 8))
            ],
          ),
          child: Center(
            child: widget.isLoading
                ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Colors.white))
                : Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(widget.icon,
                  color: Colors.white, size: 18),
              const SizedBox(width: 8),
              Text(widget.label,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.3)),
            ]),
          ),
        ),
      ),
    );
  }
}