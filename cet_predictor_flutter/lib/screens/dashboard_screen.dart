import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'login_screen.dart';
import '../providers/app_provider.dart';
import 'predictor_screen.dart';
import 'college_directory_screen.dart';
import 'compare_screen.dart';
import 'chatbot_screen.dart';
import 'option_form_screen.dart';
import 'profile_screen.dart';
import 'resources_screen.dart';
import 'cutoff_trends_screen.dart';

// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
// DESIGN TOKENS
// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

class _T {
  // Backgrounds
  static const bg       = Color(0xFF080B14);
  static const surf     = Color(0xFF0F1320);
  static const surfHigh = Color(0xFF161D2E);
  static const glass    = Color(0x14FFFFFF);
  static const glassBrd = Color(0x22FFFFFF);

  // Borders
  static const bord     = Color(0xFF1E2538);
  static const bordSoft = Color(0xFF252D42);

  // Accents
  static const blue     = Color(0xFF4F7EFF);
  static const blueSoft = Color(0x1A4F7EFF);
  static const indigo   = Color(0xFF6366F1);
  static const purple   = Color(0xFF8B5CF6);
  static const cyan     = Color(0xFF06B6D4);
  static const green    = Color(0xFF10B981);
  static const amber    = Color(0xFFF59E0B);
  static const rose     = Color(0xFFF43F5E);
  static const pink     = Color(0xFFEC4899);

  // Text
  static const txt      = Color(0xFFF1F5FF);
  static const txtSub   = Color(0xFFB0BBDD);
  static const txtMut   = Color(0xFF5A6480);

