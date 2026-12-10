import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:vertical_living/services/RateConfiguration/materialrateconfig.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utiils/responsive_helper.dart';

/// Catalogue document viewer/manager for a single Rate Config category.
/// Backed by the real 290F–290I endpoints:
///   290F  POST   /api/materialshop/document/uploadmaterials/v1
///   290G  GET    /api/materialshop/document/getsingle/v1/{categoryId}
///   290H  DELETE /api/materialshop/document/deletefile/{categoryId}/{fileId}
///   290I  PUT    /api/materialshop/document/extract/v1/{orgId}/{categoryId}/{id}/{fileId}
///
/// IMPORTANT shape notes confirmed from a live 290G response:
///   { _id, organizationId, materialCategoryId, categoryName,
///     file: [ { _id, type, url, originalName, uploadedAt, isExtracted } ],
///     extractDetails: [...] }
/// Two things that are easy to get wrong here (and previously were):
///   - the files array key is `file` (singular), NOT `files`
///   - each file entry uses `originalName` / `isExtracted`, NOT
///     `originalFileName`/`fileName` / `extractionStatus`/`extracted`
class RateConfigCataloguePage extends StatefulWidget {
  final String organizationId;
  final Map<String, dynamic> category;

  const RateConfigCataloguePage({
    Key? key,
    required this.organizationId,
    required this.category,
  }) : super(key: key);

  @override
  State<RateConfigCataloguePage> createState() =>
      _RateConfigCataloguePageState();
}

class _RateConfigCataloguePageState extends State<RateConfigCataloguePage> {
  final MaterialRateConfigService _service = MaterialRateConfigService();

  Map<String, dynamic>? _document; // the material shop document, or null
  List<Map<String, dynamic>> _files = [];
  bool _isLoading = true;
  bool _isUploading = false;
  String _error = '';
  String? _extractingFileId;

  String get _categoryId => widget.category['_id']?.toString() ?? '';
  String get _categoryName => widget.category['name']?.toString() ?? '';
  String get _documentId => _document?['_id']?.toString() ?? '';

  @override
  void initState() {
    super.initState();
    _loadDocument();
  }

  Future<void> _loadDocument() async {
    setState(() {
      _isLoading = true;
      _error = '';
    });
    try {
      final data = await _service.getCatalogueDocument(_categoryId);
      // Backend key is `file` (singular), not `files`.
      final rawFiles = (data['file'] as List?) ?? [];
      setState(() {
        _document = data.isNotEmpty ? data : null;
        _files = rawFiles.whereType<Map<String, dynamic>>().toList();
        _isLoading = false;
      });
    } catch (e) {
      // A 404/empty result here just means "no document yet" — treat as
      // an empty state, not a hard error, since that's the expected state
      // for a category that has never had files uploaded.
      final msg = e.toString();
      final looksLikeNotFound =
          msg.contains('404') || msg.toLowerCase().contains('not found');
      setState(() {
        if (looksLikeNotFound) {
          _document = null;
          _files = [];
          _error = '';
        } else {
          _error = msg;
        }
        _isLoading = false;
      });
    }
  }

