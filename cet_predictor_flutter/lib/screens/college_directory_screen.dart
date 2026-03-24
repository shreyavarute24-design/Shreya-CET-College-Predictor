import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/app_provider.dart';
import '../models/college_model.dart';

class CollegeDirectoryScreen extends StatefulWidget {
  const CollegeDirectoryScreen({super.key});
  @override
  State<CollegeDirectoryScreen> createState() => _CollegeDirectoryScreenState();
}

class _CollegeDirectoryScreenState extends State<CollegeDirectoryScreen> {
  final _searchController = TextEditingController();

  static const _bg          = Color(0xFF0D0F14);
  static const _surface     = Color(0xFF161922);
  static const _border      = Color(0xFF252A36);
  static const _accent      = Color(0xFF4F7EFF);
  static const _accentSoft  = Color(0x1A4F7EFF);
  static const _green       = Color(0xFF22C55E);
  static const _textPrimary = Color(0xFFF0F2FF);
  static const _textMuted   = Color(0xFF6B7280);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppProvider>().loadColleges();
      context.read<AppProvider>().loadFilters();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _launchUrl(String url) async {
    String finalUrl = url.trim();
    if (!finalUrl.startsWith('http://') && !finalUrl.startsWith('https://')) {
      finalUrl = 'https://$finalUrl';
    }
    final uri = Uri.parse(finalUrl);
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Cannot open: $finalUrl'),
            backgroundColor: Colors.red.shade800,
          ));
        }
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Error opening link'),
          backgroundColor: Colors.redAccent,
        ));
      }
    }
  }

  // ── Bottom Sheet Picker ────────────────────────────────────────────────────

  void _showBottomSheetPicker<T>({
    required String title,
    required List<T> items,
    required T? selected,
    required String Function(T) labelOf,
    required void Function(T?) onSelected,
    T? allValue,
    String allLabel = 'All',
    IconData itemIcon = Icons.circle_outlined,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) {
        return _BottomSheetPicker<T>(
          title: title,
          items: items,
          selected: selected,
          labelOf: labelOf,
          onSelected: onSelected,
          allValue: allValue,
          allLabel: allLabel,
          itemIcon: itemIcon,
          bg: _bg,
          surface: _surface,
          border: _border,
          accent: _accent,
          accentSoft: _accentSoft,
          textPrimary: _textPrimary,
          textMuted: _textMuted,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _surface,
        elevation: 0,
        title: const Text('College Directory',
            style: TextStyle(
                color: _textPrimary, fontSize: 18, fontWeight: FontWeight.w700)),
        bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Container(height: 1, color: _border)),
      ),
      body: Column(children: [
        _buildSearchAndFilters(),
        Expanded(child: _buildCollegeList()),
      ]),
    );
  }

  // ── Search & Filters ───────────────────────────────────────────────────────

  Widget _buildSearchAndFilters() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: _surface,
          border: Border(bottom: BorderSide(color: _border))),
      child: Column(children: [
        // Search
        TextField(
          controller: _searchController,
          style: const TextStyle(color: _textPrimary, fontSize: 14),
          decoration: InputDecoration(
            hintText: 'Search colleges...',
            hintStyle: const TextStyle(color: _textMuted, fontSize: 13),
            prefixIcon:
            const Icon(Icons.search_rounded, color: _textMuted, size: 20),
            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
              icon: const Icon(Icons.close_rounded,
                  color: _textMuted, size: 18),
              onPressed: () {
                _searchController.clear();
                context.read<AppProvider>().setSearchQuery('');
              },
            )
                : null,
            filled: true,
            fillColor: _bg,
            contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: _border)),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide:
                const BorderSide(color: _accent, width: 1.5)),
          ),
          onChanged: (v) => context.read<AppProvider>().setSearchQuery(v),
        ),
        const SizedBox(height: 10),

        // City + Type bottom-sheet buttons
        Consumer<AppProvider>(
          builder: (_, app, __) => Row(children: [
            Expanded(
              child: _pickerButton(
                icon: Icons.location_on_rounded,
                label: app.selectedCity == 'ALL' ? 'All Cities' : app.selectedCity,
                isActive: app.selectedCity != 'ALL',
                onTap: () => _showBottomSheetPicker<String>(
                  title: 'Select City',
                  items: app.cities,
                  selected: app.selectedCity == 'ALL' ? null : app.selectedCity,
                  labelOf: (c) => c,
                  allValue: 'ALL',
                  allLabel: 'All Cities',
                  itemIcon: Icons.location_on_outlined,
                  onSelected: (v) {
                    app.setSelectedCity(v ?? 'ALL');
                    Navigator.pop(context);
                  },
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _pickerButton(
                icon: Icons.account_balance_rounded,
                label: app.selectedType == 'ALL' ? 'All Types' : app.selectedType,
                isActive: app.selectedType != 'ALL',
                onTap: () => _showBottomSheetPicker<String>(
                  title: 'Select Type',
                  items: const ['Government', 'Private', 'Government Aided', 'Autonomous'],
                  selected: app.selectedType == 'ALL' ? null : app.selectedType,
                  labelOf: (t) => t,
                  allValue: 'ALL',
                  allLabel: 'All Types',
                  itemIcon: Icons.account_balance_outlined,
                  onSelected: (v) {
                    app.setSelectedType(v ?? 'ALL');
                    Navigator.pop(context);
                  },
                ),
              ),
            ),
          ]),
        ),

        // Active city banner — shown when city is selected
        Consumer<AppProvider>(builder: (_, app, __) {
          if (app.selectedCity == 'ALL') return const SizedBox();
          return Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Container(
              padding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: _accent.withOpacity(0.10),
                borderRadius: BorderRadius.circular(10),
                border:
                Border.all(color: _accent.withOpacity(0.3)),
              ),
              child: Row(children: [
                const Icon(Icons.location_on_rounded,
                    color: _accent, size: 14),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Showing colleges in ${app.selectedCity}',
                    style: const TextStyle(
                        color: _accent,
                        fontSize: 12,
                        fontWeight: FontWeight.w600),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                GestureDetector(
                  onTap: () => app.setSelectedCity('ALL'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: _accent.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text('Clear',
                        style: TextStyle(
                            color: _accent,
                            fontSize: 11,
                            fontWeight: FontWeight.w600)),
                  ),
                ),
              ]),
            ),
          );
        }),
      ]),
    );
  }

  /// Styled button that opens the bottom sheet picker
  Widget _pickerButton({
    required IconData icon,
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? _accentSoft : _bg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
              color: isActive ? _accent.withOpacity(0.5) : _border),
        ),
        child: Row(children: [
          Icon(icon, size: 14, color: isActive ? _accent : _textMuted),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                  color: isActive ? _accent : _textMuted,
                  fontSize: 12,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w400),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
          Icon(Icons.keyboard_arrow_down_rounded,
              size: 16, color: isActive ? _accent : _textMuted),
        ]),
      ),
    );
  }

  // ── College List ───────────────────────────────────────────────────────────

  Widget _buildCollegeList() {
    return Consumer<AppProvider>(builder: (_, app, __) {
      if (app.isLoading) {
        return const Center(
            child: CircularProgressIndicator(
                color: _accent, strokeWidth: 2));
      }

      final colleges = app.filteredColleges;

      if (colleges.isEmpty) {
        return Center(
          child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: const BoxDecoration(
                      color: _accentSoft, shape: BoxShape.circle),
                  child: const Icon(Icons.school_outlined,
                      color: _accent, size: 36),
                ),
                const SizedBox(height: 16),
                const Text('No colleges found',
                    style: TextStyle(
                        color: _textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                const Text('Try adjusting your filters',
                    style: TextStyle(color: _textMuted, fontSize: 13)),
              ]),
        );
      }

      return Column(children: [
        // Count bar
        Container(
          padding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(children: [
            Text('${app.allColleges.length} total',
                style: const TextStyle(
                    color: _textMuted, fontSize: 12)),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                  color: _accentSoft,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                      color: _accent.withOpacity(0.3))),
              child: Text('${colleges.length} shown',
                  style: const TextStyle(
                      color: _accent,
                      fontSize: 11,
                      fontWeight: FontWeight.w600)),
            ),
          ]),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
            itemCount: colleges.length,
            separatorBuilder: (_, __) =>
            const SizedBox(height: 8),
            itemBuilder: (_, i) => _collegeCard(colleges[i]),
          ),
        ),
      ]);
    });
  }

  // ── College Card ───────────────────────────────────────────────────────────

  Widget _collegeCard(College college) {
    final hasUrl = college.url != null &&
        college.url!.trim().isNotEmpty &&
        college.url!.trim().toLowerCase() != 'nan' &&
        college.url!.trim().toLowerCase() != 'none';

    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _border),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.12),
              blurRadius: 6,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Avatar
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: _accentSoft,
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(
                          color: _accent.withOpacity(0.3)),
                    ),
                    child: Center(
                      child: Text(
                        (college.collegeName?.isNotEmpty == true
                            ? college.collegeName![0]
                            : 'C')
                            .toUpperCase(),
                        style: const TextStyle(
                            color: _accent,
                            fontSize: 17,
                            fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(width: 11),
                  // Name + tags
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            college.collegeName ?? 'Unknown',
                            style: const TextStyle(
                                color: _textPrimary,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                height: 1.3),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 7),
                          Wrap(spacing: 5, runSpacing: 5, children: [
                            if (college.city != null &&
                                college.city!.isNotEmpty)
                              _tag(Icons.location_on_rounded,
                                  college.city!),
                            if (college.type != null &&
                                college.type!.isNotEmpty &&
                                college.type != 'Unknown')
                              _tag(Icons.account_balance_rounded,
                                  college.type!),
                            if (college.collegeCode != null)
                              _tag(Icons.tag_rounded,
                                  college.collegeCode!),
                          ]),
                        ]),
                  ),
                ]),

            // Website link
            if (hasUrl) ...[
              const SizedBox(height: 10),
              Container(height: 1, color: _border),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: () => _launchUrl(college.url!),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 11, vertical: 8),
                  decoration: BoxDecoration(
                    color: _green.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: _green.withOpacity(0.25)),
                  ),
                  child: Row(children: [
                    const Icon(Icons.language_rounded,
                        color: _green, size: 14),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        college.url!.trim(),
                        style: const TextStyle(
                            color: _green,
                            fontSize: 12,
                            fontWeight: FontWeight.w500),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(Icons.open_in_new_rounded,
                        color: _green.withOpacity(0.7), size: 13),
                  ]),
                ),
              ),
            ],
          ]),
    );
  }

  Widget _tag(IconData icon, String text) => Container(
    padding:
    const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
    decoration: BoxDecoration(
        color: _bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: _border)),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 10, color: _textMuted),
      const SizedBox(width: 3),
      ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 120),
        child: Text(
          text,
          style:
          const TextStyle(color: _textMuted, fontSize: 10),
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
        ),
      ),
    ]),
  );
}