  // Gradients
  static const heroGrad = LinearGradient(
    colors: [Color(0xFF1A237E), Color(0xFF0D1B5E), Color(0xFF0A0F2A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const blueGrad = LinearGradient(
    colors: [Color(0xFF4F7EFF), Color(0xFF6366F1)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const purpleGrad = LinearGradient(
    colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const greenGrad = LinearGradient(
    colors: [Color(0xFF10B981), Color(0xFF06B6D4)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const amberGrad = LinearGradient(
    colors: [Color(0xFFF59E0B), Color(0xFFF97316)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
// DASHBOARD
// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  final _screens = const [
    _HomeTab(),
    PredictorScreen(),
    CollegeDirectoryScreen(),
    CompareScreen(),
  ];

  Future<void> _onWillPop() async {
    if (_currentIndex != 0) {
      setState(() => _currentIndex = 0);
      return;
    }
    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: _T.surfHigh,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Exit App?',
            style: TextStyle(color: _T.txt, fontWeight: FontWeight.w700)),
        content: const Text('Are you sure you want to exit?',
            style: TextStyle(color: _T.txtMut, fontSize: 14)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel', style: TextStyle(color: _T.txtMut)),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Exit',
                style: TextStyle(color: _T.rose, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
    if (shouldExit == true) await SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) { if (!didPop) _onWillPop(); },
      child: Scaffold(
        backgroundColor: _T.bg,
        body: IndexedStack(index: _currentIndex, children: _screens),
        bottomNavigationBar: _buildNavBar(),
      ),
    );
  }

  Widget _buildNavBar() {
    const items = [
      (Icons.home_outlined,           Icons.home_rounded,           'Home'),
      (Icons.auto_graph_outlined,     Icons.auto_graph_rounded,     'Predict'),
      (Icons.school_outlined,         Icons.school_rounded,         'Colleges'),
      (Icons.compare_arrows_outlined, Icons.compare_arrows_rounded, 'Compare'),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: _T.surf,
        border: Border(top: BorderSide(color: _T.bord, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: List.generate(items.length, (i) {
              final active = _currentIndex == i;
              final item   = items[i];
              return Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _currentIndex = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 18, vertical: 6),
                          decoration: BoxDecoration(
                            color: active
                                ? _T.blue.withOpacity(0.15)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(
                            active ? item.$2 : item.$1,
                            color: active ? _T.blue : _T.txtMut,
                            size: 22,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(item.$3,
                            style: TextStyle(
                              color: active ? _T.blue : _T.txtMut,
                              fontSize: 10,
                              fontWeight: active
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                              letterSpacing: active ? 0.3 : 0,
                            )),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
// HOME TAB
// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

class _HomeTab extends StatelessWidget {
  const _HomeTab();

  // âœ… FIX: dynamic current year
  static int get _year => DateTime.now().year;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _T.bg,
      body: Stack(children: [
        // Ambient background glows
        Positioned(top: -120, right: -100,
            child: _Glow(_T.blue.withOpacity(0.12), 380)),
        Positioned(top: 300, left: -120,
            child: _Glow(_T.purple.withOpacity(0.09), 320)),
        Positioned(bottom: 100, right: -80,
            child: _Glow(_T.cyan.withOpacity(0.07), 260)),
        Positioned(bottom: 300, left: -40,
            child: _Glow(_T.indigo.withOpacity(0.06), 200)),

        SafeArea(
          child: Consumer2<AuthProvider, AppProvider>(
            builder: (ctx, auth, app, _) {
              final name      = auth.user?.displayName
                  ?? auth.user?.email ?? 'Student';
              final firstName = name.split(' ').first;
              final initial   = firstName.isNotEmpty
                  ? firstName[0].toUpperCase() : 'S';
              final photoUrl  = auth.user?.photoURL;
              final profile   = auth.userProfile;

              return CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                      child: _topBar(ctx, firstName, initial,
                          photoUrl, auth)),
                  SliverToBoxAdapter(
                      child: _heroCard(ctx, firstName)),
                  if (profile != null)
                    SliverToBoxAdapter(
                        child: _profileCard(profile)),
                  SliverToBoxAdapter(
                      child: _sectionLabel('Quick Actions')),
                  SliverToBoxAdapter(
                      child: _quickActions(ctx)),
                  SliverToBoxAdapter(
                      child: _sectionLabel('Explore')),
                  SliverToBoxAdapter(
                      child: _featureGrid(ctx)),
                  SliverToBoxAdapter(
                      child: _statsStrip()),
                  const SliverToBoxAdapter(child: SizedBox(height: 36)),
                ],
              );
            },
          ),
        ),
      ]),
    );
  }

  // â”€â”€ Top Bar â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  Widget _topBar(BuildContext ctx, String firstName, String initial,
      String? photoUrl, AuthProvider auth) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 16, 4),
      child: Row(children: [
        // Logo dot + title
        Container(
          width: 36, height: 36,
          decoration: BoxDecoration(
            gradient: _T.blueGrad,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(color: _T.blue.withOpacity(0.4),
                  blurRadius: 12, offset: const Offset(0, 4))
            ],
          ),
          child: const Icon(Icons.school_rounded,
              color: Colors.white, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Hey, $firstName ðŸ‘‹',
                  style: const TextStyle(
                      color: _T.txtMut, fontSize: 12,
                      fontWeight: FontWeight.w400)),
              const Text('CET College Predictor',
                  style: TextStyle(
                      color: _T.txt, fontSize: 18,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5)),
            ],
          ),
        ),
        // AI Chat
        _IconBtn(
          icon: Icons.smart_toy_outlined,
          color: _T.blue,
          onTap: () => Navigator.of(ctx).push(
              MaterialPageRoute(builder: (_) => const ChatbotScreen())),
        ),
        const SizedBox(width: 8),
        // Avatar
        GestureDetector(
          onTap: () => Navigator.of(ctx).push(
              MaterialPageRoute(builder: (_) => const ProfileScreen())),
          child: _Avatar(photoUrl: photoUrl, initial: initial, size: 40),
        ),
        const SizedBox(width: 8),
        _LogoutBtn(auth: auth),
        const SizedBox(width: 4),
      ]),
    );
  }

  // â”€â”€ Hero Card â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  Widget _heroCard(BuildContext ctx, String firstName) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 18, 20, 0),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF131D4F), Color(0xFF1A1250), Color(0xFF0C0E28)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: _T.blue.withOpacity(0.25), width: 1.5),
        boxShadow: [
          BoxShadow(color: _T.blue.withOpacity(0.18),
              blurRadius: 40, offset: const Offset(0, 16)),
          BoxShadow(color: _T.purple.withOpacity(0.12),
              blurRadius: 30, offset: const Offset(-8, 8)),
        ],
      ),
      child: Stack(children: [
        // Decorative mesh dots
        Positioned(top: 12, right: 14,
            child: _MeshDots(color: _T.blue.withOpacity(0.18))),
        // Glow orb top-right
        Positioned(top: -30, right: -30,
            child: _Glow(_T.purple.withOpacity(0.25), 160)),

        Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Badge row
              Row(children: [
                _Badge(
                  // âœ… FIX: uses current year dynamically
                  'MHT-CET $_year',
                  _T.blue, icon: Icons.verified_rounded,
                ),
                const SizedBox(width: 8),
                _Badge('AI Powered', _T.green,
                    icon: Icons.bolt_rounded),
              ]),
              const SizedBox(height: 16),
              // Headline
              const Text('Find Your\nPerfect College',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      height: 1.15,
                      letterSpacing: -0.8)),
              const SizedBox(height: 8),
              Text(
                'AI predictions based on your rank,\ncategory & preferences',
                style: TextStyle(
                    color: Colors.white.withOpacity(0.55),
                    fontSize: 13, height: 1.5),
              ),
              const SizedBox(height: 20),
              // CTA row
              Row(children: [
                // Predict Now button
                GestureDetector(
                  onTap: () {
                    final s = ctx.findAncestorStateOfType<
                        _DashboardScreenState>();
                    s?.setState(() => s._currentIndex = 1);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(
                      gradient: _T.blueGrad,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                            color: _T.blue.withOpacity(0.5),
                            blurRadius: 20,
                            offset: const Offset(0, 8))
                      ],
                    ),
                    child: const Row(
                        mainAxisSize: MainAxisSize.min, children: [
                      Text('Predict Now',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                              letterSpacing: 0.2)),
                      SizedBox(width: 6),
                      Icon(Icons.arrow_forward_rounded,
                          color: Colors.white, size: 16),
                    ]),
                  ),
                ),
                const SizedBox(width: 10),
                // Trends shortcut
                GestureDetector(
                  onTap: () => Navigator.of(ctx).push(MaterialPageRoute(
                      builder: (_) => const CutoffTrendsScreen())),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: Colors.white.withOpacity(0.15)),
                    ),
                    child: const Row(
                        mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.trending_up_rounded,
                          color: Colors.white70, size: 16),
                      SizedBox(width: 6),
                      Text('Trends',
                          style: TextStyle(
                              color: Colors.white70,
                              fontWeight: FontWeight.w600,
                              fontSize: 13)),
                    ]),
                  ),
                ),
              ]),
            ],
          ),
        ),
      ]),
    );
  }

  // â”€â”€ Profile Stats Card â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  Widget _profileCard(dynamic profile) {
    final rank       = profile.cetRank?.toString()       ?? 'â€”';
    final percentile = profile.cetPercentile?.toString() ?? 'â€”';
    final category   = profile.category                  ?? 'â€”';
    final cities     = (profile.preferredCities   as List).length;
    final branches   = (profile.preferredBranches as List).length;

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _T.surf,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _T.bord),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(
              width: 32, height: 32,
              decoration: BoxDecoration(
                  gradient: _T.blueGrad,
                  borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.person_rounded,
                  color: Colors.white, size: 16),
            ),
            const SizedBox(width: 10),
            const Text('Your Profile',
                style: TextStyle(color: _T.txt, fontSize: 14,
                    fontWeight: FontWeight.w700)),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: _T.green.withOpacity(0.12),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _T.green.withOpacity(0.3)),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Container(width: 6, height: 6,
                    decoration: const BoxDecoration(
                        color: _T.green, shape: BoxShape.circle)),
                const SizedBox(width: 5),
                const Text('Synced',
                    style: TextStyle(color: _T.green,
                        fontSize: 10, fontWeight: FontWeight.w600)),
              ]),
            ),
          ]),
          const SizedBox(height: 16),
          // Stats grid
          Row(children: [
            _StatPill('Rank', rank, _T.blue, Icons.leaderboard_rounded),
            const SizedBox(width: 8),
            _StatPill('Percentile', '$percentile%', _T.purple,
                Icons.percent_rounded),
            const SizedBox(width: 8),
            _StatPill('Category', category, _T.amber,
                Icons.category_rounded),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            _StatPill('Cities', '$cities selected', _T.green,
                Icons.location_on_rounded),
            const SizedBox(width: 8),
            _StatPill('Branches', '$branches selected', _T.pink,
                Icons.engineering_rounded),
            const SizedBox(width: 8),
            Expanded(child: const SizedBox()), // spacer
          ]),
        ],
      ),
    );
  }

  // â”€â”€ Quick Actions â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  Widget _quickActions(BuildContext ctx) {
    final actions = [
      (Icons.auto_graph_rounded, 'Predict', _T.blue, _T.blueGrad, () {
        final s = ctx.findAncestorStateOfType<_DashboardScreenState>();
        s?.setState(() => s._currentIndex = 1);
      }),
      (Icons.compare_arrows_rounded, 'Compare', _T.purple,
      _T.purpleGrad, () {
        final s = ctx.findAncestorStateOfType<_DashboardScreenState>();
        s?.setState(() => s._currentIndex = 3);
      }),
      (Icons.format_list_numbered_rounded, 'Options', _T.green,
      _T.greenGrad, () => Navigator.of(ctx).push(
          MaterialPageRoute(
              builder: (_) => const OptionFormScreen()))),
      (Icons.smart_toy_rounded, 'AI Chat', _T.amber,
      _T.amberGrad, () => Navigator.of(ctx).push(
          MaterialPageRoute(
              builder: (_) => const ChatbotScreen()))),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: List.generate(actions.length, (i) {
          final a = actions[i];
          return Expanded(
            child: GestureDetector(
              onTap: a.$5,
              child: Container(
                margin: EdgeInsets.only(
                    right: i < actions.length - 1 ? 10 : 0),
                padding: const EdgeInsets.symmetric(vertical: 18),
                decoration: BoxDecoration(
                  color: _T.surf,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: _T.bord),
                ),
                child: Column(children: [
                  Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(
                      gradient: a.$4,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                            color: a.$3.withOpacity(0.35),
                            blurRadius: 12,
                            offset: const Offset(0, 5))
                      ],
                    ),
                    child: Icon(a.$1, color: Colors.white, size: 20),
                  ),
                  const SizedBox(height: 9),
                  Text(a.$2,
                      style: const TextStyle(
                          color: _T.txtSub,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.2)),
                ]),
              ),
            ),
          );
        }),
      ),
    );
  }

  // â”€â”€ Feature Grid â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  Widget _featureGrid(BuildContext ctx) {
    final features = [
      _FeatureData(
        Icons.trending_up_rounded,
        'Cutoff Trends',
        'Historical data\n2021â€“2025',
        _T.cyan,
        const LinearGradient(
            colors: [Color(0xFF0891B2), Color(0xFF06B6D4)]),
            () => Navigator.of(ctx).push(MaterialPageRoute(
            builder: (_) => const CutoffTrendsScreen())),
      ),
      _FeatureData(
        Icons.school_rounded,
        'College Search',
        '368+ colleges\nwith details',
        _T.blue,
        _T.blueGrad,
            () {
          final s = ctx.findAncestorStateOfType<_DashboardScreenState>();
          s?.setState(() => s._currentIndex = 2);
        },
      ),
      _FeatureData(
        Icons.format_list_numbered_rounded,
        'Option Form',
        'Build preference\nlist for CAP',
        _T.purple,
        _T.purpleGrad,
            () => Navigator.of(ctx).push(MaterialPageRoute(
            builder: (_) => const OptionFormScreen())),
      ),
      _FeatureData(
        Icons.menu_book_rounded,
        'Resources',
        'Docs, guides\n& scholarships',
        _T.green,
        _T.greenGrad,
            () => Navigator.of(ctx).push(MaterialPageRoute(
            builder: (_) => const ResourcesScreen())),
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          // Top row â€” 2 cards side by side
          Row(children: [
            _FeatureCard(features[0], big: true),
            const SizedBox(width: 12),
            _FeatureCard(features[1], big: true),
          ]),
          const SizedBox(height: 12),
          // Bottom row â€” 2 cards side by side
          Row(children: [
            _FeatureCard(features[2], big: true),
            const SizedBox(width: 12),
            _FeatureCard(features[3], big: true),
          ]),
        ],
      ),
    );
  }

  // â”€â”€ Stats Strip â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

  Widget _statsStrip() {
    final stats = [
      ('368+', 'Colleges'),
      ('50+', 'Branches'),
      ('4 Yrs', 'Cutoff Data'),
      ('AI', 'Powered'),
    ];
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            _T.blue.withOpacity(0.08),
            _T.purple.withOpacity(0.08),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _T.blue.withOpacity(0.15)),
      ),
      child: Row(
        children: stats.map((s) => Expanded(
          child: Column(children: [
            Text(s.$1,
                style: const TextStyle(
                    color: _T.txt,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5)),
            const SizedBox(height: 2),
            Text(s.$2,
                style: const TextStyle(
                    color: _T.txtMut, fontSize: 10,
                    fontWeight: FontWeight.w500)),
          ]),
        )).toList(),
      ),
    );
  }

  Widget _sectionLabel(String label) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 26, 20, 12),
    child: Row(children: [
      Container(width: 3, height: 16,
          decoration: BoxDecoration(
              gradient: _T.blueGrad,
              borderRadius: BorderRadius.circular(2))),
      const SizedBox(width: 10),
      Text(label,
          style: const TextStyle(
              color: _T.txt, fontSize: 16,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.2)),
    ]),
  );
}

// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
// FEATURE CARD
// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

class _FeatureData {
  final IconData icon;
  final String title, subtitle;
  final Color color;
  final LinearGradient grad;
  final VoidCallback onTap;
  const _FeatureData(this.icon, this.title, this.subtitle,
      this.color, this.grad, this.onTap);
}

class _FeatureCard extends StatelessWidget {
  final _FeatureData f;
  final bool big;
  const _FeatureCard(this.f, {this.big = false});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: f.onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _T.surf,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _T.bord),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42, height: 42,
                decoration: BoxDecoration(
                  gradient: f.grad,
                  borderRadius: BorderRadius.circular(13),
                  boxShadow: [
                    BoxShadow(
                        color: f.color.withOpacity(0.4),
                        blurRadius: 12,
                        offset: const Offset(0, 4))
                  ],
                ),
                child: Icon(f.icon, color: Colors.white, size: 20),
              ),
              const SizedBox(height: 12),
              Text(f.title,
                  style: const TextStyle(
                      color: _T.txt, fontSize: 13,
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(f.subtitle,
                  style: const TextStyle(
                      color: _T.txtMut, fontSize: 11,
                      height: 1.4)),
              const SizedBox(height: 10),
              Row(children: [
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: f.color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: f.color.withOpacity(0.25)),
                  ),
                  child: Icon(Icons.arrow_forward_ios_rounded,
                      color: f.color, size: 11),
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}

// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
// SMALL WIDGETS
// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;
  const _Badge(this.label, this.color, {this.icon});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: color.withOpacity(0.15),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: color.withOpacity(0.35)),
    ),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      if (icon != null) ...[
        Icon(icon, color: color, size: 12),
        const SizedBox(width: 4),
      ],
      Text(label,
          style: TextStyle(
              color: color, fontSize: 11,
              fontWeight: FontWeight.w700)),
    ]),
  );
}

