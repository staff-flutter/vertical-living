// import 'package:flutter/material.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/services/core/api_service_auth.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'package:vertical_living/widgets/safe_network_image.dart';
// import 'package:dio/dio.dart';
// import 'package:image_picker/image_picker.dart';
// import 'dart:io';

// class ReferenceDesignsPage extends StatefulWidget {

//   final String organizationId;

//   const ReferenceDesignsPage({
//     Key? key,

//     required this.organizationId,
//   }) : super(key: key);

//   @override
//   State<ReferenceDesignsPage> createState() => _ReferenceDesignsPageState();
// }

// class _ReferenceDesignsPageState extends State<ReferenceDesignsPage> {
//   final TextEditingController _tagsCtrl = TextEditingController();
//   bool _loadingRefs = false;
//   bool _uploading = false;
//   List<Map<String, dynamic>> _referenceImages = [];
//   final ImagePicker _picker = ImagePicker();

//   @override
//   void initState() {
//     super.initState();
//     _loadReferences();
//   }

//   @override
//   void dispose() {
//     _tagsCtrl.dispose();
//     super.dispose();
//   }

//   Future<void> _loadReferences({String? tags}) async {
//     setState(() => _loadingRefs = true);
//     try {
//       final response = await ApiService.dio.get(
//         '/api/shortlist/referencedesign/getdesigns/${widget.organizationId}',
//       );

//       if (response.data['ok'] == true) {
//         final referenceImages = List<Map<String, dynamic>>.from(
//           response.data['data']['referenceImages'] ?? []
//         );

//         // Filter by tags if provided
//         List<Map<String, dynamic>> filteredImages = referenceImages;
//         if (tags != null && tags.isNotEmpty) {
//           final tagList = tags.toLowerCase().split(',').map((t) => t.trim()).toList();
//           filteredImages = referenceImages.where((item) {
//             final itemTags = List<String>.from(item['tags'] ?? []);
//             return itemTags.any((tag) =>
//               tagList.any((searchTag) => tag.toLowerCase().contains(searchTag))
//             );
//           }).toList();
//         }

//         setState(() {
//           _referenceImages = filteredImages;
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

//   Future<void> _uploadImage() async {
//     try {
//       final XFile? image = await _picker.pickImage(
//         source: ImageSource.gallery,
//         maxWidth: 1920,
//         maxHeight: 1920,
//         imageQuality: 85,
//       );

//       if (image == null) return;

//       setState(() => _uploading = true);

//       final formData = FormData();
//       formData.files.add(MapEntry(
//         'files',
//         await MultipartFile.fromFile(
//           image.path,
//           filename: image.name,
//         ),
//       ));
//       formData.fields.add(MapEntry('tags', '[]'));

//       final response = await ApiService.dio.post(
//         '/api/shortlist/referencedesign/${widget.organizationId}/uploaddesign',
//         data: formData,
//         options: Options(
//           headers: {'Content-Type': 'multipart/form-data'},
//         ),
//       );

//       if (response.data['ok'] == true) {
//         ToastHelper.showSuccess('Image uploaded successfully');
//         _loadReferences(); // Reload the page
//       } else {
//         ToastHelper.showError('Failed to upload image');
//       }
//     } catch (e) {
//       ToastHelper.showError('Error uploading image: ${e.toString()}');
//     } finally {
//       setState(() => _uploading = false);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final r = ResponsiveHelper(context);

//     return Scaffold(
//       backgroundColor: const Color(0xFFF5F7FA),
//       appBar: AppBar(
//         backgroundColor: Colors.white,
//         elevation: 1,
//         title: Text(
//           'Reference Designs',
//           style: TextStyle(
//             color: const Color(0xFF111827),
//             fontWeight: FontWeight.w800,
//             fontSize: r.getFontSize(18)
//           )
//         ),
//         actions: [
//           Container(
//             margin: EdgeInsets.only(right: 16),
//             child: ElevatedButton.icon(
//               onPressed: _uploading ? null : _uploadImage,
//               icon: _uploading
//                 ? SizedBox(
//                     width: 16,
//                     height: 16,
//                     child: CircularProgressIndicator(strokeWidth: 2),
//                   )
//                 : Icon(Icons.upload, size: 18),
//               label: Text(_uploading ? 'Uploading...' : 'Upload'),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.blue[600],
//                 foregroundColor: Colors.white,
//                 padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//               ),
//             ),
//           ),
//         ],
//       ),
//       body: SingleChildScrollView(
//         padding: EdgeInsets.all(r.getSpacing(12)),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text('Filter by Tags', style: TextStyle(fontSize: r.getFontSize(12), color: const Color(0xFF6B7280))),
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
//                       border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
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

//             Text('Reference Images', style: TextStyle(fontSize: r.getFontSize(14), fontWeight: FontWeight.w800)),
//             SizedBox(height: r.getSpacing(8)),
//             Container(
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(12),
//                 border: Border.all(color: const Color(0xFFE5E7EB))
//               ),
//               padding: EdgeInsets.all(r.getSpacing(10)),
//               child: _loadingRefs
//                   ? const Center(child: CircularProgressIndicator())
//                   : _referenceImages.isEmpty
//                       ? const Center(
//                           child: Padding(
//                             padding: EdgeInsets.all(32),
//                             child: Text('No reference images available'),
//                           ),
//                         )
//                       : GridView.builder(
//                           shrinkWrap: true,
//                           physics: const NeverScrollableScrollPhysics(),
//                           itemCount: _referenceImages.length,
//                           gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//                             crossAxisCount: 3,
//                             mainAxisSpacing: r.getSpacing(8),
//                             crossAxisSpacing: r.getSpacing(8),
//                             childAspectRatio: 1,
//                           ),
//                           itemBuilder: (_, i) {
//                             final ref = _referenceImages[i];
//                             return Container(
//                               decoration: BoxDecoration(
//                                 borderRadius: BorderRadius.circular(10),
//                                 border: Border.all(color: const Color(0xFFE5E7EB)),
//                               ),
//                               child: ClipRRect(
//                                 borderRadius: BorderRadius.circular(10),
//                                 child: SafeNetworkImage(
//                                   imageUrl: ref['url'] ?? '',
//                                   fit: BoxFit.cover,
//                                   galleryUrls: _referenceImages.map((img) => img['url']?.toString() ?? '').where((url) => url.isNotEmpty).toList(),
//                                   galleryIndex: i,
//                                   galleryTitles: _referenceImages.map((img) => img['originalName']?.toString() ?? 'Reference Image ${_referenceImages.indexOf(img) + 1}').toList(),
//                                 ),
//                               ),
//                             );
//                           },
//                         ),
//             ),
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
