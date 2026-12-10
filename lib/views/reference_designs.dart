// import 'package:flutter/material.dart';
// import 'package:file_picker/file_picker.dart';
// import 'package:dio/dio.dart';
// import 'package:open_filex/open_filex.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'package:path_provider/path_provider.dart';
// import 'dart:io';
// import 'package:vertical_living/services/core/api_service_auth.dart';
// import 'package:vertical_living/services/design/reference_Design_apis.dart';
// import 'package:vertical_living/services/work/work_schedule_apis.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'dart:async';
// import 'package:vertical_living/widgets/safe_network_image.dart';

// class ReferenceDesignsPage extends StatefulWidget {
//   final String organizationId;
//   const ReferenceDesignsPage({Key? key, required this.organizationId}) : super(key: key);

//   @override
//   _ReferenceDesignsPageState createState() => _ReferenceDesignsPageState();
// }

// class _ReferenceDesignsPageState extends State<ReferenceDesignsPage> {
//   final TextEditingController _categoryController = TextEditingController();
//   late final ReferenceDesignService _service;
//   List<String> categories = [];
//   List<Map<String, dynamic>> images = [];
//   List<Map<String, dynamic>> pdfs = [];
//   bool _loading = false;
//   bool _uploading = false;

//   @override
//   void initState() {
//     super.initState();
//     _service = ReferenceDesignService(ApiService.dio);
//     _loadImages();

//   }

//   Future<void> _loadImages() async {
//     setState(() => _loading = true);
//     try {
//       final response = await _service.getReferenceImages(organizationId: widget.organizationId);

//       if (response.data['ok'] == true) {
//         final data = response.data['data'];

//         List<Map<String, dynamic>> loadedImages = [];
//         List<Map<String, dynamic>> loadedPdfs = [];

//         if (data is Map) {

//           if (data['referenceImages'] is List) {

//             final allFiles = List<Map<String, dynamic>>.from(data['referenceImages']);
//             loadedImages = allFiles.where((file) => _isImageFile(file['url'] ?? '')).toList();
//             loadedPdfs = allFiles.where((file) => _isPdfFile(file['url'] ?? '')).toList();
//           } else if (data['uploads'] is List) {

//             final allFiles = List<Map<String, dynamic>>.from(data['uploads']);
//             loadedImages = allFiles.where((file) => _isImageFile(file['url'] ?? '')).toList();
//             loadedPdfs = allFiles.where((file) => _isPdfFile(file['url'] ?? '')).toList();
//           }
//         } else if (data is List) {

//           final allFiles = List<Map<String, dynamic>>.from(data);
//           loadedImages = allFiles.where((file) => _isImageFile(file['url'] ?? '')).toList();
//           loadedPdfs = allFiles.where((file) => _isPdfFile(file['url'] ?? '')).toList();
//         }

//         setState(() {
//           images = loadedImages;
//           pdfs = loadedPdfs;
//         });
//       } else {

//       }
//     } catch (e, stackTrace) {

//       ToastHelper.showError('Failed to load images');
//     } finally {
//       setState(() => _loading = false);
//     }
//   }

//   void _addCategory(String value) {
//     if (value.trim().isNotEmpty && !categories.contains(value.trim())) {
//       setState(() => categories.add(value.trim()));
//       _categoryController.clear();
//     }
//   }

//   Future<void> _browseFiles({bool isPdf = false}) async {
//     final result = await FilePicker.platform.pickFiles(
//       allowMultiple: true,
//       type: isPdf ? FileType.custom : FileType.image,
//       allowedExtensions: isPdf ? ['pdf'] : null,
//     );
//     if (result != null) await _uploadFiles(result.files, isPdf: isPdf);
//   }

//   bool _isImageFile(String url) {
//     final ext = url.toLowerCase().split('.').last;
//     return ['jpg', 'jpeg', 'png', 'gif', 'webp'].contains(ext);
//   }

//   bool _isPdfFile(String url) {
//     return url.toLowerCase().endsWith('.pdf');
//   }

//   Future<void> _uploadFiles(List<PlatformFile> files, {bool isPdf = false}) async {
//     setState(() => _uploading = true);
//     try {
//       final multipartFiles = await Future.wait(files.map((f) => MultipartFile.fromFile(f.path!, filename: f.name)));

//       final response = await _service.uploadReferenceImages(
//         organizationId: widget.organizationId,
//         files: multipartFiles,
//         tags: categories.isEmpty ? ['general'] : categories,
//       );

//       if (response.data['ok'] == true) {
//         ToastHelper.showSuccess('${isPdf ? 'PDFs' : 'Images'} uploaded successfully');
//         setState(() => categories.clear());
//         // Force immediate refresh
//         await Future.delayed(Duration(milliseconds: 500));
//         await _loadImages();
//       } else {
//         ToastHelper.showError(response.data['message'] ?? 'Upload failed');
//       }
//     } catch (e) {

