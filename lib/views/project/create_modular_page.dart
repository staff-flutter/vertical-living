import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart';
import 'package:vertical_living/widgets/image_gallery_viewer.dart';
import 'dart:io';

import '../../services/design/Modular_units_apis.dart';
import '../../utils/responsive_helper.dart';
import '../../utils/toast_helper.dart';

class CreateModularProductPage extends StatefulWidget {
  final String organizationId;
  const CreateModularProductPage({super.key, required this.organizationId});

  @override
  State<CreateModularProductPage> createState() =>
      _CreateModularProductPageState();
}

class _CreateModularProductPageState extends State<CreateModularProductPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameCtrl = TextEditingController();
  final _serialCtrl = TextEditingController();
  final _categoryCtrl = TextEditingController();
  final _heightCtrl = TextEditingController();
  final _widthCtrl = TextEditingController();
  final _depthCtrl = TextEditingController();
  final _timeCtrl = TextEditingController();
  final _areaCtrl = TextEditingController();
  final _materialsCtrl = TextEditingController();
  final _fabricationCtrl = TextEditingController();
  final _attributesCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();

  bool _isSubmitting = false;
  
  List<File> _productImages = [];
  List<File> _2dImages = [];
  List<File> _3dImages = [];
  
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImages(String type) async {
    final List<XFile> images = await _picker.pickMultiImage();
    if (images.isNotEmpty) {
      setState(() {
        switch (type) {
          case 'product':
            _productImages = images.map((e) => File(e.path)).toList();
            break;
          case '2d':
            _2dImages = images.map((e) => File(e.path)).toList();
            break;
          case '3d':
            _3dImages = images.map((e) => File(e.path)).toList();
            break;
        }
      });
    }
  }
  
  void _viewImages(List<File> images) {
    if (images.isNotEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ImageGalleryViewer(
            imageUrls: images.map((f) => f.path).toList(),
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _serialCtrl.dispose();
    _categoryCtrl.dispose();
    _heightCtrl.dispose();
    _widthCtrl.dispose();
    _depthCtrl.dispose();
    _timeCtrl.dispose();
    _areaCtrl.dispose();
    _materialsCtrl.dispose();
    _fabricationCtrl.dispose();
    _attributesCtrl.dispose();
    _descriptionCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    final attributes = _attributesCtrl.text
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    final formData = FormData();
    
    // Add text fields
    formData.fields.addAll([
      MapEntry('productName', _nameCtrl.text.trim()),
      MapEntry('serialNo', _serialCtrl.text.trim()),
      MapEntry('category', _categoryCtrl.text.trim()),
      MapEntry('description', _descriptionCtrl.text.trim()),
      MapEntry('dimention', '${{
        'height': _heightCtrl.text.isNotEmpty ? num.tryParse(_heightCtrl.text) : null,
        'width': _widthCtrl.text.isNotEmpty ? num.tryParse(_widthCtrl.text) : null,
        'depth': _depthCtrl.text.isNotEmpty ? num.tryParse(_depthCtrl.text) : null,
      }}'),
      MapEntry('materialsNeeded', _materialsCtrl.text.trim()),
      MapEntry('fabricationCost', '${num.tryParse(_fabricationCtrl.text.trim()) ?? 0}'),
      MapEntry('attributes', attributes.toString()),
    ]);
    
    // Add images
    for (var image in _productImages) {
      formData.files.add(MapEntry('productImages', await MultipartFile.fromFile(image.path)));
    }
    for (var image in _2dImages) {
      formData.files.add(MapEntry('2dImages', await MultipartFile.fromFile(image.path)));
    }
    for (var image in _3dImages) {
      formData.files.add(MapEntry('3dImages', await MultipartFile.fromFile(image.path)));
    }

    try {
      final res = await ModularUnitsApiService.createProductWithImages(
        organizationId: widget.organizationId,
        formData: formData,
      );

      if (!res.success) {
        ToastHelper.showError(res.message ?? 'Failed to create product');
        return;
      }

      ToastHelper.showSuccess('Product created successfully');
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      ToastHelper.showError('Error: $e');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context, false),
        ),
        title: const Text('Create New Product'),
        backgroundColor: Colors.white,
        elevation: 1,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(responsive.getSpacing(16)),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                // Product Images row (placeholders)
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(child: _ImagePickerWidget(
                          label: 'Product Images',
                          images: _productImages,
                          onPick: () => _pickImages('product'),
                          onView: () => _viewImages(_productImages),
                        )),
                        const SizedBox(width: 12),
                        Expanded(child: _ImagePickerWidget(
                          label: '2D Images',
                          images: _2dImages,
                          onPick: () => _pickImages('2d'),
                          onView: () => _viewImages(_2dImages),
                        )),
                        const SizedBox(width: 12),
                        Expanded(child: _ImagePickerWidget(
                          label: '3D Images',
                          images: _3dImages,
                          onPick: () => _pickImages('3d'),
                          onView: () => _viewImages(_3dImages),
                        )),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Product Details card
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Product Details',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _nameCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Product Name *',
                                ),
                                validator: (v) =>
                                v == null || v.isEmpty ? 'Required' : null,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: _fabricationCtrl,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Fabrication Cost (₹) *',
                                ),
                                validator: (v) =>
                                v == null || v.isEmpty ? 'Required' : null,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _categoryCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Category *',
                          ),
                          validator: (v) =>
                          v == null || v.isEmpty ? 'Required' : null,
                        ),
                        const SizedBox(height: 12),
                        const Text('Dimensions (mm)'),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _heightCtrl,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Height',
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextFormField(
                                controller: _widthCtrl,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Width',
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextFormField(
                                controller: _depthCtrl,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Depth',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _timeCtrl,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Time Required (days)',
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: _areaCtrl,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Total Area (sq ft)',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _materialsCtrl,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: 'Materials Needed',
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _attributesCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Attributes (comma separated)',
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _descriptionCtrl,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'Description',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed:
                      _isSubmitting ? null : () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: _isSubmitting ? null : _submit,
                      child: _isSubmitting
                          ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                          : const Text('Create Product'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ImagePickerWidget extends StatelessWidget {
  final String label;
  final List<File> images;
  final VoidCallback onPick;
  final VoidCallback onView;
  
  const _ImagePickerWidget({
    required this.label,
    required this.images,
    required this.onPick,
    required this.onView,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
            )),
        const SizedBox(height: 6),
        OutlinedButton(
          onPressed: onPick,
          child: Text('Choose Files (${images.length})'),
        ),
        if (images.isNotEmpty) ...[
          const SizedBox(height: 4),
          GestureDetector(
            onTap: onView,
            child: Container(
              height: 60,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  images.first,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
