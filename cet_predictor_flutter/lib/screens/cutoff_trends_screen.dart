import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:http/http.dart' as http;
import '../widgets/server_wake_banner.dart';

// ─────────────────────────────────────────────────────────────────────────────
// MODELS
// ─────────────────────────────────────────────────────────────────────────────

class _Branch {
  final String name;
  final Map<String, double> cutoffs;
  _Branch({required this.name, required this.cutoffs});

  factory _Branch.fromJson(Map<String, dynamic> j) {
    final cuts = <String, double>{};
    for (final c in (j['cutoffs'] as List? ?? [])) {
      final yr  = c['year']?.toString() ?? '';
      final pct = (c['percentile'] as num?)?.toDouble() ?? 0.0;
      if (yr.isNotEmpty && pct > 0) cuts[yr] = pct;
    }
    return _Branch(name: j['branch_name']?.toString() ?? '', cutoffs: cuts);
  }
}

class _College {
  final String code, name, city, type;
  final List<_Branch> branches;
  final double displayCutoff;

  _College({
    required this.code, required this.name, required this.city,
    required this.type, required this.branches, required this.displayCutoff,
  });

  factory _College.fromJson(Map<String, dynamic> j) {
    final branches = (j['branches'] as List? ?? [])
        .map((b) => _Branch.fromJson(b as Map<String, dynamic>))
        .where((b) => b.name.isNotEmpty && b.cutoffs.isNotEmpty)
        .toList();
    return _College(
      code:          j['College Code']?.toString() ?? '',
      name:          j['College Name']?.toString() ?? '',
      city:          j['City']?.toString() ?? '',
      type:          j['type']?.toString() ?? 'Unknown',
      branches:      branches,
      displayCutoff: (j['display_cutoff'] as num?)?.toDouble() ?? 0.0,
    );
  }