//       ToastHelper.showError('Failed to upload images');
//     } finally {
//       setState(() => _uploading = false);
//     }
//   }

//   Future<void> _deleteImage(String imageId) async {
//     try {
//       final response = await _service.deleteReferenceImage(organizationId: widget.organizationId, imageId: imageId);
//       if (response.data['ok'] == true) {
//         ToastHelper.showSuccess('File deleted');
//         // Force immediate refresh
//         await Future.delayed(Duration(milliseconds: 300));
//         await _loadImages();
//       } else {
//         final errorMessage = response.data['message'] ?? 'Failed to delete file';
//         ToastHelper.showError(errorMessage);
//       }
//     } catch (e) {
//       final errorMessage = e is Exception ? e.toString().replaceFirst('Exception: ', '') : 'Failed to delete file';
//       ToastHelper.showError(errorMessage);
//     }
//   }

//   Future<void> _viewPdf(String url, String fileName) async => _openPdf(url);

//   Future<void> _downloadPdf(String url, [String? fileName]) async {
//     try {

//       ToastHelper.showSuccess('Starting download...');

//       final dio = Dio();
//       final finalFileName = fileName ?? 'document_${DateTime.now().millisecondsSinceEpoch}.pdf';

//       Directory? dir;
//       if (Platform.isAndroid) {
//         dir = Directory('/storage/emulated/0/Download');
//         if (!await dir.exists()) {
//           dir = await getExternalStorageDirectory();
//         }
//       } else {
//         dir = await getApplicationDocumentsDirectory();
//       }

//       final filePath = '${dir!.path}/$finalFileName';

//       await dio.download(url, filePath);
//       ToastHelper.showSuccess('PDF downloaded successfully');

//       // Try to open the downloaded file
//       final result = await OpenFilex.open(filePath);
//       if (result.type != ResultType.done) {

//         ToastHelper.showError('PDF downloaded but cannot open: ${result.message}');
//       }
//     } catch (e) {

//       ToastHelper.showError('Failed to download PDF: ${e.toString()}');
//     }
//   }

//   Future<void> _openPdf(String url) async {
//     try {

//       final uri = Uri.parse(url);

//       if (await canLaunchUrl(uri)) {
//         final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
//         if (launched) {
//           ToastHelper.showSuccess('PDF opened');
//         } else {
//           ToastHelper.showError('Failed to open PDF');
//         }
//       } else {
//         ToastHelper.showError('Cannot open PDF - no app available');
//       }
//     } catch (e) {

//       ToastHelper.showError('Failed to open PDF: ${e.toString()}');
//     }
//   }

//   void _openImageGallery(int initialIndex) {

//     final imageUrls = images.map((img) => img['url']?.toString() ?? '').where((url) => url.isNotEmpty).toList();
//     final imageTitles = images.map((img) => img['name']?.toString() ?? 'Reference Image ${images.indexOf(img) + 1}').toList();

//     if (imageUrls.isNotEmpty) {

