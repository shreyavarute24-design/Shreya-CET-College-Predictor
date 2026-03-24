import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class ResourcesScreen extends StatefulWidget {
  const ResourcesScreen({super.key});
  @override
  State<ResourcesScreen> createState() => _ResourcesScreenState();
}

class _ResourcesScreenState extends State<ResourcesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;

  static const _bg          = Color(0xFF0D0F14);
  static const _surface     = Color(0xFF161922);
  static const _surfaceHigh = Color(0xFF1C2133);
  static const _border      = Color(0xFF252A36);
  static const _accent      = Color(0xFF4F7EFF);
  static const _purple      = Color(0xFF7C3AED);
  static const _green       = Color(0xFF22C55E);
  static const _orange      = Color(0xFFF97316);
  static const _textPrimary = Color(0xFFF0F2FF);
  static const _textMuted   = Color(0xFF6B7280);

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  // ─── DATA ──────────────────────────────────────────────────────────────────

  static const _documents = [
    _Doc('SSC Marksheet (10th)',       'Original + 2 attested copies',  Icons.description_rounded,       _accent,  null),
    _Doc('HSC Marksheet (12th)',       'Original + 2 attested copies',  Icons.description_rounded,       _accent,  null),
    _Doc('CET Score Card',             'MHT-CET 2024 hall ticket + result', Icons.card_membership_rounded, _purple, null),
    _Doc('Domicile Certificate',       'Maharashtra domicile (15 yrs)', Icons.home_rounded,               _green,   null),
    _Doc('Nationality Certificate',    'Indian nationality proof',       Icons.flag_rounded,               _green,   null),
    _Doc('Caste Certificate',          'If applicable (OBC/SC/ST/NT/VJNT)', Icons.badge_rounded,          _orange,  null),
    _Doc('Caste Validity Certificate', 'Required for reserved categories', Icons.verified_rounded,         _orange,  null),
    _Doc('Non-Creamy Layer Certificate','OBC/NT/VJNT (issued after Apr 2023)', Icons.layers_rounded,       _orange,  null),
    _Doc('Gap Certificate',            'If gap year between 12th & CET', Icons.timeline_rounded,          Color(0xFFEC4899), null),
    _Doc('Migration Certificate',      'If from outside Maharashtra',    Icons.transfer_within_a_station_rounded, _accent, null),
    _Doc('Leaving Certificate',        'From last attended school/college', Icons.school_rounded,         _purple,  null),
    _Doc('Aadhar Card',                'Self + parent copies',           Icons.credit_card_rounded,        _green,   null),
    _Doc('Income Certificate',         'Annual family income (for EWS/fees)', Icons.currency_rupee_rounded, _orange, null),
    _Doc('Passport Photos',            '6-8 recent passport size',       Icons.photo_camera_rounded,       _textMuted, null),
  ];

  static const _scholarships = [
    _Scholar(
      'EBC Scholarship',
      'Economically Backward Class',
      'Annual family income < Rs. 8 Lakh',
      'Up to Rs. 50,000/yr',
      _accent,
      'https://mahadbt.maharashtra.gov.in',
    ),
    _Scholar(
      'Govt. Freeship (SC/ST)',
      'Schedule Caste / Schedule Tribe',
      'Valid caste certificate required',
      'Full tuition fee waiver',
      _green,
      'https://mahadbt.maharashtra.gov.in',
    ),
    _Scholar(
      'OBC Scholarship',
      'Other Backward Class',
      'Non-creamy layer, income < 6 Lakh',
      'Rs. 10,000 – 25,000/yr',
      _orange,
      'https://mahadbt.maharashtra.gov.in',
    ),
    _Scholar(
      'TFWS Seat',
      'Tuition Fee Waiver Scheme',
      '5% seats in each institute, merit-based',
      '100% tuition fee waiver',
      _purple,
      null,
    ),
    _Scholar(
      'Minority Scholarship',
      'Muslim / Christian / Sikh / Buddhist',
      'Minority community certificate required',
      'Up to Rs. 25,000/yr',
      Color(0xFFEC4899),
      'https://mahadbt.maharashtra.gov.in',
    ),
    _Scholar(
      'PMSSS',
      'PM Special Scholarship Scheme',
      'J&K / Ladakh domicile students',
      'Rs. 30,000 academic + Rs. 1L tuition',
      _green,
      'https://aicte-india.org',
    ),
    _Scholar(
      'VJNT Scholarship',
      'Vimukta Jati / Nomadic Tribes',
      'VJNT caste certificate + non-creamy layer',
      'Rs. 15,000 – 30,000/yr',
      _orange,
      'https://mahadbt.maharashtra.gov.in',
    ),
  ];

  static const _capSteps = [
    _CAPStep('1', 'Register on CAP Portal',
        'Register at cetcell.mahacet.org with your CET application ID and personal details.',
        _accent),
    _CAPStep('2', 'Document Verification',
        'Visit your nearest ARC (Admission Regulating Committee) centre with all original documents.',
        _purple),
    _CAPStep('3', 'Confirm Eligibility',
        'Check your eligibility status on the portal after document verification is approved.',
        _green),
    _CAPStep('4', 'Fill Option Form',
        'Add your preferred college-branch combinations in order of preference. You can add up to 300 options.',
        _orange),
    _CAPStep('5', 'CAP Round 1 Allotment',
        'Seats are allotted based on merit and preferences. Check allotment and confirm/freeze your seat.',
        _accent),
    _CAPStep('6', 'Report to College / Upgrade',
        'Pay the seat acceptance fee and report to allotted college, OR participate in CAP Round 2 for upgrade.',
        _purple),
    _CAPStep('7', 'CAP Round 2 & 3',
        'If not satisfied, participate in subsequent rounds. Seat is upgraded automatically if better option is available.',
        _green),
    _CAPStep('8', 'Institute Level (AIQ)',
        'After CAP rounds, remaining seats filled through institute-level rounds. Contact colleges directly.',
        _orange),
  ];

  // ─── BUILD ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: _buildAppBar(),
      body: Column(children: [
        _buildTabBar(),
        Expanded(child: TabBarView(
          controller: _tab,
          children: [
            _buildDocuments(),
            _buildScholarships(),
            _buildCAPProcess(),
          ],
        )),
      ]),
    );
  }

  PreferredSizeWidget _buildAppBar() => AppBar(
    backgroundColor: _surface,
    elevation: 0,
    leading: IconButton(
      icon: const Icon(Icons.arrow_back_ios_new_rounded, color: _textPrimary, size: 20),
      onPressed: () => Navigator.of(context).pop(),
    ),
    title: const Text('Resources & Docs',
        style: TextStyle(color: _textPrimary, fontSize: 17, fontWeight: FontWeight.w700)),
    bottom: PreferredSize(
      preferredSize: const Size.fromHeight(1),
      child: Container(height: 1, color: _border),
    ),
  );

  Widget _buildTabBar() => Container(
    color: _surface,
    child: TabBar(
      controller: _tab,
      labelColor: _accent,
      unselectedLabelColor: _textMuted,
      indicatorColor: _accent,
      indicatorSize: TabBarIndicatorSize.label,
      labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      tabs: const [
        Tab(text: 'Documents'),
        Tab(text: 'Scholarships'),
        Tab(text: 'CAP Process'),
      ],
    ),
  );

  // ── TAB 1: Documents ──────────────────────────────────────────────────────
  Widget _buildDocuments() => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      _infoBox(
        Icons.info_outline_rounded, _accent,
        'Bring all originals + 2 sets of self-attested photocopies to ARC verification.',
      ),
      const SizedBox(height: 12),
      ..._documents.map((d) => _DocCard(doc: d)),
    ],
  );

  // ── TAB 2: Scholarships ───────────────────────────────────────────────────
  Widget _buildScholarships() => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      _infoBox(
        Icons.link_rounded, _green,
        'Most Maharashtra scholarships are disbursed via MahaDBT portal. Apply at mahadbt.maharashtra.gov.in',
      ),
      const SizedBox(height: 12),
      ..._scholarships.map((s) => _ScholarCard(scholar: s)),
    ],
  );

  // ── TAB 3: CAP Process ────────────────────────────────────────────────────
  Widget _buildCAPProcess() => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      _infoBox(
        Icons.school_rounded, _purple,
        'CAP = Centralized Admission Process. All Maharashtra engineering admissions go through CAP rounds.',
      ),
      const SizedBox(height: 16),
      ..._capSteps.asMap().entries.map((e) => _CAPStepCard(
        step: e.value, isLast: e.key == _capSteps.length - 1,
      )),
      const SizedBox(height: 8),
      // Useful links
      _linkCard('CAP Portal', 'cetcell.mahacet.org', 'https://cetcell.mahacet.org', _accent),
      _linkCard('MahaDBT Scholarships', 'mahadbt.maharashtra.gov.in', 'https://mahadbt.maharashtra.gov.in', _green),
      _linkCard('DTE Maharashtra', 'dtemaharashtra.gov.in', 'https://dtemaharashtra.gov.in', _purple),
    ],
  );

  Widget _infoBox(IconData icon, Color color, String text) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: color.withOpacity(0.08),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: color.withOpacity(0.25)),
    ),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, color: color, size: 18),
      const SizedBox(width: 10),
      Expanded(child: Text(text, style: TextStyle(color: color, fontSize: 12, height: 1.5))),
    ]),
  );

  Widget _linkCard(String title, String subtitle, String url, Color color) => GestureDetector(
    onTap: () => _launch(url),
    child: Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _border),
      ),
      child: Row(children: [
        Container(
          width: 36, height: 36,
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(Icons.open_in_new_rounded, color: color, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(color: _textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
          Text(subtitle, style: const TextStyle(color: _textMuted, fontSize: 11)),
        ])),
        const Icon(Icons.chevron_right_rounded, color: _textMuted, size: 18),
      ]),
    ),
  );

  void _launch(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

// ─── SUB-WIDGETS ──────────────────────────────────────────────────────────────

class _DocCard extends StatelessWidget {
  final _Doc doc;
  const _DocCard({required this.doc});

  static const _surface = Color(0xFF161922);
  static const _border  = Color(0xFF252A36);
  static const _textPrimary = Color(0xFFF0F2FF);
  static const _textMuted   = Color(0xFF6B7280);
  static const _green   = Color(0xFF22C55E);

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: _surface,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: _border),
    ),
    child: Row(children: [
      Container(
        width: 38, height: 38,
        decoration: BoxDecoration(
          color: doc.color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(doc.icon, color: doc.color, size: 18),
      ),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(doc.name, style: const TextStyle(color: _textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
        const SizedBox(height: 2),
        Text(doc.note, style: const TextStyle(color: _textMuted, fontSize: 11)),
      ])),
      const Icon(Icons.check_circle_outline_rounded, color: _green, size: 18),
    ]),
  );
}

