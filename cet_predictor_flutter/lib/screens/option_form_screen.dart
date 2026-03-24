import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:io';
import '../providers/app_provider.dart';

class OptionFormScreen extends StatelessWidget {
  const OptionFormScreen({super.key});

  // ─── Palette ────────────────────────────────────────────────────────────────
  static const _bg = Color(0xFF0D0F14);
  static const _surface = Color(0xFF161922);
  static const _surfaceHigh = Color(0xFF1C2133);
  static const _border = Color(0xFF252A36);
  static const _accent = Color(0xFF4F7EFF);
  static const _accentSoft = Color(0x1A4F7EFF);
  static const _purple = Color(0xFF7C3AED);
  static const _green = Color(0xFF22C55E);
  static const _orange = Color(0xFFF97316);
  static const _textPrimary = Color(0xFFF0F2FF);
  static const _textMuted = Color(0xFF6B7280);
  static const _danger = Color(0xFFFF6B6B);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: _buildAppBar(context),
      body: Consumer<AppProvider>(
        builder: (context, appProvider, _) {
          final optionForm = appProvider.optionForm;
          if (optionForm.isEmpty) return _buildEmptyState(context);
          return _buildContent(context, appProvider, optionForm);
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: _surface,
      elevation: 0,
      centerTitle: false,
      title: const Text(
        'Option Form',
        style: TextStyle(
          color: _textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: _border),
      ),
      actions: [
        Consumer<AppProvider>(
          builder: (context, appProvider, _) {
            if (appProvider.optionForm.isEmpty) return const SizedBox.shrink();
            return GestureDetector(
              onTap: () {
                appProvider.autoRankOptionForm();
                ScaffoldMessenger.of(context).showSnackBar(
                  _snackBar('Sorted by cutoff (highest first)!',
                      icon: Icons.sort_rounded),
                );
              },
              child: Container(
                margin: const EdgeInsets.only(right: 16),
                padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: _accentSoft,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: _accent.withOpacity(0.3)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.sort_rounded, color: _accent, size: 16),
                    SizedBox(width: 6),
                    Text('Auto Sort',
                        style: TextStyle(
                            color: _accent,
                            fontSize: 12,
                            fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: _accentSoft,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: _accent.withOpacity(0.25)),
            ),
            child: const Icon(Icons.format_list_numbered_rounded,
                color: _accent, size: 36),
          ),
          const SizedBox(height: 20),
          const Text(
            'No colleges added yet',
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: _textPrimary),
          ),
          const SizedBox(height: 8),
          const Text(
            'Add colleges from Predictor or Directory',
            style: TextStyle(fontSize: 13, color: _textMuted),
          ),
          const SizedBox(height: 28),
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding:
              const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                    colors: [_accent, _purple]),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: _accent.withOpacity(0.35),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  )
                ],
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.add_rounded, color: Colors.white, size: 18),
                  SizedBox(width: 8),
                  Text('Add Colleges',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(
      BuildContext context, AppProvider appProvider, List optionForm) {
    return Column(
      children: [
        // ── Stats banner ──
        _buildStatsBanner(optionForm),

        // ── Info tip ──
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: _accentSoft,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _accent.withOpacity(0.2)),
          ),
          child: const Row(children: [
            Icon(Icons.drag_indicator_rounded, color: _accent, size: 16),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Drag to reorder priority  •  Higher cutoffs should be at the top',
                style: TextStyle(color: _accent, fontSize: 12),
              ),
            ),
          ]),
        ),

        // ── Action buttons ──
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: _OutlineBtn(
                  label: 'Clear All',
                  icon: Icons.delete_outline_rounded,
                  color: _danger,
                  onTap: () => _confirmClear(context, appProvider),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _GradientBtn(
                  label: 'Export PDF',
                  icon: Icons.picture_as_pdf_rounded,
                  onTap: () => _exportPdf(context, appProvider),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // ── Reorderable list ──
        Expanded(
          child: ReorderableListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            itemCount: optionForm.length,
            proxyDecorator: (child, index, animation) => Material(
              color: Colors.transparent,
              child: child,
            ),
            onReorder: (oldIndex, newIndex) {
              if (newIndex > oldIndex) newIndex -= 1;
              appProvider.reorderOptionForm(oldIndex, newIndex);
            },
            itemBuilder: (context, index) {
              final college = optionForm[index];
              return _CollegeCard(
                key: ValueKey(college.branchCode ?? index),
                index: index,
                college: college,
                onRemove: () {
                  appProvider.removeFromOptionForm(college.branchCode ?? '');
                  ScaffoldMessenger.of(context).showSnackBar(
                    _snackBar(
                      'Removed ${college.collegeName}',
                      action: SnackBarAction(
                        label: 'Undo',
                        textColor: _accent,
                        onPressed: () => appProvider.addToOptionForm(college),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildStatsBanner(List optionForm) {
    final highest = optionForm.isNotEmpty
        ? optionForm.first.historicalCutoff?.toStringAsFixed(1) ?? '—'
        : '—';
    final avg = optionForm.isNotEmpty
        ? (optionForm
        .map((c) => c.historicalCutoff ?? 0.0)
        .reduce((a, b) => a + b) /
        optionForm.length)
        .toStringAsFixed(1)
        : '—';

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1C2648), Color(0xFF1A1530)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _accent.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: _accent.withOpacity(0.08),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _StatChip(
              label: 'Total',
              value: optionForm.length.toString(),
              icon: Icons.format_list_numbered_rounded,
              color: _accent),
          Container(width: 1, height: 40, color: _border),
          _StatChip(
              label: 'Highest',
              value: '$highest%',
              icon: Icons.trending_up_rounded,
              color: _green),
          Container(width: 1, height: 40, color: _border),
          _StatChip(
              label: 'Average',
              value: '$avg%',
              icon: Icons.analytics_outlined,
              color: _orange),
        ],
      ),
    );
  }

  void _confirmClear(BuildContext context, AppProvider appProvider) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: _surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Clear Option Form',
            style: TextStyle(color: _textPrimary)),
        content: const Text(
          'Remove all colleges from your option form?',
          style: TextStyle(color: _textMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: _textMuted)),
          ),
          TextButton(
            onPressed: () {
              appProvider.clearOptionForm();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                _snackBar('Option form cleared', icon: Icons.delete_rounded),
              );
            },
            child: const Text('Clear', style: TextStyle(color: _danger)),
          ),
        ],
      ),
    );
  }

  Future<void> _exportPdf(
      BuildContext context, AppProvider appProvider) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Center(
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
              color: _surface, borderRadius: BorderRadius.circular(16)),
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: _accent),
              SizedBox(height: 16),
              Text('Generating PDF…',
                  style: TextStyle(color: _textPrimary, fontSize: 14)),
            ],
          ),
        ),
      ),
    );

    try {
      final pdf = pw.Document();
      final optionForm = appProvider.optionForm;

      // ✅ FIX: Use MultiPage so colleges beyond page 1 are not cut off
      pdf.addPage(pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        header: (ctx) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('MHT-CET CAP Option Form',
                style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 4),
            pw.Text(
                'Generated: ${DateTime.now().toString().split('.')[0]}   |   Total: ${optionForm.length} colleges',
                style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600)),
            pw.SizedBox(height: 8),
            pw.Divider(color: PdfColors.grey400),
            pw.SizedBox(height: 6),
          ],
        ),
        footer: (ctx) => pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text('NOTE: Verify all details on official CAP portal before submission',
                style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600)),
            pw.Text('Page ${ctx.pageNumber} of ${ctx.pagesCount}',
                style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600)),
          ],
        ),
        build: (ctx) => [
          pw.TableHelper.fromTextArray(
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.blueGrey100),
            cellStyle: const pw.TextStyle(fontSize: 9),
            cellPadding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 5),
            columnWidths: {
              0: const pw.FixedColumnWidth(24),
              1: const pw.FlexColumnWidth(3),
              2: const pw.FlexColumnWidth(1.5),
              3: const pw.FlexColumnWidth(2),
              4: const pw.FlexColumnWidth(1.5),
              5: const pw.FixedColumnWidth(50),
            },
            headers: ['#', 'College', 'City', 'Branch', 'Category', 'Cutoff %'],
            data: optionForm.asMap().entries.map((e) {
              final c = e.value;
              return [
                '${e.key + 1}',
                c.collegeName ?? '',
                c.city ?? '',
                c.branch ?? '',
                c.quotaCategory ?? '',
                c.historicalCutoff?.toStringAsFixed(1) ?? 'N/A',
              ];
            }).toList(),
          ),
        ],
      ));

      // ✅ FIX: Use getApplicationDocumentsDirectory with fallback
      Directory dir;
      try {
        dir = await getApplicationDocumentsDirectory();
      } catch (_) {
        // Fallback for some Android devices
        dir = Directory('/storage/emulated/0/Download');
        if (!await dir.exists()) {
          dir = await getApplicationDocumentsDirectory();
        }
      }

      final fileName = 'option_form_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final file = File('${dir.path}/$fileName');
      await file.writeAsBytes(await pdf.save());

      if (context.mounted) {
        Navigator.pop(context); // close loader
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            backgroundColor: _surface,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20)),
            title: const Row(children: [
              Icon(Icons.check_circle_rounded, color: _green, size: 20),
              SizedBox(width: 8),
              Text('PDF Ready', style: TextStyle(color: _textPrimary)),
            ]),
            content: Text(
              'Saved as $fileName\n\nWould you like to share it?',
              style: const TextStyle(color: _textMuted, fontSize: 13),
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close',
                      style: TextStyle(color: _textMuted))),
              _GradientBtn(
                label: 'Share',
                icon: Icons.share_rounded,
                onTap: () {
                  Navigator.pop(context);
                  Share.shareXFiles([XFile(file.path)],
                      text: 'My MHT-CET Option Form');
                },
                compact: true,
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          _snackBar('PDF Error: ${e.toString()}',
              icon: Icons.error_outline, error: true),
        );
      }
    }
  }

  static SnackBar _snackBar(String msg,
      {IconData? icon, SnackBarAction? action, bool error = false}) {
    return SnackBar(
      backgroundColor: _surfaceHigh,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      content: Row(
        children: [
          if (icon != null) ...[
            Icon(icon,
                color: error ? _danger : _accent, size: 16),
            const SizedBox(width: 8),
          ],
          Expanded(
              child: Text(msg,
                  style: const TextStyle(color: _textPrimary, fontSize: 13))),
        ],
      ),
      action: action,
    );
  }
}