//       ToastHelper.showSuccess('Opening image gallery');
//       showModalBottomSheet(
//         context: context,
//         isScrollControlled: true,
//         backgroundColor: Colors.black,
//         builder: (context) => Container(
//           height: MediaQuery.of(context).size.height,
//           child: Stack(
//             children: [
//               PageView.builder(
//                 controller: PageController(initialPage: initialIndex),
//                 itemCount: imageUrls.length,
//                 itemBuilder: (context, index) {
//                   return InteractiveViewer(
//                     child: Center(
//                       child: Image.network(
//                         imageUrls[index],
//                         fit: BoxFit.contain,
//                         errorBuilder: (context, error, stackTrace) => Center(
//                           child: Column(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: [
//                               Icon(Icons.broken_image, color: Colors.white, size: 60),
//                               SizedBox(height: 16),
//                               Text('Image not available', style: TextStyle(color: Colors.white)),
//                             ],
//                           ),
//                         ),
//                       ),
//                     ),
//                   );
//                 },
//               ),
//               Positioned(
//                 top: 40,
//                 right: 20,
//                 child: IconButton(
//                   onPressed: () => Navigator.pop(context),
//                   icon: Icon(Icons.close, color: Colors.white, size: 30),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Reference Designs', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
//         backgroundColor: Colors.white,
//         elevation: 1,
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text('Enter Tags', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
//             const SizedBox(height: 8),
//             TextField(
//               controller: _categoryController,
//               onSubmitted: _addCategory,
//               decoration: InputDecoration(
//                 hintText: 'Type tag and press Enter',
//                 border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//                 contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//               ),
//             ),
//             if (categories.isNotEmpty) ...[
//               const SizedBox(height: 8),
//               Wrap(
//                 spacing: 8,
//                 children: categories.map((c) => Chip(
//                   label: Text(c),
//                   onDeleted: () => setState(() => categories.remove(c)),
//                 )).toList(),
//               ),
//             ],
//             const SizedBox(height: 24),

//             // Image Upload Section
//             GestureDetector(
//               onTap: _uploading ? null : () => _browseFiles(isPdf: false),
//               child: Container(
//                 width: double.infinity,
//                 height: 140,
//                 decoration: BoxDecoration(
//                   border: Border.all(color: Colors.grey.shade300, width: 1.5),
//                   borderRadius: BorderRadius.circular(12),
//                   color: Colors.grey.shade50,
//                 ),
//                 child: _uploading
//                     ? const Center(child: CircularProgressIndicator())
//                     : Column(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           const Text('Drag & drop reference images here or', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
//                           const SizedBox(height: 8),
//                           ElevatedButton(
//                             onPressed: () => _browseFiles(isPdf: false),
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor: Colors.white,
//                               side: BorderSide(color: Colors.blue.shade300),
//                               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//                             ),
//                             child: Text('Browse Images', style: TextStyle(color: Colors.blue.shade600)),
//                           ),
//                           const SizedBox(height: 8),
//                           Text('Accepted: JPG/PNG/WebP', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
//                         ],
//                       ),
//               ),
//             ),

//             const SizedBox(height: 16),

//             // PDF Upload Section
//             GestureDetector(
//               onTap: _uploading ? null : () => _browseFiles(isPdf: true),
//               child: Container(
//                 width: double.infinity,
//                 height: 140,
//                 decoration: BoxDecoration(
//                   border: Border.all(color: Colors.red.shade300, width: 1.5),
//                   borderRadius: BorderRadius.circular(12),
//                   color: Colors.red.shade50,
//                 ),
//                 child: _uploading
//                     ? const Center(child: CircularProgressIndicator())
//                     : Column(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           const Text('Drag & drop PDF files here or', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
//                           const SizedBox(height: 8),
//                           ElevatedButton(
//                             onPressed: () => _browseFiles(isPdf: true),
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor: Colors.white,
//                               side: BorderSide(color: Colors.red.shade300),
//                               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//                             ),
//                             child: Text('Browse PDFs', style: TextStyle(color: Colors.red.shade600)),
//                           ),
//                           const SizedBox(height: 8),
//                           Text('Accepted: PDF files only', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
//                         ],
//                       ),
//               ),
//             ),

//             const SizedBox(height: 32),
//             const Text('Images', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
//             const SizedBox(height: 16),
//             _loading
//                 ? const Center(child: CircularProgressIndicator())
//                 : images.isEmpty
//                     ? Center(
//                         child: Column(
//                           children: [
//                             Icon(Icons.image, size: 60, color: Colors.grey.shade400),
//                             const SizedBox(height: 12),
//                             Text('No Images Found', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16, color: Colors.blue.shade700)),
//                             const SizedBox(height: 6),
//                             Text('Please upload images', style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
//                           ],
//                         ),
//                       )
//                     : GridView.builder(
//                         shrinkWrap: true,
//                         physics: const NeverScrollableScrollPhysics(),
//                         itemCount: images.length,
//                         gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                           crossAxisCount: 3,
//                           crossAxisSpacing: 12,
//                           mainAxisSpacing: 12,
//                           childAspectRatio: 1,
//                         ),
//                         itemBuilder: (context, index) {
//                           final image = images[index];
//                           final imageId = image['_id']?.toString() ?? '';
//                           return Stack(
//                             children: [
//                               GestureDetector(
//                                 onTap: () => _openImageGallery(index),
//                                 child: Container(
//                                   width: double.infinity,
//                                   height: double.infinity,
//                                   decoration: BoxDecoration(
//                                     borderRadius: BorderRadius.circular(10),
//                                     color: Colors.grey[200],
//                                   ),
//                                   child: ClipRRect(
//                                     borderRadius: BorderRadius.circular(10),
//                                     child: Image.network(
//                                       image['url'] ?? '',
//                                       fit: BoxFit.cover,
//                                       errorBuilder: (context, error, stackTrace) {

//                                         return Container(
//                                           color: Colors.grey[300],
//                                           child: Column(
//                                             mainAxisAlignment: MainAxisAlignment.center,
//                                             children: [
//                                               Icon(Icons.broken_image, color: Colors.grey[600], size: 30),
//                                               SizedBox(height: 4),
//                                               Text('Image not available',
//                                                 style: TextStyle(color: Colors.grey[600], fontSize: 10),
//                                                 textAlign: TextAlign.center,
//                                               ),
//                                             ],
//                                           ),
//                                         );
//                                       },
//                                       loadingBuilder: (context, child, loadingProgress) {
//                                         if (loadingProgress == null) return child ?? Container();
//                                         return Container(
//                                           color: Colors.grey[200],
//                                           child: Center(
//                                             child: CircularProgressIndicator(
//                                               strokeWidth: 2,
//                                               value: loadingProgress.expectedTotalBytes != null
//                                                   ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
//                                                   : null,
//                                             ),
//                                           ),
//                                         );
//                                       },
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                               // Delete button overlay (top right)
//                               Positioned(
//                                 right: 6,
//                                 top: 6,
//                                 child: Material(
//                                   color: Colors.white.withOpacity(0.9),
//                                   shape: const CircleBorder(),
//                                   elevation: 4,
//                                   child: InkWell(
//                                     customBorder: const CircleBorder(),
//                                     onTap: imageId.isEmpty ? null : () => _deleteImage(imageId),
//                                     child: Padding(
//                                       padding: const EdgeInsets.all(6),
//                                       child: Icon(
//                                         Icons.delete,
//                                         color: Colors.red,
//                                         size: 22,
//                                       ),
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           );
//                         },
//                       ),

