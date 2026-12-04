import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme.dart';
import '../services/api_service.dart';
import '../widgets/app_error_view.dart';

const List<String> kSrfRequestTypes = [
  'Security escort',
  'Temporary access assistance',
  'Construction / renovation activity',
  'After-hours access',
  'Delivery / equipment movement',
  'Other',
];

class SrfScreen extends StatefulWidget {
  final Map<String, dynamic>? lease;
  const SrfScreen({super.key, this.lease});

  @override
  State<SrfScreen> createState() => _SrfScreenState();
}

class _SrfScreenState extends State<SrfScreen> {
  bool _loading = true;
  Object? _error;
  Map<String, dynamic> _defaults = {};
  List<Map<String, dynamic>> _requests = [];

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
      final data = await ApiService.fetchSecurityRequests(tenantId: _tenantId);
      if (!mounted) return;
      final rawList = (data['requests'] as List<dynamic>?) ?? [];
      setState(() {
        _defaults = data['lease_defaults'] is Map
            ? Map<String, dynamic>.from(data['lease_defaults'] as Map)
            : {};
        _requests = rawList
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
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
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
  }

  Future<void> _openForm({Map<String, dynamic>? editing}) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => _SrfFormScreen(
          defaults: _defaults,
          tenantId: _tenantId,
          editingRequest: editing,
        ),
      ),
    );
    if (saved == true && mounted) {
      await _load();
    }
  }

  Future<void> _openDetail(Map<String, dynamic> req) async {
    final action = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => _SrfDetailScreen(
          request: req,
          defaults: _defaults,
          tenantId: _tenantId,
        ),
      ),
    );
    if (!mounted) return;
    if (action == 'refresh') {
      await _load();
    } else if (action == 'new_srf') {
      await _openForm();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scaffoldBg = isDark ? const Color(0xFF000000) : AppColors.bg;
    final cardColor = isDark ? const Color(0xFF121212) : AppColors.surface;
    final borderColor = isDark ? const Color(0xFF262626) : AppColors.border;

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        backgroundColor: cardColor,
        elevation: 0,
        leading: AppBackButton(isDark: isDark),
        title: Text(
          'Security Request Form',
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
                      // Intro & CTA Card
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: borderColor),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.security_outlined,
                                  size: 20,
                                  color: AppColors.electricBlue,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Commercial Property / Tenant Security Services',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w800,
                                      color: isDark ? Colors.white : AppColors.ink900,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Complete this form when requesting building security assistance, temporary access arrangements, security escort, or other security-related services. Submission is subject to property management and security office approval.',
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark ? AppColors.ink300 : AppColors.ink500,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: () => _openForm(),
                                icon: const Icon(Icons.add_rounded, size: 18),
                                label: const Text(
                                  'New Security Request (SRF)',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.electricBlue,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),

                      Text(
                        'SUBMITTED REQUESTS',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                          color: isDark ? AppColors.ink400 : AppColors.ink500,
                        ),
                      ),
                      const SizedBox(height: 10),

                      if (_requests.isEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 18),
                          decoration: BoxDecoration(
                            color: cardColor,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: borderColor),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.description_outlined,
                                size: 34,
                                color: isDark ? AppColors.ink500 : AppColors.ink400,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'No Security Requests Yet',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: isDark ? Colors.white : AppColors.ink900,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Tap "New Security Request (SRF)" above whenever you need after-hours access, delivery entry, contractor permits, or security escort.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isDark ? AppColors.ink400 : AppColors.ink500,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        for (final req in _requests) ...[
                          _buildRequestCard(req, isDark, cardColor, borderColor),
                          const SizedBox(height: 10),
                        ],
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
    );
  }

  Widget _buildRequestCard(
    Map<String, dynamic> req,
    bool isDark,
    Color cardColor,
    Color borderColor,
  ) {
    final status = (req['status'] ?? 'pending').toString().toLowerCase();
    final hasSigned = req['has_signed_srf'] == true ||
        (req['signed_srf_url']?.toString().trim().isNotEmpty ?? false);
    final ref = (req['srf_ref'] ?? 'SRF').toString();
    final type = (req['request_type'] ?? 'Security Request').toString();
    final reqDate = _formatDate(req['requested_date']?.toString());
    final duration = (req['time_duration'] ?? '').toString().trim();
    final purpose = (req['purpose_description'] ?? '').toString().trim();

    final Color statusColor = status == 'approved'
        ? AppColors.success
        : (status == 'declined' ? AppColors.error : AppColors.warning);
    final String statusLabel = status == 'approved'
        ? 'Approved'
        : (status == 'declined' ? 'Declined' : 'Pending Approval');

    return InkWell(
      onTap: () => _openDetail(req),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  ref,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.electricBlue,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: isDark ? 0.2 : 0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    statusLabel,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              type,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.white : AppColors.ink900,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              'Requested: $reqDate${duration.isNotEmpty ? ' · $duration' : ''}',
              style: TextStyle(
                fontSize: 12,
                color: isDark ? AppColors.ink300 : AppColors.ink500,
              ),
            ),
            if (purpose.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                purpose,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? AppColors.ink400 : AppColors.ink500,
                  height: 1.35,
                ),
              ),
            ],
            if (hasSigned) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.verified_rounded, size: 14, color: AppColors.success),
                  const SizedBox(width: 5),
                  const Text(
                    'Signed SRF Copy on File',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.success,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// SRF DETAIL SCREEN (Clean view + Digitally Approved + Edit if Pending / Request New if Locked)
// ============================================================================
class _SrfDetailScreen extends StatelessWidget {
  final Map<String, dynamic> request;
  final Map<String, dynamic> defaults;
  final int? tenantId;

  const _SrfDetailScreen({
    required this.request,
    required this.defaults,
    required this.tenantId,
  });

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

  Future<void> _confirmRequestNew(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Request a New SRF?'),
        content: const Text(
          'This reviewed Security Request stays permanently on file as part of your lease history. Creating a new SRF will open a fresh form and submit it as Pending for lessor approval.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.electricBlue,
              foregroundColor: Colors.white,
            ),
            child: const Text('Yes, Create New SRF'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      Navigator.of(context).pop('new_srf');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scaffoldBg = isDark ? const Color(0xFF000000) : AppColors.bg;
    final cardColor = isDark ? const Color(0xFF121212) : AppColors.surface;
    final borderColor = isDark ? const Color(0xFF262626) : AppColors.border;
    final paperBg = isDark ? const Color(0xFF141821) : Colors.white;
    final paperText = isDark ? const Color(0xFFE2E8F0) : const Color(0xFF171717);
    final paperMuted = isDark ? const Color(0xFF94A3B8) : const Color(0xFF555555);
    final paperLine = isDark ? const Color(0xFF334155) : const Color(0xFF222222);

    final status = (request['status'] ?? 'pending').toString().toLowerCase();
    final isPending = status == 'pending';
    final isApproved = status == 'approved';
    final isDeclined = status == 'declined';
    final signedUrl = (request['signed_srf_url'] ?? '').toString().trim();
    final srfRef = (request['srf_ref'] ?? 'SRF').toString();
    final leaseRef = (request['lease_ref'] ?? defaults['lease_ref'] ?? '').toString();
    final remarks = (request['lessor_remarks'] ?? '').toString().trim();
    final lessorName = (defaults['lessor_name'] ?? 'Property Management').toString();

    final Color statusColor = isApproved
        ? AppColors.success
        : (isDeclined ? AppColors.error : AppColors.warning);

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        backgroundColor: cardColor,
        elevation: 0,
        leading: AppBackButton(isDark: isDark),
        title: Text(
          srfRef,
          style: TextStyle(
            color: isDark ? Colors.white : AppColors.ink900,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          // Top Status & Actions Card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: statusColor.withValues(alpha: 0.45)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      isApproved
                          ? Icons.verified_rounded
                          : (isDeclined ? Icons.cancel_outlined : Icons.schedule_rounded),
                      size: 18,
                      color: statusColor,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        isApproved
                            ? (signedUrl.isNotEmpty
                                ? 'Approved · Signed SRF Copy on File'
                                : 'Approved by Property Management')
                            : (isDeclined
                                ? 'Declined by Property Management'
                                : 'Pending Lessor Approval'),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: isDark ? Colors.white : AppColors.ink900,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  isPending
                      ? 'Submitted for Property Management review. You can still edit details while it is pending.'
                      : (isApproved
                          ? 'This Security Request is approved and permanently locked on record. Need changes? Request a new SRF below.'
                          : 'This Security Request was declined and is locked on record. You may submit a new SRF with updated details.'),
                  style: TextStyle(
                    fontSize: 11.5,
                    color: isDark ? AppColors.ink300 : AppColors.ink500,
                    height: 1.35,
                  ),
                ),
                if (remarks.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: isDark ? 0.14 : 0.08),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Reference / Remarks',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: statusColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          remarks,
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? Colors.white : AppColors.ink900,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (signedUrl.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final uri = Uri.tryParse(signedUrl);
                        if (uri != null) {
                          await launchUrl(uri, mode: LaunchMode.externalApplication);
                        }
                      },
                      icon: const Icon(Icons.open_in_new_rounded, size: 16),
                      label: const Text(
                        'View / Download Signed SRF Copy',
                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.electricBlue,
                        side: BorderSide(color: AppColors.electricBlue.withValues(alpha: 0.5)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                if (isPending)
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final saved = await Navigator.of(context).push<bool>(
                          MaterialPageRoute(
                            builder: (_) => _SrfFormScreen(
                              defaults: defaults,
                              tenantId: tenantId,
                              editingRequest: request,
                            ),
                          ),
                        );
                        if (saved == true && context.mounted) {
                          Navigator.of(context).pop('refresh');
                        }
                      },
                      icon: const Icon(Icons.edit_outlined, size: 16),
                      label: const Text(
                        'Edit Pending Request',
                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: isDark ? Colors.white : AppColors.ink900,
                        side: BorderSide(color: borderColor),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  )
                else
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _confirmRequestNew(context),
                      icon: const Icon(Icons.add_circle_outline_rounded, size: 16),
                      label: const Text(
                        'Request a New SRF',
                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.electricBlue,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Formal SRF Document View (Clean — matches srf.php content)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: paperBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SECURITY REQUEST FORM',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color: paperText,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Commercial Property / Tenant Security Services · $srfRef${leaseRef.isNotEmpty ? ' · $leaseRef' : ''}',
                  style: TextStyle(fontSize: 11.5, color: paperMuted),
                ),
                const SizedBox(height: 12),
                Divider(height: 1, thickness: 1.5, color: paperLine),
                const SizedBox(height: 14),

                _docSectionHeader('A. TENANT AND PREMISES INFORMATION', paperText, paperLine),
                _docField('Tenant / Authorized Representative', request['tenant_representative'], paperText, paperMuted),
                _docField('Business / Company Name', request['business_name'], paperText, paperMuted),
                _docField('Property / Building', request['property_name'], paperText, paperMuted),
                _docField('Unit / Suite', request['unit_label'], paperText, paperMuted),
                _docField('Contact Number', request['contact_number'], paperText, paperMuted),
                _docField('Email Address', request['email_address'], paperText, paperMuted),

                const SizedBox(height: 14),
                _docSectionHeader('B. REQUEST DETAILS', paperText, paperLine),
                _docField('Type of Request', request['request_type'], paperText, paperMuted),
                _docField('Date Submitted', _formatDate(request['date_submitted']?.toString()), paperText, paperMuted),
                _docField('Requested Date', _formatDate(request['requested_date']?.toString()), paperText, paperMuted),
                _docField('Time / Duration Required', request['time_duration'], paperText, paperMuted),
                _docField(
                  'Number of Security Personnel',
                  request['personnel_count'] != null ? request['personnel_count'].toString() : '—',
                  paperText,
                  paperMuted,
                ),
                _docField('Location / Area Involved', request['location_area'], paperText, paperMuted),
                _docField('Purpose and Description of Request', request['purpose_description'], paperText, paperMuted),
                _docField('Contractor / Third-Party Company', request['contractor_company'], paperText, paperMuted),
                _docField('Names of Personnel / Visitors and Other Instructions', request['visitors_instructions'], paperText, paperMuted),

                const SizedBox(height: 14),
                _docSectionHeader('C. ACKNOWLEDGMENT AND APPROVAL', paperText, paperLine),
                Text(
                  'The requesting tenant confirms that the information supplied is accurate and agrees to comply with building rules, security procedures, and any applicable service charges communicated by property management. Approval is not effective until confirmed by the authorized property management / security representative.',
                  style: TextStyle(fontSize: 11.5, color: paperMuted, height: 1.45),
                ),
                const SizedBox(height: 16),

                // Clean Digital Status Footer (matches simplified NDA style)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.only(top: 8),
                        decoration: BoxDecoration(border: Border(top: BorderSide(color: paperLine))),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('TENANT', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: paperText)),
                            const SizedBox(height: 3),
                            Text(
                              (request['tenant_representative'] ?? 'Tenant').toString(),
                              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: paperText),
                            ),
                            Text(
                              'Date: ${_formatDate(request['date_submitted']?.toString())}',
                              style: TextStyle(fontSize: 10.5, color: paperMuted),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'Digitally submitted via Pwestora',
                              style: TextStyle(
                                fontSize: 10,
                                fontStyle: FontStyle.italic,
                                color: AppColors.success,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.only(top: 8),
                        decoration: BoxDecoration(border: Border(top: BorderSide(color: paperLine))),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('PROPERTY MANAGEMENT', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: paperText)),
                            const SizedBox(height: 3),
                            Text(
                              lessorName,
                              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: paperText),
                            ),
                            Text(
                              'Date: ${isPending ? 'Pending' : _formatDate(request['reviewed_at']?.toString())}',
                              style: TextStyle(fontSize: 10.5, color: paperMuted),
                            ),
                            if (isApproved) ...[
                              const SizedBox(height: 2),
                              const Text(
                                'Digitally approved via Pwestora',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontStyle: FontStyle.italic,
                                  color: AppColors.success,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ] else if (isDeclined) ...[
                              const SizedBox(height: 2),
                              const Text(
                                'Declined via Pwestora',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontStyle: FontStyle.italic,
                                  color: AppColors.error,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Related lease reference: ${leaseRef.isNotEmpty ? leaseRef : '—'} · This Security Request Form is a separate document and does not amend the Lease Agreement.',
                  style: TextStyle(fontSize: 10.5, color: paperMuted, height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _docSectionHeader(String title, Color textColor, Color lineColor) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(bottom: 6),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: lineColor.withValues(alpha: 0.4))),
      ),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.5,
          color: textColor,
        ),
      ),
    );
  }

  Widget _docField(String label, dynamic value, Color textColor, Color mutedColor) {
    final text = (value ?? '').toString().trim();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: mutedColor),
          ),
          const SizedBox(height: 2),
          Text(
            text.isNotEmpty ? text : '—',
            style: TextStyle(fontSize: 12.5, color: textColor, height: 1.4),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// SRF FILL-UP / EDIT FORM SCREEN (Matches public_html/srf.php 1-to-1)
// ============================================================================
class _SrfFormScreen extends StatefulWidget {
  final Map<String, dynamic> defaults;
  final int? tenantId;
  final Map<String, dynamic>? editingRequest;

  const _SrfFormScreen({
    required this.defaults,
    required this.tenantId,
    this.editingRequest,
  });

  @override
  State<_SrfFormScreen> createState() => _SrfFormScreenState();
}

class _SrfFormScreenState extends State<_SrfFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _tenantRepCtrl;
  late final TextEditingController _businessNameCtrl;
  late final TextEditingController _propertyNameCtrl;
  late final TextEditingController _unitCtrl;
  late final TextEditingController _contactCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _timeDurationCtrl;
  late final TextEditingController _personnelCountCtrl;
  late final TextEditingController _locationCtrl;
  late final TextEditingController _purposeCtrl;
  late final TextEditingController _contractorCtrl;
  late final TextEditingController _visitorsCtrl;

  String? _requestType;
  DateTime _dateSubmitted = DateTime.now();
  DateTime? _requestedDate;
  bool _acknowledged = false;
  bool _submitting = false;

  bool get _isEditing => widget.editingRequest != null;

  @override
  void initState() {
    super.initState();
    final e = widget.editingRequest;
    final d = widget.defaults;

    _tenantRepCtrl = TextEditingController(
      text: (e?['tenant_representative'] ?? d['tenant_representative'] ?? '').toString(),
    );
    _businessNameCtrl = TextEditingController(
      text: (e?['business_name'] ?? d['business_name'] ?? '').toString(),
    );
    _propertyNameCtrl = TextEditingController(
      text: (e?['property_name'] ?? d['property_name'] ?? '').toString(),
    );
    _unitCtrl = TextEditingController(
      text: (e?['unit_label'] ?? d['unit_label'] ?? '').toString(),
    );
    _contactCtrl = TextEditingController(
      text: (e?['contact_number'] ?? d['contact_number'] ?? '').toString(),
    );
    _emailCtrl = TextEditingController(
      text: (e?['email_address'] ?? d['email_address'] ?? '').toString(),
    );
    _timeDurationCtrl = TextEditingController(
      text: (e?['time_duration'] ?? '').toString(),
    );
    _personnelCountCtrl = TextEditingController(
      text: e?['personnel_count'] != null ? e!['personnel_count'].toString() : '',
    );
    _locationCtrl = TextEditingController(
      text: (e?['location_area'] ?? '').toString(),
    );
    _purposeCtrl = TextEditingController(
      text: (e?['purpose_description'] ?? '').toString(),
    );
    _contractorCtrl = TextEditingController(
      text: (e?['contractor_company'] ?? '').toString(),
    );
    _visitorsCtrl = TextEditingController(
      text: (e?['visitors_instructions'] ?? '').toString(),
    );

    final initType = (e?['request_type'] ?? '').toString();
    if (kSrfRequestTypes.contains(initType)) {
      _requestType = initType;
    }

    if (e?['date_submitted'] != null) {
      _dateSubmitted = DateTime.tryParse(e!['date_submitted'].toString()) ?? DateTime.now();
    }
    if (e?['requested_date'] != null) {
      _requestedDate = DateTime.tryParse(e!['requested_date'].toString());
    }
    _acknowledged = _isEditing;
  }

  @override
  void dispose() {
    _tenantRepCtrl.dispose();
    _businessNameCtrl.dispose();
    _propertyNameCtrl.dispose();
    _unitCtrl.dispose();
    _contactCtrl.dispose();
    _emailCtrl.dispose();
    _timeDurationCtrl.dispose();
    _personnelCountCtrl.dispose();
    _locationCtrl.dispose();
    _purposeCtrl.dispose();
    _contractorCtrl.dispose();
    _visitorsCtrl.dispose();
    super.dispose();
  }

  String _isoDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  String _displayDate(DateTime d) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[d.month - 1]} ${d.day}, ${d.year}';
  }

  Future<void> _pickRequestedDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _requestedDate ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 3),
    );
    if (picked != null) {
      setState(() => _requestedDate = picked);
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_requestType == null || _requestType!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a Type of Request.')),
      );
      return;
    }
    if (_requestedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a Requested Date.')),
      );
      return;
    }
    if (!_acknowledged) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please confirm the acknowledgment statement first.')),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      final rawCount = _personnelCountCtrl.text.trim();
      final payload = <String, dynamic>{
        if (widget.tenantId != null && widget.tenantId! > 0) 'tenant_id': widget.tenantId,
        if (_isEditing) 'srf_id': widget.editingRequest!['id'],
        'tenant_representative': _tenantRepCtrl.text.trim(),
        'business_name': _businessNameCtrl.text.trim(),
        'property_name': _propertyNameCtrl.text.trim(),
        'unit_label': _unitCtrl.text.trim(),
        'contact_number': _contactCtrl.text.trim(),
        'email_address': _emailCtrl.text.trim(),
        'request_type': _requestType,
        'date_submitted': _isoDate(_dateSubmitted),
        'requested_date': _isoDate(_requestedDate!),
        'time_duration': _timeDurationCtrl.text.trim(),
        'personnel_count': rawCount.isNotEmpty ? int.tryParse(rawCount) : null,
        'location_area': _locationCtrl.text.trim(),
        'purpose_description': _purposeCtrl.text.trim(),
        'contractor_company': _contractorCtrl.text.trim(),
        'visitors_instructions': _visitorsCtrl.text.trim(),
        'acknowledged': _acknowledged,
      };
      final res = await ApiService.saveSecurityRequest(payload);
      if (!mounted) return;
      final msg = (res['message'] ?? 'Security Request submitted for lessor approval.').toString();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), backgroundColor: AppColors.success),
      );
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scaffoldBg = isDark ? const Color(0xFF000000) : AppColors.bg;
    final cardColor = isDark ? const Color(0xFF121212) : AppColors.surface;
    final borderColor = isDark ? const Color(0xFF262626) : AppColors.border;
    final leaseRef = (widget.defaults['lease_ref'] ?? '').toString();

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        backgroundColor: cardColor,
        elevation: 0,
        leading: AppBackButton(isDark: isDark),
        title: Text(
          _isEditing ? 'Edit Pending SRF' : 'New Security Request Form',
          style: TextStyle(
            color: isDark ? Colors.white : AppColors.ink900,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            // Section A: Tenant and Premises Information
            _sectionCard(
              title: 'A. Tenant and Premises Information',
              subtitle: leaseRef.isNotEmpty ? 'Related lease reference: $leaseRef' : null,
              isDark: isDark,
              cardColor: cardColor,
              borderColor: borderColor,
              children: [
                _textField(
                  controller: _tenantRepCtrl,
                  label: 'Tenant / Authorized Representative',
                  isDark: isDark,
                  requiredField: true,
                ),
                const SizedBox(height: 12),
                _textField(
                  controller: _businessNameCtrl,
                  label: 'Business / Company Name',
                  isDark: isDark,
                ),
                const SizedBox(height: 12),
                _textField(
                  controller: _propertyNameCtrl,
                  label: 'Property / Building',
                  isDark: isDark,
                  requiredField: true,
                ),
                const SizedBox(height: 12),
                _textField(
                  controller: _unitCtrl,
                  label: 'Unit / Suite',
                  isDark: isDark,
                ),
                const SizedBox(height: 12),
                _textField(
                  controller: _contactCtrl,
                  label: 'Contact Number',
                  isDark: isDark,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 12),
                _textField(
                  controller: _emailCtrl,
                  label: 'Email Address',
                  isDark: isDark,
                  keyboardType: TextInputType.emailAddress,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Section B: Request Details
            _sectionCard(
              title: 'B. Request Details',
              isDark: isDark,
              cardColor: cardColor,
              borderColor: borderColor,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _requestType,
                  decoration: _inputDeco('Type of Request *', isDark),
                  dropdownColor: cardColor,
                  isExpanded: true,
                  items: kSrfRequestTypes
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (v) => setState(() => _requestType = v),
                  validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: InputDecorator(
                        decoration: _inputDeco('Date Submitted', isDark),
                        child: Text(
                          _displayDate(_dateSubmitted),
                          style: TextStyle(
                            fontSize: 13.5,
                            color: isDark ? AppColors.ink300 : AppColors.ink500,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: InkWell(
                        onTap: _pickRequestedDate,
                        borderRadius: BorderRadius.circular(10),
                        child: InputDecorator(
                          decoration: _inputDeco('Requested Date *', isDark).copyWith(
                            suffixIcon: const Icon(Icons.calendar_today_outlined, size: 16),
                          ),
                          child: Text(
                            _requestedDate != null ? _displayDate(_requestedDate!) : 'Select date',
                            style: TextStyle(
                              fontSize: 13.5,
                              color: _requestedDate != null
                                  ? (isDark ? Colors.white : AppColors.ink900)
                                  : (isDark ? AppColors.ink400 : AppColors.ink500),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _textField(
                  controller: _timeDurationCtrl,
                  label: 'Time / Duration Required',
                  hint: 'e.g. 8:00 AM–5:00 PM',
                  isDark: isDark,
                ),
                const SizedBox(height: 12),
                _textField(
                  controller: _personnelCountCtrl,
                  label: 'Number of Security Personnel (if applicable)',
                  isDark: isDark,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                _textField(
                  controller: _locationCtrl,
                  label: 'Location / Area Involved',
                  isDark: isDark,
                ),
                const SizedBox(height: 12),
                _textField(
                  controller: _purposeCtrl,
                  label: 'Purpose and Description of Request *',
                  isDark: isDark,
                  maxLines: 3,
                  requiredField: true,
                ),
                const SizedBox(height: 12),
                _textField(
                  controller: _contractorCtrl,
                  label: 'Contractor / Third-Party Company (if applicable)',
                  isDark: isDark,
                ),
                const SizedBox(height: 12),
                _textField(
                  controller: _visitorsCtrl,
                  label: 'Names of Personnel / Visitors and Other Instructions',
                  isDark: isDark,
                  maxLines: 3,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Section C: Acknowledgment and Approval
            _sectionCard(
              title: 'C. Acknowledgment and Approval',
              isDark: isDark,
              cardColor: cardColor,
              borderColor: borderColor,
              children: [
                Text(
                  'The requesting tenant confirms that the information supplied is accurate and agrees to comply with building rules, security procedures, and any applicable service charges communicated by property management. Approval is not effective until confirmed by the authorized property management / security representative.',
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? AppColors.ink300 : AppColors.ink500,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 10),
                CheckboxListTile(
                  value: _acknowledged,
                  onChanged: (v) => setState(() => _acknowledged = v ?? false),
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  activeColor: AppColors.electricBlue,
                  title: Text(
                    'I confirm the details above are accurate and subject to Property Management approval.',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : AppColors.ink900,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _submitting ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.electricBlue,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: _submitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : Text(
                        _isEditing
                            ? 'Save Changes (Pending Approval)'
                            : 'Submit Security Request',
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                      ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _sectionCard({
    required String title,
    String? subtitle,
    required bool isDark,
    required Color cardColor,
    required Color borderColor,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: isDark ? Colors.white : AppColors.ink900,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 11.5,
                color: isDark ? AppColors.ink400 : AppColors.ink500,
              ),
            ),
          ],
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }

  InputDecoration _inputDeco(String label, bool isDark, {String? hint}) {
    final border = isDark ? const Color(0xFF2D3548) : AppColors.border;
    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: TextStyle(
        fontSize: 12.5,
        color: isDark ? AppColors.ink300 : AppColors.ink500,
      ),
      filled: true,
      fillColor: isDark ? const Color(0xFF1A1F2C) : const Color(0xFFF8FAFC),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.electricBlue, width: 1.5),
      ),
    );
  }

  Widget _textField({
    required TextEditingController controller,
    required String label,
    String? hint,
    required bool isDark,
    int maxLines = 1,
    TextInputType? keyboardType,
    bool requiredField = false,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      style: TextStyle(
        fontSize: 13.5,
        color: isDark ? Colors.white : AppColors.ink900,
      ),
      decoration: _inputDeco(label, isDark, hint: hint),
      validator: requiredField
          ? (v) => (v == null || v.trim().isEmpty) ? 'Required' : null
          : null,
    );
  }
}
