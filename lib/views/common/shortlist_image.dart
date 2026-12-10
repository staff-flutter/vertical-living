// import 'package:flutter/material.dart';
// import 'package:vertical_living/views/reference_designs.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/services/core/api_service_auth.dart';
// import 'package:vertical_living/services/design/shortlist_siteimages.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'package:vertical_living/widgets/image_gallery_viewer.dart';
// import 'package:vertical_living/widgets/safe_network_image.dart';

// class ShortlistingPage extends StatefulWidget {
//   final String projectId;
//   final String organizationId;

//   const ShortlistingPage({
//     Key? key,
//     required this.projectId,
//     required this.organizationId,
//   }) : super(key: key);

//   @override
//   State<ShortlistingPage> createState() => _ShortlistingPageState();
// }

// class _ShortlistingPageState extends State<ShortlistingPage> {
//   late final ShortlistedDesignService _service;

//   final TextEditingController _tagsCtrl = TextEditingController();
//   bool _loadingSite = false;
//   bool _loadingRefs = false;
//   bool _submitting = false;

//   List<Map<String, dynamic>> _siteImages = [];
//   List<Map<String, dynamic>> _referenceImages = [];
//   List<Map<String, dynamic>> _generatedPdfs = [];
//   int? _currentSiteIndex;

//   final Map<String, Set<String>> _selections = {};

//   @override
//   void initState() {
//     super.initState();
//     _service = ShortlistedDesignService(ApiService.dio);
//     print("INIT STATE CALLED");

//     _loadData();
//   }

//   @override
//   void dispose() {
//     _tagsCtrl.dispose();
//     super.dispose();
//   }

//   Future<void> _loadData() async {
//     print("LOAD DATA CALLED");
//     await Future.wait([
//       _loadSiteImages(),
//       _loadReferences(),
//       _loadGeneratedPdfs(),
//     ]);
//   }

//   Future<void> _loadGeneratedPdfs() async {
//     print("🔥 ENTERED _loadGeneratedPdfs");
//     try {
//       final response = await _service.getShortlistedDesigns(widget.projectId);
//       print("✅ RESPONSE OBJECT: $response");
//       print("FULL RESPONSE: ${response.data}");
//       if (response.data['ok'] == true) {
//         setState(
//           () => _generatedPdfs = List<Map<String, dynamic>>.from(
//             response.data['data'] ?? [],
//           ),
//         );
//       }
//     } catch (e) {
//       print("ERROR: $e");
//     }
//   }

//   Future<void> _loadSiteImages() async {
//     setState(() => _loadingSite = true);
//     try {
//       final response = await _service.getSiteImages(widget.projectId);
//       if (response.data['ok'] == true) {
//         setState(() {
//           _siteImages = List<Map<String, dynamic>>.from(
//             response.data['data'] ?? [],
//           );
//           if (_siteImages.isNotEmpty && _currentSiteIndex == null) {
//             _currentSiteIndex = 0;
//           }
//         });
//       }
//     } catch (e) {
//       ToastHelper.showError('Failed to load site images');
//     } finally {
//       setState(() => _loadingSite = false);
//     }
//   }

//   Future<void> _loadReferences({String? tags}) async {
//     setState(() => _loadingRefs = true);
//     try {
//       final response = await _service.getReferenceLibrary(
//         organizationId: widget.organizationId,
//         tagsCsv: tags,
//       );
//       if (response.data['ok'] == true) {
//         setState(() {
//           _referenceImages = List<Map<String, dynamic>>.from(
//             response.data['data'] ?? [],
//           );
//         });
//       }
//     } catch (e) {
//       ToastHelper.showError('Failed to load reference designs');
//     } finally {
//       setState(() => _loadingRefs = false);
//     }
//   }

//   void _applyTags() => _loadReferences(tags: _tagsCtrl.text.trim());

//   void _resetTags() {
//     _tagsCtrl.clear();
//     _loadReferences();
//   }

//   String? get _currentSiteId {
//     if (_currentSiteIndex == null || _currentSiteIndex! >= _siteImages.length)
//       return null;
//     return _siteImages[_currentSiteIndex!]['_id']?.toString();
//   }

//   Set<String> get _selectedForCurrentSite {
//     final sid = _currentSiteId;
//     return sid == null ? <String>{} : (_selections[sid] ?? <String>{});
//   }

