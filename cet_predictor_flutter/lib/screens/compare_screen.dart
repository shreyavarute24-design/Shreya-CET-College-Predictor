import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:http/http.dart' as http;

// ─────────────────────────────────────────────────────────────────────────────
// MODELS
// ─────────────────────────────────────────────────────────────────────────────

class CmpBranch {
  final String name;
  final Map<String, double> cutoffs;
  CmpBranch({required this.name, required this.cutoffs});

  factory CmpBranch.fromJson(Map<String, dynamic> j) {
    final cuts = <String, double>{};
    for (final c in (j['cutoffs'] as List? ?? [])) {
      final yr  = c['year']?.toString() ?? '';
      final pct = (c['percentile'] as num?)?.toDouble() ?? 0.0;
      if (yr.isNotEmpty && pct > 0) cuts[yr] = pct;
    }
    return CmpBranch(name: j['branch_name']?.toString() ?? '', cutoffs: cuts);
  }
}

class CmpCollege {
  final String code, name, city, type;
  final List<CmpBranch> branches;
  final double displayCutoff;
  final bool hasCutoff;

  CmpCollege({
    required this.code, required this.name, required this.city,
    required this.type, required this.branches,
    required this.displayCutoff, required this.hasCutoff,
  });

  factory CmpCollege.fromJson(Map<String, dynamic> j) {
    final branches = (j['branches'] as List? ?? [])
        .map((b) => CmpBranch.fromJson(b as Map<String, dynamic>))
        .where((b) => b.name.isNotEmpty)
        .toList();
    return CmpCollege(
      code:          j['College Code']?.toString() ?? '',
      name:          j['College Name']?.toString() ?? '',
      city:          j['City']?.toString() ?? '',
      type:          j['type']?.toString() ?? 'Unknown',
      branches:      branches,
      displayCutoff: (j['display_cutoff'] as num?)?.toDouble() ?? 0.0,
      hasCutoff:     j['has_cutoff'] == true,
    );
  }

  double? cutoff(String branch, String year) {
    try { return branches.firstWhere((b) => b.name == branch).cutoffs[year]; }
    catch (_) { return null; }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// THEME CONSTANTS
// ─────────────────────────────────────────────────────────────────────────────

const _bg    = Color(0xFF0D0F14);
const _surf  = Color(0xFF161922);
const _bord  = Color(0xFF252A36);
const _acc   = Color(0xFF4F7EFF);
const _txt   = Color(0xFFF0F2FF);
const _mut   = Color(0xFF6B7280);
const _warn  = Color(0xFFF59E0B);
const _grn   = Color(0xFF22C55E);

const _pal = [
  Color(0xFF4F7EFF),
  Color(0xFFF59E0B),
  Color(0xFF22C55E),
  Color(0xFFEC4899),
];

// ─────────────────────────────────────────────────────────────────────────────
// SCREEN
// ─────────────────────────────────────────────────────────────────────────────

class CompareScreen extends StatefulWidget {
  const CompareScreen({super.key});
  @override
  State<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends State<CompareScreen>
    with SingleTickerProviderStateMixin {

  static const _api = 'https://cet-college-predictor.onrender.com/api';

  List<CmpCollege> _all    = [];
  List<String>     _cities = [];
  bool    _loading = true;
  String? _error;

  String _searchQ    = '';
  final Set<String> _filterCities = {};  // empty = All Cities

  final List<CmpCollege> _sel = [];

  String _branch = '';
  String _year   = '2025';

  late TabController _tabs;
  final _ctrl = TextEditingController();
  bool _showResults = false;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabs.dispose();
    _ctrl.dispose();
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
        final allList = (body['colleges'] as List? ?? [])
            .map((j) => CmpCollege.fromJson(j as Map<String, dynamic>))
            .where((c) => c.name.isNotEmpty)
            .toList();
        allList.sort((a, b) => b.displayCutoff.compareTo(a.displayCutoff));

        final citySet = <String>{};
        for (final c in allList) {
          if (c.hasCutoff && c.city.isNotEmpty && c.city != 'nan') {
            citySet.add(c.city);
          }
        }

        setState(() {
          _all     = allList;
          _cities  = citySet.toList()..sort();
          _loading = false;
        });
      } else {
        setState(() {
          _error = 'Server error (${res.statusCode})';
          _loading = false;
        });
      }
    } catch (e) {
      setState(() { _error = 'Could not connect to server'; _loading = false; });
    }
  }

  // ── Computed ───────────────────────────────────────────────────────────────

  List<CmpCollege> get _searchResults {
    if (_searchQ.length < 2) return [];
    final q = _searchQ.toLowerCase();
    return _all
        .where((c) =>
    c.hasCutoff &&
        !_sel.contains(c) &&
        (_filterCities.isEmpty || _filterCities.contains(c.city)) &&
        (c.name.toLowerCase().contains(q) ||
            c.city.toLowerCase().contains(q) ||
            c.code.contains(q)))
        .take(8)
        .toList();
  }

  List<CmpCollege> get _cityColleges {
    if (_filterCities.isEmpty) return [];
    return _all
        .where((c) => c.hasCutoff && _filterCities.contains(c.city))
        .toList();
  }

  List<String> get _commonBranches {
    if (_sel.isEmpty) return [];
    var common = _sel.first.branches.map((b) => b.name).toSet();
    for (final c in _sel.skip(1)) {
      common = common.intersection(c.branches.map((b) => b.name).toSet());
    }
    if (common.isEmpty) {
      final all = <String>{};
      for (final c in _sel) for (final b in c.branches) all.add(b.name);
      return all.toList()..sort();
    }
    return common.toList()..sort();
  }

  List<String> get _availableYears {
    if (_branch.isEmpty) return [];
    final s = <String>{};
    for (final c in _sel) {
      try { s.addAll(c.branches.firstWhere((b) => b.name == _branch).cutoffs.keys); }
      catch (_) {}
    }
    return s.toList()..sort();
  }

  // ── Actions ────────────────────────────────────────────────────────────────

  void _add(CmpCollege c) {
    if (_sel.length >= 4 || _sel.contains(c)) return;
    setState(() {
      _sel.add(c);
      _ctrl.clear(); _searchQ = ''; _showResults = false;
      _syncSettings();
    });
  }

  void _remove(int i) => setState(() { _sel.removeAt(i); _syncSettings(); });

  void _syncSettings() {
    final branches = _commonBranches;
    if (!branches.contains(_branch)) {
      _branch = branches.contains('Computer Science and Engineering')
          ? 'Computer Science and Engineering'
          : branches.contains('Computer Engineering')
          ? 'Computer Engineering'
          : branches.isNotEmpty ? branches.first : '';
    }
    final years = _availableYears;
    if (!years.contains(_year) && years.isNotEmpty) _year = years.last;
  }