  double? cutoff(String branch, String year) {
    try { return branches.firstWhere((b) => b.name == branch).cutoffs[year]; }
    catch (_) { return null; }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// THEME
// ─────────────────────────────────────────────────────────────────────────────

const _bg      = Color(0xFF0D0F14);
const _surf    = Color(0xFF161922);
const _surf2   = Color(0xFF1E2230);
const _bord    = Color(0xFF252A36);
const _acc     = Color(0xFF4F7EFF);
const _accSoft = Color(0x1A4F7EFF);
const _txt     = Color(0xFFF0F2FF);
const _mut     = Color(0xFF6B7280);
const _grn     = Color(0xFF22C55E);
const _warn    = Color(0xFFF59E0B);
const _red     = Color(0xFFEF4444);

// ─────────────────────────────────────────────────────────────────────────────
// SCREEN
// ─────────────────────────────────────────────────────────────────────────────

class CutoffTrendsScreen extends StatefulWidget {
  const CutoffTrendsScreen({super.key});
  @override
  State<CutoffTrendsScreen> createState() => _CutoffTrendsScreenState();
}

class _CutoffTrendsScreenState extends State<CutoffTrendsScreen>
    with SingleTickerProviderStateMixin {
  static const _api = 'https://cet-college-predictor.onrender.com/api';

  List<_College> _all    = [];
  List<String>   _cities = [];
  bool    _loading = true;
  String? _error;

  String _selectedCity = 'All Cities';
  String _selectedType = 'All Types';
  String _searchQ      = '';

  // null = list view, non-null = detail view
  _College? _college;
  String    _branch = '';

  final _searchCtrl = TextEditingController();
  late AnimationController _animCtrl;
  late Animation<double>   _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 350));
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _loadData();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _animCtrl.dispose();
    super.dispose();
  }

  // ── Network ────────────────────────────────────────────────────────────────

  Future<void> _loadData() async {
    setState(() { _loading = true; _error = null; });
    try {
      final res = await http
          .get(Uri.parse('$_api/colleges/directory'))
          .timeout(const Duration(seconds: 60));

      if (res.statusCode == 200) {
        final body = json.decode(res.body) as Map<String, dynamic>;
        final list = (body['colleges'] as List? ?? [])
            .map((j) => _College.fromJson(j as Map<String, dynamic>))
            .where((c) => c.branches.isNotEmpty)
            .toList();
        list.sort((a, b) => b.displayCutoff.compareTo(a.displayCutoff));

        final citySet = <String>{};
        for (final c in list) {
          if (c.city.isNotEmpty && c.city != 'nan') citySet.add(c.city);
        }

        setState(() {
          _all     = list;
          _cities  = citySet.toList()..sort();
          _loading = false;
        });
        _animCtrl.forward();
      } else {
        setState(() {
          _error = 'Server error (${res.statusCode})';
          _loading = false;
        });
      }
    } catch (e) {
      setState(() { _error = 'Could not connect'; _loading = false; });
    }
  }

  void _openCollege(_College c) {
    setState(() {
      _college = c;
      final names = c.branches.map((b) => b.name).toList();
      if (names.contains('Computer Science and Engineering')) {
        _branch = 'Computer Science and Engineering';
      } else if (names.contains('Computer Engineering')) {
        _branch = 'Computer Engineering';
      } else if (names.contains('Information Technology')) {
        _branch = 'Information Technology';
      } else {
        _branch = names.isNotEmpty ? names.first : '';
      }
    });
  }

  // ── Computed ───────────────────────────────────────────────────────────────

  List<_College> get _filtered => _all.where((c) {
    if (_selectedCity != 'All Cities' && c.city != _selectedCity) return false;
    if (_selectedType != 'All Types'  && c.type != _selectedType)  return false;
    if (_searchQ.length >= 2) {
      final q = _searchQ.toLowerCase();
      return c.name.toLowerCase().contains(q) ||
          c.city.toLowerCase().contains(q) ||
          c.code.contains(q);
    }
    return true;
  }).toList();

  List<String> get _allTypes {
    final s = <String>{};
    for (final c in _all) {
      if (c.type.isNotEmpty && c.type != 'Unknown') s.add(c.type);
    }
    return s.toList()..sort();
  }

  List<String> get _years {
    if (_college == null || _branch.isEmpty) return [];
    try {
      return (_college!.branches.firstWhere((b) => b.name == _branch)
          .cutoffs.keys.toList())..sort();
    } catch (_) { return []; }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // BUILD
  // ─────────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    // College selected → show full detail page
    if (_college != null) {
      return _DetailPage(
        college: _college!,
        branch:  _branch,
        years:   _years,
        onBranchChanged: (b) => setState(() => _branch = b),
        onBack:  () => setState(() => _college = null),
      );
    }

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _surf,
        elevation: 0,
        title: const Text('Cutoff Trends',
            style: TextStyle(
                color: _txt, fontWeight: FontWeight.w700, fontSize: 18)),
        actions: [
          if (!_loading)
            IconButton(
              icon: const Icon(Icons.refresh_rounded, color: _mut, size: 22),
              onPressed: _loadData,
            ),
        ],
        bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Container(height: 1, color: _bord)),
      ),
      body: Column(children: [
        const ServerWakeBanner(),
        if (_loading)
          const Expanded(child: Center(child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: _acc, strokeWidth: 2),
              SizedBox(height: 16),
              Text('Loading cutoff data...',
                  style: TextStyle(color: _mut, fontSize: 13)),
            ],
          )))
        else if (_error != null)
          Expanded(child: _pageError())
        else
          ..._pageListChildren(),
      ]),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // STATES
  // ─────────────────────────────────────────────────────────────────────────

  Widget _pageError() => Center(child: Padding(
    padding: const EdgeInsets.all(32),
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Container(width: 72, height: 72,
          decoration: BoxDecoration(
              color: _red.withOpacity(0.1), shape: BoxShape.circle),
          child: const Icon(Icons.wifi_off_rounded, color: _red, size: 36)),
      const SizedBox(height: 20),
      const Text('Connection Failed',
          style: TextStyle(
              color: _txt, fontSize: 18, fontWeight: FontWeight.w700)),
      const SizedBox(height: 8),
      Text(_error!,
          style: const TextStyle(color: _mut, fontSize: 13),
          textAlign: TextAlign.center),
      const SizedBox(height: 24),
      ElevatedButton.icon(
        onPressed: _loadData,
        icon: const Icon(Icons.refresh_rounded),
        label: const Text('Retry'),
        style: ElevatedButton.styleFrom(
          backgroundColor: _acc, foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14)),
        ),
      ),
    ]),
  ));

  // ─────────────────────────────────────────────────────────────────────────
  // LIST PAGE
  // ─────────────────────────────────────────────────────────────────────────

  List<Widget> _pageListChildren() {
    final colleges = _filtered;
    return [
      _filterSection(),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(children: [
          // ✅ FIX: was '\${_all.length} colleges' (escaped $ = literal string)
          Text('${_all.length} colleges',
              style: const TextStyle(color: _mut, fontSize: 12)),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
                color: _accSoft, borderRadius: BorderRadius.circular(8),
                border: Border.all(color: _acc.withOpacity(0.3))),
            // ✅ FIX: was '\${colleges.length} shown' (escaped $ = literal string)
            child: Text('${colleges.length} shown',
                style: const TextStyle(
                    color: _acc, fontSize: 11, fontWeight: FontWeight.w600)),
          ),
        ]),
      ),
      Expanded(
        child: colleges.isEmpty
            ? _emptyState()
            : FadeTransition(
          opacity: _fadeAnim,
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            itemCount: colleges.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (_, i) => _collegeCard(colleges[i]),
          ),
        ),
      ),
    ];
  }

  // ── Filter Section ─────────────────────────────────────────────────────────

  Widget _filterSection() => Container(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
    decoration: BoxDecoration(
        color: _surf,
        border: Border(bottom: BorderSide(color: _bord))),
    child: Column(children: [
      TextField(
        controller: _searchCtrl,
        style: const TextStyle(color: _txt, fontSize: 14),
        onChanged: (v) => setState(() => _searchQ = v),
        decoration: InputDecoration(
          hintText: 'Search college, city, or code…',
          hintStyle: const TextStyle(color: _mut, fontSize: 13),
          prefixIcon: const Icon(Icons.search_rounded, color: _mut, size: 20),
          suffixIcon: _searchQ.isNotEmpty
              ? IconButton(
            icon: const Icon(Icons.close_rounded,
                color: _mut, size: 18),
            onPressed: () => setState(
                    () { _searchQ = ''; _searchCtrl.clear(); }),
          )
              : null,
          filled: true, fillColor: _bg,
          contentPadding: const EdgeInsets.symmetric(
              horizontal: 14, vertical: 12),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: _bord)),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: _acc, width: 1.5)),
        ),
      ),
      const SizedBox(height: 10),
      Row(children: [
        Expanded(child: _filterChip(
          icon: Icons.location_on_rounded,
          label: _selectedCity == 'All Cities'
              ? 'All Cities' : _selectedCity,
          isActive: _selectedCity != 'All Cities',
          onTap: () => _showPicker(
            title: 'Select City', items: _cities,
            selected: _selectedCity == 'All Cities'
                ? null : _selectedCity,
            allLabel: 'All Cities',
            itemIcon: Icons.location_on_outlined,
            onSelected: (v) {
              setState(() => _selectedCity = v ?? 'All Cities');
              Navigator.pop(context);
            },
          ),
        )),
        const SizedBox(width: 10),
        Expanded(child: _filterChip(
          icon: Icons.account_balance_rounded,
          label: _selectedType == 'All Types'
              ? 'All Types' : _selectedType,
          isActive: _selectedType != 'All Types',
          onTap: () => _showPicker(
            title: 'Select Type', items: _allTypes,
            selected: _selectedType == 'All Types'
                ? null : _selectedType,
            allLabel: 'All Types',
            itemIcon: Icons.account_balance_outlined,
            onSelected: (v) {
              setState(() => _selectedType = v ?? 'All Types');
              Navigator.pop(context);
            },
          ),
        )),
      ]),
    ]),
  );

  Widget _filterChip({
    required IconData icon, required String label,
    required bool isActive, required VoidCallback onTap,
  }) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isActive ? _accSoft : _bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
            color: isActive ? _acc.withOpacity(0.5) : _bord),
      ),
      child: Row(children: [
        Icon(icon, size: 14, color: isActive ? _acc : _mut),
        const SizedBox(width: 6),
        Expanded(child: Text(label,
            style: TextStyle(
                color: isActive ? _acc : _mut, fontSize: 12,
                fontWeight: isActive
                    ? FontWeight.w600 : FontWeight.w400),
            overflow: TextOverflow.ellipsis)),
        Icon(Icons.keyboard_arrow_down_rounded,
            size: 16, color: isActive ? _acc : _mut),
      ]),
    ),
  );

  void _showPicker({
    required String title, required List<String> items,
    required String? selected,
    required String allLabel, required IconData itemIcon,
    required void Function(String?) onSelected,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _BottomSheetPicker(
        title: title, items: items, selected: selected,
        allLabel: allLabel, itemIcon: itemIcon,
        onSelected: onSelected,
      ),
    );
  }

  // ── College Card ───────────────────────────────────────────────────────────

  Widget _collegeCard(_College c) {
    final cutoff = c.displayCutoff;
    Color cutoffColor = _grn;
    if (cutoff < 75) cutoffColor = _warn;
    if (cutoff < 60) cutoffColor = _red;

    return GestureDetector(
      onTap: () => _openCollege(c),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: _surf, borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _bord)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(
                color: _accSoft, borderRadius: BorderRadius.circular(13),
                border: Border.all(color: _acc.withOpacity(0.3))),
            child: Center(child: Text(
              c.name.isNotEmpty ? c.name[0].toUpperCase() : 'C',
              style: const TextStyle(color: _acc, fontSize: 20,
                  fontWeight: FontWeight.w700),
            )),
          ),
          const SizedBox(width: 14),
          Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(c.name,
                style: const TextStyle(color: _txt, fontSize: 14,
                    fontWeight: FontWeight.w600, height: 1.3),
                maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 8),
            Wrap(spacing: 6, runSpacing: 5, children: [
              if (c.city.isNotEmpty && c.city != 'nan')
                _tag(Icons.location_on_rounded, c.city, _mut),
              _tag(Icons.account_balance_rounded, c.type, _mut),
              _tag(Icons.tag_rounded, c.code, _mut),
            ]),
            const SizedBox(height: 10),
            Row(children: [
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                    color: _acc.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(7),
                    border: Border.all(color: _acc.withOpacity(0.2))),
                child: Text('${c.branches.length} branches',
                    style: const TextStyle(color: _acc, fontSize: 11,
                        fontWeight: FontWeight.w600)),
              ),
              const Spacer(),
              if (cutoff > 0) ...[
                const Text('Latest ',
                    style: TextStyle(color: _mut, fontSize: 11)),
                Text('${cutoff.toStringAsFixed(1)}%',
                    style: TextStyle(color: cutoffColor, fontSize: 15,
                        fontWeight: FontWeight.w800)),
              ],
            ]),
          ])),
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(Icons.chevron_right_rounded,
                color: _mut, size: 20),
          ),
        ]),
      ),
    );
  }

  Widget _tag(IconData icon, String text, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
    decoration: BoxDecoration(color: _bg, borderRadius: BorderRadius.circular(6),
        border: Border.all(color: _bord)),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 10, color: color), const SizedBox(width: 4),
      ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 100),
          child: Text(text, style: TextStyle(color: color, fontSize: 10),
              overflow: TextOverflow.ellipsis, maxLines: 1)),
    ]),
  );

  Widget _emptyState() => Center(child: Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Container(width: 72, height: 72,
          decoration: const BoxDecoration(
              color: _accSoft, shape: BoxShape.circle),
          child: const Icon(Icons.school_outlined, color: _acc, size: 36)),
      const SizedBox(height: 16),
      const Text('No colleges found',
          style: TextStyle(color: _txt, fontSize: 16,
              fontWeight: FontWeight.w600)),
      const SizedBox(height: 6),
      const Text('Try adjusting your filters',
          style: TextStyle(color: _mut, fontSize: 13)),
    ],
  ));
}