//   void _toggleRef(String refId) {
//     final sid = _currentSiteId;
//     if (sid == null) return;
//     setState(() {
//       _selections.putIfAbsent(sid, () => <String>{});
//       if (_selections[sid]!.contains(refId)) {
//         _selections[sid]!.remove(refId);
//       } else {
//         _selections[sid]!.add(refId);
//       }
//     });
//   }

//   Future<void> _generatePdf() async {
//     final selections = _buildSelections();
//     if (selections.isEmpty) {
//       ToastHelper.showError('No selections to submit');
//       return;
//     }

//     setState(() => _submitting = true);
//     try {
//       final response = await _service.uploadSelections(
//         projectId: widget.projectId,
//         selections: selections,
//       );

//       if (response.data['ok'] == true) {
//         ToastHelper.showSuccess('PDF generated successfully');
//         await _loadGeneratedPdfs();
//         setState(() => _selections.clear());
//       } else {
//         ToastHelper.showError(
//           response.data['message'] ?? 'Failed to generate PDF',
//         );
//       }
//     } catch (e) {
//       ToastHelper.showError('Error generating PDF');
//     } finally {
//       setState(() => _submitting = false);
//     }
//   }

//   Future<void> _deletePdf(String pdfId) async {
//     try {
//       final response = await _service.deletePdf(pdfId);
//       if (response.data['ok'] == true) {
//         ToastHelper.showSuccess('PDF deleted');
//         await _loadGeneratedPdfs();
//       }
//     } catch (e) {
//       ToastHelper.showError('Failed to delete PDF');
//     }
//   }

//   Future<void> _openPdf(String url) async {
//     final uri = Uri.parse(url);
//     print("OPEN URL: $url");
//     final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);

//     if (!launched) {
//       ToastHelper.showError('Cannot open PDF');
//     }
//   }

//   Future<void> _downloadPdf(String url) async {
//     final uri = Uri.parse(url);

//     final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);

//     if (!launched) {
//       ToastHelper.showError('Cannot download PDF');
//     }
//   }

//   void _openSiteImageGallery(int index) {
//     final urls = _siteImages
//         .map((img) => img['url']?.toString() ?? '')
//         .where((url) => url.isNotEmpty)
//         .toList();
//     if (urls.isNotEmpty) {
//       Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (context) => ImageGalleryViewer(
//             imageUrls: urls,
//             initialIndex: index,
//             imageTitles: _siteImages
//                 .map((img) => 'Site Image ${_siteImages.indexOf(img) + 1}')
//                 .toList(),
//           ),
//         ),
//       );
//     }
//   }

//   void _openReferenceImageGallery(int index) {
//     final urls = _referenceImages
//         .map((img) => img['url']?.toString() ?? '')
//         .where((url) => url.isNotEmpty)
//         .toList();
//     if (urls.isNotEmpty) {
//       Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (context) => ImageGalleryViewer(
//             imageUrls: urls,
//             initialIndex: index,
//             imageTitles: _referenceImages
//                 .map(
//                   (img) =>
//                       img['name']?.toString() ??
//                       'Reference Image ${_referenceImages.indexOf(img) + 1}',
//                 )
//                 .toList(),
//           ),
//         ),
//       );
//     }
//   }

//   List<Map<String, dynamic>> _buildSelections() {
//     final List<Map<String, dynamic>> result = [];
//     for (final entry in _selections.entries) {
//       final site = _siteImages.firstWhere(
//         (s) => s['_id'] == entry.key,
//         orElse: () => {},
//       );
//       if (site.isEmpty) continue;

//       final refs = entry.value
//           .map(
//             (id) => _referenceImages.firstWhere(
//               (r) => r['_id'] == id,
//               orElse: () => {},
//             ),
//           )
//           .where((r) => r.isNotEmpty)
//           .toList();

//       if (refs.isNotEmpty) {
//         result.add({'siteImage': site, 'referenceImages': refs});
//       }
//     }
//     return result;
//   }

//   @override
//   Widget build(BuildContext context) {
//     final r = ResponsiveHelper(context);
//     print("🔥 BUILD CALLED - SAMPLE DESIGN PAGE");

