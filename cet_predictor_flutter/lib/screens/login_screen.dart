import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'signup_screen.dart';
import 'dashboard_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with TickerProviderStateMixin {
  final _formKey     = GlobalKey<FormState>();
  final _emailCtrl   = TextEditingController();
  final _passCtrl    = TextEditingController();
  bool _hidePass     = true;
  bool _emailFocused = false;
  bool _passFocused  = false;

  late AnimationController _entry;
  late AnimationController _orbit;
  late Animation<double>   _fade;
  late Animation<Offset>   _slide;

  // â”€â”€ colours â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  static const _bg      = Color(0xFF080A10);
  static const _cardBg  = Color(0xFF0F1117);
  static const _border  = Color(0xFF1E2130);
  static const _accent  = Color(0xFF4F7EFF);
  static const _purple  = Color(0xFF7C3AED);
  static const _txtHi   = Color(0xFFF0F2FF);
  static const _txtMid  = Color(0xFF8892A4);
  static const _txtLow  = Color(0xFF3E4557);
  static const _err     = Color(0xFFFF6B6B);

  @override
  void initState() {
    super.initState();
    _entry = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));
    _orbit = AnimationController(vsync: this, duration: const Duration(seconds: 18))..repeat();

    _fade  = CurvedAnimation(parent: _entry, curve: Curves.easeOut);
    _slide = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero)
        .animate(CurvedAnimation(parent: _entry, curve: Curves.easeOutCubic));

    Future.delayed(const Duration(milliseconds: 100), () => _entry.forward());
  }

  @override
  void dispose() {
    _entry.dispose(); _orbit.dispose();
    _emailCtrl.dispose(); _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final success = await auth.signInWithEmail(_emailCtrl.text.trim(), _passCtrl.text);
    if (success && mounted) _next();
  }

  Future<void> _google() async {
    final auth = context.read<AuthProvider>();
    final success = await auth.signInWithGoogle();
    if (success && mounted) _next();
  }

  void _next() {
    final p = context.read<AuthProvider>().userProfile;
    Navigator.of(context).pushReplacement(MaterialPageRoute(
      builder: (_) => (p != null && p.onboardingComplete) ? const DashboardScreen() : const SignupScreen(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height;
    return Scaffold(
      backgroundColor: _bg,
      body: Stack(children: [

        // â”€â”€ animated background rings â”€â”€
        AnimatedBuilder(
          animation: _orbit,
          builder: (_, _w) => CustomPaint(
            size: Size(MediaQuery.of(context).size.width, h),
            painter: _BgPainter(_orbit.value),
          ),
        ),

        // â”€â”€ content â”€â”€
        SafeArea(
          child: FadeTransition(
            opacity: _fade,
            child: SlideTransition(
              position: _slide,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 24),
                    _logoSection(),
                    const SizedBox(height: 44),
                    _buildCard(),
                    const SizedBox(height: 24),
                    _orDivider(),
                    const SizedBox(height: 20),
                    _googleBtn(),
                    const SizedBox(height: 36),
                    _signUpRow(),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ),
      ]),
    );
  }

  // â”€â”€ logo â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  Widget _logoSection() => Column(children: [
    _LogoMark(orbitAnim: _orbit),
    const SizedBox(height: 20),
    const Text('CET College Predictor',
        style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800,
            color: _txtHi, letterSpacing: -1.0, height: 1)),
    const SizedBox(height: 8),
    Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      decoration: BoxDecoration(
        color: _accent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _accent.withValues(alpha: 0.25)),
      ),
      child: const Text('Your smart college companion',
          style: TextStyle(fontSize: 12, color: _accent,
              fontWeight: FontWeight.w500, letterSpacing: 0.3)),
    ),
  ]);

  // â”€â”€ main card â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  Widget _buildCard() => Container(
    padding: const EdgeInsets.all(28),
    decoration: BoxDecoration(
      color: _cardBg,
      borderRadius: BorderRadius.circular(28),
      border: Border.all(color: _border),
      boxShadow: [
        BoxShadow(color: Colors.black.withValues(alpha: 0.5), blurRadius: 40, offset: const Offset(0, 16)),
        BoxShadow(color: _accent.withValues(alpha: 0.04), blurRadius: 60, spreadRadius: 10),
      ],
    ),
    child: Form(
      key: _formKey,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Container(width: 4, height: 24, decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [_accent, _purple], begin: Alignment.topCenter, end: Alignment.bottomCenter),
            borderRadius: BorderRadius.circular(2),
          )),
          const SizedBox(width: 12),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
            Text('Welcome back', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: _txtHi, letterSpacing: -0.5)),
            SizedBox(height: 2),
            Text('Sign in to your account', style: TextStyle(fontSize: 13, color: _txtMid)),
          ]),
        ]),
        const SizedBox(height: 30),

        // Email
        _fieldLabel('EMAIL ADDRESS'),
        const SizedBox(height: 8),
        _field(
          ctrl: _emailCtrl,
          hint: 'you@example.com',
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

        // Password
        _fieldLabel('PASSWORD'),
        const SizedBox(height: 8),
        _field(
          ctrl: _passCtrl,
          hint: 'â€¢â€¢â€¢â€¢â€¢â€¢â€¢â€¢',
          icon: Icons.lock_outline_rounded,
          obscure: _hidePass,
          focused: _passFocused,
          onFocus: (v) => setState(() => _passFocused = v),
          suffix: GestureDetector(
            onTap: () => setState(() => _hidePass = !_hidePass),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Icon(_hidePass ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                  color: _txtMid, size: 20),
            ),
          ),
          validator: (v) {
            if (v == null || v.isEmpty) return 'Enter your password';
            if (v.length < 6) return 'Minimum 6 characters';
            return null;
          },
        ),
        const SizedBox(height: 26),

        // error
        Consumer<AuthProvider>(builder: (_, auth, _w) {
          if (auth.error == null) return const SizedBox.shrink();
          return Container(
            margin: const EdgeInsets.only(bottom: 18),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: _err.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _err.withValues(alpha: 0.3)),
            ),
            child: Row(children: [
              const Icon(Icons.error_outline_rounded, color: _err, size: 16),
              const SizedBox(width: 8),
              Expanded(child: Text(auth.error!, style: const TextStyle(color: _err, fontSize: 13))),
            ]),
          );
        }),

        // button
        Consumer<AuthProvider>(builder: (_, auth, _w) => _SignInButton(
          isLoading: auth.isLoading,
          onTap: auth.isLoading ? null : _login,
        )),
      ]),
    ),
  );

  Widget _fieldLabel(String t) => Text(t, style: const TextStyle(
    fontSize: 10, fontWeight: FontWeight.w700, color: _txtLow, letterSpacing: 1.2,
  ));

  Widget _field({
    required TextEditingController ctrl,
    required String hint,
    required IconData icon,
    TextInputType? type,
    bool obscure = false,
    Widget? suffix,
    bool focused = false,
    required ValueChanged<bool> onFocus,
    required FormFieldValidator<String> validator,
  }) => Focus(
    onFocusChange: onFocus,
    child: TextFormField(
      controller: ctrl,
      keyboardType: type,
      obscureText: obscure,
      style: const TextStyle(color: _txtHi, fontSize: 15, fontWeight: FontWeight.w500),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: _txtLow, fontSize: 14),
        prefixIcon: Padding(
          padding: const EdgeInsets.only(left: 14, right: 10),
          child: Icon(icon, color: focused ? _accent : _txtMid, size: 18),
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
        suffixIcon: suffix,
        filled: true,
        fillColor: focused ? const Color(0xFF141826) : const Color(0xFF0C0E16),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: _border)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: _border)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: _accent, width: 1.5)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: _err)),
        focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: _err, width: 1.5)),
        errorStyle: const TextStyle(color: _err, fontSize: 11),
      ),
      validator: validator,
    ),
  );

  // â”€â”€ OR divider â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  Widget _orDivider() => Row(children: [
    Expanded(child: Container(height: 1, color: _border)),
    Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Text('OR', style: const TextStyle(color: _txtLow, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.5)),
    ),
    Expanded(child: Container(height: 1, color: _border)),
  ]);

  // â”€â”€ Google button â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  Widget _googleBtn() => Consumer<AuthProvider>(
    builder: (_, auth, _w) => _GoogleButton(
      onTap: auth.isLoading ? null : _google,
      isLoading: auth.isLoading,
    ),
  );

  // â”€â”€ sign up row â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  Widget _signUpRow() => Row(mainAxisAlignment: MainAxisAlignment.center, children: [
    const Text("Don't have an account?  ", style: TextStyle(color: _txtMid, fontSize: 13)),
    GestureDetector(
      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SignupScreen())),
      child: const Text('Sign Up', style: TextStyle(color: _accent, fontSize: 13, fontWeight: FontWeight.w700)),
    ),
  ]);
}

