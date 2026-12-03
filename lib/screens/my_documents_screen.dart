import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../theme.dart';
import '../services/api_service.dart';
import '../widgets/app_error_view.dart';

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
  String? _busyKey;
  Map<String, List<Map<String, dynamic>>> _documents = {};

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
        return 'Documents for $label. Updates sync to your lessor and chat.';
      }
    }
    return 'Keep your verification documents updated. Changes sync to your lessor and future applications.';
  }

  @override
  void initState() {
    super.initState();
    _loadDocuments();
  }

  void _applyResponse(Map<String, dynamic> data) {
    final rawDocs = (data['documents'] as Map?) ?? {};
    final parsed = <String, List<Map<String, dynamic>>>{};
    for (final f in _docFields) {
      final key = f['key'] as String;
      final list = rawDocs[key];
      if (list is List) {
        parsed[key] = list
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      } else {
        parsed[key] = [];
      }
    }
    _hasActiveOrPending = data['has_active_or_pending'] == true;
    _documents = parsed;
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

  List<Map<String, dynamic>> _docsFor(String key) => _documents[key] ?? const [];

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

  Future<void> _pickAndUpload(String key, ImageSource source, {String? replacePath}) async {
    try {
      final current = _docsFor(key);
      if (replacePath == null && current.length >= _maxPerCategory) {
        _showSnack('Maximum $_maxPerCategory files allowed per document.');
        return;
      }

      final picker = ImagePicker();
      final List<XFile> picked;
      if (replacePath == null && source == ImageSource.gallery) {
        picked = await picker.pickMultiImage(imageQuality: 85);
      } else {
        final single = await picker.pickImage(source: source, imageQuality: 85);
        picked = single != null ? [single] : const [];
      }
      if (picked.isEmpty) return;

      setState(() => _busyKey = key);

      if (replacePath != null) {
        final f = picked.first;
        final bytes = await f.readAsBytes();
        final data = await ApiService.replaceProfileDocument(
          docType: key,
          oldPath: replacePath,
          bytes: bytes,
          filename: f.name.isNotEmpty ? f.name : '$key.jpg',
          tenantId: _tenantId,
        );
        if (!mounted) return;
        setState(() {
          _applyResponse(data);
          _busyKey = null;
        });
        HapticFeedback.lightImpact();
        _showSnack('${_docTitleFor(key)} updated on ${_formattedToday()}. Your lessor has been notified.');
      } else {
        final remaining = _maxPerCategory - current.length;
        final toSend = <Map<String, dynamic>>[];
        for (int i = 0; i < picked.length && i < remaining; i++) {
          final f = picked[i];
          final bytes = await f.readAsBytes();
          toSend.add({
            'bytes': bytes,
            'filename': f.name.isNotEmpty ? f.name : '${key}_${current.length + i + 1}.jpg',
          });
        }
        final data = await ApiService.uploadProfileDocuments(
          docType: key,
          files: toSend,
          tenantId: _tenantId,
        );
        if (!mounted) return;
        setState(() {
          _applyResponse(data);
          _busyKey = null;
        });
        HapticFeedback.lightImpact();
        _showSnack('${_docTitleFor(key)} updated on ${_formattedToday()}. Your lessor has been notified.');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _busyKey = null);
      _showSnack(ApiService.errorMessage(e), isError: true);
    }
  }

  Future<void> _deleteFile(String key, String path) async {
    final current = _docsFor(key);
    if (_hasActiveOrPending && current.length <= 1) {
      _showSnack(
        'At least 1 image is required. Add a new photo first or use Replace.',
        isError: true,
      );
      return;
    }
    setState(() => _busyKey = key);
    try {
      final data = await ApiService.deleteProfileDocument(
        docType: key,
        path: path,
        tenantId: _tenantId,
      );
      if (!mounted) return;
      setState(() {
        _applyResponse(data);
        _busyKey = null;
      });
      HapticFeedback.lightImpact();
      _showSnack('${_docTitleFor(key)} updated on ${_formattedToday()}. Your lessor has been notified.');
    } catch (e) {
      if (!mounted) return;
      setState(() => _busyKey = null);
      _showSnack(ApiService.errorMessage(e), isError: true);
    }
  }

  void _showPickOptions(String key, String title, {String? replacePath}) {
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
                replacePath != null ? 'Replace $title' : 'Upload $title',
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
                  _pickAndUpload(key, ImageSource.camera, replacePath: replacePath);
                },
              ),
              Divider(height: 1, color: isDark ? AppColors.navyBorder : AppColors.border),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.photo_library_outlined, color: AppColors.electricBlue),
                title: Text(
                  replacePath != null
                      ? 'Choose Replacement from Gallery'
                      : 'Choose from Gallery (Multiple)',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: isDark ? Colors.white : AppColors.ink900,
                  ),
                ),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _pickAndUpload(key, ImageSource.gallery, replacePath: replacePath);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showFullPreview(String url) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: const EdgeInsets.all(16),
        child: Stack(
          children: [
            InteractiveViewer(
              child: Center(
                child: Image.network(
                  url,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const Icon(
                    Icons.broken_image_outlined,
                    color: Colors.white54,
                    size: 48,
                  ),
                ),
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
          final isLastLocked = _hasActiveOrPending && docs.length <= 1;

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
                  if (isLastLocked)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Text(
                        'At least 1 image is required. Tap Replace to swap this file.',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: isDark ? AppColors.ink400 : AppColors.ink500,
                        ),
                      ),
                    ),
                  const SizedBox(height: 6),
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
                        final url = (doc['url'] ?? '').toString();
                        final path = (doc['path'] ?? '').toString();
                        return Stack(
                          fit: StackFit.expand,
                          children: [
                            GestureDetector(
                              onTap: () => _showFullPreview(url),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.network(
                                  url,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => Container(
                                    color: isDark ? AppColors.navySurface : AppColors.bg,
                                    child: const Icon(Icons.description_outlined, color: AppColors.ink400),
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              top: 4,
                              right: 4,
                              child: GestureDetector(
                                onTap: () async {
                                  if (isLastLocked) {
                                    Navigator.of(sheetCtx).pop();
                                    _showPickOptions(key, title, replacePath: path);
                                    return;
                                  }
                                  Navigator.of(sheetCtx).pop();
                                  await _deleteFile(key, path);
                                },
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: isLastLocked ? 6 : 0,
                                    vertical: isLastLocked ? 2 : 0,
                                  ),
                                  width: isLastLocked ? null : 22,
                                  height: isLastLocked ? null : 22,
                                  decoration: BoxDecoration(
                                    color: Colors.black87,
                                    borderRadius: BorderRadius.circular(isLastLocked ? 6 : 99),
                                  ),
                                  child: isLastLocked
                                      ? const Text(
                                          'Replace',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        )
                                      : const Icon(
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

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        backgroundColor: cardColor,
        elevation: 0,
        leading: AppBackButton(isDark: isDark),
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
                    padding: const EdgeInsets.all(20),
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
                        final isBusy = _busyKey == key;
                        final isLastLocked = _hasActiveOrPending && docs.length <= 1;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 14),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: cardColor,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: borderColor),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    icon,
                                    size: 19,
                                    color: isDark ? const Color(0xFF60A5FA) : AppColors.primary,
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
                                  if (isBusy)
                                    const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(strokeWidth: 2),
                                    )
                                  else
                                    Text(
                                      docs.isEmpty
                                          ? 'Not uploaded'
                                          : '${docs.length} file${docs.length == 1 ? '' : 's'}',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: docs.isEmpty
                                            ? (isDark ? AppColors.ink400 : AppColors.ink500)
                                            : AppColors.electricBlue,
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              if (docs.isEmpty)
                                SizedBox(
                                  width: double.infinity,
                                  child: OutlinedButton.icon(
                                    onPressed: isBusy ? null : () => _showPickOptions(key, title),
                                    icon: const Icon(Icons.cloud_upload_outlined, size: 17),
                                    label: const Text(
                                      'Upload',
                                      style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(vertical: 11),
                                      side: BorderSide(color: borderColor),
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
                                                child: Image.network(
                                                  (docs[i]['url'] ?? '').toString(),
                                                  width: 60,
                                                  height: 60,
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (_, _, _) => Container(
                                                    width: 60,
                                                    height: 60,
                                                    color: isDark ? AppColors.navySurface : AppColors.bg,
                                                    child: const Icon(Icons.description_outlined, size: 22),
                                                  ),
                                                ),
                                              ),
                                            ),
                                            if (!isLastLocked)
                                              Positioned(
                                                top: 2,
                                                right: 2,
                                                child: GestureDetector(
                                                  onTap: isBusy
                                                      ? null
                                                      : () => _deleteFile(
                                                            key,
                                                            (docs[i]['path'] ?? '').toString(),
                                                          ),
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
                                                  Image.network(
                                                    (docs[2]['url'] ?? '').toString(),
                                                    fit: BoxFit.cover,
                                                    errorBuilder: (_, _, _) => Container(
                                                      color: isDark ? AppColors.navySurface : AppColors.bg,
                                                    ),
                                                  ),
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
                                          onTap: isBusy ? null : () => _showPickOptions(key, title),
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
                                                  color: isDark ? const Color(0xFF60A5FA) : AppColors.electricBlue,
                                                ),
                                                Text(
                                                  'Add',
                                                  style: TextStyle(
                                                    fontSize: 10.5,
                                                    fontWeight: FontWeight.w700,
                                                    color: isDark ? const Color(0xFF60A5FA) : AppColors.electricBlue,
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
    );
  }
}
