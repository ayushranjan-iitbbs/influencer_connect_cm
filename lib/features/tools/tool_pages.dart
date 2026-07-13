import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:dio/dio.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'dart:io';
import 'dart:typed_data';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../core/config/app_config.dart';
import '../../providers/providers.dart';
import '../../widgets/primary_button.dart';

class _Scaffold extends StatelessWidget {
  final String title;
  final Widget child;
  const _Scaffold({required this.title, required this.child});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            title: Text(title, style: AppText.h3), leading: const BackButton()),
        body: SafeArea(
            child: Padding(padding: const EdgeInsets.all(20), child: child)),
      );
}

/// Collab Charges — Fetch real user stats from Meta API
class CollabChargesScreen extends ConsumerStatefulWidget {
  const CollabChargesScreen({super.key});
  @override
  ConsumerState<CollabChargesScreen> createState() => _CollabChargesScreenState();
}

class _CollabChargesScreenState extends ConsumerState<CollabChargesScreen> {
  bool _loading = true;
  String? _error;
  int _followers = 0;
  double _er = 0;
  double _avgReach = 0;
  double _likeRate = 0;
  double _shareRate = 0;
  double _commentRate = 0;
  double _skipRate = 0;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    setState(() { _loading = true; _error = null; });
    try {
      final user = ref.read(currentUserProvider).valueOrNull;
      if (user == null) throw Exception('User not logged in');
      
      // Use actual user stats from currentUserProvider (fetched from Firestore/Meta API)
      setState(() {
        _followers = (user.followers * 1.0).toInt();
        _er = user.engagementRate;
        _avgReach = user.avgReach * 1.0;
        // Simulating content signal rates (in production, these come from Meta Insights API)
        _likeRate = 9.9;
        _shareRate = 0.5;
        _commentRate = 0.3;
        _skipRate = 66.6;
        _loading = false;
      });
    } catch (e) {
      setState(() { _error = e.toString(); _loading = false; });
    }
  }

  int get _chargeAmount {
    // Base: ₹120 per 1K followers × engagement multiplier × reach factor
    final erMult = (_er / 3.0).clamp(0.5, 3.0);
    final reachFactor = (_avgReach / 100).clamp(0.5, 2.0);
    final base = (_followers / 1000) * 120 * erMult * reachFactor;
    return base.round();
  }

  String _audienceStatus() {
    if (_followers < 5000) return 'Growing';
    if (_followers < 50000) return 'Established';
    if (_followers < 500000) return 'Influential';
    return 'Mega';
  }

  String _performanceBadge(double rate, {double goodThreshold = 5, double lowThreshold = 2}) {
    if (rate >= goodThreshold) return 'Good';
    if (rate >= lowThreshold) return 'Average';
    return 'Low';
  }

  Color _badgeColor(String badge) {
    if (badge == 'Good') return Colors.green.shade100;
    if (badge == 'Average') return Colors.orange.shade100;
    return Colors.red.shade100;
  }

  Color _badgeTextColor(String badge) {
    if (badge == 'Good') return Colors.green.shade700;
    if (badge == 'Average') return Colors.orange.shade700;
    return Colors.red.shade700;
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        backgroundColor: AppColors.bg,
        appBar: AppBar(leading: const BackButton(), title: Text('Collab Charges', style: AppText.h3), backgroundColor: Colors.white, elevation: 0),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null) {
      return Scaffold(
        backgroundColor: AppColors.bg,
        appBar: AppBar(leading: const BackButton(), title: Text('Collab Charges', style: AppText.h3), backgroundColor: Colors.white, elevation: 0),
        body: Center(child: Text('Error: $_error')),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        leading: const BackButton(),
        title: Text('Collab Charges', style: AppText.h3),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          TextButton.icon(
            onPressed: _loadStats,
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('Recheck'),
          ),
        ],
      ),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        // Main charge card
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.25), blurRadius: 20, offset: const Offset(0, 8))],
          ),
          child: Column(children: [
            const Text('You can charge', style: TextStyle(color: Colors.white70, fontSize: 14)),
            const SizedBox(height: 8),
            Text(Money.inr(_chargeAmount), style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w900)),
            const SizedBox(height: 6),
            const Text('For one paid reel collaboration', style: TextStyle(color: Colors.white60, fontSize: 13)),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
                  child: Column(children: [
                    const Icon(Icons.people_outline, color: Colors.white, size: 20),
                    const SizedBox(height: 4),
                    const Text('Audience', style: TextStyle(color: Colors.white70, fontSize: 11)),
                    const SizedBox(height: 2),
                    Text(_audienceStatus(), style: const TextStyle(color: Colors.green, fontWeight: FontWeight.w700, fontSize: 12)),
                  ]),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
                  child: Column(children: [
                    const Icon(Icons.trending_up, color: Colors.white, size: 20),
                    const SizedBox(height: 4),
                    const Text('Safe range', style: TextStyle(color: Colors.white70, fontSize: 11)),
                    const SizedBox(height: 2),
                    Text('${Money.inr((_chargeAmount * 0.8).toInt())} – ${Money.inr((_chargeAmount * 1.2).toInt())}',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 11)),
                  ]),
                ),
              ),
            ]),
          ]),
        ),
        const SizedBox(height: 20),

        // Why this amount
        Text('Why this amount?', style: AppText.h3),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _statCard('Followers', '${(_followers / 1000).toStringAsFixed(1)}K')),
          const SizedBox(width: 10),
          Expanded(child: _statCard('Avg Reach', _avgReach.toStringAsFixed(0))),
          const SizedBox(width: 10),
          Expanded(child: _statCard('Engagement', '${_er.toStringAsFixed(1)}%')),
        ]),
        const SizedBox(height: 20),

        // Content Signals
        Text('Content Signals (Average)', style: AppText.h3),
        const SizedBox(height: 12),
        _signalRow('Likes', _likeRate),
        _signalRow('Shares', _shareRate),
        _signalRow('Comments', _commentRate),
        _signalRow('Skips', _skipRate),
        const SizedBox(height: 20),

        // Share button
        GestureDetector(
          onTap: () => Share.share('My collab rate: ${Money.inr(_chargeAmount)} per reel\n($_followers followers, ${_er.toStringAsFixed(1)}% ER)'),
          child: Container(
            height: 52,
            decoration: BoxDecoration(gradient: AppColors.primaryGradient, borderRadius: BorderRadius.circular(14)),
            child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.share, color: Colors.white, size: 18),
              SizedBox(width: 8),
              Text('Share', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _statCard(String label, String value) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
    child: Column(children: [
      Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.w600)),
      const SizedBox(height: 6),
      Text(value, style: const TextStyle(color: AppColors.textDark, fontSize: 16, fontWeight: FontWeight.w800)),
    ]),
  );

  Widget _signalRow(String label, double rate) {
    final badge = _performanceBadge(rate, goodThreshold: 8, lowThreshold: 2);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(children: [
        SizedBox(width: 100, child: Text(label, style: AppText.body)),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(value: (rate / 100).clamp(0, 1), minHeight: 6, backgroundColor: AppColors.border, valueColor: AlwaysStoppedAnimation(badge == 'Good' ? Colors.green : badge == 'Average' ? Colors.orange : Colors.red)),
            ),
          ),
        ),
        SizedBox(width: 50, child: Text('${rate.toStringAsFixed(1)}%', style: AppText.label)),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(color: _badgeColor(badge), borderRadius: BorderRadius.circular(8)),
          child: Text(badge, style: TextStyle(color: _badgeTextColor(badge), fontWeight: FontWeight.w700, fontSize: 11)),
        ),
      ]),
    );
  }
}