// â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•
// LOGO MARK â€” animated orbit rings
// â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•
class _LogoMark extends StatelessWidget {
  final Animation<double> orbitAnim;
  const _LogoMark({required this.orbitAnim});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: orbitAnim,
      builder: (_, _w) => SizedBox(width: 90, height: 90, child: Stack(
        alignment: Alignment.center,
        children: [
          // outer ring
          Transform.rotate(
            angle: orbitAnim.value * 2 * math.pi,
            child: CustomPaint(size: const Size(90, 90), painter: _RingPainter(
              radius: 42, color: const Color(0xFF4F7EFF), dashCount: 12, strokeW: 1.0,
            )),
          ),
          // inner ring
          Transform.rotate(
            angle: -orbitAnim.value * 2 * math.pi * 0.7,
            child: CustomPaint(size: const Size(90, 90), painter: _RingPainter(
              radius: 32, color: const Color(0xFF7C3AED), dashCount: 8, strokeW: 0.8,
            )),
          ),
          // core
          Container(
            width: 52, height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [Color(0xFF1E2D6B), Color(0xFF2D1F5E)],
                begin: Alignment.topLeft, end: Alignment.bottomRight,
              ),
              border: Border.all(color: const Color(0xFF4F7EFF).withValues(alpha: 0.5), width: 1.5),
              boxShadow: [
                BoxShadow(color: const Color(0xFF4F7EFF).withValues(alpha: 0.4), blurRadius: 20, spreadRadius: 2),
              ],
            ),
            child: const Icon(Icons.school_rounded, color: Colors.white, size: 26),
          ),
        ],
      )),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double radius, strokeW;
  final Color color;
  final int dashCount;
  const _RingPainter({required this.radius, required this.color, required this.dashCount, required this.strokeW});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final paint = Paint()..color = color..strokeWidth = strokeW..style = PaintingStyle.stroke;
    final gap = math.pi / dashCount;
    for (int i = 0; i < dashCount; i++) {
      final start = i * 2 * gap;
      canvas.drawArc(Rect.fromCircle(center: c, radius: radius), start, gap * 0.7, false, paint);
    }
  }

  @override
  bool shouldRepaint(_) => true;
}