//             const SizedBox(height: 32),
//             const Text('PDF Documents', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
//             const SizedBox(height: 16),
//             _loading
//                 ? const Center(child: CircularProgressIndicator())
//                 : pdfs.isEmpty
//                     ? Center(
//                         child: Column(
//                           children: [
//                             Icon(Icons.picture_as_pdf, size: 60, color: Colors.grey.shade400),
//                             const SizedBox(height: 12),
//                             Text('No PDFs Found', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16, color: Colors.red.shade700)),
//                             const SizedBox(height: 6),
//                             Text('Please upload PDF files', style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
//                           ],
//                         ),
//                       )
//                     : ListView.builder(
//                         shrinkWrap: true,
//                         physics: const NeverScrollableScrollPhysics(),
//                         itemCount: pdfs.length,
//                         itemBuilder: (context, index) {
//                           final pdf = pdfs[index];
//                           final pdfId = pdf['_id']?.toString() ?? '';
//                           final fileName = pdf['fileName']?.toString() ?? pdf['name']?.toString() ?? 'Document ${index + 1}.pdf';
//                           final url = pdf['url']?.toString() ?? '';

//                           return Container(
//                             margin: const EdgeInsets.only(bottom: 12),
//                             padding: const EdgeInsets.all(16),
//                             decoration: BoxDecoration(
//                               border: Border.all(color: Colors.grey.shade300),
//                               borderRadius: BorderRadius.circular(12),
//                               color: Colors.white,
//                             ),
//                             child: Row(
//                               children: [
//                                 Icon(Icons.picture_as_pdf, size: 40, color: Colors.red.shade600),
//                                 const SizedBox(width: 16),
//                                 Expanded(
//                                   child: Column(
//                                     crossAxisAlignment: CrossAxisAlignment.start,
//                                     children: [
//                                       Text(
//                                         fileName,
//                                         style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
//                                         maxLines: 2,
//                                         overflow: TextOverflow.ellipsis,
//                                       ),
//                                       const SizedBox(height: 4),
//                                       Text(
//                                         'PDF Document',
//                                         style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                                 IconButton(
//                                   onPressed: url.isEmpty ? null : () => _openPdf(url),
//                                   icon: Icon(Icons.visibility, color: Colors.blue.shade600),
//                                   tooltip: 'View PDF',
//                                 ),
//                                 IconButton(
//                                   onPressed: url.isEmpty ? null : () => _downloadPdf(url, fileName),
//                                   icon: Icon(Icons.download, color: Colors.green.shade600),
//                                   tooltip: 'Download PDF',
//                                 ),
//                                 IconButton(
//                                   onPressed: pdfId.isEmpty ? null : () => _deleteImage(pdfId),
//                                   icon: Icon(Icons.delete, color: Colors.red.shade600),
//                                   tooltip: 'Delete PDF',
//                                 ),
//                               ],
//                             ),
//                           );
//                         },
//                       ),
//           ],
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/widgets/safe_network_image.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';

class ReferenceDesignsPage extends StatefulWidget {
  final String organizationId;

  const ReferenceDesignsPage({Key? key, required this.organizationId})
    : super(key: key);

  @override
  State<ReferenceDesignsPage> createState() => _ReferenceDesignsPageState();
}