  void _showSnack(String msg, {bool isError = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: isError ? Colors.red : Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        content: Text(
          msg,
          style: const TextStyle(fontFamily: 'Poppins', color: Colors.white),
        ),
      ),
    );
  }

  Future<void> _addFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'png', 'jpg', 'jpeg'],
      allowMultiple: true,
    );
    if (result == null || result.files.isEmpty) return;

    final files = result.files
        .where((f) => f.path != null)
        .map((f) => File(f.path!))
        .toList();
    if (files.isEmpty) return;

    setState(() => _isUploading = true);
    try {
      await _service.uploadCatalogueDocuments(
        organizationId: widget.organizationId,
        materialCategoryId: _categoryId,
        categoryName: _categoryName,
        files: files,
      );
      _showSnack(
        'Document${files.length > 1 ? 's' : ''} uploaded',
        isError: false,
      );
      await _loadDocument();
    } catch (e) {
      _showSnack('Failed to upload: $e');
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  Future<void> _deleteFile(String fileId) async {
    final r = ResponsiveHelper(context);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Delete this file?',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
            fontSize: r.sp(16),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'Cancel',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.textMuted,
                fontSize: r.sp(13),
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              'Delete',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: r.sp(13),
              ),
            ),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    try {
      await _service.deleteCatalogueFile(
        categoryId: _documentId,
        fileId: fileId,
      );
      _showSnack('File deleted', isError: false);
      await _loadDocument();
    } catch (e) {
      _showSnack('Failed to delete: $e');
    }
  }

  Future<void> _extractFile(String fileId) async {
    setState(() => _extractingFileId = fileId);
    try {
      await _service.extractCatalogueFile(
        organizationId: widget.organizationId,
        categoryId: _categoryId,
        id: _documentId,
        fileId: fileId,
      );
      _showSnack(
        'Extraction started — items will appear in the items list',
        isError: false,
      );
      await _loadDocument();
    } catch (e) {
      _showSnack('Failed to extract: $e');
    } finally {
      if (mounted) setState(() => _extractingFileId = null);
    }
  }

  void _openPreview(Map<String, dynamic> file) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _CatalogueFilePreviewPage(
          file: file,
          isExtracting: _extractingFileId == file['_id']?.toString(),
          onExtract: () => _extractFile(file['_id']?.toString() ?? ''),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    return Scaffold(
      backgroundColor: AppColors.bgMain,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(r),
            Divider(height: 1, color: AppColors.borderColor.withOpacity(0.2)),
            Expanded(child: _buildBody(r)),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(ResponsiveHelper r) {
    return Container(
      color: AppColors.bgSurface,
      padding: EdgeInsets.symmetric(horizontal: r.gap(8), vertical: r.gap(10)),
      child: Row(
        children: [
          IconButton(
            icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: AppColors.textPrimary,
              size: r.sp(20),
            ),
            onPressed: () => Navigator.pop(context),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          SizedBox(width: r.gap(8)),
          Icon(
            Icons.collections_bookmark_outlined,
            color: AppColors.accentBlue,
            size: r.sp(18),
          ),
          SizedBox(width: r.gap(8)),
          Expanded(
            child: Text(
              _categoryName.isNotEmpty ? _categoryName : 'Catalogue',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
                fontSize: r.sp(16),
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(ResponsiveHelper r) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            r.gap(16),
            r.gap(12),
            r.gap(16),
            r.gap(8),
          ),
          child: Row(
            children: [
              Text(
                'DOCUMENTS (${_files.length})',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w700,
                  fontSize: r.sp(11),
                  color: AppColors.textMuted,
                  letterSpacing: 0.3,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: _isUploading ? null : _addFile,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: r.gap(12),
                    vertical: r.gap(7),
                  ),
                  decoration: BoxDecoration(
                    color: _isUploading
                        ? AppColors.textMuted
                        : AppColors.bgItem,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppColors.accentBlue.withOpacity(0.4),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _isUploading
                          ? SizedBox(
                              width: r.sp(13),
                              height: r.sp(13),
                              child: const CircularProgressIndicator(
                                color: AppColors.accentBlue,
                                strokeWidth: 2,
                              ),
                            )
                          : Icon(
                              Icons.add,
                              color: AppColors.accentBlue,
                              size: r.sp(14),
                            ),
                      SizedBox(width: r.gap(4)),
                      Text(
                        _isUploading ? 'Uploading...' : 'Add File',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w600,
                          fontSize: r.sp(11),
                          color: AppColors.accentBlue,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(child: _buildFileList(r)),
      ],
    );
  }

  Widget _buildFileList(ResponsiveHelper r) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.accentBlue),
      );
    }
    if (_error.isNotEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(r.gap(24)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, color: Colors.red, size: r.sp(40)),
              SizedBox(height: r.gap(10)),
              Text(
                _error,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  color: AppColors.textSecond,
                  fontSize: r.sp(12),
                ),
              ),
              SizedBox(height: r.gap(14)),
              GestureDetector(
                onTap: _loadDocument,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: r.gap(20),
                    vertical: r.gap(9),
                  ),
                  decoration: BoxDecoration(
                    gradient: AppColors.gradient,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Retry',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: r.sp(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
    if (_files.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(r.gap(24)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.insert_drive_file_outlined,
                color: AppColors.textMuted,
                size: r.sp(56),
              ),
              SizedBox(height: r.gap(12)),
              Text(
                'No files uploaded yet',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecond,
                  fontSize: r.sp(14),
                ),
              ),
              SizedBox(height: r.gap(6)),
              Text(
                'Upload a PDF or image to see it here',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  color: AppColors.textMuted,
                  fontSize: r.sp(11),
                ),
              ),
            ],
          ),
        ),
      );
    }
    return RefreshIndicator(
      color: AppColors.accentBlue,
      onRefresh: _loadDocument,
      child: ListView.separated(
        padding: EdgeInsets.fromLTRB(r.gap(16), 0, r.gap(16), r.gap(16)),
        itemCount: _files.length,
        separatorBuilder: (_, __) => SizedBox(height: r.gap(8)),
        itemBuilder: (_, i) {
          final file = _files[i];
          // Backend key is `originalName`.
          final name = (file['originalName'] ?? 'Document').toString();
          final isPdf =
              file['type'] == 'pdf' || name.toLowerCase().endsWith('.pdf');
          final fileId = file['_id']?.toString() ?? '';
          // Backend key is `isExtracted` (bool).
          final extracted = file['isExtracted'] == true;
          final isExtracting = _extractingFileId == fileId;

          return Container(
            decoration: BoxDecoration(
              color: AppColors.bgSurface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: AppColors.borderColor.withOpacity(0.25),
              ),
            ),
            padding: EdgeInsets.all(r.gap(10)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () => _openPreview(file),
                  child: Row(
                    children: [
                      Container(
                        width: r.sp(34),
                        height: r.sp(34),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.accentBlue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: Icon(
                          isPdf
                              ? Icons.picture_as_pdf_outlined
                              : Icons.image_outlined,
                          color: AppColors.accentBlue,
                          size: r.sp(17),
                        ),
                      ),
                      SizedBox(width: r.gap(10)),
                      Expanded(
                        child: Text(
                          name,
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: r.sp(12),
                            color: AppColors.textPrimary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => _deleteFile(fileId),
                        child: Icon(
                          Icons.delete_outline_rounded,
                          color: Colors.red,
                          size: r.sp(17),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: r.gap(8)),
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: r.gap(6),
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: extracted
                            ? Colors.green.withOpacity(0.1)
                            : AppColors.bgItem,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        extracted ? 'Extracted' : 'Not extracted',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: r.sp(9),
                          fontWeight: FontWeight.w600,
                          color: extracted
                              ? Colors.green.shade700
                              : AppColors.textMuted,
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (!extracted)
                      GestureDetector(
                        onTap: isExtracting ? null : () => _extractFile(fileId),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: r.gap(10),
                            vertical: r.gap(6),
                          ),
                          decoration: BoxDecoration(
                            color: isExtracting
                                ? AppColors.textMuted
                                : AppColors.accentBlue,
                            borderRadius: BorderRadius.circular(7),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              isExtracting
                                  ? SizedBox(
                                      width: r.sp(11),
                                      height: r.sp(11),
                                      child: const CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Icon(
                                      Icons.auto_awesome_outlined,
                                      color: Colors.white,
                                      size: r.sp(12),
                                    ),
                              SizedBox(width: r.gap(4)),
                              Text(
                                isExtracting ? 'Extracting...' : 'Extract',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: r.sp(10),
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// File preview — shows the document image/PDF placeholder, plus an Extract
// action surfaced again in the preview for convenience.
// ─────────────────────────────────────────────────────────────────────────────

class _CatalogueFilePreviewPage extends StatelessWidget {
  final Map<String, dynamic> file;
  final bool isExtracting;
  final VoidCallback onExtract;

  const _CatalogueFilePreviewPage({
    required this.file,
    required this.isExtracting,
    required this.onExtract,
  });

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    final name = (file['originalName'] ?? 'Document').toString();
    final url = (file['url'] ?? '').toString();
    final isImage =
        file['type'] == 'image' ||
        url.toLowerCase().endsWith('.png') ||
        url.toLowerCase().endsWith('.jpg') ||
        url.toLowerCase().endsWith('.jpeg');
    final extracted = file['isExtracted'] == true;

    return Scaffold(
      backgroundColor: AppColors.bgMain,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              color: AppColors.bgSurface,
              padding: EdgeInsets.symmetric(
                horizontal: r.gap(8),
                vertical: r.gap(10),
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: AppColors.textPrimary,
                      size: r.sp(20),
                    ),
                    onPressed: () => Navigator.pop(context),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  SizedBox(width: r.gap(8)),
                  Expanded(
                    child: Text(
                      name,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                        fontSize: r.sp(14),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (!extracted)
                    GestureDetector(
                      onTap: isExtracting ? null : onExtract,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: r.gap(10),
                          vertical: r.gap(7),
                        ),
                        decoration: BoxDecoration(
                          color: isExtracting
                              ? AppColors.textMuted
                              : AppColors.accentBlue,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: isExtracting
                            ? SizedBox(
                                width: r.sp(13),
                                height: r.sp(13),
                                child: const CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(
                                'Extract',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontWeight: FontWeight.w600,
                                  fontSize: r.sp(11),
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                ],
              ),
            ),
            Divider(height: 1, color: AppColors.borderColor.withOpacity(0.2)),
            Expanded(
              child: Container(
                color: AppColors.bgMain,
                alignment: Alignment.center,
                padding: EdgeInsets.all(r.gap(20)),
                child: url.isEmpty
                    ? _emptyPreview(r)
                    : isImage
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.network(
                          url,
                          errorBuilder: (_, __, ___) => _emptyPreview(r),
                        ),
                      )
                    : _pdfPlaceholder(r),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyPreview(ResponsiveHelper r) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.insert_drive_file_outlined,
          color: AppColors.textMuted,
          size: r.sp(56),
        ),
        SizedBox(height: r.gap(12)),
        Text(
          'No preview available',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
            color: AppColors.textSecond,
            fontSize: r.sp(13),
          ),
        ),
      ],
    );
  }

  Widget _pdfPlaceholder(ResponsiveHelper r) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.picture_as_pdf_outlined,
          color: AppColors.accentBlue,
          size: r.sp(56),
        ),
        SizedBox(height: r.gap(12)),
        Text(
          'PDF preview opens in your device viewer',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Poppins',
            color: AppColors.textSecond,
            fontSize: r.sp(12),
          ),
        ),
      ],
    );
  }
}
