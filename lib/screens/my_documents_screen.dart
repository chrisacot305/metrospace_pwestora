import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../theme.dart';
import '../services/api_service.dart';
import '../widgets/app_error_view.dart';

class _LibraryDoc {
  final String? path;
  final String? url;
  final Uint8List? bytes;
  final String filename;

  const _LibraryDoc.remote({
    required this.path,
    required this.url,
    required this.filename,
  }) : bytes = null;

  const _LibraryDoc.local({
    required this.bytes,
    required this.filename,
  })  : path = null,
        url = null;

  bool get isLocal => bytes != null;
}

class MyDocumentsScreen extends StatefulWidget {
  final Map<String, dynamic>? lease;
  const MyDocumentsScreen({super.key, this.lease});

  @override
  State<MyDocumentsScreen> createState() => _MyDocumentsScreenState();
}

class _MyDocumentsScreenState extends State<MyDocumentsScreen> {
  static const int _maxPerCategory = 10;

  static const List<Map<String, dynamic>> _docFields = [
    {
      'key': 'valid_id',
      'title': 'Valid Government ID',
      'icon': Icons.badge_outlined,
    },
    {
      'key': 'sec_dti',
      'title': 'DTI / SEC Registration',
      'icon': Icons.assignment_outlined,
    },
    {
      'key': 'business_permit',
      'title': "Mayor's / Business Permit",
      'icon': Icons.verified_outlined,
    },
    {
      'key': 'bir_cert',
      'title': 'BIR Registration (Form 2303)',
      'icon': Icons.receipt_long_outlined,
    },
  ];

  bool _loading = true;
  Object? _error;
  bool _hasActiveOrPending = false;
  bool _saving = false;
  bool _showEmptyError = false;

  Map<String, List<String>> _originalPaths = {};
  Map<String, List<_LibraryDoc>> _draftDocs = {};

  int? get _tenantId {
    final l = widget.lease;
    if (l == null || l['is_approved_application'] == true) return null;
    final raw = l['tenant_id'] ?? l['id'];
    if (raw is int && raw > 0) return raw;
    final parsed = int.tryParse(raw?.toString() ?? '');
    return (parsed != null && parsed > 0) ? parsed : null;
  }

  String get _scopeSubtitle {
    final l = widget.lease;
    if (l != null) {
      final biz = (l['business_name'] ?? '').toString().trim();
      final prop = (l['property_name'] ?? '').toString().trim();
      final label = [biz, prop].where((s) => s.isNotEmpty).join(' • ');
      if (label.isNotEmpty) {
        return 'Documents for $label. Add or remove files, then tap Update Documents to save and notify your lessor.';
      }
    }
    return 'Add or remove verification files, then tap Update Documents to save and sync.';
  }

  @override
  void initState() {
    super.initState();
    _loadDocuments();
  }

  void _applyResponse(Map<String, dynamic> data) {
    final rawDocs = (data['documents'] as Map?) ?? {};
    final orig = <String, List<String>>{};
    final draft = <String, List<_LibraryDoc>>{};

    for (final f in _docFields) {
      final key = f['key'] as String;
      final list = rawDocs[key];
      final paths = <String>[];
      final items = <_LibraryDoc>[];
      if (list is List) {
        for (final entry in list) {
          if (entry is! Map) continue;
          final p = (entry['path'] ?? '').toString();
          final u = (entry['url'] ?? '').toString();
          final fn = (entry['filename'] ?? '$key.jpg').toString();
          if (p.isNotEmpty) {
            paths.add(p);
            items.add(_LibraryDoc.remote(path: p, url: u, filename: fn));
          }
        }
      }
      orig[key] = paths;
      draft[key] = items;
    }

    _hasActiveOrPending = data['has_active_or_pending'] == true;
    _originalPaths = orig;
    _draftDocs = draft;
    _showEmptyError = false;
  }