// ─────────────────────────────────────────────────────────────────────────────
// DETAIL PAGE
// ─────────────────────────────────────────────────────────────────────────────

class _DetailPage extends StatelessWidget {
  final _College college;
  final String branch;
  final List<String> years;
  final void Function(String) onBranchChanged;
  final VoidCallback onBack;

  const _DetailPage({
    required this.college, required this.branch, required this.years,
    required this.onBranchChanged, required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _surf, elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: _txt, size: 18),
          onPressed: onBack,
        ),
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(college.name,
              style: const TextStyle(color: _txt, fontSize: 14,
                  fontWeight: FontWeight.w700),
              maxLines: 1, overflow: TextOverflow.ellipsis),
          Text(
              college.city.isNotEmpty && college.city != 'nan'
                  ? college.city : college.code,
              style: const TextStyle(color: _mut, fontSize: 11)),
        ]),
        bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Container(height: 1, color: _bord)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SizedBox(height: 16),
          _statsRow(),
          const SizedBox(height: 20),
          _branchSelector(context),
          const SizedBox(height: 20),
          _trendChart(),
          const SizedBox(height: 20),
          _yearTable(),
          const SizedBox(height: 20),
          _allBranchesCard(context),
          const SizedBox(height: 14),
          _noteCard(),
          const SizedBox(height: 28),
        ]),
      ),
    );
  }

  Widget _statsRow() => Row(children: [
    _statBox('Latest Cutoff',
        college.displayCutoff > 0
            ? '${college.displayCutoff.toStringAsFixed(1)}%' : '—', _grn),
    const SizedBox(width: 10),
    _statBox('Branches', '${college.branches.length}', _acc),
    const SizedBox(width: 10),
    _statBox('Years of Data', '${years.length}', _warn),
  ]);

  Widget _statBox(String label, String value, Color color) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.2))),
      child: Column(children: [
        Text(value, style: TextStyle(color: color, fontSize: 18,
            fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: _mut, fontSize: 10),
            textAlign: TextAlign.center),
      ]),
    ),
  );

  Widget _branchSelector(BuildContext context) {
    final branches = college.branches.map((b) => b.name).toList();
    if (branches.isEmpty) return const SizedBox();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Branch',
          style: TextStyle(color: _txt, fontSize: 15,
              fontWeight: FontWeight.w700)),
      const SizedBox(height: 10),
      SizedBox(height: 40, child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: branches.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final b = branches[i];
          final active = b == branch;
          return GestureDetector(
            onTap: () => onBranchChanged(b),
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                  color: active ? _acc : _surf,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                      color: active ? _acc : _bord,
                      width: active ? 1.5 : 1)),
              child: Text(b, style: TextStyle(
                  color: active ? Colors.white : _mut, fontSize: 12,
                  fontWeight: active
                      ? FontWeight.w600 : FontWeight.w400)),
            ),
          );
        },
      )),
    ]);
  }

  Widget _trendChart() {
    if (years.isEmpty) return _noData('No cutoff data for "$branch"');

    final spots = <FlSpot>[];
    for (int i = 0; i < years.length; i++) {
      final v = college.cutoff(branch, years[i]);
      if (v != null && v > 0) spots.add(FlSpot(i.toDouble(), v));
    }
    if (spots.isEmpty) return _noData('No data for "$branch"');

    final ys   = spots.map((s) => s.y).toList();
    final minY = (ys.reduce((a, b) => a < b ? a : b) - 5).clamp(0.0, 100.0);
    final maxY = (ys.reduce((a, b) => a > b ? a : b) + 3).clamp(0.0, 100.0);
    final diff   = spots.last.y - spots.first.y;
    final isUp   = diff >= 0;
    final tColor = isUp ? _grn : _red;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: _surf,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _bord)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Cutoff Trend',
                style: TextStyle(color: _txt, fontWeight: FontWeight.w700,
                    fontSize: 15)),
            const SizedBox(height: 2),
            Text(branch,
                style: const TextStyle(color: _mut, fontSize: 12),
                maxLines: 1, overflow: TextOverflow.ellipsis),
          ])),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
                color: tColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: tColor.withOpacity(0.3))),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(isUp
                  ? Icons.trending_up_rounded
                  : Icons.trending_down_rounded,
                  color: tColor, size: 15),
              const SizedBox(width: 5),
              Text('${diff >= 0 ? "+" : ""}${diff.toStringAsFixed(2)}%',
                  style: TextStyle(color: tColor, fontSize: 12,
                      fontWeight: FontWeight.w700)),
            ]),
          ),
        ]),
        const SizedBox(height: 20),
        SizedBox(height: 220, child: LineChart(LineChartData(
          minY: minY, maxY: maxY,
          lineTouchData: LineTouchData(enabled: true,
            touchTooltipData: LineTouchTooltipData(
              getTooltipItems: (ts) => ts.map((s) {
                final yi = s.x.toInt();
                final yr = yi >= 0 && yi < years.length ? years[yi] : '';
                return LineTooltipItem(
                    '$yr\n${s.y.toStringAsFixed(2)}%',
                    const TextStyle(color: _acc, fontSize: 12,
                        fontWeight: FontWeight.w700));
              }).toList(),
            ),
          ),
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(sideTitles: SideTitles(
              showTitles: true, reservedSize: 30,
              getTitlesWidget: (v, _) {
                final i = v.toInt();
                if (i < 0 || i >= years.length) return const SizedBox();
                return Padding(padding: const EdgeInsets.only(top: 8),
                    child: Text(years[i],
                        style: const TextStyle(color: _mut, fontSize: 11)));
              },
            )),
            leftTitles: AxisTitles(sideTitles: SideTitles(
              showTitles: true, reservedSize: 42,
              getTitlesWidget: (v, _) => Text(v.toStringAsFixed(0),
                  style: const TextStyle(color: _mut, fontSize: 11)),
            )),
            topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
          ),
          gridData: FlGridData(show: true, drawVerticalLine: false,
              getDrawingHorizontalLine: (_) =>
              const FlLine(color: _bord, strokeWidth: 0.6)),
          borderData: FlBorderData(show: false),
          lineBarsData: [LineChartBarData(
            spots: spots, isCurved: true, color: _acc, barWidth: 3,
            dotData: FlDotData(show: true,
              getDotPainter: (spot, _, __, ___) {
                final isLast = spot.x == spots.last.x;
                return FlDotCirclePainter(
                    radius: isLast ? 7 : 4,
                    color: isLast ? _grn : _acc,
                    strokeWidth: 2.5, strokeColor: _surf);
              },
            ),
            belowBarData: BarAreaData(show: true,
                gradient: LinearGradient(
                    colors: [_acc.withOpacity(0.18), _acc.withOpacity(0.01)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter)),
          )],
        ))),
        const SizedBox(height: 16),
        Container(height: 1, color: _bord),
        const SizedBox(height: 14),
        Wrap(spacing: 8, runSpacing: 8,
            children: List.generate(spots.length, (i) {
              final yi = spots[i].x.toInt();
              final yr = yi >= 0 && yi < years.length ? years[yi] : '';
              final v  = spots[i].y;
              final isLatest = i == spots.length - 1;
              return Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                    color: isLatest ? _acc.withOpacity(0.12) : _bg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                        color: isLatest
                            ? _acc.withOpacity(0.4) : _bord)),
                child: Column(children: [
                  Text(yr, style: TextStyle(
                      color: isLatest ? _acc : _mut,
                      fontSize: 11, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 3),
                  Text('${v.toStringAsFixed(2)}%', style: TextStyle(
                      color: isLatest ? _acc : _txt,
                      fontSize: 14, fontWeight: FontWeight.w800)),
                ]),
              );
            })),
      ]),
    );
  }

  Widget _yearTable() {
    if (years.isEmpty) return const SizedBox();

    final rows = <Map<String, dynamic>>[];
    double? prev;
    for (final yr in years) {
      final v = college.cutoff(branch, yr);
      final vStr = v != null ? v.toStringAsFixed(2) : '–';
      String changeStr = '–'; Color changeCol = _mut;
      if (v != null && prev != null) {
        final d = v - prev!;
        changeStr = '${d >= 0 ? "+" : ""}${d.toStringAsFixed(2)}%';
        changeCol = d >= 0 ? _grn : _red;
      }
      if (v != null) prev = v;
      rows.add({
        'year': yr, 'val': vStr,
        'change': changeStr, 'changeCol': changeCol,
      });
    }

    return Container(
      decoration: BoxDecoration(color: _surf,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _bord)),
      child: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Row(children: [
            const Icon(Icons.table_rows_rounded, color: _acc, size: 17),
            const SizedBox(width: 10),
            const Text('Year-wise Data',
                style: TextStyle(color: _txt, fontSize: 15,
                    fontWeight: FontWeight.w700)),
          ]),
        ),
        Container(height: 1, color: _bord),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(children: const [
            Expanded(child: Text('Year',
                style: TextStyle(color: _mut, fontSize: 12,
                    fontWeight: FontWeight.w600))),
            SizedBox(width: 80, child: Center(child: Text('Cutoff %',
                style: TextStyle(color: _mut, fontSize: 12,
                    fontWeight: FontWeight.w600)))),
            SizedBox(width: 80, child: Center(child: Text('Change',
                style: TextStyle(color: _mut, fontSize: 12,
                    fontWeight: FontWeight.w600)))),
          ]),
        ),
        Container(height: 1, color: _bord),
        ...rows.asMap().entries.map((entry) {
          final i = entry.key; final row = entry.value;
          final isLatest = i == rows.length - 1;
          return Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
                color: isLatest
                    ? _acc.withOpacity(0.06) : Colors.transparent,
                border: i < rows.length - 1
                    ? Border(bottom: BorderSide(
                    color: _bord.withOpacity(0.5)))
                    : null),
            child: Row(children: [
              Expanded(child: Row(children: [
                Container(width: 7, height: 7,
                    decoration: BoxDecoration(
                        color: isLatest ? _acc : _surf2,
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: isLatest ? _acc : _mut, width: 1.5))),
                const SizedBox(width: 10),
                Text(row['year'] as String,
                    style: TextStyle(
                        color: isLatest ? _acc : _txt, fontSize: 14,
                        fontWeight: isLatest
                            ? FontWeight.w700 : FontWeight.w400)),
                if (isLatest) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                        color: _acc.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(5)),
                    child: const Text('Latest',
                        style: TextStyle(color: _acc, fontSize: 9,
                            fontWeight: FontWeight.w700)),
                  ),
                ],
              ])),
              SizedBox(width: 80, child: Text(row['val'] as String,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: isLatest ? _acc : _txt,
                      fontSize: 14, fontWeight: FontWeight.w700))),
              SizedBox(width: 80, child: Text(row['change'] as String,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: row['changeCol'] as Color,
                      fontSize: 13, fontWeight: FontWeight.w600))),
            ]),
          );
        }),
      ]),
    );
  }

  Widget _allBranchesCard(BuildContext context) {
    final branches = college.branches;
    if (branches.isEmpty) return const SizedBox();

    final sorted = [...branches];
    sorted.sort((a, b) {
      double latest(Map<String, double> m) =>
          m.isEmpty ? 0.0 : m.values.reduce((x, y) => x > y ? x : y);
      return latest(b.cutoffs).compareTo(latest(a.cutoffs));
    });

    return Container(
      decoration: BoxDecoration(color: _surf,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _bord)),
      child: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Row(children: [
            const Icon(Icons.school_rounded, color: _acc, size: 17),
            const SizedBox(width: 10),
            Text('All Branches (${branches.length})',
                style: const TextStyle(color: _txt, fontSize: 15,
                    fontWeight: FontWeight.w700)),
          ]),
        ),
        Container(height: 1, color: _bord),
        ...sorted.asMap().entries.map((entry) {
          final i = entry.key; final b = entry.value;
          final yrs = b.cutoffs.keys.toList()..sort();
          final latest = yrs.isNotEmpty ? b.cutoffs[yrs.last] : null;
          final active = b.name == branch;
          return GestureDetector(
            onTap: () => onBranchChanged(b.name),
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 13),
              decoration: BoxDecoration(
                  color: active ? _acc.withOpacity(0.08) : Colors.transparent,
                  border: i < sorted.length - 1
                      ? Border(bottom: BorderSide(
                      color: _bord.withOpacity(0.5)))
                      : null),
              child: Row(children: [
                Container(width: 28, height: 28,
                    decoration: BoxDecoration(
                        color: active ? _acc : _surf2,
                        borderRadius: BorderRadius.circular(8)),
                    child: Center(child: Text('${i + 1}',
                        style: TextStyle(
                            color: active ? Colors.white : _mut,
                            fontSize: 11, fontWeight: FontWeight.w700)))),
                const SizedBox(width: 12),
                Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(b.name,
                      style: TextStyle(
                          color: active ? _acc : _txt, fontSize: 13,
                          fontWeight: active
                              ? FontWeight.w700 : FontWeight.w500),
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 5),
                  Wrap(spacing: 4, runSpacing: 3,
                      children: yrs.map((yr) => Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                            color: _bg,
                            borderRadius: BorderRadius.circular(5)),
                        child: Text(yr,
                            style: const TextStyle(
                                color: _mut, fontSize: 10)),
                      )).toList()),
                ])),
                if (latest != null) ...[
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                        color: active
                            ? _acc.withOpacity(0.15)
                            : _grn.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(
                            color: active
                                ? _acc.withOpacity(0.4)
                                : _grn.withOpacity(0.25))),
                    child: Text('${latest.toStringAsFixed(1)}%',
                        style: TextStyle(
                            color: active ? _acc : _grn,
                            fontSize: 12, fontWeight: FontWeight.w700)),
                  ),
                ],
              ]),
            ),
          );
        }),
      ]),
    );
  }

  Widget _noData(String msg) => Container(
    padding: const EdgeInsets.symmetric(vertical: 40),
    decoration: BoxDecoration(color: _surf,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _bord)),
    child: Column(children: [
      const Icon(Icons.show_chart_rounded, color: _mut, size: 40),
      const SizedBox(height: 14),
      Text(msg,
          style: const TextStyle(color: _mut, fontSize: 13, height: 1.5),
          textAlign: TextAlign.center),
    ]),
  );

  Widget _noteCard() => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
        color: _warn.withOpacity(0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _warn.withOpacity(0.3))),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Icon(Icons.info_outline_rounded, color: _warn, size: 16),
      const SizedBox(width: 10),
      const Expanded(child: Text(
          'DTE Maharashtra CAP Round I · GOPENS category. '
              'Actual cutoffs vary by category. '
              'Data sourced from official DTE lists.',
          style: TextStyle(color: _warn, fontSize: 12, height: 1.5))),
    ]),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// BOTTOM SHEET PICKER
