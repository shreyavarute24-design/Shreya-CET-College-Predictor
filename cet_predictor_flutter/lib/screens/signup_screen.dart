import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'dashboard_screen.dart';
import 'login_screen.dart';

// ════════════════════════════════════════════════════════════════════════════
// SignupScreen has TWO jobs depending on how the user arrived:
//
//  A) New email registration  → user taps "Sign Up" on LoginScreen
//     • Shows email/password form → creates Firebase account
//     • On success: auth.isLoggedIn becomes true, onboardingComplete=false
//     • AuthWrapper auto-routes here again as the ONBOARDING screen (job B)
//
//  B) Profile onboarding  → AuthWrapper sends logged-in users with
//     onboardingComplete=false here (both new email AND new Google users)
//     • User fills rank, category, branches, cities → saves profile
//     • updateProfile sets onboardingComplete=true
//     • AuthWrapper auto-routes to DashboardScreen
//
// KEY FIX: NEVER call Navigator.pushReplacement(DashboardScreen) manually.
// AuthWrapper watches auth state and handles ALL routing automatically.
// Manual navigation conflicts with AuthWrapper and breaks logout/back flow.
// ════════════════════════════════════════════════════════════════════════════

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});
  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen>
    with TickerProviderStateMixin {

  // ── Which "mode" is the screen in? ────────────────────────────────────────
  // If the user is already logged in (Google or returning email user whose
  // onboarding was not completed), we skip straight to onboarding form.
  bool get _isOnboarding =>
      context.read<AuthProvider>().isLoggedIn;

  // ── Registration form controllers ──────────────────────────────────────────
  final _formKey     = GlobalKey<FormState>();
  final _emailCtrl   = TextEditingController();
  final _passCtrl    = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _hidePass     = true;
  bool _hideConfirm  = true;
  bool _emailFocused = false;
  bool _passFocused  = false;
  bool _confirmFocused = false;

  // ── Onboarding form state ──────────────────────────────────────────────────
  final _rankCtrl       = TextEditingController();
  final _percentileCtrl = TextEditingController();
  String       _selectedCategory = 'OPEN';
  String       _selectedGender   = '';
  List<String> _selectedBranches = [];
  List<String> _selectedCities   = [];
  bool         _isSaving         = false;

  final _categories = ['OPEN', 'OBC', 'SC', 'ST', 'EWS'];
  final _branches   = [
    'Computer Engineering', 'Information Technology',
    'Electronics & Telecommunication', 'Electronics Engineering',
    'Mechanical Engineering', 'Civil Engineering', 'Electrical Engineering',
  ];
  final _cities = [
    'Mumbai', 'Pune', 'Nashik', 'Nagpur', 'Aurangabad', 'Kolhapur',
    'Solapur', 'Thane', 'Sangli', 'Satara', 'Amravati', 'Nanded',
    'Latur', 'Akola', 'Jalgaon', 'Ahmednagar',
  ];

  // ── Animations ────────────────────────────────────────────────────────────
  late AnimationController _entry;
  late AnimationController _orbit;
  late Animation<double>   _fade;
  late Animation<Offset>   _slide;

  // ── palette ───────────────────────────────────────────────────────────────
  static const _bg      = Color(0xFF080A10);
  static const _cardBg  = Color(0xFF0F1117);
  static const _border  = Color(0xFF1E2130);
  static const _accent  = Color(0xFF4F7EFF);
  static const _purple  = Color(0xFF7C3AED);
  static const _green   = Color(0xFF22C55E);
  static const _orange  = Color(0xFFF97316);
  static const _pink    = Color(0xFFEC4899);
  static const _txtHi   = Color(0xFFF0F2FF);
  static const _txtMid  = Color(0xFF8892A4);
  static const _txtLow  = Color(0xFF3E4557);
  static const _err     = Color(0xFFFF6B6B);
  static const _surfaceHigh = Color(0xFF141826);

  @override
  void initState() {
    super.initState();
    _entry = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));
    _orbit = AnimationController(
        vsync: this, duration: const Duration(seconds: 20))..repeat();
    _fade  = CurvedAnimation(parent: _entry, curve: Curves.easeOut);
    _slide = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero)
        .animate(CurvedAnimation(parent: _entry, curve: Curves.easeOutCubic));
    Future.delayed(const Duration(milliseconds: 80), () {
      if (mounted) _entry.forward();
    });

    // Pre-fill onboarding from existing profile if any
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadExisting());
  }

  // Syncs local state from the latest AuthProvider profile.
  // Called on init AND whenever the profile changes externally
  // (e.g. user edits profile_screen and comes back).
  void _loadExisting([dynamic profile]) {
    profile ??= context.read<AuthProvider>().userProfile;
    if (profile == null) return;
    // Only update text fields if they are empty (don't stomp user typing)
    if (_rankCtrl.text.isEmpty && profile.cetRank != null)
      _rankCtrl.text = profile.cetRank.toString();
    if (_percentileCtrl.text.isEmpty && profile.cetPercentile != null)
      _percentileCtrl.text = profile.cetPercentile.toString();
    _selectedCategory = profile.category ?? 'OPEN';
    _selectedGender   = profile.gender   ?? '';
    _selectedBranches = List.from(profile.preferredBranches);
    _selectedCities   = List.from(profile.preferredCities);
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _entry.dispose(); _orbit.dispose();
    _emailCtrl.dispose(); _passCtrl.dispose(); _confirmCtrl.dispose();
    _rankCtrl.dispose(); _percentileCtrl.dispose();
    super.dispose();
  }

  // ── Registration (email + password) ───────────────────────────────────────
  // ✅ FIX: Do NOT navigate after signup. AuthWrapper will detect
  // isLoggedIn=true + onboardingComplete=false and show this screen
  // again in onboarding mode automatically.
  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    await auth.signUpWithEmail(_emailCtrl.text.trim(), _passCtrl.text);
    // AuthWrapper handles everything from here — no pushReplacement needed.
  }

  // ── Google sign-in (for new users on signup page) ─────────────────────────
  // ✅ FIX: Same — do NOT navigate. AuthWrapper handles routing.
  Future<void> _google() async {
    final auth = context.read<AuthProvider>();
    await auth.signInWithGoogle();
    // AuthWrapper handles everything from here.
  }

  // ── Onboarding save ───────────────────────────────────────────────────────
  // IMPORTANT: AuthWrapper does NOT reliably react when updateProfile writes
  // to Firestore (auth_provider.dart may not call notifyListeners after the
  // Firestore write). So we navigate DIRECTLY to Dashboard after saving,
  // instead of waiting for AuthWrapper to swap screens.
  Future<void> _saveOnboarding() async {
    setState(() => _isSaving = true);
    await context.read<AuthProvider>().updateProfile({
      'cetRank':            int.tryParse(_rankCtrl.text),
      'cetPercentile':      double.tryParse(_percentileCtrl.text),
      'category':           _selectedCategory,
      'gender':             _selectedGender,
      'preferredBranches':  _selectedBranches,
      'preferredCities':    _selectedCities,
      'onboardingComplete': true,
    });
    if (!mounted) return;
    setState(() => _isSaving = false);
    _goToDashboard();
  }

  // Direct navigation to Dashboard — bypasses AuthWrapper completely.
  // Since AuthWrapper doesn't reliably react to updateProfile(), we push
  // DashboardScreen directly and clear the entire back stack.
  // NOTE: Because there is no AuthWrapper underneath, logout from Dashboard
  // must also navigate explicitly to LoginScreen (handled in dashboard_screen.dart).
  void _goToDashboard() {
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const DashboardScreen()),
          (_) => false,
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // BUILD
  // ─────────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: Stack(children: [
        AnimatedBuilder(
          animation: _orbit,
          builder: (_, _w) => CustomPaint(
            size: MediaQuery.of(context).size,
            painter: _SuBgPainter(_orbit.value),
          ),
        ),
        SafeArea(
          child: FadeTransition(
            opacity: _fade,
            child: SlideTransition(
              position: _slide,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                    horizontal: 24, vertical: 20),
                child: Consumer<AuthProvider>(
                  builder: (context, auth, _) {
                    // Route to correct mode based on login state
                    if (auth.isLoggedIn) {
                      return _buildOnboardingContent(auth);
                    } else {
                      return _buildRegistrationContent(auth);
                    }
                  },
                ),
              ),
            ),
          ),
        ),
      ]),
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // MODE A: EMAIL REGISTRATION
  // ══════════════════════════════════════════════════════════════════════════

  Widget _buildRegistrationContent(AuthProvider auth) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SizedBox(height: 16),
      _logoSection(
          icon: Icons.person_add_rounded,
          title: 'Create Account',
          subtitle: 'Join students finding their dream college'),
      const SizedBox(height: 36),

      // Registration card
      _card(child: Form(
        key: _formKey,
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _cardHeader('Get started', 'Create your free account'),
          const SizedBox(height: 28),

          _fieldLabel('EMAIL ADDRESS'),
          const SizedBox(height: 8),
          _field(
            ctrl: _emailCtrl, hint: 'you@example.com',
            icon: Icons.alternate_email_rounded,
            type: TextInputType.emailAddress,
            focused: _emailFocused,
            onFocus: (v) => setState(() => _emailFocused = v),
            validator: (v) {
              if (v == null || v.isEmpty) return 'Enter your email';
              if (!v.contains('@')) return 'Enter a valid email';
              return null;
            },
          ),
          const SizedBox(height: 20),

          _fieldLabel('PASSWORD'),
          const SizedBox(height: 8),
          _field(
            ctrl: _passCtrl, hint: '••••••••',
            icon: Icons.lock_outline_rounded,
            obscure: _hidePass, focused: _passFocused,
            onFocus: (v) => setState(() => _passFocused = v),
            suffix: _eyeIcon(
                _hidePass, () => setState(() => _hidePass = !_hidePass)),
            onChanged: (_) => setState(() {}),
            validator: (v) {
              if (v == null || v.isEmpty) return 'Enter a password';
              if (v.length < 6) return 'Minimum 6 characters';
              return null;
            },
          ),
          const SizedBox(height: 8),
          _StrengthBar(password: _passCtrl.text),
          const SizedBox(height: 20),

          _fieldLabel('CONFIRM PASSWORD'),
          const SizedBox(height: 8),
          _field(
            ctrl: _confirmCtrl, hint: '••••••••',
            icon: Icons.lock_outline_rounded,
            obscure: _hideConfirm, focused: _confirmFocused,
            onFocus: (v) => setState(() => _confirmFocused = v),
            suffix: _eyeIcon(_hideConfirm,
                    () => setState(() => _hideConfirm = !_hideConfirm)),
            validator: (v) {
              if (v == null || v.isEmpty) return 'Confirm your password';
              if (v != _passCtrl.text) return 'Passwords do not match';
              return null;
            },
          ),
          const SizedBox(height: 26),

          _errorBanner(auth.error),

          _PrimaryBtn(
            label: 'Create Account',
            isLoading: auth.isLoading,
            onTap: auth.isLoading ? null : _register,
          ),
        ]),
      )),

      const SizedBox(height: 24),
      _orDivider(),
      const SizedBox(height: 20),
      _GoogleBtn(
          label: 'Sign up with Google',
          onTap: auth.isLoading ? null : _google,
          isLoading: auth.isLoading),
      const SizedBox(height: 32),
      _signInRow(),
      const SizedBox(height: 24),
    ]);
  }

  // ══════════════════════════════════════════════════════════════════════════
  // MODE B: PROFILE ONBOARDING (after account created)
  // ══════════════════════════════════════════════════════════════════════════

  Widget _buildOnboardingContent(AuthProvider auth) {
    final user = auth.user;
    final name = (user?.displayName ?? user?.email ?? 'there').split(' ').first;

    // NOTE: Do NOT call _loadExisting here — this builder runs on every
    // setState (every chip tap), so calling _loadExisting + setState here
    // creates an infinite rebuild loop that resets all user selections.
    // _loadExisting is called once in initState instead.

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SizedBox(height: 16),
      _logoSection(
          icon: Icons.tune_rounded,
          title: 'Hi, $name 👋',
          subtitle: 'Set up your CET profile to get started'),
      const SizedBox(height: 28),

      // ── CET Details card ──────────────────────────────────────────────
      _sectionHeader(
          icon: Icons.military_tech_rounded, color: _accent,
          title: 'CET Details'),
      const SizedBox(height: 10),
      _card(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: _inputField(
              _rankCtrl, 'CET Rank', Icons.format_list_numbered_rounded,
              keyboardType: TextInputType.number)),
          const SizedBox(width: 12),
          Expanded(child: _inputField(
              _percentileCtrl, 'Percentile', Icons.percent_rounded,
              keyboardType: const TextInputType.numberWithOptions(decimal: true))),
        ]),
        const SizedBox(height: 20),

        _subLabel('Category'),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8,
            children: _categories.map((c) => _pill(
                label: c, selected: _selectedCategory == c,
                onTap: () => setState(() => _selectedCategory = c),
                activeColor: _accent)).toList()),
        const SizedBox(height: 18),

        _subLabel('Gender'),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: _genderTile('Male', Icons.male_rounded, _accent)),
          const SizedBox(width: 10),
          Expanded(
              child: _genderTile('Female', Icons.female_rounded, _pink)),
        ]),
      ])),

      const SizedBox(height: 16),

      // ── Branches ──────────────────────────────────────────────────────
      _sectionHeader(
          icon: Icons.schema_rounded, color: _purple,
          title: 'Preferred Branches',
          badge: '${_selectedBranches.length} selected'),
      const SizedBox(height: 10),
      _card(child: Wrap(
        spacing: 8, runSpacing: 8,
        children: _branches.map((b) {
          final sel = _selectedBranches.contains(b);
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() =>
            sel ? _selectedBranches.remove(b) : _selectedBranches.add(b)),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: sel ? _purple.withOpacity(0.14) : _surfaceHigh,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                    color: sel ? _purple : _border, width: sel ? 1.5 : 1),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                if (sel) ...[
                  const Icon(Icons.check_rounded, color: _purple, size: 13),
                  const SizedBox(width: 5),
                ],
                Text(b, style: TextStyle(
                    color: sel ? _purple : _txtMid, fontSize: 12,
                    fontWeight: sel ? FontWeight.w600 : FontWeight.w400)),
              ]),
            ),
          );
        }).toList(),
      )),

      const SizedBox(height: 16),

      // ── Cities ────────────────────────────────────────────────────────
      _sectionHeader(
          icon: Icons.location_city_rounded, color: _orange,
          title: 'Preferred Cities',
          badge: '${_selectedCities.length} selected'),
      const SizedBox(height: 10),
      _card(child: Wrap(
        spacing: 8, runSpacing: 8,
        children: _cities.map((c) {
          final sel = _selectedCities.contains(c);
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() =>
            sel ? _selectedCities.remove(c) : _selectedCities.add(c)),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: sel ? _orange.withOpacity(0.12) : _surfaceHigh,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                    color: sel ? _orange : _border, width: sel ? 1.5 : 1),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.location_on_rounded,
                    color: sel ? _orange : _txtMid, size: 12),
                const SizedBox(width: 4),
                Text(c, style: TextStyle(
                    color: sel ? _orange : _txtMid, fontSize: 12,
                    fontWeight: sel ? FontWeight.w600 : FontWeight.w400)),
              ]),
            ),
          );
        }).toList(),
      )),

      const SizedBox(height: 28),

      // ── Save / Continue button ─────────────────────────────────────────
      _PrimaryBtn(
        label: 'Continue to Dashboard',
        isLoading: _isSaving,
        onTap: _isSaving ? null : _saveOnboarding,
        icon: Icons.arrow_forward_rounded,
      ),

      const SizedBox(height: 16),

      // Skip option — sends a COMPLETE profile doc (same shape as _saveOnboarding)
      // so Firestore creates a parseable doc for new users and AuthProvider
      // can set userProfile != null, which is what AuthWrapper checks.
      // Sending only {'onboardingComplete': true} fails for brand-new users
      // because userProfile stays null if the doc was never created before.
      GestureDetector(
        onTap: _isSaving
            ? null
            : () async {
          setState(() => _isSaving = true);
          await context.read<AuthProvider>().updateProfile({
            'cetRank':            null,
            'cetPercentile':      null,
            'category':           'OPEN',
            'gender':             '',
            'preferredBranches':  <String>[],
            'preferredCities':    <String>[],
            'onboardingComplete': true,
          });
          if (!mounted) return;
          setState(() => _isSaving = false);
          // Navigate directly — do NOT wait for AuthWrapper to react.
          _goToDashboard();
        },
        child: Center(
          child: Text(
            'Skip for now',
            style: TextStyle(
                color: _txtMid.withOpacity(0.7),
                fontSize: 13,
                fontWeight: FontWeight.w500),
          ),
        ),
      ),

      const SizedBox(height: 32),
    ]);
  }

  // ══════════════════════════════════════════════════════════════════════════
  // SHARED WIDGETS
  // ══════════════════════════════════════════════════════════════════════════

  Widget _logoSection({
    required IconData icon,
    required String title,
    required String subtitle,
  }) =>
      Column(children: [
        AnimatedBuilder(
          animation: _orbit,
          builder: (_, _w) => SizedBox(
            width: 86, height: 86,
            child: Stack(alignment: Alignment.center, children: [
              Transform.rotate(
                angle: _orbit.value * 2 * math.pi,
                child: CustomPaint(
                    size: const Size(86, 86),
                    painter: _DashRing(
                        radius: 40, color: _accent, dashes: 12, sw: 1.0)),
              ),
              Transform.rotate(
                angle: -_orbit.value * 2 * math.pi * 0.65,
                child: CustomPaint(
                    size: const Size(86, 86),
                    painter: _DashRing(
                        radius: 30, color: _purple, dashes: 7, sw: 0.8)),
              ),
              Container(
                width: 50, height: 50,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1E2D6B), Color(0xFF2D1F5E)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  border: Border.all(
                      color: _accent.withOpacity(0.5), width: 1.5),
                  boxShadow: [
                    BoxShadow(
                        color: _accent.withOpacity(0.38),
                        blurRadius: 20, spreadRadius: 2),
                  ],
                ),
                child: Icon(icon, color: Colors.white, size: 24),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 20),
        Text(title,
            style: const TextStyle(
                fontSize: 26, fontWeight: FontWeight.w800,
                color: _txtHi, letterSpacing: -0.8, height: 1.0)),
        const SizedBox(height: 10),
        Container(
          padding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
          decoration: BoxDecoration(
            color: _accent.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _accent.withOpacity(0.25)),
          ),
          child: Text(subtitle,
              style: const TextStyle(
                  fontSize: 12, color: _accent,
                  fontWeight: FontWeight.w500, letterSpacing: 0.2)),
        ),
      ]);

  Widget _card({required Widget child}) => Container(
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      color: _cardBg,
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: _border),
      boxShadow: [
        BoxShadow(color: Colors.black.withOpacity(0.4),
            blurRadius: 32, offset: const Offset(0, 12)),
      ],
    ),
    child: child,
  );

  Widget _cardHeader(String title, String sub) => Row(children: [
    Container(
      width: 4, height: 24,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
            colors: [_accent, _purple],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter),
        borderRadius: BorderRadius.circular(2),
      ),
    ),
    const SizedBox(width: 12),
    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(
          fontSize: 20, fontWeight: FontWeight.w700,
          color: _txtHi, letterSpacing: -0.4)),
      const SizedBox(height: 2),
      Text(sub, style: const TextStyle(fontSize: 13, color: _txtMid)),
    ]),
  ]);

  Widget _sectionHeader({
    required IconData icon,
    required Color color,
    required String title,
    String? badge,
  }) =>
      Row(children: [
        Container(
          width: 32, height: 32,
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: color.withOpacity(0.25)),
          ),
          child: Icon(icon, color: color, size: 16),
        ),
        const SizedBox(width: 10),
        Text(title, style: const TextStyle(
            color: _txtHi, fontSize: 14, fontWeight: FontWeight.w700)),
        if (badge != null) ...[
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(badge, style: TextStyle(
                color: color, fontSize: 10, fontWeight: FontWeight.w600)),
          ),
        ],
      ]);

  Widget _genderTile(String g, IconData icon, Color color) {
    final sel = _selectedGender == g;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _selectedGender = g),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: sel ? color.withOpacity(0.12) : _surfaceHigh,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: sel ? color : _border, width: sel ? 1.5 : 1),
        ),
        child: Column(children: [
          Icon(icon, color: sel ? color : _txtMid, size: 22),
          const SizedBox(height: 4),
          Text(g, style: TextStyle(
              color: sel ? color : _txtMid, fontSize: 12,
              fontWeight: sel ? FontWeight.w700 : FontWeight.w400)),
        ]),
      ),
    );
  }

  Widget _inputField(TextEditingController ctrl, String label, IconData icon,
      {TextInputType? keyboardType}) =>
      TextField(
        controller: ctrl,
        keyboardType: keyboardType,
        style: const TextStyle(color: _txtHi, fontSize: 14),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: _txtMid, fontSize: 12),
          prefixIcon: Icon(icon, color: _txtMid, size: 17),
          filled: true, fillColor: _surfaceHigh,
          contentPadding: const EdgeInsets.symmetric(
              horizontal: 14, vertical: 14),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: _border)),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: _accent, width: 1.5)),
        ),
      );

  Widget _pill({
    required String label,
    required bool selected,
    required VoidCallback onTap,
    required Color activeColor,
  }) =>
      GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: selected
                ? activeColor.withOpacity(0.14)
                : _surfaceHigh,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
                color: selected ? activeColor : _border,
                width: selected ? 1.5 : 1),
          ),
          child: Text(label, style: TextStyle(
              color: selected ? activeColor : _txtMid,
              fontSize: 12,
              fontWeight:
              selected ? FontWeight.w700 : FontWeight.w400)),
        ),
      );

  Widget _subLabel(String text) => Text(text,
      style: const TextStyle(
          color: _txtMid, fontSize: 11,
          fontWeight: FontWeight.w600, letterSpacing: 0.5));

  Widget _errorBanner(String? error) {
    if (error == null) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: _err.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _err.withOpacity(0.3)),
      ),
      child: Row(children: [
        const Icon(Icons.error_outline_rounded, color: _err, size: 16),
        const SizedBox(width: 8),
        Expanded(child: Text(error,
            style: const TextStyle(color: _err, fontSize: 13))),
      ]),
    );
  }

  Widget _fieldLabel(String t) => Text(t, style: const TextStyle(
      fontSize: 10, fontWeight: FontWeight.w700,
      color: _txtLow, letterSpacing: 1.2));

  Widget _eyeIcon(bool hidden, VoidCallback cb) => GestureDetector(
    onTap: cb,
    child: Padding(
        padding: const EdgeInsets.all(12),
        child: Icon(
            hidden
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
            color: _txtMid, size: 20)),
  );

  Widget _field({
    required TextEditingController ctrl,
    required String hint,
    required IconData icon,
    TextInputType? type,
    bool obscure = false,
    Widget? suffix,
    bool focused = false,
    required ValueChanged<bool> onFocus,
    ValueChanged<String>? onChanged,
    required FormFieldValidator<String> validator,
  }) =>
      Focus(
        onFocusChange: onFocus,
        child: TextFormField(
          controller: ctrl,
          keyboardType: type,
          obscureText: obscure,
          onChanged: onChanged,
          style: const TextStyle(
              color: _txtHi, fontSize: 15, fontWeight: FontWeight.w500),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: _txtLow, fontSize: 14),
            prefixIcon: Padding(
              padding: const EdgeInsets.only(left: 14, right: 10),
              child: Icon(icon,
                  color: focused ? _accent : _txtMid, size: 18),
            ),
            prefixIconConstraints:
            const BoxConstraints(minWidth: 0, minHeight: 0),
            suffixIcon: suffix,
            filled: true,
            fillColor: focused
                ? const Color(0xFF141826)
                : const Color(0xFF0C0E16),
            contentPadding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 17),
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: _border)),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: _border)),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide:
                const BorderSide(color: _accent, width: 1.5)),
            errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: _err)),
            focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide:
                const BorderSide(color: _err, width: 1.5)),
            errorStyle:
            const TextStyle(color: _err, fontSize: 11),
          ),
          validator: validator,
        ),
      );

  Widget _orDivider() => Row(children: [
    Expanded(child: Container(height: 1, color: _border)),
    const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16),
        child: Text('OR',
            style: TextStyle(
                color: _txtLow, fontSize: 11,
                fontWeight: FontWeight.w700, letterSpacing: 1.5))),
    Expanded(child: Container(height: 1, color: _border)),
  ]);

  Widget _signInRow() =>
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Text('Already have an account?  ',
            style: TextStyle(color: _txtMid, fontSize: 13)),
        GestureDetector(
          onTap: () {
            // SignupScreen is swapped in-place by AuthWrapper — pop() won't work.
            // Navigate directly to LoginScreen and clear the stack.
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (_) => false,
            );
          },
          child: const Text('Sign In',
              style: TextStyle(
                  color: _accent,
                  fontSize: 13,
                  fontWeight: FontWeight.w700)),
        ),
      ]);
}