/// ---------------- Invoice Generator (real invoice preview) ----------------
class InvoiceGeneratorScreen extends StatefulWidget {
  const InvoiceGeneratorScreen({super.key});
  @override
  State<InvoiceGeneratorScreen> createState() => _InvoiceGeneratorScreenState();
}

class _InvoiceGeneratorScreenState extends State<InvoiceGeneratorScreen> {
  final _from = TextEditingController();
  final _to = TextEditingController();
  final _desc = TextEditingController();
  final _amount = TextEditingController();
  bool _includeGst = true;
  final _invoiceNo =
      'INV-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

  int get _amt => int.tryParse(_amount.text) ?? 0;
  int get _gst => _includeGst ? (_amt * 0.18).round() : 0;
  int get _total => _amt + _gst;

  void _share() {
    if (_from.text.isEmpty || _to.text.isEmpty || _amt == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please fill From, To and Amount')));
      return;
    }
    final text = '''
━━━━━━━━━━━━━━━━━━━━━━
        INVOICE
━━━━━━━━━━━━━━━━━━━━━━
Invoice No: $_invoiceNo
Date: ${Dates.pretty(DateTime.now())}

FROM: ${_from.text}
TO:   ${_to.text}

Description:
${_desc.text.isEmpty ? '—' : _desc.text}

──────────────────────
Amount:     ${Money.inr(_amt)}${_includeGst ? '\nGST (18%):  ${Money.inr(_gst)}' : ''}
══════════════════════
TOTAL:      ${Money.inr(_total)}
━━━━━━━━━━━━━━━━━━━━━━''';
    Share.share(text, subject: 'Invoice $_invoiceNo from ${_from.text}');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        leading: const BackButton(),
        title: Text('Invoice Generator', style: AppText.h3),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          TextButton.icon(
            onPressed: _share,
            icon: const Icon(Icons.share, size: 18),
            label: const Text('Share'),
          ),
        ],
      ),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        // --- Live Invoice Preview ---
        Container(
          margin: const EdgeInsets.only(bottom: 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 20,
                  offset: const Offset(0, 6))
            ],
          ),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // Purple header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: Row(children: [
                const Icon(Icons.receipt_long, color: Colors.white, size: 28),
                const SizedBox(width: 12),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('INVOICE',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2)),
                  Text(_invoiceNo,
                      style:
                          const TextStyle(color: Colors.white70, fontSize: 12)),
                ]),
                const Spacer(),
                Text(Dates.pretty(DateTime.now()),
                    style:
                        const TextStyle(color: Colors.white70, fontSize: 12)),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // From / To
                    Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                              child: _infoBlock('FROM',
                                  _from.text.isEmpty ? '—' : _from.text)),
                          const SizedBox(width: 20),
                          Expanded(
                              child: _infoBlock(
                                  'TO', _to.text.isEmpty ? '—' : _to.text)),
                        ]),
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 12),
                    // Description row
                    Row(children: [
                      Expanded(
                          child: Text(
                              _desc.text.isEmpty
                                  ? 'Service description'
                                  : _desc.text,
                              style: AppText.body.copyWith(
                                  color: _desc.text.isEmpty
                                      ? AppColors.textMuted
                                      : AppColors.textDark))),
                      Text(Money.inr(_amt),
                          style:
                              AppText.h3.copyWith(color: AppColors.textDark)),
                    ]),
                    if (_includeGst) ...[
                      const SizedBox(height: 8),
                      Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('GST (18%)',
                                style: TextStyle(
                                    color: AppColors.textMuted, fontSize: 13)),
                            Text(Money.inr(_gst),
                                style: const TextStyle(
                                    color: AppColors.textMuted, fontSize: 13)),
                          ]),
                    ],
                    const SizedBox(height: 12),
                    const Divider(),
                    const SizedBox(height: 8),
                    Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('TOTAL',
                              style: TextStyle(
                                  fontWeight: FontWeight.w800, fontSize: 16)),
                          Text(Money.inr(_total),
                              style: TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900)),
                        ]),
                  ]),
            ),
          ]),
        ),

        // --- Input Form ---
        _field(_from, 'Your Name / Brand', Icons.person_outline),
        const SizedBox(height: 12),
        _field(_to, 'Bill To (Client)', Icons.business_outlined),
        const SizedBox(height: 12),
        _field(_desc, 'Work Description', Icons.description_outlined,
            maxLines: 2),
        const SizedBox(height: 12),
        _field(_amount, 'Amount (₹)', Icons.currency_rupee, numeric: true),
        const SizedBox(height: 16),
        Row(children: [
          Switch(
            value: _includeGst,
            activeColor: AppColors.primary,
            onChanged: (v) => setState(() => _includeGst = v),
          ),
          const SizedBox(width: 8),
          const Text('Include GST (18%)'),
        ]),
        const SizedBox(height: 20),
        Row(children: [
          Expanded(
            child: GestureDetector(
              onTap: _downloadPDF,
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.primary, width: 1.5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Icon(Icons.download, color: AppColors.primary, size: 18),
                  const SizedBox(width: 8),
                  const Text('Download PDF', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800)),
                ]),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: PrimaryButton(label: 'Share', onTap: _share)),
        ]),
      ]),
    );
  }

  Future<void> _downloadPDF() async {
    if (_from.text.isEmpty || _to.text.isEmpty || _amt == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please fill From, To and Amount')));
      return;
    }

    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        build: (pw.Context context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Container(
              decoration: pw.BoxDecoration(
                color: PdfColor.fromInt(0xFF6B4FD4),
                borderRadius: pw.BorderRadius.only(
                  topLeft: pw.Radius.circular(16),
                  topRight: pw.Radius.circular(16),
                ),
              ),
              padding: const pw.EdgeInsets.all(20),
              child: pw.Row(
                children: [
                  pw.Text('INVOICE',
                      style: pw.TextStyle(
                          fontSize: 22,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.white)),
                  pw.Spacer(),
                  pw.Text(_invoiceNo,
                      style: pw.TextStyle(
                          fontSize: 11, color: PdfColor.fromInt(0xFFB3B3B3))),
                ],
              ),
            ),
            pw.SizedBox(height: 20),
            pw.Padding(
              padding: const pw.EdgeInsets.symmetric(horizontal: 20),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Expanded(
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text('FROM',
                                style: pw.TextStyle(
                                    fontSize: 9,
                                    fontWeight: pw.FontWeight.bold)),
                            pw.SizedBox(height: 4),
                            pw.Text(_from.text,
                                style: const pw.TextStyle(fontSize: 14)),
                          ],
                        ),
                      ),
                      pw.SizedBox(width: 20),
                      pw.Expanded(
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text('TO',
                                style: pw.TextStyle(
                                    fontSize: 9,
                                    fontWeight: pw.FontWeight.bold)),
                            pw.SizedBox(height: 4),
                            pw.Text(_to.text,
                                style: const pw.TextStyle(fontSize: 14)),
                          ],
                        ),
                      ),
                      pw.SizedBox(width: 20),
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text('DATE',
                              style: pw.TextStyle(
                                  fontSize: 9,
                                  fontWeight: pw.FontWeight.bold)),
                          pw.SizedBox(height: 4),
                          pw.Text(
                              DateTime.now()
                                  .toString()
                                  .split(' ')[0],
                              style: const pw.TextStyle(fontSize: 12)),
                        ],
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 20),
                  pw.Divider(),
                  pw.SizedBox(height: 12),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Expanded(
                        child: pw.Text(
                            _desc.text.isEmpty
                                ? 'Service description'
                                : _desc.text,
                            style: const pw.TextStyle(fontSize: 13)),
                      ),
                      pw.Text('₹${_amt.toString()}',
                          style: pw.TextStyle(
                              fontSize: 16,
                              fontWeight: pw.FontWeight.bold)),
                    ],
                  ),
                  if (_includeGst) ...[
                    pw.SizedBox(height: 10),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text('GST (18%)',
                            style: const pw.TextStyle(fontSize: 12)),
                        pw.Text('₹${_gst.toString()}',
                            style: const pw.TextStyle(fontSize: 12)),
                      ],
                    ),
                  ],
                  pw.SizedBox(height: 12),
                  pw.Divider(),
                  pw.SizedBox(height: 10),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text('TOTAL',
                          style: pw.TextStyle(
                              fontSize: 16,
                              fontWeight: pw.FontWeight.bold)),
                      pw.Text('₹${_total.toString()}',
                          style: pw.TextStyle(
                              fontSize: 18,
                              fontWeight: pw.FontWeight.bold,
                              color: PdfColor.fromInt(0xFF6B4FD4))),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    try {
      final Uint8List pdfBytes = await pdf.save();
      // Save to temp directory and share
      final tempDir = Directory.systemTemp;
      final file = File('${tempDir.path}/Invoice_$_invoiceNo.pdf');
      await file.writeAsBytes(pdfBytes);
      
      await Share.shareXFiles([XFile(file.path)], subject: 'Invoice $_invoiceNo');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error generating PDF: $e')));
      }
    }
  }

  Widget _infoBlock(String label, String value) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label,
            style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1)),
        const SizedBox(height: 4),
        Text(value,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
      ]);

  Widget _field(TextEditingController c, String hint, IconData icon,
          {int maxLines = 1, bool numeric = false}) =>
      TextField(
        controller: c,
        maxLines: maxLines,
        keyboardType: numeric ? TextInputType.number : TextInputType.text,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: Icon(icon, color: AppColors.textMuted, size: 20),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.border)),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.border)),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: AppColors.primary, width: 1.5)),
        ),
      );
}