// ─────────────────────────────────────────────────────────────────────────────

class _BottomSheetPicker extends StatefulWidget {
  final String title;
  final List<String> items;
  final String? selected;
  final String allLabel;
  final IconData itemIcon;
  final void Function(String?) onSelected;

  const _BottomSheetPicker({
    required this.title, required this.items, required this.selected,
    required this.allLabel, required this.itemIcon,
    required this.onSelected,
  });

  @override
  State<_BottomSheetPicker> createState() => _BottomSheetPickerState();
}

class _BottomSheetPickerState extends State<_BottomSheetPicker> {
  final _ctrl = TextEditingController();
  String _q = '';

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final filtered = widget.items
        .where((it) => it.toLowerCase().contains(_q.toLowerCase()))
        .toList();

    return Container(
      constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.80),
      decoration: const BoxDecoration(
          color: _surf,
          borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const SizedBox(height: 10),
        Container(width: 38, height: 4,
            decoration: BoxDecoration(
                color: _mut.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2))),
        const SizedBox(height: 16),
        Text(widget.title,
            style: const TextStyle(color: _txt, fontSize: 17,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        if (widget.items.length > 8) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: _ctrl,
              style: const TextStyle(color: _txt, fontSize: 13),
              onChanged: (v) => setState(() => _q = v),
              decoration: InputDecoration(
                hintText: 'Search…',
                hintStyle: const TextStyle(color: _mut, fontSize: 13),
                prefixIcon: const Icon(Icons.search_rounded,
                    color: _mut, size: 18),
                suffixIcon: _q.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.close_rounded,
                      color: _mut, size: 16),
                  onPressed: () =>
                      setState(() { _ctrl.clear(); _q = ''; }),
                )
                    : null,
                filled: true, fillColor: _bg,
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 10),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: _bord)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                        color: _acc, width: 1.5)),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
        const Divider(height: 1, color: _bord),
        Flexible(
          child: ListView(
            padding: const EdgeInsets.only(bottom: 28),
            shrinkWrap: true,
            children: [
              if (_q.isEmpty)
                _item(
                    label: widget.allLabel,
                    icon: Icons.select_all_rounded,
                    isSelected: widget.selected == null,
                    isAll: true,
                    onTap: () => widget.onSelected(null)),
              ...filtered.map((it) => _item(
                  label: it, icon: widget.itemIcon,
                  isSelected: widget.selected == it,
                  isAll: false,
                  onTap: () => widget.onSelected(it))),
              if (filtered.isEmpty)
                const Padding(
                    padding: EdgeInsets.all(28),
                    child: Center(child: Text('No results',
                        style: TextStyle(color: _mut, fontSize: 13)))),
            ],
          ),
        ),
      ]),
    );
  }

  Widget _item({
    required String label, required IconData icon,
    required bool isSelected, required bool isAll,
    required VoidCallback onTap,
  }) => InkWell(
    onTap: onTap,
    child: Container(
      color: isSelected ? _acc.withOpacity(0.08) : Colors.transparent,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
      child: Row(children: [
        Icon(icon, size: 18, color: isSelected ? _acc : _mut),
        const SizedBox(width: 14),
        Expanded(child: Text(label,
            style: TextStyle(
                color: isSelected ? _acc : (isAll ? _mut : _txt),
                fontSize: 14,
                fontWeight: isSelected
                    ? FontWeight.w600 : FontWeight.w400))),
        if (isSelected)
          const Icon(Icons.check_rounded, color: _acc, size: 18),
      ]),
    ),
  );
}