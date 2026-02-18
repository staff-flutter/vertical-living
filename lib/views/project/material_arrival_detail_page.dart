import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart';
import '../../services/core/api_service_auth.dart';
import '../../services/material/material_arrival_service.dart';

import '../../utils/responsive_helper.dart';
import '../../utils/toast_helper.dart';

class MaterialArrivalDetailPage extends StatefulWidget {
  final Map<String, dynamic> arrivalData;
  final String projectId;

  const MaterialArrivalDetailPage({
    Key? key,
    required this.arrivalData,
    required this.projectId,
  }) : super(key: key);

  @override
  State<MaterialArrivalDetailPage> createState() => _MaterialArrivalDetailPageState();
}

class _MaterialArrivalDetailPageState extends State<MaterialArrivalDetailPage> {
  late MaterialArrivalService _service;
  final ImagePicker _picker = ImagePicker();
  Map<String, TextEditingController> _quantityControllers = {};
  Map<String, bool> _expandedCards = {};

  @override
  void initState() {
    super.initState();
    _service = MaterialArrivalService(ApiService.dio);
    _initializeControllers();
  }

  void _initializeControllers() {
    final materialList = widget.arrivalData['materialArrivalList'] as List? ?? [];
    for (var material in materialList) {
      final subItems = material['subItems'] as List? ?? [];
      for (var subItem in subItems) {
        _quantityControllers[subItem['_id']] = TextEditingController(
          text: subItem['arrivedQuantity']?.toString() ?? '0'
        );
      }
    }
  }

