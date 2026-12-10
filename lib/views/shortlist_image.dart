import 'package:flutter/material.dart';
import 'package:vertical_living/views/reference_designs.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/services/design/shortlist_siteimages.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/widgets/image_gallery_viewer.dart';
import 'package:vertical_living/widgets/safe_network_image.dart';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_filex/open_filex.dart';

class ShortlistingPage extends StatefulWidget {
  final String projectId;
  final String organizationId;

  const ShortlistingPage({
    Key? key,
    required this.projectId,
    required this.organizationId,
  }) : super(key: key);

  @override
  State<ShortlistingPage> createState() => _ShortlistingPageState();
}

class _ShortlistingPageState extends State<ShortlistingPage> {
  late final ShortlistedDesignService _service;

  final TextEditingController _tagsCtrl = TextEditingController();
  bool _loadingSite = false;
  bool _loadingRefs = false;
  bool _submitting = false;

  List<Map<String, dynamic>> _siteImages = [];
  List<Map<String, dynamic>> _referenceImages = [];
  List<Map<String, dynamic>> _generatedPdfs = [];
  int? _currentSiteIndex;
  int _currentRefIndex = 0;

  final Map<String, Set<String>> _selections = {};

  @override
  void initState() {
    super.initState();
    _service = ShortlistedDesignService(ApiService.dio);
    _loadData();
  }

  @override
  void dispose() {
    _tagsCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    await Future.wait([
      _loadSiteImages(),
      _loadReferences(),
      _loadGeneratedPdfs(),
    ]);
  }

  Future<void> _loadGeneratedPdfs() async {
    try {
      final response = await _service.getShortlistedDesigns(widget.projectId);
      if (response.data['ok'] == true) {
        setState(
          () => _generatedPdfs = List<Map<String, dynamic>>.from(
            response.data['data'] ?? [],
          ),
        );
      }
    } catch (e) {}
  }

  Future<void> _loadSiteImages() async {
    setState(() => _loadingSite = true);
    try {
      final response = await _service.getSiteImages(widget.projectId);
      if (response.data['ok'] == true) {
        setState(() {
          _siteImages = List<Map<String, dynamic>>.from(
            response.data['data'] ?? [],
          );
          if (_siteImages.isNotEmpty && _currentSiteIndex == null) {
            _currentSiteIndex = 0;
          }
        });
      }
    } catch (e) {
      ToastHelper.showError('Failed to load site images');
    } finally {
      setState(() => _loadingSite = false);
    }
  }

  Future<void> _loadReferences({String? tags}) async {
    setState(() => _loadingRefs = true);
    try {
      final response = await _service.getReferenceLibrary(
        organizationId: widget.organizationId,
        tagsCsv: tags,
      );
      if (response.data['ok'] == true) {
        setState(() {
          _referenceImages = List<Map<String, dynamic>>.from(
            response.data['data'] ?? [],
          );
          _currentRefIndex = 0;
        });
      }
    } catch (e) {
      ToastHelper.showError('Failed to load reference designs');
    } finally {
      setState(() => _loadingRefs = false);
    }
  }

  void _applyTags() => _loadReferences(tags: _tagsCtrl.text.trim());

  void _resetTags() {
    _tagsCtrl.clear();
    _loadReferences();
  }

  String? get _currentSiteId {
    if (_currentSiteIndex == null || _currentSiteIndex! >= _siteImages.length)
      return null;
    return _siteImages[_currentSiteIndex!]['_id']?.toString();
  }

  Set<String> get _selectedForCurrentSite {
    final sid = _currentSiteId;
    return sid == null ? <String>{} : (_selections[sid] ?? <String>{});
  }

  void _toggleRef(String refId) {
    final sid = _currentSiteId;
    if (sid == null) return;
    setState(() {
      _selections.putIfAbsent(sid, () => <String>{});
      if (_selections[sid]!.contains(refId)) {
        _selections[sid]!.remove(refId);
      } else {
        _selections[sid]!.add(refId);
      }
    });
  }

