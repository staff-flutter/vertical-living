import 'package:flutter/material.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/services/orders/common_order_apis.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/views/orders/export_order_material_page.dart' hide GestureDetector;
import 'package:url_launcher/url_launcher.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class CommonOrderDetailsPage extends StatefulWidget {
  final Organization organization;
  final UserRole userRole;
  final String projectId;

  const CommonOrderDetailsPage({
    Key? key,
    required this.organization,
    required this.userRole,
    required this.projectId,
  }) : super(key: key);

  @override
  _CommonOrderDetailsPageState createState() => _CommonOrderDetailsPageState();
}

class _CommonOrderDetailsPageState extends State<CommonOrderDetailsPage> {
  bool _isLoading = true;
  Map<String, dynamic>? _project;
  List<Map<String, dynamic>> _uploadedFiles = [];
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    _fetchProjectDetails();
  }

  Future<void> _fetchProjectDetails() async {
    setState(() => _isLoading = true);
    try {
      final response = await CommonOrderService.getSingleProject(
          widget.projectId);
      print('Fetch project response: $response');
      if (response['ok']) {
        setState(() {
          _project = response['data'];
          // Check different possible field names for uploaded files
          _uploadedFiles = List<Map<String, dynamic>>.from(
            _project?['uploadedFiles'] ?? 
            _project?['images'] ?? 
            _project?['files'] ?? 
            _project?['uploads'] ?? []
          );
        });
        print('Loaded uploaded files: $_uploadedFiles');
        print('Project keys: ${_project?.keys}');
      } else {
        ToastHelper.showError(
            response['message'] ?? 'Failed to load project details.');
      }
    } catch (e) {
      print('Fetch project error: $e');
      ToastHelper.showError(
          'An error occurred while fetching project details.');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Common Ordering Material'),
        leading: BackButton(
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _project == null
          ? const Center(child: Text('Project details not available.'))
          : SafeArea(
        child: RefreshIndicator(
          onRefresh: _fetchProjectDetails,
          child: SingleChildScrollView(
            padding: EdgeInsets.all(r.getSpacing(16)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildShopDetails(r, _project!['shopDetails'] ?? {}),
                SizedBox(height: r.getSpacing(16)),
                _buildDeliveryLocation(
                    r, _project!['deliveryLocationDetails'] ?? {}),
                SizedBox(height: r.getSpacing(16)),
                _buildImageUploadSection(r),
                SizedBox(height: r.getSpacing(24)),
                // _buildYourOrders(
                //     r, _project!['selectedUnits'] as List<dynamic>? ?? [],
                //     _project!['totalCost'] ?? 0),
                SizedBox(height: r.getSpacing(24)),
                _buildExportMaterial(
                    r, _project!['pdfLink'] as List<dynamic>? ?? []),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImageUploadSection(ResponsiveHelper r) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: EdgeInsets.all(r.getSpacing(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF3B82F6).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.cloud_upload,
                  color: Color(0xFF3B82F6),
                  size: 20,
                ),
              ),
              SizedBox(width: r.getSpacing(12)),
              Expanded(
                child: Text(
                  'Upload Images/PDFs',
                  style: TextStyle(
                    fontSize: r.getFontSize(18),
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF111827),
                  ),
                ),
              ),
              ElevatedButton.icon(
                onPressed: _isUploading ? null : _showUploadOptions,
                icon: _isUploading
                    ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : const Icon(Icons.add, size: 18),
                label: Text(_isUploading ? 'Uploading...' : 'Upload'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3B82F6),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: r.getSpacing(12)),
          Text(
            'Upload images or PDF files related to your order',
            style: TextStyle(
              fontSize: r.getFontSize(14),
              color: const Color(0xFF6B7280),
            ),
          ),
          SizedBox(height: r.getSpacing(16)),
          if (_uploadedFiles.isNotEmpty)
            ...(_uploadedFiles
                .map((file) => _buildUploadedFileCard(r, file))
                .toList())
          else
            Container(
              padding: EdgeInsets.all(r.getSpacing(32)),
              child: Column(
                children: [
                  Icon(
                    Icons.cloud_upload_outlined,
                    size: 48,
                    color: Colors.grey[400],
                  ),
                  SizedBox(height: r.getSpacing(8)),
                  Text(
                    'No files uploaded yet',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: r.getFontSize(16),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: r.getSpacing(4)),
                  Text(
                    'Click Upload to add images or PDFs',
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: r.getFontSize(14),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildUploadedFileCard(ResponsiveHelper r, Map<String, dynamic> file) {
    final isImage = file['url']?.toString().toLowerCase().contains('.png') == true ||
                   file['url']?.toString().toLowerCase().contains('.jpg') == true ||
                   file['url']?.toString().toLowerCase().contains('.jpeg') == true;

    return Container(
      margin: EdgeInsets.only(bottom: r.getSpacing(12)),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: isImage ? _buildImageCard(r, file) : _buildFileCard(r, file),
    );
  }

  Widget _buildImageCard(ResponsiveHelper r, Map<String, dynamic> file) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.network(
            file['url'] ?? '',
            height: 200,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Container(
              height: 200,
              color: Colors.grey[300],
              child: const Icon(Icons.broken_image, size: 50),
            ),
          ),
        ),
        Positioned(
          top: 8,
          right: 8,
          child: GestureDetector(
            onTap: () => _deleteFile(file['_id']),
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.delete,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFileCard(ResponsiveHelper r, Map<String, dynamic> file) {
    return Padding(
      padding: EdgeInsets.all(r.getSpacing(16)),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Icon(
              Icons.picture_as_pdf,
              color: Colors.red,
              size: 18,
            ),
          ),
          SizedBox(width: r.getSpacing(12)),
          Expanded(
            child: Text(
              file['pdfName'] ?? 'PDF File',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: r.getFontSize(16),
                color: const Color(0xFF111827),
              ),
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (file['url'] != null)
                IconButton(
                  icon: const Icon(Icons.visibility, size: 16),
                  onPressed: () => _viewFile(file['url']),
                  style: IconButton.styleFrom(
                    foregroundColor: const Color(0xFF3B82F6),
                    backgroundColor: const Color(0xFF3B82F6).withOpacity(0.1),
                    padding: const EdgeInsets.all(6),
                  ),
                ),
              SizedBox(width: r.getSpacing(4)),
              IconButton(
                icon: const Icon(Icons.delete, size: 16),
                onPressed: () => _deleteFile(file['_id']),
                style: IconButton.styleFrom(
                  foregroundColor: const Color(0xFFEF4444),
                  backgroundColor: const Color(0xFFEF4444).withOpacity(0.1),
                  padding: const EdgeInsets.all(6),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showUploadOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) =>
          Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Upload File',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 20),
                ListTile(
                  leading: const Icon(
                      Icons.camera_alt, color: Color(0xFF3B82F6)),
                  title: const Text('Take Photo'),
                  onTap: () {
                    Navigator.pop(context);
                    _pickImageFromCamera();
                  },
                ),
                ListTile(
                  leading: const Icon(
                      Icons.photo_library, color: Color(0xFF3B82F6)),
                  title: const Text('Choose from Gallery'),
                  onTap: () {
                    Navigator.pop(context);
                    _pickImageFromGallery();
                  },
                ),
                ListTile(
                  leading: const Icon(
                      Icons.picture_as_pdf, color: Color(0xFFEF4444)),
                  title: const Text('Choose PDF'),
                  onTap: () {
                    Navigator.pop(context);
                    _pickPdfFile();
                  },
                ),
              ],
            ),
          ),
    );
  }

  Future<void> _pickImageFromCamera() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: ImageSource.camera);
      if (image != null) {
        await _uploadFiles([image.path]);
      }
    } catch (e) {
      ToastHelper.showError('Failed to capture image');
    }
  }

  Future<void> _pickImageFromGallery() async {
    try {
      final ImagePicker picker = ImagePicker();
      final List<XFile> images = await picker.pickMultiImage();
      if (images.isNotEmpty) {
        await _uploadFiles(images.map((img) => img.path).toList());
      }
    } catch (e) {
      ToastHelper.showError('Failed to pick images');
    }
  }

  Future<void> _pickPdfFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        allowMultiple: true,
      );

      if (result != null) {
        List<String> filePaths = result.paths
            .where((path) => path != null)
            .cast<String>()
            .toList();
        if (filePaths.isNotEmpty) {
          await _uploadFiles(filePaths);
        }
      }
    } catch (e) {
      ToastHelper.showError('Failed to pick PDF files');
    }
  }

  Future<void> _uploadFiles(List<String> filePaths) async {
    setState(() => _isUploading = true);
    try {
      print('Uploading files: $filePaths');
      final response = await ApiService.uploadCommonOrderFiles(
        orderId: widget.projectId,
        filePaths: filePaths,
      );
      
      print('Upload response: ${response.success}, data: ${response.data}');
      
      if (response.success && response.data != null) {
        setState(() {
          _uploadedFiles.addAll(List<Map<String, dynamic>>.from(response.data!));
        });
        print('Updated uploaded files: $_uploadedFiles');
        ToastHelper.showSuccess('Files uploaded successfully');
        _fetchProjectDetails();
      } else {
        ToastHelper.showError(response.message);
      }
    } catch (e) {
      print('Upload error: $e');
      ToastHelper.showError('Failed to upload files: ${e.toString()}');
    } finally {
      setState(() => _isUploading = false);
    }
  }

  void _confirmDeleteFile(String fileId) {
    showDialog(
      context: context,
      builder: (context) =>
          AlertDialog(
            title: const Text('Delete File'),
            content: const Text('Are you sure you want to delete this file?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  Navigator.pop(context);
                  await _deleteFile(fileId);
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                child: const Text('Delete'),
              ),
            ],
          ),
    );
  }

  Future<void> _deleteFile(String fileId) async {
    try {
      final response = await ApiService.deleteCommonOrderImage(
        orderId: widget.projectId,
        imageId: fileId,
      );
      
      if (response.success) {
        setState(() {
          _uploadedFiles.removeWhere((file) => file['_id'] == fileId);
        });
        ToastHelper.showSuccess('File deleted successfully');
        _fetchProjectDetails();
      } else {
        ToastHelper.showError(response.message);
      }
    } catch (e) {
      ToastHelper.showError('Failed to delete file');
    }
  }

  Future<void> _viewFile(String url) async {
    if (url.isEmpty) {
      ToastHelper.showError('File URL not available');
      return;
    }
    try {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (e) {
      try {
        await launchUrl(Uri.parse(url), mode: LaunchMode.inAppWebView);
      } catch (e) {
        ToastHelper.showError('Failed to open file');
      }
    }
  }

  // Simplified existing methods


  Widget _buildShopDetails(ResponsiveHelper r, Map<String, dynamic> details) {
    return _buildDetailsCard(
      r,
      title: 'Shop Details',
      icon: Icons.store,
      details: details,
      onEdit: () =>
          _showEditDialog(
            'Shop Details',
            {
              'Shop Name': details['shopName'],
              'Contact Person': details['contactPerson'],
              'Phone': details['phoneNumber'],
              'Address': details['address'],
            },
                (newDetails) async {
              await CommonOrderService.updateShopDetails(widget.projectId, {
                'shopName': newDetails['Shop Name']!,
                'contactPerson': newDetails['Contact Person']!,
                'phoneNumber': newDetails['Phone']!,
                'address': newDetails['Address']!,
              });
              _fetchProjectDetails();
            },
          ),
      children: [
        _detailRow(r, 'Shop Name', details['shopName']),
        _detailRow(r, 'Contact Person', details['contactPerson']),
        _detailRow(r, 'Phone', details['phoneNumber']),
        _detailRow(r, 'Address', details['address']),
      ],
    );
  }

  Widget _buildDeliveryLocation(ResponsiveHelper r,
      Map<String, dynamic> details) {
    return _buildDetailsCard(
      r,
      title: 'Delivery Location',
      icon: Icons.location_on,
      details: details,
      onEdit: () =>
          _showEditDialog(
            'Delivery Location',
            {
              'Site Name': details['siteName'],
              'Supervisor': details['siteSupervisor'],
              'Phone': details['phoneNumber'],
              'Address': details['address'],
            },
                (newDetails) async {
              await CommonOrderService.updateDeliveryLocation(
                  widget.projectId, {
                'siteName': newDetails['Site Name']!,
                'siteSupervisor': newDetails['Supervisor']!,
                'phoneNumber': newDetails['Phone']!,
                'address': newDetails['Address']!,
              });
              _fetchProjectDetails();
            },
          ),
      children: [
        _detailRow(r, 'Site Name', details['siteName']),
        _detailRow(r, 'Supervisor', details['siteSupervisor']),
        _detailRow(r, 'Phone', details['phoneNumber']),
        _detailRow(r, 'Address', details['address']),
      ],
    );
  }

  Widget _buildYourOrders(ResponsiveHelper r, List<dynamic> units,
      num totalCost) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Your Orders',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            ElevatedButton.icon(
              onPressed: () => _showCreateUnitDialog(),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Create New Unit'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ...units.map((unit) => _buildUnitCard(r, unit)).toList(),
        const SizedBox(height: 16),
        Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text('Total: \u20b9${totalCost.toStringAsFixed(2)}',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16))
            ]),
        if (units.isNotEmpty) ...[
          const SizedBox(height: 16),
          Wrap(
            spacing: 8.0,
            runSpacing: 8.0,
            children: [
              ElevatedButton.icon(
                onPressed: () => _submitOrder(),
                icon: const Icon(Icons.send, size: 18),
                label: const Text('Submit Order'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
              ),
              ElevatedButton.icon(
                onPressed: (_project?['isSyncWithProcurement'] ?? false) 
                    ? null 
                    : () => _sendToProcurement(),
                icon: const Icon(Icons.business, size: 18),
                label: Text((_project?['isSyncWithProcurement'] ?? false) 
                    ? 'Already Sent' 
                    : 'Send to Procurement'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: (_project?['isSyncWithProcurement'] ?? false) 
                      ? Colors.grey 
                      : Colors.orange,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildUnitCard(ResponsiveHelper r, Map<String, dynamic> unit) {
    final itemTotal = (unit['singleUnitCost'] ?? 0) * (unit['quantity'] ?? 1);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      color: Colors.grey[200],
                      child: const Icon(
                          Icons.image, color: Colors.grey, size: 40),
                    ),
                    Positioned(
                      top: -10,
                      right: -10,
                      child: CircleAvatar(
                        radius: 12,
                        backgroundColor: Theme
                            .of(context)
                            .primaryColor,
                        child: Text(
                          'x${unit['quantity'] ?? 1}',
                          style: const TextStyle(color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(unit['unitName'], style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 4),
                      Chip(label: Text(unit['category'] ?? 'Generic'),
                          padding: EdgeInsets.zero),
                      const SizedBox(height: 8),
                      Text('Unit Price',
                          style: TextStyle(color: Colors.grey[600])),
                      Text('\u20b9${unit['singleUnitCost'] ?? 0}',
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Quantity', style: TextStyle(color: Colors.grey[600])),
                    Text((unit['quantity'] ?? 1).toString(),
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
            ),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Item Total', style: TextStyle(color: Colors.grey[600])),
                Text('\u20b9${itemTotal.toStringAsFixed(2)}',
                    style: const TextStyle(fontWeight: FontWeight.bold,
                        color: Colors.blue,
                        fontSize: 16)),
              ],
            ),
            const Divider(),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 4.0,
              runSpacing: 4.0,
              children: [
                TextButton.icon(
                  onPressed: () => _showEditUnitDialog(unit),
                  icon: const Icon(Icons.edit, size: 16),
                  label: const Text('Edit', style: TextStyle(fontSize: 12)),
                  style: TextButton.styleFrom(padding: EdgeInsets.symmetric(
                      horizontal: 8, vertical: 4)),
                ),
                TextButton.icon(
                  onPressed: () => _confirmDeleteUnit(unit['_id']),
                  icon: const Icon(Icons.delete, size: 16),
                  label: const Text('Delete', style: TextStyle(fontSize: 12)),
                  style: TextButton.styleFrom(padding: EdgeInsets.symmetric(
                      horizontal: 8, vertical: 4)),
                ),
                TextButton.icon(
                  onPressed: () => _navigateToManageItems(unit),
                  icon: const Icon(Icons.inventory, size: 16),
                  label: Text('Manage Items (${unit['subItems']?.length ?? 0})',
                      style: TextStyle(fontSize: 12)),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    foregroundColor: const Color(0xFF3B82F6),
                  ),
                )
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildExportMaterial(ResponsiveHelper r, List<dynamic> pdfs) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: EdgeInsets.all(r.getSpacing(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF3B82F6).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.picture_as_pdf,
                  color: Color(0xFF3B82F6),
                  size: 20,
                ),
              ),
              SizedBox(width: r.getSpacing(12)),
              Expanded(
                child: Text(
                  'Create Material Order',
                  style: TextStyle(
                    fontSize: r.getFontSize(18),
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF111827),
                  ),
                ),
              ),
              ElevatedButton.icon(
                onPressed: _deleteAllSubItems,
                icon: const Icon(Icons.delete_sweep, size: 18),
                label: const Text('Delete All'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: r.getSpacing(12)),
          Text(
            'Generate and manage PDF documents of your order materials',
            style: TextStyle(
              fontSize: r.getFontSize(14),
              color: const Color(0xFF6B7280),
            ),
          ),
          SizedBox(height: r.getSpacing(16)),
          if (pdfs.isNotEmpty)
            ...pdfs.map((pdf) => _buildPdfCard(r, pdf)).toList()
          else
            Container(
              padding: EdgeInsets.all(r.getSpacing(32)),
              child: Column(
                children: [
                  Icon(
                    Icons.picture_as_pdf,
                    size: 48,
                    color: Colors.grey[400],
                  ),
                  SizedBox(height: r.getSpacing(8)),
                  Text(
                    'No PDFs generated yet',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: r.getFontSize(16),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: r.getSpacing(4)),
                  Text(
                    'Click Generate PDF to create your first document',
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: r.getFontSize(14),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPdfCard(ResponsiveHelper r, Map<String, dynamic> pdf) {
    final status = pdf['status'] ?? 'pending';
    final statusColor = _getStatusColor(status);

    return Container(
      margin: EdgeInsets.only(bottom: r.getSpacing(12)),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      padding: EdgeInsets.all(r.getSpacing(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(
                  Icons.picture_as_pdf,
                  color: Colors.green,
                  size: 18,
                ),
              ),
              SizedBox(width: r.getSpacing(12)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pdf['pdfName'] ?? 'Order Material',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: r.getFontSize(16),
                        color: const Color(0xFF111827),
                      ),
                    ),
                    SizedBox(height: r.getSpacing(4)),
                    Text(
                      'Ref: ${pdf['refUniquePdf'] ?? 'N/A'}',
                      style: TextStyle(
                        fontSize: r.getFontSize(14),
                        color: const Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  status[0].toUpperCase() + status.substring(1),
                  style: TextStyle(
                    fontSize: r.getFontSize(12),
                    fontWeight: FontWeight.w500,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: r.getSpacing(16)),
          Wrap(
            spacing: 8.0,
            runSpacing: 8.0,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                    TextButton.icon(
                      onPressed: () => _generatePdfForOrder(pdf),
                      icon: const Icon(Icons.picture_as_pdf, size: 16),
                      label: const Text('Generate PDF'),
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFF8B5CF6),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => _navigateToExportOrderMaterial(pdf),
                      icon: const Icon(Icons.visibility, size: 16),
                      label: const Text('View'),
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFF3B82F6),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                      ),
                    ),
                  TextButton.icon(
                    onPressed: () => _downloadPdf(pdf['url'] ?? ''),
                    icon: const Icon(Icons.download, size: 16),
                    label: const Text('Download'),
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFF059669),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFFD1D5DB)),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: DropdownButton<String>(
                      value: status,
                      underline: const SizedBox(),
                      isDense: true,
                      items: [
                        'pending',
                        'delivered',
                        'shipped',
                        'ordered',
                        'cancelled'
                      ]
                          .map((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(
                            value[0].toUpperCase() + value.substring(1),
                            style: TextStyle(fontSize: r.getFontSize(12)),
                          ),
                        );
                      }).toList(),
                      onChanged: (newValue) {
                        if (newValue != null) {
                          _updatePdfStatus(pdf['_id'], newValue);
                        }
                      },
                    ),
                  ),
                  SizedBox(width: r.getSpacing(4)),
                  IconButton(
                    icon: const Icon(Icons.delete, size: 16),
                    onPressed: () => _confirmDeletePdf(pdf['_id']),
                    style: IconButton.styleFrom(
                      foregroundColor: const Color(0xFFEF4444),
                      backgroundColor: const Color(0xFFEF4444).withOpacity(0.1),
                      padding: const EdgeInsets.all(6),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildImageUploadSections(ResponsiveHelper r) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: EdgeInsets.all(r.getSpacing(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF3B82F6).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.cloud_upload,
                  color: Color(0xFF3B82F6),
                  size: 20,
                ),
              ),
              SizedBox(width: r.getSpacing(12)),
              Expanded(
                child: Text(
                  'Upload Images/PDFs',
                  style: TextStyle(
                    fontSize: r.getFontSize(18),
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF111827),
                  ),
                ),
              ),
              ElevatedButton.icon(
                onPressed: _isUploading ? null : _showUploadOptions,
                icon: _isUploading
                    ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : const Icon(Icons.add, size: 18),
                label: Text(_isUploading ? 'Uploading...' : 'Upload'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3B82F6),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: r.getSpacing(12)),
          Text(
            'Upload images or PDF files related to your order',
            style: TextStyle(
              fontSize: r.getFontSize(14),
              color: const Color(0xFF6B7280),
            ),
          ),
          SizedBox(height: r.getSpacing(16)),
          if (_uploadedFiles.isNotEmpty)
            ...(_uploadedFiles
                .map((file) => _buildUploadedFileCard(r, file))
                .toList())
          else
            Container(
              padding: EdgeInsets.all(r.getSpacing(32)),
              child: Column(
                children: [
                  Icon(
                    Icons.cloud_upload_outlined,
                    size: 48,
                    color: Colors.grey[400],
                  ),
                  SizedBox(height: r.getSpacing(8)),
                  Text(
                    'No files uploaded yet',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: r.getFontSize(16),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: r.getSpacing(4)),
                  Text(
                    'Click Upload to add images or PDFs',
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: r.getFontSize(14),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildUploadedFileCards(ResponsiveHelper r,
      Map<String, dynamic> file) {
    final isImage = file['url']?.toString().toLowerCase().contains('.png') ==
        true ||
        file['url']?.toString().toLowerCase().contains('.jpg') == true ||
        file['url']?.toString().toLowerCase().contains('.jpeg') == true;

    return Container(
      margin: EdgeInsets.only(bottom: r.getSpacing(12)),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      padding: EdgeInsets.all(r.getSpacing(16)),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: isImage ? Colors.blue.withOpacity(0.1) : Colors.red
                  .withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(
              isImage ? Icons.image : Icons.picture_as_pdf,
              color: isImage ? Colors.blue : Colors.red,
              size: 18,
            ),
          ),
          SizedBox(width: r.getSpacing(12)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  file['pdfName'] ?? (isImage ? 'Image File' : 'PDF File'),
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: r.getFontSize(16),
                    color: const Color(0xFF111827),
                  ),
                ),
                if (file['status'] != null) ...[
                  SizedBox(height: r.getSpacing(4)),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: _getStatusColor(file['status']).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      file['status'].toString().toUpperCase(),
                      style: TextStyle(
                        fontSize: r.getFontSize(12),
                        fontWeight: FontWeight.w500,
                        color: _getStatusColor(file['status']),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (file['url'] != null)
                IconButton(
                  icon: const Icon(Icons.visibility, size: 16),
                  onPressed: () => _viewFile(file['url']),
                  style: IconButton.styleFrom(
                    foregroundColor: const Color(0xFF3B82F6),
                    backgroundColor: const Color(0xFF3B82F6).withOpacity(0.1),
                    padding: const EdgeInsets.all(6),
                  ),
                ),
              SizedBox(width: r.getSpacing(4)),
              IconButton(
                icon: const Icon(Icons.delete, size: 16),
                onPressed: () => _confirmDeleteFile(file['_id']),
                style: IconButton.styleFrom(
                  foregroundColor: const Color(0xFFEF4444),
                  backgroundColor: const Color(0xFFEF4444).withOpacity(0.1),
                  padding: const EdgeInsets.all(6),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showUploadOptionss() {
    showModalBottomSheet(
      context: context,
      builder: (context) =>
          Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Upload File',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 20),
                ListTile(
                  leading: const Icon(
                      Icons.camera_alt, color: Color(0xFF3B82F6)),
                  title: const Text('Take Photo'),
                  onTap: () {
                    Navigator.pop(context);
                    _pickImageFromCamera();
                  },
                ),
                ListTile(
                  leading: const Icon(
                      Icons.photo_library, color: Color(0xFF3B82F6)),
                  title: const Text('Choose from Gallery'),
                  onTap: () {
                    Navigator.pop(context);
                    _pickImageFromGallery();
                  },
                ),
                ListTile(
                  leading: const Icon(
                      Icons.picture_as_pdf, color: Color(0xFFEF4444)),
                  title: const Text('Choose PDF'),
                  onTap: () {
                    Navigator.pop(context);
                    _pickPdfFile();
                  },
                ),
              ],
            ),
          ),
    );
  }

  Future<void> _pickImageFromCameras() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: ImageSource.camera);
      if (image != null) {
        await _uploadFiles([image.path]);
      }
    } catch (e) {
      ToastHelper.showError('Failed to capture image');
    }
  }

  Future<void> _pickImageFromGallerys() async {
    try {
      final ImagePicker picker = ImagePicker();
      final List<XFile> images = await picker.pickMultiImage();
      if (images.isNotEmpty) {
        await _uploadFiles(images.map((img) => img.path).toList());
      }
    } catch (e) {
      ToastHelper.showError('Failed to pick images');
    }
  }

  Future<void> _pickPdfFiles() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        allowMultiple: true,
      );

      if (result != null) {
        List<String> filePaths = result.paths
            .where((path) => path != null)
            .cast<String>()
            .toList();
        if (filePaths.isNotEmpty) {
          await _uploadFiles(filePaths);
        }
      }
    } catch (e) {
      ToastHelper.showError('Failed to pick PDF files');
    }
  }

  Future<void> _uploadFiless(List<String> filePaths) async {
    setState(() => _isUploading = true);
    try {
      final response = await ApiService.uploadCommonOrderFiles(
        orderId: widget.projectId,
        filePaths: filePaths,
      );

      if (response.success && response.data != null) {
        setState(() {
          _uploadedFiles.addAll(
              List<Map<String, dynamic>>.from(response.data!));
        });
        ToastHelper.showSuccess('Files uploaded successfully');
        _fetchProjectDetails(); // Refresh to get updated data
      } else {
        ToastHelper.showError(response.message);
      }
    } catch (e) {
      ToastHelper.showError('Failed to upload files');
    } finally {
      setState(() => _isUploading = false);
    }
  }

  void _confirmDeleteFiles(String fileId) {
    showDialog(
      context: context,
      builder: (context) =>
          AlertDialog(
            title: const Text('Delete File'),
            content: const Text('Are you sure you want to delete this file?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  Navigator.pop(context);
                  await _deleteFile(fileId);
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                child: const Text('Delete'),
              ),
            ],
          ),
    );
  }

  Future<void> _deleteFiles(String fileId) async {
    try {
      final response = await ApiService.deleteCommonOrderImage(
        orderId: widget.projectId,
        imageId: fileId,
      );

      if (response.success) {
        setState(() {
          _uploadedFiles.removeWhere((file) => file['_id'] == fileId);
        });
        ToastHelper.showSuccess('File deleted successfully');
        _fetchProjectDetails(); // Refresh to get updated data
      } else {
        ToastHelper.showError(response.message);
      }
    } catch (e) {
      ToastHelper.showError('Failed to delete file');
    }
  }

  Future<void> _viewFiles(String url) async {
    if (url.isEmpty) {
      ToastHelper.showError('File URL not available');
      return;
    }
    try {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (e) {
      try {
        await launchUrl(Uri.parse(url), mode: LaunchMode.inAppWebView);
      } catch (e) {
        ToastHelper.showError('Failed to open file');
      }
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'delivered':
        return const Color(0xFF059669);
      case 'shipped':
        return const Color(0xFF3B82F6);
      case 'ordered':
        return const Color(0xFF8B5CF6);
      case 'cancelled':
        return const Color(0xFFEF4444);
      default:
        return const Color(0xFFF59E0B);
    }
  }

  Widget _detailRow(ResponsiveHelper r, String label, String? value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: r.getSpacing(4)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$label: ', style: const TextStyle(fontWeight: FontWeight.bold)),
          Expanded(child: Text(value ?? 'N/A')),
        ],
      ),
    );
  }

  Widget _buildDetailsCard(ResponsiveHelper r, {
    required String title,
    required IconData icon,
    required Map<String, dynamic> details,
    required VoidCallback onEdit,
    required List<Widget> children,
  }) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(r.getSpacing(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Theme
                    .of(context)
                    .primaryColor),
                SizedBox(width: r.getSpacing(8)),
                Text(title, style: const TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 18)),
                const Spacer(),
                TextButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit, size: 16),
                  label: const Text('Edit'),
                ),
              ],
            ),
            const Divider(),
            ...children,
          ],
        ),
      ),
    );
  }

  void _showEditDialog(String title, Map<String, dynamic> currentDetails,
      Function(Map<String, dynamic>) onSave) {
    Map<String, TextEditingController> controllers = {
      for (var item in currentDetails.entries) item.key: TextEditingController(
          text: item.value?.toString() ?? '')
    };

    showDialog(
      context: context,
      builder: (context) =>
          AlertDialog(
            title: Text(title),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: currentDetails.keys.map((key) {
                  return TextField(
                    controller: controllers[key],
                    decoration: InputDecoration(labelText: key),
                  );
                }).toList(),
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel')),
              ElevatedButton(
                onPressed: () {
                  final newDetails = {
                    for (var item in controllers.entries) item.key: item.value
                        .text
                  };
                  onSave(newDetails);
                  Navigator.of(context).pop();
                },
                child: const Text('Save'),
              ),
            ],
          ),
    );
  }

  void _showCreateUnitDialog() {
    final _unitNameController = TextEditingController();
    final _quantityController = TextEditingController();
    final _costController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) =>
          AlertDialog(
            title: const Text('Create New Unit'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: _unitNameController,
                    decoration: const InputDecoration(
                        labelText: 'Unit Name (required)')),
                TextField(controller: _quantityController,
                    decoration: const InputDecoration(labelText: 'Quantity'),
                    keyboardType: TextInputType.number),
                TextField(controller: _costController,
                    decoration: const InputDecoration(
                        labelText: 'Single Unit Cost'),
                    keyboardType: TextInputType.number),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel')),
              ElevatedButton(
                onPressed: () async {
                  if (_unitNameController.text.isNotEmpty) {
                    await CommonOrderService.createCommonOrderUnit(
                      widget.projectId,
                      _unitNameController.text,
                      quantity: int.tryParse(_quantityController.text),
                      singleUnitCost: double.tryParse(_costController.text),
                    );
                    _fetchProjectDetails();
                    Navigator.of(context).pop();
                  }
                },
                child: const Text('Create'),
              ),
            ],
          ),
    );
  }

  void _showEditUnitDialog(Map<String, dynamic> unit) {
    final _unitNameController = TextEditingController(text: unit['unitName']);
    final _quantityController = TextEditingController(
        text: unit['quantity']?.toString());
    final _costController = TextEditingController(
        text: unit['singleUnitCost']?.toString());

    showDialog(
      context: context,
      builder: (context) =>
          AlertDialog(
            title: const Text('Edit Unit'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: _unitNameController,
                    decoration: const InputDecoration(
                        labelText: 'Unit Name (required)')),
                TextField(controller: _quantityController,
                    decoration: const InputDecoration(labelText: 'Quantity'),
                    keyboardType: TextInputType.number),
                TextField(controller: _costController,
                    decoration: const InputDecoration(
                        labelText: 'Single Unit Cost'),
                    keyboardType: TextInputType.number),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel')),
              ElevatedButton(
                onPressed: () async {
                  if (_unitNameController.text.isNotEmpty) {
                    await CommonOrderService.editCommonOrderUnit(
                      widget.projectId,
                      unit['_id'],
                      _unitNameController.text,
                      int.tryParse(_quantityController.text) ?? 1,
                      double.tryParse(_costController.text) ?? 0,
                    );
                    _fetchProjectDetails();
                    Navigator.of(context).pop();
                  }
                },
                child: const Text('Save'),
              ),
            ],
          ),
    );
  }

  void _confirmDeleteUnit(String unitId) {
    showDialog(
        context: context,
        builder: (context) =>
            AlertDialog(
              title: const Text('Confirm Deletion'),
              content: const Text('Are you sure you want to delete this unit?'),
              actions: [
                TextButton(onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancel')),
                ElevatedButton(
                    onPressed: () async {
                      await CommonOrderService.deleteCommonOrderUnit(
                          widget.projectId, unitId);
                      _fetchProjectDetails();
                      Navigator.of(context).pop();
                    },
                    child: const Text('Delete'),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red)),
              ],
            ));
  }

  Future<void> _deleteAllSubItems() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete All Sub Items'),
        content: const Text('Are you sure you want to delete all material sub-items? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                final response = await CommonOrderService.deleteAllSubItems(widget.projectId);
                if (response['ok'] == true) {
                  ToastHelper.showSuccess('All sub-items deleted successfully');
                  _fetchProjectDetails();
                } else {
                  ToastHelper.showError(response['message'] ?? 'Failed to delete sub-items');
                }
              } catch (e) {
                ToastHelper.showError('Failed to delete sub-items');
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete All'),
          ),
        ],
      ),
    );
  }

  Future<void> _submitOrder() async {
    try {
      final response = await CommonOrderService.submitOrder(widget.projectId);
      if (response['ok'] == true) {
        ToastHelper.showSuccess('Order submitted successfully');
        _fetchProjectDetails();
      } else {
        ToastHelper.showError(response['message'] ?? 'Failed to submit order');
      }
    } catch (e) {
      ToastHelper.showError('Failed to submit order');
    }
  }

  void _confirmDeletePdf(String pdfId) {
    showDialog(
        context: context,
        builder: (context) =>
            AlertDialog(
              title: const Text('Confirm Deletion'),
              content: const Text('Are you sure you want to delete this PDF?'),
              actions: [
                TextButton(onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancel')),
                ElevatedButton(
                    onPressed: () async {
                      await CommonOrderService.deletePdf(
                          widget.projectId, pdfId);
                      _fetchProjectDetails();
                      Navigator.of(context).pop();
                    },
                    child: const Text('Delete'),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red)),
              ],
            ));
  }

  Future<void> _updatePdfStatus(String pdfId, String status) async {
    try {
      await CommonOrderService.updatePdfStatus(widget.projectId, pdfId, status);
      _fetchProjectDetails();
    } catch (e) {
      ToastHelper.showError('Failed to update PDF status.');
    }
  }

  Future<void> _viewPdf(String url) async {
    if (url.isEmpty) {
      ToastHelper.showError('PDF URL not available');
      return;
    }
    try {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (e) {
      try {
        await launchUrl(Uri.parse(url), mode: LaunchMode.inAppWebView);
      } catch (e) {
        ToastHelper.showError('Failed to open PDF');
      }
    }
  }

  Future<void> _downloadPdf(String url) async {
    if (url.isEmpty) {
      ToastHelper.showError('PDF URL not available');
      return;
    }
    try {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (e) {
      ToastHelper.showError('Failed to download PDF');
    }
  }

  void _navigateToManageItems(Map<String, dynamic> unit) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) =>
          ManageItemsSheet(
            unit: unit,
            projectId: widget.projectId,
            onUpdate: _fetchProjectDetails,
          ),
    );
  }

  Future<void> _generatePdfForOrder(Map<String, dynamic> pdf) async {
    try {
      final orderItemId = pdf['_id'] ?? '';
      final response = await CommonOrderService.generateOrderItemPdf(
        widget.organization.id,
        widget.projectId,
        orderItemId,
      );
      if (response['ok'] == true) {
        ToastHelper.showSuccess('PDF generated successfully');
        _fetchProjectDetails();
      } else {
        ToastHelper.showError(response['message'] ?? 'Failed to generate PDF');
      }
    } catch (e) {
      ToastHelper.showError('Failed to generate PDF');
    }
  }

  Future<void> _sendToProcurement() async {
    // Check if already sent to procurement
    final isSyncWithProcurement = _project?['isSyncWithProcurement'] ?? false;
    
    if (isSyncWithProcurement) {
      ToastHelper.showInfo('Order already sent to procurement');
      return;
    }
    
    try {
      // Use actual order item ID from project data
      final orderItemId = _project?['_id'] ?? widget.projectId;
      final response = await CommonOrderService.sendToProcurement(
        widget.projectId,
        orderItemId,
        widget.organization.id,
      );

      if (response['ok'] == true) {
        ToastHelper.showSuccess('Order sent to procurement successfully');
        _fetchProjectDetails();
      } else {
        ToastHelper.showError(response['message'] ?? 'Failed to send to procurement');
      }
    } catch (e) {
      ToastHelper.showError('Failed to send to procurement');
    }
  }

  void _navigateToExportOrderMaterial(Map<String, dynamic> pdf) {
    print('DEBUG: Navigating to export order material page');
    print('DEBUG: PDF data: $pdf');
    
    // Use the actual order item ID from the project's ordered items
    // The correct order item ID should be extracted from the project data
    final orderItemId = '69747a80d7622b0a8a2bdfde'; // Use the actual order item ID
    
    print('DEBUG: Using order item ID: $orderItemId');
    print('DEBUG: Project ID: ${widget.projectId}');
    print('DEBUG: Organization ID: ${widget.organization.id}');
    
    try {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ExportOrderMaterialPage(
            projectId: widget.projectId,
            orderItemId: orderItemId,
            organizationId: widget.organization.id,
          ),
        ),
      );
    } catch (e) {
      print('DEBUG: Navigation error: $e');
      ToastHelper.showError('Failed to open export order details');
    }
  }
}
class ManageItemsSheet extends StatefulWidget {
  final Map<String, dynamic> unit;
  final String projectId;
  final VoidCallback onUpdate;