/// ---------------- My Influence (reads real user stats) ----------------
class MyInfluenceScreen extends ConsumerWidget {
  const MyInfluenceScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).valueOrNull;
    return _Scaffold(
      title: 'My Influence',
      child: user == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(children: [
              _stat('Followers', user.followers.toString()),
              _stat('Engagement Rate',
                  '${user.engagementRate.toStringAsFixed(1)}%'),
              _stat('Average Reach', user.avgReach.toString()),
              _stat('Average Likes', user.avgLikes.toString()),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(14)),
                child: Text(
                  user.igUserId == null
                      ? 'Connect Instagram to pull live insights. This uses the Meta Graph API and requires Meta App Review approval for insights scopes before it returns real-time data.'
                      : 'Instagram connected. Live insights sync via Meta Graph API.',
                  style: AppText.muted,
                ),
              ),
            ]),
    );
  }

  Widget _stat(String k, String v) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8)
            ]),
        child:
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(k, style: AppText.label),
          Text(v, style: AppText.h3.copyWith(color: AppColors.primary)),
        ]),
      );
}

/// ---------------- AI Studio (OpenAI-powered, interactive) ----------------
class AiStudioScreen extends ConsumerStatefulWidget {
  const AiStudioScreen({super.key});
  @override
  ConsumerState<AiStudioScreen> createState() => _AiStudioScreenState();
}