  Future<void> _loadDocuments() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await ApiService.fetchProfileDocuments(tenantId: _tenantId);
      if (!mounted) return;
      setState(() {
        _applyResponse(data);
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

  List<_LibraryDoc> _docsFor(String key) => _draftDocs[key] ?? const [];

  bool _isKeyChanged(String key) {
    final draft = _docsFor(key);
    if (draft.any((d) => d.isLocal)) return true;
    final orig = _originalPaths[key] ?? const [];
    if (draft.length != orig.length) return true;
    for (int i = 0; i < draft.length; i++) {
      if (draft[i].path != orig[i]) return true;
    }
    return false;
  }

  List<String> get _changedKeys =>
      _docFields.map((f) => f['key'] as String).where(_isKeyChanged).toList();

  bool get _hasUnsavedChanges => _changedKeys.isNotEmpty;

  String _docTitleFor(String key) {
    for (final f in _docFields) {
      if (f['key'] == key) return f['title'] as String;
    }
    return 'Document';
  }

  String _formattedToday() {
    final now = DateTime.now();
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[now.month - 1]} ${now.day}, ${now.year}';
  }

  void _showSnack(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(fontWeight: FontWeight.w600)),
        backgroundColor: isError ? AppColors.error : AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<void> _pickLocalImages(String key, ImageSource source) async {
    try {
      final current = List<_LibraryDoc>.from(_docsFor(key));
      final remaining = _maxPerCategory - current.length;
      if (remaining <= 0) {
        _showSnack('Maximum $_maxPerCategory files allowed per document.');
        return;
      }

      final picker = ImagePicker();
      final List<XFile> picked;
      if (source == ImageSource.gallery) {
        picked = await picker.pickMultiImage(imageQuality: 85);
      } else {
        final single = await picker.pickImage(source: source, imageQuality: 85);
        picked = single != null ? [single] : const [];
      }
      if (picked.isEmpty) return;

      final added = <_LibraryDoc>[];
      for (int i = 0; i < picked.length && i < remaining; i++) {
        final f = picked[i];
        final bytes = await f.readAsBytes();
        added.add(
          _LibraryDoc.local(
            bytes: bytes,
            filename: f.name.isNotEmpty ? f.name : '${key}_${current.length + i + 1}.jpg',
          ),
        );
      }

      if (!mounted) return;
      setState(() {
        _draftDocs[key] = [...current, ...added];
      });
      HapticFeedback.selectionClick();

      if (picked.length > remaining) {
        _showSnack('Added $remaining image(s). Maximum $_maxPerCategory per document.');
      }
    } catch (e) {
      _showSnack('Could not attach image: $e', isError: true);
    }
  }

  void _removeLocalAt(String key, int index) {
    final updated = List<_LibraryDoc>.from(_docsFor(key));
    if (index < 0 || index >= updated.length) return;
    updated.removeAt(index);
    setState(() {
      _draftDocs[key] = updated;
    });
    HapticFeedback.lightImpact();
  }

  Future<void> _confirmAndSaveBatch() async {
    final changed = _changedKeys;
    if (changed.isEmpty || _saving) return;

    // Require at least 1 image for any modified category when active/pending
    if (_hasActiveOrPending) {
      final emptyChanged = changed.where((k) => _docsFor(k).isEmpty).toList();
      if (emptyChanged.isNotEmpty) {
        setState(() => _showEmptyError = true);
        final names = emptyChanged.map(_docTitleFor).join(', ');
        _showSnack(
          'At least 1 image is required before updating: $names',
          isError: true,
        );
        return;
      }
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? AppColors.navyCard : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          'Update Verification Documents?',
          style: TextStyle(
            fontSize: 16.5,
            fontWeight: FontWeight.w800,
            color: isDark ? Colors.white : AppColors.ink900,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Are you sure you want to save your updates to the following document(s)? Your lessor will receive one consolidated notification in chat.',
              style: TextStyle(
                fontSize: 12.5,
                color: isDark ? AppColors.ink300 : AppColors.ink500,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            ...changed.map((k) {
              final count = _docsFor(k).length;
              return Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '• ${_docTitleFor(k)} ($count ${count == 1 ? 'file' : 'files'})',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : AppColors.ink900,
                  ),
                ),
              );
            }),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              'Cancel',
              style: TextStyle(
                color: isDark ? AppColors.ink300 : AppColors.ink500,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: isDark ? AppColors.electricBlue : AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text(
              'Confirm Update',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _saving = true);
    try {
      final keptPaths = <String, List<String>>{};
      final newFiles = <String, List<Map<String, dynamic>>>{};

      for (final key in changed) {
        final list = _docsFor(key);
        keptPaths[key] = list
            .where((d) => !d.isLocal && d.path != null)
            .map((d) => d.path!)
            .toList();
        newFiles[key] = list
            .where((d) => d.isLocal && d.bytes != null)
            .map((d) => {
                  'bytes': d.bytes!,
                  'filename': d.filename,
                })
            .toList();
      }

      final data = await ApiService.batchUpdateProfileDocuments(
        tenantId: _tenantId,
        changedTypes: changed,
        keptPaths: keptPaths,
        newFiles: newFiles,
      );

      if (!mounted) return;
      setState(() {
        _applyResponse(data);
        _saving = false;
      });
      HapticFeedback.mediumImpact();
      _showSnack('Documents updated on ${_formattedToday()}. Your lessor has been notified.');
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      _showSnack(ApiService.errorMessage(e), isError: true);
    }
  }

  Future<bool> _confirmDiscardIfNeeded() async {
    if (!_hasUnsavedChanges) return true;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final discard = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? AppColors.navyCard : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          'Discard Unsaved Changes?',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: isDark ? Colors.white : AppColors.ink900,
          ),
        ),
        content: Text(
          'You have unsaved document updates. Leave without saving?',
          style: TextStyle(
            fontSize: 12.5,
            color: isDark ? AppColors.ink300 : AppColors.ink500,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Stay'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    return discard == true;
  }

  void _showPickOptions(String key, String title) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? AppColors.navyCard : AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Add $title',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : AppColors.ink900,
                ),
              ),
              const SizedBox(height: 14),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.camera_alt_outlined, color: AppColors.electricBlue),
                title: Text(
                  'Take Photo with Camera',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: isDark ? Colors.white : AppColors.ink900,
                  ),
                ),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _pickLocalImages(key, ImageSource.camera);
                },
              ),
              Divider(height: 1, color: isDark ? AppColors.navyBorder : AppColors.border),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.photo_library_outlined, color: AppColors.electricBlue),
                title: Text(
                  'Choose from Gallery (Multiple)',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: isDark ? Colors.white : AppColors.ink900,
                  ),
                ),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _pickLocalImages(key, ImageSource.gallery);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDocImage(_LibraryDoc doc, {BoxFit fit = BoxFit.cover, double? width, double? height}) {
    if (doc.isLocal && doc.bytes != null) {
      return Image.memory(doc.bytes!, fit: fit, width: width, height: height);
    }
    return Image.network(
      doc.url ?? '',
      fit: fit,
      width: width,
      height: height,
      errorBuilder: (_, _, _) => Container(
        width: width,
        height: height,
        color: AppColors.bg,
        child: const Icon(Icons.description_outlined, color: AppColors.ink400, size: 22),
      ),
    );
  }

  void _showFullPreview(_LibraryDoc doc) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: const EdgeInsets.all(16),
        child: Stack(
          children: [
            InteractiveViewer(
              child: Center(
                child: _buildDocImage(doc, fit: BoxFit.contain),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: IconButton(
                onPressed: () => Navigator.of(ctx).pop(),
                icon: const Icon(Icons.close_rounded, color: Colors.white),
                style: IconButton.styleFrom(backgroundColor: Colors.black54),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showGallerySheet(String key, String title) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.navyCard : AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (sheetCtx, setSheetState) {
          final docs = _docsFor(key);
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 38,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.white24 : Colors.black12,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '$title (${docs.length})',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: isDark ? Colors.white : AppColors.ink900,
                          ),
                        ),
                      ),
                      if (docs.length < _maxPerCategory)
                        TextButton.icon(
                          onPressed: () {
                            Navigator.of(sheetCtx).pop();
                            _showPickOptions(key, title);
                          },
                          icon: const Icon(Icons.add_photo_alternate_outlined, size: 17),
                          label: const Text('Add', style: TextStyle(fontWeight: FontWeight.w700)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (docs.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Center(
                        child: Text(
                          'No files attached.',
                          style: TextStyle(
                            fontSize: 13,
                            color: isDark ? AppColors.ink400 : AppColors.ink500,
                          ),
                        ),
                      ),
                    )
                  else
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: MediaQuery.of(sheetCtx).size.height * 0.48,
                      ),
                      child: GridView.builder(
                        shrinkWrap: true,
                        itemCount: docs.length,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                        ),
                        itemBuilder: (_, idx) {
                          final doc = docs[idx];
                          return Stack(
                            fit: StackFit.expand,
                            children: [
                              GestureDetector(
                                onTap: () => _showFullPreview(doc),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: _buildDocImage(doc),
                                ),
                              ),
                              Positioned(
                                top: 4,
                                right: 4,
                                child: GestureDetector(
                                  onTap: () {
                                    _removeLocalAt(key, idx);
                                    setSheetState(() {});
                                  },
                                  child: Container(
                                    width: 22,
                                    height: 22,
                                    decoration: const BoxDecoration(
                                      color: Colors.black87,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.close_rounded,
                                      color: Colors.white,
                                      size: 14,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scaffoldBg = isDark ? const Color(0xFF000000) : AppColors.bg;
    final cardColor = isDark ? const Color(0xFF121212) : AppColors.surface;
    final borderColor = isDark ? const Color(0xFF262626) : AppColors.border;
    final hasChanges = _hasUnsavedChanges;

    return PopScope(
      canPop: !hasChanges && !_saving,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop || _saving) return;
        final shouldPop = await _confirmDiscardIfNeeded();
        if (shouldPop && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: scaffoldBg,
        appBar: AppBar(
          backgroundColor: cardColor,
          elevation: 0,
          leading: AppBackButton(
            isDark: isDark,
            onPressed: () async {
              if (_saving) return;
              final shouldPop = await _confirmDiscardIfNeeded();
              if (shouldPop && context.mounted) {
                Navigator.of(context).pop();
              }
            },
          ),
          title: Text(
            'My Documents',
            style: TextStyle(
              color: isDark ? Colors.white : AppColors.ink900,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator(color: AppColors.electricBlue))
            : _error != null
                ? AppErrorView(error: _error, onRetry: _loadDocuments)
                : RefreshIndicator(
                    onRefresh: _loadDocuments,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
                      children: [
                        Text(
                          _scopeSubtitle,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: isDark ? AppColors.ink400 : AppColors.ink500,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ..._docFields.map((f) {
                          final key = f['key'] as String;
                          final title = f['title'] as String;
                          final icon = f['icon'] as IconData;
                          final docs = _docsFor(key);
                          final changed = _isKeyChanged(key);
                          final isEmptyErr = _showEmptyError && _hasActiveOrPending && docs.isEmpty;

                          return Container(
                            margin: const EdgeInsets.only(bottom: 14),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: cardColor,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isEmptyErr
                                    ? AppColors.error
                                    : (changed ? AppColors.electricBlue : borderColor),
                                width: (changed || isEmptyErr) ? 1.4 : 1,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      icon,
                                      size: 19,
                                      color: isEmptyErr
                                          ? AppColors.error
                                          : (isDark ? const Color(0xFF60A5FA) : AppColors.primary),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        title,
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w800,
                                          color: isDark ? Colors.white : AppColors.ink900,
                                        ),
                                      ),
                                    ),
                                    if (changed) ...[
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                        margin: const EdgeInsets.only(right: 6),
                                        decoration: BoxDecoration(
                                          color: isDark
                                              ? AppColors.electricBlue.withValues(alpha: 0.25)
                                              : AppColors.accentSoft,
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          'Edited',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w700,
                                            color: isDark
                                                ? const Color(0xFF60A5FA)
                                                : AppColors.electricBlue,
                                          ),
                                        ),
                                      ),
                                    ],
                                    Text(
                                      docs.isEmpty
                                          ? (_hasActiveOrPending ? 'Required' : 'Not uploaded')
                                          : '${docs.length} file${docs.length == 1 ? '' : 's'}',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: isEmptyErr
                                            ? AppColors.error
                                            : (docs.isEmpty
                                                ? (isDark ? AppColors.ink400 : AppColors.ink500)
                                                : AppColors.electricBlue),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                if (docs.isEmpty)
                                  SizedBox(
                                    width: double.infinity,
                                    child: OutlinedButton.icon(
                                      onPressed: _saving ? null : () => _showPickOptions(key, title),
                                      icon: const Icon(Icons.cloud_upload_outlined, size: 17),
                                      label: const Text(
                                        'Upload',
                                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                                      ),
                                      style: OutlinedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(vertical: 11),
                                        side: BorderSide(
                                          color: isEmptyErr ? AppColors.error : borderColor,
                                        ),
                                        foregroundColor: isDark ? Colors.white : AppColors.ink900,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                      ),
                                    ),
                                  )
                                else
                                  SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: Row(
                                      children: [
                                        for (int i = 0; i < (docs.length > 2 ? 2 : docs.length); i++) ...[
                                          Stack(
                                            children: [
                                              GestureDetector(
                                                onTap: () => _showGallerySheet(key, title),
                                                child: ClipRRect(
                                                  borderRadius: BorderRadius.circular(10),
                                                  child: _buildDocImage(docs[i], width: 60, height: 60),
                                                ),
                                              ),
                                              Positioned(
                                                top: 2,
                                                right: 2,
                                                child: GestureDetector(
                                                  onTap: _saving ? null : () => _removeLocalAt(key, i),
                                                  child: Container(
                                                    width: 18,
                                                    height: 18,
                                                    decoration: const BoxDecoration(
                                                      color: Colors.black87,
                                                      shape: BoxShape.circle,
                                                    ),
                                                    child: const Icon(
                                                      Icons.close_rounded,
                                                      color: Colors.white,
                                                      size: 12,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(width: 8),
                                        ],
                                        if (docs.length > 2) ...[
                                          GestureDetector(
                                            onTap: () => _showGallerySheet(key, title),
                                            child: ClipRRect(
                                              borderRadius: BorderRadius.circular(10),
                                              child: SizedBox(
                                                width: 60,
                                                height: 60,
                                                child: Stack(
                                                  fit: StackFit.expand,
                                                  children: [
                                                    _buildDocImage(docs[2]),
                                                    Container(
                                                      color: Colors.black.withValues(alpha: 0.62),
                                                      alignment: Alignment.center,
                                                      child: Text(
                                                        '+${docs.length - 2}',
                                                        style: const TextStyle(
                                                          color: Colors.white,
                                                          fontSize: 16,
                                                          fontWeight: FontWeight.w800,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                        ],
                                        if (docs.length < _maxPerCategory)
                                          InkWell(
                                            onTap: _saving ? null : () => _showPickOptions(key, title),
                                            borderRadius: BorderRadius.circular(10),
                                            child: Container(
                                              width: 60,
                                              height: 60,
                                              decoration: BoxDecoration(
                                                color: isDark ? const Color(0xFF1E1E1E) : AppColors.bg,
                                                borderRadius: BorderRadius.circular(10),
                                                border: Border.all(color: borderColor),
                                              ),
                                              child: Column(
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                children: [
                                                  Icon(
                                                    Icons.add_rounded,
                                                    size: 20,
                                                    color: isDark
                                                        ? const Color(0xFF60A5FA)
                                                        : AppColors.electricBlue,
                                                  ),
                                                  Text(
                                                    'Add',
                                                    style: TextStyle(
                                                      fontSize: 10.5,
                                                      fontWeight: FontWeight.w700,
                                                      color: isDark
                                                          ? const Color(0xFF60A5FA)
                                                          : AppColors.electricBlue,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
        bottomNavigationBar: _loading || _error != null
            ? null
            : SafeArea(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
                  decoration: BoxDecoration(
                    color: cardColor,
                    border: Border(top: BorderSide(color: borderColor)),
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: (!hasChanges || _saving) ? null : _confirmAndSaveBatch,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        backgroundColor: isDark ? AppColors.electricBlue : AppColors.primary,
                        disabledBackgroundColor: isDark
                            ? const Color(0xFF1E293B)
                            : AppColors.border,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _saving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              hasChanges
                                  ? 'Update Documents (${_changedKeys.length})'
                                  : 'No Changes to Update',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}