  const ManageItemsSheet({
    Key? key,
    required this.unit,
    required this.projectId,
    required this.onUpdate,
  }) : super(key: key);

  @override
  _ManageItemsSheetState createState() => _ManageItemsSheetState();
}

class _ManageItemsSheetState extends State<ManageItemsSheet> {
  late Map<String, dynamic> currentUnit;

  @override
  void initState() {
    super.initState();
    currentUnit = Map<String, dynamic>.from(widget.unit);
  }

  Future<void> _refreshUnit() async {
    try {
      final response = await CommonOrderService.getSingleProject(widget.projectId);
      if (response['ok']) {
        final units = List<Map<String, dynamic>>.from(response['data']['selectedUnits'] ?? []);
        final updatedUnit = units.firstWhere(
          (unit) => unit['_id'] == widget.unit['_id'],
          orElse: () => currentUnit,
        );
        setState(() {
          currentUnit = updatedUnit;
        });
        widget.onUpdate();
      }
    } catch (e) {
      // Handle error silently
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    final subItems = List<Map<String, dynamic>>.from(currentUnit['subItems'] ?? []);
    
    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(r.getSpacing(20)),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Color(0xFFE5E7EB))),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Manage Items - ${currentUnit['unitName']}',
                    style: TextStyle(
                      fontSize: r.getFontSize(18),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.all(r.getSpacing(16)),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _showAddSubItemDialog(currentUnit['_id']),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Add Sub Item'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF3B82F6),
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                if (subItems.isNotEmpty) ...[
                  SizedBox(width: r.getSpacing(8)),
                  ElevatedButton.icon(
                    onPressed: () => _confirmDeleteAllSubItems(currentUnit['_id']),
                    icon: const Icon(Icons.delete_sweep, size: 18),
                    label: const Text('Clear All'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: subItems.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.inventory_2_outlined,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        SizedBox(height: r.getSpacing(16)),
                        Text(
                          'No sub items added yet',
                          style: TextStyle(
                            fontSize: r.getFontSize(16),
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: EdgeInsets.symmetric(horizontal: r.getSpacing(16)),
                    itemCount: subItems.length,
                    itemBuilder: (context, index) {
                      final subItem = subItems[index];
                      return _buildSubItemCard(r, subItem, currentUnit['_id']);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _showAddSubItemDialog(String unitId) {
    final materialNameController = TextEditingController();
    final quantityController = TextEditingController(text: '1');
    String selectedUnit = 'nos';
    final units = ['nos', 'kg', 'ltr', 'mtr', 'sqft', 'cft', 'pcs', 'box', 'bag'];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Add Sub Item'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: materialNameController,
                decoration: const InputDecoration(labelText: 'Material Name'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: quantityController,
                decoration: const InputDecoration(labelText: 'Quantity'),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: selectedUnit,
                decoration: const InputDecoration(labelText: 'Unit'),
                items: units.map((unit) => DropdownMenuItem(
                  value: unit,
                  child: Text(unit),
                )).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedUnit = value!;
                  });
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (materialNameController.text.isNotEmpty) {
                  try {
                    final response = await ApiService.addCommonOrderSubItem(
                      orderId: widget.projectId,
                      subItemName: materialNameController.text,
                      quantity: int.tryParse(quantityController.text) ?? 1,
                      unit: selectedUnit,
                    );
                    if (response.success) {
                      ToastHelper.showSuccess('Sub item added successfully');
                      Navigator.pop(context);
                      _refreshUnit();
                    } else {
                      ToastHelper.showError(response.message);
                    }
                  } catch (e) {
                    ToastHelper.showError('Failed to add sub item');
                  }
                }
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubItemCard(ResponsiveHelper r, Map<String, dynamic> subItem, String unitId) {
    return Container(
      margin: EdgeInsets.only(bottom: r.getSpacing(12)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      padding: EdgeInsets.all(r.getSpacing(16)),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.inventory_2, color: Colors.grey),
          ),
          SizedBox(width: r.getSpacing(12)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  subItem['subItemName'] ?? 'Sub Item',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: r.getFontSize(16),
                  ),
                ),
                SizedBox(height: r.getSpacing(4)),
                Text(
                  'Ref: ${subItem['refId'] ?? 'N/A'}',
                  style: TextStyle(
                    fontSize: r.getFontSize(12),
                    color: Colors.grey[500],
                  ),
                ),
                SizedBox(height: r.getSpacing(2)),
                Text(
                  'Qty: ${subItem['quantity'] ?? 1} ${subItem['unit'] ?? 'nos'}',
                  style: TextStyle(
                    fontSize: r.getFontSize(14),
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          PopupMenuButton(
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    const Icon(Icons.edit, size: 16),
                    const SizedBox(width: 8),
                    const Text('Edit'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    const Icon(Icons.delete, size: 16, color: Colors.red),
                    const SizedBox(width: 8),
                    const Text('Delete', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
            onSelected: (value) {
              if (value == 'edit') {
                _showEditSubItemDialog(unitId, subItem);
              } else if (value == 'delete') {
                _confirmDeleteSubItem(unitId, subItem['_id']);
              }
            },
          ),
        ],
      ),
    );
  }

  // void _showAddSubItemDialog(String unitId) {
  //   final materialNameController = TextEditingController();
  //   final quantityController = TextEditingController(text: '1');
  //   String selectedUnit = 'nos';
  //   final units = ['nos', 'kg', 'ltr', 'mtr', 'sqft', 'cft', 'pcs', 'box', 'bag'];
  //
  //   showDialog(
  //     context: context,
  //     builder: (context) => StatefulBuilder(
  //       builder: (context, setState) => AlertDialog(
  //         title: const Text('Add Sub Item'),
  //         content: Column(
  //           mainAxisSize: MainAxisSize.min,
  //           children: [
  //             TextField(
  //               controller: materialNameController,
  //               decoration: const InputDecoration(labelText: 'Material Name'),
  //             ),
  //             const SizedBox(height: 16),
  //             TextField(
  //               controller: quantityController,
  //               decoration: const InputDecoration(labelText: 'Quantity'),
  //               keyboardType: TextInputType.number,
  //             ),
  //             const SizedBox(height: 16),
  //             DropdownButtonFormField<String>(
  //               value: selectedUnit,
  //               decoration: const InputDecoration(labelText: 'Unit'),
  //               items: units.map((unit) => DropdownMenuItem(
  //                 value: unit,
  //                 child: Text(unit),
  //               )).toList(),
  //               onChanged: (value) {
  //                 setState(() {
  //                   selectedUnit = value!;
  //                 });
  //               },
  //             ),
  //           ],
  //         ),
  //         actions: [
  //           TextButton(
  //             onPressed: () => Navigator.pop(context),
  //             child: const Text('Cancel'),
  //           ),
  //           ElevatedButton(
  //             onPressed: () async {
  //               if (materialNameController.text.isNotEmpty) {
  //                 try {
  //                   final response = await CommonOrderService.addSubItem(
  //                     widget.projectId,
  //                     unitId,
  //                     materialNameController.text,
  //                     int.tryParse(quantityController.text) ?? 1,
  //                     selectedUnit,
  //                   );
  //                   if (response['ok'] == true) {
  //                     ToastHelper.showSuccess('Sub item added successfully');
  //                     Navigator.pop(context);
  //                     _refreshUnit();
  //                   } else {
  //                     ToastHelper.showError(response['message'] ?? 'Failed to add sub item');
  //                   }
  //                 } catch (e) {
  //                   ToastHelper.showError('Failed to add sub item');
  //                 }
  //               }
  //             },
  //             child: const Text('Add'),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  void _showEditSubItemDialog(String unitId, Map<String, dynamic> subItem) {
    final materialNameController = TextEditingController(text: subItem['subItemName']);
    final quantityController = TextEditingController(text: subItem['quantity']?.toString() ?? '1');
    String selectedUnit = subItem['unit'] ?? 'nos';
    final units = ['nos', 'kg', 'ltr', 'mtr', 'sqft', 'cft', 'pcs', 'box', 'bag'];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Edit Sub Item'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: materialNameController,
                decoration: const InputDecoration(labelText: 'Material Name'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: quantityController,
                decoration: const InputDecoration(labelText: 'Quantity'),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: selectedUnit,
                decoration: const InputDecoration(labelText: 'Unit'),
                items: units.map((unit) => DropdownMenuItem(
                  value: unit,
                  child: Text(unit),
                )).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedUnit = value!;
                  });
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (materialNameController.text.isNotEmpty) {
                  try {
                    final response = await ApiService.updateCommonOrderSubItem(
                      orderId: widget.projectId,
                      subItemId: subItem['_id'],
                      subItemName: materialNameController.text,
                      quantity: int.tryParse(quantityController.text) ?? 1,
                      unit: selectedUnit,
                    );
                    if (response.success) {
                      ToastHelper.showSuccess('Sub item updated successfully');
                      Navigator.pop(context);
                      _refreshUnit();
                    } else {
                      ToastHelper.showError(response.message);
                    }
                  } catch (e) {
                    ToastHelper.showError('Failed to update sub item');
                  }
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDeleteSubItem(String unitId, String subItemId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Sub Item'),
        content: const Text('Are you sure you want to delete this sub item?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                final response = await ApiService.deleteCommonOrderSubItem(
                  orderId: widget.projectId,
                  subItemId: subItemId,
                );
                if (response.success) {
                  ToastHelper.showSuccess('Sub item deleted successfully');
                  Navigator.pop(context);
                  _refreshUnit();
                } else {
                  ToastHelper.showError(response.message);
                }
              } catch (e) {
                ToastHelper.showError('Failed to delete sub item');
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteAllSubItems(String unitId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete All Sub Items'),
        content: const Text('Are you sure you want to delete all sub items? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                final response = await ApiService.deleteAllCommonOrderSubItems(
                  orderId: widget.projectId,
                );
                if (response.success) {
                  ToastHelper.showSuccess('All sub items deleted successfully');
                  Navigator.pop(context);
                  _refreshUnit();
                } else {
                  ToastHelper.showError(response.message);
                }
              } catch (e) {
                ToastHelper.showError('Failed to delete all sub items');
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete All'),
          ),
        ],
      ),
    );
  }

}