// ════════════════════════════════════════════════════════════════════════════
// PASSWORD STRENGTH BAR
// ════════════════════════════════════════════════════════════════════════════
class _StrengthBar extends StatelessWidget {
  final String password;
  const _StrengthBar({required this.password});

  int get _score {
    if (password.isEmpty) return 0;
    int s = 0;
    if (password.length >= 8) s++;
    if (password.contains(RegExp(r'[A-Z]'))) s++;
    if (password.contains(RegExp(r'[0-9]'))) s++;
    if (password.contains(RegExp(r'[!@#\$%^&*]'))) s++;
    return s;
  }

  @override
  Widget build(BuildContext context) {
    if (password.isEmpty) return const SizedBox.shrink();
    const labels = ['', 'Weak', 'Fair', 'Good', 'Strong'];
    const colors = [
      Colors.transparent, Color(0xFFFF6B6B),
      Color(0xFFF59E0B), Color(0xFF4F7EFF), Color(0xFF22C55E),
    ];
    final s = _score;
    final col = colors[s];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: List.generate(4, (i) => Expanded(
        child: Container(
          margin: EdgeInsets.only(right: i < 3 ? 4 : 0),
          height: 3,
          decoration: BoxDecoration(
            color: i < s ? col : const Color(0xFF1E2130),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ))),
      const SizedBox(height: 5),
      Text(labels[s],
          style: TextStyle(
              color: col, fontSize: 11, fontWeight: FontWeight.w600)),
    ]);
  }
}