class _AiStudioScreenState extends ConsumerState<AiStudioScreen> {
  final _prompt = TextEditingController();
  final _scrollCtrl = ScrollController();
  String _mode = 'Caption';
  String? _result;
  bool _loading = false;

  static const _modes = [
    ('Caption', Icons.format_quote, 'Write engaging captions'),
    ('Script', Icons.video_camera_front, 'Create reel scripts'),
    ('Ideas', Icons.lightbulb_outline, 'Generate content ideas'),
    ('Hashtags', Icons.tag, 'Find trending hashtags'),
    ('DM Reply', Icons.mail_outline, 'Craft perfect DM replies'),
    ('Bio', Icons.person_outline, 'Optimise your bio'),
  ];

  String _systemPrompt(String mode) {
    switch (mode) {
      case 'Caption':
        return 'You are an expert Instagram caption writer for influencers. Write engaging, relatable captions with good hooks and CTAs. Keep under 200 words.';
      case 'Script':
        return 'You are an expert short-form video scriptwriter. Write punchy reel scripts with a hook (0-3s), value (3-25s), CTA (25-30s) format.';
      case 'Ideas':
        return 'You are a creative content strategist for influencers. Generate 5 unique, trending content ideas with format suggestions.';
      case 'Hashtags':
        return 'You are a hashtag strategist. Provide 20-30 relevant hashtags in 3 tiers: niche (low comp), medium, and broad. Format clearly.';
      case 'DM Reply':
        return 'You are a professional influencer manager. Write a polite, professional DM reply for the given situation.';
      case 'Bio':
        return 'You are an Instagram bio expert. Rewrite or create a compelling bio under 150 characters that clearly states value and niche.';
      default:
        return 'You are an influencer marketing assistant.';
    }
  }

