import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme.dart';
import '../services/api_service.dart';
import '../widgets/app_error_view.dart';

/// Shared 12-clause Mutual NDA matching public_html/nda.php verbatim.
List<Map<String, String>> buildMutualNdaClauses({
  required String propertyName,
  String unitLabel = '',
  String postLeaseTerm = 'three (3) years',
}) {
  final effectiveTerm =
      postLeaseTerm.trim().isNotEmpty ? postLeaseTerm.trim() : 'three (3) years';
  final unitSuffix = unitLabel.trim().isNotEmpty ? ', Unit ${unitLabel.trim()}' : '';
  return [
    {
      'title': '1. PURPOSE',
      'body':
          'The Parties may exchange confidential information in connection with the evaluation, negotiation, execution, administration, and performance of the commercial lease covering $propertyName$unitSuffix (the "Permitted Purpose"). The Parties agree to protect such information under this Agreement.',
    },
    {
      'title': '2. CONFIDENTIAL INFORMATION',
      'body':
          '"Confidential Information" means non-public business, financial, operational, technical, security, access-control, tenant, customer, supplier, pricing, lease, and personal information disclosed in any form and identified as confidential or which reasonably should be understood to be confidential in the circumstances. It includes copies, notes, summaries, credentials, access details, and information derived from such material.',
    },
    {
      'title': '3. OBLIGATIONS OF THE RECEIVING PARTY',
      'body':
          'The Receiving Party shall: (a) use Confidential Information only for the Permitted Purpose; (b) protect it using at least reasonable care; (c) disclose it only to its employees, professional advisers, contractors, or representatives who need to know it for the Permitted Purpose and are bound by confidentiality obligations; (d) remain responsible for their compliance; and (e) not copy, publish, sell, misuse, or otherwise disclose it except as permitted by this Agreement.',
    },
    {
      'title': '4. EXCLUSIONS',
      'body':
          'Confidential Information does not include information the Receiving Party can demonstrate: (a) is or becomes public through no breach of this Agreement; (b) was lawfully known without a confidentiality duty before disclosure; (c) is received lawfully from a third party without a confidentiality restriction; or (d) is independently developed without use of the Confidential Information.',
    },
    {
      'title': '5. LEGALLY REQUIRED DISCLOSURE',
      'body':
          'If disclosure is required by law, regulation, court order, or competent government authority, the Receiving Party may disclose only the portion legally required and, where legally permitted, shall give the Disclosing Party reasonable prior notice and cooperate with efforts to seek confidential treatment.',
    },
    {
      'title': '6. RETURN OR DESTRUCTION',
      'body':
          'Upon written request or when the Permitted Purpose ends, the Receiving Party shall return or securely destroy Confidential Information within a reasonable period, except for copies required to be retained by law or maintained in routine backups, which remain subject to this Agreement.',
    },
    {
      'title': '7. PERSONAL INFORMATION',
      'body':
          'Where Confidential Information includes personal information, each Party shall handle it in accordance with applicable Philippine data-protection laws, including Republic Act No. 10173 (Data Privacy Act of 2012), its implementing rules, and applicable National Privacy Commission issuances. This Agreement does not replace any separate privacy notice, consent, or data-processing agreement that may be required.',
    },
    {
      'title': '8. TERM',
      'body':
          'This Agreement takes effect on the date signed by both Parties. The confidentiality obligations continue during the lease relationship and for $effectiveTerm after its termination or expiration. Information qualifying as a trade secret shall remain protected for as long as it retains that status under applicable law.',
    },
    {
      'title': '9. NO TRANSFER OF RIGHTS',
      'body':
          'All Confidential Information remains the property of the Disclosing Party. No license or other intellectual-property right is granted except the limited right to use the information for the Permitted Purpose.',
    },
    {
      'title': '10. REMEDIES AND LIABILITY',
      'body':
          'The Parties acknowledge that unauthorized disclosure may cause harm. The affected Party may pursue remedies available under applicable law, subject to proof and the requirements imposed by law. Nothing in this Agreement excludes liability that cannot lawfully be excluded.',
    },
    {
      'title': '11. GOVERNING LAW AND DISPUTES',
      'body':
          'This Agreement shall be governed by the laws of the Republic of the Philippines. The Parties shall first attempt in good faith to resolve disputes through discussion. If unresolved, disputes shall be brought before the courts of competent jurisdiction, subject to applicable venue rules and mandatory law.',
    },
    {
      'title': '12. GENERAL PROVISIONS',
      'body':
          'This Agreement is the entire agreement between the Parties concerning confidentiality for the Permitted Purpose and may be amended only in a written instrument signed by both Parties. If any provision is held invalid, the remaining provisions shall continue in effect. This Agreement is separate from, and does not by itself amend, replace, or become a clause of, the Lease Agreement identified above.',
    },
  ];
}