// ════════════════════════════════════════════════════════════════════════════
// PRIMARY BUTTON
// ════════════════════════════════════════════════════════════════════════════
class _PrimaryBtn extends StatefulWidget {
  final String label;
  final bool isLoading;
  final VoidCallback? onTap;
  final IconData? icon;

  const _PrimaryBtn({
    required this.label,
    required this.isLoading,
    required this.onTap,
    this.icon,
  });

  @override
  State<_PrimaryBtn> createState() => _PrimaryBtnState();
}

class _PrimaryBtnState extends State<_PrimaryBtn> {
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
                const Color(0xFF4F7EFF).withOpacity(0.5),
                const Color(0xFF7C3AED).withOpacity(0.5),
              ]
                  : [
                const Color(0xFF4F7EFF),
                const Color(0xFF7C3AED),
              ],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(14),
            boxShadow: widget.isLoading
                ? []
                : [
              BoxShadow(
                  color: const Color(0xFF4F7EFF).withOpacity(0.4),
                  blurRadius: 24,
                  offset: const Offset(0, 8)),
            ],
          ),
          child: Center(
            child: widget.isLoading
                ? const SizedBox(
                width: 22, height: 22,
                child: CircularProgressIndicator(
                    strokeWidth: 2.5, color: Colors.white))
                : Row(mainAxisSize: MainAxisSize.min, children: [
              Text(widget.label,
                  style: const TextStyle(
                      color: Colors.white, fontSize: 15,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.3)),
              if (widget.icon != null) ...[
                const SizedBox(width: 8),
                Icon(widget.icon, color: Colors.white, size: 16),
              ],
            ]),
          ),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// GOOGLE BUTTON