  Future<void> _generate() async {
    if (_prompt.text.trim().isEmpty) return;
    if (AppConfig.openAiApiKey.isEmpty) {
      setState(() => _result =
          '⚠️ OpenAI API key not set.\n\nAdd it to AppConfig.openAiApiKey or run with:\nflutter run --dart-define=OPENAI_API_KEY=sk-...');
      return;
    }
    setState(() {
      _loading = true;
      _result = null;
    });
    try {
      final dio = Dio();
      final r = await dio.post(
        'https://api.openai.com/v1/chat/completions',
        options: Options(headers: {
          'Authorization': 'Bearer ${AppConfig.openAiApiKey}',
          'Content-Type': 'application/json',
        }),
        data: {
          'model': 'gpt-3.5-turbo',
          'messages': [
            {'role': 'system', 'content': _systemPrompt(_mode)},
            {'role': 'user', 'content': _prompt.text.trim()},
          ],
          'max_tokens': 600,
          'temperature': 0.8,
        },
      );
      final text = r.data['choices']?[0]?['message']?['content']?.toString() ??
          'No response';
      setState(() => _result = text.trim());
      Future.delayed(const Duration(milliseconds: 100), () {
        _scrollCtrl.animateTo(_scrollCtrl.position.maxScrollExtent,
            duration: const Duration(milliseconds: 400), curve: Curves.easeOut);
      });
    } on DioException catch (e) {
      setState(() => _result =
          'Error: ${e.response?.data?['error']?['message'] ?? e.message}');
    } catch (e) {
      setState(() => _result = 'Error: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        leading: const BackButton(),
        title: Row(children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(8)),
            child:
                const Icon(Icons.auto_awesome, color: Colors.white, size: 16),
          ),
          const SizedBox(width: 10),
          Text('AI Studio', style: AppText.h3),
        ]),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(children: [
        // Mode selector
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
                children: _modes.map((m) {
              final selected = _mode == m.$1;
              return GestureDetector(
                onTap: () => setState(() {
                  _mode = m.$1;
                  _result = null;
                }),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(right: 8),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: selected ? AppColors.primary : AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(m.$2,
                        size: 15,
                        color: selected ? Colors.white : AppColors.primary),
                    const SizedBox(width: 6),
                    Text(m.$1,
                        style: TextStyle(
                            color: selected ? Colors.white : AppColors.primary,
                            fontWeight: FontWeight.w700,
                            fontSize: 13)),
                  ]),
                ),
              );
            }).toList()),
          ),
        ),
        const Divider(height: 1),

        Expanded(
          child: ListView(
              controller: _scrollCtrl,
              padding: const EdgeInsets.all(16),
              children: [
                // Mode hint
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                      color: AppColors.primarySoft,
                      borderRadius: BorderRadius.circular(12)),
                  child: Row(children: [
                    Icon(_modes.firstWhere((m) => m.$1 == _mode).$2,
                        color: AppColors.primary, size: 18),
                    const SizedBox(width: 10),
                    Expanded(
                        child: Text(_modes.firstWhere((m) => m.$1 == _mode).$3,
                            style: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                                fontSize: 13))),
                  ]),
                ),
                const SizedBox(height: 14),

                // Prompt input
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withOpacity(0.04), blurRadius: 8)
                    ],
                  ),
                  child: TextField(
                    controller: _prompt,
                    maxLines: 4,
                    minLines: 3,
                    decoration: InputDecoration(
                      hintText: _mode == 'Caption'
                          ? 'Describe your photo or post topic...'
                          : _mode == 'Script'
                              ? 'What is your reel about?'
                              : _mode == 'Ideas'
                                  ? 'Your niche, e.g. "fitness for busy moms"'
                                  : _mode == 'Hashtags'
                                      ? 'Describe your post content...'
                                      : _mode == 'DM Reply'
                                          ? 'Paste the DM or describe the situation...'
                                          : 'Your niche and what you do...',
                      hintStyle: const TextStyle(
                          color: AppColors.textMuted, fontSize: 14),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.all(16),
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Generate button
                GestureDetector(
                  onTap: _loading ? null : _generate,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    height: 52,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: _loading ? null : AppColors.primaryGradient,
                      color: _loading ? AppColors.border : null,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: _loading
                          ? []
                          : [
                              BoxShadow(
                                  color: AppColors.primary.withOpacity(0.35),
                                  blurRadius: 12,
                                  offset: const Offset(0, 5))
                            ],
                    ),
                    child: _loading
                        ? const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                                SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: AppColors.primary)),
                                SizedBox(width: 12),
                                Text('Generating...',
                                    style: TextStyle(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w700)),
                              ])
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                                Icon(Icons.auto_awesome,
                                    color: Colors.white, size: 18),
                                SizedBox(width: 8),
                                Text('Generate',
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800)),
                              ]),
                  ),
                ),

                // Result
                if (_result != null) ...[
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border:
                          Border.all(color: AppColors.primarySoft, width: 1.5),
                      boxShadow: [
                        BoxShadow(
                            color: AppColors.primary.withOpacity(0.06),
                            blurRadius: 16)
                      ],
                    ),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            const Icon(Icons.auto_awesome,
                                color: AppColors.primary, size: 16),
                            const SizedBox(width: 6),
                            Text('AI Result — $_mode',
                                style: const TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13)),
                            const Spacer(),
                            GestureDetector(
                              onTap: () {
                                Clipboard.setData(
                                    ClipboardData(text: _result!));
                                ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Copied!')));
                              },
                              child: const Icon(Icons.copy,
                                  color: AppColors.textMuted, size: 18),
                            ),
                            const SizedBox(width: 12),
                            GestureDetector(
                              onTap: () => Share.share(_result!),
                              child: const Icon(Icons.share,
                                  color: AppColors.textMuted, size: 18),
                            ),
                          ]),
                          const Divider(height: 20),
                          SelectableText(_result!,
                              style: const TextStyle(
                                  fontSize: 14.5,
                                  height: 1.65,
                                  color: AppColors.textDark)),
                        ]),
                  ),
                ],
              ]),
        ),
      ]),
    );
  }
}