class _ReferenceDesignsPageState extends State<ReferenceDesignsPage> {
  // ── Controllers ──────────────────────────────────────────────────────────
  final TextEditingController _filterTagCtrl = TextEditingController();
  final TextEditingController _uploadTagCtrl = TextEditingController();

  // ── State ─────────────────────────────────────────────────────────────────
  bool _loadingRefs = false;
  bool _uploading = false;
  List<Map<String, dynamic>> _referenceImages = [];
  final ImagePicker _picker = ImagePicker();

  // Tags entered BEFORE upload (applied to the upload batch)
  final List<String> _uploadTags = [];

  // ── Lifecycle ─────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    _loadReferences();
  }

  @override
  void dispose() {
    _filterTagCtrl.dispose();
    _uploadTagCtrl.dispose();
    super.dispose();
  }

  // ── API: Load ─────────────────────────────────────────────────────────────

  Future<void> _loadReferences({String? tags}) async {
    setState(() => _loadingRefs = true);
    try {
      final response = await ApiService.dio.get(
        '/api/shortlist/referencedesign/getdesigns/${widget.organizationId}',
      );

      if (response.data['ok'] == true) {
        final referenceImages = List<Map<String, dynamic>>.from(
          response.data['data']['referenceImages'] ?? [],
        );

        List<Map<String, dynamic>> filtered = referenceImages;
        if (tags != null && tags.isNotEmpty) {
          final tagList = tags
              .toLowerCase()
              .split(',')
              .map((t) => t.trim())
              .toList();
          filtered = referenceImages.where((item) {
            final itemTags = List<String>.from(item['tags'] ?? []);
            return itemTags.any(
              (tag) => tagList.any((s) => tag.toLowerCase().contains(s)),
            );
          }).toList();
        }

        setState(() => _referenceImages = filtered);
      }
    } catch (e) {
      ToastHelper.showError('Failed to load reference designs');
    } finally {
      setState(() => _loadingRefs = false);
    }
  }

  // ── API: Upload ───────────────────────────────────────────────────────────

  Future<void> _uploadImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );
      if (image == null) return;

      setState(() => _uploading = true);

      final formData = FormData();
      formData.files.add(
        MapEntry(
          'files',
          await MultipartFile.fromFile(image.path, filename: image.name),
        ),
      );

      // Use upload tags if any, otherwise send empty array
      final tagsJson = _uploadTags.isEmpty
          ? '[]'
          : '[${_uploadTags.map((t) => '"$t"').join(',')}]';
      formData.fields.add(MapEntry('tags', tagsJson));

      final response = await ApiService.dio.post(
        '/api/shortlist/referencedesign/${widget.organizationId}/uploaddesign',
        data: formData,
        options: Options(headers: {'Content-Type': 'multipart/form-data'}),
      );

      if (response.data['ok'] == true) {
        ToastHelper.showSuccess('Image uploaded successfully');
        setState(() => _uploadTags.clear());
        _loadReferences();
      } else {
        ToastHelper.showError('Failed to upload image');
      }
    } catch (e) {
      ToastHelper.showError('Error uploading image');
    } finally {
      setState(() => _uploading = false);
    }
  }

  // ── API: Update Tags (PATCH /updatetag/:organizationId/:imageId) ──────────

  Future<void> _updateTags(String imageId, List<String> newTags) async {
    try {
      final response = await ApiService.dio.patch(
        '/api/shortlist/referencedesign/updatetag/${widget.organizationId}/$imageId',
        data: {'tags': newTags},
      );

      if (response.data['ok'] == true) {
        ToastHelper.showSuccess('Tags updated');
        _loadReferences();
      } else {
        ToastHelper.showError('Failed to update tags');
      }
    } catch (e) {
      ToastHelper.showError('Error updating tags');
    }
  }

  // ── API: Delete (DELETE /deletedesign/:organizationId/:imageId) ───────────

  Future<void> _deleteImage(String imageId) async {
    try {
      final response = await ApiService.dio.delete(
        '/api/shortlist/referencedesign/deletedesign/${widget.organizationId}/$imageId',
      );

      if (response.data['ok'] == true) {
        ToastHelper.showSuccess('Image deleted successfully');
        _loadReferences();
      } else {
        ToastHelper.showError('Failed to delete image');
      }
    } catch (e) {
      ToastHelper.showError('Error deleting image');
    }
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  void _addUploadTag(String value) {
    final trimmed = value.trim();
    if (trimmed.isNotEmpty && !_uploadTags.contains(trimmed)) {
      setState(() => _uploadTags.add(trimmed));
      _uploadTagCtrl.clear();
    }
  }

  void _applyFilter() => _loadReferences(tags: _filterTagCtrl.text.trim());

  void _resetFilter() {
    _filterTagCtrl.clear();
    _loadReferences();
  }

  // ── Dialogs ───────────────────────────────────────────────────────────────

  void _showDeleteDialog(String imageId) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Gradient header
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: const BoxDecoration(
                  gradient: AppColors.gradient,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Delete Image?',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ],
                ),
              ),
              // Body
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEF4444).withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.delete_outline,
                        color: Color(0xFFEF4444),
                        size: 26,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Are you sure you want to delete this image?\nThis cannot be undone.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13,
                        color: AppColors.textSecond,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              decoration: BoxDecoration(
                                color: AppColors.bgItem,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.borderColor.withOpacity(0.3),
                                ),
                              ),
                              alignment: Alignment.center,
                              child: const Text(
                                'Cancel',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 13,
                                  color: AppColors.textSecond,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              Navigator.pop(context);
                              _deleteImage(imageId);
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEF4444),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              alignment: Alignment.center,
                              child: const Text(
                                'Delete',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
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

  /// Edit tags bottom sheet — shows current tags, lets user add/remove, saves on confirm
  void _showEditTagsSheet(Map<String, dynamic> image) {
    final imageId = image['_id']?.toString() ?? '';
    if (imageId.isEmpty) return;

    final currentTags = List<String>.from(image['tags'] ?? []);
    final editableTags = List<String>.from(currentTags);
    final tagCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Handle
                Container(
                  margin: const EdgeInsets.only(top: 12),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.borderColor.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                // Gradient header
                Container(
                  margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    gradient: AppColors.gradient,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.label_outline,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Edit Tags',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              'Add or remove tags for this image',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 10,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pop(ctx),
                        child: const Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Current tags
                      if (editableTags.isNotEmpty) ...[
                        const Text(
                          'Current Tags',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textMuted,
                            letterSpacing: 0.3,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: editableTags.map((t) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.accentBlue.withOpacity(0.08),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: AppColors.accentBlue.withOpacity(0.25),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    t,
                                    style: const TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.accentBlue,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  GestureDetector(
                                    onTap: () =>
                                        setSheet(() => editableTags.remove(t)),
                                    child: const Icon(
                                      Icons.close,
                                      size: 12,
                                      color: AppColors.accentBlue,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 14),
                      ],

                      // Add tag input
                      const Text(
                        'Add Tag',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textMuted,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: tagCtrl,
                              autofocus: editableTags.isEmpty,
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 13,
                                color: AppColors.textPrimary,
                              ),
                              onSubmitted: (v) {
                                final val = v.trim();
                                if (val.isNotEmpty &&
                                    !editableTags.contains(val)) {
                                  setSheet(() => editableTags.add(val));
                                  tagCtrl.clear();
                                }
                              },
                              decoration: InputDecoration(
                                hintText: 'e.g. kitchen, wardrobe...',
                                hintStyle: const TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 12,
                                  color: AppColors.textMuted,
                                ),
                                prefixIcon: const Icon(
                                  Icons.tag,
                                  color: AppColors.accentBlue,
                                  size: 16,
                                ),
                                filled: true,
                                fillColor: AppColors.bgItem,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide.none,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide(
                                    color: AppColors.borderColor.withOpacity(
                                      0.2,
                                    ),
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide(
                                    color: AppColors.accentBlue.withOpacity(
                                      0.4,
                                    ),
                                  ),
                                ),
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 11,
                                  horizontal: 12,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: () {
                              final val = tagCtrl.text.trim();
                              if (val.isNotEmpty &&
                                  !editableTags.contains(val)) {
                                setSheet(() => editableTags.add(val));
                                tagCtrl.clear();
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 11,
                              ),
                              decoration: BoxDecoration(
                                gradient: AppColors.gradient,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Text(
                                'Add',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Save button
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  child: GestureDetector(
                    onTap: () {
                      Navigator.pop(ctx);
                      _updateTags(imageId, editableTags);
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        gradient: AppColors.gradient,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.accentBlue.withOpacity(0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                        'Save Tags',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════
  //  BUILD
  // ═══════════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgItem,
      appBar: _buildAppBar(),
      body: RefreshIndicator(
        color: AppColors.accentBlue,
        onRefresh: () => _loadReferences(tags: _filterTagCtrl.text.trim()),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildUploadSection(),
              const SizedBox(height: 14),
              _buildFilterCard(),
              const SizedBox(height: 14),
              _buildGallerySection(),
            ],
          ),
        ),
      ),
    );
  }

  // ── AppBar ─────────────────────────────────────────────────────────────────

  PreferredSizeWidget _buildAppBar() => AppBar(
    backgroundColor: Colors.white,
    elevation: 0,
    surfaceTintColor: Colors.transparent,
    leading: IconButton(
      icon: const Icon(
        Icons.arrow_back_ios_new_rounded,
        color: AppColors.textSecond,
        size: 20,
      ),
      onPressed: () => Navigator.pop(context),
    ),
    titleSpacing: 0,
    title: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'Reference Designs',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                gradient: AppColors.gradient,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 5),
            ShaderMask(
              shaderCallback: (b) => AppColors.gradient.createShader(b),
              child: const Text(
                'Upload & manage design references',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 10,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ],
    ),
    bottom: PreferredSize(
      preferredSize: const Size.fromHeight(1),
      child: Container(
        height: 1,
        color: AppColors.borderColor.withOpacity(0.12),
      ),
    ),
  );

  // ── Upload section (categories + browse button) ────────────────────────────

  Widget _buildUploadSection() => Container(
    padding: const EdgeInsets.all(14),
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
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header
        Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.circular(9),
              ),
              child: const Icon(
                Icons.upload_rounded,
                color: Colors.white,
                size: 16,
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Upload Reference Image',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    'Add categories before uploading',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 10,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(height: 1, color: AppColors.borderColor.withOpacity(0.1)),
        const SizedBox(height: 12),

        // ── Enter Categories label ────────────────────────────
        const Text(
          'ENTER CATEGORIES',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: AppColors.textMuted,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 6),

        // Tag input row
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _uploadTagCtrl,
                onSubmitted: _addUploadTag,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  color: AppColors.textPrimary,
                ),
                decoration: InputDecoration(
                  hintText: 'Type and press Enter...',
                  hintStyle: const TextStyle(
                    fontFamily: 'Poppins',
                    color: AppColors.textMuted,
                    fontSize: 12,
                  ),
                  prefixIcon: const Icon(
                    Icons.tag,
                    color: AppColors.accentBlue,
                    size: 16,
                  ),
                  filled: true,
                  fillColor: AppColors.bgItem,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(
                      color: AppColors.borderColor.withOpacity(0.2),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(
                      color: AppColors.accentBlue.withOpacity(0.4),
                    ),
                  ),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 11,
                    horizontal: 12,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () => _addUploadTag(_uploadTagCtrl.text),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  gradient: AppColors.gradient,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accentBlue.withOpacity(0.25),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Text(
                  'Add',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),

        // Upload tag chips
        if (_uploadTags.isNotEmpty) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: _uploadTags
                .map(
                  (t) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.accentBlue.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.accentBlue.withOpacity(0.25),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          t,
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: AppColors.accentBlue,
                          ),
                        ),
                        const SizedBox(width: 4),
                        GestureDetector(
                          onTap: () => setState(() => _uploadTags.remove(t)),
                          child: const Icon(
                            Icons.close,
                            size: 12,
                            color: AppColors.accentBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
        ],

        const SizedBox(height: 14),

        // Upload button (full width)
        GestureDetector(
          onTap: _uploading ? null : _uploadImage,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              gradient: _uploading ? null : AppColors.gradient,
              color: _uploading ? AppColors.bgItem : null,
              borderRadius: BorderRadius.circular(12),
              border: _uploading
                  ? Border.all(color: AppColors.borderColor.withOpacity(0.3))
                  : null,
              boxShadow: _uploading
                  ? []
                  : [
                      BoxShadow(
                        color: AppColors.accentBlue.withOpacity(0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _uploading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.accentBlue,
                        ),
                      )
                    : const Icon(
                        Icons.add_photo_alternate_outlined,
                        color: Colors.white,
                        size: 18,
                      ),
                const SizedBox(width: 8),
                Text(
                  _uploading ? 'Uploading...' : 'Browse & Upload Image',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: _uploading ? AppColors.textSecond : Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),

        if (_uploadTags.isEmpty) ...[
          const SizedBox(height: 8),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.info_outline, size: 12, color: AppColors.textMuted),
              SizedBox(width: 4),
              Text(
                'Add categories above before uploading (optional)',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 10,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ],
      ],
    ),
  );

  // ── Filter card ────────────────────────────────────────────────────────────

  Widget _buildFilterCard() => Container(
    padding: const EdgeInsets.all(14),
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
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.circular(9),
              ),
              child: const Icon(
                Icons.filter_list,
                color: Colors.white,
                size: 16,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'Filter Gallery by Tags',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(height: 1, color: AppColors.borderColor.withOpacity(0.1)),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _filterTagCtrl,
                onSubmitted: (_) => _applyFilter(),
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  color: AppColors.textPrimary,
                ),
                decoration: InputDecoration(
                  hintText: 'e.g. kitchen, wardrobe...',
                  hintStyle: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    color: AppColors.textMuted,
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: AppColors.accentBlue,
                    size: 16,
                  ),
                  filled: true,
                  fillColor: AppColors.bgItem,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(
                      color: AppColors.borderColor.withOpacity(0.2),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(
                      color: AppColors.accentBlue.withOpacity(0.4),
                    ),
                  ),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 11,
                    horizontal: 12,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _applyFilter,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  gradient: AppColors.gradient,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accentBlue.withOpacity(0.25),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Text(
                  'Apply',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            GestureDetector(
              onTap: _resetFilter,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: AppColors.bgItem,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.borderColor.withOpacity(0.3),
                  ),
                ),
                child: const Text(
                  'Reset',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecond,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  );

  // ── Gallery section ────────────────────────────────────────────────────────

  Widget _buildGallerySection() => Container(
    padding: const EdgeInsets.all(14),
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
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.circular(9),
              ),
              child: const Icon(
                Icons.photo_library_outlined,
                color: Colors.white,
                size: 16,
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'Images Gallery',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            if (!_loadingRefs)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.accentBlue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${_referenceImages.length}',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accentBlue,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Container(height: 1, color: AppColors.borderColor.withOpacity(0.1)),
        const SizedBox(height: 12),

        // Content
        _loadingRefs
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 48),
                  child: CircularProgressIndicator(color: AppColors.accentBlue),
                ),
              )
            : _referenceImages.isEmpty
            ? _buildEmptyState()
            : GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _referenceImages.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  // Taller ratio to fit action row below image
                  childAspectRatio: 0.78,
                ),
                itemBuilder: (_, i) {
                  final ref = _referenceImages[i];
                  final imageId = ref['_id']?.toString() ?? '';
                  final tags = List<String>.from(ref['tags'] ?? []);

                  return Container(
                    decoration: BoxDecoration(
                      color: AppColors.bgItem,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.borderColor.withOpacity(0.15),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Image
                        Expanded(
                          child: ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(12),
                            ),
                            child: SafeNetworkImage(
                              imageUrl: ref['url']?.toString() ?? '',
                              fit: BoxFit.cover,
                              galleryUrls: _referenceImages
                                  .map((img) => img['url']?.toString() ?? '')
                                  .where((url) => url.isNotEmpty)
                                  .toList(),
                              galleryIndex: i,
                              galleryTitles: _referenceImages
                                  .map(
                                    (img) =>
                                        img['originalName']?.toString() ??
                                        'Reference Image ${_referenceImages.indexOf(img) + 1}',
                                  )
                                  .toList(),
                            ),
                          ),
                        ),

                        // Tag chips (max 2 visible)
                        if (tags.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(5, 5, 5, 0),
                            child: Wrap(
                              spacing: 3,
                              runSpacing: 2,
                              children: tags
                                  .take(2)
                                  .map(
                                    (t) => Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 5,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.accentBlue.withOpacity(
                                          0.1,
                                        ),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        t,
                                        style: const TextStyle(
                                          fontFamily: 'Poppins',
                                          fontSize: 8,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.accentBlue,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ),

                        // Action bar: Edit Tags | Delete
                        Container(
                          padding: const EdgeInsets.fromLTRB(5, 5, 5, 5),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.vertical(
                              bottom: Radius.circular(12),
                            ),
                          ),
                          child: Row(
                            children: [
                              // Edit tags
                              Expanded(
                                flex: 3,
                                child: GestureDetector(
                                  onTap: imageId.isEmpty
                                      ? null
                                      : () => _showEditTagsSheet(ref),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      gradient: AppColors.gradient,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.label_outline,
                                          color: Colors.white,
                                          size: 11,
                                        ),
                                        SizedBox(width: 3),
                                        Text(
                                          'Tags',
                                          style: TextStyle(
                                            fontFamily: 'Poppins',
                                            fontSize: 9,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              // Delete
                              Expanded(
                                flex: 2,
                                child: GestureDetector(
                                  onTap: imageId.isEmpty
                                      ? null
                                      : () => _showDeleteDialog(imageId),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(
                                        0xFFEF4444,
                                      ).withOpacity(0.08),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const Icon(
                                      Icons.delete_outline,
                                      color: Color(0xFFEF4444),
                                      size: 13,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
      ],
    ),
  );

  // ── Empty state ────────────────────────────────────────────────────────────

  Widget _buildEmptyState() => Padding(
    padding: const EdgeInsets.symmetric(vertical: 48),
    child: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.accentBlue.withOpacity(0.07),
              shape: BoxShape.circle,
            ),
            child: ShaderMask(
              shaderCallback: (b) => AppColors.gradient.createShader(b),
              child: const Icon(
                Icons.image_search_outlined,
                size: 34,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'No Reference Images',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Upload images or try different filter tags',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12,
              color: AppColors.textMuted,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}