//     return Scaffold(
//       backgroundColor: const Color(0xFFF5F7FA),
//       appBar: AppBar(
//         backgroundColor: Colors.white,
//         elevation: 1,
//         title: Text(
//           'Shortlist Reference Designs',
//           style: TextStyle(
//             color: const Color(0xFF111827),
//             fontWeight: FontWeight.w800,
//             fontSize: r.getFontSize(18),
//           ),
//         ),
//       ),
//       body: SingleChildScrollView(
//         padding: EdgeInsets.all(r.getSpacing(12)),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               'Filter by Tags',
//               style: TextStyle(
//                 fontSize: r.getFontSize(12),
//                 color: const Color(0xFF6B7280),
//               ),
//             ),
//             SizedBox(height: r.getSpacing(8)),
//             Row(
//               children: [
//                 Expanded(
//                   child: TextField(
//                     controller: _tagsCtrl,
//                     onSubmitted: (_) => _applyTags(),
//                     decoration: InputDecoration(
//                       hintText: 'Enter tags and press Enter',
//                       isDense: true,
//                       contentPadding: EdgeInsets.all(r.getSpacing(12)),
//                       filled: true,
//                       fillColor: Colors.white,
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                     ),
//                   ),
//                 ),
//                 SizedBox(width: r.getSpacing(8)),
//                 OutlinedButton(
//                   onPressed: _resetTags,
//                   child: const Text('Reset'),
//                 ),
//               ],
//             ),
//             SizedBox(height: r.getSpacing(16)),

//             Text(
//               'Site Images',
//               style: TextStyle(
//                 fontSize: r.getFontSize(14),
//                 fontWeight: FontWeight.w800,
//               ),
//             ),
//             SizedBox(height: r.getSpacing(8)),
//             SizedBox(
//               height: 110,
//               child: _loadingSite
//                   ? const Center(child: CircularProgressIndicator())
//                   : _siteImages.isEmpty
//                   ? Container(
//                       decoration: BoxDecoration(
//                         color: Colors.white,
//                         borderRadius: BorderRadius.circular(12),
//                         border: Border.all(color: const Color(0xFFE5E7EB)),
//                       ),
//                       child: const Center(child: Text('No site images')),
//                     )
//                   : ListView.separated(
//                       scrollDirection: Axis.horizontal,
//                       itemCount: _siteImages.length,
//                       separatorBuilder: (_, __) =>
//                           SizedBox(width: r.getSpacing(8)),
//                       itemBuilder: (_, i) {
//                         final s = _siteImages[i];
//                         final selected = _currentSiteIndex == i;
//                         final count = _selections[s['_id']]?.length ?? 0;
//                         return GestureDetector(
//                           onTap: () => setState(() => _currentSiteIndex = i),
//                           child: Stack(
//                             children: [
//                               Container(
//                                 width: 110,
//                                 decoration: BoxDecoration(
//                                   borderRadius: BorderRadius.circular(10),
//                                   border: Border.all(
//                                     color: selected
//                                         ? const Color(0xFF2563EB)
//                                         : const Color(0xFFE5E7EB),
//                                     width: selected ? 2 : 1,
//                                   ),
//                                 ),
//                                 child: ClipRRect(
//                                   borderRadius: BorderRadius.circular(10),
//                                   child: SafeNetworkImage(
//                                     imageUrl: s['url'] ?? '',
//                                     width: 110,
//                                     height: 110,
//                                     fit: BoxFit.cover,
//                                     galleryUrls: _siteImages
//                                         .map(
//                                           (img) => img['url']?.toString() ?? '',
//                                         )
//                                         .where((url) => url.isNotEmpty)
//                                         .toList(),
//                                     galleryIndex: i,
//                                     galleryTitles: _siteImages
//                                         .map(
//                                           (img) =>
//                                               'Site Image ${_siteImages.indexOf(img) + 1}',
//                                         )
//                                         .toList(),
//                                     onTap: () =>
//                                         setState(() => _currentSiteIndex = i),
//                                   ),
//                                 ),
//                               ),
//                               if (count > 0)
//                                 Positioned(
//                                   right: 6,
//                                   top: 6,
//                                   child: Container(
//                                     padding: const EdgeInsets.symmetric(
//                                       horizontal: 8,
//                                       vertical: 4,
//                                     ),
//                                     decoration: BoxDecoration(
//                                       color: const Color(0xFF2563EB),
//                                       borderRadius: BorderRadius.circular(20),
//                                     ),
//                                     child: Text(
//                                       '$count',
//                                       style: const TextStyle(
//                                         color: Colors.white,
//                                         fontWeight: FontWeight.w700,
//                                         fontSize: 12,
//                                       ),
//                                     ),
//                                   ),
//                                 ),
//                             ],
//                           ),
//                         );
//                       },
//                     ),
//             ),

//             SizedBox(height: r.getSpacing(16)),