class _StatPill extends StatelessWidget {
  final String label, value;
  final Color color;
  final IconData icon;
  const _StatPill(this.label, this.value, this.color, this.icon);

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: color.withOpacity(0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.18)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(icon, color: color.withOpacity(0.7), size: 11),
          const SizedBox(width: 4),
          Text(label,
              style: TextStyle(
                  color: color.withOpacity(0.7),
                  fontSize: 9, fontWeight: FontWeight.w600,
                  letterSpacing: 0.3)),
        ]),
        const SizedBox(height: 3),
        Text(value,
            style: TextStyle(
                color: color, fontSize: 12,
                fontWeight: FontWeight.w800),
            maxLines: 1, overflow: TextOverflow.ellipsis),
      ]),
    ),
  );
}

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _IconBtn({required this.icon, required this.color,
    required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 40, height: 40,
      decoration: BoxDecoration(
        color: _T.surf,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _T.bord),
      ),
      child: Icon(icon, color: color, size: 20),
    ),
  );
}

class _Avatar extends StatelessWidget {
  final String? photoUrl;
  final String initial;
  final double size;
  const _Avatar({required this.photoUrl, required this.initial,
    required this.size});

  @override
  Widget build(BuildContext context) {
    if (photoUrl != null && photoUrl!.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.network(photoUrl!, width: size, height: size,
            fit: BoxFit.cover,
            loadingBuilder: (_, c, p) =>
            p == null ? c : _fallback(),
            errorBuilder: (_, __, ___) => _fallback()),
      );
    }
    return _fallback();
  }

  Widget _fallback() => Container(
    width: size, height: size,
    decoration: BoxDecoration(
        gradient: _T.blueGrad,
        borderRadius: BorderRadius.circular(12)),
    child: Center(
      child: Text(initial,
          style: TextStyle(color: Colors.white,
              fontWeight: FontWeight.w700, fontSize: size * 0.38)),
    ),
  );
}