// ─── Sub-widgets ───────────────────────────────────────────────────────────────

class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatChip(
      {required this.label,
        required this.value,
        required this.icon,
        required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(height: 6),
        Text(value,
            style: TextStyle(
                color: color, fontSize: 17, fontWeight: FontWeight.w800)),
        const SizedBox(height: 2),
        Text(label,
            style: const TextStyle(
                color: OptionFormScreen._textMuted, fontSize: 11)),
      ],
    );
  }
}

class _CollegeCard extends StatelessWidget {
  final int index;
  final dynamic college;
  final VoidCallback onRemove;

  const _CollegeCard(
      {super.key,
        required this.index,
        required this.college,
        required this.onRemove});

  // rank badge colour
  Color _rankColor() {
    if (index == 0) return const Color(0xFFFFD700);
    if (index == 1) return const Color(0xFFB0BEC5);
    if (index == 2) return const Color(0xFFFF8C00);
    return OptionFormScreen._accent;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: OptionFormScreen._surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: OptionFormScreen._border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Rank badge
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: _rankColor().withOpacity(0.12),
                shape: BoxShape.circle,
                border:
                Border.all(color: _rankColor().withOpacity(0.4), width: 1.5),
              ),
              child: Center(
                child: Text(
                  '${index + 1}',
                  style: TextStyle(
                      color: _rankColor(),
                      fontSize: 14,
                      fontWeight: FontWeight.w800),
                ),
              ),
            ),
            const SizedBox(width: 12),

            // Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    college.collegeName ?? '',
                    style: const TextStyle(
                        color: OptionFormScreen._textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w700),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    college.branch ?? '',
                    style: const TextStyle(
                        color: OptionFormScreen._accent,
                        fontSize: 12,
                        fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      if (college.city != null) ...[
                        const Icon(Icons.location_on_rounded,
                            size: 12,
                            color: OptionFormScreen._textMuted),
                        const SizedBox(width: 3),
                        Text(college.city!,
                            style: const TextStyle(
                                color: OptionFormScreen._textMuted,
                                fontSize: 11)),
                        const SizedBox(width: 10),
                      ],
                      if (college.historicalCutoff != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color:
                            OptionFormScreen._green.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                                color: OptionFormScreen._green
                                    .withOpacity(0.3)),
                          ),
                          child: Text(
                            '${college.historicalCutoff!.toStringAsFixed(1)}%',
                            style: const TextStyle(
                                color: OptionFormScreen._green,
                                fontSize: 11,
                                fontWeight: FontWeight.w700),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),

            // Actions
            Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: onRemove,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: OptionFormScreen._danger.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.close_rounded,
                        color: OptionFormScreen._danger, size: 16),
                  ),
                ),
                const SizedBox(height: 12),
                const Icon(Icons.drag_indicator_rounded,
                    color: OptionFormScreen._textMuted, size: 20),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _GradientBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final bool compact;

  const _GradientBtn(
      {required this.label,
        required this.icon,
        required this.onTap,
        this.compact = false});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: compact ? 40 : 48,
        padding: compact
            ? const EdgeInsets.symmetric(horizontal: 18)
            : EdgeInsets.zero,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
              colors: [OptionFormScreen._accent, OptionFormScreen._purple]),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
                color: OptionFormScreen._accent.withOpacity(0.3),
                blurRadius: 14,
                offset: const Offset(0, 5))
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
          children: [
            Icon(icon, color: Colors.white, size: 16),
            const SizedBox(width: 8),
            Text(label,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}

class _OutlineBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const _OutlineBtn(
      {required this.label,
        required this.icon,
        required this.color,
        required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: color.withOpacity(0.07),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.35)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 8),
            Text(label,
                style: TextStyle(
                    color: color, fontSize: 13, fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}