class NdaScreen extends StatefulWidget {
  final Map<String, dynamic>? lease;
  const NdaScreen({super.key, this.lease});

  @override
  State<NdaScreen> createState() => _NdaScreenState();
}

class _NdaScreenState extends State<NdaScreen> {
  bool _loading = true;
  Object? _error;
  Map<String, dynamic>? _contract;

  int? get _tenantId {
    final l = widget.lease;
    if (l == null || l['is_approved_application'] == true) return null;
    final raw = l['tenant_id'] ?? l['id'];
    if (raw is int && raw > 0) return raw;
    final parsed = int.tryParse(raw?.toString() ?? '');
    return (parsed != null && parsed > 0) ? parsed : null;
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await ApiService.fetchContractView(tenantId: _tenantId);
      if (!mounted) return;
      setState(() {
        _contract = data['contract'] is Map
            ? Map<String, dynamic>.from(data['contract'] as Map)
            : null;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  String _formatDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '—';
    final dt = DateTime.tryParse(raw.trim());
    if (dt == null) return raw;
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scaffoldBg = isDark ? const Color(0xFF000000) : AppColors.bg;
    final cardColor = isDark ? const Color(0xFF121212) : AppColors.surface;
    final borderColor = isDark ? const Color(0xFF262626) : AppColors.border;

    final c = _contract ?? {};
    final nda = c['nda'] is Map
        ? Map<String, dynamic>.from(c['nda'] as Map)
        : <String, dynamic>{};

    final tenantId = (c['tenant_id'] ?? _tenantId ?? 0).toString();
    final leaseRef = tenantId != '0'
        ? 'LC-${tenantId.padLeft(4, '0')}'
        : 'Commercial Lease';
    final lessorName =
        (c['lessor_name'] ?? widget.lease?['lessor_name'] ?? 'Lessor').toString();
    final tenantName =
        (c['tenant_name'] ?? widget.lease?['tenant_name'] ?? 'Lessee').toString();
    final businessName =
        (widget.lease?['business_name'] ?? c['business_name'] ?? '').toString().trim();
    final propertyName =
        (c['property_name'] ?? widget.lease?['property_name'] ?? 'Commercial Property').toString();
    final unitLabel =
        (widget.lease?['unit_label'] ?? c['unit_label'] ?? '').toString().trim();
    final lessorAddress =
        (nda['lessor_address'] ?? c['property_address'] ?? 'Bacolod City, Negros Occidental').toString().trim();
    final lesseeAddress =
        (nda['lessee_address'] ?? '').toString().trim();
    final placeOfSigning =
        (nda['place_of_signing'] ?? 'Bacolod City, Negros Occidental').toString().trim();
    final postLeaseTerm =
        (nda['post_lease_term'] ?? 'three (3) years').toString().trim();

    final lesseeAgreed = nda['agreed'] == true;
    final lesseeAgreedAt = nda['agreed_at']?.toString();
    final lessorAgreed = nda['lessor_agreed'] == true;
    final lessorAgreedAt = nda['lessor_agreed_at']?.toString();
    final signedNdaUrl =
        (c['signed_nda_url'] ?? nda['signed_nda_url'] ?? '').toString().trim();
    final hasSignedCopy =
        c['has_signed_nda'] == true || signedNdaUrl.isNotEmpty;

    final effectiveDate = _formatDate(
      lessorAgreedAt ?? lesseeAgreedAt ?? c['since']?.toString(),
    );

    final clauses = buildMutualNdaClauses(
      propertyName: propertyName,
      unitLabel: unitLabel,
      postLeaseTerm: postLeaseTerm,
    );

    // Formal paper styling matching LeaseContractScreen & public_html/nda.php
    final paperBg = isDark ? const Color(0xFF141821) : Colors.white;
    final paperText = isDark ? const Color(0xFFE2E8F0) : const Color(0xFF171717);
    final paperMuted = isDark ? const Color(0xFF94A3B8) : const Color(0xFF555555);
    final paperLine = isDark ? const Color(0xFF334155) : const Color(0xFF222222);

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        backgroundColor: cardColor,
        elevation: 0,
        leading: AppBackButton(isDark: isDark),
        title: Text(
          'Non-Disclosure Agreement',
          style: TextStyle(
            color: isDark ? Colors.white : AppColors.ink900,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.electricBlue))
          : _error != null
              ? AppErrorView(error: _error, onRetry: _load)
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    padding: const EdgeInsets.all(18),
                    children: [
                      // Digital NDA Copy vs. Signed NDA Copy on File Status Card
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: hasSignedCopy
                                ? AppColors.success.withValues(alpha: 0.45)
                                : AppColors.warning.withValues(alpha: 0.45),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  hasSignedCopy
                                      ? Icons.verified_rounded
                                      : Icons.verified_user_outlined,
                                  size: 18,
                                  color: hasSignedCopy
                                      ? AppColors.success
                                      : AppColors.warning,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    hasSignedCopy
                                        ? 'Signed NDA Copy on File'
                                        : 'Digital NDA Copy',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      color: isDark ? Colors.white : AppColors.ink900,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              hasSignedCopy
                                  ? 'Your lessor has uploaded the signed Mutual NDA copy. You can view or download it below.'
                                  : 'Digital Mutual NDA copy agreed through Pwestora. Once signed on paper in person, your lessor can upload the signed copy here.',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: isDark ? AppColors.ink300 : AppColors.ink500,
                                height: 1.35,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                _statusPill(
                                  label: lessorAgreed ? 'Lessor Agreed' : 'Lessor Pending',
                                  ok: lessorAgreed,
                                  isDark: isDark,
                                ),
                                const SizedBox(width: 8),
                                _statusPill(
                                  label: 'Lessee Agreed',
                                  ok: true,
                                  isDark: isDark,
                                ),
                              ],
                            ),
                            if (signedNdaUrl.isNotEmpty) ...[
                              const SizedBox(height: 10),
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton.icon(
                                  onPressed: () async {
                                    final uri = Uri.tryParse(signedNdaUrl);
                                    if (uri != null) {
                                      await launchUrl(
                                        uri,
                                        mode: LaunchMode.externalApplication,
                                      );
                                    }
                                  },
                                  icon: const Icon(Icons.open_in_new_rounded, size: 16),
                                  label: const Text(
                                    'View / Download Signed NDA Copy',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.electricBlue,
                                    side: BorderSide(
                                      color: AppColors.electricBlue.withValues(alpha: 0.5),
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    padding: const EdgeInsets.symmetric(vertical: 10),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Formal Document Paper View (matches public_html/nda.php)
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: paperBg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: borderColor),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.05),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Top Formal Meta Header
                            Center(
                              child: Column(
                                children: [
                                  Text(
                                    'PWESTORA · COMMERCIAL LEASING DOCUMENT',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: paperMuted,
                                      letterSpacing: 0.6,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'LEASE REFERENCE: $leaseRef',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: paperMuted,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Divider(height: 1, thickness: 1.5, color: paperLine),
                                  const SizedBox(height: 14),
                                  Text(
                                    'NON-DISCLOSURE AGREEMENT',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w900,
                                      color: paperText,
                                      letterSpacing: 0.8,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    'Independent Confidentiality Agreement',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(fontSize: 11.5, color: paperMuted),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Preamble & Parties
                            Text(
                              'This Non-Disclosure Agreement ("Agreement") is entered into on $effectiveDate by and between:',
                              style: TextStyle(fontSize: 12.5, color: paperText, height: 1.5),
                            ),
                            const SizedBox(height: 10),
                            RichText(
                              text: TextSpan(
                                style: TextStyle(fontSize: 12.5, color: paperText, height: 1.5),
                                children: [
                                  const TextSpan(
                                    text: 'DISCLOSING / RECEIVING PARTY 1 (LESSOR): ',
                                    style: TextStyle(fontWeight: FontWeight.w800),
                                  ),
                                  TextSpan(text: lessorName),
                                  TextSpan(
                                    text: ', with address at ${lessorAddress.isNotEmpty ? lessorAddress : '________________________'}; and',
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            RichText(
                              text: TextSpan(
                                style: TextStyle(fontSize: 12.5, color: paperText, height: 1.5),
                                children: [
                                  const TextSpan(
                                    text: 'DISCLOSING / RECEIVING PARTY 2 (LESSEE): ',
                                    style: TextStyle(fontWeight: FontWeight.w800),
                                  ),
                                  TextSpan(
                                    text: businessName.isNotEmpty
                                        ? '$tenantName / $businessName'
                                        : tenantName,
                                  ),
                                  TextSpan(
                                    text: ', with address at ${lesseeAddress.isNotEmpty ? lesseeAddress : '________________________'}.',
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Each may be referred to as a "Party" and collectively as the "Parties". Depending on the information disclosed, either Party may be a Disclosing Party or a Receiving Party.',
                              style: TextStyle(fontSize: 12, color: paperText, height: 1.5),
                            ),
                            const SizedBox(height: 16),

                            // 12 Clauses
                            for (int i = 0; i < clauses.length; i++) ...[
                              Text(
                                clauses[i]['title']!,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  color: paperText,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                clauses[i]['body']!,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: paperText,
                                  height: 1.5,
                                ),
                              ),
                              const SizedBox(height: 12),
                            ],

                            // IN WITNESS WHEREOF & Signatures
                            const SizedBox(height: 8),
                            RichText(
                              text: TextSpan(
                                style: TextStyle(fontSize: 12, color: paperText, height: 1.5),
                                children: [
                                  const TextSpan(
                                    text: 'IN WITNESS WHEREOF, ',
                                    style: TextStyle(fontWeight: FontWeight.w800),
                                  ),
                                  const TextSpan(
                                    text: 'the Parties have signed this Agreement on the date and at the place indicated below.',
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Place of signing: ${placeOfSigning.isNotEmpty ? placeOfSigning : 'Bacolod City, Negros Occidental'}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: paperText,
                              ),
                            ),
                            const SizedBox(height: 24),

                            // Signature Grid (Lessor & Lessee — Digitally Approved)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: _signatureBlock(
                                    role: 'LESSOR',
                                    name: lessorName,
                                    date: lessorAgreed ? _formatDate(lessorAgreedAt) : 'Pending',
                                    digitalTag: lessorAgreed ? 'Digitally approved via Pwestora' : null,
                                    lineColor: paperLine,
                                    textColor: paperText,
                                    mutedColor: paperMuted,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: _signatureBlock(
                                    role: 'LESSEE',
                                    name: tenantName,
                                    date: lesseeAgreed ? _formatDate(lesseeAgreedAt) : effectiveDate,
                                    digitalTag: 'Digitally approved via Pwestora',
                                    lineColor: paperLine,
                                    textColor: paperText,
                                    mutedColor: paperMuted,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
    );
  }

  Widget _statusPill({required String label, required bool ok, required bool isDark}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: ok
            ? AppColors.success.withValues(alpha: isDark ? 0.2 : 0.12)
            : AppColors.warning.withValues(alpha: isDark ? 0.2 : 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            ok ? Icons.check_circle_rounded : Icons.schedule_rounded,
            size: 12,
            color: ok ? AppColors.success : AppColors.warning,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: ok ? AppColors.success : AppColors.warning,
            ),
          ),
        ],
      ),
    );
  }

  Widget _signatureBlock({
    required String role,
    required String name,
    required String date,
    String? digitalTag,
    required Color lineColor,
    required Color textColor,
    required Color mutedColor,
  }) {
    return Container(
      padding: const EdgeInsets.only(top: 8),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: lineColor)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            role,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              color: textColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            name,
            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: textColor),
          ),
          Text(
            'Date: $date',
            style: TextStyle(fontSize: 10.5, color: mutedColor),
          ),
          if (digitalTag != null) ...[
            const SizedBox(height: 2),
            Text(
              digitalTag,
              style: const TextStyle(
                fontSize: 10,
                fontStyle: FontStyle.italic,
                color: AppColors.success,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