class _ScholarCard extends StatelessWidget {
  final _Scholar scholar;
  const _ScholarCard({required this.scholar});

  static const _surface = Color(0xFF161922);
  static const _border  = Color(0xFF252A36);
  static const _textPrimary = Color(0xFFF0F2FF);
  static const _textMuted   = Color(0xFF6B7280);
  static const _green   = Color(0xFF22C55E);

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: _surface,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: _border),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: scholar.color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: scholar.color.withOpacity(0.3)),
          ),
          child: Text(scholar.amount,
              style: TextStyle(color: scholar.color, fontSize: 11, fontWeight: FontWeight.w700)),
        ),
        const Spacer(),
        if (scholar.url != null)
          GestureDetector(
            onTap: () async {
              final uri = Uri.parse(scholar.url!);
              if (await canLaunchUrl(uri)) launchUrl(uri, mode: LaunchMode.externalApplication);
            },
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: _green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: _green.withOpacity(0.3)),
              ),
              child: const Icon(Icons.open_in_new_rounded, color: _green, size: 14),
            ),
          ),
      ]),
      const SizedBox(height: 10),
      Text(scholar.name, style: const TextStyle(color: _textPrimary, fontSize: 15, fontWeight: FontWeight.w700)),
      const SizedBox(height: 2),
      Text(scholar.category, style: TextStyle(color: scholar.color, fontSize: 12)),
      const SizedBox(height: 6),
      Text(scholar.eligibility, style: const TextStyle(color: _textMuted, fontSize: 12, height: 1.4)),
    ]),
  );
}

