import 'dart:async';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../theme.dart';
import '../services/api_service.dart';
import 'violation_notice_sheet.dart';
import 'violations_screen.dart';
import 'ticket_detail_screen.dart';
import 'lease_contract_screen.dart';
import 'nda_screen.dart';
import 'srf_screen.dart';
import 'schedule_screen.dart';

class MessagesScreen extends StatefulWidget {
  final Map<String, dynamic>? lease;
  final Function(int)? onNavigateTab;
  final ValueChanged<bool>? onTypingChanged;

  const MessagesScreen({
    super.key,
    this.lease,
    this.onNavigateTab,
    this.onTypingChanged,
  });

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  final TextEditingController _msgCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();
  final FocusNode _focusNode = FocusNode();
  bool _loading = true;
  bool _sending = false;
  String _lessorName = 'Building Management';
  List<Map<String, dynamic>> _messages = [];
  List<dynamic> _tickets = [];
  List<Map<String, dynamic>> _srfRequests = [];
  Map<String, dynamic>? _contractInfo;
  Timer? _pollingTimer;
  bool _hasText = false;
  final Set<int> _expandedMessageIndices = {};

  int? get _currentTenantId {
    if (widget.lease == null) return null;
    final tid = widget.lease!['tenant_id'] ?? widget.lease!['id'];
    if (tid is int) return tid;
    if (tid is String) return int.tryParse(tid);
    return null;
  }