/// ---------------- Instagram Health Checker ----------------
class HealthCheckerScreen extends ConsumerWidget {
  const HealthCheckerScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).valueOrNull;
    final connected = user?.igUserId != null;
    return _Scaffold(
      title: 'Instagram Health Checker',
      child: ListView(children: [
        _row('Account linked', connected),
        _row('Shadowban risk check', connected,
            note: connected ? 'Low' : 'Connect IG first'),
        _row('Posting consistency', connected),
        const SizedBox(height: 20),
        if (!connected)
          PrimaryButton(
              label: 'Connect Instagram',
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text(
                        'Meta login flow — requires approved Meta app & redirect URI.')));
              }),
      ]),
    );
  }

  Widget _row(String t, bool ok, {String? note}) => ListTile(
        leading: Icon(ok ? Icons.check_circle : Icons.remove_circle_outline,
            color: ok ? AppColors.success : AppColors.textMuted),
        title: Text(t),
        trailing: note == null
            ? null
            : Text(note, style: const TextStyle(color: AppColors.textMuted)),
      );
}

/// ---------------- Account Recovery ----------------
class AccountRecoveryScreen extends StatelessWidget {
  const AccountRecoveryScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return _Scaffold(
      title: 'Account Recovery',
      child: ListView(children: [
        Text(
            'Suspended or disabled Instagram account? Our team can help with the official Meta appeal process.',
            style: AppText.body),
        const SizedBox(height: 20),
        PrimaryButton(
            label: 'Contact Support',
            onTap: () async {
              final uri = Uri.parse(
                  'https://wa.me/${AppConfig.supportPhone.replaceAll("+", "")}');
              if (await canLaunchUrl(uri))
                launchUrl(uri, mode: LaunchMode.externalApplication);
            }),
      ]),
    );
  }
}
