import 'package:flutter/material.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/widgets/safe_network_image.dart';
import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class ReferenceDesignsPage extends StatefulWidget {

  final String organizationId;
  
  const ReferenceDesignsPage({
    Key? key,

    required this.organizationId,
  }) : super(key: key);

  @override
  State<ReferenceDesignsPage> createState() => _ReferenceDesignsPageState();
}

class _ReferenceDesignsPageState extends State<ReferenceDesignsPage> {
  final TextEditingController _tagsCtrl = TextEditingController();
  bool _loadingRefs = false;
  bool _uploading = false;
  List<Map<String, dynamic>> _referenceImages = [];
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadReferences();
  }

  @override
  void dispose() {
    _tagsCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadReferences({String? tags}) async {
    setState(() => _loadingRefs = true);
    try {
      final response = await ApiService.dio.get(
        '/api/shortlist/referencedesign/getdesigns/${widget.organizationId}',
      );
      
      if (response.data['ok'] == true) {
        final referenceImages = List<Map<String, dynamic>>.from(
          response.data['data']['referenceImages'] ?? []
        );
        
        // Filter by tags if provided
        List<Map<String, dynamic>> filteredImages = referenceImages;
        if (tags != null && tags.isNotEmpty) {
          final tagList = tags.toLowerCase().split(',').map((t) => t.trim()).toList();
          filteredImages = referenceImages.where((item) {
            final itemTags = List<String>.from(item['tags'] ?? []);
            return itemTags.any((tag) => 
              tagList.any((searchTag) => tag.toLowerCase().contains(searchTag))
            );
          }).toList();
        }
        
        setState(() {
          _referenceImages = filteredImages;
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
      formData.files.add(MapEntry(
        'files',
        await MultipartFile.fromFile(
          image.path,
          filename: image.name,
        ),
      ));
      formData.fields.add(MapEntry('tags', '[]'));
      
      final response = await ApiService.dio.post(
        '/api/shortlist/referencedesign/${widget.organizationId}/uploaddesign',
        data: formData,
        options: Options(
          headers: {'Content-Type': 'multipart/form-data'},
        ),
      );
      
      if (response.data['ok'] == true) {
        ToastHelper.showSuccess('Image uploaded successfully');
        _loadReferences(); // Reload the page
      } else {
        ToastHelper.showError('Failed to upload image');
      }
    } catch (e) {
      ToastHelper.showError('Error uploading image: ${e.toString()}');
    } finally {
      setState(() => _uploading = false);
    }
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
          'Reference Designs', 
          style: TextStyle(
            color: const Color(0xFF111827), 
            fontWeight: FontWeight.w800, 
            fontSize: r.getFontSize(18)
          )
        ),
        actions: [
          Container(
            margin: EdgeInsets.only(right: 16),
            child: ElevatedButton.icon(
              onPressed: _uploading ? null : _uploadImage,
              icon: _uploading 
                ? SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(Icons.upload, size: 18),
              label: Text(_uploading ? 'Uploading...' : 'Upload'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue[600],
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
            ),
          ),
        ],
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

            Text('Reference Images', style: TextStyle(fontSize: r.getFontSize(14), fontWeight: FontWeight.w800)),
            SizedBox(height: r.getSpacing(8)),
            Container(
              decoration: BoxDecoration(
                color: Colors.white, 
                borderRadius: BorderRadius.circular(12), 
                border: Border.all(color: const Color(0xFFE5E7EB))
              ),
              padding: EdgeInsets.all(r.getSpacing(10)),
              child: _loadingRefs
                  ? const Center(child: CircularProgressIndicator())
                  : _referenceImages.isEmpty
                      ? const Center(
                          child: Padding(
                            padding: EdgeInsets.all(32),
                            child: Text('No reference images available'),
                          ),
                        )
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
                            return Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: const Color(0xFFE5E7EB)),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: SafeNetworkImage(
                                  imageUrl: ref['url'] ?? '',
                                  fit: BoxFit.cover,
                                  galleryUrls: _referenceImages.map((img) => img['url']?.toString() ?? '').where((url) => url.isNotEmpty).toList(),
                                  galleryIndex: i,
                                  galleryTitles: _referenceImages.map((img) => img['originalName']?.toString() ?? 'Reference Image ${_referenceImages.indexOf(img) + 1}').toList(),
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}