// ════════════════════════════════════════════════════════════════════════════
class _GoogleBtn extends StatefulWidget {
  final String label;
  final VoidCallback? onTap;
  final bool isLoading;

  const _GoogleBtn(
      {required this.label, required this.onTap, required this.isLoading});

  @override
  State<_GoogleBtn> createState() => _GoogleBtnState();
}

class _GoogleBtnState extends State<_GoogleBtn> {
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
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: 54,
          decoration: BoxDecoration(
            color: _pressed
                ? const Color(0xFF141826)
                : const Color(0xFF0F1117),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
                color: _pressed
                    ? const Color(0xFF2E3450)
                    : const Color(0xFF1E2130),
                width: 1.5),
          ),
          child: widget.isLoading
              ? const Center(
            child: SizedBox(
                width: 22, height: 22,
                child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Color(0xFF4285F4))),
          )
              : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            SizedBox(
                width: 22, height: 22,
                child: CustomPaint(painter: _GoogleGPainter())),
            const SizedBox(width: 12),
            Text(widget.label,
                style: const TextStyle(
                    color: Color(0xFFF0F2FF), fontSize: 15,
                    fontWeight: FontWeight.w600, letterSpacing: 0.1)),
          ]),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// GOOGLE G PAINTER
// ════════════════════════════════════════════════════════════════════════════
class _GoogleGPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final sc = s.width / 24.0;
    canvas.scale(sc, sc);
    const cx = 12.0;
    const cy = 12.0;
    const outerR = 10.5;
    const sw = 4.2;

    Paint p(Color c) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = sw
      ..strokeCap = StrokeCap.butt;

    final rect = Rect.fromCircle(
        center: const Offset(cx, cy), radius: outerR - sw / 2);
    double deg(double d) => d * math.pi / 180;

    canvas.drawArc(rect, deg(127), deg(186), false, p(const Color(0xFFEA4335)));
    canvas.drawArc(rect, deg(313), deg(42),  false, p(const Color(0xFFFBBC05)));
    canvas.drawArc(rect, deg(355), deg(88),  false, p(const Color(0xFF34A853)));
    canvas.drawArc(rect, deg(83),  deg(44),  false, p(const Color(0xFF4285F4)));

    const barY = cy + 0.3;
    const barLeft = cx + 0.5;
    const barRight = cx + outerR - sw * 0.15;
    final bar = Paint()
      ..color = const Color(0xFF4285F4)
      ..strokeWidth = sw
      ..strokeCap = StrokeCap.square;
    canvas.drawLine(
        const Offset(barLeft, barY), const Offset(barRight, barY), bar);
    canvas.drawLine(
        const Offset(barRight, barY),
        const Offset(barRight, cy + outerR * 0.38), bar);
  }

  @override
  bool shouldRepaint(_) => false;
}