// ── Reusable Bottom Sheet Picker Widget ────────────────────────────────────────

class _BottomSheetPicker<T> extends StatefulWidget {
  final String title;
  final List<T> items;
  final T? selected;
  final String Function(T) labelOf;
  final void Function(T?) onSelected;
  final T? allValue;
  final String allLabel;
  final IconData itemIcon;

  // Colors passed in
  final Color bg, surface, border, accent, accentSoft, textPrimary, textMuted;

  const _BottomSheetPicker({
    required this.title,
    required this.items,
    required this.selected,
    required this.labelOf,
    required this.onSelected,
    this.allValue,
    this.allLabel = 'All',
    this.itemIcon = Icons.circle_outlined,
    required this.bg,
    required this.surface,
    required this.border,
    required this.accent,
    required this.accentSoft,
    required this.textPrimary,
    required this.textMuted,
  });

  @override
  State<_BottomSheetPicker<T>> createState() => _BottomSheetPickerState<T>();
}

class _BottomSheetPickerState<T> extends State<_BottomSheetPicker<T>> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = widget.items
        .where((item) =>
        widget.labelOf(item).toLowerCase().contains(_query.toLowerCase()))
        .toList();

    return Container(
      constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.80),
      decoration: BoxDecoration(
        color: widget.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        border: Border(
            top: BorderSide(color: widget.border),
            left: BorderSide(color: widget.border),
            right: BorderSide(color: widget.border)),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        // Drag handle
        const SizedBox(height: 10),
        Container(
          width: 36,
          height: 4,
          decoration: BoxDecoration(
              color: widget.textMuted.withOpacity(0.3),
              borderRadius: BorderRadius.circular(2)),
        ),
        const SizedBox(height: 14),

        // Title
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            widget.title,
            style: TextStyle(
                color: widget.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 12),

        // Search inside bottom sheet (only if many items)
        if (widget.items.length > 8)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: _searchCtrl,
              style: TextStyle(color: widget.textPrimary, fontSize: 13),
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'Search...',
                hintStyle:
                TextStyle(color: widget.textMuted, fontSize: 13),
                prefixIcon: Icon(Icons.search_rounded,
                    color: widget.textMuted, size: 18),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                  icon: Icon(Icons.close_rounded,
                      color: widget.textMuted, size: 16),
                  onPressed: () =>
                      setState(() {
                        _searchCtrl.clear();
                        _query = '';
                      }),
                )
                    : null,
                filled: true,
                fillColor: widget.bg,
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 10),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: widget.border)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(
                        color: widget.accent, width: 1.5)),
              ),
            ),
          ),
        if (widget.items.length > 8) const SizedBox(height: 8),

        // Divider
        Divider(height: 1, color: widget.border),

        // List
        Flexible(
          child: ListView(
            padding: const EdgeInsets.only(bottom: 24),
            shrinkWrap: true,
            children: [
              // "All" option
              if (widget.allValue != null && _query.isEmpty)
                _buildItem(
                  label: widget.allLabel,
                  icon: Icons.select_all_rounded,
                  isSelected: widget.selected == null ||
                      widget.selected == widget.allValue,
                  isAll: true,
                  onTap: () => widget.onSelected(widget.allValue),
                ),

              // Actual items
              ...filtered.map((item) => _buildItem(
                label: widget.labelOf(item),
                icon: widget.itemIcon,
                isSelected: widget.selected == item,
                isAll: false,
                onTap: () => widget.onSelected(item),
              )),

              if (filtered.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Text('No results',
                        style: TextStyle(
                            color: widget.textMuted, fontSize: 13)),
                  ),
                ),
            ],
          ),
        ),
      ]),
    );
  }

  Widget _buildItem({
    required String label,
    required IconData icon,
    required bool isSelected,
    required bool isAll,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        color: isSelected
            ? widget.accent.withOpacity(0.08)
            : Colors.transparent,
        padding:
        const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(children: [
          Icon(icon,
              size: 18,
              color: isSelected
                  ? widget.accent
                  : widget.textMuted),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                  color: isSelected
                      ? widget.accent
                      : (isAll ? widget.textMuted : widget.textPrimary),
                  fontSize: 14,
                  fontWeight: isSelected
                      ? FontWeight.w600
                      : FontWeight.w400),
            ),
          ),
          if (isSelected)
            Icon(Icons.check_rounded,
                color: widget.accent, size: 18),
        ]),
      ),
    );
  }
}