import 'package:flutter/material.dart';
import 'package:vertical_living/views/reference_designs.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/services/design/shortlist_siteimages.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/widgets/image_gallery_viewer.dart';
import 'package:vertical_living/widgets/safe_network_image.dart';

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
    await Future.wait([_loadSiteImages(), _loadReferences(), _loadGeneratedPdfs()]);
  }

  Future<void> _loadGeneratedPdfs() async {
    try {
      final response = await _service.getShortlistedDesigns(widget.projectId);
      if (response.data['ok'] == true) {
        setState(() => _generatedPdfs = List<Map<String, dynamic>>.from(response.data['data'] ?? []));
      }
    } catch (e) {
      print('Failed to load PDFs: $e');
    }
  }

  Future<void> _loadSiteImages() async {
    setState(() => _loadingSite = true);
    try {
      final response = await _service.getSiteImages(widget.projectId);
      if (response.data['ok'] == true) {
        setState(() {
          _siteImages = List<Map<String, dynamic>>.from(response.data['data'] ?? []);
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
          _referenceImages = List<Map<String, dynamic>>.from(response.data['data'] ?? []);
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
    if (_currentSiteIndex == null || _currentSiteIndex! >= _siteImages.length) return null;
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
      print('PDF Response: ${response.data}');
      if (response.data['ok'] == true) {
        ToastHelper.showSuccess('PDF generated successfully');
        await _loadGeneratedPdfs();
        setState(() => _selections.clear());
      } else {
        ToastHelper.showError(response.data['message'] ?? 'Failed to generate PDF');
      }
    } catch (e) {
      print('PDF Error: $e');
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
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      ToastHelper.showError('Cannot open PDF');
    }
  }

  Future<void> _downloadPdf(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
      ToastHelper.showSuccess('Opening PDF for download');
    } else {
      ToastHelper.showError('Cannot download PDF');
    }
  }

  void _openSiteImageGallery(int index) {
    final urls = _siteImages.map((img) => img['url']?.toString() ?? '').where((url) => url.isNotEmpty).toList();
    if (urls.isNotEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ImageGalleryViewer(
            imageUrls: urls,
            initialIndex: index,
            imageTitles: _siteImages.map((img) => 'Site Image ${_siteImages.indexOf(img) + 1}').toList(),
          ),
        ),
      );
    }
  }

  void _openReferenceImageGallery(int index) {
    final urls = _referenceImages.map((img) => img['url']?.toString() ?? '').where((url) => url.isNotEmpty).toList();
    if (urls.isNotEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ImageGalleryViewer(
            imageUrls: urls,
            initialIndex: index,
            imageTitles: _referenceImages.map((img) => img['name']?.toString() ?? 'Reference Image ${_referenceImages.indexOf(img) + 1}').toList(),
          ),
        ),
      );
    }
  }

  List<Map<String, dynamic>> _buildSelections() {
    final List<Map<String, dynamic>> result = [];
    for (final entry in _selections.entries) {
      final site = _siteImages.firstWhere((s) => s['_id'] == entry.key, orElse: () => {});
      if (site.isEmpty) continue;
      
      final refs = entry.value
          .map((id) => _referenceImages.firstWhere((r) => r['_id'] == id, orElse: () => {}))
          .where((r) => r.isNotEmpty)
          .toList();
      
      if (refs.isNotEmpty) {
        result.add({
          'siteImage': site,
          'referenceImages': refs,
        });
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
        title: Text('Shortlist Reference Designs', style: TextStyle(color: const Color(0xFF111827), fontWeight: FontWeight.w800, fontSize: r.getFontSize(18))),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(r.getSpacing(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Filter by Tags', style: TextStyle(fontSize: r.getFontSize(12), color: const Color(0xFF6B7280))),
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
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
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

            Text('Site Images', style: TextStyle(fontSize: r.getFontSize(14), fontWeight: FontWeight.w800)),
            SizedBox(height: r.getSpacing(8)),
            SizedBox(
              height: 110,
              child: _loadingSite
                  ? const Center(child: CircularProgressIndicator())
                  : _siteImages.isEmpty
                      ? Container(
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE5E7EB))),
                          child: const Center(child: Text('No site images')),
                        )
                      : ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _siteImages.length,
                          separatorBuilder: (_, __) => SizedBox(width: r.getSpacing(8)),
                          itemBuilder: (_, i) {
                            final s = _siteImages[i];
                            final selected = _currentSiteIndex == i;
                            final count = _selections[s['_id']]?.length ?? 0;
                            return GestureDetector(
                              onTap: () => setState(() => _currentSiteIndex = i),
                              child: Stack(
                                children: [
                                  Container(
                                    width: 110,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(color: selected ? const Color(0xFF2563EB) : const Color(0xFFE5E7EB), width: selected ? 2 : 1),
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: SafeNetworkImage(
                                        imageUrl: s['url'] ?? '',
                                        width: 110,
                                        height: 110,
                                        fit: BoxFit.cover,
                                        galleryUrls: _siteImages.map((img) => img['url']?.toString() ?? '').where((url) => url.isNotEmpty).toList(),
                                        galleryIndex: i,
                                        galleryTitles: _siteImages.map((img) => 'Site Image ${_siteImages.indexOf(img) + 1}').toList(),
                                        onTap: () => setState(() => _currentSiteIndex = i),
                                      ),
                                    ),
                                  ),
                                  if (count > 0)
                                    Positioned(
                                      right: 6,
                                      top: 6,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(color: const Color(0xFF2563EB), borderRadius: BorderRadius.circular(20)),
                                        child: Text('$count', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12)),
                                      ),
                                    ),
                                ],
                              ),
                            );
                          },
                        ),
            ),

            SizedBox(height: r.getSpacing(16)),

            Text('Reference Designs', style: TextStyle(fontSize: r.getFontSize(14), fontWeight: FontWeight.w800)),
            SizedBox(height: r.getSpacing(8)),
            Container(
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE5E7EB))),
              padding: EdgeInsets.all(r.getSpacing(10)),
              child: _loadingRefs
                  ? const Center(child: CircularProgressIndicator())
                  : _referenceImages.isEmpty
                  ? _buildReferenceDesignsEmpty(r, context) : GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _referenceImages.length,
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            mainAxisSpacing: r.getSpacing(8),
                            crossAxisSpacing: r.getSpacing(8),
                            childAspectRatio: 1,
                          ),
                          itemBuilder: (_, i) {
                            final ref = _referenceImages[i];
                            final refId = ref['_id']?.toString() ?? '';
                            final sel = _selectedForCurrentSite.contains(refId);
                            return GestureDetector(
                              onTap: () => _toggleRef(refId),
                              child: Stack(
                                children: [
                                  Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(color: sel ? const Color(0xFF2563EB) : const Color(0xFFE5E7EB), width: sel ? 2 : 1),
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: SafeNetworkImage(
                                        imageUrl: ref['url'] ?? '',
                                        fit: BoxFit.cover,
                                        galleryUrls: _referenceImages.map((img) => img['url']?.toString() ?? '').where((url) => url.isNotEmpty).toList(),
                                        galleryIndex: i,
                                        galleryTitles: _referenceImages.map((img) => img['name']?.toString() ?? 'Reference Image ${_referenceImages.indexOf(img) + 1}').toList(),
                                        onTap: () => _toggleRef(refId),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    right: 6,
                                    top: 6,
                                    child: Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        color: sel ? const Color(0xFF2563EB) : Colors.white,
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(color: const Color(0xFFE5E7EB)),
                                      ),
                                      child: Icon(Icons.check, size: 14, color: sel ? Colors.white : const Color(0xFF9CA3AF)),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
            ),

            SizedBox(height: r.getSpacing(16)),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton.icon(
                onPressed: _submitting ? null : _generatePdf,
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                icon: _submitting ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Icon(Icons.picture_as_pdf),
                label: Text(_submitting ? 'Generating...' : 'Generate Shortlist PDF'),
              ),
            ),
            
            if (_generatedPdfs.isNotEmpty) ...[
              SizedBox(height: r.getSpacing(24)),
              Text('Generated PDFs', style: TextStyle(fontSize: r.getFontSize(14), fontWeight: FontWeight.w800)),
              SizedBox(height: r.getSpacing(8)),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _generatedPdfs.length,
                itemBuilder: (_, i) {
                  final pdf = _generatedPdfs[i];
                  final pdfUrl = pdf['pdfUrl'] ?? pdf['url'] ?? '';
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
                        Icon(Icons.picture_as_pdf, color: const Color(0xFFEF4444), size: 32),
                        SizedBox(width: r.getSpacing(12)),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Shortlist PDF', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                              if (pdf['createdAt'] != null)
                                Text(pdf['createdAt'].toString().substring(0, 10), style: TextStyle(fontSize: 12, color: Colors.grey)),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.visibility, color: const Color(0xFF2563EB)),
                          tooltip: 'View PDF',
                          onPressed: pdfUrl.isEmpty ? null : () => _openPdf(pdfUrl),
                        ),
                        IconButton(
                          icon: Icon(Icons.download, color: const Color(0xFF10B981)),
                          tooltip: 'Download PDF',
                          onPressed: pdfUrl.isEmpty ? null : () => _downloadPdf(pdfUrl),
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
            Icon(Icons.inventory_2, size: r.getIconSize(42), color: const Color(0xFF2563EB)),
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
                    Navigator.push(context, MaterialPageRoute(
                      builder: (_) => ReferenceDesignsPage(
                        organizationId: widget.organizationId,
                      ),
                    ));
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