// â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•
// BACKGROUND PAINTER
// â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•
class _BgPainter extends CustomPainter {
  final double t;
  _BgPainter(this.t);

  @override
  void paint(Canvas canvas, Size s) {
    void glow(Offset c, double r, Color col) {
      canvas.drawCircle(c, r, Paint()..shader = RadialGradient(
        colors: [col, Colors.transparent],
      ).createShader(Rect.fromCircle(center: c, radius: r)));
    }

    // top-right glow
    glow(Offset(s.width + 40 * math.sin(t * 2 * math.pi) , -30), 200,
        const Color(0xFF4F7EFF).withValues(alpha: 0.07));
    // bottom-left glow
    glow(Offset(-60, s.height - 80 + 30 * math.cos(t * 2 * math.pi)), 260,
        const Color(0xFF7C3AED).withValues(alpha: 0.06));

    // subtle dot grid
    final dotPaint = Paint()..color = const Color(0xFF4F7EFF).withValues(alpha: 0.04);
    const sp = 28.0;
    for (double x = 0; x < s.width; x += sp) {
      for (double y = 0; y < s.height; y += sp) {
        canvas.drawCircle(Offset(x, y), 1.2, dotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(_BgPainter old) => old.t != t;
}

// â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•
// SIGN IN BUTTON â€” gradient with press animation
// â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•
class _SignInButton extends StatefulWidget {
  final bool isLoading;
  final VoidCallback? onTap;
  const _SignInButton({required this.isLoading, required this.onTap});

  @override
  State<_SignInButton> createState() => _SignInButtonState();
}

class _SignInButtonState extends State<_SignInButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) { setState(() => _pressed = false); widget.onTap?.call(); },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(
          height: 54,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF4F7EFF), Color(0xFF7C3AED)],
              begin: Alignment.centerLeft, end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(color: const Color(0xFF4F7EFF).withValues(alpha: 0.4), blurRadius: 24, offset: const Offset(0, 8)),
            ],
          ),
          child: Center(child: widget.isLoading
              ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
              : const Text('Sign In', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700, letterSpacing: 0.3)),
          ),
        ),
      ),
    );
  }
}