  @override
  void dispose() {
    _quantityControllers.values.forEach((controller) => controller.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    final materialList = widget.arrivalData['materialArrivalList'] as List? ?? [];

    return Scaffold(
      appBar: AppBar(
        title: Text('Material Arrival Details', style: TextStyle(fontSize: r.getFontSize(18))),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: r.getSpacing(16),
                vertical: r.getSpacing(12),
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - r.getSpacing(24),
                ),
                child: Column(
                  children: materialList.map((material) => _buildMaterialCard(r, material)).toList(),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildMaterialCard(ResponsiveHelper r, Map<String, dynamic> material) {
    final subItems = material['subItems'] as List? ?? [];
    final materialId = material['_id'] ?? material['materialArrivalDeptNumber'] ?? '';
    final isExpanded = _expandedCards[materialId] ?? false;
    
    return Card(
      margin: EdgeInsets.only(bottom: r.getSpacing(16)),
      elevation: 2,
      child: Column(
        children: [
          InkWell(
            onTap: () {
              setState(() {
                _expandedCards[materialId] = !isExpanded;
              });
            },
            child: Container(
              padding: EdgeInsets.all(r.getSpacing(16)),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          material['materialArrivalDeptNumber'] ?? 'Material Order',
                          style: TextStyle(fontSize: r.getFontSize(16), fontWeight: FontWeight.bold),
                        ),
                        Text(
                          'Order Material (${material['orderMaterialDeptNumber'] ?? 'Unknown'})',
                          style: TextStyle(color: Colors.grey[600], fontSize: r.getFontSize(12)),
                        ),
                        SizedBox(height: r.getSpacing(4)),
                        Text(
                          'Verified: ${_getVerifiedCount(subItems)}/${subItems.length}',
                          style: TextStyle(color: Colors.grey[600], fontSize: r.getFontSize(14)),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: r.getSpacing(8), vertical: r.getSpacing(4)),
                    decoration: BoxDecoration(
                      color: _isFullyVerified(subItems) ? Colors.green[50] : (subItems.isEmpty ? Colors.grey[100] : Colors.blue[50]),
                      borderRadius: BorderRadius.circular(r.getSpacing(12)),
                    ),
                    child: Text(
                      _isFullyVerified(subItems) ? 'Verified' : (subItems.isEmpty ? 'No Items' : '${_getVerifiedCount(subItems)}/${subItems.length}'),
                      style: TextStyle(
                        color: _isFullyVerified(subItems) ? Colors.green[700] : (subItems.isEmpty ? Colors.grey[600] : Colors.blue[700]),
                        fontSize: r.getFontSize(12),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  SizedBox(width: r.getSpacing(8)),
                  Icon(
                    isExpanded ? Icons.expand_less : Icons.expand_more,
                    color: Colors.grey[600],
                    size: r.getIconSize(24),
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded) ...[
            Divider(height: 1),
            if (subItems.isEmpty)
              Container(
                padding: EdgeInsets.all(r.getSpacing(32)),
                child: Column(
                  children: [
                    Icon(Icons.inventory_2_outlined, size: r.getIconSize(48), color: Colors.grey[400]),
                    SizedBox(height: r.getSpacing(8)),
                    Text('No sub-items available', style: TextStyle(color: Colors.grey[600], fontSize: r.getFontSize(14))),
                  ],
                ),
              )
            else
              Padding(
                padding: EdgeInsets.all(r.getSpacing(16)),
                child: Column(
                  children: subItems.map((subItem) => _buildSubItemCard(r, material, subItem)).toList(),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildSubItemCard(ResponsiveHelper r, Map<String, dynamic> material, Map<String, dynamic> subItem) {
    final controller = _quantityControllers[subItem['_id']];
    final images = subItem['images'] as List? ?? [];
    
    return Container(
      margin: EdgeInsets.only(bottom: r.getSpacing(12)),
      padding: EdgeInsets.all(r.getSpacing(12)),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(subItem['subItemName'] ?? 'Unnamed Item', style: TextStyle(fontWeight: FontWeight.bold, fontSize: r.getFontSize(14))),
                    Text('Ref: ${subItem['refId'] ?? 'No Reference'}', style: TextStyle(color: Colors.grey[600], fontSize: r.getFontSize(12))),
                    Text('Ordered: ${subItem['orderedQuantity']} ${subItem['unit']}', style: TextStyle(fontSize: r.getFontSize(12))),
                  ],
                ),
              ),
              _buildVerificationButton(material, subItem),
            ],
          ),
          SizedBox(height: r.getSpacing(12)),
          
          // Quantity Input
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  style: TextStyle(fontSize: r.getFontSize(14)),
                  decoration: InputDecoration(
                    labelText: 'Arrived Quantity',
                    labelStyle: TextStyle(fontSize: r.getFontSize(12)),
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: r.getSpacing(12), vertical: r.getSpacing(8)),
                  ),
                  onFieldSubmitted: (value) => _updateQuantity(material, subItem, value),
                ),
              ),
              SizedBox(width: r.getSpacing(8)),
              ElevatedButton(
                onPressed: () => _updateQuantity(material, subItem, controller?.text ?? '0'),
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(80, r.getButtonHeight()),
                ),
                child: Text('Update', style: TextStyle(fontSize: r.getFontSize(12))),
              ),
            ],
          ),
          
          SizedBox(height: r.getSpacing(12)),
          
          // Images
          if (images.isNotEmpty) ...[
            Text('Images:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: r.getFontSize(14))),
            SizedBox(height: r.getSpacing(8)),
            Wrap(
              children: images.map((image) => _buildImageThumbnail(r, image)).toList(),
            ),
            SizedBox(height: r.getSpacing(8)),
          ],
          
          // Upload/Replace Image Button
          OutlinedButton.icon(
            onPressed: () => _uploadImage(material, subItem),
            icon: Icon(images.isNotEmpty ? Icons.refresh : Icons.camera_alt, size: r.getIconSize(16)),
            label: Text(images.isNotEmpty ? 'Replace Image' : 'Upload Image', style: TextStyle(fontSize: r.getFontSize(12))),
            style: OutlinedButton.styleFrom(
              minimumSize: Size(120, r.getButtonHeight()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVerificationButton(Map<String, dynamic> material, Map<String, dynamic> subItem) {
    final isVerified = subItem['isVerified'] ?? false;
    final r = ResponsiveHelper(context);
    
    return ElevatedButton.icon(
      onPressed: () => _toggleVerification(material, subItem),
      icon: Icon(isVerified ? Icons.verified : Icons.check_circle_outline, size: r.getIconSize(16)),
      label: Text(isVerified ? 'Verified' : 'Verify', style: TextStyle(fontSize: r.getFontSize(12))),
      style: ElevatedButton.styleFrom(
        backgroundColor: isVerified ? Colors.green : Colors.grey,
        foregroundColor: Colors.white,
        minimumSize: Size(90, r.getButtonHeight()),
      ),
    );
  }

  Widget _buildImageThumbnail(ResponsiveHelper r, Map<String, dynamic> image) {
    final thumbnailSize = r.getSpacing(60);
    return Container(
      width: thumbnailSize,
      height: thumbnailSize,
      margin: EdgeInsets.only(right: r.getSpacing(8), bottom: r.getSpacing(8)),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(r.getSpacing(8)),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(r.getSpacing(8)),
        child: Image.network(
          image['url'],
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => Icon(Icons.error, size: r.getIconSize(24)),
        ),
      ),
    );
  }

  Future<void> _updateQuantity(Map<String, dynamic> material, Map<String, dynamic> subItem, String quantity) async {
    try {
      final response = await _service.updateQuantity(
        widget.projectId,
        material['orderMaterialDeptNumber'] ?? '',
        subItem['_id'],
        {'arrivedQuantity': int.tryParse(quantity) ?? 0},
      );
      
      setState(() {
        subItem['arrivedQuantity'] = int.tryParse(quantity) ?? 0;
      });
      
      ToastHelper.showSuccess('Quantity updated successfully');
    } catch (e) {
      ToastHelper.showError('Failed to update quantity');
    }
  }

  Future<void> _toggleVerification(Map<String, dynamic> material, Map<String, dynamic> subItem) async {
    try {
      final newStatus = !(subItem['isVerified'] ?? false);
      
      final response = await _service.updateVerification(
        widget.projectId,
        material['orderMaterialDeptNumber'] ?? '',
        subItem['_id'],
        {'isVerified': newStatus},
      );
      
      setState(() {
        subItem['isVerified'] = newStatus;
        // Auto-verify material if all sub-items are verified
        if (_isFullyVerified(material['subItems'] as List? ?? [])) {
          material['isVerified'] = true;
        }
      });
      
      // Show API response message or default
      final message = response['message'] ?? 'Verification status updated';
      ToastHelper.showSuccess(message);
    } catch (e) {
      ToastHelper.showError('Failed to update verification');
    }
  }

  Future<void> _uploadImage(Map<String, dynamic> material, Map<String, dynamic> subItem) async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image == null) return;

      final multipartFile = await MultipartFile.fromFile(image.path, filename: image.name);
      
      final response = await _service.uploadImage(
        widget.projectId,
        material['orderMaterialDeptNumber'] ?? '',
        subItem['_id'],
        multipartFile,
      );
      
      if (response['ok'] == true) {
        setState(() {
          final images = subItem['images'] as List? ?? [];
          images.add({
            'url': response['data']['url'],
            'uploadedAt': DateTime.now().toIso8601String(),
          });
          subItem['images'] = images;
        });
        
        ToastHelper.showSuccess('Image uploaded successfully');
      }
    } catch (e) {
      ToastHelper.showError('Failed to upload image');
    }
  }
  // et.projectId,
  //       material['materialArrivalDeptNumber'] ?? '',
  //       subItem['_id'],
  //       multipartFile,
  //     );
  //
  //     if (response['ok'] == true) {
  //       setState(() {
  //         final images = subItem['images'] as List? ?? [];
  //         images.add({
  //           'url': response['data']['url'],
  //           'uploadedAt': DateTime.now().toIso8601String(),
  //         });
  //         subItem['images'] = images;
  //       });
  //
  //         ToastHelper.showSuccess('Image uploaded successfully');
  //     }
  //   } catch (e) {
  //     //     ToastHelper.showError('Failed to upload image');
  //   }
  // }

  int _getVerifiedCount(List subItems) {
    return subItems.where((item) => item['isVerified'] == true).length;
  }

  bool _isFullyVerified(List subItems) {
    if (subItems.isEmpty) return false;
    return subItems.every((item) => item['isVerified'] == true);
  }
}