  String get _accountSubtitle {
    if (widget.lease == null) return 'Building Management • Active Lease';
    final propName = (widget.lease!['property_name'] ?? widget.lease!['name'] ?? '').toString();
    final bizName = (widget.lease!['business_name'] ?? '').toString();
    final unit = (widget.lease!['unit_label'] ?? '').toString();

    final parts = <String>[];
    if (propName.isNotEmpty) parts.add(propName);
    if (bizName.isNotEmpty) {
      parts.add(bizName);
    } else if (unit.isNotEmpty) {
      parts.add('Unit $unit');
    }

    if (parts.isEmpty) return 'Building Management • Active Lease';
    return parts.join(' • ');
  }

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      final isTyping = _focusNode.hasFocus || _msgCtrl.text.trim().isNotEmpty;
      widget.onTypingChanged?.call(isTyping);
    });

    _msgCtrl.addListener(() {
      final hasText = _msgCtrl.text.trim().isNotEmpty;
      if (hasText != _hasText && mounted) {
        setState(() => _hasText = hasText);
        widget.onTypingChanged?.call(_focusNode.hasFocus || hasText);
      }
    });
    _loadData(initial: true);
    _pollingTimer = Timer.periodic(const Duration(seconds: 6), (_) {
      if (mounted && !_sending) _loadData(silent: true);
    });
  }

  @override
  void didUpdateWidget(covariant MessagesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.lease != oldWidget.lease) {
      _loadData(initial: true);
    }
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    _focusNode.dispose();
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadData({bool initial = false, bool silent = false}) async {
    if (!silent) setState(() => _loading = true);

    try {
      final tid = _currentTenantId;
      final res = await ApiService.fetchMessagesThread(tenantId: tid);
      final lessor = res['lessor_name'] as String?;
      final rawMsgs = (res['messages'] as List<dynamic>?) ?? [];
      final parsedMsgs = rawMsgs
          .map((m) => Map<String, dynamic>.from(m as Map))
          .toList();

      // Fetch tickets to link live status to report bubbles
      try {
        final t = await ApiService.fetchTickets(tenantId: tid);
        _tickets = t;
      } catch (_) {}

      // Fetch SRFs & NDA/contract metadata to link live progress into SRF & NDA bubbles
      try {
        final srfRes = await ApiService.fetchSecurityRequests(tenantId: tid);
        final rawSrfs = (srfRes['requests'] as List<dynamic>?) ?? [];
        _srfRequests = rawSrfs
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      } catch (_) {}
      try {
        final cRes = await ApiService.fetchContractView(tenantId: tid);
        if (cRes['contract'] is Map) {
          _contractInfo = Map<String, dynamic>.from(cRes['contract'] as Map);
        }
      } catch (_) {}

      // Fetch violations for this specific tenant/building so they appear in chat
      try {
        final violations = await ApiService.fetchViolations(
          tenantId: tid,
          lessorName: lessor ?? _lessorName,
        );
        for (final v in violations) {
          // Verify that this violation actually matches the active chat landlord
          if (v['lessor_name'] != null && _lessorName.isNotEmpty) {
            final vLessor = v['lessor_name'].toString().trim().toLowerCase();
            final curLessor = (lessor ?? _lessorName).trim().toLowerCase();
            if (vLessor.isNotEmpty && curLessor.isNotEmpty && vLessor != curLessor) {
              continue;
            }
          }
          if (v['tenant_id'] != null && tid != null) {
            final int? vTid = v['tenant_id'] is int ? v['tenant_id'] as int : int.tryParse(v['tenant_id'].toString());
            if (vTid != null && vTid != tid) {
              continue;
            }
          }
          final strike = v['strike'] is int
              ? v['strike'] as int
              : int.tryParse(v['strike']?.toString() ?? '1') ?? 1;

          final vId = v['id'] is int ? v['id'] as int : int.tryParse(v['id']?.toString() ?? '0') ?? 0;

          // Attach to matching notice or revocation messages in this thread
          for (final m in parsedMsgs) {
            final b = (m['body'] ?? '').toString();
            final isNotice = m['notice_type'] == 'Infraction Notice' || m['notice_type'] == 'violation';
            final isRevMsg = b.contains('CITATION REVOKED') || b.contains('Citation Revoked') || b.contains('revoked Citation');
            if (m['violation_data'] == null) {
              if (isRevMsg && (vId > 0 && b.contains('#$vId') || b.contains('Strike $strike'))) {
                m['violation_data'] = v;
              } else if ((b.contains('OFFICIAL NOTICE OF INFRACTION') || isNotice) &&
                  (b.contains('STRIKE $strike') || b.contains('Strike $strike') || strike == 1)) {
                m['violation_data'] = v;
              }
            }
          }

          final idx = parsedMsgs.indexWhere((m) => m['violation_data'] == v);
          if (idx == -1) {
            // Fallback: If no chat message exists in the database thread for this violation,
            // synthesize an official citation card entry in parsedMsgs so it appears in the chat feed!
            final strikeBadge = 'STRIKE $strike OF 3';
            final category = v['category']?.toString() ?? 'Lease Violation';
            final catLower = category.toLowerCase();
            final isLateRent = catLower.contains('rent') || catLower.contains('due') || catLower.contains('past due');
            final penaltyLine = strike >= 3
                ? '\nPenalty Injected: ₱1,000.00 penalty & Formal Lease Termination / Eviction proceedings initiated.'
                : (strike == 2
                    ? (isLateRent
                        ? '\nPenalty Injected: ₱500.00 late payment penalty added to billing statement.'
                        : '\nPenalty Injected: ₱0.00 (Strike 2 recorded. Action required to prevent escalation to Strike 3 eviction).')
                    : '\nAction Required: Immediate compliance with commercial property guidelines.');
            final msgBody = '⚠️ OFFICIAL NOTICE OF INFRACTION ($strikeBadge)\nCategory: $category$penaltyLine\n\nA formal citation has been officially recorded against your lease agreement. Please review the citation details and disciplinary policy under your account.';

            final vId = v['id'] is int ? v['id'] as int : int.tryParse(v['id']?.toString() ?? '0') ?? 0;
            parsedMsgs.add({
              'id': -1000 - vId,
              'sender': 'lessor',
              'notice_type': 'Infraction Notice',
              'body': msgBody,
              'sent_at': v['issued_at'] ?? DateTime.now().toIso8601String(),
              'violation_data': v,
            });
          }
        }
        // Sort chronologically by sent_at
        parsedMsgs.sort((a, b) {
          final tA = DateTime.tryParse(a['sent_at']?.toString() ?? '') ?? DateTime(1970);
          final tB = DateTime.tryParse(b['sent_at']?.toString() ?? '') ?? DateTime(1970);
          return tA.compareTo(tB);
        });
      } catch (_) {}

      if (mounted) {
        setState(() {
          if (lessor != null && lessor.isNotEmpty) {
            _lessorName = lessor;
          }
          _messages = parsedMsgs;
          _loading = false;
        });

        if (initial && _messages.isNotEmpty) {
          WidgetsBinding.instance.addPostFrameCallback(
            (_) => _scrollToBottom(animated: false),
          );
        }
      }
    } catch (_) {
      if (mounted && !silent) setState(() => _loading = false);
    }
  }

  void _scrollToBottom({bool animated = true}) {
    if (!_scrollCtrl.hasClients) return;
    final pos = _scrollCtrl.position.maxScrollExtent;
    if (animated) {
      _scrollCtrl.animateTo(
        pos,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    } else {
      _scrollCtrl.jumpTo(pos);
    }
  }

  Future<void> _sendMessage() async {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty || _sending) return;

    setState(() => _sending = true);
    _msgCtrl.clear();

    try {
      await ApiService.sendMessage(text, tenantId: _currentTenantId);
      await _loadData(silent: true);
      _scrollToBottom(animated: true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(ApiService.errorMessage(e))));
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }


  Future<void> _pickPhoto() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (picked != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFF0B1B3D),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            content: Row(
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  color: Color(0xFF10B981),
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Selected photo: ${picked.name}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open photos: $e')),
        );
      }
    }
  }

  bool _isViolationMessage(String body, String? noticeType) {
    if (noticeType == 'Infraction Notice' ||
        noticeType == 'violation' ||
        noticeType == 'Citation Revocation' ||
        (noticeType == 'Dispute Resolution' &&
            (body.contains('CITATION REVOKED') ||
                body.contains('DISPUTE REJECTED') ||
                body.contains('Citation') ||
                body.contains('revoked')))) {
      return true;
    }
    return body.contains('OFFICIAL NOTICE OF INFRACTION') ||
        body.contains('Infraction Notice') ||
        body.contains('CITATION REVOKED') ||
        body.contains('Citation Revoked') ||
        body.contains('revoked Citation') ||
        body.contains('DISPUTE REJECTED') ||
        body.contains('Dispute Under Review') ||
        (body.contains('⚠️') && body.contains('Strike'));
  }

  bool _isReportMessage(String body) {
    return body.contains('🛠️ Maintenance Report') ||
        body.contains('Maintenance Report') ||
        body.contains('#SL-') ||
        body.contains('#MT-');
  }

  bool _isRestructuringMessage(String body) {
    return body.contains('📋 Payment Restructuring') ||
        body.contains('Restructuring Request') ||
        body.contains('Restructuring Proposal') ||
        body.contains('Restructuring Request Revoked');
  }

  bool _isReceiptMessage(String body, String? noticeType) {
    return noticeType == 'Payment Receipt' ||
        body.contains('PAYMENT RECEIPT') ||
        body.contains('Receipt Ref:') ||
        body.contains('Payment Ref:');
  }

  bool _isMoveInScheduleMessage(String body, String? noticeType) {
    if (noticeType == 'Move-In Schedule' ||
        noticeType == 'Move-In Date' ||
        noticeType == 'Turnover Schedule') {
      return true;
    }
    return body.contains('TARGET MOVE-IN SCHEDULE') ||
        body.contains('MOVE-IN SCHEDULE') ||
        body.contains('Scheduled Turnover Date:') ||
        body.contains('Target Move-In Date:');
  }

  bool _isSrfMessage(String body, String? noticeType) {
    if (noticeType == 'Security Request Notice') return true;
    return body.contains('SECURITY REQUEST FORM') ||
        body.contains('SECURITY REQUEST UPDATED') ||
        body.contains('SECURITY REQUEST APPROVED') ||
        body.contains('SECURITY REQUEST DECLINED') ||
        body.contains('SIGNED SRF COPY ON FILE');
  }

  bool _isNdaMessage(String body, String? noticeType) {
    if (noticeType == 'Mutual NDA Notice') return true;
    return body.contains('MUTUAL NDA EXECUTED') ||
        body.contains('SIGNED NDA COPY ON FILE');
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF000000) : const Color(0xFFF3F6FB),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: Navigator.canPop(context)
            ? IconButton(
                icon: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 20,
                  color: isDark ? Colors.white : const Color(0xFF0B1B3D),
                ),
                onPressed: () => Navigator.of(context).pop(),
              )
            : null,
        titleSpacing: Navigator.canPop(context) ? 0 : 16,
        title: Row(
          children: [
            // Avatar matching profile_screen.dart
            Stack(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1E3A8A), Color(0xFF3B82F6)],
                    ),
                    border: Border.all(color: isDark ? const Color(0xFF262626) : Colors.white, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      _lessorName.trim().isNotEmpty
                          ? _lessorName.trim()[0].toUpperCase()
                          : 'M',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981), // Online green
                      shape: BoxShape.circle,
                      border: Border.all(color: isDark ? const Color(0xFF121212) : Colors.white, width: 2),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 12),

            // Title & Subtitle
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _lessorName,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: isDark ? Colors.white : const Color(0xFF0B1B3D),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 1),
                  Text(
                    _accountSubtitle,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                // Messages List / Empty State
                Expanded(
                  child: _loading && _messages.isEmpty
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.electricBlue,
                          ),
                        )
                      : _messages.isEmpty
                          ? _buildEmptyState()
                          : ListView.builder(
                              controller: _scrollCtrl,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 16,
                              ),
                              itemCount: _messages.length,
                              itemBuilder: (context, index) {
                                final msg = _messages[index];
                                final isMe = msg['sender'] == 'tenant';
                                final body = msg['body'] ?? '';
                                final sentAt = msg['sent_at']?.toString();
                                final noticeType = msg['notice_type']?.toString();
                                final isViolation =
                                    _isViolationMessage(body, noticeType);
                                final isReport = _isReportMessage(body);
                                final isRestructure =
                                    _isRestructuringMessage(body);
                                final isExpanded =
                                    _expandedMessageIndices.contains(index);
                                final isReceipt =
                                    _isReceiptMessage(body, noticeType);
                                final isMoveInSchedule =
                                    _isMoveInScheduleMessage(body, noticeType);
                                final isSrf = _isSrfMessage(body, noticeType);
                                final isNda = _isNdaMessage(body, noticeType);

                                Widget bubbleContent;
                                if (isReceipt) {
                                  bubbleContent =
                                      _buildSpecialReceiptBubble(body, isMe);
                                } else if (isViolation) {
                                  bubbleContent =
                                      _buildSpecialViolationBubble(msg, body);
                                } else if (isReport) {
                                  bubbleContent =
                                      _buildSpecialReportBubble(body, isMe);
                                } else if (isRestructure) {
                                  bubbleContent =
                                      _buildSpecialRestructuringBubble(
                                          body, isMe);
                                } else if (isMoveInSchedule) {
                                  bubbleContent =
                                      _buildSpecialMoveInScheduleBubble(
                                          body, isMe);
                                } else if (isSrf) {
                                  bubbleContent =
                                      _buildSpecialSrfBubble(body, isMe);
                                } else if (isNda) {
                                  bubbleContent =
                                      _buildSpecialNdaBubble(body, isMe);
                                } else {
                                  bubbleContent =
                                      _buildStandardMessageBubble(body, isMe, noticeType: noticeType);
                                }

                                return GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      if (_expandedMessageIndices
                                          .contains(index)) {
                                        _expandedMessageIndices.remove(index);
                                      } else {
                                        _expandedMessageIndices.add(index);
                                      }
                                    });
                                  },
                                  behavior: HitTestBehavior.opaque,
                                  child: Column(
                                    crossAxisAlignment: isMe
                                        ? CrossAxisAlignment.end
                                        : CrossAxisAlignment.start,
                                    children: [
                                      bubbleContent,
                                      if (isExpanded)
                                        Padding(
                                          padding: EdgeInsets.only(
                                            top: 2,
                                            bottom: 8,
                                            left: isMe ? 0 : 8,
                                            right: isMe ? 8 : 0,
                                          ),
                                          child: Text(
                                            _formatMessengerTimestamp(
                                                sentAt, isMe),
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: Color(0xFF94A3B8),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                );
                              },
                            ),
                ),

                // Bottom Input Bar (iOS SMS style with + options and pop-in send button)
                Container(
                  padding: const EdgeInsets.fromLTRB(10, 10, 12, 14),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF121212) : Colors.white,
                    border: Border(top: BorderSide(color: isDark ? const Color(0xFF262626) : const Color(0xFFE2E8F0))),
                  ),
                  child: Row(
                    children: [
                      // Photo Action Button (replaces plus button)
                      InkWell(
                        onTap: _pickPhoto,
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF1F5F9),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.photo_library_outlined,
                            color: Color(0xFF1E6BFF),
                            size: 20,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Pill TextField
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: isDark ? const Color(0xFF333333) : const Color(0xFFCBD5E1),
                              width: 1,
                            ),
                          ),
                          child: TextField(
                            controller: _msgCtrl,
                            focusNode: _focusNode,
                            minLines: 1,
                            maxLines: 4,
                            textInputAction: TextInputAction.send,
                            onSubmitted: (_) => _sendMessage(),
                            style: TextStyle(
                              fontSize: 14,
                              color: isDark ? Colors.white : const Color(0xFF0B1B3D),
                            ),
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                              isDense: true,
                              hintText: 'Message...',
                              hintStyle: TextStyle(
                                color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
                                fontSize: 13.5,
                              ),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              disabledBorder: InputBorder.none,
                              contentPadding:
                                  const EdgeInsets.symmetric(vertical: 10),
                            ),
                          ),
                        ),
                      ),

                      // Send button that appears ONLY when typing
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        transitionBuilder: (child, anim) =>
                            ScaleTransition(scale: anim, child: child),
                        child: _hasText
                            ? Padding(
                                key: const ValueKey('send_active'),
                                padding: const EdgeInsets.only(left: 8),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(20),
                                  onTap: _sending ? null : _sendMessage,
                                  child: Container(
                                    width: 36,
                                    height: 36,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF1E6BFF),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Center(
                                      child: _sending
                                          ? const SizedBox(
                                              width: 15,
                                              height: 15,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: Colors.white,
                                              ),
                                            )
                                          : const Icon(
                                              Icons.arrow_upward_rounded,
                                              color: Colors.white,
                                              size: 20,
                                            ),
                                    ),
                                  ),
                                ),
                              )
                            : const SizedBox.shrink(
                                key: ValueKey('send_hidden'),
                              ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E3A8A).withValues(alpha: 0.25) : AppColors.accentSoft,
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Icon(
                Icons.chat_bubble_outline_rounded,
                size: 34,
                color: AppColors.electricBlue,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Direct Management Chat',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: isDark ? Colors.white : AppColors.ink900,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'No messages yet. Send a direct inquiry or message below to start communicating with your lessor.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: isDark ? const Color(0xFF94A3B8) : AppColors.ink500,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                _buildQuickPromptChip('👋 Hello! Just checking in.'),
                _buildQuickPromptChip('📄 Lease contract question'),
                _buildQuickPromptChip('🔧 Maintenance assistance'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickPromptChip(String prompt) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ActionChip(
      label: Text(
        prompt,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: isDark ? const Color(0xFF60A5FA) : AppColors.primary,
        ),
      ),
      backgroundColor: isDark ? const Color(0xFF161616) : Colors.white,
      side: BorderSide(color: isDark ? const Color(0xFF333333) : const Color(0xFFE2E8F0)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      onPressed: () {
        _msgCtrl.text = prompt;
        _sendMessage();
      },
    );
  }

  // ================= SPECIAL DIGITAL PAYMENT RECEIPT BUBBLE =================
  Widget _buildSpecialReceiptBubble(String body, bool isMe) {
    final isVerified = body.contains('VERIFIED') || body.contains('POSTED');
    final primaryColor = isVerified ? const Color(0xFF059669) : const Color(0xFF1E6BFF);
    final headerBgColor = isVerified ? const Color(0xFFECFDF5) : const Color(0xFFEFF6FF);
    final borderColor = isVerified ? const Color(0xFFA7F3D0) : const Color(0xFFBFDBFE);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width * 0.85,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withValues(alpha: 0.08),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              color: headerBgColor,
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: primaryColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.receipt_long_rounded, size: 16, color: primaryColor),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      isVerified ? 'VERIFIED PAYMENT RECEIPT' : 'DIGITAL PAYMENT RECEIPT',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w900,
                        color: primaryColor,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: isVerified ? const Color(0xFF10B981) : const Color(0xFF3B82F6),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      isVerified ? 'VERIFIED' : 'PENDING',
                      style: const TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Text(
                body,
                style: const TextStyle(
                  fontSize: 12.5,
                  height: 1.45,
                  color: Color(0xFF0F172A),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= SPECIAL INTERACTIVE CITATION / VIOLATION BUBBLE =================
  Widget _buildSpecialViolationBubble(Map<String, dynamic> msg, String body) {
    final vData = msg['violation_data'] as Map<String, dynamic>?;

    final bool isRevoked = (vData != null &&
            (vData['is_revoked'] == true ||
                vData['is_revoked'] == 1 ||
                vData['is_revoked'] == '1' ||
                vData['dispute_status'] == 'approved')) ||
        body.contains('CITATION REVOKED') ||
        body.contains('Citation Revoked') ||
        body.contains('revoked Citation');

    final bool isDisputeRejected = !isRevoked &&
        ((vData != null && vData['dispute_status'] == 'rejected') ||
            body.contains('DISPUTE REJECTED'));

    final bool isDisputePending = !isRevoked &&
        !isDisputeRejected &&
        ((vData != null &&
                (vData['disputed'] == true ||
                    vData['disputed'] == 1 ||
                    vData['disputed'] == '1') &&
                vData['dispute_status'] != 'rejected') ||
            body.contains('DISPUTE SUBMITTED') ||
            body.contains('Dispute Under Review'));

    int strike = 1;
    if (vData != null && vData['strike'] != null) {
      strike = vData['strike'] is int
          ? vData['strike'] as int
          : int.tryParse(vData['strike'].toString()) ?? 1;
    } else if (body.contains('STRIKE 3') || body.contains('Strike 3')) {
      strike = 3;
    } else if (body.contains('STRIKE 2') || body.contains('Strike 2')) {
      strike = 2;
    } else if (body.contains('STRIKE 1') || body.contains('Strike 1')) {
      strike = 1;
    }

    String category = 'Lease Violation';
    if (vData != null && vData['category'] != null && vData['category'].toString().isNotEmpty) {
      category = vData['category'].toString();
    } else if (body.contains('Category:')) {
      final catPart = body.split('Category:').last.split('\n').first.trim();
      if (catPart.isNotEmpty) category = catPart;
    } else if (body.contains('·') && body.contains(')')) {
      final middle = body.split('·').last.split(')').first.trim();
      if (middle.isNotEmpty) category = middle;
    }

    int vId = 0;
    if (vData != null && vData['id'] != null) {
      vId = vData['id'] is int ? vData['id'] as int : int.tryParse(vData['id'].toString()) ?? 0;
    } else if (body.contains('Citation #')) {
      final raw = body.split('Citation #').last.split(' ').first.replaceAll(RegExp(r'[^0-9]'), '');
      vId = int.tryParse(raw) ?? 0;
    }

    final isEviction = strike >= 3 && !isRevoked;
    final isSecond = strike == 2 && !isRevoked;

    // Strict brand color palette: Midnight Navy & Electric Blue, with Emerald Green for Revoked/Cleared (NO yellow/amber)
    final Color primaryColor = isRevoked
        ? const Color(0xFF10B981) // Emerald Green for Revoked/Cleared
        : (isEviction
            ? const Color(0xFFDC2626) // Deep Red for Eviction
            : (isDisputeRejected
                ? const Color(0xFFDC2626) // Red for Rejected Dispute
                : AppColors.electricBlue)); // Electric Blue for Strike 1, 2, or Pending

    final Color headerBgColor = isRevoked
        ? const Color(0xFFECFDF5) // Soft Emerald Mint
        : (isEviction || isDisputeRejected
            ? const Color(0xFFFEF2F2)
            : const Color(0xFFEFF6FF)); // Soft Ice Blue

    final Color borderColor = isRevoked
        ? const Color(0xFFA7F3D0) // Mint Border
        : (isEviction || isDisputeRejected
            ? const Color(0xFFFCA5A5)
            : (isSecond ? const Color(0xFF93C5FD) : const Color(0xFFBFDBFE)));

    final Color badgeBg = isRevoked
        ? const Color(0xFF059669) // Emerald Badge
        : (isEviction || isDisputeRejected
            ? const Color(0xFFEF4444)
            : (isSecond ? AppColors.midnightNavy : const Color(0xFF2563EB)));

    final IconData headerIcon = isRevoked
        ? Icons.verified_rounded
        : (isDisputePending
            ? Icons.hourglass_top_rounded
            : (isEviction || isDisputeRejected
                ? Icons.gavel_rounded
                : (isSecond ? Icons.warning_amber_rounded : Icons.shield_outlined)));

    final String headerTitle = isRevoked
        ? 'Citation Dismissed • Revoked by Lessor'
        : (isDisputePending
            ? 'Dispute Under Review • Strike Paused'
            : (isDisputeRejected
                ? 'Dispute Rejected • Strike Upheld'
                : (isEviction
                    ? 'Final Notice • Eviction Proceeding'
                    : (isSecond
                        ? '2nd Notice • ₱500 Penalty Injected'
                        : 'Official Notice • Formal Warning'))));

    final String badgeText = isRevoked
        ? 'Strike Revoked · 0 Active'
        : (isDisputePending
            ? 'Dispute Pending'
            : (isDisputeRejected
                ? 'Strike $strike Upheld'
                : 'Strike $strike of 3'));

    final penaltyAmount = isRevoked
        ? '₱0.00 (Cleared)'
        : (isDisputePending
            ? 'Paused'
            : (isEviction ? '₱1,000.00' : (isSecond ? '₱500.00' : '₱0.00')));

    final String impactTitle = isRevoked
        ? 'Contractual Disciplinary Status'
        : (isDisputePending
            ? 'Dispute Review Status'
            : (isDisputeRejected
                ? 'Dispute Determination'
                : 'Contractual Disciplinary Impact'));

    String impactDescription;
    if (isRevoked) {
      String? note;
      if (vData != null &&
          vData['revocation_reason'] != null &&
          vData['revocation_reason'].toString().trim().isNotEmpty) {
        note = vData['revocation_reason'].toString().trim();
      } else if (body.contains('Explanation / Note:')) {
        note = body.split('Explanation / Note:').last.split('\n\n').first.trim();
      }
      impactDescription = (note != null && note.isNotEmpty)
          ? 'Lessor Review Note: $note. This citation has been formally revoked and permanently cleared from your active compliance record.'
          : 'This citation has been officially reviewed and revoked by the lessor. All strikes and financial penalties have been permanently cleared from your account.';
    } else if (isDisputePending) {
      impactDescription =
          'Formal dispute explanation submitted by tenant. Citation strikes and associated penalty billing are paused pending lessor review.';
    } else if (isDisputeRejected) {
      String? reason;
      if (body.contains('Decision / Reason:')) {
        reason = body.split('Decision / Reason:').last.split('\n\n').first.trim();
      }
      impactDescription = (reason != null && reason.isNotEmpty)
          ? 'Lessor decision: $reason. The violation citation has been upheld and Strike $strike is confirmed active on your lease record.'
          : 'Lessor reviewed your dispute and upheld the citation. Strike $strike is now confirmed active on your lease compliance record.';
    } else if (isEviction) {
      impactDescription =
          'Three cumulative strikes recorded. Commercial premises possession is revoked subject to immediate formal eviction under lease default terms.';
    } else if (isSecond) {
      impactDescription =
          'Second infraction recorded against this lease. An automated ₱500 penalty surcharge has been billed to your statement of account.';
    } else {
      impactDescription =
          'First formal warning citation. Acknowledgment receipt is required to verify notice delivery. Further violations escalate penalties.';
    }

    final String actionButtonText = isRevoked
        ? 'View Citation'
        : (isDisputePending ? 'View Dispute' : 'View Citation');

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: Center(
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(maxWidth: 420),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor, width: 1.2),
            boxShadow: [
              BoxShadow(
                color: primaryColor.withValues(alpha: 0.08),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Banner
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: headerBgColor,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(19),
                    topRight: Radius.circular(19),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: badgeBg,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        headerIcon,
                        color: Colors.white,
                        size: 14,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        headerTitle,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: primaryColor,
                          letterSpacing: -0.2,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        badgeText,
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Card Body
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            isRevoked
                                ? Icons.verified_outlined
                                : (category.toLowerCase().contains('rent') ||
                                        category.toLowerCase().contains('payment')
                                    ? Icons.receipt_long_rounded
                                    : Icons.warning_rounded),
                            size: 18,
                            color: primaryColor,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Offense Classification',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                category,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF0B1B3D),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                impactTitle,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF334155),
                                ),
                              ),
                              if (strike > 1 || isRevoked || isDisputePending)
                                Text(
                                  penaltyAmount,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w900,
                                    color: primaryColor,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            impactDescription,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: Color(0xFF64748B),
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),
                    const Divider(height: 1, color: Color(0xFFF1F5F9)),
                    const SizedBox(height: 10),

                    // Actions row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        InkWell(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    ViolationsScreen(lease: widget.lease),
                              ),
                            );
                          },
                          child: Row(
                            children: const [
                              Icon(
                                Icons.history_rounded,
                                size: 14,
                                color: Color(0xFF64748B),
                              ),
                              SizedBox(width: 4),
                              Text(
                                'All Records',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF475569),
                                ),
                              ),
                            ],
                          ),
                        ),
                        InkWell(
                          onTap: () async {
                            final violationMap = vData ?? {
                              'id': vId > 0 ? vId : 100 + strike,
                              'category': category,
                              'strike': strike,
                              'is_revoked': isRevoked ? 1 : 0,
                              'disputed': isDisputePending ? 1 : 0,
                              'dispute_status': isRevoked
                                  ? 'approved'
                                  : (isDisputeRejected
                                      ? 'rejected'
                                      : (isDisputePending ? 'pending' : null)),
                              'fine_amount': isRevoked
                                  ? 0.0
                                  : ((category.toLowerCase().contains('past_due') ||
                                          category.toLowerCase().contains('late') ||
                                          category.toLowerCase().contains('overdue'))
                                      ? (strike == 2 ? 500.0 : (strike >= 3 ? 1000.0 : 0.0))
                                      : (strike >= 3 ? 1000.0 : 0.0)),
                              'issued_at': msg['sent_at'] ?? 'Recently',
                              'acknowledged': 1,
                            };
                            await ViolationNoticeSheet.show(
                              context,
                              violation: violationMap,
                              isGated: false,
                            );
                            _loadData(silent: true);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: primaryColor,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: [
                                Text(
                                  actionButtonText,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 13,
                                  color: Colors.white,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ================= SPECIAL INTERACTIVE REPORT BUBBLE =================
  IconData _getReportCategoryIcon(String category) {
    final cat = category.toLowerCase();
    if (cat.contains('elect') ||
        cat.contains('light') ||
        cat.contains('power')) {
      return Icons.bolt_rounded;
    } else if (cat.contains('plumb') ||
        cat.contains('water') ||
        cat.contains('leak') ||
        cat.contains('pipe')) {
      return Icons.water_drop_rounded;
    } else if (cat.contains('comfort') ||
        cat.contains('cr') ||
        cat.contains('toilet') ||
        cat.contains('bath')) {
      return Icons.bathtub_outlined;
    } else if (cat.contains('ac') ||
        cat.contains('hvac') ||
        cat.contains('cool')) {
      return Icons.ac_unit_rounded;
    } else if (cat.contains('door') ||
        cat.contains('lock') ||
        cat.contains('key')) {
      return Icons.lock_outline_rounded;
    } else if (cat.contains('clean') ||
        cat.contains('trash') ||
        cat.contains('pest')) {
      return Icons.cleaning_services_outlined;
    }
    return Icons.build_rounded;
  }

  void _openTicketDetail(Map<String, dynamic> ticket) {
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (_) => TicketDetailScreen(ticket: ticket),
          ),
        )
        .then((_) => _loadData());
  }

  Widget _buildSpecialReportBubble(String body, bool isMe) {
    bool isCompleted = body.toLowerCase().contains('completed') ||
        _tickets.any((t) => (t['stage'] as num? ?? 0) >= 3);
    bool isApproved = !isCompleted &&
        (body.contains('Approved') ||
            body.contains('Scheduled') ||
            _tickets.any((t) => (t['stage'] as num? ?? 0) >= 2));

    String ticketNumber = '';
    if (body.contains('#SL-')) {
      ticketNumber = body.substring(
        body.indexOf('#SL-'),
        (body.indexOf('#SL-') + 9).clamp(0, body.length),
      );
    } else if (body.contains('#MT-')) {
      ticketNumber = body.substring(
        body.indexOf('#MT-'),
        (body.indexOf('#MT-') + 9).clamp(0, body.length),
      );
    }

    String description = '';
    if (body.contains('Description:')) {
      final descPart = body.split('Description:').last.split('\n').first.trim();
      if (descPart.isNotEmpty) description = descPart;
    }

    String category = '';
    if (body.contains('Category:')) {
      final catPart = body.split('Category:').last.split('\n').first.trim();
      if (catPart.isNotEmpty) category = catPart;
    }

    // Match or construct dynamic ticket object
    int? parsedId;
    final numMatch = RegExp(r'\d+').firstMatch(ticketNumber);
    if (numMatch != null) {
      parsedId = int.tryParse(numMatch.group(0)!);
    }

    Map<String, dynamic>? matchingTicket;
    if (parsedId != null && _tickets.isNotEmpty) {
      for (final t in _tickets) {
        final tid = t['id'] is int ? t['id'] : int.tryParse(t['id']?.toString() ?? '');
        if (tid != null && tid == parsedId) {
          matchingTicket = Map<String, dynamic>.from(t as Map);
          break;
        }
      }
    }

    if (matchingTicket == null && _tickets.isNotEmpty) {
      for (final t in _tickets) {
        final cat = t['category']?.toString().toLowerCase() ?? '';
        if (cat.isNotEmpty && category.toLowerCase().contains(cat)) {
          matchingTicket = Map<String, dynamic>.from(t as Map);
          break;
        }
      }
      matchingTicket ??= Map<String, dynamic>.from(_tickets.first as Map);
    }

    if (matchingTicket != null) {
      if (ticketNumber.isEmpty && matchingTicket['id'] != null) {
        ticketNumber = '#MT-${matchingTicket['id']}';
      }
      if (category.isEmpty && matchingTicket['category'] != null) {
        category = matchingTicket['category'].toString();
      }
      if (description.isEmpty &&
          (matchingTicket['description'] ?? matchingTicket['title']) != null) {
        description =
            (matchingTicket['description'] ?? matchingTicket['title']).toString();
      }
      final stage = (matchingTicket['stage'] as num?)?.toInt() ?? 0;
      if (stage >= 4) {
        isCompleted = true;
        isApproved = false;
      } else if (stage >= 2) {
        isApproved = true;
      }
    }

    if (category.isEmpty) category = 'Maintenance';
    if (description.isEmpty) description = body;

    matchingTicket ??= {
      'id': parsedId ?? 0,
      'category': category.split('•').first.trim(),
      'title': category,
      'description': description,
      'stage': isCompleted ? 4 : (isApproved ? 2 : 0),
      'priority': 'medium',
      'created_at': DateTime.now().toIso8601String(),
    };

    final catIcon = _getReportCategoryIcon(category);

    final primaryColor = isCompleted
        ? const Color(0xFF10B981) // Emerald Green
        : (isApproved
            ? const Color(0xFF1E6BFF) // Electric Blue
            : AppColors.midnightNavy); // Midnight Navy brand color

    final headerBgColor = isCompleted
        ? const Color(0xFFECFDF5)
        : (isApproved
            ? const Color(0xFFEFF6FF)
            : const Color(0xFFF1F5F9));

    final borderColor = isCompleted
        ? const Color(0xFFA7F3D0)
        : (isApproved
            ? const Color(0xFFBFDBFE)
            : const Color(0xFFCBD5E1));

    final badgeBg = isCompleted
        ? const Color(0xFF10B981)
        : (isApproved
            ? const Color(0xFF2563EB)
            : AppColors.midnightNavy);

    final headerTitle = isCompleted
        ? 'Maintenance Resolved • Work Signed Off'
        : (isApproved
            ? 'Report Approved • Maintenance Scheduled'
            : 'Maintenance Request • Pending Review');

    final statusPillText = isCompleted
        ? 'Completed'
        : (isApproved ? 'Scheduled' : 'Pending Review');

    final headerIcon = isCompleted
        ? Icons.check_rounded
        : (isApproved ? Icons.event_available_rounded : Icons.access_time_rounded);

    final scheduleDate = isCompleted
        ? 'Signed Off: Today'
        : (isApproved ? 'Scheduled: In Calendar' : 'Expected: 24–48 hrs');

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: Center(
        child: Container(
              width: double.infinity,
              constraints: const BoxConstraints(maxWidth: 420),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderColor, width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: primaryColor.withValues(alpha: 0.08),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Banner
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: headerBgColor,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(19),
                        topRight: Radius.circular(19),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: badgeBg,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            headerIcon,
                            color: Colors.white,
                            size: 14,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            headerTitle,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: primaryColor,
                              letterSpacing: -0.2,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: badgeBg,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            statusPillText,
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

              // Card Body
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            catIcon,
                            size: 18,
                            color: primaryColor,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Issue Classification',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                category,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF0B1B3D),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Maintenance Scope & Description',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF334155),
                                ),
                              ),
                              Text(
                                ticketNumber,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: Color(0xFF64748B),
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),
                    const Divider(height: 1, color: Color(0xFFF1F5F9)),
                    const SizedBox(height: 10),

                    // Actions row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.calendar_month_rounded,
                              size: 14,
                              color: primaryColor,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              scheduleDate,
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF475569),
                              ),
                            ),
                          ],
                        ),
                        InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () => _openTicketDetail(matchingTicket!),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: primaryColor,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: [
                                Text(
                                  isCompleted ? 'View Ticket' : 'View Progress',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 13,
                                  color: Colors.white,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSpecialRestructuringBubble(String body, bool isMe) {
    final isRevoked = body.contains('Revoked') || body.contains('canceled');

    String plan = 'Payment Plan';
    if (body.contains('Plan:')) {
      plan = body.split('Plan:').last.split('\n').first.trim();
    }

    String reason = 'Cash flow delay';
    if (body.contains('Reason:')) {
      final reasonPart = body.split('Reason:').last.split('\n').first.trim();
      if (reasonPart.isNotEmpty) reason = reasonPart;
    }

    String? note;
    if (body.contains('Note:')) {
      final notePart = body
          .split('Note:')
          .last
          .split('\n')
          .first
          .trim()
          .replaceAll('"', '');
      if (notePart.isNotEmpty) note = notePart;
    }

    List<String> scheduleItems = [];
    if (body.contains('Schedule:')) {
      final afterSched = body.split('Schedule:').last;
      final lines = afterSched.split('\n');
      for (final l in lines) {
        final trimmed = l.trim();
        if (trimmed.startsWith('•') || trimmed.startsWith('-')) {
          scheduleItems.add(trimmed);
        } else if (trimmed.startsWith('Status:')) {
          break;
        }
      }
    }

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: Center(
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(maxWidth: 420),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isRevoked
                  ? const Color(0xFFFCA5A5)
                  : const Color(0xFF1E6BFF).withValues(alpha: 0.3),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0B1B3D).withValues(alpha: 0.06),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Banner
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: isRevoked
                      ? const Color(0xFFFEF2F2)
                      : const Color(0xFFEFF6FF),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: isRevoked
                            ? const Color(0xFFDC2626)
                            : const Color(0xFF1E6BFF),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isRevoked
                            ? Icons.history_toggle_off_rounded
                            : Icons.handshake_rounded,
                        color: Colors.white,
                        size: 14,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        isRevoked
                            ? 'Restructuring Request Revoked'
                            : 'Payment Restructuring Proposal',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: isRevoked
                              ? const Color(0xFF991B1B)
                              : const Color(0xFF1E3A8A),
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: isRevoked
                            ? const Color(0xFFFEE2E2)
                            : const Color(0xFFDBEAFE),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        isRevoked ? 'REVOKED' : '48H COOLING-OFF',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          color: isRevoked
                              ? const Color(0xFFDC2626)
                              : const Color(0xFF1E40AF),
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Content Body
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!isRevoked) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              plan,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF0B1B3D),
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'Concession Request',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.assignment_outlined,
                            size: 14,
                            color: Color(0xFF64748B),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Reason: $reason',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF475569),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (note != null && note.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.format_quote_rounded,
                                size: 14,
                                color: Color(0xFF1E6BFF),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  '"$note"',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontStyle: FontStyle.italic,
                                    color: Color(0xFF1E293B),
                                    fontWeight: FontWeight.w500,
                                    height: 1.35,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      if (scheduleItems.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: scheduleItems.map((item) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 2,
                                ),
                                child: Text(
                                  item,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF0B1B3D),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ] else ...[
                      const Text(
                        'This restructuring request has been cancelled by the tenant within the 48-hour cooling-off window. The regular lease payment schedule remains active.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF64748B),
                          height: 1.4,
                        ),
                      ),
                    ],

                    const SizedBox(height: 12),
                    const Divider(height: 1, color: Color(0xFFF1F5F9)),
                    const SizedBox(height: 10),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: const [
                            Icon(
                              Icons.shield_outlined,
                              size: 13,
                              color: Color(0xFF10B981),
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Audited Proposal',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF334155),
                              ),
                            ),
                          ],
                        ),
                        // Action: View in Schedule (Restructure)
                        InkWell(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => ScheduleScreen(lease: widget.lease),
                              ),
                            );
                            widget.onNavigateTab?.call(1);
                          },
                          child: Row(
                            children: const [
                              Text(
                                'View in Schedule',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF1E6BFF),
                                ),
                              ),
                              SizedBox(width: 3),
                              Icon(
                                Icons.arrow_forward_rounded,
                                size: 13,
                                color: Color(0xFF1E6BFF),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  DateTime? _parseDateFlexible(dynamic input) {
    if (input == null) return null;
    if (input is DateTime) return input;
    final str = input.toString().trim();
    if (str.isEmpty) return null;
    final iso = DateTime.tryParse(str.split('T').first);
    if (iso != null) return iso;
    final months = {
      'jan': 1, 'feb': 2, 'mar': 3, 'apr': 4, 'may': 5, 'jun': 6,
      'jul': 7, 'aug': 8, 'sep': 9, 'oct': 10, 'nov': 11, 'dec': 12,
    };
    final cleaned = str.replaceAll(',', '');
    final parts = cleaned.split(RegExp(r'\s+'));
    if (parts.length >= 3) {
      final mKey = parts[0].toLowerCase().substring(0, 3);
      final m = months[mKey];
      final d = int.tryParse(parts[1]);
      final y = int.tryParse(parts[2]);
      if (m != null && d != null && y != null) {
        return DateTime(y, m, d);
      }
    }
    return null;
  }

  Widget _buildSpecialMoveInScheduleBubble(String body, bool isMe) {
    final isConfirmed = body.contains('CONFIRMED') || body.contains('APPROVED');
    final Color primaryColor = isConfirmed ? const Color(0xFF10B981) : AppColors.electricBlue;
    final Color headerBgColor = isConfirmed ? const Color(0xFFECFDF5) : const Color(0xFFEFF6FF);
    final Color borderColor = isConfirmed ? const Color(0xFFA7F3D0) : const Color(0xFFBFDBFE);
    final Color badgeBg = isConfirmed ? const Color(0xFF059669) : AppColors.electricBlue;
    final String headerTitle = isConfirmed
        ? 'Move-In Schedule • Turnover Confirmed'
        : 'Target Move-In Schedule • Proposed';
    final String statusPillText = isConfirmed ? 'Confirmed' : 'Target Date';
    final IconData headerIcon = isConfirmed ? Icons.event_available_rounded : Icons.calendar_month_rounded;

    String dateStr = 'Scheduled in Lease';
    if (body.contains('Scheduled Turnover Date:')) {
      dateStr = body.split('Scheduled Turnover Date:').last.split('\n').first.trim();
    } else if (body.contains('Target Move-In Date:')) {
      dateStr = body.split('Target Move-In Date:').last.split('\n').first.trim();
    }

    String propertyName = '';
    if (body.contains('Commercial Space:')) {
      propertyName = body.split('Commercial Space:').last.split('\n').first.trim();
    }

    String businessName = '';
    if (body.contains('Business Name:')) {
      businessName = body.split('Business Name:').last.split('\n').first.trim();
    }

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: Center(
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(maxWidth: 420),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor, width: 1.2),
            boxShadow: [
              BoxShadow(
                color: primaryColor.withValues(alpha: 0.08),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Banner
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: headerBgColor,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(19),
                    topRight: Radius.circular(19),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: badgeBg,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(headerIcon, color: Colors.white, size: 14),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        headerTitle,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: primaryColor,
                          letterSpacing: -0.2,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        statusPillText,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Card Body
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      businessName.isNotEmpty ? businessName : 'Commercial Tenancy Turnover',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.midnightNavy,
                        letterSpacing: -0.2,
                      ),
                    ),
                    if (propertyName.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(Icons.storefront_rounded, size: 13, color: AppColors.ink500),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              propertyName,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.ink700,
                                fontWeight: FontWeight.w500,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 14),

                    // Highlight Date Box
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: headerBgColor,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: borderColor),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: borderColor),
                            ),
                            child: Icon(Icons.calendar_today_rounded, size: 22, color: primaryColor),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Space Turnover / Move-In Date',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.ink500,
                                    letterSpacing: 0.2,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  dateStr,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w900,
                                    color: primaryColor,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Target commercial premises handover and key turnover date. Lessor and tenant will coordinate physical unit inspection and fit-out turnover on this date.',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: AppColors.ink700,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Action Footer: View in Schedule
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: const [
                            Icon(Icons.schedule_rounded, size: 13, color: AppColors.ink500),
                            SizedBox(width: 4),
                            Text(
                              'Platform Schedule Item',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.ink700,
                              ),
                            ),
                          ],
                        ),
                        // Action: View in Schedule (Move-In)
                        InkWell(
                          onTap: () {
                            final parsedDt = _parseDateFlexible(dateStr);
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => ScheduleScreen(
                                  lease: widget.lease,
                                  initialDate: parsedDt,
                                ),
                              ),
                            );
                            widget.onNavigateTab?.call(1);
                          },
                          child: Row(
                            children: const [
                              Text(
                                'View in Schedule',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF1E6BFF),
                                ),
                              ),
                              SizedBox(width: 3),
                              Icon(
                                Icons.arrow_forward_rounded,
                                size: 13,
                                color: Color(0xFF1E6BFF),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ================= SPECIAL LIVE-PROGRESS SRF BUBBLE =================
  Widget _buildSpecialSrfBubble(String body, bool isMe) {
    // Match live SRF record by SRF-XXXX reference so progress updates in-place
    String srfRef = '';
    final refMatch = RegExp(r'SRF-\d+').firstMatch(body);
    if (refMatch != null) {
      srfRef = refMatch.group(0) ?? '';
    }

    Map<String, dynamic>? liveSrf;
    if (srfRef.isNotEmpty && _srfRequests.isNotEmpty) {
      for (final s in _srfRequests) {
        if ((s['srf_ref'] ?? '').toString() == srfRef) {
          liveSrf = s;
          break;
        }
      }
    }
    liveSrf ??= _srfRequests.isNotEmpty ? _srfRequests.first : null;

    String status = (liveSrf?['status'] ?? '').toString().toLowerCase();
    if (status.isEmpty) {
      final upper = body.toUpperCase();
      if (upper.contains('DECLINED')) {
        status = 'declined';
      } else if (upper.contains('APPROVED') || upper.contains('SIGNED SRF COPY')) {
        status = 'approved';
      } else {
        status = 'pending';
      }
    }

    final bool hasSignedCopy = liveSrf != null
        ? (liveSrf['has_signed_srf'] == true ||
            (liveSrf['signed_srf_url']?.toString().trim().isNotEmpty ?? false))
        : body.toUpperCase().contains('SIGNED SRF COPY');
    final bool isApproved = status == 'approved';
    final bool isDeclined = status == 'declined';

    final String requestType = (liveSrf?['request_type'] ?? '').toString().trim().isNotEmpty
        ? liveSrf!['request_type'].toString().trim()
        : 'Security Request Form';
    final String purpose = (liveSrf?['purpose_description'] ?? '').toString().trim().isNotEmpty
        ? liveSrf!['purpose_description'].toString().trim()
        : body;
    final String reqDateRaw = (liveSrf?['requested_date'] ?? '').toString().trim();
    final String timeDur = (liveSrf?['time_duration'] ?? '').toString().trim();
    final String remarks = (liveSrf?['lessor_remarks'] ?? '').toString().trim();
    if (srfRef.isEmpty && liveSrf?['srf_ref'] != null) {
      srfRef = liveSrf!['srf_ref'].toString();
    }

    final Color primaryColor = isDeclined
        ? const Color(0xFFDC2626)
        : (hasSignedCopy
            ? const Color(0xFF10B981)
            : (isApproved ? const Color(0xFF1E6BFF) : AppColors.midnightNavy));
    final Color headerBgColor = isDeclined
        ? const Color(0xFFFEF2F2)
        : (hasSignedCopy
            ? const Color(0xFFECFDF5)
            : (isApproved ? const Color(0xFFEFF6FF) : const Color(0xFFF1F5F9)));
    final Color borderColor = isDeclined
        ? const Color(0xFFFECACA)
        : (hasSignedCopy
            ? const Color(0xFFA7F3D0)
            : (isApproved ? const Color(0xFFBFDBFE) : const Color(0xFFCBD5E1)));
    final Color badgeBg = isDeclined
        ? const Color(0xFFDC2626)
        : (hasSignedCopy
            ? const Color(0xFF10B981)
            : (isApproved ? const Color(0xFF2563EB) : AppColors.midnightNavy));

    final String headerTitle = isDeclined
        ? 'Security Request • Declined'
        : (hasSignedCopy
            ? 'Security Request • Signed Copy on File'
            : (isApproved
                ? 'Security Request • Approved'
                : 'Security Request • Pending Review'));
    final String statusPillText = isDeclined
        ? 'Declined'
        : (hasSignedCopy
            ? 'Signed Copy'
            : (isApproved ? 'Approved' : 'Pending'));
    final IconData headerIcon = isDeclined
        ? Icons.cancel_rounded
        : (hasSignedCopy
            ? Icons.verified_rounded
            : (isApproved ? Icons.check_rounded : Icons.security_rounded));

    final int completedStep = isDeclined ? 1 : (hasSignedCopy ? 3 : (isApproved ? 2 : 1));
    final List<String> stepLabels = isDeclined
        ? ['Submitted', 'Declined']
        : ['Submitted', 'Approved', 'Signed Copy'];

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: Center(
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(maxWidth: 420),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor, width: 1.2),
            boxShadow: [
              BoxShadow(
                color: primaryColor.withValues(alpha: 0.08),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Banner
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: headerBgColor,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(19),
                    topRight: Radius.circular(19),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(color: badgeBg, shape: BoxShape.circle),
                      child: Icon(headerIcon, color: Colors.white, size: 14),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        headerTitle,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: primaryColor,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        statusPillText,
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Card Body
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(Icons.shield_outlined, size: 18, color: primaryColor),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Security Service Type',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                requestType,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF0B1B3D),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Inline Live Progress Steps inside the same bubble
                    _buildBubbleProgressSteps(
                      steps: stepLabels,
                      completedCount: isDeclined ? 2 : completedStep,
                      activeColor: primaryColor,
                    ),
                    const SizedBox(height: 12),

                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Request Details & Scope',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF334155),
                                ),
                              ),
                              if (srfRef.isNotEmpty)
                                Text(
                                  srfRef,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF64748B),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            purpose,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: Color(0xFF64748B),
                              height: 1.4,
                            ),
                          ),
                          if (remarks.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              'Remarks: $remarks',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: primaryColor,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),
                    const Divider(height: 1, color: Color(0xFFF1F5F9)),
                    const SizedBox(height: 10),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Row(
                            children: [
                              Icon(Icons.calendar_month_rounded, size: 14, color: primaryColor),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  reqDateRaw.isNotEmpty
                                      ? '$reqDateRaw${timeDur.isNotEmpty ? ' · $timeDur' : ''}'
                                      : 'Pending schedule',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF475569),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () async {
                            await Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => SrfScreen(
                                  lease: widget.lease ?? {'tenant_id': _currentTenantId},
                                ),
                              ),
                            );
                            if (mounted) _loadData(silent: true);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: primaryColor,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Row(
                              children: [
                                Text(
                                  'View SRF',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(width: 4),
                                Icon(Icons.arrow_forward_rounded, size: 13, color: Colors.white),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ================= SPECIAL LIVE-PROGRESS MUTUAL NDA BUBBLE =================
  Widget _buildSpecialNdaBubble(String body, bool isMe) {
    final ndaMap = (_contractInfo?['nda'] is Map)
        ? Map<String, dynamic>.from(_contractInfo!['nda'] as Map)
        : <String, dynamic>{};

    final String signedUrl = (_contractInfo?['signed_nda_url'] ??
            ndaMap['signed_nda_url'] ??
            '')
        .toString()
        .trim();
    final bool hasSignedCopy = _contractInfo?['has_signed_nda'] == true ||
        signedUrl.isNotEmpty ||
        body.toUpperCase().contains('SIGNED NDA COPY ON FILE');
    final bool lessorAgreed = hasSignedCopy ||
        ndaMap['lessor_agreed'] == true ||
        body.toUpperCase().contains('EXECUTED BY LESSOR');

    final String propName = (_contractInfo?['property_name'] ??
            widget.lease?['property_name'] ??
            'Commercial Property')
        .toString();

    final Color primaryColor = hasSignedCopy
        ? const Color(0xFF10B981)
        : (lessorAgreed ? const Color(0xFF1E6BFF) : AppColors.midnightNavy);
    final Color headerBgColor = hasSignedCopy
        ? const Color(0xFFECFDF5)
        : (lessorAgreed ? const Color(0xFFEFF6FF) : const Color(0xFFF1F5F9));
    final Color borderColor = hasSignedCopy
        ? const Color(0xFFA7F3D0)
        : (lessorAgreed ? const Color(0xFFBFDBFE) : const Color(0xFFCBD5E1));
    final Color badgeBg = hasSignedCopy
        ? const Color(0xFF10B981)
        : (lessorAgreed ? const Color(0xFF2563EB) : AppColors.midnightNavy);

    final String headerTitle = hasSignedCopy
        ? 'Mutual NDA • Signed NDA Copy on File'
        : (lessorAgreed
            ? 'Mutual NDA • Digital NDA Copy'
            : 'Mutual NDA • Pending Lessor');
    final String statusPillText = hasSignedCopy
        ? 'On File'
        : (lessorAgreed ? 'Digital Copy' : 'Pending');
    final IconData headerIcon = hasSignedCopy
        ? Icons.verified_rounded
        : (lessorAgreed ? Icons.verified_user_rounded : Icons.schedule_rounded);

    final int completedStep = hasSignedCopy ? 3 : (lessorAgreed ? 2 : 1);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: Center(
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(maxWidth: 420),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor, width: 1.2),
            boxShadow: [
              BoxShadow(
                color: primaryColor.withValues(alpha: 0.08),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Banner
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: headerBgColor,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(19),
                    topRight: Radius.circular(19),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(color: badgeBg, shape: BoxShape.circle),
                      child: Icon(headerIcon, color: Colors.white, size: 14),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        headerTitle,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: primaryColor,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        statusPillText,
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Card Body
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(Icons.lock_outline_rounded, size: 18, color: primaryColor),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Non-Disclosure Agreement (RA 10173)',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                propName,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF0B1B3D),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Inline Live Progress Steps inside the same bubble
                    _buildBubbleProgressSteps(
                      steps: const ['Lessee Agreed', 'Lessor Agreed', 'Signed Copy'],
                      completedCount: completedStep,
                      activeColor: primaryColor,
                    ),
                    const SizedBox(height: 12),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Text(
                        hasSignedCopy
                            ? 'Your lessor has uploaded the Signed NDA Copy on File. Your verification documents and commercial lease terms remain protected under the Mutual NDA and RA 10173.'
                            : 'Digitally approved via Pwestora. Your verification documents and commercial lease terms are protected under the Mutual NDA and RA 10173 (Data Privacy Act).',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: Color(0xFF475569),
                          height: 1.45,
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),
                    const Divider(height: 1, color: Color(0xFFF1F5F9)),
                    const SizedBox(height: 10),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.verified_user_outlined, size: 14, color: primaryColor),
                            const SizedBox(width: 5),
                            Text(
                              hasSignedCopy ? 'Signed NDA Copy' : 'Digital NDA Copy',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF475569),
                              ),
                            ),
                          ],
                        ),
                        InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () async {
                            await Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => NdaScreen(
                                  lease: widget.lease ?? {'tenant_id': _currentTenantId},
                                ),
                              ),
                            );
                            if (mounted) _loadData(silent: true);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: primaryColor,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Row(
                              children: [
                                Text(
                                  'View NDA',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(width: 4),
                                Icon(Icons.arrow_forward_rounded, size: 13, color: Colors.white),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBubbleProgressSteps({
    required List<String> steps,
    required int completedCount,
    required Color activeColor,
  }) {
    return Row(
      children: [
        for (int i = 0; i < steps.length; i++) ...[
          Expanded(
            child: Column(
              children: [
                Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color: i < completedCount ? activeColor : const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  steps[i],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: i < completedCount ? FontWeight.w800 : FontWeight.w600,
                    color: i < completedCount ? activeColor : const Color(0xFF94A3B8),
                  ),
                ),
              ],
            ),
          ),
          if (i < steps.length - 1) const SizedBox(width: 6),
        ],
      ],
    );
  }

  // Standard chat bubble (iOS/Messenger style with Pwestora colors)
  Widget _buildStandardMessageBubble(String body, bool isMe, {String? noticeType}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isContractNotice = noticeType == 'Contract Notice' ||
        noticeType == 'Contract Revision Notice' ||
        body.contains('OFFICIAL NOTICE: LEASE CONTRACT FINALIZED') ||
        body.contains('NOTICE: CONTRACT REVISION');

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: isMe
              ? const Color(0xFF1E6BFF)
              : (isDark ? const Color(0xFF1C1C1E) : const Color(0xFFE9EEF5)),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(19),
            topRight: const Radius.circular(19),
            bottomLeft: Radius.circular(isMe ? 19 : 5),
            bottomRight: Radius.circular(isMe ? 5 : 19),
          ),
          border: isMe
              ? null
              : Border.all(
                  color: isDark ? const Color(0xFF2C2C2E) : const Color(0xFFE2E8F0),
                  width: 0.6,
                ),
        ),
        child: Column(
          crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(
              body,
              style: TextStyle(
                fontSize: 14,
                height: 1.35,
                color: isMe
                    ? Colors.white
                    : (isDark ? Colors.white : const Color(0xFF0B1B3D)),
                fontWeight: FontWeight.w500,
              ),
            ),
            if (!isMe && isContractNotice) ...[
              const SizedBox(height: 10),
              InkWell(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => LeaseContractScreen(
                        lease: {'tenant_id': _currentTenantId},
                        onLeaseMayHaveChanged: () => _loadData(silent: true),
                      ),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF2A2A2E) : Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isDark ? const Color(0xFF3E3E42) : const Color(0xFFCBD5E1),
                      width: 0.8,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.description_outlined,
                        size: 15,
                        color: isDark ? const Color(0xFF60A5FA) : const Color(0xFF1E6BFF),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Open Lease Agreement',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: isDark ? const Color(0xFF60A5FA) : const Color(0xFF1E6BFF),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 13,
                        color: isDark ? const Color(0xFF60A5FA) : const Color(0xFF1E6BFF),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // Messenger-style timestamp formatter
  String _formatMessengerTimestamp(String? rawSentAt, bool isMe) {
    if (rawSentAt == null || rawSentAt.isEmpty) {
      return isMe ? 'Sent just now • Delivered' : 'Just now';
    }
    DateTime? dt;
    try {
      dt = DateTime.parse(rawSentAt);
    } catch (_) {
      dt = DateTime.now();
    }
    final localDt = dt.toLocal();
    final now = DateTime.now();

    final isToday =
        localDt.year == now.year &&
        localDt.month == now.month &&
        localDt.day == now.day;

    final hour = localDt.hour > 12
        ? localDt.hour - 12
        : (localDt.hour == 0 ? 12 : localDt.hour);
    final minute = localDt.minute.toString().padLeft(2, '0');
    final ampm = localDt.hour >= 12 ? 'PM' : 'AM';
    final timeStr = '$hour:$minute $ampm';

    final deliveredSuffix = isMe ? ' • Delivered' : '';

    if (isToday) {
      return '$timeStr$deliveredSuffix';
    }

    final diffDays = now.difference(localDt).inDays;
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final dayName = days[localDt.weekday - 1];

    if (diffDays <= 6) {
      return '$dayName at $timeStr$deliveredSuffix';
    }

    const months = [
      'JAN',
      'FEB',
      'MAR',
      'APR',
      'MAY',
      'JUN',
      'JUL',
      'AUG',
      'SEP',
      'OCT',
      'NOV',
      'DEC',
    ];
    final monthStr = months[localDt.month - 1];
    return '$monthStr ${localDt.day} AT $timeStr$deliveredSuffix';
  }
}