// â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•
// GOOGLE BUTTON â€” proper SVG-accurate Google logo
// â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•â•
class _GoogleButton extends StatefulWidget {
  final VoidCallback? onTap;
  final bool isLoading;
  const _GoogleButton({required this.onTap, required this.isLoading});

  @override
  State<_GoogleButton> createState() => _GoogleButtonState();
}

class _GoogleButtonState extends State<_GoogleButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) { setState(() => _pressed = false); widget.onTap?.call(); },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: 54,
          decoration: BoxDecoration(
            color: _pressed ? const Color(0xFF141826) : const Color(0xFF0F1117),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _pressed ? const Color(0xFF2E3450) : const Color(0xFF1E2130), width: 1.5),
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const _GoogleLogo(size: 22),
            const SizedBox(width: 12),
            const Text('Continue with Google',
                style: TextStyle(color: Color(0xFFF0F2FF), fontSize: 15, fontWeight: FontWeight.w600, letterSpacing: 0.1)),
          ]),
        ),
      ),
    );
  }
}

// â”€â”€ Proper Google 'G' logo drawn with paths â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _GoogleLogo extends StatelessWidget {
  final double size;
  const _GoogleLogo({required this.size});

  @override
  Widget build(BuildContext context) {
    return SizedBox(width: size, height: size, child: CustomPaint(painter: _GoogleLogoPainter()));
  }
}

class _GoogleLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    // Design grid: 24Ã—24 units
    final sc = s.width / 24.0;
    canvas.scale(sc, sc);

    const cx = 12.0;
    const cy = 12.0;
    const outerR = 10.5;
    const sw = 4.2; // stroke width â€” thick enough to read at 22px

    Paint p(Color c) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = sw
      ..strokeCap = StrokeCap.butt;

    final rect = Rect.fromCircle(center: const Offset(cx, cy), radius: outerR - sw / 2);

    double deg(double d) => d * math.pi / 180;

    // â”€â”€ The 4-colour Google G arcs (angles measured clockwise from 3 o'clock) â”€â”€
    // Red   : ~127Â° â†’ 300Â° (top-left, left, bottom-left portion)
    canvas.drawArc(rect, deg(127),  deg(186), false, p(const Color(0xFFEA4335)));
    // Yellow: ~313Â° â†’ 360Â° (bottom-left notch)
    canvas.drawArc(rect, deg(313),  deg(42),  false, p(const Color(0xFFFBBC05)));
    // Green : ~355Â° â†’ 86Â°  (bottom, bottom-right)
    canvas.drawArc(rect, deg(355),  deg(88),  false, p(const Color(0xFF34A853)));
    // Blue  : ~83Â°  â†’ 127Â° (right, top-right back to red)
    canvas.drawArc(rect, deg(83),   deg(44),  false, p(const Color(0xFF4285F4)));

    // â”€â”€ Horizontal crossbar of the G â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
    // Sits at vertical-centre (cy), spanning from ~55% radius to outer edge
    // This is the defining stroke that makes it a "G" not just an "O"
    const barY = cy + 0.3; // very slight offset below true centre
    const barLeft  = cx + 0.5;          // starts just right of centre
    const barRight = cx + outerR - sw * 0.15; // ends near outer edge

    canvas.drawLine(
      const Offset(barLeft, barY),
      const Offset(barRight, barY),
      Paint()
        ..color = const Color(0xFF4285F4)
        ..strokeWidth = sw
        ..strokeCap = StrokeCap.square,
    );

    // â”€â”€ Small vertical drop at the end of the crossbar â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
    // The real Google G has the bar end drop slightly down
    canvas.drawLine(
      const Offset(barRight, barY),
      const Offset(barRight, cy + outerR * 0.38),
      Paint()
        ..color = const Color(0xFF4285F4)
        ..strokeWidth = sw
        ..strokeCap = StrokeCap.square,
    );
  }

  @override
  bool shouldRepaint(_) => false;
}