  Future<void> _generatePdf() async {
    final selections = _buildSelections();
    if (selections.isEmpty) {
      ToastHelper.showError('No selections to submit');
      return;
    }

    setState(() => _submitting = true);
    try {
      final response = await _service.uploadSelections(
        projectId: widget.projectId,
        selections: selections,
      );

      if (response.data['ok'] == true) {
        ToastHelper.showSuccess('PDF generated successfully');
        await _loadGeneratedPdfs();
        setState(() => _selections.clear());
      } else {
        ToastHelper.showError(
          response.data['message'] ?? 'Failed to generate PDF',
        );
      }
    } catch (e) {
      ToastHelper.showError('Error generating PDF');
    } finally {
      setState(() => _submitting = false);
    }
  }

  Future<void> _deletePdf(String pdfId) async {
    try {
      final response = await _service.deletePdf(pdfId);
      if (response.data['ok'] == true) {
        ToastHelper.showSuccess('PDF deleted');
        await _loadGeneratedPdfs();
      }
    } catch (e) {
      ToastHelper.showError('Failed to delete PDF');
    }
  }

  Future<void> _openPdf(String url) async {
    try {
      final uri = Uri.parse(url);

      final launched = await launchUrl(uri, mode: LaunchMode.platformDefault);
      if (launched) {
        ToastHelper.showSuccess('PDF opened in browser');
      } else {
        ToastHelper.showError('Failed to open PDF');
      }
    } catch (e) {
      ToastHelper.showError('Failed to open PDF: ${e.toString()}');
    }
  }

  Future<void> _downloadPdf(String url) async {
    try {
      ToastHelper.showSuccess('Starting download...');

      final dio = ApiService.externalDio;
      final fileName =
          'shortlisted_design_${DateTime.now().millisecondsSinceEpoch}.pdf';

      Directory? dir;
      if (Platform.isAndroid) {
        dir = Directory('/storage/emulated/0/Download');
        if (!await dir.exists()) {
          // dir = await getExternalStorageDirectory();
          dir = await getApplicationDocumentsDirectory();
        }
      } else {
        dir = await getApplicationDocumentsDirectory();
      }

      final filePath = '${dir!.path}/$fileName';

      await dio.download(url, filePath);
      ToastHelper.showSuccess('PDF downloaded successfully');

      // Try to open the downloaded file, but don't show error if it fails
      try {
        await OpenFilex.open(filePath);
      } catch (e) {}
    } catch (e) {
      ToastHelper.showError('Failed to download PDF: ${e.toString()}');
    }
  }