class _CAPStepCard extends StatelessWidget {
  final _CAPStep step;
  final bool isLast;
  const _CAPStepCard({required this.step, required this.isLast});

  static const _surface = Color(0xFF161922);
  static const _border  = Color(0xFF252A36);
  static const _textPrimary = Color(0xFFF0F2FF);
  static const _textMuted   = Color(0xFF6B7280);

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      // Stepper line
      Column(children: [
        Container(
          width: 32, height: 32,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [step.color, step.color.withOpacity(0.6)],
              begin: Alignment.topLeft, end: Alignment.bottomRight,
            ),
            shape: BoxShape.circle,
          ),
          child: Center(child: Text(step.number,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13))),
        ),
        if (!isLast) Container(width: 2, height: 48, color: _border),
      ]),
      const SizedBox(width: 12),
      Expanded(child: Container(
        margin: EdgeInsets.only(bottom: isLast ? 16 : 0),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _border),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(step.title, style: const TextStyle(color: _textPrimary, fontSize: 13, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(step.description, style: const TextStyle(color: _textMuted, fontSize: 12, height: 1.5)),
        ]),
      )),
    ],
  );
}

// ─── DATA MODELS ──────────────────────────────────────────────────────────────

class _Doc {
  final String name, note;
  final IconData icon;
  final Color color;
  final String? url;
  const _Doc(this.name, this.note, this.icon, this.color, this.url);
}

class _Scholar {
  final String name, category, eligibility, amount;
  final Color color;
  final String? url;
  const _Scholar(this.name, this.category, this.eligibility, this.amount, this.color, this.url);
}

class _CAPStep {
  final String number, title, description;
  final Color color;
  const _CAPStep(this.number, this.title, this.description, this.color);
}