// ════════════════════════════════════════════════════════════════════════════
// BACKGROUND PAINTER
// ════════════════════════════════════════════════════════════════════════════
class _SuBgPainter extends CustomPainter {
  final double t;
  _SuBgPainter(this.t);

  @override
  void paint(Canvas canvas, Size s) {
    void glow(Offset c, double r, Color col) {
      canvas.drawCircle(
          c, r,
          Paint()
            ..shader = RadialGradient(
                colors: [col, Colors.transparent])
                .createShader(Rect.fromCircle(center: c, radius: r)));
    }

    glow(
        Offset(s.width + 40 * math.sin(t * 2 * math.pi), -30), 220,
        const Color(0xFF7C3AED).withOpacity(0.08));
    glow(
        Offset(-50, s.height - 60 + 30 * math.cos(t * 2 * math.pi)), 280,
        const Color(0xFF4F7EFF).withOpacity(0.06));

    final dp = Paint()..color = const Color(0xFF7C3AED).withOpacity(0.04);
    const sp = 28.0;
    for (double x = 0; x < s.width; x += sp) {
      for (double y = 0; y < s.height; y += sp) {
        canvas.drawCircle(Offset(x, y), 1.2, dp);
      }
    }
  }

  @override
  bool shouldRepaint(_SuBgPainter o) => o.t != t;
}

// ════════════════════════════════════════════════════════════════════════════
// DASHED RING
// ════════════════════════════════════════════════════════════════════════════
class _DashRing extends CustomPainter {
  final double radius, sw;
  final Color color;
  final int dashes;

  const _DashRing(
      {required this.radius,
        required this.color,
        required this.dashes,
        required this.sw});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final paint = Paint()
      ..color = color
      ..strokeWidth = sw
      ..style = PaintingStyle.stroke;
    final gap = math.pi / dashes;
    for (int i = 0; i < dashes; i++) {
      canvas.drawArc(Rect.fromCircle(center: c, radius: radius),
          i * 2 * gap, gap * 0.7, false, paint);
    }
  }

  @override
  bool shouldRepaint(_) => true;
}