  List<Map<String, dynamic>> _buildSelections() {
    final List<Map<String, dynamic>> result = [];
    for (final entry in _selections.entries) {
      final site = _siteImages.firstWhere(
        (s) => s['_id'] == entry.key,
        orElse: () => {},
      );
      if (site.isEmpty) continue;

      final refs = entry.value
          .map(
            (id) => _referenceImages.firstWhere(
              (r) => r['_id'] == id,
              orElse: () => {},
            ),
          )
          .where((r) => r.isNotEmpty)
          .toList();

      if (refs.isNotEmpty) {
        result.add({'siteImage': site, 'referenceImages': refs});
      }
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: Text(
          'Shortlist Reference Designs',
          style: TextStyle(
            color: const Color(0xFF111827),
            fontWeight: FontWeight.w800,
            fontSize: r.getFontSize(18),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(r.getSpacing(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Filter by Tags',
              style: TextStyle(
                fontSize: r.getFontSize(12),
                color: const Color(0xFF6B7280),
              ),
            ),
            SizedBox(height: r.getSpacing(8)),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _tagsCtrl,
                    onSubmitted: (_) => _applyTags(),
                    decoration: InputDecoration(
                      hintText: 'Enter tags and press Enter',
                      isDense: true,
                      contentPadding: EdgeInsets.all(r.getSpacing(12)),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: r.getSpacing(8)),
                OutlinedButton(
                  onPressed: _resetTags,
                  child: const Text('Reset'),
                ),
              ],
            ),
            SizedBox(height: r.getSpacing(16)),

            Text(
              'Site Images',
              style: TextStyle(
                fontSize: r.getFontSize(14),
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: r.getSpacing(8)),
            Container(
              height: 200,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: _loadingSite
                  ? const Center(child: CircularProgressIndicator())
                  : _siteImages.isEmpty
                  ? const Center(child: Text('No site images'))
                  : Stack(
                      children: [
                        Center(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: SafeNetworkImage(
                              imageUrl:
                                  _siteImages[_currentSiteIndex ?? 0]['url'] ??
                                  '',
                              width: double.infinity,
                              height: 180,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        if (_siteImages.length > 1) ...[
                          Positioned(
                            left: 8,
                            top: 0,
                            bottom: 0,
                            child: Center(
                              child: IconButton(
                                onPressed: () {
                                  if (_currentSiteIndex! > 0) {
                                    setState(
                                      () => _currentSiteIndex =
                                          _currentSiteIndex! - 1,
                                    );
                                  }
                                },
                                icon: Icon(
                                  Icons.arrow_back_ios,
                                  color: Colors.white,
                                ),
                                style: IconButton.styleFrom(
                                  backgroundColor: Colors.black54,
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            right: 8,
                            top: 0,
                            bottom: 0,
                            child: Center(
                              child: IconButton(
                                onPressed: () {
                                  if (_currentSiteIndex! <
                                      _siteImages.length - 1) {
                                    setState(
                                      () => _currentSiteIndex =
                                          _currentSiteIndex! + 1,
                                    );
                                  }
                                },
                                icon: Icon(
                                  Icons.arrow_forward_ios,
                                  color: Colors.white,
                                ),
                                style: IconButton.styleFrom(
                                  backgroundColor: Colors.black54,
                                ),
                              ),
                            ),
                          ),
                        ],
                        Positioned(
                          bottom: 8,
                          left: 0,
                          right: 0,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black54,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '${(_currentSiteIndex ?? 0) + 1} / ${_siteImages.length}',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              SizedBox(width: 8),
                              if (_selections[_currentSiteId]?.isNotEmpty ==
                                  true)
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF2563EB),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    '${_selections[_currentSiteId]?.length ?? 0} selected',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
            ),

            SizedBox(height: r.getSpacing(16)),

            Text(
              'Reference Designs',
              style: TextStyle(
                fontSize: r.getFontSize(14),
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: r.getSpacing(8)),
            Container(
              height: 250,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: _loadingRefs
                  ? const Center(child: CircularProgressIndicator())
                  : _referenceImages.isEmpty
                  ? _buildReferenceDesignsEmpty(r, context)
                  : Stack(
                      children: [
                        Center(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: SafeNetworkImage(
                              imageUrl:
                                  _referenceImages[_currentRefIndex]['url'] ??
                                  '',
                              width: double.infinity,
                              height: 200,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        if (_referenceImages.length > 1) ...[
                          Positioned(
                            left: 8,
                            top: 0,
                            bottom: 50,
                            child: Center(
                              child: IconButton(
                                onPressed: () {
                                  if (_currentRefIndex > 0) {
                                    setState(() => _currentRefIndex--);
                                  }
                                },
                                icon: Icon(
                                  Icons.arrow_back_ios,
                                  color: Colors.white,
                                ),
                                style: IconButton.styleFrom(
                                  backgroundColor: Colors.black54,
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            right: 8,
                            top: 0,
                            bottom: 50,
                            child: Center(
                              child: IconButton(
                                onPressed: () {
                                  if (_currentRefIndex <
                                      _referenceImages.length - 1) {
                                    setState(() => _currentRefIndex++);
                                  }
                                },
                                icon: Icon(
                                  Icons.arrow_forward_ios,
                                  color: Colors.white,
                                ),
                                style: IconButton.styleFrom(
                                  backgroundColor: Colors.black54,
                                ),
                              ),
                            ),
                          ),
                        ],
                        Positioned(
                          top: 8,
                          right: 8,
                          child: GestureDetector(
                            onTap: () {
                              final refId =
                                  _referenceImages[_currentRefIndex]['_id']
                                      ?.toString() ??
                                  '';
                              _toggleRef(refId);
                            },
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color:
                                    _selectedForCurrentSite.contains(
                                      _referenceImages[_currentRefIndex]['_id']
                                              ?.toString() ??
                                          '',
                                    )
                                    ? const Color(0xFF2563EB)
                                    : Colors.white.withOpacity(0.9),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: const Color(0xFFE5E7EB),
                                ),
                              ),
                              child: Icon(
                                Icons.check,
                                size: 16,
                                color:
                                    _selectedForCurrentSite.contains(
                                      _referenceImages[_currentRefIndex]['_id']
                                              ?.toString() ??
                                          '',
                                    )
                                    ? Colors.white
                                    : const Color(0xFF9CA3AF),
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 8,
                          left: 0,
                          right: 0,
                          child: Center(
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black54,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '${_currentRefIndex + 1} / ${_referenceImages.length}',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
            ),

            SizedBox(height: r.getSpacing(16)),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton.icon(
                onPressed: _submitting ? null : _generatePdf,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: _submitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.picture_as_pdf),
                label: Text(
                  _submitting ? 'Generating...' : 'Generate Shortlist PDF',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: r.getFontSize(14),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            if (_generatedPdfs.isNotEmpty) ...[
              SizedBox(height: r.getSpacing(24)),
              Text(
                'Generated PDFs',
                style: TextStyle(
                  fontSize: r.getFontSize(14),
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: r.getSpacing(8)),

              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _generatedPdfs.length,
                itemBuilder: (_, i) {
                  final pdf = _generatedPdfs[i];

                  // Handle nested data structure from API response
                  final pdfData = pdf['pdfLink'];
                  final name =
                      pdfData['originalName']?.toString() ??
                      'Shortlisted PDF ${i + 1}';
                  final pdfUrl = pdfData['url']?.toString() ?? '';

                  return Container(
                    margin: EdgeInsets.only(bottom: r.getSpacing(8)),
                    padding: EdgeInsets.all(r.getSpacing(12)),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.picture_as_pdf,
                          color: const Color(0xFFEF4444),
                          size: 32,
                        ),
                        SizedBox(width: r.getSpacing(12)),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                              if (pdf['createdAt'] != null)
                                Text(
                                  pdf['createdAt'].toString().substring(0, 10),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            Icons.visibility,
                            color: const Color(0xFF2563EB),
                          ),
                          tooltip: 'View PDF',
                          onPressed: pdfUrl.isEmpty
                              ? null
                              : () => _openPdf(pdfUrl),
                        ),
                        IconButton(
                          icon: Icon(
                            Icons.download,
                            color: const Color(0xFF10B981),
                          ),
                          tooltip: 'Download PDF',
                          onPressed: pdfUrl.isEmpty
                              ? null
                              : () => _downloadPdf(pdfUrl),
                        ),
                        IconButton(
                          icon: Icon(Icons.delete, color: Colors.red),
                          tooltip: 'Delete PDF',
                          onPressed: () => _deletePdf(pdf['_id']),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildReferenceDesignsEmpty(ResponsiveHelper r, BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.inventory_2,
              size: r.getIconSize(42),
              color: const Color(0xFF2563EB),
            ),
            SizedBox(height: r.getSpacing(12)),
            Text(
              "No Reference Images Available",
              style: TextStyle(
                color: const Color(0xFF2563EB),
                fontWeight: FontWeight.w600,
                fontSize: r.getFontSize(16),
              ),
            ),
            SizedBox(height: r.getSpacing(8)),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("Upload the images in the "),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ReferenceDesignsPage(
                          organizationId: widget.organizationId,
                        ),
                      ),
                    );
                  },
                  child: Text(
                    "Reference Design",
                    style: const TextStyle(
                      color: Color(0xFF2563EB),
                      decoration: TextDecoration.underline,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const Text(" section"),
              ],
            ),
            SizedBox(height: r.getSpacing(2)),
            Text(
              "Select multiple Reference images after selecting \"Confirm Selection\" to add images 🚀",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: r.getFontSize(13),
                color: const Color(0xFF374151),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