  static const _presetNameMap = <String, String>{
    '3012':  'veermata jijabai',
    '3199':  'dwarkadas j. sanghvi',
    '3215':  'bhartiya vidya bhavan',
    '3014':  'sardar patel',
    '16006': 'coep technological',
    '6271':  'pune institute of computer',
    '6273':  'bansilal ramnath',
    '6006':  'college of engineering, pune',
    '6146':  'mit academy',
    '6175':  'pimpri chinchwad',
    '4115':  'ramdeobaba',
    '4167':  'yeshwantrao chavan',
    '4116':  'ankush shikshan',
    '4123':  'priyadarshani college of engineering',
    '6007':  'walchand college of engineering',
    '1002':  'government college of engineering, amravati',
    '5121':  'k. k. wagh',
    '5108':  'maratha vidya prasarak',
    '5177':  'matoshri college',
    '5109':  'sandip institute',
    '2008':  'government college of engineering, aurangabad',
    '2113':  'g. s. mandal',
  };

  void _loadPreset(List<String> codes) {
    setState(() {
      _sel.clear();
      for (final code in codes) {
        CmpCollege? found;
        try { found = _all.firstWhere((c) => c.code == code); } catch (_) {}
        if (found == null) {
          final kw = _presetNameMap[code] ?? '';
          if (kw.isNotEmpty) {
            try {
              found = _all.firstWhere(
                      (c) => c.name.toLowerCase().contains(kw.toLowerCase()));
            } catch (_) {}
          }
        }
        if (found != null && _sel.length < 4) _sel.add(found);
      }
      _syncSettings();
    });

    if (_sel.isEmpty && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Colleges still loading — wait a moment and try again'),
        backgroundColor: Color(0xFF252A36),
        duration: Duration(seconds: 3),
      ));
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // BUILD
  // ─────────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      // ✅ FIX 1: resizeToAvoidBottomInset=true so keyboard pushes layout up
      // instead of overflowing. The inner SingleChildScrollView handles scroll.
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: _surf,
        elevation: 0,
        title: const Text('Compare Colleges',
            style: TextStyle(color: _txt, fontWeight: FontWeight.w700, fontSize: 17)),
        actions: [
          if (!_loading)
            IconButton(
              icon: const Icon(Icons.refresh_rounded, color: _mut, size: 20),
              onPressed: _loadData,
            ),
        ],
        bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Container(height: 1, color: _bord)),
      ),
      body: _loading ? _pageLoading()
          : _error != null ? _pageError()
          : _pageMain(),
    );
  }

  Widget _pageLoading() => const Center(child: Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      CircularProgressIndicator(color: _acc, strokeWidth: 2),
      SizedBox(height: 14),
      Text('Loading colleges...', style: TextStyle(color: _mut, fontSize: 13)),
    ],
  ));

  Widget _pageError() => Center(child: Padding(
    padding: const EdgeInsets.all(32),
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Container(
        width: 72, height: 72,
        decoration: BoxDecoration(
            color: Colors.redAccent.withOpacity(0.1), shape: BoxShape.circle),
        child: const Icon(Icons.wifi_off_rounded,
            color: Colors.redAccent, size: 36),
      ),
      const SizedBox(height: 20),
      const Text('Connection Failed',
          style: TextStyle(color: _txt, fontSize: 18, fontWeight: FontWeight.w700)),
      const SizedBox(height: 8),
      Text(_error!,
          style: const TextStyle(color: _mut, fontSize: 13),
          textAlign: TextAlign.center),
      const SizedBox(height: 24),
      ElevatedButton.icon(
        onPressed: _loadData,
        icon: const Icon(Icons.refresh_rounded),
        label: const Text('Try Again'),
        style: ElevatedButton.styleFrom(
          backgroundColor: _acc, foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    ]),
  ));

  // ─────────────────────────────────────────────────────────────────────────
  // MAIN PAGE
  // ─────────────────────────────────────────────────────────────────────────

  Widget _pageMain() => Column(children: [
    _slotRow(),
    // ✅ FIX 1: Wrap search bar in AnimatedContainer so when keyboard opens
    // the search area stays visible and doesn't overflow
    _searchBar(),
    Expanded(child: _sel.length >= 2 ? _compareBody() : _emptyBody()),
  ]);

  // ─────────────────────────────────────────────────────────────────────────
  // SLOT ROW
  // ─────────────────────────────────────────────────────────────────────────

  Widget _slotRow() => Container(
    color: _surf,
    padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
    child: Row(children: List.generate(4, (i) {
      final filled = i < _sel.length;
      final col    = filled ? _pal[i] : _bord;
      return Expanded(child: Padding(
        padding: EdgeInsets.only(left: i == 0 ? 0 : 5),
        child: GestureDetector(
          onTap: filled ? () => _showSlotSheet(i) : null,
          child: Container(
            height: 46,
            padding: const EdgeInsets.symmetric(horizontal: 7),
            decoration: BoxDecoration(
              color: filled ? col.withOpacity(0.10) : _bg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                  color: filled ? col.withOpacity(0.55) : _bord,
                  width: filled ? 1.5 : 1),
            ),
            child: Row(children: [
              Container(
                width: 20, height: 20,
                decoration: BoxDecoration(
                    color: filled ? col : _bord, shape: BoxShape.circle),
                child: Center(child: Text('${i + 1}',
                    style: const TextStyle(color: Colors.white,
                        fontSize: 10, fontWeight: FontWeight.w700))),
              ),
              const SizedBox(width: 5),
              Expanded(child: Text(
                filled ? _sel[i].name.split(',').first : 'Add',
                style: TextStyle(
                  color: filled ? col : _mut,
                  fontSize: 10,
                  fontWeight: filled ? FontWeight.w600 : FontWeight.normal,
                ),
                overflow: TextOverflow.ellipsis, maxLines: 1,
              )),
              if (filled)
                GestureDetector(
                  onTap: () => _remove(i),
                  child: Icon(Icons.close_rounded, color: col, size: 13),
                ),
            ]),
          ),
        ),
      ));
    })),
  );

  void _showSlotSheet(int i) {
    final c = _sel[i]; final col = _pal[i];
    showModalBottomSheet(
      context: context, backgroundColor: _surf,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => SafeArea(child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start, children: [
              Center(child: Container(width: 40, height: 4,
                  decoration: BoxDecoration(color: _bord,
                      borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 14),
              Row(children: [
                Container(width: 10, height: 10,
                    decoration: BoxDecoration(color: col, shape: BoxShape.circle)),
                const SizedBox(width: 8),
                Expanded(child: Text(c.name,
                    style: const TextStyle(color: _txt,
                        fontWeight: FontWeight.w700, fontSize: 14),
                    overflow: TextOverflow.ellipsis, maxLines: 2)),
              ]),
              const SizedBox(height: 12),
              _srow(Icons.location_on_rounded,
                  c.city.isNotEmpty ? c.city : 'Maharashtra'),
              _srow(Icons.account_balance_rounded, c.type),
              _srow(Icons.tag_rounded, 'Code: ${c.code}'),
              _srow(Icons.school_rounded, '${c.branches.length} branches'),
              if (c.hasCutoff)
                _srow(Icons.percent_rounded,
                    'Latest cutoff: ${c.displayCutoff.toStringAsFixed(2)}%'),
              const SizedBox(height: 16),
              SizedBox(width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () { Navigator.pop(context); _remove(i); },
                  icon: const Icon(Icons.remove_circle_outline,
                      color: Colors.redAccent, size: 16),
                  label: const Text('Remove',
                      style: TextStyle(color: Colors.redAccent)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.redAccent),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ]),
      )),
    );
  }

  Widget _srow(IconData icon, String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(children: [
      Icon(icon, color: _mut, size: 14), const SizedBox(width: 8),
      Flexible(child: Text(text,
          style: const TextStyle(color: _mut, fontSize: 12))),
    ]),
  );

  // ─────────────────────────────────────────────────────────────────────────
  // SEARCH BAR
  // ✅ FIX 1: Changed from Column with inline lists to a proper structure
  // that doesn't overflow when keyboard opens. City colleges list is now
  // shown in a bottom sheet so it never competes with keyboard for space.
  // ─────────────────────────────────────────────────────────────────────────

  Widget _searchBar() {
    if (_sel.length >= 4) return const SizedBox();
    return Container(
      color: _surf,
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,  // ✅ don't take more space than needed
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(height: 1, color: _bord),
          const SizedBox(height: 12),
          Row(children: [
            _cityPill(),
            const SizedBox(width: 8),
            Expanded(child: _searchField()),
          ]),
          // ✅ FIX 1: City colleges shown in bottom sheet (not inline)
          // so keyboard opening never causes overflow
          // Selected city chips — tap x to remove individual city
          if (_filterCities.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6, runSpacing: 6,
              children: _filterCities.map((city) => GestureDetector(
                onTap: () => setState(() => _filterCities.remove(city)),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: _acc.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _acc.withOpacity(0.35)),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Text(city, style: const TextStyle(
                        color: _acc, fontSize: 11,
                        fontWeight: FontWeight.w600)),
                    const SizedBox(width: 5),
                    const Icon(Icons.close_rounded,
                        color: _acc, size: 12),
                  ]),
                ),
              )).toList(),
            ),
          ],
          if (_filterCities.isNotEmpty && _searchQ.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: GestureDetector(
                onTap: () => _showCityCollegesSheet(),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: _acc.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: _acc.withOpacity(0.2)),
                  ),
                  child: Row(children: [
                    const Icon(Icons.location_city_rounded,
                        color: _acc, size: 14),
                    const SizedBox(width: 8),
                    Expanded(child: Text(
                      '${_cityColleges.length} colleges in ${_filterCities.length == 1 ? _filterCities.first : "${_filterCities.length} cities"} — tap to browse',
                      style: const TextStyle(color: _acc, fontSize: 12,
                          fontWeight: FontWeight.w600),
                      overflow: TextOverflow.ellipsis,
                    )),
                    const Icon(Icons.keyboard_arrow_down_rounded,
                        color: _acc, size: 16),
                  ]),
                ),
              ),
            ),
          // Search results inline (small, bounded height)
          if (_showResults && _searchQ.length >= 2) ...[
            const SizedBox(height: 8),
            _searchResultsList(),
          ],
        ],
      ),
    );
  }

  // ✅ City colleges bottom sheet — multi-select with + button
  // Sheet stays OPEN so user can add multiple colleges from same city
  void _showCityCollegesSheet() {
    final list = _cityColleges;
    showModalBottomSheet(
      context: context,
      backgroundColor: _surf,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (sheetCtx) => StatefulBuilder(
        builder: (sheetCtx, setSheet) => DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.65,
          minChildSize: 0.4,
          maxChildSize: 0.92,
          builder: (_, scrollCtrl) => Column(children: [
            // Handle
            Container(
              margin: const EdgeInsets.only(top: 10),
              width: 40, height: 4,
              decoration: BoxDecoration(
                  color: _mut.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2)),
            ),
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
              child: Row(children: [
                const Icon(Icons.location_city_rounded, color: _acc, size: 16),
                const SizedBox(width: 8),
                Expanded(child: Text(
                  '${list.length} colleges in ${_filterCities.length == 1 ? _filterCities.first : "${_filterCities.length} cities"}',
                  style: const TextStyle(color: _txt, fontSize: 15,
                      fontWeight: FontWeight.w700),
                )),
                // Show how many selected
                if (_sel.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _acc.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: _acc.withOpacity(0.3)),
                    ),
                    child: Text('${_sel.length}/4 added',
                        style: const TextStyle(color: _acc, fontSize: 11,
                            fontWeight: FontWeight.w600)),
                  ),
              ]),
            ),
            // Hint
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Row(children: [
                const Icon(Icons.info_outline_rounded,
                    color: _mut, size: 12),
                const SizedBox(width: 6),
                const Text('Tap + to add colleges — sheet stays open',
                    style: TextStyle(color: _mut, fontSize: 11)),
              ]),
            ),
            Container(height: 1, color: _bord),
            // ALL colleges with + button (sheet stays open)
            Expanded(child: list.isEmpty
                ? const Center(child: Text('No colleges found',
                style: TextStyle(color: _mut, fontSize: 13)))
                : ListView.separated(
              controller: scrollCtrl,
              padding: const EdgeInsets.only(bottom: 24),
              itemCount: list.length,
              separatorBuilder: (_, __) =>
                  Container(height: 1, color: _bord.withOpacity(0.5)),
              itemBuilder: (_, i) {
                final c = list[i];
                final alreadyAdded = _sel.contains(c);
                final isFull = _sel.length >= 4;
                return Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 8),
                  child: Row(children: [
                    // Avatar
                    Container(
                      width: 36, height: 36,
                      decoration: BoxDecoration(
                          color: alreadyAdded
                              ? _grn.withOpacity(0.12)
                              : _acc.withOpacity(0.10),
                          borderRadius: BorderRadius.circular(10)),
                      child: Center(child: Text(
                        c.name.isNotEmpty
                            ? c.name[0].toUpperCase() : '?',
                        style: TextStyle(
                            color: alreadyAdded ? _grn : _acc,
                            fontSize: 14,
                            fontWeight: FontWeight.w700),
                      )),
                    ),
                    const SizedBox(width: 10),
                    // Name + cutoff
                    Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(c.name,
                            style: const TextStyle(color: _txt,
                                fontSize: 12,
                                fontWeight: FontWeight.w600),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 2),
                        if (c.hasCutoff)
                          Text(
                              '${c.displayCutoff.toStringAsFixed(1)}% cutoff',
                              style: const TextStyle(color: _grn,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600)),
                      ],
                    )),
                    const SizedBox(width: 8),
                    // ✅ + button — adds without closing sheet
                    GestureDetector(
                      onTap: alreadyAdded || isFull ? null : () {
                        setState(() => _add(c));
                        setSheet(() {}); // refresh sheet UI
                      },
                      child: Container(
                        width: 34, height: 34,
                        decoration: BoxDecoration(
                          color: alreadyAdded
                              ? _grn.withOpacity(0.12)
                              : isFull
                              ? _bord
                              : _acc.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: alreadyAdded
                                ? _grn.withOpacity(0.4)
                                : isFull
                                ? _bord
                                : _acc.withOpacity(0.3),
                          ),
                        ),
                        child: Icon(
                          alreadyAdded
                              ? Icons.check_rounded
                              : Icons.add_rounded,
                          color: alreadyAdded
                              ? _grn
                              : isFull ? _mut : _acc,
                          size: 18,
                        ),
                      ),
                    ),
                  ]),
                );
              },
            )),
            // Done button at bottom
            SafeArea(child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: SizedBox(width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(sheetCtx),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _acc,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(
                    _sel.isEmpty
                        ? 'Done'
                        : 'Done  ·  ${_sel.length} college${_sel.length > 1 ? "s" : ""} added',
                    style: const TextStyle(fontSize: 13,
                        fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            )),
          ]),
        ),
      ),
    );
  }

  Widget _cityPill() {
    final cityItems = ['All Cities', ..._cities];
    return GestureDetector(
      onTap: () => _showCityPicker(cityItems),
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        constraints: const BoxConstraints(maxWidth: 130),
        decoration: BoxDecoration(
          color: _filterCities.isNotEmpty
              ? _acc.withOpacity(0.12) : _bg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: _filterCities.isNotEmpty
                ? _acc.withOpacity(0.5) : _bord,
            width: _filterCities.isNotEmpty ? 1.5 : 1,
          ),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.location_on_rounded,
              color: _filterCities.isNotEmpty ? _acc : _mut, size: 14),
          const SizedBox(width: 5),
          Flexible(child: Text(
            _filterCities.isEmpty
                ? 'City'
                : _filterCities.length == 1
                ? _filterCities.first
                : '${_filterCities.length} cities',
            style: TextStyle(
              color: _filterCities.isNotEmpty ? _acc : _mut,
              fontSize: 12,
              fontWeight: _filterCities.isNotEmpty
                  ? FontWeight.w600 : FontWeight.normal,
            ),
            overflow: TextOverflow.ellipsis, maxLines: 1,
          )),
          const SizedBox(width: 4),
          Icon(Icons.keyboard_arrow_down_rounded,
              color: _filterCities.isNotEmpty ? _acc : _mut, size: 16),
        ]),
      ),
    );
  }

  void _showCityPicker(List<String> cities) {
    showModalBottomSheet(
      context: context,
      backgroundColor: _surf,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      // ✅ FIX: StatefulBuilder so modal UI rebuilds instantly on every tap
      builder: (_) => StatefulBuilder(
        builder: (ctx, setModal) {
          return DraggableScrollableSheet(
            initialChildSize: 0.6,
            minChildSize: 0.3,
            maxChildSize: 0.85,
            expand: false,
            builder: (_, scrollCtrl) => Column(children: [
              // Handle + header
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                child: Column(children: [
                  Center(child: Container(width: 40, height: 4,
                      decoration: BoxDecoration(color: _bord,
                          borderRadius: BorderRadius.circular(2)))),
                  const SizedBox(height: 14),
                  Row(children: [
                    const Icon(Icons.location_on_rounded,
                        color: _acc, size: 16),
                    const SizedBox(width: 8),
                    const Expanded(child: Text('Select Cities',
                        style: TextStyle(color: _txt,
                            fontWeight: FontWeight.w700, fontSize: 16))),
                    if (_filterCities.isNotEmpty)
                      GestureDetector(
                        onTap: () {
                          setState(() => _filterCities.clear());
                          setModal(() {}); // ✅ refresh modal instantly
                        },
                        child: const Text('Clear all',
                            style: TextStyle(color: _mut, fontSize: 12,
                                decoration: TextDecoration.underline)),
                      ),
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: () => Navigator.pop(ctx),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: _acc,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          _filterCities.isEmpty
                              ? 'Done'
                              : 'Done (${_filterCities.length})',
                          style: const TextStyle(color: Colors.white,
                              fontSize: 12, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 8),
                  // Hint
                  Row(children: [
                    const Icon(Icons.info_outline_rounded,
                        color: _mut, size: 11),
                    const SizedBox(width: 5),
                    const Text('Tap cities to select/deselect multiple',
                        style: TextStyle(color: _mut, fontSize: 11)),
                  ]),
                  const SizedBox(height: 6),
                ]),
              ),
              Container(height: 1, color: _bord),
              // Cities list
              Expanded(child: ListView.builder(
                controller: scrollCtrl,
                itemCount: cities.length,
                itemBuilder: (_, i) {
                  final city = cities[i];
                  final isAll = city == 'All Cities';
                  // ✅ FIX: read from _filterCities (live state)
                  final selected = isAll
                      ? _filterCities.isEmpty
                      : _filterCities.contains(city);
                  return InkWell(
                    onTap: () {
                      // ✅ FIX: call BOTH setState + setModal so
                      // parent AND modal both update immediately
                      setState(() {
                        if (isAll) {
                          _filterCities.clear();
                        } else {
                          if (_filterCities.contains(city)) {
                            _filterCities.remove(city);
                          } else {
                            _filterCities.add(city);
                          }
                        }
                        _searchQ = '';
                        _ctrl.clear();
                        _showResults = false;
                      });
                      setModal(() {}); // ✅ refresh modal checkmarks instantly
                      if (isAll) Navigator.pop(ctx);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 13),
                      decoration: BoxDecoration(
                        color: selected
                            ? _acc.withOpacity(0.08) : Colors.transparent,
                        border: Border(bottom: BorderSide(
                            color: _bord.withOpacity(0.4))),
                      ),
                      child: Row(children: [
                        // ✅ Checkbox-style indicator instead of just checkmark
                        Container(
                          width: 22, height: 22,
                          decoration: BoxDecoration(
                            color: selected
                                ? _acc : Colors.transparent,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: selected ? _acc : _mut,
                              width: 1.5,
                            ),
                          ),
                          child: selected
                              ? const Icon(Icons.check_rounded,
                              color: Colors.white, size: 14)
                              : null,
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: Text(city,
                            style: TextStyle(
                              color: selected ? _acc : _txt,
                              fontSize: 14,
                              fontWeight: selected
                                  ? FontWeight.w600 : FontWeight.normal,
                            ))),
                        // Show count for each city
                        if (!isAll) Builder(builder: (_) {
                          final count = _all.where((c) =>
                          c.hasCutoff && c.city == city).length;
                          return Text('$count',
                              style: const TextStyle(
                                  color: _mut, fontSize: 12));
                        }),
                      ]),
                    ),
                  );
                },
              )),
            ]),
          );
        },
      ),
    );
  }

  Widget _searchField() => SizedBox(
    height: 44,
    child: TextField(
      controller: _ctrl,
      onChanged: (v) => setState(() {
        _searchQ = v; _showResults = v.length >= 2;
      }),
      style: const TextStyle(color: _txt, fontSize: 13),
      decoration: InputDecoration(
        hintText: _sel.isEmpty
            ? 'Search college...' : 'Add ${4 - _sel.length} more...',
        hintStyle: const TextStyle(color: _mut, fontSize: 12),
        prefixIcon: const Icon(Icons.search_rounded, color: _mut, size: 18),
        suffixIcon: _searchQ.isNotEmpty
            ? GestureDetector(
            onTap: () => setState(() {
              _searchQ = ''; _ctrl.clear(); _showResults = false;
            }),
            child: const Icon(Icons.close_rounded, color: _mut, size: 17))
            : null,
        filled: true, fillColor: _bg,
        contentPadding: const EdgeInsets.symmetric(
            horizontal: 12, vertical: 0),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: _bord)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: _acc, width: 1.5)),
      ),
    ),
  );

  Widget _searchResultsList() {
    final hits = _searchResults;
    if (hits.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: _bg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _bord)),
        child: Row(children: [
          const Icon(Icons.search_off_rounded, color: _mut, size: 16),
          const SizedBox(width: 8),
          Flexible(child: Text('No results for "$_searchQ"',
              style: const TextStyle(color: _mut, fontSize: 12))),
        ]),
      );
    }
    return Container(
      // ✅ FIX 1: Constrain height so search results never overflow with keyboard
      constraints: const BoxConstraints(maxHeight: 280),
      decoration: BoxDecoration(color: _bg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: _bord)),
      child: ListView.separated(
        shrinkWrap: true,
        itemCount: hits.length,
        separatorBuilder: (_, __) =>
            Container(height: 1, color: _bord.withOpacity(0.5)),
        itemBuilder: (_, i) => _resultTile(hits[i]),
      ),
    );
  }

  Widget _resultTile(CmpCollege c) {
    final alreadyAdded = _sel.contains(c);
    return InkWell(
      onTap: alreadyAdded ? null : () => _add(c),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        child: Row(children: [
          Container(
            width: 32, height: 32,
            decoration: BoxDecoration(
                color: _acc.withOpacity(0.10),
                borderRadius: BorderRadius.circular(8)),
            child: Center(child: Text(
              c.name.isNotEmpty ? c.name[0].toUpperCase() : '?',
              style: const TextStyle(color: _acc, fontSize: 14,
                  fontWeight: FontWeight.w700),
            )),
          ),
          const SizedBox(width: 10),
          Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,  // ✅ FIX: don't expand to fill, avoid overflow
              children: [
                Text(c.name,
                    style: const TextStyle(color: _txt, fontSize: 12,
                        fontWeight: FontWeight.w600),
                    maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Row(children: [
                  const Icon(Icons.location_on_rounded, color: _mut, size: 10),
                  const SizedBox(width: 2),
                  Flexible(child: Text(
                      c.city.isNotEmpty ? c.city : 'Maharashtra',
                      style: const TextStyle(color: _mut, fontSize: 10),
                      overflow: TextOverflow.ellipsis)),
                  if (c.hasCutoff) ...[
                    const SizedBox(width: 8),
                    Text('${c.displayCutoff.toStringAsFixed(1)}%',
                        style: const TextStyle(color: _grn, fontSize: 10,
                            fontWeight: FontWeight.w600)),
                  ],
                ]),
              ])),
          const SizedBox(width: 8),
          alreadyAdded
              ? const Icon(Icons.check_circle_rounded,
              color: _grn, size: 20)
              : const Icon(Icons.add_circle_rounded,
              color: _acc, size: 20),
        ]),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // EMPTY BODY
  // ─────────────────────────────────────────────────────────────────────────

  Widget _emptyBody() => SingleChildScrollView(
    padding: const EdgeInsets.all(16),
    child: Column(children: [
      if (_sel.isNotEmpty) ...[
        ..._sel.asMap().entries.map((e) => _selCard(e.key, e.value)),
        const SizedBox(height: 12),
        _needMoreBanner(),
        const SizedBox(height: 20),
      ] else ...[
        _hero(),
        const SizedBox(height: 24),
      ],
      _quickSets(),
    ]),
  );

  Widget _hero() => Column(children: [
    const SizedBox(height: 16),
    Container(
      width: 80, height: 80,
      decoration: BoxDecoration(
          color: _acc.withOpacity(0.08), shape: BoxShape.circle,
          border: Border.all(color: _acc.withOpacity(0.2))),
      child: const Icon(Icons.compare_arrows_rounded, color: _acc, size: 40),
    ),
    const SizedBox(height: 16),
    const Text('Compare Colleges Side by Side',
        style: TextStyle(color: _txt, fontSize: 18,
            fontWeight: FontWeight.w700)),
    const SizedBox(height: 8),
    const Text(
      'Select a city or search to add 2–4 colleges\nor use a Quick Compare preset below',
      style: TextStyle(color: _mut, fontSize: 13, height: 1.5),
      textAlign: TextAlign.center,
    ),
  ]);

  Widget _needMoreBanner() => Container(
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(
        color: _acc.withOpacity(0.08), borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _acc.withOpacity(0.25))),
    child: Row(children: [
      const Icon(Icons.info_outline_rounded, color: _acc, size: 15),
      const SizedBox(width: 10),
      Expanded(child: Text(
        'Add ${2 - _sel.length} more college'
            '${2 - _sel.length > 1 ? "s" : ""} to start comparing',
        style: const TextStyle(color: _acc, fontSize: 12),
      )),
    ]),
  );

  Widget _selCard(int i, CmpCollege c) {
    final col = _pal[i];
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
          color: _surf, borderRadius: BorderRadius.circular(12),
          border: Border.all(color: col.withOpacity(0.35))),
      child: Row(children: [
        Container(
          width: 36, height: 36,
          decoration: BoxDecoration(
              color: col.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10)),
          child: Center(child: Text('${i + 1}',
              style: TextStyle(color: col, fontSize: 15,
                  fontWeight: FontWeight.w700))),
        ),
        const SizedBox(width: 10),
        Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(c.name,
              style: const TextStyle(color: _txt, fontSize: 12,
                  fontWeight: FontWeight.w600),
              maxLines: 1, overflow: TextOverflow.ellipsis),
          Text('${c.city.isNotEmpty ? c.city : "MH"} · ${c.branches.length} branches',
              style: const TextStyle(color: _mut, fontSize: 11)),
        ])),
        GestureDetector(
          onTap: () => _remove(i),
          child: Container(
            width: 26, height: 26,
            decoration: BoxDecoration(
                color: Colors.redAccent.withOpacity(0.10),
                shape: BoxShape.circle),
            child: const Icon(Icons.close_rounded,
                color: Colors.redAccent, size: 14),
          ),
        ),
      ]),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // QUICK COMPARE SETS
  // ─────────────────────────────────────────────────────────────────────────

  Widget _quickSets() {
    final presets = [
      {
        'label': '🏆 Top Mumbai',
        'sub':   'VJTI · DJSCE · SPIT · Sardar Patel',
        'codes': ['3012', '3199', '3215', '3014'],
      },
      {
        'label': '🏆 Top Pune',
        'sub':   'COEP · PICT · VIT · College of Engg Pune',
        'codes': ['16006', '6271', '6273', '6006'],
      },
      {
        'label': '🏆 Top Nagpur',
        'sub':   'RCOEM · YCCE · GH Raisoni · Priyadarshani',
        'codes': ['4115', '4167', '4116', '4123'],
      },
      {
        'label': '🏛️ Top Govt Colleges',
        'sub':   'COEP · VJTI · Walchand · GCE Amravati',
        'codes': ['16006', '3012', '6007', '1002'],
      },
      {
        'label': '⚔️ VJTI vs COEP vs PICT vs VIT',
        'sub':   'Mumbai · Pune · Pune · Pune',
        'codes': ['3012', '16006', '6271', '6273'],
      },
      {
        'label': '📍 Nashik Colleges',
        'sub':   'KK Wagh · Matoshri · MVS · Sandip',
        'codes': ['5121', '5177', '5108', '5109'],
      },
      {
        'label': '📍 Nagpur Colleges',
        'sub':   'RCOEM · YCCE · GH Raisoni · Priyadarshani',
        'codes': ['4115', '4167', '4116', '4123'],
      },
      {
        'label': '📍 Aurangabad Colleges',
        'sub':   'GCE Aurangabad · MGM',
        'codes': ['2008', '2113'],
      },
    ];

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Quick Compare',
          style: TextStyle(color: _txt, fontWeight: FontWeight.w700,
              fontSize: 15)),
      const SizedBox(height: 4),
      const Text('Tap to instantly load a group of colleges',
          style: TextStyle(color: _mut, fontSize: 12)),
      const SizedBox(height: 12),
      ...presets.map((p) {
        final codes = p['codes'] as List<String>;
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: InkWell(
            onTap: () => _loadPreset(codes),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                  color: _surf, borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _bord)),
              child: Row(children: [
                Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(
                      color: _acc.withOpacity(0.10),
                      borderRadius: BorderRadius.circular(10)),
                  child: const Icon(Icons.flash_on_rounded,
                      color: _acc, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(p['label'] as String,
                      style: const TextStyle(color: _txt, fontSize: 13,
                          fontWeight: FontWeight.w600)),
                  Text(p['sub'] as String,
                      style: const TextStyle(color: _mut, fontSize: 11),
                      overflow: TextOverflow.ellipsis, maxLines: 1),
                ])),
                const Icon(Icons.chevron_right_rounded,
                    color: _mut, size: 18),
              ]),
            ),
          ),
        );
      }),
    ]);
  }

  // ─────────────────────────────────────────────────────────────────────────
  // COMPARE BODY
  // ─────────────────────────────────────────────────────────────────────────

  Widget _compareBody() => Column(children: [
    // ✅ FIX: intrinsicHeight prevents overflow from filterBar
    IntrinsicHeight(child: _filterBar()),
    Container(
      color: _surf,
      child: TabBar(
        controller: _tabs,
        indicatorColor: _acc,
        labelColor: _acc,
        unselectedLabelColor: _mut,
        indicatorSize: TabBarIndicatorSize.tab,
        labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        tabs: const [Tab(text: '📊 Chart'), Tab(text: '📈 Trends')],
      ),
    ),
    Expanded(child: TabBarView(controller: _tabs, children: [
      _chartTab(),
      _trendsTab(),
    ])),
  ]);

  Widget _filterBar() {
    final branches = _commonBranches;
    final years    = _availableYears;
    if (branches.isEmpty) return const SizedBox();
    final safeBranch = branches.contains(_branch)
        ? _branch : branches.first;
    final safeYear   = years.contains(_year)
        ? _year : (years.isNotEmpty ? years.last : '');

    return Container(
      color: _surf,
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
      child: Column(children: [
        Container(height: 1, color: _bord),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(flex: 3, child: _fdrop(safeBranch, branches,
                  (v) => setState(() => _branch = v ?? ''))),
          const SizedBox(width: 10),
          Expanded(flex: 2, child: _fdrop(safeYear, years,
                  (v) => setState(() => _year = v ?? ''))),
        ]),
      ]),
    );
  }

  Widget _fdrop(String val, List<String> items, void Function(String?) cb) {
    final safe = items.contains(val)
        ? val : (items.isNotEmpty ? items.first : null);
    if (items.isEmpty) return const SizedBox();
    return Container(
      height: 42,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(color: _bg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: _bord)),
      child: DropdownButtonHideUnderline(child: DropdownButton<String>(
        value: safe, dropdownColor: _surf, isExpanded: true,
        style: const TextStyle(color: _txt, fontSize: 12),
        icon: const Icon(Icons.keyboard_arrow_down_rounded,
            color: _mut, size: 18),
        items: items.map((it) => DropdownMenuItem(value: it,
            child: Text(it, overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12)))).toList(),
        onChanged: cb,
      )),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // CHART TAB
  // ─────────────────────────────────────────────────────────────────────────

  Widget _chartTab() => SingleChildScrollView(
    padding: const EdgeInsets.all(16),
    child: Column(children: [
      _barCard(),
      const SizedBox(height: 16),
      _detailCards(),
      const SizedBox(height: 12),
      _noteCard(),
    ]),
  );

  Widget _barCard() {
    final vals = _sel.map((c) => c.cutoff(_branch, _year) ?? 0.0).toList();
    final nz   = vals.where((v) => v > 0).toList();
    if (nz.isEmpty) {
      return _noData('No "$_branch" data for $_year\nTry different branch or year');
    }

    final minY = (nz.reduce((a, b) => a < b ? a : b) - 6).clamp(0.0, 100.0);
    final maxY = (nz.reduce((a, b) => a > b ? a : b) + 3).clamp(0.0, 100.0);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: _surf,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _bord)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.bar_chart_rounded, color: _acc, size: 18),
          const SizedBox(width: 8),
          Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(_branch,
                style: const TextStyle(color: _txt,
                    fontWeight: FontWeight.w700, fontSize: 13),
                maxLines: 1, overflow: TextOverflow.ellipsis),
            Text('CAP Round I · GOPENS · $_year',
                style: const TextStyle(color: _mut, fontSize: 11)),
          ])),
        ]),
        const SizedBox(height: 16),
        SizedBox(height: 200, child: BarChart(BarChartData(
          alignment: BarChartAlignment.spaceAround,
          minY: minY, maxY: maxY,
          barTouchData: BarTouchData(enabled: true,
            touchTooltipData: BarTouchTooltipData(
              getTooltipItem: (g, gi, rod, _) {
                if (gi >= _sel.length) return null;
                return BarTooltipItem(
                  'C${gi + 1}\n${vals[gi] > 0 ? "${vals[gi].toStringAsFixed(2)}%" : "N/A"}',
                  TextStyle(color: _pal[gi % _pal.length], fontSize: 11,
                      fontWeight: FontWeight.w700),
                );
              },
            ),
          ),
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(sideTitles: SideTitles(
              showTitles: true, reservedSize: 30,
              getTitlesWidget: (v, _) {
                final i = v.toInt();
                if (i < 0 || i >= _sel.length) return const SizedBox();
                return Padding(padding: const EdgeInsets.only(top: 6),
                    child: Text('C${i + 1}',
                        style: TextStyle(color: _pal[i % _pal.length],
                            fontSize: 12, fontWeight: FontWeight.w700)));
              },
            )),
            leftTitles: AxisTitles(sideTitles: SideTitles(
              showTitles: true, reservedSize: 34,
              getTitlesWidget: (v, _) => Text(v.toStringAsFixed(0),
                  style: const TextStyle(color: _mut, fontSize: 10)),
            )),
            topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
          ),
          gridData: FlGridData(show: true,
              getDrawingHorizontalLine: (_) =>
              const FlLine(color: _bord, strokeWidth: 0.5),
              drawVerticalLine: false),
          borderData: FlBorderData(show: false),
          barGroups: List.generate(_sel.length, (i) {
            final col = _pal[i % _pal.length]; final v = vals[i];
            return BarChartGroupData(x: i, barRods: [BarChartRodData(
              toY: v > 0 ? v : minY + 0.5, fromY: minY, width: 42,
              borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(8)),
              gradient: LinearGradient(
                  colors: [col, col.withOpacity(0.35)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter),
            )]);
          }),
        ))),
        const SizedBox(height: 14),
        Container(height: 1, color: _bord),
        const SizedBox(height: 12),
        ...List.generate(_sel.length, (i) {
          final col = _pal[i]; final v = vals[i];
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(children: [
              Container(width: 26, height: 26,
                  decoration: BoxDecoration(color: col,
                      borderRadius: BorderRadius.circular(7)),
                  child: Center(child: Text('C${i + 1}',
                      style: const TextStyle(color: Colors.white,
                          fontSize: 10, fontWeight: FontWeight.w700)))),
              const SizedBox(width: 10),
              Expanded(child: Text(_sel[i].name,
                  style: const TextStyle(color: _txt, fontSize: 12),
                  maxLines: 1, overflow: TextOverflow.ellipsis)),
              const SizedBox(width: 8),
              Text(v > 0 ? '${v.toStringAsFixed(2)}%' : 'N/A',
                  style: TextStyle(color: v > 0 ? col : _mut,
                      fontSize: 13, fontWeight: FontWeight.w700)),
            ]),
          );
        }),
      ]),
    );
  }

  Widget _detailCards() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text('College Details',
          style: TextStyle(color: _txt, fontWeight: FontWeight.w700,
              fontSize: 14)),
      const SizedBox(height: 10),
      ...List.generate(_sel.length, (i) {
        final c = _sel[i]; final col = _pal[i];
        final v = c.cutoff(_branch, _year);
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(color: _surf,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: col.withOpacity(0.3))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(width: 30, height: 30,
                  decoration: BoxDecoration(color: col,
                      borderRadius: BorderRadius.circular(8)),
                  child: Center(child: Text('C${i + 1}',
                      style: const TextStyle(color: Colors.white,
                          fontSize: 11, fontWeight: FontWeight.w700)))),
              const SizedBox(width: 10),
              Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(c.name,
                    style: const TextStyle(color: _txt, fontSize: 12,
                        fontWeight: FontWeight.w600),
                    maxLines: 2, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text('${c.city.isNotEmpty ? c.city : "Maharashtra"} · ${c.type}',
                    style: const TextStyle(color: _mut, fontSize: 11),
                    maxLines: 1, overflow: TextOverflow.ellipsis),
              ])),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                    color: v != null ? col.withOpacity(0.12) : _bg,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: v != null ? col.withOpacity(0.3) : _bord)),
                child: Text(v != null ? '${v.toStringAsFixed(1)}%' : 'N/A',
                    style: TextStyle(color: v != null ? col : _mut,
                        fontSize: 12, fontWeight: FontWeight.w700)),
              ),
            ]),
            const SizedBox(height: 10),
            Wrap(spacing: 5, runSpacing: 5,
              children: c.branches.map((b) {
                final active = b.name == _branch;
                return Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                      color: active ? col.withOpacity(0.15) : _bg,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                          color: active ? col.withOpacity(0.4) : _bord)),
                  child: Text(b.name,
                    style: TextStyle(color: active ? col : _mut,
                        fontSize: 10,
                        fontWeight: active
                            ? FontWeight.w600 : FontWeight.normal),
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
            ),
          ]),
        );
      }),
    ],
  );

  // ─────────────────────────────────────────────────────────────────────────
  // TRENDS TAB
  // ─────────────────────────────────────────────────────────────────────────

  Widget _trendsTab() => SingleChildScrollView(
    padding: const EdgeInsets.all(16),
    child: Column(children: [
      _lineCard(),
      const SizedBox(height: 16),
      _tableCard(),
      const SizedBox(height: 12),
      _noteCard(),
    ]),
  );

  Widget _lineCard() {
    final years = _availableYears;
    if (years.length < 2) {
      return _noData('Need 2+ years of data for trend chart');
    }

    final spotsMap = <int, List<FlSpot>>{};
    for (int i = 0; i < _sel.length; i++) {
      spotsMap[i] = [];
      for (int yi = 0; yi < years.length; yi++) {
        final v = _sel[i].cutoff(_branch, years[yi]);
        if (v != null && v > 0) spotsMap[i]!.add(FlSpot(yi.toDouble(), v));
      }
    }
    final allY = spotsMap.values.expand((s) => s.map((f) => f.y)).toList();
    if (allY.isEmpty) return _noData('No data for "$_branch"');

    final minY = (allY.reduce((a, b) => a < b ? a : b) - 5).clamp(0.0, 100.0);
    final maxY = (allY.reduce((a, b) => a > b ? a : b) + 3).clamp(0.0, 100.0);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: _surf,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _bord)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.show_chart_rounded, color: _acc, size: 18),
          const SizedBox(width: 8),
          Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Cutoff Trend · $_branch',
                style: const TextStyle(color: _txt,
                    fontWeight: FontWeight.w700, fontSize: 13),
                maxLines: 1, overflow: TextOverflow.ellipsis),
            const Text('GOPENS · CAP Round I',
                style: TextStyle(color: _mut, fontSize: 11)),
          ])),
        ]),
        const SizedBox(height: 16),
        SizedBox(height: 200, child: LineChart(LineChartData(
          minY: minY, maxY: maxY,
          lineTouchData: LineTouchData(enabled: true,
            touchTooltipData: LineTouchTooltipData(
              getTooltipItems: (ts) => ts.map((s) {
                final col = _pal[s.barIndex % _pal.length];
                return LineTooltipItem(
                    'C${s.barIndex + 1}: ${s.y.toStringAsFixed(2)}%',
                    TextStyle(color: col, fontSize: 10,
                        fontWeight: FontWeight.w700));
              }).toList(),
            ),
          ),
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(sideTitles: SideTitles(
              showTitles: true, reservedSize: 26,
              getTitlesWidget: (v, _) {
                final i = v.toInt();
                if (i < 0 || i >= years.length) return const SizedBox();
                return Padding(padding: const EdgeInsets.only(top: 6),
                    child: Text(years[i],
                        style: const TextStyle(color: _mut, fontSize: 10)));
              },
            )),
            leftTitles: AxisTitles(sideTitles: SideTitles(
              showTitles: true, reservedSize: 34,
              getTitlesWidget: (v, _) => Text(v.toStringAsFixed(0),
                  style: const TextStyle(color: _mut, fontSize: 10)),
            )),
            topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
          ),
          gridData: FlGridData(show: true,
              getDrawingHorizontalLine: (_) =>
              const FlLine(color: _bord, strokeWidth: 0.5),
              drawVerticalLine: false),
          borderData: FlBorderData(show: false),
          lineBarsData: List.generate(_sel.length, (i) {
            final col = _pal[i % _pal.length];
            return LineChartBarData(
              spots: spotsMap[i] ?? [],
              isCurved: true, color: col, barWidth: 2.5,
              dotData: FlDotData(show: true,
                  getDotPainter: (_, __, ___, ____) => FlDotCirclePainter(
                      radius: 4, color: col,
                      strokeWidth: 2, strokeColor: _surf)),
              belowBarData: BarAreaData(
                  show: true, color: col.withOpacity(0.06)),
            );
          }),
        ))),
        const SizedBox(height: 12),
        Container(height: 1, color: _bord),
        const SizedBox(height: 10),
        ...List.generate(_sel.length, (i) {
          final col = _pal[i];
          return Padding(padding: const EdgeInsets.only(bottom: 5),
            child: Row(children: [
              Container(width: 18, height: 3,
                  decoration: BoxDecoration(color: col,
                      borderRadius: BorderRadius.circular(2))),
              const SizedBox(width: 8),
              Expanded(child: Text(_sel[i].name,
                  style: const TextStyle(color: _mut, fontSize: 11),
                  maxLines: 1, overflow: TextOverflow.ellipsis)),
              Text('C${i + 1}',
                  style: TextStyle(color: col, fontSize: 11,
                      fontWeight: FontWeight.w700)),
            ]),
          );
        }),
      ]),
    );
  }

  Widget _tableCard() {
    final years = _availableYears;
    if (years.isEmpty) return _noData('No year data available');

    const double yrW = 42.0;

    return Container(
      decoration: BoxDecoration(color: _surf,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _bord)),
      child: Column(children: [
        Padding(padding: const EdgeInsets.all(13),
          child: Row(children: [
            const Icon(Icons.table_chart_rounded, color: _acc, size: 16),
            const SizedBox(width: 8),
            Expanded(child: Text('Year-wise Data · $_branch',
                style: const TextStyle(color: _txt,
                    fontWeight: FontWeight.w700, fontSize: 13),
                overflow: TextOverflow.ellipsis)),
          ]),
        ),
        Container(height: 1, color: _bord),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
          child: Row(children: [
            const Expanded(child: Text('College',
                style: TextStyle(color: _mut, fontSize: 11,
                    fontWeight: FontWeight.w700))),
            ...years.map((y) => SizedBox(width: yrW,
              child: Text(y, textAlign: TextAlign.center,
                  style: TextStyle(
                    color: y == _year ? _acc : _mut, fontSize: 11,
                    fontWeight: y == _year
                        ? FontWeight.w700 : FontWeight.normal,
                  )),
            )),
          ]),
        ),
        Container(height: 1, color: _bord),
        ...List.generate(_sel.length, (i) {
          final col = _pal[i];
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
            decoration: BoxDecoration(
                border: i < _sel.length - 1
                    ? Border(bottom: BorderSide(
                    color: _bord.withOpacity(0.5)))
                    : null),
            child: Row(children: [
              Expanded(child: Row(children: [
                Container(width: 8, height: 8,
                    decoration: BoxDecoration(color: col,
                        shape: BoxShape.circle)),
                const SizedBox(width: 6),
                Expanded(child: Text(_sel[i].name.split(',').first,
                    style: const TextStyle(color: _txt, fontSize: 11),
                    maxLines: 1, overflow: TextOverflow.ellipsis)),
              ])),
              ...years.map((y) {
                final v = _sel[i].cutoff(_branch, y);
                return SizedBox(width: yrW,
                  child: Text(v != null ? v.toStringAsFixed(1) : '–',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: y == _year ? col : _mut, fontSize: 11,
                        fontWeight: y == _year
                            ? FontWeight.w700 : FontWeight.normal,
                      )),
                );
              }),
            ]),
          );
        }),
      ]),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // SHARED
  // ─────────────────────────────────────────────────────────────────────────

  Widget _noData(String msg) => Container(
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(color: _surf,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _bord)),
    child: Column(children: [
      const Icon(Icons.bar_chart_outlined, color: _mut, size: 36),
      const SizedBox(height: 12),
      Text(msg, style: const TextStyle(color: _mut, fontSize: 13, height: 1.5),
          textAlign: TextAlign.center),
    ]),
  );

  Widget _noteCard() => Container(
    padding: const EdgeInsets.all(11),
    decoration: BoxDecoration(
        color: _warn.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _warn.withOpacity(0.3))),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Icon(Icons.warning_amber_rounded, color: _warn, size: 14),
      const SizedBox(width: 8),
      const Expanded(child: Text(
        'DTE Maharashtra CAP Round I · GOPENS category only · '
            'Your actual category cutoff may differ',
        style: TextStyle(color: _warn, fontSize: 11, height: 1.4),
      )),
    ]),
  );
}