class _LogoutBtn extends StatelessWidget {
  final AuthProvider auth;
  const _LogoutBtn({required this.auth});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => _confirm(context),
    child: Container(
      width: 40, height: 40,
      decoration: BoxDecoration(
        color: _T.rose.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _T.rose.withOpacity(0.22)),
      ),
      child: const Icon(Icons.logout_rounded, color: _T.rose, size: 18),
    ),
  );

  Future<void> _confirm(BuildContext ctx) async {
    final ok = await showDialog<bool>(
      context: ctx,
      builder: (_) => AlertDialog(
        backgroundColor: _T.surfHigh,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        title: const Text('Log Out?',
            style: TextStyle(
                color: _T.txt, fontWeight: FontWeight.w700)),
        content: const Text('You will be returned to the login screen.',
            style: TextStyle(color: _T.txtMut, fontSize: 14)),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel',
                  style: TextStyle(color: _T.txtMut))),
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Log Out',
                  style: TextStyle(
                      color: _T.rose,
                      fontWeight: FontWeight.w600))),
        ],
      ),
    );
    if (ok == true && ctx.mounted) {
      await auth.signOut();
      if (ctx.mounted) {
        Navigator.of(ctx).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const LoginScreen()),
                (_) => false);
      }
    }
  }
}

class _Glow extends StatelessWidget {
  final Color color;
  final double size;
  const _Glow(this.color, this.size);

  @override
  Widget build(BuildContext context) => Container(
    width: size, height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: RadialGradient(colors: [color, Colors.transparent]),
    ),
  );
}

class _MeshDots extends StatelessWidget {
  final Color color;
  const _MeshDots({required this.color});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 60, height: 60,
    child: CustomPaint(painter: _DotPainter(color)),
  );
}

class _DotPainter extends CustomPainter {
  final Color color;
  const _DotPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = color;
    const spacing = 12.0;
    const dotR = 1.5;
    for (double x = 0; x <= size.width; x += spacing) {
      for (double y = 0; y <= size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), dotR, p);
      }
    }
  }
  @override
  bool shouldRepaint(_) => false;
}