//             Text(
//               'Reference Designs',
//               style: TextStyle(
//                 fontSize: r.getFontSize(14),
//                 fontWeight: FontWeight.w800,
//               ),
//             ),
//             SizedBox(height: r.getSpacing(8)),
//             Container(
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(12),
//                 border: Border.all(color: const Color(0xFFE5E7EB)),
//               ),
//               padding: EdgeInsets.all(r.getSpacing(10)),
//               child: _loadingRefs
//                   ? const Center(child: CircularProgressIndicator())
//                   : _referenceImages.isEmpty
//                   ? _buildReferenceDesignsEmpty(r, context)
//                   : GridView.builder(
//                       shrinkWrap: true,
//                       physics: const NeverScrollableScrollPhysics(),
//                       itemCount: _referenceImages.length,
//                       gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//                         crossAxisCount: 3,
//                         mainAxisSpacing: r.getSpacing(8),
//                         crossAxisSpacing: r.getSpacing(8),
//                         childAspectRatio: 1,
//                       ),
//                       itemBuilder: (_, i) {
//                         final ref = _referenceImages[i];
//                         final refId = ref['_id']?.toString() ?? '';
//                         final sel = _selectedForCurrentSite.contains(refId);
//                         return GestureDetector(
//                           onTap: () => _toggleRef(refId),
//                           child: Stack(
//                             children: [
//                               Container(
//                                 decoration: BoxDecoration(
//                                   borderRadius: BorderRadius.circular(10),
//                                   border: Border.all(
//                                     color: sel
//                                         ? const Color(0xFF2563EB)
//                                         : const Color(0xFFE5E7EB),
//                                     width: sel ? 2 : 1,
//                                   ),
//                                 ),
//                                 child: ClipRRect(
//                                   borderRadius: BorderRadius.circular(10),
//                                   child: SafeNetworkImage(
//                                     imageUrl: ref['url'] ?? '',
//                                     fit: BoxFit.cover,
//                                     galleryUrls: _referenceImages
//                                         .map(
//                                           (img) => img['url']?.toString() ?? '',
//                                         )
//                                         .where((url) => url.isNotEmpty)
//                                         .toList(),
//                                     galleryIndex: i,
//                                     galleryTitles: _referenceImages
//                                         .map(
//                                           (img) =>
//                                               img['name']?.toString() ??
//                                               'Reference Image ${_referenceImages.indexOf(img) + 1}',
//                                         )
//                                         .toList(),
//                                     onTap: () => _toggleRef(refId),
//                                   ),
//                                 ),
//                               ),
//                               Positioned(
//                                 right: 6,
//                                 top: 6,
//                                 child: Container(
//                                   padding: const EdgeInsets.all(6),
//                                   decoration: BoxDecoration(
//                                     color: sel
//                                         ? const Color(0xFF2563EB)
//                                         : Colors.white,
//                                     borderRadius: BorderRadius.circular(20),
//                                     border: Border.all(
//                                       color: const Color(0xFFE5E7EB),
//                                     ),
//                                   ),
//                                   child: Icon(
//                                     Icons.check,
//                                     size: 14,
//                                     color: sel
//                                         ? Colors.white
//                                         : const Color(0xFF9CA3AF),
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         );
//                       },
//                     ),
//             ),

//             SizedBox(height: r.getSpacing(16)),
//             SizedBox(
//               width: double.infinity,
//               height: 46,
//               child: ElevatedButton.icon(
//                 onPressed: _submitting ? null : _generatePdf,
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: const Color(0xFF2563EB),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                 ),
//                 icon: _submitting
//                     ? const SizedBox(
//                         width: 18,
//                         height: 18,
//                         child: CircularProgressIndicator(
//                           color: Colors.white,
//                           strokeWidth: 2,
//                         ),
//                       )
//                     : const Icon(Icons.picture_as_pdf),
//                 label: Text(
//                   _submitting ? 'Generating...' : 'Generate Shortlist PDF',
//                 ),
//               ),
//             ),

//             if (_generatedPdfs.isNotEmpty) ...[
//               SizedBox(height: r.getSpacing(24)),
//               Text(
//                 'Generated PDFs',
//                 style: TextStyle(
//                   fontSize: r.getFontSize(14),
//                   fontWeight: FontWeight.w800,
//                 ),
//               ),
//               SizedBox(height: r.getSpacing(8)),
//               ListView.builder(
//                 shrinkWrap: true,
//                 physics: const NeverScrollableScrollPhysics(),
//                 itemCount: _generatedPdfs.length,
//                 itemBuilder: (_, i) {
//                   final pdf = _generatedPdfs[i];

