import 'package:flutter/material.dart';
import '../theme.dart';
import '../services/api_service.dart';

class LeaseCancellationHelper {
  static DateTime? _parseDate(dynamic raw) {
    if (raw == null) return null;
    final s = raw.toString().trim();
    if (s.isEmpty) return null;
    return DateTime.tryParse(s);
  }

  static bool isCancelled(Map<String, dynamic>? data) {
    if (data == null) return false;
    final status = (data['status'] ?? data['tenant_status'] ?? '')
        .toString()
        .toLowerCase();
    return status == 'cancelled' ||
        status == 'lease_ended' ||
        data['is_cancelled'] == true;
  }

  static bool hasTakenPossession(Map<String, dynamic>? data) {
    if (data == null) return false;
    return data['has_taken_possession'] == true ||
        data['has_taken_possession'] == 1 ||
        data['possession_confirmed_at'] != null;
  }

  static DateTime? getExecutedAt(Map<String, dynamic>? data) {
    if (data == null) return null;
    return _parseDate(
      data['fully_executed_at'] ??
          data['accepted_at'] ??
          data['created_at'] ??
          data['since'],
    );
  }

  static DateTime? getDeadlineAt(Map<String, dynamic>? data) {
    if (data == null) return null;
    final explicit = _parseDate(data['cancellation_deadline_at']);
    if (explicit != null) return explicit;
    final executed = getExecutedAt(data);
    return executed?.add(const Duration(days: 7));
  }

  static bool isEligible(Map<String, dynamic>? data) {
    if (data == null) return false;
    if (isCancelled(data) || hasTakenPossession(data)) return false;
    if (data['cancellation_eligible'] == false) return false;
    if (data['cancellation_eligible'] == true) return true;

    final deadline = getDeadlineAt(data);
    if (deadline == null) return true;
    return DateTime.now().isBefore(deadline);
  }

  static String formatShortDate(DateTime? dt) {
    if (dt == null) return '—';
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
  }

  static String formatRemaining(DateTime? deadline) {
    if (deadline == null) return '7 days left';
    final diff = deadline.difference(DateTime.now());
    if (diff.isNegative) return 'Expired';
    if (diff.inDays >= 1) {
      final days = diff.inDays > 7 ? 7 : diff.inDays;
      return '$days ${days == 1 ? 'day' : 'days'} left';
    }
    final hours = diff.inHours;
    if (hours >= 1) {
      return '$hours ${hours == 1 ? 'hour' : 'hours'} left';
    }
    return 'Less than 1 hour left';
  }
}

class LeaseCancellationDialog extends StatefulWidget {
  final int tenantId;
  final int contractVersion;
  final String propertyName;

  const LeaseCancellationDialog({
    super.key,
    required this.tenantId,
    required this.contractVersion,
    required this.propertyName,
  });

  static Future<bool?> show(
    BuildContext context, {
    required int tenantId,
    required int contractVersion,
    required String propertyName,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => LeaseCancellationDialog(
        tenantId: tenantId,
        contractVersion: contractVersion,
        propertyName: propertyName,
      ),
    );
  }

  @override
  State<LeaseCancellationDialog> createState() =>
      _LeaseCancellationDialogState();
}

class _LeaseCancellationDialogState extends State<LeaseCancellationDialog> {
  static const List<String> _presetReasons = [
    'Premises unsuitable for business operations',
    'Property condition concerns',
    'Change of business plans',
    'Financial reconsideration',
    'Other reasons',
  ];

