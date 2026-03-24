import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  // ── Theme ──────────────────────────────────────────────────────────────────
  static const _bg          = Color(0xFF0D0F14);
  static const _surface     = Color(0xFF161922);
  static const _surfaceHigh = Color(0xFF1E2332);
  static const _border      = Color(0xFF252A36);
  static const _accent      = Color(0xFF4F7EFF);
  static const _purple      = Color(0xFF7C3AED);
  static const _green       = Color(0xFF22C55E);
  static const _orange      = Color(0xFFF97316);
  static const _pink        = Color(0xFFEC4899);
  static const _textPrimary = Color(0xFFF0F2FF);
  static const _textMuted   = Color(0xFF6B7280);
  static const _danger      = Color(0xFFFF6B6B);

  // ── Controllers & state ────────────────────────────────────────────────────
  final _rankCtrl       = TextEditingController();
  final _percentileCtrl = TextEditingController();
  String       _selectedCategory = 'OPEN';
  String       _selectedGender   = '';
  List<String> _selectedBranches = [];
  List<String> _selectedCities   = [];
  bool         _isSaving         = false;
  bool         _isSigningOut     = false;

  late AnimationController _animCtrl;
  late Animation<double>   _fadeAnim;
  late Animation<Offset>   _slideAnim;

  final _categories = ['OPEN', 'OBC', 'SC', 'ST', 'EWS'];
  final _genders    = ['Male', 'Female'];
  final _branches   = [
    'Computer Engineering',
    'Information Technology',
    'Electronics & Telecommunication',
    'Electronics Engineering',
    'Mechanical Engineering',
    'Civil Engineering',
    'Electrical Engineering',
  ];
  final _cities = [
    'Mumbai', 'Pune', 'Nashik', 'Nagpur',
    'Aurangabad', 'Kolhapur', 'Solapur', 'Thane',
    'Sangli', 'Satara', 'Amravati', 'Nanded',
    'Latur', 'Akola', 'Jalgaon', 'Ahmednagar',
  ];

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _fadeAnim  = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero)
        .animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut));
    _loadProfileData();
    _animCtrl.forward();
  }

  void _loadProfileData() {
    final profile = context.read<AuthProvider>().userProfile;
    if (profile == null) return;
    if (profile.cetRank != null)
      _rankCtrl.text = profile.cetRank.toString();
    if (profile.cetPercentile != null)
      _percentileCtrl.text = profile.cetPercentile.toString();
    _selectedCategory = profile.category ?? 'OPEN';
    _selectedGender   = profile.gender   ?? '';
    _selectedBranches = List.from(profile.preferredBranches);
    _selectedCities   = List.from(profile.preferredCities);
  }

  @override
  void dispose() {
    _rankCtrl.dispose();
    _percentileCtrl.dispose();
    _animCtrl.dispose();
    super.dispose();
  }

  String _initial(dynamic user) {
    final src = ((user?.displayName ?? user?.email) ?? '').toString();
    return src.isEmpty ? '?' : src[0].toUpperCase();
  }

  Future<void> _saveProfile() async {
    setState(() => _isSaving = true);
    await context.read<AuthProvider>().updateProfile({
      'cetRank':           int.tryParse(_rankCtrl.text),
      'cetPercentile':     double.tryParse(_percentileCtrl.text),
      'category':          _selectedCategory,
      'gender':            _selectedGender,
      'preferredBranches': _selectedBranches,
      'preferredCities':   _selectedCities,
      'onboardingComplete': true,
    });
    if (!mounted) return;
    setState(() => _isSaving = false);
    ScaffoldMessenger.of(context).showSnackBar(_toast('Profile saved ✓'));
  }

  Future<void> _signOut() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: _surfaceHigh,
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Sign Out',
            style: TextStyle(
                color: _textPrimary, fontWeight: FontWeight.w700)),
        content: const Text('Are you sure you want to sign out?',
            style: TextStyle(color: _textMuted, fontSize: 13)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel',
                  style: TextStyle(color: _textMuted))),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Sign Out',
                  style: TextStyle(
                      color: _danger, fontWeight: FontWeight.w700))),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _isSigningOut = true);
    await context.read<AuthProvider>().signOut();
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
              (_) => false);
    }
  }

  SnackBar _toast(String msg, {bool error = false}) => SnackBar(
    backgroundColor: _surfaceHigh,
    behavior: SnackBarBehavior.floating,
    margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
    shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: error ? _danger : _green, width: 1)),
    content: Row(children: [
      Icon(
          error
              ? Icons.error_outline_rounded
              : Icons.check_circle_rounded,
          color: error ? _danger : _green,
          size: 16),
      const SizedBox(width: 8),
      Text(msg,
          style: const TextStyle(color: _textPrimary, fontSize: 13)),
    ]),
  );

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: Consumer<AuthProvider>(builder: (context, auth, _) {
        final user = auth.user;
        if (user == null) return const SizedBox.shrink();

        return FadeTransition(
          opacity: _fadeAnim,
          child: SlideTransition(
            position: _slideAnim,
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                // ── SliverAppBar with hero baked in — zero wasted space ──
                SliverToBoxAdapter(child: _buildHero(user)),

                // ── Stats strip ──────────────────────────────────────────
                SliverToBoxAdapter(child: _buildStatsStrip()),

                const SliverToBoxAdapter(child: SizedBox(height: 24)),

                // ── CET Details ──────────────────────────────────────────
                SliverToBoxAdapter(
                  child: _section(
                    icon: Icons.military_tech_rounded,
                    iconColor: _accent,
                    title: 'CET Details',
                    child: _buildCetDetails(),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 16)),

                // ── Preferred Branches ───────────────────────────────────
                SliverToBoxAdapter(
                  child: _section(
                    icon: Icons.schema_rounded,
                    iconColor: _purple,
                    title: 'Preferred Branches',
                    subtitle:
                    '${_selectedBranches.length} selected',
                    child: _buildBranchChips(),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 16)),

                // ── Preferred Cities ─────────────────────────────────────
                SliverToBoxAdapter(
                  child: _section(
                    icon: Icons.location_city_rounded,
                    iconColor: _orange,
                    title: 'Preferred Cities',
                    subtitle: '${_selectedCities.length} selected',
                    child: _buildCityChips(),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 24)),

                // ── Sign out ─────────────────────────────────────────────
                SliverToBoxAdapter(
                    child: Padding(
                      padding:
                      const EdgeInsets.symmetric(horizontal: 20),
                      child: _buildSignOutButton(),
                    )),

                const SliverToBoxAdapter(child: SizedBox(height: 36)),
              ],
            ),
          ),
        );
      }),
    );
  }

  // ── Hero ───────────────────────────────────────────────────────────────────

  Widget _buildHero(dynamic user) {
    final displayName =
    (user.displayName ?? user.email ?? 'Student').toString();
    final firstName = displayName.split(' ').first;
    final email     = user.email?.toString() ?? '';
    final initial   = _initial(user);
    final photoUrl  = user.photoURL?.toString();
    final topPad    = MediaQuery.of(context).padding.top;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0F1A5E), Color(0xFF1A0F4A), Color(0xFF0D0F14)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Stack(children: [
        // Decorative blobs
        Positioned(top: 0, right: -30,
            child: _blob(_accent.withOpacity(0.18), 180)),
        Positioned(bottom: 20, left: -40,
            child: _blob(_purple.withOpacity(0.13), 160)),

        // All content
        Padding(
          padding: EdgeInsets.fromLTRB(16, topPad + 8, 16, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Top bar: back + title + save ──────────────────────────
              Row(children: [
                // Back button
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    width: 38, height: 38,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(
                          color: Colors.white.withOpacity(0.15)),
                    ),
                    child: const Icon(Icons.arrow_back_ios_new_rounded,
                        color: _textPrimary, size: 15),
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text('My Profile',
                      style: TextStyle(
                          color: _textPrimary,
                          fontSize: 17,
                          fontWeight: FontWeight.w700)),
                ),
                // Save button
                GestureDetector(
                  onTap: _isSaving ? null : _saveProfile,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 9),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                          colors: _isSaving
                              ? [_accent.withOpacity(0.5), _purple.withOpacity(0.5)]
                              : [_accent, _purple]),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: _isSaving
                          ? []
                          : [
                        BoxShadow(
                            color: _accent.withOpacity(0.45),
                            blurRadius: 12,
                            offset: const Offset(0, 4))
                      ],
                    ),
                    child: _isSaving
                        ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white))
                        : const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.save_rounded,
                              color: Colors.white, size: 14),
                          SizedBox(width: 6),
                          Text('Save',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13)),
                        ]),
                  ),
                ),
              ]),

              const SizedBox(height: 22),

              // ── Avatar + info row ──────────────────────────────────────
              Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                // Avatar with gradient ring
                Stack(children: [
                  Container(
                    padding: const EdgeInsets.all(2.5),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                          colors: [_accent, _purple],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                            color: _accent.withOpacity(0.45),
                            blurRadius: 18,
                            offset: const Offset(0, 5))
                      ],
                    ),
                    child: Container(
                      width: 76, height: 76,
                      decoration: const BoxDecoration(
                          color: _bg, shape: BoxShape.circle),
                      child: ClipOval(
                        child: photoUrl != null && photoUrl.isNotEmpty
                            ? Image.network(photoUrl,
                            fit: BoxFit.cover,
                            loadingBuilder: (_, child, prog) =>
                            prog == null ? child : _avatarFallback(initial),
                            errorBuilder: (_, __, ___) =>
                                _avatarFallback(initial))
                            : _avatarFallback(initial),
                      ),
                    ),
                  ),
                  // Green online dot
                  Positioned(
                    bottom: 2, right: 2,
                    child: Container(
                      width: 16, height: 16,
                      decoration: BoxDecoration(
                          color: _green,
                          shape: BoxShape.circle,
                          border:
                          Border.all(color: _bg, width: 2.5)),
                    ),
                  ),
                ]),
                const SizedBox(width: 16),

                // Name + email + badge
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(firstName,
                            style: const TextStyle(
                                color: _textPrimary,
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.4)),
                        const SizedBox(height: 3),
                        Text(email,
                            style: const TextStyle(
                                color: _textMuted, fontSize: 12),
                            overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 9, vertical: 4),
                          decoration: BoxDecoration(
                            color: _green.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                                color: _green.withOpacity(0.35)),
                          ),
                          child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.verified_rounded,
                                    color: _green, size: 11),
                                SizedBox(width: 4),
                                Text('CET Student',
                                    style: TextStyle(
                                        color: _green,
                                        fontSize: 10,
                                        fontWeight:
                                        FontWeight.w600)),
                              ]),
                        ),
                      ]),
                ),
              ]),
            ],
          ),
        ),
      ]),
    );
  }

  Widget _avatarFallback(String initial) => Container(
    color: _accent.withOpacity(0.15),
    child: Center(
      child: Text(initial,
          style: const TextStyle(
              color: _accent,
              fontSize: 34,
              fontWeight: FontWeight.w800)),
    ),
  );

  Widget _blob(Color color, double size) => Container(
    width: size, height: size,
    decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
            colors: [color, Colors.transparent])),
  );

  // ── Stats strip ────────────────────────────────────────────────────────────

  Widget _buildStatsStrip() {
    final rank = _rankCtrl.text.isNotEmpty ? _rankCtrl.text : '—';
    final pct  = _percentileCtrl.text.isNotEmpty
        ? '${_percentileCtrl.text}%'
        : '—';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(children: [
        _statTile('Rank',       rank,                   _accent),
        const SizedBox(width: 10),
        _statTile('Percentile', pct,                    _purple),
        const SizedBox(width: 10),
        _statTile('Category',   _selectedCategory,      _orange),
        const SizedBox(width: 10),
        _statTile('Gender',
            _selectedGender.isEmpty ? '—' : _selectedGender, _pink),
      ]),
    );
  }

  Widget _statTile(String label, String value, Color color) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.07),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(children: [
        Text(value,
            style: TextStyle(
                color: color,
                fontSize: value.length > 5 ? 11 : 15,
                fontWeight: FontWeight.w800),
            overflow: TextOverflow.ellipsis,
            maxLines: 1),
        const SizedBox(height: 3),
        Text(label,
            style: const TextStyle(color: _textMuted, fontSize: 9)),
      ]),
    ),
  );

  // ── Section wrapper ────────────────────────────────────────────────────────

  Widget _section({
    required IconData icon,
    required Color iconColor,
    required String title,
    String? subtitle,
    required Widget child,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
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
                color: iconColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(subtitle,
                  style: TextStyle(
                      color: iconColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w600)),
            ),
          ],
        ]),
        const SizedBox(height: 12),

        // Card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: _surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: _border),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 12,
                  offset: const Offset(0, 4))
            ],
          ),
          child: child,
        ),
      ]),
    );
  }

  // ── CET Details ────────────────────────────────────────────────────────────

  Widget _buildCetDetails() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      // Rank + Percentile inputs
      Row(children: [
        Expanded(child: _inputField(_rankCtrl, 'CET Rank',
            Icons.format_list_numbered_rounded,
            keyboardType: TextInputType.number)),
        const SizedBox(width: 12),
        Expanded(child: _inputField(_percentileCtrl, 'Percentile',
            Icons.percent_rounded,
            keyboardType:
            const TextInputType.numberWithOptions(decimal: true))),
      ]),
      const SizedBox(height: 20),

      // Category
      _subLabel('Category'),
      const SizedBox(height: 10),
      Wrap(spacing: 8, runSpacing: 8,
          children: _categories
              .map((c) => _pill(
              label: c,
              selected: _selectedCategory == c,
              onTap: () => setState(() => _selectedCategory = c),
              activeColor: _accent))
              .toList()),
      const SizedBox(height: 18),

      // Gender
      _subLabel('Gender'),
      const SizedBox(height: 10),
      Row(children: _genders
          .map((g) => Expanded(
        child: Padding(
          padding: EdgeInsets.only(
              right: g == _genders.first ? 8 : 0),
          child: _genderTile(g),
        ),
      ))
          .toList()),
    ],
  );

  Widget _genderTile(String g) {
    final sel = _selectedGender == g;
    final icon = g == 'Male'
        ? Icons.male_rounded
        : Icons.female_rounded;
    final color = g == 'Male' ? _accent : _pink;
    return GestureDetector(
      onTap: () => setState(() => _selectedGender = g),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: sel ? color.withOpacity(0.12) : _surfaceHigh,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: sel ? color : _border,
              width: sel ? 1.5 : 1),
        ),
        child: Column(children: [
          Icon(icon,
              color: sel ? color : _textMuted, size: 22),
          const SizedBox(height: 4),
          Text(g,
              style: TextStyle(
                  color: sel ? color : _textMuted,
                  fontSize: 12,
                  fontWeight: sel
                      ? FontWeight.w700
                      : FontWeight.w400)),
        ]),
      ),
    );
  }

  // ── Branch chips ───────────────────────────────────────────────────────────

  Widget _buildBranchChips() => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: _branches.map((b) {
      final sel = _selectedBranches.contains(b);
      return GestureDetector(
        onTap: () => setState(() =>
        sel ? _selectedBranches.remove(b) : _selectedBranches.add(b)),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding:
          const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: sel ? _purple.withOpacity(0.14) : _surfaceHigh,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
                color: sel ? _purple : _border,
                width: sel ? 1.5 : 1),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (sel) ...[
              const Icon(Icons.check_rounded,
                  color: _purple, size: 13),
              const SizedBox(width: 5),
            ],
            Text(b,
                style: TextStyle(
                    color: sel ? _purple : _textMuted,
                    fontSize: 12,
                    fontWeight: sel
                        ? FontWeight.w600
                        : FontWeight.w400)),
          ]),
        ),
      );
    }).toList(),
  );

  // ── City chips ─────────────────────────────────────────────────────────────

  Widget _buildCityChips() => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: _cities.map((c) {
      final sel = _selectedCities.contains(c);
      return GestureDetector(
        onTap: () => setState(() =>
        sel ? _selectedCities.remove(c) : _selectedCities.add(c)),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding:
          const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: sel ? _orange.withOpacity(0.12) : _surfaceHigh,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
                color: sel ? _orange : _border,
                width: sel ? 1.5 : 1),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.location_on_rounded,
                color: sel ? _orange : _textMuted,
                size: 11),
            const SizedBox(width: 4),
            Text(c,
                style: TextStyle(
                    color: sel ? _orange : _textMuted,
                    fontSize: 12,
                    fontWeight: sel
                        ? FontWeight.w600
                        : FontWeight.w400)),
          ]),
        ),
      );
    }).toList(),
  );

  // ── Sign Out button ────────────────────────────────────────────────────────

  Widget _buildSignOutButton() => GestureDetector(
    onTap: _isSigningOut ? null : _signOut,
    child: Container(
      height: 52,
      decoration: BoxDecoration(
        color: _danger.withOpacity(0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _danger.withOpacity(0.3)),
      ),
      child: Center(
        child: _isSigningOut
            ? const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
                strokeWidth: 2.5, color: _danger))
            : const Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.logout_rounded, color: _danger, size: 18),
          SizedBox(width: 8),
          Text('Sign Out',
              style: TextStyle(
                  color: _danger,
                  fontSize: 15,
                  fontWeight: FontWeight.w700)),
        ]),
      ),
    ),
  );

  // ── Small helpers ──────────────────────────────────────────────────────────

  Widget _inputField(
      TextEditingController ctrl,
      String label,
      IconData icon, {
        TextInputType keyboardType = TextInputType.text,
      }) =>
      TextField(
        controller: ctrl,
        keyboardType: keyboardType,
        style: const TextStyle(color: _textPrimary, fontSize: 14),
        onChanged: (_) => setState(() {}), // refresh stats strip live
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: _textMuted, fontSize: 12),
          prefixIcon: Icon(icon, color: _textMuted, size: 17),
          filled: true,
          fillColor: _surfaceHigh,
          contentPadding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: _border)),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
              const BorderSide(color: _accent, width: 1.5)),
        ),
      );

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
          const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color:
            selected ? activeColor.withOpacity(0.14) : _surfaceHigh,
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

  Widget _subLabel(String text) => Text(text,
      style: const TextStyle(
          color: _textMuted,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5));
}