//                   //FIX: use the actual PDF URL field, not siteImage URL
//                   final pdfUrl = (pdf['pdfLink'] is Map)
//                       ? pdf['pdfLink']['url']?.toString() ?? ''
//                       : pdf['pdfLink']?.toString() ?? '';
//                   print("pdfLink value: ${pdf['pdfLink']}");
//                   print("pdfLink type: ${pdf['pdfLink'].runtimeType}");
//                   // 🔍 Add this once to confirm your API field name, then remove
//                   print("PDF keys: ${pdf.keys} | resolved url: $pdfUrl");

//                   return Container(
//                     margin: EdgeInsets.only(bottom: r.getSpacing(8)),
//                     padding: EdgeInsets.all(r.getSpacing(12)),
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       borderRadius: BorderRadius.circular(8),
//                       border: Border.all(color: const Color(0xFFE5E7EB)),
//                     ),
//                     child: Row(
//                       children: [
//                         const Icon(
//                           Icons.picture_as_pdf,
//                           color: Color(0xFFEF4444),
//                           size: 32,
//                         ),
//                         SizedBox(width: r.getSpacing(12)),
//                         Expanded(
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               const Text(
//                                 'Shortlist PDF',
//                                 style: TextStyle(
//                                   fontWeight: FontWeight.w600,
//                                   fontSize: 14,
//                                 ),
//                               ),
//                               if (pdf['createdAt'] != null)
//                                 Text(
//                                   pdf['createdAt'].toString().substring(0, 10),
//                                   style: const TextStyle(
//                                     fontSize: 12,
//                                     color: Colors.grey,
//                                   ),
//                                 ),
//                             ],
//                           ),
//                         ),
//                         IconButton(
//                           icon: const Icon(
//                             Icons.visibility,
//                             color: Color(0xFF2563EB),
//                           ),
//                           tooltip: 'View PDF',
//                           onPressed: pdfUrl.isEmpty
//                               ? () => ToastHelper.showError("PDF URL missing")
//                               : () => _openPdf(pdfUrl),
//                         ),
//                         IconButton(
//                           icon: const Icon(
//                             Icons.download,
//                             color: Color(0xFF10B981),
//                           ),
//                           tooltip: 'Download PDF',
//                           onPressed: pdfUrl.isEmpty
//                               ? () => ToastHelper.showError("PDF URL missing")
//                               : () => _downloadPdf(pdfUrl),
//                         ),
//                         IconButton(
//                           icon: const Icon(Icons.delete, color: Colors.red),
//                           tooltip: 'Delete PDF',
//                           onPressed: () {
//                             // ✅ FIX: null-safe id
//                             final id = pdf['_id']?.toString() ?? '';
//                             if (id.isEmpty) return;
//                             _deletePdf(id);
//                           },
//                         ),
//                       ],
//                     ),
//                   );
//                 },
//               ),
//             ],
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildReferenceDesignsEmpty(ResponsiveHelper r, BuildContext context) {
//     return Center(
//       child: Padding(
//         padding: const EdgeInsets.symmetric(vertical: 32),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Icon(
//               Icons.inventory_2,
//               size: r.getIconSize(42),
//               color: const Color(0xFF2563EB),
//             ),
//             SizedBox(height: r.getSpacing(12)),
//             Text(
//               "No Reference Images Available",
//               style: TextStyle(
//                 color: const Color(0xFF2563EB),
//                 fontWeight: FontWeight.w600,
//                 fontSize: r.getFontSize(16),
//               ),
//             ),
//             SizedBox(height: r.getSpacing(8)),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 const Text("Upload the images in the "),
//                 GestureDetector(
//                   onTap: () {
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                         builder: (_) => ReferenceDesignsPage(
//                           organizationId: widget.organizationId,
//                         ),
//                       ),
//                     );
//                   },
//                   child: Text(
//                     "Reference Design",
//                     style: const TextStyle(
//                       color: Color(0xFF2563EB),
//                       decoration: TextDecoration.underline,
//                       fontWeight: FontWeight.w500,
//                     ),
//                   ),
//                 ),
//                 const Text(" section"),
//               ],
//             ),
//             SizedBox(height: r.getSpacing(2)),
//             Text(
//               "Select multiple Reference images after selecting \"Confirm Selection\" to add images 🚀",
//               textAlign: TextAlign.center,
//               style: TextStyle(
//                 fontSize: r.getFontSize(13),
//                 color: const Color(0xFF374151),
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:vertical_living/views/reference_designs.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/services/design/shortlist_siteimages.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/widgets/image_gallery_viewer.dart';
import 'package:vertical_living/widgets/safe_network_image.dart';

// ─── UI tokens (mirrors site_measurement_page.dart) ──────────────────────────
const _gradient = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFF5B89FF), Color(0xFFA4B9FF)],
);
const _accentBlue = Color(0xFF5B89FF);
const _textPrimary = Color(0xFF343D49);
const _textSecond = Color(0xFF64748B);
const _textMuted = Color(0xFF94A3B8);
const _bgCard = Color(0xFFF8FAFF);
const _bgItem = Color(0xFFF1F5FF);
const _borderColor = Color(0xFF5B89FF);
// ─────────────────────────────────────────────────────────────────────────────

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
    } catch (_) {}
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
    } catch (_) {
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
        setState(
          () => _referenceImages = List<Map<String, dynamic>>.from(
            response.data['data'] ?? [],
          ),
        );
      }
    } catch (_) {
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
    } catch (_) {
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
    } catch (_) {
      ToastHelper.showError('Failed to delete PDF');
    }
  }

  Future<void> _openPdf(String url) async {
    final launched = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!launched) ToastHelper.showError('Cannot open PDF');
  }

  Future<void> _downloadPdf(String url) async {
    final launched = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!launched) ToastHelper.showError('Cannot download PDF');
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
      if (refs.isNotEmpty)
        result.add({'siteImage': site, 'referenceImages': refs});
    }
    return result;
  }

  // ═══════════════════════════════════════════════════════════════════════════
  //  BUILD
  // ═══════════════════════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);

    return Scaffold(
      backgroundColor: _bgItem,

      // ── AppBar ──────────────────────────────────────────────────────────
      appBar: AppBar(
        backgroundColor: _bgItem,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _borderColor.withOpacity(0.2)),
            ),
            child: const Icon(
              Icons.arrow_back_ios_new,
              size: 16,
              color: _textSecond,
            ),
          ),
        ),
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Shortlist Designs',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: r.getFontSize(17),
                fontWeight: FontWeight.w500,
                color: _textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    gradient: _gradient,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                ShaderMask(
                  shaderCallback: (b) => _gradient.createShader(b),
                  child: Text(
                    'Reference Designs',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.getFontSize(11),
                      color: Colors.white,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),

      // ── Bottom — Generate PDF button ─────────────────────────────────────
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: GestureDetector(
          onTap: _submitting ? null : _generatePdf,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: _submitting
                  ? const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFF9CB3FF), Color(0xFFC8D5FF)],
                    )
                  : const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0xFF5887FF),
                        Color(0xFFA0B6FF),
                        Color(0xFFA4B9FF),
                      ],
                      stops: [0.0, 0.5, 1.0],
                    ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF5887FF).withOpacity(0.30),
                  blurRadius: 18,
                  spreadRadius: 1,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _submitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.picture_as_pdf, color: Colors.white),
                  const SizedBox(width: 8),
                  Text(
                    _submitting ? 'Generating...' : 'Generate Shortlist PDF',
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),

      // ── Body ─────────────────────────────────────────────────────────────
      body: RefreshIndicator(
        color: _accentBlue,
        onRefresh: _loadData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.all(r.getSpacing(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Tag Filter Card ────────────────────────────────────────
              _buildTagFilterCard(r),

              SizedBox(height: r.getSpacing(16)),

              // ── Site Images ────────────────────────────────────────────
              _buildSectionHeader(
                'Site Images',
                Icons.photo_library_outlined,
                r,
              ),
              SizedBox(height: r.getSpacing(10)),
              _buildSiteImagesRow(r),

              SizedBox(height: r.getSpacing(16)),

              // ── Reference Designs ──────────────────────────────────────
              _buildSectionHeader('Reference Designs', Icons.auto_awesome, r),
              SizedBox(height: r.getSpacing(10)),
              _buildReferenceGrid(r),

              // ── Generated PDFs ─────────────────────────────────────────
              if (_generatedPdfs.isNotEmpty) ...[
                SizedBox(height: r.getSpacing(16)),
                _buildSectionHeader('Generated PDFs', Icons.picture_as_pdf, r),
                SizedBox(height: r.getSpacing(10)),
                _buildPdfList(r),
              ],

              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }

  // ── Section header ────────────────────────────────────────────────────────

  Widget _buildSectionHeader(String title, IconData icon, ResponsiveHelper r) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            gradient: _gradient,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(child: Icon(icon, color: Colors.white, size: 16)),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: r.getFontSize(14),
            fontWeight: FontWeight.w600,
            color: _textPrimary,
          ),
        ),
      ],
    );
  }

  // ── Tag filter card ───────────────────────────────────────────────────────

  Widget _buildTagFilterCard(ResponsiveHelper r) {
    return Container(
      padding: EdgeInsets.all(r.getSpacing(14)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ShaderMask(
                shaderCallback: (b) => _gradient.createShader(b),
                child: const Icon(
                  Icons.label_outline,
                  color: Colors.white,
                  size: 18,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Filter by Tags',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.getFontSize(13),
                  fontWeight: FontWeight.w600,
                  color: _textPrimary,
                ),
              ),
            ],
          ),
          SizedBox(height: r.getSpacing(10)),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _tagsCtrl,
                  onSubmitted: (_) => _applyTags(),
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    color: _textPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Enter tags and press Enter…',
                    hintStyle: const TextStyle(
                      fontFamily: 'Poppins',
                      color: _textMuted,
                    ),
                    isDense: true,
                    contentPadding: EdgeInsets.all(r.getSpacing(12)),
                    filled: true,
                    fillColor: _bgItem,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              SizedBox(width: r.getSpacing(8)),
              // Apply button
              GestureDetector(
                onTap: _applyTags,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: const BoxDecoration(
                    gradient: _gradient,
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                  ),
                  child: Text(
                    'Apply',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.getFontSize(12),
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
              SizedBox(width: r.getSpacing(6)),
              // Reset button
              GestureDetector(
                onTap: _resetTags,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: _bgItem,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: _borderColor.withOpacity(0.25)),
                  ),
                  child: Text(
                    'Reset',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.getFontSize(12),
                      color: _textSecond,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Site images row ───────────────────────────────────────────────────────

  Widget _buildSiteImagesRow(ResponsiveHelper r) {
    if (_loadingSite) {
      return const Center(child: CircularProgressIndicator(color: _accentBlue));
    }
    if (_siteImages.isEmpty) {
      return Container(
        height: 110,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _borderColor.withOpacity(0.15)),
        ),
        child: Center(
          child: Text(
            'No site images',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: r.getFontSize(13),
              color: _textMuted,
            ),
          ),
        ),
      );
    }

    return SizedBox(
      height: 110,
      child: ListView.separated(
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
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 110,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: selected
                          ? _accentBlue
                          : _borderColor.withOpacity(0.15),
                      width: selected ? 2.5 : 1,
                    ),
                    boxShadow: selected
                        ? [
                            BoxShadow(
                              color: _accentBlue.withOpacity(0.25),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ]
                        : [],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(11),
                    child: SafeNetworkImage(
                      imageUrl: s['url'] ?? '',
                      width: 110,
                      height: 110,
                      fit: BoxFit.cover,
                      galleryUrls: _siteImages
                          .map((img) => img['url']?.toString() ?? '')
                          .where((u) => u.isNotEmpty)
                          .toList(),
                      galleryIndex: i,
                      galleryTitles: _siteImages
                          .map(
                            (img) =>
                                'Site Image ${_siteImages.indexOf(img) + 1}',
                          )
                          .toList(),
                      onTap: () => setState(() => _currentSiteIndex = i),
                    ),
                  ),
                ),
                if (count > 0)
                  Positioned(
                    right: 6,
                    top: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        gradient: _gradient,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: _accentBlue.withOpacity(0.4),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                      child: Text(
                        '$count',
                        style: const TextStyle(
                          color: Colors.white,
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w700,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ── Reference designs grid ────────────────────────────────────────────────

  Widget _buildReferenceGrid(ResponsiveHelper r) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: EdgeInsets.all(r.getSpacing(12)),
      child: _loadingRefs
          ? const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: CircularProgressIndicator(color: _accentBlue),
              ),
            )
          : _referenceImages.isEmpty
          ? _buildReferenceEmpty(r)
          : GridView.builder(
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
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: sel
                                ? _accentBlue
                                : _borderColor.withOpacity(0.15),
                            width: sel ? 2.5 : 1,
                          ),
                          boxShadow: sel
                              ? [
                                  BoxShadow(
                                    color: _accentBlue.withOpacity(0.2),
                                    blurRadius: 6,
                                  ),
                                ]
                              : [],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(9),
                          child: SafeNetworkImage(
                            imageUrl: ref['url'] ?? '',
                            fit: BoxFit.cover,
                            galleryUrls: _referenceImages
                                .map((img) => img['url']?.toString() ?? '')
                                .where((u) => u.isNotEmpty)
                                .toList(),
                            galleryIndex: i,
                            galleryTitles: _referenceImages
                                .map(
                                  (img) =>
                                      img['name']?.toString() ??
                                      'Reference Image ${_referenceImages.indexOf(img) + 1}',
                                )
                                .toList(),
                            onTap: () => _toggleRef(refId),
                          ),
                        ),
                      ),
                      Positioned(
                        right: 6,
                        top: 6,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            gradient: sel ? _gradient : null,
                            color: sel ? null : Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: sel
                                  ? Colors.transparent
                                  : _borderColor.withOpacity(0.2),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.08),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.check,
                            size: 13,
                            color: sel ? Colors.white : _textMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  // ── Reference empty state ─────────────────────────────────────────────────

  Widget _buildReferenceEmpty(ResponsiveHelper r) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 36),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ShaderMask(
              shaderCallback: (b) => _gradient.createShader(b),
              child: Icon(
                Icons.inventory_2,
                size: r.getIconSize(48),
                color: Colors.white,
              ),
            ),
            SizedBox(height: r.getSpacing(12)),
            Text(
              'No Reference Images Available',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
                fontSize: r.getFontSize(15),
                color: _textPrimary,
              ),
            ),
            SizedBox(height: r.getSpacing(8)),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Upload images in the ',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.getFontSize(13),
                    color: _textSecond,
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ReferenceDesignsPage(
                        organizationId: widget.organizationId,
                      ),
                    ),
                  ),
                  child: ShaderMask(
                    shaderCallback: (b) => _gradient.createShader(b),
                    child: Text(
                      'Reference Design',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: r.getFontSize(13),
                        color: Colors.white,
                        decoration: TextDecoration.underline,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                Text(
                  ' section',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.getFontSize(13),
                    color: _textSecond,
                  ),
                ),
              ],
            ),
            SizedBox(height: r.getSpacing(6)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Select multiple reference images after selecting "Confirm Selection" to add images 🚀',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.getFontSize(12),
                  color: _textMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Generated PDFs list ───────────────────────────────────────────────────

  Widget _buildPdfList(ResponsiveHelper r) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _generatedPdfs.length,
      itemBuilder: (_, i) {
        final pdf = _generatedPdfs[i];
        final pdfUrl = (pdf['pdfLink'] is Map)
            ? pdf['pdfLink']['url']?.toString() ?? ''
            : pdf['pdfLink']?.toString() ?? '';

        return Container(
          margin: EdgeInsets.only(bottom: r.getSpacing(10)),
          padding: EdgeInsets.all(r.getSpacing(14)),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              // PDF icon with gradient bg
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEEEE),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Center(
                  child: Icon(
                    Icons.picture_as_pdf,
                    color: Color(0xFFEF4444),
                    size: 22,
                  ),
                ),
              ),
              SizedBox(width: r.getSpacing(12)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Shortlist PDF',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                        fontSize: r.getFontSize(13),
                        color: _textPrimary,
                      ),
                    ),
                    if (pdf['createdAt'] != null)
                      Text(
                        pdf['createdAt'].toString().substring(0, 10),
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: r.getFontSize(11),
                          color: _textMuted,
                        ),
                      ),
                  ],
                ),
              ),
              // Action buttons
              _pdfAction(
                icon: Icons.visibility,
                gradient: _gradient,
                onTap: pdfUrl.isEmpty
                    ? () => ToastHelper.showError('PDF URL missing')
                    : () => _openPdf(pdfUrl),
              ),
              SizedBox(width: r.getSpacing(6)),
              _pdfAction(
                icon: Icons.download,
                gradient: const LinearGradient(
                  colors: [Color(0xFF10B981), Color(0xFF34D399)],
                ),
                onTap: pdfUrl.isEmpty
                    ? () => ToastHelper.showError('PDF URL missing')
                    : () => _downloadPdf(pdfUrl),
              ),
              SizedBox(width: r.getSpacing(6)),
              _pdfAction(
                icon: Icons.delete,
                gradient: const LinearGradient(
                  colors: [Color(0xFFEF4444), Color(0xFFFCA5A5)],
                ),
                onTap: () {
                  final id = pdf['_id']?.toString() ?? '';
                  if (id.isNotEmpty) _deletePdf(id);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _pdfAction({
    required IconData icon,
    required LinearGradient gradient,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(child: Icon(icon, color: Colors.white, size: 16)),
      ),
    );
  }
}