  String? _selectedReason;
  final TextEditingController _customReasonCtrl = TextEditingController();
  bool _acknowledgedFinal = false;
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _customReasonCtrl.dispose();
    super.dispose();
  }

  String get _effectiveReason {
    final custom = _customReasonCtrl.text.trim();
    if (_selectedReason == 'Other reasons') {
      return custom;
    }
    if (_selectedReason != null && custom.isNotEmpty) {
      return '$_selectedReason — $custom';
    }
    return _selectedReason ?? custom;
  }

  Future<void> _confirmCancel() async {
    final reason = _effectiveReason;
    if (reason.isEmpty) {
      setState(() => _error = 'Please select or enter a cancellation reason.');
      return;
    }
    if (!_acknowledgedFinal) {
      setState(() => _error = 'Please acknowledge that the cancellation is final.');
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      final res = await ApiService.cancelLease(
        tenantId: widget.tenantId,
        contractVersion: widget.contractVersion,
        reason: reason,
      );
      if (!mounted) return;
      if (res['ok'] == true) {
        Navigator.of(context).pop(true);
      } else {
        setState(() {
          _submitting = false;
          _error = res['error']?.toString() ?? 'Unable to cancel lease.';
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = ApiService.errorMessage(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.navyCard : Colors.white;
    final textColor = isDark ? Colors.white : AppColors.ink900;
    final subColor = isDark ? AppColors.ink300 : AppColors.ink500;
    final borderColor = isDark ? AppColors.navyBorder : AppColors.border;

    return AlertDialog(
      backgroundColor: bgColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      contentPadding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      title: Text(
        'Cancel Lease Agreement?',
        style: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w800,
          color: textColor,
        ),
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'You are about to cancel your current lease agreement. This action will terminate your lease under the agreed 7-day cancellation policy. Are you sure you want to proceed?',
                style: TextStyle(fontSize: 12.5, color: subColor, height: 1.4),
              ),
              const SizedBox(height: 14),
              Text(
                '1. Select Cancellation Reason',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: _presetReasons.map((r) {
                  final selected = _selectedReason == r;
                  return ChoiceChip(
                    label: Text(r, style: const TextStyle(fontSize: 11.5)),
                    selected: selected,
                    onSelected: _submitting
                        ? null
                        : (val) {
                            setState(() {
                              _selectedReason = val ? r : null;
                              _error = null;
                            });
                          },
                    selectedColor: isDark
                        ? AppColors.electricBlue.withValues(alpha: 0.25)
                        : AppColors.accentSoft,
                    backgroundColor:
                        isDark ? AppColors.navySurface : AppColors.bg,
                    labelStyle: TextStyle(
                      color: selected ? AppColors.electricBlue : subColor,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                    side: BorderSide(
                      color: selected ? AppColors.electricBlue : borderColor,
                    ),
                    showCheckmark: false,
                  );
                }).toList(),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _customReasonCtrl,
                enabled: !_submitting,
                maxLines: 2,
                style: TextStyle(fontSize: 12.5, color: textColor),
                onChanged: (_) {
                  if (_error != null) setState(() => _error = null);
                },
                decoration: InputDecoration(
                  isDense: true,
                  hintText: _selectedReason == 'Other reasons'
                      ? 'Please specify your reason...'
                      : 'Additional details (optional)...',
                  hintStyle: TextStyle(fontSize: 12, color: subColor),
                  filled: true,
                  fillColor: isDark ? AppColors.navySurface : AppColors.bg,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: borderColor),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: borderColor),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.navySurface : AppColors.bg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: borderColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Cancellation Consequences',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '• Your lease for ${widget.propertyName} will be set to Cancelled immediately.\n'
                      '• Active tenant features will be disabled and your account will return to Applicant View.\n'
                      '• The unit will be released if no other reservation exists.',
                      style: TextStyle(
                        fontSize: 11,
                        color: subColor,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              CheckboxListTile(
                value: _acknowledgedFinal,
                onChanged: _submitting
                    ? null
                    : (val) => setState(() {
                          _acknowledgedFinal = val == true;
                          _error = null;
                        }),
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                dense: true,
                title: Text(
                  'I acknowledge that this cancellation is final.',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 6),
                Text(
                  _error!,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _submitting ? null : () => Navigator.of(context).pop(false),
          child: Text(
            'Keep Lease',
            style: TextStyle(color: subColor, fontWeight: FontWeight.w600),
          ),
        ),
        ElevatedButton(
          onPressed: _submitting ? null : _confirmCancel,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.error,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: _submitting
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text(
                  'Confirm Cancellation',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
        ),
      ],
    );
  }
}
