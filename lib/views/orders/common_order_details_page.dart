// import 'package:flutter/material.dart';
// import 'package:vertical_living/models/organization.dart';
// import 'package:vertical_living/models/user_role.dart';
// import 'package:vertical_living/services/orders/common_order_apis.dart';
// import 'package:vertical_living/services/core/api_service_auth.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'package:vertical_living/views/orders/export_order_material_page.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'package:file_picker/file_picker.dart';
// import 'package:image_picker/image_picker.dart';
// import 'dart:io';

// class CommonOrderDetailsPage extends StatefulWidget {
//   final Organization organization;
//   final UserRole userRole;
//   final String projectId;

//   const CommonOrderDetailsPage({
//     Key? key,
//     required this.organization,
//     required this.userRole,
//     required this.projectId,
//   }) : super(key: key);

//   @override
//   _CommonOrderDetailsPageState createState() => _CommonOrderDetailsPageState();
// }

// class _CommonOrderDetailsPageState extends State<CommonOrderDetailsPage> {
//   bool _isLoading = true;
//   Map<String, dynamic>? _project;
//   List<Map<String, dynamic>> _uploadedFiles = [];
//   bool _isUploading = false;

//   @override
//   void initState() {
//     super.initState();
//     _fetchProjectDetails();
//   }

//   Future<void> _fetchProjectDetails() async {
//     setState(() => _isLoading = true);
//     try {
//       final response = await CommonOrderService.getSingleProject(
//         widget.projectId,
//       );
//       print(response);
//       print('Fetch project response: $response');
//       if (response['ok']) {
//         setState(() {
//           _project = response['data'];
//           // Check different possible field names for uploaded files
//           _uploadedFiles = List<Map<String, dynamic>>.from(
//             _project?['uploadedFiles'] ??
//                 _project?['images'] ??
//                 _project?['files'] ??
//                 _project?['uploads'] ??
//                 [],
//           );
//         });
//         print('Loaded uploaded files: $_uploadedFiles');
//         print('Project keys: ${_project?.keys}');
//       } else {
//         ToastHelper.showError(
//           response['message'] ?? 'Failed to load project details.',
//         );
//       }
//     } catch (e) {
//       print('Fetch project error: $e');
//       ToastHelper.showError(
//         'An error occurred while fetching project details.',
//       );
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final r = ResponsiveHelper(context);
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Common Ordering Material'),
//         leading: BackButton(onPressed: () => Navigator.of(context).pop()),
//       ),
//       body: _isLoading
//           ? const Center(child: CircularProgressIndicator())
//           : _project == null
//           ? const Center(child: Text('Project details not available.'))
//           : SafeArea(
//               child: RefreshIndicator(
//                 onRefresh: _fetchProjectDetails,
//                 child: SingleChildScrollView(
//                   padding: EdgeInsets.all(r.getSpacing(16)),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.stretch,
//                     children: [
//                       _buildShopDetails(r, _project!['shopDetails'] ?? {}),
//                       SizedBox(height: r.getSpacing(16)),
//                       _buildDeliveryLocation(
//                         r,
//                         _project!['deliveryLocationDetails'] ?? {},
//                       ),
//                       SizedBox(height: r.getSpacing(16)),
//                       _buildImageUploadSection(r),
//                       SizedBox(height: r.getSpacing(24)),
//                       // _buildYourOrders(
//                       //     r, _project!['selectedUnits'] as List<dynamic>? ?? [],
//                       //     _project!['totalCost'] ?? 0),
//                       SizedBox(height: r.getSpacing(24)),
//                       _buildExportMaterial(
//                         r,
//                         _project!['pdfLink'] as List<dynamic>? ?? [],
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//     );
//   }

//   Widget _buildImageUploadSection(ResponsiveHelper r) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 10,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       padding: EdgeInsets.all(r.getSpacing(20)),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Container(
//                 padding: const EdgeInsets.all(8),
//                 decoration: BoxDecoration(
//                   color: const Color(0xFF3B82F6).withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 child: const Icon(
//                   Icons.cloud_upload,
//                   color: Color(0xFF3B82F6),
//                   size: 20,
//                 ),
//               ),
//               SizedBox(width: r.getSpacing(12)),
//               Expanded(
//                 child: Text(
//                   'Upload Images/PDFs',
//                   style: TextStyle(
//                     fontSize: r.getFontSize(18),
//                     fontWeight: FontWeight.w600,
//                     color: const Color(0xFF111827),
//                   ),
//                 ),
//               ),
//               ElevatedButton.icon(
//                 onPressed: _isUploading ? null : _showUploadOptions,
//                 icon: _isUploading
//                     ? const SizedBox(
//                         width: 16,
//                         height: 16,
//                         child: CircularProgressIndicator(strokeWidth: 2),
//                       )
//                     : const Icon(Icons.add, size: 18),
//                 label: Text(_isUploading ? 'Uploading...' : 'Upload'),
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: const Color(0xFF3B82F6),
//                   foregroundColor: Colors.white,
//                   elevation: 0,
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 16,
//                     vertical: 8,
//                   ),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           SizedBox(height: r.getSpacing(12)),
//           Text(
//             'Upload images or PDF files related to your order',
//             style: TextStyle(
//               fontSize: r.getFontSize(14),
//               color: const Color(0xFF6B7280),
//             ),
//           ),
//           SizedBox(height: r.getSpacing(16)),
//           if (_uploadedFiles.isNotEmpty)
//             ...(_uploadedFiles
//                 .map((file) => _buildUploadedFileCard(r, file))
//                 .toList())
//           else
//             Container(
//               padding: EdgeInsets.all(r.getSpacing(32)),
//               child: Column(
//                 children: [
//                   Icon(
//                     Icons.cloud_upload_outlined,
//                     size: 48,
//                     color: Colors.grey[400],
//                   ),
//                   SizedBox(height: r.getSpacing(8)),
//                   Text(
//                     'No files uploaded yet',
//                     style: TextStyle(
//                       color: Colors.grey[600],
//                       fontSize: r.getFontSize(16),
//                       fontWeight: FontWeight.w500,
//                     ),
//                   ),
//                   SizedBox(height: r.getSpacing(4)),
//                   Text(
//                     'Click Upload to add images or PDFs',
//                     style: TextStyle(
//                       color: Colors.grey[500],
//                       fontSize: r.getFontSize(14),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//         ],
//       ),
//     );
//   }

//   Widget _buildUploadedFileCard(ResponsiveHelper r, Map<String, dynamic> file) {
//     final isImage =
//         file['url']?.toString().toLowerCase().contains('.png') == true ||
//         file['url']?.toString().toLowerCase().contains('.jpg') == true ||
//         file['url']?.toString().toLowerCase().contains('.jpeg') == true;

//     return Container(
//       margin: EdgeInsets.only(bottom: r.getSpacing(12)),
//       decoration: BoxDecoration(
//         color: const Color(0xFFF9FAFB),
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(color: const Color(0xFFE5E7EB)),
//       ),
//       child: isImage ? _buildImageCard(r, file) : _buildFileCard(r, file),
//     );
//   }

//   Widget _buildImageCard(ResponsiveHelper r, Map<String, dynamic> file) {
//     return Stack(
//       children: [
//         ClipRRect(
//           borderRadius: BorderRadius.circular(8),
//           child: Image.network(
//             file['url'] ?? '',
//             height: 200,
//             width: double.infinity,
//             fit: BoxFit.cover,
//             errorBuilder: (context, error, stackTrace) => Container(
//               height: 200,
//               color: Colors.grey[300],
//               child: const Icon(Icons.broken_image, size: 50),
//             ),
//           ),
//         ),
//         Positioned(
//           top: 8,
//           right: 8,
//           child: GestureDetector(
//             onTap: () => _deleteFile(file['_id']),
//             child: Container(
//               padding: const EdgeInsets.all(6),
//               decoration: BoxDecoration(
//                 color: Colors.red,
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               child: const Icon(Icons.delete, color: Colors.white, size: 20),
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildFileCard(ResponsiveHelper r, Map<String, dynamic> file) {
//     return Padding(
//       padding: EdgeInsets.all(r.getSpacing(16)),
//       child: Row(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(6),
//             decoration: BoxDecoration(
//               color: Colors.red.withOpacity(0.1),
//               borderRadius: BorderRadius.circular(6),
//             ),
//             child: const Icon(
//               Icons.picture_as_pdf,
//               color: Colors.red,
//               size: 18,
//             ),
//           ),
//           SizedBox(width: r.getSpacing(12)),
//           Expanded(
//             child: Text(
//               file['pdfName'] ?? 'PDF File',
//               style: TextStyle(
//                 fontWeight: FontWeight.w600,
//                 fontSize: r.getFontSize(16),
//                 color: const Color(0xFF111827),
//               ),
//             ),
//           ),
//           Row(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               if (file['url'] != null)
//                 IconButton(
//                   icon: const Icon(Icons.visibility, size: 16),
//                   onPressed: () => _viewFile(file['url']),
//                   style: IconButton.styleFrom(
//                     foregroundColor: const Color(0xFF3B82F6),
//                     backgroundColor: const Color(0xFF3B82F6).withOpacity(0.1),
//                     padding: const EdgeInsets.all(6),
//                   ),
//                 ),
//               SizedBox(width: r.getSpacing(4)),
//               IconButton(
//                 icon: const Icon(Icons.delete, size: 16),
//                 onPressed: () => _deleteFile(file['_id']),
//                 style: IconButton.styleFrom(
//                   foregroundColor: const Color(0xFFEF4444),
//                   backgroundColor: const Color(0xFFEF4444).withOpacity(0.1),
//                   padding: const EdgeInsets.all(6),
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   void _showUploadOptions() {
//     showModalBottomSheet(
//       context: context,
//       builder: (context) => Container(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Text(
//               'Upload File',
//               style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
//             ),
//             const SizedBox(height: 20),
//             ListTile(
//               leading: const Icon(Icons.camera_alt, color: Color(0xFF3B82F6)),
//               title: const Text('Take Photo'),
//               onTap: () {
//                 Navigator.pop(context);
//                 _pickImageFromCamera();
//               },
//             ),
//             ListTile(
//               leading: const Icon(
//                 Icons.photo_library,
//                 color: Color(0xFF3B82F6),
//               ),
//               title: const Text('Choose from Gallery'),
//               onTap: () {
//                 Navigator.pop(context);
//                 _pickImageFromGallery();
//               },
//             ),
//             ListTile(
//               leading: const Icon(
//                 Icons.picture_as_pdf,
//                 color: Color(0xFFEF4444),
//               ),
//               title: const Text('Choose PDF'),
//               onTap: () {
//                 Navigator.pop(context);
//                 _pickPdfFile();
//               },
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Future<void> _pickImageFromCamera() async {
//     try {
//       final ImagePicker picker = ImagePicker();
//       final XFile? image = await picker.pickImage(source: ImageSource.camera);
//       if (image != null) {
//         await _uploadFiles([image.path]);
//       }
//     } catch (e) {
//       ToastHelper.showError('Failed to capture image');
//     }
//   }

//   Future<void> _pickImageFromGallery() async {
//     try {
//       final ImagePicker picker = ImagePicker();
//       final List<XFile> images = await picker.pickMultiImage();
//       if (images.isNotEmpty) {
//         await _uploadFiles(images.map((img) => img.path).toList());
//       }
//     } catch (e) {
//       ToastHelper.showError('Failed to pick images');
//     }
//   }

//   Future<void> _pickPdfFile() async {
//     try {
//       FilePickerResult? result = await FilePicker.platform.pickFiles(
//         type: FileType.custom,
//         allowedExtensions: ['pdf'],
//         allowMultiple: true,
//       );

//       if (result != null) {
//         List<String> filePaths = result.paths
//             .where((path) => path != null)
//             .cast<String>()
//             .toList();
//         if (filePaths.isNotEmpty) {
//           await _uploadFiles(filePaths);
//         }
//       }
//     } catch (e) {
//       ToastHelper.showError('Failed to pick PDF files');
//     }
//   }

//   Future<void> _uploadFiles(List<String> filePaths) async {
//     setState(() => _isUploading = true);
//     try {
//       print('Uploading files: $filePaths');
//       final response = await ApiService.uploadCommonOrderFiles(
//         orderId: widget.projectId,
//         filePaths: filePaths,
//       );

//       print('Upload response: ${response.success}, data: ${response.data}');

//       if (response.success && response.data != null) {
//         setState(() {
//           _uploadedFiles.addAll(
//             List<Map<String, dynamic>>.from(response.data!),
//           );
//         });
//         print('Updated uploaded files: $_uploadedFiles');
//         ToastHelper.showSuccess('Files uploaded successfully');
//         _fetchProjectDetails();
//       } else {
//         ToastHelper.showError(response.message);
//       }
//     } catch (e) {
//       print('Upload error: $e');
//       ToastHelper.showError('Failed to upload files: ${e.toString()}');
//     } finally {
//       setState(() => _isUploading = false);
//     }
//   }

//   void _confirmDeleteFile(String fileId) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Delete File'),
//         content: const Text('Are you sure you want to delete this file?'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('Cancel'),
//           ),
//           ElevatedButton(
//             onPressed: () async {
//               Navigator.pop(context);
//               await _deleteFile(fileId);
//             },
//             style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
//             child: const Text('Delete'),
//           ),
//         ],
//       ),
//     );
//   }

//   Future<void> _deleteFile(String fileId) async {
//     try {
//       final response = await ApiService.deleteCommonOrderImage(
//         orderId: widget.projectId,
//         imageId: fileId,
//       );

//       if (response.success) {
//         setState(() {
//           _uploadedFiles.removeWhere((file) => file['_id'] == fileId);
//         });
//         ToastHelper.showSuccess('File deleted successfully');
//         _fetchProjectDetails();
//       } else {
//         ToastHelper.showError(response.message);
//       }
//     } catch (e) {
//       ToastHelper.showError('Failed to delete file');
//     }
//   }

//   Future<void> _viewFile(String url) async {
//     if (url.isEmpty) {
//       ToastHelper.showError('File URL not available');
//       return;
//     }
//     try {
//       await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
//     } catch (e) {
//       try {
//         await launchUrl(Uri.parse(url), mode: LaunchMode.inAppWebView);
//       } catch (e) {
//         ToastHelper.showError('Failed to open file');
//       }
//     }
//   }

//   // Simplified existing methods

//   Widget _buildShopDetails(ResponsiveHelper r, Map<String, dynamic> details) {
//     return _buildDetailsCard(
//       r,
//       title: 'Shop Details',
//       icon: Icons.store,
//       details: details,
//       onEdit: () => _showEditDialog(
//         'Shop Details',
//         {
//           'Shop Name': details['shopName'],
//           'Contact Person': details['contactPerson'],
//           'Phone': details['phoneNumber'],
//           'Address': details['address'],
//         },
//         (newDetails) async {
//           await CommonOrderService.updateShopDetails(widget.projectId, {
//             'shopName': newDetails['Shop Name']!,
//             'contactPerson': newDetails['Contact Person']!,
//             'phoneNumber': newDetails['Phone']!,
//             'address': newDetails['Address']!,
//           });
//           _fetchProjectDetails();
//         },
//       ),
//       children: [
//         _detailRow(r, 'Shop Name', details['shopName']),
//         _detailRow(r, 'Contact Person', details['contactPerson']),
//         _detailRow(r, 'Phone', details['phoneNumber']),
//         _detailRow(r, 'Address', details['address']),
//       ],
//     );
//   }

//   Widget _buildDeliveryLocation(
//     ResponsiveHelper r,
//     Map<String, dynamic> details,
//   ) {
//     return _buildDetailsCard(
//       r,
//       title: 'Delivery Location',
//       icon: Icons.location_on,
//       details: details,
//       onEdit: () => _showEditDialog(
//         'Delivery Location',
//         {
//           'Site Name': details['siteName'],
//           'Supervisor': details['siteSupervisor'],
//           'Phone': details['phoneNumber'],
//           'Address': details['address'],
//         },
//         (newDetails) async {
//           await CommonOrderService.updateDeliveryLocation(widget.projectId, {
//             'siteName': newDetails['Site Name']!,
//             'siteSupervisor': newDetails['Supervisor']!,
//             'phoneNumber': newDetails['Phone']!,
//             'address': newDetails['Address']!,
//           });
//           _fetchProjectDetails();
//         },
//       ),
//       children: [
//         _detailRow(r, 'Site Name', details['siteName']),
//         _detailRow(r, 'Supervisor', details['siteSupervisor']),
//         _detailRow(r, 'Phone', details['phoneNumber']),
//         _detailRow(r, 'Address', details['address']),
//       ],
//     );
//   }

//   Widget _buildYourOrders(
//     ResponsiveHelper r,
//     List<dynamic> units,
//     num totalCost,
//   ) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             const Text(
//               'Your Orders',
//               style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
//             ),
//             ElevatedButton.icon(
//               onPressed: () => _showCreateUnitDialog(),
//               icon: const Icon(Icons.add, size: 18),
//               label: const Text('Create New Unit'),
//             ),
//           ],
//         ),
//         const SizedBox(height: 16),
//         ...units.map((unit) => _buildUnitCard(r, unit)).toList(),
//         const SizedBox(height: 16),
//         Row(
//           mainAxisAlignment: MainAxisAlignment.end,
//           children: [
//             Text(
//               'Total: \u20b9${totalCost.toStringAsFixed(2)}',
//               style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
//             ),
//           ],
//         ),
//         if (units.isNotEmpty) ...[
//           const SizedBox(height: 16),
//           Wrap(
//             spacing: 8.0,
//             runSpacing: 8.0,
//             children: [
//               ElevatedButton.icon(
//                 onPressed: () => _submitOrder(),
//                 icon: const Icon(Icons.send, size: 18),
//                 label: const Text('Submit Order'),
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.green,
//                   foregroundColor: Colors.white,
//                 ),
//               ),
//               ElevatedButton.icon(
//                 onPressed: (_project?['isSyncWithProcurement'] ?? false)
//                     ? null
//                     : () => _sendToProcurement(),
//                 icon: const Icon(Icons.business, size: 18),
//                 label: Text(
//                   (_project?['isSyncWithProcurement'] ?? false)
//                       ? 'Already Sent'
//                       : 'Send to Procurement',
//                 ),
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: (_project?['isSyncWithProcurement'] ?? false)
//                       ? Colors.grey
//                       : Colors.orange,
//                   foregroundColor: Colors.white,
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ],
//     );
//   }

//   Widget _buildUnitCard(ResponsiveHelper r, Map<String, dynamic> unit) {
//     final itemTotal = (unit['singleUnitCost'] ?? 0) * (unit['quantity'] ?? 1);

//     return Card(
//       margin: const EdgeInsets.only(bottom: 16),
//       child: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           children: [
//             Row(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Stack(
//                   clipBehavior: Clip.none,
//                   children: [
//                     Container(
//                       width: 80,
//                       height: 80,
//                       color: Colors.grey[200],
//                       child: const Icon(
//                         Icons.image,
//                         color: Colors.grey,
//                         size: 40,
//                       ),
//                     ),
//                     Positioned(
//                       top: -10,
//                       right: -10,
//                       child: CircleAvatar(
//                         radius: 12,
//                         backgroundColor: Theme.of(context).primaryColor,
//                         child: Text(
//                           'x${unit['quantity'] ?? 1}',
//                           style: const TextStyle(
//                             color: Colors.white,
//                             fontSize: 12,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(width: 16),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         unit['unitName'],
//                         style: const TextStyle(
//                           fontWeight: FontWeight.bold,
//                           fontSize: 16,
//                         ),
//                       ),
//                       const SizedBox(height: 4),
//                       Chip(
//                         label: Text(unit['category'] ?? 'Generic'),
//                         padding: EdgeInsets.zero,
//                       ),
//                       const SizedBox(height: 8),
//                       Text(
//                         'Unit Price',
//                         style: TextStyle(color: Colors.grey[600]),
//                       ),
//                       Text(
//                         '\u20b9${unit['singleUnitCost'] ?? 0}',
//                         style: const TextStyle(fontWeight: FontWeight.bold),
//                       ),
//                     ],
//                   ),
//                 ),
//                 const SizedBox(width: 16),
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text('Quantity', style: TextStyle(color: Colors.grey[600])),
//                     Text(
//                       (unit['quantity'] ?? 1).toString(),
//                       style: const TextStyle(fontWeight: FontWeight.bold),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//             const Divider(),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text('Item Total', style: TextStyle(color: Colors.grey[600])),
//                 Text(
//                   '\u20b9${itemTotal.toStringAsFixed(2)}',
//                   style: const TextStyle(
//                     fontWeight: FontWeight.bold,
//                     color: Colors.blue,
//                     fontSize: 16,
//                   ),
//                 ),
//               ],
//             ),
//             const Divider(),
//             Wrap(
//               alignment: WrapAlignment.end,
//               spacing: 4.0,
//               runSpacing: 4.0,
//               children: [
//                 TextButton.icon(
//                   onPressed: () => _showEditUnitDialog(unit),
//                   icon: const Icon(Icons.edit, size: 16),
//                   label: const Text('Edit', style: TextStyle(fontSize: 12)),
//                   style: TextButton.styleFrom(
//                     padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                   ),
//                 ),
//                 TextButton.icon(
//                   onPressed: () => _confirmDeleteUnit(unit['_id']),
//                   icon: const Icon(Icons.delete, size: 16),
//                   label: const Text('Delete', style: TextStyle(fontSize: 12)),
//                   style: TextButton.styleFrom(
//                     padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                   ),
//                 ),
//                 TextButton.icon(
//                   onPressed: () => _navigateToManageItems(unit),
//                   icon: const Icon(Icons.inventory, size: 16),
//                   label: Text(
//                     'Manage Items (${unit['subItems']?.length ?? 0})',
//                     style: TextStyle(fontSize: 12),
//                   ),
//                   style: TextButton.styleFrom(
//                     padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                     foregroundColor: const Color(0xFF3B82F6),
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildExportMaterial(ResponsiveHelper r, List<dynamic> pdfs) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 10,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       padding: EdgeInsets.all(r.getSpacing(20)),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Container(
//                 padding: const EdgeInsets.all(8),
//                 decoration: BoxDecoration(
//                   color: const Color(0xFF3B82F6).withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 child: const Icon(
//                   Icons.picture_as_pdf,
//                   color: Color(0xFF3B82F6),
//                   size: 20,
//                 ),
//               ),
//               SizedBox(width: r.getSpacing(12)),
//               Expanded(
//                 child: Text(
//                   'Create Material Order',
//                   style: TextStyle(
//                     fontSize: r.getFontSize(18),
//                     fontWeight: FontWeight.w600,
//                     color: const Color(0xFF111827),
//                   ),
//                 ),
//               ),
//               ElevatedButton.icon(
//                 onPressed: _deleteAllSubItems,
//                 icon: const Icon(Icons.delete_sweep, size: 18),
//                 label: const Text('Delete All'),
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.red,
//                   foregroundColor: Colors.white,
//                   elevation: 0,
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 16,
//                     vertical: 8,
//                   ),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           SizedBox(height: r.getSpacing(12)),
//           Text(
//             'Generate and manage PDF documents of your order materials',
//             style: TextStyle(
//               fontSize: r.getFontSize(14),
//               color: const Color(0xFF6B7280),
//             ),
//           ),
//           SizedBox(height: r.getSpacing(16)),
//           if (pdfs.isNotEmpty)
//             ...pdfs.map((pdf) => _buildPdfCard(r, pdf)).toList()
//           else
//             Container(
//               padding: EdgeInsets.all(r.getSpacing(32)),
//               child: Column(
//                 children: [
//                   Icon(Icons.picture_as_pdf, size: 48, color: Colors.grey[400]),
//                   SizedBox(height: r.getSpacing(8)),
//                   Text(
//                     'No PDFs generated yet',
//                     style: TextStyle(
//                       color: Colors.grey[600],
//                       fontSize: r.getFontSize(16),
//                       fontWeight: FontWeight.w500,
//                     ),
//                   ),
//                   SizedBox(height: r.getSpacing(4)),
//                   Text(
//                     'Click Generate PDF to create your first document',
//                     style: TextStyle(
//                       color: Colors.grey[500],
//                       fontSize: r.getFontSize(14),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//         ],
//       ),
//     );
//   }

//   Widget _buildPdfCard(ResponsiveHelper r, Map<String, dynamic> pdf) {
//     final status = pdf['status'] ?? 'pending';
//     final statusColor = _getStatusColor(status);

//     return Container(
//       margin: EdgeInsets.only(bottom: r.getSpacing(12)),
//       decoration: BoxDecoration(
//         color: const Color(0xFFF9FAFB),
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(color: const Color(0xFFE5E7EB)),
//       ),
//       padding: EdgeInsets.all(r.getSpacing(16)),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Container(
//                 padding: const EdgeInsets.all(6),
//                 decoration: BoxDecoration(
//                   color: Colors.green.withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(6),
//                 ),
//                 child: const Icon(
//                   Icons.picture_as_pdf,
//                   color: Colors.green,
//                   size: 18,
//                 ),
//               ),
//               SizedBox(width: r.getSpacing(12)),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       pdf['pdfName'] ?? 'Order Material',
//                       style: TextStyle(
//                         fontWeight: FontWeight.w600,
//                         fontSize: r.getFontSize(16),
//                         color: const Color(0xFF111827),
//                       ),
//                     ),
//                     SizedBox(height: r.getSpacing(4)),
//                     Text(
//                       'Ref: ${pdf['refUniquePdf'] ?? 'N/A'}',
//                       style: TextStyle(
//                         fontSize: r.getFontSize(14),
//                         color: const Color(0xFF6B7280),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                 decoration: BoxDecoration(
//                   color: statusColor.withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(4),
//                 ),
//                 child: Text(
//                   status[0].toUpperCase() + status.substring(1),
//                   style: TextStyle(
//                     fontSize: r.getFontSize(12),
//                     fontWeight: FontWeight.w500,
//                     color: statusColor,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           SizedBox(height: r.getSpacing(16)),
//           Wrap(
//             spacing: 8.0,
//             runSpacing: 8.0,
//             alignment: WrapAlignment.spaceBetween,
//             children: [
//               Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   TextButton.icon(
//                     onPressed: () => _generatePdfForOrder(pdf),
//                     icon: const Icon(Icons.picture_as_pdf, size: 16),
//                     label: const Text('Generate PDF'),
//                     style: TextButton.styleFrom(
//                       foregroundColor: const Color(0xFF8B5CF6),
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 8,
//                         vertical: 4,
//                       ),
//                     ),
//                   ),
//                   TextButton.icon(
//                     onPressed: () => _navigateToExportOrderMaterial(pdf),
//                     icon: const Icon(Icons.visibility, size: 16),
//                     label: const Text('View'),
//                     style: TextButton.styleFrom(
//                       foregroundColor: const Color(0xFF3B82F6),
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 8,
//                         vertical: 4,
//                       ),
//                     ),
//                   ),
//                   TextButton.icon(
//                     onPressed: () => _downloadPdf(pdf['url'] ?? ''),
//                     icon: const Icon(Icons.download, size: 16),
//                     label: const Text('Download'),
//                     style: TextButton.styleFrom(
//                       foregroundColor: const Color(0xFF059669),
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 8,
//                         vertical: 4,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//               Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Container(
//                     padding: const EdgeInsets.symmetric(horizontal: 6),
//                     decoration: BoxDecoration(
//                       border: Border.all(color: const Color(0xFFD1D5DB)),
//                       borderRadius: BorderRadius.circular(6),
//                     ),
//                     child: DropdownButton<String>(
//                       value: status,
//                       underline: const SizedBox(),
//                       isDense: true,
//                       items:
//                           [
//                             'pending',
//                             'delivered',
//                             'shipped',
//                             'ordered',
//                             'cancelled',
//                           ].map((String value) {
//                             return DropdownMenuItem<String>(
//                               value: value,
//                               child: Text(
//                                 value[0].toUpperCase() + value.substring(1),
//                                 style: TextStyle(fontSize: r.getFontSize(12)),
//                               ),
//                             );
//                           }).toList(),
//                       onChanged: (newValue) {
//                         if (newValue != null) {
//                           _updatePdfStatus(pdf['_id'], newValue);
//                         }
//                       },
//                     ),
//                   ),
//                   SizedBox(width: r.getSpacing(4)),
//                   IconButton(
//                     icon: const Icon(Icons.delete, size: 16),
//                     onPressed: () => _confirmDeletePdf(pdf['_id']),
//                     style: IconButton.styleFrom(
//                       foregroundColor: const Color(0xFFEF4444),
//                       backgroundColor: const Color(0xFFEF4444).withOpacity(0.1),
//                       padding: const EdgeInsets.all(6),
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildImageUploadSections(ResponsiveHelper r) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 10,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       padding: EdgeInsets.all(r.getSpacing(20)),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Container(
//                 padding: const EdgeInsets.all(8),
//                 decoration: BoxDecoration(
//                   color: const Color(0xFF3B82F6).withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 child: const Icon(
//                   Icons.cloud_upload,
//                   color: Color(0xFF3B82F6),
//                   size: 20,
//                 ),
//               ),
//               SizedBox(width: r.getSpacing(12)),
//               Expanded(
//                 child: Text(
//                   'Upload Images/PDFs',
//                   style: TextStyle(
//                     fontSize: r.getFontSize(18),
//                     fontWeight: FontWeight.w600,
//                     color: const Color(0xFF111827),
//                   ),
//                 ),
//               ),
//               ElevatedButton.icon(
//                 onPressed: _isUploading ? null : _showUploadOptions,
//                 icon: _isUploading
//                     ? const SizedBox(
//                         width: 16,
//                         height: 16,
//                         child: CircularProgressIndicator(strokeWidth: 2),
//                       )
//                     : const Icon(Icons.add, size: 18),
//                 label: Text(_isUploading ? 'Uploading...' : 'Upload'),
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: const Color(0xFF3B82F6),
//                   foregroundColor: Colors.white,
//                   elevation: 0,
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 16,
//                     vertical: 8,
//                   ),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           SizedBox(height: r.getSpacing(12)),
//           Text(
//             'Upload images or PDF files related to your order',
//             style: TextStyle(
//               fontSize: r.getFontSize(14),
//               color: const Color(0xFF6B7280),
//             ),
//           ),
//           SizedBox(height: r.getSpacing(16)),
//           if (_uploadedFiles.isNotEmpty)
//             ...(_uploadedFiles
//                 .map((file) => _buildUploadedFileCard(r, file))
//                 .toList())
//           else
//             Container(
//               padding: EdgeInsets.all(r.getSpacing(32)),
//               child: Column(
//                 children: [
//                   Icon(
//                     Icons.cloud_upload_outlined,
//                     size: 48,
//                     color: Colors.grey[400],
//                   ),
//                   SizedBox(height: r.getSpacing(8)),
//                   Text(
//                     'No files uploaded yet',
//                     style: TextStyle(
//                       color: Colors.grey[600],
//                       fontSize: r.getFontSize(16),
//                       fontWeight: FontWeight.w500,
//                     ),
//                   ),
//                   SizedBox(height: r.getSpacing(4)),
//                   Text(
//                     'Click Upload to add images or PDFs',
//                     style: TextStyle(
//                       color: Colors.grey[500],
//                       fontSize: r.getFontSize(14),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//         ],
//       ),
//     );
//   }

//   Widget _buildUploadedFileCards(
//     ResponsiveHelper r,
//     Map<String, dynamic> file,
//   ) {
//     final isImage =
//         file['url']?.toString().toLowerCase().contains('.png') == true ||
//         file['url']?.toString().toLowerCase().contains('.jpg') == true ||
//         file['url']?.toString().toLowerCase().contains('.jpeg') == true;

//     return Container(
//       margin: EdgeInsets.only(bottom: r.getSpacing(12)),
//       decoration: BoxDecoration(
//         color: const Color(0xFFF9FAFB),
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(color: const Color(0xFFE5E7EB)),
//       ),
//       padding: EdgeInsets.all(r.getSpacing(16)),
//       child: Row(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(6),
//             decoration: BoxDecoration(
//               color: isImage
//                   ? Colors.blue.withOpacity(0.1)
//                   : Colors.red.withOpacity(0.1),
//               borderRadius: BorderRadius.circular(6),
//             ),
//             child: Icon(
//               isImage ? Icons.image : Icons.picture_as_pdf,
//               color: isImage ? Colors.blue : Colors.red,
//               size: 18,
//             ),
//           ),
//           SizedBox(width: r.getSpacing(12)),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   file['pdfName'] ?? (isImage ? 'Image File' : 'PDF File'),
//                   style: TextStyle(
//                     fontWeight: FontWeight.w600,
//                     fontSize: r.getFontSize(16),
//                     color: const Color(0xFF111827),
//                   ),
//                 ),
//                 if (file['status'] != null) ...[
//                   SizedBox(height: r.getSpacing(4)),
//                   Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 8,
//                       vertical: 2,
//                     ),
//                     decoration: BoxDecoration(
//                       color: _getStatusColor(file['status']).withOpacity(0.1),
//                       borderRadius: BorderRadius.circular(4),
//                     ),
//                     child: Text(
//                       file['status'].toString().toUpperCase(),
//                       style: TextStyle(
//                         fontSize: r.getFontSize(12),
//                         fontWeight: FontWeight.w500,
//                         color: _getStatusColor(file['status']),
//                       ),
//                     ),
//                   ),
//                 ],
//               ],
//             ),
//           ),
//           Row(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               if (file['url'] != null)
//                 IconButton(
//                   icon: const Icon(Icons.visibility, size: 16),
//                   onPressed: () => _viewFile(file['url']),
//                   style: IconButton.styleFrom(
//                     foregroundColor: const Color(0xFF3B82F6),
//                     backgroundColor: const Color(0xFF3B82F6).withOpacity(0.1),
//                     padding: const EdgeInsets.all(6),
//                   ),
//                 ),
//               SizedBox(width: r.getSpacing(4)),
//               IconButton(
//                 icon: const Icon(Icons.delete, size: 16),
//                 onPressed: () => _confirmDeleteFile(file['_id']),
//                 style: IconButton.styleFrom(
//                   foregroundColor: const Color(0xFFEF4444),
//                   backgroundColor: const Color(0xFFEF4444).withOpacity(0.1),
//                   padding: const EdgeInsets.all(6),
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   void _showUploadOptionss() {
//     showModalBottomSheet(
//       context: context,
//       builder: (context) => Container(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Text(
//               'Upload File',
//               style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
//             ),
//             const SizedBox(height: 20),
//             ListTile(
//               leading: const Icon(Icons.camera_alt, color: Color(0xFF3B82F6)),
//               title: const Text('Take Photo'),
//               onTap: () {
//                 Navigator.pop(context);
//                 _pickImageFromCamera();
//               },
//             ),
//             ListTile(
//               leading: const Icon(
//                 Icons.photo_library,
//                 color: Color(0xFF3B82F6),
//               ),
//               title: const Text('Choose from Gallery'),
//               onTap: () {
//                 Navigator.pop(context);
//                 _pickImageFromGallery();
//               },
//             ),
//             ListTile(
//               leading: const Icon(
//                 Icons.picture_as_pdf,
//                 color: Color(0xFFEF4444),
//               ),
//               title: const Text('Choose PDF'),
//               onTap: () {
//                 Navigator.pop(context);
//                 _pickPdfFile();
//               },
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Future<void> _pickImageFromCameras() async {
//     try {
//       final ImagePicker picker = ImagePicker();
//       final XFile? image = await picker.pickImage(source: ImageSource.camera);
//       if (image != null) {
//         await _uploadFiles([image.path]);
//       }
//     } catch (e) {
//       ToastHelper.showError('Failed to capture image');
//     }
//   }

//   Future<void> _pickImageFromGallerys() async {
//     try {
//       final ImagePicker picker = ImagePicker();
//       final List<XFile> images = await picker.pickMultiImage();
//       if (images.isNotEmpty) {
//         await _uploadFiles(images.map((img) => img.path).toList());
//       }
//     } catch (e) {
//       ToastHelper.showError('Failed to pick images');
//     }
//   }

//   Future<void> _pickPdfFiles() async {
//     try {
//       FilePickerResult? result = await FilePicker.platform.pickFiles(
//         type: FileType.custom,
//         allowedExtensions: ['pdf'],
//         allowMultiple: true,
//       );

//       if (result != null) {
//         List<String> filePaths = result.paths
//             .where((path) => path != null)
//             .cast<String>()
//             .toList();
//         if (filePaths.isNotEmpty) {
//           await _uploadFiles(filePaths);
//         }
//       }
//     } catch (e) {
//       ToastHelper.showError('Failed to pick PDF files');
//     }
//   }

//   Future<void> _uploadFiless(List<String> filePaths) async {
//     setState(() => _isUploading = true);
//     try {
//       final response = await ApiService.uploadCommonOrderFiles(
//         orderId: widget.projectId,
//         filePaths: filePaths,
//       );

//       if (response.success && response.data != null) {
//         setState(() {
//           _uploadedFiles.addAll(
//             List<Map<String, dynamic>>.from(response.data!),
//           );
//         });
//         ToastHelper.showSuccess('Files uploaded successfully');
//         _fetchProjectDetails(); // Refresh to get updated data
//       } else {
//         ToastHelper.showError(response.message);
//       }
//     } catch (e) {
//       ToastHelper.showError('Failed to upload files');
//     } finally {
//       setState(() => _isUploading = false);
//     }
//   }

//   void _confirmDeleteFiles(String fileId) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Delete File'),
//         content: const Text('Are you sure you want to delete this file?'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('Cancel'),
//           ),
//           ElevatedButton(
//             onPressed: () async {
//               Navigator.pop(context);
//               await _deleteFile(fileId);
//             },
//             style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
//             child: const Text('Delete'),
//           ),
//         ],
//       ),
//     );
//   }

//   Future<void> _deleteFiles(String fileId) async {
//     try {
//       final response = await ApiService.deleteCommonOrderImage(
//         orderId: widget.projectId,
//         imageId: fileId,
//       );

//       if (response.success) {
//         setState(() {
//           _uploadedFiles.removeWhere((file) => file['_id'] == fileId);
//         });
//         ToastHelper.showSuccess('File deleted successfully');
//         _fetchProjectDetails(); // Refresh to get updated data
//       } else {
//         ToastHelper.showError(response.message);
//       }
//     } catch (e) {
//       ToastHelper.showError('Failed to delete file');
//     }
//   }

//   Future<void> _viewFiles(String url) async {
//     if (url.isEmpty) {
//       ToastHelper.showError('File URL not available');
//       return;
//     }
//     try {
//       await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
//     } catch (e) {
//       try {
//         await launchUrl(Uri.parse(url), mode: LaunchMode.inAppWebView);
//       } catch (e) {
//         ToastHelper.showError('Failed to open file');
//       }
//     }
//   }

//   Color _getStatusColor(String status) {
//     switch (status.toLowerCase()) {
//       case 'delivered':
//         return const Color(0xFF059669);
//       case 'shipped':
//         return const Color(0xFF3B82F6);
//       case 'ordered':
//         return const Color(0xFF8B5CF6);
//       case 'cancelled':
//         return const Color(0xFFEF4444);
//       default:
//         return const Color(0xFFF59E0B);
//     }
//   }

//   Widget _detailRow(ResponsiveHelper r, String label, String? value) {
//     return Padding(
//       padding: EdgeInsets.symmetric(vertical: r.getSpacing(4)),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text('$label: ', style: const TextStyle(fontWeight: FontWeight.bold)),
//           Expanded(child: Text(value ?? 'N/A')),
//         ],
//       ),
//     );
//   }

//   Widget _buildDetailsCard(
//     ResponsiveHelper r, {
//     required String title,
//     required IconData icon,
//     required Map<String, dynamic> details,
//     required VoidCallback onEdit,
//     required List<Widget> children,
//   }) {
//     return Card(
//       child: Padding(
//         padding: EdgeInsets.all(r.getSpacing(16)),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               children: [
//                 Icon(icon, color: Theme.of(context).primaryColor),
//                 SizedBox(width: r.getSpacing(8)),
//                 Text(
//                   title,
//                   style: const TextStyle(
//                     fontWeight: FontWeight.bold,
//                     fontSize: 18,
//                   ),
//                 ),
//                 const Spacer(),
//                 TextButton.icon(
//                   onPressed: onEdit,
//                   icon: const Icon(Icons.edit, size: 16),
//                   label: const Text('Edit'),
//                 ),
//               ],
//             ),
//             const Divider(),
//             ...children,
//           ],
//         ),
//       ),
//     );
//   }

//   void _showEditDialog(
//     String title,
//     Map<String, dynamic> currentDetails,
//     Function(Map<String, dynamic>) onSave,
//   ) {
//     Map<String, TextEditingController> controllers = {
//       for (var item in currentDetails.entries)
//         item.key: TextEditingController(text: item.value?.toString() ?? ''),
//     };

//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: Text(title),
//         content: SingleChildScrollView(
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: currentDetails.keys.map((key) {
//               return TextField(
//                 controller: controllers[key],
//                 decoration: InputDecoration(labelText: key),
//               );
//             }).toList(),
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.of(context).pop(),
//             child: const Text('Cancel'),
//           ),
//           ElevatedButton(
//             onPressed: () {
//               final newDetails = {
//                 for (var item in controllers.entries) item.key: item.value.text,
//               };
//               onSave(newDetails);
//               Navigator.of(context).pop();
//             },
//             child: const Text('Save'),
//           ),
//         ],
//       ),
//     );
//   }

//   void _showCreateUnitDialog() {
//     final _unitNameController = TextEditingController();
//     final _quantityController = TextEditingController();
//     final _costController = TextEditingController();

//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Create New Unit'),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             TextField(
//               controller: _unitNameController,
//               decoration: const InputDecoration(
//                 labelText: 'Unit Name (required)',
//               ),
//             ),
//             TextField(
//               controller: _quantityController,
//               decoration: const InputDecoration(labelText: 'Quantity'),
//               keyboardType: TextInputType.number,
//             ),
//             TextField(
//               controller: _costController,
//               decoration: const InputDecoration(labelText: 'Single Unit Cost'),
//               keyboardType: TextInputType.number,
//             ),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.of(context).pop(),
//             child: const Text('Cancel'),
//           ),
//           ElevatedButton(
//             onPressed: () async {
//               if (_unitNameController.text.isNotEmpty) {
//                 await CommonOrderService.createCommonOrderUnit(
//                   widget.projectId,
//                   _unitNameController.text,
//                   quantity: int.tryParse(_quantityController.text),
//                   singleUnitCost: double.tryParse(_costController.text),
//                 );
//                 _fetchProjectDetails();
//                 Navigator.of(context).pop();
//               }
//             },
//             child: const Text('Create'),
//           ),
//         ],
//       ),
//     );
//   }

//   void _showEditUnitDialog(Map<String, dynamic> unit) {
//     final _unitNameController = TextEditingController(text: unit['unitName']);
//     final _quantityController = TextEditingController(
//       text: unit['quantity']?.toString(),
//     );
//     final _costController = TextEditingController(
//       text: unit['singleUnitCost']?.toString(),
//     );

//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Edit Unit'),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             TextField(
//               controller: _unitNameController,
//               decoration: const InputDecoration(
//                 labelText: 'Unit Name (required)',
//               ),
//             ),
//             TextField(
//               controller: _quantityController,
//               decoration: const InputDecoration(labelText: 'Quantity'),
//               keyboardType: TextInputType.number,
//             ),
//             TextField(
//               controller: _costController,
//               decoration: const InputDecoration(labelText: 'Single Unit Cost'),
//               keyboardType: TextInputType.number,
//             ),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.of(context).pop(),
//             child: const Text('Cancel'),
//           ),
//           ElevatedButton(
//             onPressed: () async {
//               if (_unitNameController.text.isNotEmpty) {
//                 await CommonOrderService.editCommonOrderUnit(
//                   widget.projectId,
//                   unit['_id'],
//                   _unitNameController.text,
//                   int.tryParse(_quantityController.text) ?? 1,
//                   double.tryParse(_costController.text) ?? 0,
//                 );
//                 _fetchProjectDetails();
//                 Navigator.of(context).pop();
//               }
//             },
//             child: const Text('Save'),
//           ),
//         ],
//       ),
//     );
//   }

//   void _confirmDeleteUnit(String unitId) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Confirm Deletion'),
//         content: const Text('Are you sure you want to delete this unit?'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.of(context).pop(),
//             child: const Text('Cancel'),
//           ),
//           ElevatedButton(
//             onPressed: () async {
//               await CommonOrderService.deleteCommonOrderUnit(
//                 widget.projectId,
//                 unitId,
//               );
//               _fetchProjectDetails();
//               Navigator.of(context).pop();
//             },
//             child: const Text('Delete'),
//             style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
//           ),
//         ],
//       ),
//     );
//   }

//   Future<void> _deleteAllSubItems() async {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Delete All Sub Items'),
//         content: const Text(
//           'Are you sure you want to delete all material sub-items? This action cannot be undone.',
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('Cancel'),
//           ),
//           ElevatedButton(
//             onPressed: () async {
//               Navigator.pop(context);
//               try {
//                 final response = await CommonOrderService.deleteAllSubItems(
//                   widget.projectId,
//                 );
//                 if (response['ok'] == true) {
//                   ToastHelper.showSuccess('All sub-items deleted successfully');
//                   _fetchProjectDetails();
//                 } else {
//                   ToastHelper.showError(
//                     response['message'] ?? 'Failed to delete sub-items',
//                   );
//                 }
//               } catch (e) {
//                 ToastHelper.showError('Failed to delete sub-items');
//               }
//             },
//             style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
//             child: const Text('Delete All'),
//           ),
//         ],
//       ),
//     );
//   }

//   Future<void> _submitOrder() async {
//     try {
//       final response = await CommonOrderService.submitOrder(widget.projectId);
//       if (response['ok'] == true) {
//         ToastHelper.showSuccess('Order submitted successfully');
//         _fetchProjectDetails();
//       } else {
//         ToastHelper.showError(response['message'] ?? 'Failed to submit order');
//       }
//     } catch (e) {
//       ToastHelper.showError('Failed to submit order');
//     }
//   }

//   void _confirmDeletePdf(String pdfId) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Confirm Deletion'),
//         content: const Text('Are you sure you want to delete this PDF?'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.of(context).pop(),
//             child: const Text('Cancel'),
//           ),
//           ElevatedButton(
//             onPressed: () async {
//               await CommonOrderService.deletePdf(widget.projectId, pdfId);
//               _fetchProjectDetails();
//               Navigator.of(context).pop();
//             },
//             child: const Text('Delete'),
//             style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
//           ),
//         ],
//       ),
//     );
//   }

//   Future<void> _updatePdfStatus(String pdfId, String status) async {
//     try {
//       await CommonOrderService.updatePdfStatus(widget.projectId, pdfId, status);
//       _fetchProjectDetails();
//     } catch (e) {
//       ToastHelper.showError('Failed to update PDF status.');
//     }
//   }

//   Future<void> _viewPdf(String url) async {
//     if (url.isEmpty) {
//       ToastHelper.showError('PDF URL not available');
//       return;
//     }
//     try {
//       await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
//     } catch (e) {
//       try {
//         await launchUrl(Uri.parse(url), mode: LaunchMode.inAppWebView);
//       } catch (e) {
//         ToastHelper.showError('Failed to open PDF');
//       }
//     }
//   }

//   Future<void> _downloadPdf(String url) async {
//     if (url.isEmpty) {
//       ToastHelper.showError('PDF URL not available');
//       return;
//     }
//     try {
//       await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
//     } catch (e) {
//       ToastHelper.showError('Failed to download PDF');
//     }
//   }

//   void _navigateToManageItems(Map<String, dynamic> unit) {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (context) => ManageItemsSheet(
//         unit: unit,
//         projectId: widget.projectId,
//         onUpdate: _fetchProjectDetails,
//       ),
//     );
//   }

//   Future<void> _generatePdfForOrder(Map<String, dynamic> pdf) async {
//     try {
//       final orderItemId = pdf['_id'] ?? '';
//       final response = await CommonOrderService.generateOrderItemPdf(
//         widget.organization.id,
//         widget.projectId,
//         orderItemId,
//       );
//       if (response['ok'] == true) {
//         ToastHelper.showSuccess('PDF generated successfully');
//         _fetchProjectDetails();
//       } else {
//         ToastHelper.showError(response['message'] ?? 'Failed to generate PDF');
//       }
//     } catch (e) {
//       ToastHelper.showError('Failed to generate PDF');
//     }
//   }

//   Future<void> _sendToProcurement() async {
//     // Check if already sent to procurement
//     final isSyncWithProcurement = _project?['isSyncWithProcurement'] ?? false;

//     if (isSyncWithProcurement) {
//       ToastHelper.showInfo('Order already sent to procurement');
//       return;
//     }

//     try {
//       // Use actual order item ID from project data
//       final orderItemId = _project?['_id'] ?? widget.projectId;
//       final response = await CommonOrderService.sendToProcurement(
//         widget.projectId,
//         orderItemId,
//         widget.organization.id,
//       );

//       if (response['ok'] == true) {
//         ToastHelper.showSuccess('Order sent to procurement successfully');
//         _fetchProjectDetails();
//       } else {
//         ToastHelper.showError(
//           response['message'] ?? 'Failed to send to procurement',
//         );
//       }
//     } catch (e) {
//       ToastHelper.showError('Failed to send to procurement');
//     }
//   }

//   void _navigateToExportOrderMaterial(Map<String, dynamic> pdf) {
//     print('DEBUG: Navigating to export order material page');
//     print('DEBUG: PDF data: $pdf');

//     // Use the actual order item ID from the project's ordered items
//     // The correct order item ID should be extracted from the project data
//     final orderItemId =
//         '69747a80d7622b0a8a2bdfde'; // Use the actual order item ID

//     print('DEBUG: Using order item ID: $orderItemId');
//     print('DEBUG: Project ID: ${widget.projectId}');
//     print('DEBUG: Organization ID: ${widget.organization.id}');

//     try {
//       Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (context) => ExportOrderMaterialPage(
//             projectId: widget.projectId,
//             orderItemId: orderItemId,
//             organizationId: widget.organization.id,
//           ),
//         ),
//       );
//     } catch (e) {
//       print('DEBUG: Navigation error: $e');
//       ToastHelper.showError('Failed to open export order details');
//     }
//   }
// }

// class ManageItemsSheet extends StatefulWidget {
//   final Map<String, dynamic> unit;
//   final String projectId;
//   final VoidCallback onUpdate;

//   const ManageItemsSheet({
//     Key? key,
//     required this.unit,
//     required this.projectId,
//     required this.onUpdate,
//   }) : super(key: key);

//   @override
//   _ManageItemsSheetState createState() => _ManageItemsSheetState();
// }

// class _ManageItemsSheetState extends State<ManageItemsSheet> {
//   late Map<String, dynamic> currentUnit;

//   @override
//   void initState() {
//     super.initState();
//     currentUnit = Map<String, dynamic>.from(widget.unit);
//   }

//   Future<void> _refreshUnit() async {
//     try {
//       final response = await CommonOrderService.getSingleProject(
//         widget.projectId,
//       );
//       if (response['ok']) {
//         final units = List<Map<String, dynamic>>.from(
//           response['data']['selectedUnits'] ?? [],
//         );
//         final updatedUnit = units.firstWhere(
//           (unit) => unit['_id'] == widget.unit['_id'],
//           orElse: () => currentUnit,
//         );
//         setState(() {
//           currentUnit = updatedUnit;
//         });
//         widget.onUpdate();
//       }
//     } catch (e) {
//       // Handle error silently
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final r = ResponsiveHelper(context);
//     final subItems = List<Map<String, dynamic>>.from(
//       currentUnit['subItems'] ?? [],
//     );

//     return Container(
//       height: MediaQuery.of(context).size.height * 0.8,
//       decoration: const BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       child: Column(
//         children: [
//           Container(
//             padding: EdgeInsets.all(r.getSpacing(20)),
//             decoration: const BoxDecoration(
//               border: Border(bottom: BorderSide(color: Color(0xFFE5E7EB))),
//             ),
//             child: Row(
//               children: [
//                 Expanded(
//                   child: Text(
//                     'Manage Items - ${currentUnit['unitName']}',
//                     style: TextStyle(
//                       fontSize: r.getFontSize(18),
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                 ),
//                 IconButton(
//                   onPressed: () => Navigator.pop(context),
//                   icon: const Icon(Icons.close),
//                 ),
//               ],
//             ),
//           ),
//           Padding(
//             padding: EdgeInsets.all(r.getSpacing(16)),
//             child: Row(
//               children: [
//                 Expanded(
//                   child: ElevatedButton.icon(
//                     onPressed: () => _showAddSubItemDialog(currentUnit['_id']),
//                     icon: const Icon(Icons.add, size: 18),
//                     label: const Text('Add Sub Item'),
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: const Color(0xFF3B82F6),
//                       foregroundColor: Colors.white,
//                     ),
//                   ),
//                 ),
//                 if (subItems.isNotEmpty) ...[
//                   SizedBox(width: r.getSpacing(8)),
//                   ElevatedButton.icon(
//                     onPressed: () =>
//                         _confirmDeleteAllSubItems(currentUnit['_id']),
//                     icon: const Icon(Icons.delete_sweep, size: 18),
//                     label: const Text('Clear All'),
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.red,
//                       foregroundColor: Colors.white,
//                     ),
//                   ),
//                 ],
//               ],
//             ),
//           ),
//           Expanded(
//             child: subItems.isEmpty
//                 ? Center(
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Icon(
//                           Icons.inventory_2_outlined,
//                           size: 64,
//                           color: Colors.grey[400],
//                         ),
//                         SizedBox(height: r.getSpacing(16)),
//                         Text(
//                           'No sub items added yet',
//                           style: TextStyle(
//                             fontSize: r.getFontSize(16),
//                             color: Colors.grey[600],
//                           ),
//                         ),
//                       ],
//                     ),
//                   )
//                 : ListView.builder(
//                     padding: EdgeInsets.symmetric(horizontal: r.getSpacing(16)),
//                     itemCount: subItems.length,
//                     itemBuilder: (context, index) {
//                       final subItem = subItems[index];
//                       return _buildSubItemCard(r, subItem, currentUnit['_id']);
//                     },
//                   ),
//           ),
//         ],
//       ),
//     );
//   }

//   void _showAddSubItemDialog(String unitId) {
//     final materialNameController = TextEditingController();
//     final quantityController = TextEditingController(text: '1');
//     String selectedUnit = 'nos';
//     final units = [
//       'nos',
//       'kg',
//       'ltr',
//       'mtr',
//       'sqft',
//       'cft',
//       'pcs',
//       'box',
//       'bag',
//     ];

//     showDialog(
//       context: context,
//       builder: (context) => StatefulBuilder(
//         builder: (context, setState) => AlertDialog(
//           title: const Text('Add Sub Item'),
//           content: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               TextField(
//                 controller: materialNameController,
//                 decoration: const InputDecoration(labelText: 'Material Name'),
//               ),
//               const SizedBox(height: 16),
//               TextField(
//                 controller: quantityController,
//                 decoration: const InputDecoration(labelText: 'Quantity'),
//                 keyboardType: TextInputType.number,
//               ),
//               const SizedBox(height: 16),
//               DropdownButtonFormField<String>(
//                 value: selectedUnit,
//                 decoration: const InputDecoration(labelText: 'Unit'),
//                 items: units
//                     .map(
//                       (unit) =>
//                           DropdownMenuItem(value: unit, child: Text(unit)),
//                     )
//                     .toList(),
//                 onChanged: (value) {
//                   setState(() {
//                     selectedUnit = value!;
//                   });
//                 },
//               ),
//             ],
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(context),
//               child: const Text('Cancel'),
//             ),
//             ElevatedButton(
//               onPressed: () async {
//                 if (materialNameController.text.isNotEmpty) {
//                   try {
//                     final response = await ApiService.addCommonOrderSubItem(
//                       orderId: widget.projectId,
//                       subItemName: materialNameController.text,
//                       quantity: int.tryParse(quantityController.text) ?? 1,
//                       unit: selectedUnit,
//                     );
//                     if (response.success) {
//                       ToastHelper.showSuccess('Sub item added successfully');
//                       Navigator.pop(context);
//                       _refreshUnit();
//                     } else {
//                       ToastHelper.showError(response.message);
//                     }
//                   } catch (e) {
//                     ToastHelper.showError('Failed to add sub item');
//                   }
//                 }
//               },
//               child: const Text('Add'),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildSubItemCard(
//     ResponsiveHelper r,
//     Map<String, dynamic> subItem,
//     String unitId,
//   ) {
//     return Container(
//       margin: EdgeInsets.only(bottom: r.getSpacing(12)),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(color: const Color(0xFFE5E7EB)),
//       ),
//       padding: EdgeInsets.all(r.getSpacing(16)),
//       child: Row(
//         children: [
//           Container(
//             width: 50,
//             height: 50,
//             decoration: BoxDecoration(
//               color: Colors.grey[200],
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: const Icon(Icons.inventory_2, color: Colors.grey),
//           ),
//           SizedBox(width: r.getSpacing(12)),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   subItem['subItemName'] ?? 'Sub Item',
//                   style: TextStyle(
//                     fontWeight: FontWeight.w600,
//                     fontSize: r.getFontSize(16),
//                   ),
//                 ),
//                 SizedBox(height: r.getSpacing(4)),
//                 Text(
//                   'Ref: ${subItem['refId'] ?? 'N/A'}',
//                   style: TextStyle(
//                     fontSize: r.getFontSize(12),
//                     color: Colors.grey[500],
//                   ),
//                 ),
//                 SizedBox(height: r.getSpacing(2)),
//                 Text(
//                   'Qty: ${subItem['quantity'] ?? 1} ${subItem['unit'] ?? 'nos'}',
//                   style: TextStyle(
//                     fontSize: r.getFontSize(14),
//                     color: Colors.grey[600],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           PopupMenuButton(
//             itemBuilder: (context) => [
//               PopupMenuItem(
//                 value: 'edit',
//                 child: Row(
//                   children: [
//                     const Icon(Icons.edit, size: 16),
//                     const SizedBox(width: 8),
//                     const Text('Edit'),
//                   ],
//                 ),
//               ),
//               PopupMenuItem(
//                 value: 'delete',
//                 child: Row(
//                   children: [
//                     const Icon(Icons.delete, size: 16, color: Colors.red),
//                     const SizedBox(width: 8),
//                     const Text('Delete', style: TextStyle(color: Colors.red)),
//                   ],
//                 ),
//               ),
//             ],
//             onSelected: (value) {
//               if (value == 'edit') {
//                 _showEditSubItemDialog(unitId, subItem);
//               } else if (value == 'delete') {
//                 _confirmDeleteSubItem(unitId, subItem['_id']);
//               }
//             },
//           ),
//         ],
//       ),
//     );
//   }

//   // void _showAddSubItemDialog(String unitId) {
//   //   final materialNameController = TextEditingController();
//   //   final quantityController = TextEditingController(text: '1');
//   //   String selectedUnit = 'nos';
//   //   final units = ['nos', 'kg', 'ltr', 'mtr', 'sqft', 'cft', 'pcs', 'box', 'bag'];
//   //
//   //   showDialog(
//   //     context: context,
//   //     builder: (context) => StatefulBuilder(
//   //       builder: (context, setState) => AlertDialog(
//   //         title: const Text('Add Sub Item'),
//   //         content: Column(
//   //           mainAxisSize: MainAxisSize.min,
//   //           children: [
//   //             TextField(
//   //               controller: materialNameController,
//   //               decoration: const InputDecoration(labelText: 'Material Name'),
//   //             ),
//   //             const SizedBox(height: 16),
//   //             TextField(
//   //               controller: quantityController,
//   //               decoration: const InputDecoration(labelText: 'Quantity'),
//   //               keyboardType: TextInputType.number,
//   //             ),
//   //             const SizedBox(height: 16),
//   //             DropdownButtonFormField<String>(
//   //               value: selectedUnit,
//   //               decoration: const InputDecoration(labelText: 'Unit'),
//   //               items: units.map((unit) => DropdownMenuItem(
//   //                 value: unit,
//   //                 child: Text(unit),
//   //               )).toList(),
//   //               onChanged: (value) {
//   //                 setState(() {
//   //                   selectedUnit = value!;
//   //                 });
//   //               },
//   //             ),
//   //           ],
//   //         ),
//   //         actions: [
//   //           TextButton(
//   //             onPressed: () => Navigator.pop(context),
//   //             child: const Text('Cancel'),
//   //           ),
//   //           ElevatedButton(
//   //             onPressed: () async {
//   //               if (materialNameController.text.isNotEmpty) {
//   //                 try {
//   //                   final response = await CommonOrderService.addSubItem(
//   //                     widget.projectId,
//   //                     unitId,
//   //                     materialNameController.text,
//   //                     int.tryParse(quantityController.text) ?? 1,
//   //                     selectedUnit,
//   //                   );
//   //                   if (response['ok'] == true) {
//   //                     ToastHelper.showSuccess('Sub item added successfully');
//   //                     Navigator.pop(context);
//   //                     _refreshUnit();
//   //                   } else {
//   //                     ToastHelper.showError(response['message'] ?? 'Failed to add sub item');
//   //                   }
//   //                 } catch (e) {
//   //                   ToastHelper.showError('Failed to add sub item');
//   //                 }
//   //               }
//   //             },
//   //             child: const Text('Add'),
//   //           ),
//   //         ],
//   //       ),
//   //     ),
//   //   );
//   // }

//   void _showEditSubItemDialog(String unitId, Map<String, dynamic> subItem) {
//     final materialNameController = TextEditingController(
//       text: subItem['subItemName'],
//     );
//     final quantityController = TextEditingController(
//       text: subItem['quantity']?.toString() ?? '1',
//     );
//     String selectedUnit = subItem['unit'] ?? 'nos';
//     final units = [
//       'nos',
//       'kg',
//       'ltr',
//       'mtr',
//       'sqft',
//       'cft',
//       'pcs',
//       'box',
//       'bag',
//     ];

//     showDialog(
//       context: context,
//       builder: (context) => StatefulBuilder(
//         builder: (context, setState) => AlertDialog(
//           title: const Text('Edit Sub Item'),
//           content: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               TextField(
//                 controller: materialNameController,
//                 decoration: const InputDecoration(labelText: 'Material Name'),
//               ),
//               const SizedBox(height: 16),
//               TextField(
//                 controller: quantityController,
//                 decoration: const InputDecoration(labelText: 'Quantity'),
//                 keyboardType: TextInputType.number,
//               ),
//               const SizedBox(height: 16),
//               DropdownButtonFormField<String>(
//                 value: selectedUnit,
//                 decoration: const InputDecoration(labelText: 'Unit'),
//                 items: units
//                     .map(
//                       (unit) =>
//                           DropdownMenuItem(value: unit, child: Text(unit)),
//                     )
//                     .toList(),
//                 onChanged: (value) {
//                   setState(() {
//                     selectedUnit = value!;
//                   });
//                 },
//               ),
//             ],
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(context),
//               child: const Text('Cancel'),
//             ),
//             ElevatedButton(
//               onPressed: () async {
//                 if (materialNameController.text.isNotEmpty) {
//                   try {
//                     final response = await ApiService.updateCommonOrderSubItem(
//                       orderId: widget.projectId,
//                       subItemId: subItem['_id'],
//                       subItemName: materialNameController.text,
//                       quantity: int.tryParse(quantityController.text) ?? 1,
//                       unit: selectedUnit,
//                     );
//                     if (response.success) {
//                       ToastHelper.showSuccess('Sub item updated successfully');
//                       Navigator.pop(context);
//                       _refreshUnit();
//                     } else {
//                       ToastHelper.showError(response.message);
//                     }
//                   } catch (e) {
//                     ToastHelper.showError('Failed to update sub item');
//                   }
//                 }
//               },
//               child: const Text('Save'),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   void _confirmDeleteSubItem(String unitId, String subItemId) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Delete Sub Item'),
//         content: const Text('Are you sure you want to delete this sub item?'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('Cancel'),
//           ),
//           ElevatedButton(
//             onPressed: () async {
//               try {
//                 final response = await ApiService.deleteCommonOrderSubItem(
//                   orderId: widget.projectId,
//                   subItemId: subItemId,
//                 );
//                 if (response.success) {
//                   ToastHelper.showSuccess('Sub item deleted successfully');
//                   Navigator.pop(context);
//                   _refreshUnit();
//                 } else {
//                   ToastHelper.showError(response.message);
//                 }
//               } catch (e) {
//                 ToastHelper.showError('Failed to delete sub item');
//               }
//             },
//             style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
//             child: const Text('Delete'),
//           ),
//         ],
//       ),
//     );
//   }

//   void _confirmDeleteAllSubItems(String unitId) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Delete All Sub Items'),
//         content: const Text(
//           'Are you sure you want to delete all sub items? This action cannot be undone.',
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('Cancel'),
//           ),
//           ElevatedButton(
//             onPressed: () async {
//               try {
//                 final response = await ApiService.deleteAllCommonOrderSubItems(
//                   orderId: widget.projectId,
//                 );
//                 if (response.success) {
//                   ToastHelper.showSuccess('All sub items deleted successfully');
//                   Navigator.pop(context);
//                   _refreshUnit();
//                 } else {
//                   ToastHelper.showError(response.message);
//                 }
//               } catch (e) {
//                 ToastHelper.showError('Failed to delete all sub items');
//               }
//             },
//             style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
//             child: const Text('Delete All'),
//           ),
//         ],
//       ),
//     );
//   }
// }
// import 'package:flutter/material.dart';
// import 'package:vertical_living/models/organization.dart';
// import 'package:vertical_living/models/user_role.dart';
// import 'package:vertical_living/services/orders/common_order_apis.dart';
// import 'package:vertical_living/services/core/api_service_auth.dart';
// import 'package:vertical_living/theme/app_colors.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'package:vertical_living/views/orders/export_order_material_page.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'package:file_picker/file_picker.dart';
// import 'package:image_picker/image_picker.dart';
// import 'dart:io';

// class CommonOrderDetailsPage extends StatefulWidget {
//   final Organization organization;
//   final UserRole userRole;
//   final String projectId;

//   const CommonOrderDetailsPage({
//     Key? key,
//     required this.organization,
//     required this.userRole,
//     required this.projectId,
//   }) : super(key: key);

//   @override
//   _CommonOrderDetailsPageState createState() => _CommonOrderDetailsPageState();
// }

// class _CommonOrderDetailsPageState extends State<CommonOrderDetailsPage> {
//   bool _isLoading = true;
//   Map<String, dynamic>? _project;
//   List<Map<String, dynamic>> _uploadedFiles = [];
//   bool _isUploading = false;

//   @override
//   void initState() {
//     super.initState();
//     _fetchProjectDetails();
//   }

//   Future<void> _fetchProjectDetails() async {
//     setState(() => _isLoading = true);
//     try {
//       final response = await CommonOrderService.getSingleProject(
//         widget.projectId,
//       );
//       if (response['ok']) {
//         setState(() {
//           _project = response['data'];
//           _uploadedFiles = List<Map<String, dynamic>>.from(
//             _project?['uploadedFiles'] ??
//                 _project?['images'] ??
//                 _project?['files'] ??
//                 _project?['uploads'] ??
//                 [],
//           );
//         });
//       } else {
//         ToastHelper.showError(
//           response['message'] ?? 'Failed to load project details.',
//         );
//       }
//     } catch (e) {
//       ToastHelper.showError(
//         'An error occurred while fetching project details.',
//       );
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }

//   // ─── Upload helpers ───────────────────────────────────────────────────────

//   void _showUploadOptions() {
//     showModalBottomSheet(
//       context: context,
//       backgroundColor: Colors.transparent,
//       builder: (ctx) => Container(
//         decoration: const BoxDecoration(
//           color: AppColors.bgCard,
//           borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//         ),
//         padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             // drag handle
//             Container(
//               width: 40,
//               height: 4,
//               margin: const EdgeInsets.only(bottom: 20),
//               decoration: BoxDecoration(
//                 color: AppColors.borderColor,
//                 borderRadius: BorderRadius.circular(4),
//               ),
//             ),
//             const Text(
//               'Upload File',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: 15,
//                 fontWeight: FontWeight.w600,
//                 color: AppColors.textPrimary,
//               ),
//             ),
//             const SizedBox(height: 16),
//             _uploadTile(
//               icon: Icons.camera_alt_outlined,
//               label: 'Take Photo',
//               onTap: () {
//                 Navigator.pop(ctx);
//                 _pickImageFromCamera();
//               },
//             ),
//             _uploadTile(
//               icon: Icons.photo_library_outlined,
//               label: 'Choose from Gallery',
//               onTap: () {
//                 Navigator.pop(ctx);
//                 _pickImageFromGallery();
//               },
//             ),
//             _uploadTile(
//               icon: Icons.picture_as_pdf_outlined,
//               label: 'Choose PDF',
//               color: Colors.red,
//               onTap: () {
//                 Navigator.pop(ctx);
//                 _pickPdfFile();
//               },
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _uploadTile({
//     required IconData icon,
//     required String label,
//     required VoidCallback onTap,
//     Color? color,
//   }) {
//     final c = color ?? AppColors.accentBlue;
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         margin: const EdgeInsets.only(bottom: 10),
//         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
//         decoration: BoxDecoration(
//           color: AppColors.bgItem,
//           borderRadius: BorderRadius.circular(12),
//           border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
//         ),
//         child: Row(
//           children: [
//             Container(
//               width: 36,
//               height: 36,
//               decoration: BoxDecoration(
//                 color: c.withOpacity(0.1),
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               child: Icon(icon, color: c, size: 18),
//             ),
//             const SizedBox(width: 14),
//             Text(
//               label,
//               style: const TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: 13,
//                 fontWeight: FontWeight.w500,
//                 color: AppColors.textPrimary,
//               ),
//             ),
//             const Spacer(),
//             const Icon(
//               Icons.chevron_right,
//               size: 18,
//               color: AppColors.textMuted,
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Future<void> _pickImageFromCamera() async {
//     try {
//       final picker = ImagePicker();
//       final image = await picker.pickImage(source: ImageSource.camera);
//       if (image != null) await _uploadFiles([image.path]);
//     } catch (_) {
//       ToastHelper.showError('Failed to capture image');
//     }
//   }

//   Future<void> _pickImageFromGallery() async {
//     try {
//       final picker = ImagePicker();
//       final images = await picker.pickMultiImage();
//       if (images.isNotEmpty) {
//         await _uploadFiles(images.map((i) => i.path).toList());
//       }
//     } catch (_) {
//       ToastHelper.showError('Failed to pick images');
//     }
//   }

//   Future<void> _pickPdfFile() async {
//     try {
//       final result = await FilePicker.platform.pickFiles(
//         type: FileType.custom,
//         allowedExtensions: ['pdf'],
//         allowMultiple: true,
//       );
//       if (result != null) {
//         final paths = result.paths.whereType<String>().toList();
//         if (paths.isNotEmpty) await _uploadFiles(paths);
//       }
//     } catch (_) {
//       ToastHelper.showError('Failed to pick PDF files');
//     }
//   }

//   Future<void> _uploadFiles(List<String> filePaths) async {
//     setState(() => _isUploading = true);
//     try {
//       final response = await ApiService.uploadCommonOrderFiles(
//         orderId: widget.projectId,
//         filePaths: filePaths,
//       );
//       if (response.success && response.data != null) {
//         ToastHelper.showSuccess('Files uploaded successfully');
//         _fetchProjectDetails();
//       } else {
//         ToastHelper.showError(response.message);
//       }
//     } catch (e) {
//       ToastHelper.showError('Failed to upload files: ${e.toString()}');
//     } finally {
//       setState(() => _isUploading = false);
//     }
//   }

//   Future<void> _deleteFile(String fileId) async {
//     try {
//       final response = await ApiService.deleteCommonOrderImage(
//         orderId: widget.projectId,
//         imageId: fileId,
//       );
//       if (response.success) {
//         ToastHelper.showSuccess('File deleted successfully');
//         _fetchProjectDetails();
//       } else {
//         ToastHelper.showError(response.message);
//       }
//     } catch (_) {
//       ToastHelper.showError('Failed to delete file');
//     }
//   }

//   Future<void> _viewFile(String url) async {
//     if (url.isEmpty) {
//       ToastHelper.showError('File URL not available');
//       return;
//     }
//     try {
//       await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
//     } catch (_) {
//       try {
//         await launchUrl(Uri.parse(url), mode: LaunchMode.inAppWebView);
//       } catch (_) {
//         ToastHelper.showError('Failed to open file');
//       }
//     }
//   }

//   // ─── Detail-section helpers ───────────────────────────────────────────────

//   void _showEditDialog(
//     String title,
//     Map<String, dynamic> currentDetails,
//     Future<void> Function(Map<String, dynamic>) onSave,
//   ) {
//     final controllers = {
//       for (final e in currentDetails.entries)
//         e.key: TextEditingController(text: e.value?.toString() ?? ''),
//     };

//     showDialog(
//       context: context,
//       builder: (ctx) => Dialog(
//         backgroundColor: Colors.transparent,
//         insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
//         child: Container(
//           decoration: BoxDecoration(
//             color: AppColors.bgCard,
//             borderRadius: BorderRadius.circular(20),
//           ),
//           padding: const EdgeInsets.all(20),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // header
//               Row(
//                 children: [
//                   Container(
//                     width: 32,
//                     height: 32,
//                     decoration: BoxDecoration(
//                       gradient: AppColors.gradient,
//                       borderRadius: BorderRadius.circular(9),
//                     ),
//                     child: const Icon(
//                       Icons.edit_outlined,
//                       color: Colors.white,
//                       size: 15,
//                     ),
//                   ),
//                   const SizedBox(width: 10),
//                   Expanded(
//                     child: Text(
//                       title,
//                       style: const TextStyle(
//                         fontFamily: 'Poppins',
//                         fontSize: 15,
//                         fontWeight: FontWeight.w600,
//                         color: AppColors.textPrimary,
//                       ),
//                     ),
//                   ),
//                   GestureDetector(
//                     onTap: () => Navigator.of(ctx).pop(),
//                     child: Container(
//                       width: 28,
//                       height: 28,
//                       decoration: BoxDecoration(
//                         color: AppColors.bgItem,
//                         shape: BoxShape.circle,
//                       ),
//                       child: const Icon(
//                         Icons.close,
//                         size: 14,
//                         color: AppColors.textSecond,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 16),
//               const Divider(height: 1, color: Color(0xFFEEEEEE)),
//               const SizedBox(height: 16),
//               ...controllers.entries.map(
//                 (e) => Padding(
//                   padding: const EdgeInsets.only(bottom: 12),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         e.key.toUpperCase(),
//                         style: const TextStyle(
//                           fontFamily: 'Poppins',
//                           fontSize: 10,
//                           fontWeight: FontWeight.w600,
//                           color: AppColors.textMuted,
//                           letterSpacing: 0.5,
//                         ),
//                       ),
//                       const SizedBox(height: 5),
//                       Container(
//                         decoration: BoxDecoration(
//                           color: AppColors.bgItem,
//                           borderRadius: BorderRadius.circular(10),
//                           border: Border.all(
//                             color: AppColors.borderColor.withOpacity(0.2),
//                           ),
//                         ),
//                         child: TextField(
//                           controller: e.value,
//                           style: const TextStyle(
//                             fontFamily: 'Poppins',
//                             fontSize: 13,
//                             color: AppColors.textPrimary,
//                           ),
//                           decoration: const InputDecoration(
//                             border: InputBorder.none,
//                             contentPadding: EdgeInsets.symmetric(
//                               horizontal: 12,
//                               vertical: 10,
//                             ),
//                             isDense: true,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 8),
//               Row(
//                 children: [
//                   Expanded(
//                     child: OutlinedButton(
//                       onPressed: () => Navigator.of(ctx).pop(),
//                       style: OutlinedButton.styleFrom(
//                         padding: const EdgeInsets.symmetric(vertical: 12),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         side: BorderSide(
//                           color: AppColors.borderColor.withOpacity(0.3),
//                         ),
//                       ),
//                       child: const Text(
//                         'Cancel',
//                         style: TextStyle(
//                           fontFamily: 'Poppins',
//                           color: AppColors.textSecond,
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(width: 12),
//                   Expanded(
//                     child: GestureDetector(
//                       onTap: () {
//                         final newDetails = {
//                           for (final e in controllers.entries)
//                             e.key: e.value.text,
//                         };
//                         onSave(newDetails);
//                         Navigator.of(ctx).pop();
//                       },
//                       child: Container(
//                         padding: const EdgeInsets.symmetric(vertical: 12),
//                         decoration: BoxDecoration(
//                           gradient: AppColors.gradient,
//                           borderRadius: BorderRadius.circular(12),
//                           boxShadow: [
//                             BoxShadow(
//                               color: AppColors.accentBlue.withOpacity(0.3),
//                               blurRadius: 8,
//                               offset: const Offset(0, 3),
//                             ),
//                           ],
//                         ),
//                         child: const Center(
//                           child: Text(
//                             'Save',
//                             style: TextStyle(
//                               fontFamily: 'Poppins',
//                               fontWeight: FontWeight.w600,
//                               color: Colors.white,
//                             ),
//                           ),
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   // ─── PDF actions ──────────────────────────────────────────────────────────

//   Future<void> _deleteAllSubItems() async {
//     _showConfirmDialog(
//       title: 'Delete All Sub Items',
//       message:
//           'Are you sure you want to delete all material sub-items? This action cannot be undone.',
//       onConfirm: () async {
//         try {
//           final response = await CommonOrderService.deleteAllSubItems(
//             widget.projectId,
//           );
//           if (response['ok'] == true) {
//             ToastHelper.showSuccess('All sub-items deleted successfully');
//             _fetchProjectDetails();
//           } else {
//             ToastHelper.showError(
//               response['message'] ?? 'Failed to delete sub-items',
//             );
//           }
//         } catch (_) {
//           ToastHelper.showError('Failed to delete sub-items');
//         }
//       },
//     );
//   }

//   Future<void> _generatePdfForOrder(Map<String, dynamic> pdf) async {
//     try {
//       final response = await CommonOrderService.generateOrderItemPdf(
//         widget.organization.id,
//         widget.projectId,
//         pdf['_id'] ?? '',
//       );
//       if (response['ok'] == true) {
//         ToastHelper.showSuccess('PDF generated successfully');
//         _fetchProjectDetails();
//       } else {
//         ToastHelper.showError(response['message'] ?? 'Failed to generate PDF');
//       }
//     } catch (_) {
//       ToastHelper.showError('Failed to generate PDF');
//     }
//   }

//   Future<void> _updatePdfStatus(String pdfId, String status) async {
//     try {
//       await CommonOrderService.updatePdfStatus(widget.projectId, pdfId, status);
//       _fetchProjectDetails();
//     } catch (_) {
//       ToastHelper.showError('Failed to update PDF status.');
//     }
//   }

//   void _confirmDeletePdf(String pdfId) {
//     _showConfirmDialog(
//       title: 'Delete PDF',
//       message: 'Are you sure you want to delete this PDF?',
//       onConfirm: () async {
//         await CommonOrderService.deletePdf(widget.projectId, pdfId);
//         _fetchProjectDetails();
//       },
//     );
//   }

//   Future<void> _downloadPdf(String url) async {
//     if (url.isEmpty) {
//       ToastHelper.showError('PDF URL not available');
//       return;
//     }
//     try {
//       await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
//     } catch (_) {
//       ToastHelper.showError('Failed to download PDF');
//     }
//   }

//   void _navigateToExportOrderMaterial(Map<String, dynamic> pdf) {
//     print(pdf);
//     print(pdf['_id']);
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (_) => ExportOrderMaterialPage(
//           projectId: widget.projectId,
//           orderItemId: pdf['_id'] ?? '',
//           organizationId: widget.organization.id,
//         ),
//       ),
//     );
//   }

//   void _showConfirmDialog({
//     required String title,
//     required String message,
//     required VoidCallback onConfirm,
//   }) {
//     showDialog(
//       context: context,
//       builder: (ctx) => Dialog(
//         backgroundColor: Colors.transparent,
//         insetPadding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
//         child: Container(
//           decoration: BoxDecoration(
//             color: AppColors.bgCard,
//             borderRadius: BorderRadius.circular(20),
//           ),
//           padding: const EdgeInsets.all(24),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Container(
//                 width: 50,
//                 height: 50,
//                 decoration: BoxDecoration(
//                   color: Colors.red.withOpacity(0.1),
//                   shape: BoxShape.circle,
//                 ),
//                 child: const Icon(
//                   Icons.delete_outline,
//                   color: Colors.red,
//                   size: 26,
//                 ),
//               ),
//               const SizedBox(height: 14),
//               Text(
//                 title,
//                 style: const TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: 16,
//                   fontWeight: FontWeight.w600,
//                   color: AppColors.textPrimary,
//                 ),
//               ),
//               const SizedBox(height: 8),
//               Text(
//                 message,
//                 textAlign: TextAlign.center,
//                 style: const TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: 13,
//                   color: AppColors.textSecond,
//                 ),
//               ),
//               const SizedBox(height: 24),
//               Row(
//                 children: [
//                   Expanded(
//                     child: OutlinedButton(
//                       onPressed: () => Navigator.of(ctx).pop(),
//                       style: OutlinedButton.styleFrom(
//                         padding: const EdgeInsets.symmetric(vertical: 13),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         side: BorderSide(
//                           color: AppColors.borderColor.withOpacity(0.3),
//                         ),
//                       ),
//                       child: const Text(
//                         'Cancel',
//                         style: TextStyle(
//                           fontFamily: 'Poppins',
//                           color: AppColors.textSecond,
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(width: 12),
//                   Expanded(
//                     child: ElevatedButton(
//                       onPressed: () {
//                         Navigator.of(ctx).pop();
//                         onConfirm();
//                       },
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Colors.red,
//                         padding: const EdgeInsets.symmetric(vertical: 13),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         elevation: 0,
//                       ),
//                       child: const Text(
//                         'Delete',
//                         style: TextStyle(
//                           fontFamily: 'Poppins',
//                           color: Colors.white,
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   // ─── Build ────────────────────────────────────────────────────────────────

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.bgItem,
//       appBar: _buildAppBar(),
//       body: _isLoading
//           ? const Center(
//               child: CircularProgressIndicator(color: AppColors.accentBlue),
//             )
//           : _project == null
//           ? const Center(
//               child: Text(
//                 'Project details not available.',
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   color: AppColors.textSecond,
//                 ),
//               ),
//             )
//           : SafeArea(
//               child: RefreshIndicator(
//                 color: AppColors.accentBlue,
//                 onRefresh: _fetchProjectDetails,
//                 child: SingleChildScrollView(
//                   padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.stretch,
//                     children: [
//                       _buildShopDetailsCard(),
//                       const SizedBox(height: 12),
//                       _buildDeliveryLocationCard(),
//                       const SizedBox(height: 12),
//                       _buildUploadSection(),
//                       const SizedBox(height: 12),
//                       _buildExportMaterialSection(),
//                       const SizedBox(height: 12),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//     );
//   }

//   AppBar _buildAppBar() {
//     return AppBar(
//       backgroundColor: AppColors.bgItem,
//       elevation: 0,
//       titleSpacing: 0,
//       title: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           const Text(
//             'Common Order Material',
//             style: TextStyle(
//               fontFamily: 'Poppins',
//               fontSize: 17,
//               fontWeight: FontWeight.w600,
//               color: AppColors.textPrimary,
//             ),
//             maxLines: 1,
//             overflow: TextOverflow.ellipsis,
//           ),
//           Row(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Container(
//                 width: 6,
//                 height: 6,
//                 decoration: const BoxDecoration(
//                   gradient: AppColors.gradient,
//                   shape: BoxShape.circle,
//                 ),
//               ),
//               const SizedBox(width: 5),
//               ShaderMask(
//                 shaderCallback: (b) => AppColors.gradient.createShader(b),
//                 child: const Text(
//                   'Project details & uploads',
//                   style: TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: 10,
//                     color: Colors.white,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   // ─── Section cards ────────────────────────────────────────────────────────

//   Widget _buildShopDetailsCard() {
//     final details = _project!['shopDetails'] as Map<String, dynamic>? ?? {};
//     return _infoCard(
//       icon: Icons.store_outlined,
//       title: 'Shop Details',
//       onEdit: () => _showEditDialog(
//         'Shop Details',
//         {
//           'Shop Name': details['shopName'],
//           'Contact Person': details['contactPerson'],
//           'Phone': details['phoneNumber'],
//           'Address': details['address'],
//         },
//         (newDetails) async {
//           await CommonOrderService.updateShopDetails(widget.projectId, {
//             'shopName': newDetails['Shop Name']!,
//             'contactPerson': newDetails['Contact Person']!,
//             'phoneNumber': newDetails['Phone']!,
//             'address': newDetails['Address']!,
//           });
//           _fetchProjectDetails();
//         },
//       ),
//       children: [
//         _detailRow(Icons.store_outlined, 'Shop Name', details['shopName']),
//         _detailRow(Icons.person_outline, 'Contact', details['contactPerson']),
//         _detailRow(Icons.phone_outlined, 'Phone', details['phoneNumber']),
//         _detailRow(Icons.location_on_outlined, 'Address', details['address']),
//       ],
//     );
//   }

//   Widget _buildDeliveryLocationCard() {
//     final details =
//         _project!['deliveryLocationDetails'] as Map<String, dynamic>? ?? {};
//     return _infoCard(
//       icon: Icons.local_shipping_outlined,
//       title: 'Delivery Location',
//       onEdit: () => _showEditDialog(
//         'Delivery Location',
//         {
//           'Site Name': details['siteName'],
//           'Supervisor': details['siteSupervisor'],
//           'Phone': details['phoneNumber'],
//           'Address': details['address'],
//         },
//         (newDetails) async {
//           await CommonOrderService.updateDeliveryLocation(widget.projectId, {
//             'siteName': newDetails['Site Name']!,
//             'siteSupervisor': newDetails['Supervisor']!,
//             'phoneNumber': newDetails['Phone']!,
//             'address': newDetails['Address']!,
//           });
//           _fetchProjectDetails();
//         },
//       ),
//       children: [
//         _detailRow(
//           Icons.location_city_outlined,
//           'Site Name',
//           details['siteName'],
//         ),
//         _detailRow(
//           Icons.engineering_outlined,
//           'Supervisor',
//           details['siteSupervisor'],
//         ),
//         _detailRow(Icons.phone_outlined, 'Phone', details['phoneNumber']),
//         _detailRow(Icons.location_on_outlined, 'Address', details['address']),
//       ],
//     );
//   }

//   Widget _infoCard({
//     required IconData icon,
//     required String title,
//     required VoidCallback onEdit,
//     required List<Widget> children,
//   }) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.04),
//             blurRadius: 8,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Column(
//         children: [
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
//             child: Row(
//               children: [
//                 Container(
//                   width: 28,
//                   height: 28,
//                   decoration: BoxDecoration(
//                     gradient: AppColors.gradient,
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: Icon(icon, color: Colors.white, size: 14),
//                 ),
//                 const SizedBox(width: 10),
//                 Expanded(
//                   child: Text(
//                     title,
//                     style: const TextStyle(
//                       fontFamily: 'Poppins',
//                       fontSize: 13,
//                       fontWeight: FontWeight.w600,
//                       color: AppColors.textPrimary,
//                     ),
//                   ),
//                 ),
//                 GestureDetector(
//                   onTap: onEdit,
//                   child: Container(
//                     width: 28,
//                     height: 28,
//                     decoration: BoxDecoration(
//                       color: AppColors.accentBlue.withOpacity(0.1),
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                     child: const Icon(
//                       Icons.edit_outlined,
//                       size: 14,
//                       color: AppColors.accentBlue,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           const Divider(height: 1, color: Color(0xFFEEEEEE)),
//           Padding(
//             padding: const EdgeInsets.all(14),
//             child: Column(children: children),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _detailRow(IconData icon, String label, String? value) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 10),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Icon(icon, size: 14, color: AppColors.textMuted),
//           const SizedBox(width: 10),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   label,
//                   style: const TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: 10,
//                     color: AppColors.textMuted,
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//                 const SizedBox(height: 2),
//                 Text(
//                   value?.isNotEmpty == true ? value! : 'N/A',
//                   style: const TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: 13,
//                     fontWeight: FontWeight.w500,
//                     color: AppColors.textPrimary,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ─── Upload section ───────────────────────────────────────────────────────

//   Widget _buildUploadSection() {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.04),
//             blurRadius: 8,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Column(
//         children: [
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
//             child: Row(
//               children: [
//                 Container(
//                   width: 28,
//                   height: 28,
//                   decoration: BoxDecoration(
//                     gradient: AppColors.gradient,
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: const Icon(
//                     Icons.cloud_upload_outlined,
//                     color: Colors.white,
//                     size: 14,
//                   ),
//                 ),
//                 const SizedBox(width: 10),
//                 const Expanded(
//                   child: Text(
//                     'Upload Images / PDFs',
//                     style: TextStyle(
//                       fontFamily: 'Poppins',
//                       fontSize: 13,
//                       fontWeight: FontWeight.w600,
//                       color: AppColors.textPrimary,
//                     ),
//                   ),
//                 ),
//                 if (_uploadedFiles.isNotEmpty)
//                   Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 8,
//                       vertical: 3,
//                     ),
//                     decoration: BoxDecoration(
//                       color: AppColors.accentBlue.withOpacity(0.08),
//                       borderRadius: BorderRadius.circular(20),
//                     ),
//                     child: Text(
//                       '${_uploadedFiles.length} file${_uploadedFiles.length != 1 ? 's' : ''}',
//                       style: const TextStyle(
//                         fontFamily: 'Poppins',
//                         fontSize: 10,
//                         fontWeight: FontWeight.w600,
//                         color: AppColors.accentBlue,
//                       ),
//                     ),
//                   ),
//                 const SizedBox(width: 8),
//                 GestureDetector(
//                   onTap: _isUploading ? null : _showUploadOptions,
//                   child: Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 10,
//                       vertical: 7,
//                     ),
//                     decoration: BoxDecoration(
//                       gradient: _isUploading ? null : AppColors.gradient,
//                       color: _isUploading ? AppColors.borderColor : null,
//                       borderRadius: BorderRadius.circular(20),
//                     ),
//                     child: Row(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         _isUploading
//                             ? const SizedBox(
//                                 width: 12,
//                                 height: 12,
//                                 child: CircularProgressIndicator(
//                                   strokeWidth: 2,
//                                   color: Colors.white,
//                                 ),
//                               )
//                             : const Icon(
//                                 Icons.add,
//                                 color: Colors.white,
//                                 size: 13,
//                               ),
//                         const SizedBox(width: 4),
//                         Text(
//                           _isUploading ? 'Uploading' : 'Upload',
//                           style: const TextStyle(
//                             fontFamily: 'Poppins',
//                             fontSize: 11,
//                             fontWeight: FontWeight.w600,
//                             color: Colors.white,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           const Divider(height: 1, color: Color(0xFFEEEEEE)),
//           Padding(
//             padding: const EdgeInsets.all(14),
//             child: _uploadedFiles.isEmpty
//                 ? _emptyState(
//                     icon: Icons.cloud_upload_outlined,
//                     label: 'No files uploaded yet',
//                     sub: 'Tap Upload to add images or PDFs',
//                   )
//                 : Column(
//                     children: _uploadedFiles
//                         .map((f) => _uploadedFileRow(f))
//                         .toList(),
//                   ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _uploadedFileRow(Map<String, dynamic> file) {
//     final url = file['url']?.toString() ?? '';
//     final isImage =
//         url.toLowerCase().contains('.png') ||
//         url.toLowerCase().contains('.jpg') ||
//         url.toLowerCase().contains('.jpeg');

//     return Container(
//       margin: const EdgeInsets.only(bottom: 10),
//       decoration: BoxDecoration(
//         color: AppColors.bgItem,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
//       ),
//       child: isImage ? _imageFileRow(file, url) : _pdfFileRow(file, url),
//     );
//   }

//   Widget _imageFileRow(Map<String, dynamic> file, String url) {
//     return Column(
//       children: [
//         ClipRRect(
//           borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
//           child: Image.network(
//             url,
//             height: 180,
//             width: double.infinity,
//             fit: BoxFit.cover,
//             errorBuilder: (_, __, ___) => Container(
//               height: 80,
//               color: AppColors.bgItem,
//               child: const Center(
//                 child: Icon(
//                   Icons.broken_image_outlined,
//                   color: AppColors.textMuted,
//                 ),
//               ),
//             ),
//           ),
//         ),
//         Padding(
//           padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
//           child: Row(
//             children: [
//               const Icon(
//                 Icons.image_outlined,
//                 size: 14,
//                 color: AppColors.textMuted,
//               ),
//               const SizedBox(width: 6),
//               const Expanded(
//                 child: Text(
//                   'Image file',
//                   style: TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: 12,
//                     color: AppColors.textSecond,
//                   ),
//                 ),
//               ),
//               GestureDetector(
//                 onTap: () => _deleteFile(file['_id']),
//                 child: Container(
//                   width: 26,
//                   height: 26,
//                   decoration: BoxDecoration(
//                     color: Colors.red.withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(6),
//                   ),
//                   child: const Icon(
//                     Icons.delete_outline,
//                     size: 13,
//                     color: Colors.red,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _pdfFileRow(Map<String, dynamic> file, String url) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//       child: Row(
//         children: [
//           Container(
//             width: 34,
//             height: 34,
//             decoration: BoxDecoration(
//               color: Colors.red.withOpacity(0.1),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: const Icon(
//               Icons.picture_as_pdf_outlined,
//               color: Colors.red,
//               size: 16,
//             ),
//           ),
//           const SizedBox(width: 10),
//           Expanded(
//             child: Text(
//               file['pdfName'] ?? 'PDF File',
//               style: const TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: 13,
//                 fontWeight: FontWeight.w500,
//                 color: AppColors.textPrimary,
//               ),
//               maxLines: 1,
//               overflow: TextOverflow.ellipsis,
//             ),
//           ),
//           if (url.isNotEmpty)
//             GestureDetector(
//               onTap: () => _viewFile(url),
//               child: Container(
//                 width: 26,
//                 height: 26,
//                 margin: const EdgeInsets.only(right: 6),
//                 decoration: BoxDecoration(
//                   color: AppColors.accentBlue.withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(6),
//                 ),
//                 child: const Icon(
//                   Icons.visibility_outlined,
//                   size: 13,
//                   color: AppColors.accentBlue,
//                 ),
//               ),
//             ),
//           GestureDetector(
//             onTap: () => _deleteFile(file['_id']),
//             child: Container(
//               width: 26,
//               height: 26,
//               decoration: BoxDecoration(
//                 color: Colors.red.withOpacity(0.1),
//                 borderRadius: BorderRadius.circular(6),
//               ),
//               child: const Icon(
//                 Icons.delete_outline,
//                 size: 13,
//                 color: Colors.red,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ─── Export / PDF section ─────────────────────────────────────────────────

//   Widget _buildExportMaterialSection() {
//     final pdfs = _project!['pdfLink'] as List<dynamic>? ?? [];

//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.04),
//             blurRadius: 8,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Column(
//         children: [
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
//             child: Row(
//               children: [
//                 Container(
//                   width: 28,
//                   height: 28,
//                   decoration: BoxDecoration(
//                     gradient: AppColors.gradient,
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: const Icon(
//                     Icons.picture_as_pdf_outlined,
//                     color: Colors.white,
//                     size: 14,
//                   ),
//                 ),
//                 const SizedBox(width: 10),
//                 const Expanded(
//                   child: Text(
//                     'Create Material Order',
//                     style: TextStyle(
//                       fontFamily: 'Poppins',
//                       fontSize: 13,
//                       fontWeight: FontWeight.w600,
//                       color: AppColors.textPrimary,
//                     ),
//                   ),
//                 ),
//                 GestureDetector(
//                   onTap: _deleteAllSubItems,
//                   child: Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 10,
//                       vertical: 6,
//                     ),
//                     decoration: BoxDecoration(
//                       color: Colors.red.withOpacity(0.08),
//                       borderRadius: BorderRadius.circular(20),
//                       border: Border.all(color: Colors.red.withOpacity(0.2)),
//                     ),
//                     child: const Row(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         Icon(
//                           Icons.delete_sweep_outlined,
//                           size: 13,
//                           color: Colors.red,
//                         ),
//                         SizedBox(width: 4),
//                         Text(
//                           'Delete All',
//                           style: TextStyle(
//                             fontFamily: 'Poppins',
//                             fontSize: 11,
//                             fontWeight: FontWeight.w600,
//                             color: Colors.red,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           const Divider(height: 1, color: Color(0xFFEEEEEE)),
//           Padding(
//             padding: const EdgeInsets.all(14),
//             child: pdfs.isEmpty
//                 ? _emptyState(
//                     icon: Icons.picture_as_pdf_outlined,
//                     label: 'No PDFs generated yet',
//                     sub: 'Generate PDFs to manage your material orders',
//                   )
//                 : Column(
//                     children: pdfs
//                         .map((pdf) => _pdfCard(pdf as Map<String, dynamic>))
//                         .toList(),
//                   ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _pdfCard(Map<String, dynamic> pdf) {
//     final status = pdf['status'] ?? 'pending';
//     final statusColor = _statusColor(status);
//     final statusIcon = _statusIcon(status);
//     final statuses = [
//       'pending',
//       'delivered',
//       'shipped',
//       'ordered',
//       'cancelled',
//     ];

//     return Container(
//       margin: const EdgeInsets.only(bottom: 12),
//       decoration: BoxDecoration(
//         color: AppColors.bgItem,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
//       ),
//       padding: const EdgeInsets.all(12),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // Title + status
//           Row(
//             children: [
//               Container(
//                 width: 32,
//                 height: 32,
//                 decoration: BoxDecoration(
//                   color: const Color(0xFF10B981).withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 child: const Icon(
//                   Icons.picture_as_pdf_outlined,
//                   color: Color(0xFF10B981),
//                   size: 15,
//                 ),
//               ),
//               const SizedBox(width: 10),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       pdf['pdfName'] ?? 'Order Material',
//                       style: const TextStyle(
//                         fontFamily: 'Poppins',
//                         fontSize: 13,
//                         fontWeight: FontWeight.w600,
//                         color: AppColors.textPrimary,
//                       ),
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                     ),
//                     Text(
//                       'Ref: ${pdf['refUniquePdf'] ?? 'N/A'}',
//                       style: const TextStyle(
//                         fontFamily: 'Poppins',
//                         fontSize: 10,
//                         color: AppColors.textMuted,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                 decoration: BoxDecoration(
//                   color: statusColor.withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//                 child: Row(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Icon(statusIcon, size: 10, color: statusColor),
//                     const SizedBox(width: 4),
//                     Text(
//                       status[0].toUpperCase() + status.substring(1),
//                       style: TextStyle(
//                         fontFamily: 'Poppins',
//                         fontSize: 10,
//                         fontWeight: FontWeight.w600,
//                         color: statusColor,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),

//           const SizedBox(height: 10),
//           const Divider(height: 1, color: Color(0xFFEEEEEE)),
//           const SizedBox(height: 10),

//           // Action row
//           Wrap(
//             spacing: 6,
//             runSpacing: 6,
//             children: [
//               _pdfActionChip(
//                 icon: Icons.picture_as_pdf_outlined,
//                 label: 'Generate',
//                 color: const Color(0xFF8B5CF6),
//                 onTap: () => _generatePdfForOrder(pdf),
//               ),
//               _pdfActionChip(
//                 icon: Icons.visibility_outlined,
//                 label: 'View',
//                 color: AppColors.accentBlue,
//                 onTap: () => _navigateToExportOrderMaterial(pdf),
//               ),
//               _pdfActionChip(
//                 icon: Icons.download_outlined,
//                 label: 'Download',
//                 color: const Color(0xFF10B981),
//                 onTap: () => _downloadPdf(pdf['url'] ?? ''),
//               ),
//               // Status picker
//               Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(20),
//                   border: Border.all(
//                     color: AppColors.borderColor.withOpacity(0.3),
//                   ),
//                 ),
//                 child: DropdownButtonHideUnderline(
//                   child: DropdownButton<String>(
//                     value: status,
//                     isDense: true,
//                     icon: const Icon(
//                       Icons.keyboard_arrow_down_rounded,
//                       size: 14,
//                       color: AppColors.textSecond,
//                     ),
//                     dropdownColor: AppColors.bgCard,
//                     style: const TextStyle(
//                       fontFamily: 'Poppins',
//                       fontSize: 11,
//                       color: AppColors.textPrimary,
//                     ),
//                     items: statuses
//                         .map(
//                           (s) => DropdownMenuItem(
//                             value: s,
//                             child: Text(s[0].toUpperCase() + s.substring(1)),
//                           ),
//                         )
//                         .toList(),
//                     onChanged: (val) {
//                       if (val != null) {
//                         _updatePdfStatus(pdf['_id'], val);
//                       }
//                     },
//                   ),
//                 ),
//               ),
//               // Delete
//               GestureDetector(
//                 onTap: () => _confirmDeletePdf(pdf['_id']),
//                 child: Container(
//                   width: 28,
//                   height: 28,
//                   decoration: BoxDecoration(
//                     color: Colors.red.withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: const Icon(
//                     Icons.delete_outline,
//                     size: 13,
//                     color: Colors.red,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _pdfActionChip({
//     required IconData icon,
//     required String label,
//     required Color color,
//     required VoidCallback onTap,
//   }) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
//         decoration: BoxDecoration(
//           color: color.withOpacity(0.08),
//           borderRadius: BorderRadius.circular(20),
//           border: Border.all(color: color.withOpacity(0.2)),
//         ),
//         child: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Icon(icon, size: 12, color: color),
//             const SizedBox(width: 4),
//             Text(
//               label,
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: 11,
//                 fontWeight: FontWeight.w600,
//                 color: color,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // ─── Helpers ──────────────────────────────────────────────────────────────

//   Widget _emptyState({
//     required IconData icon,
//     required String label,
//     required String sub,
//   }) {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.symmetric(vertical: 28),
//       decoration: BoxDecoration(
//         color: AppColors.bgItem,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: AppColors.borderColor.withOpacity(0.15)),
//       ),
//       child: Column(
//         children: [
//           Icon(icon, size: 32, color: AppColors.textMuted.withOpacity(0.5)),
//           const SizedBox(height: 8),
//           Text(
//             label,
//             style: const TextStyle(
//               fontFamily: 'Poppins',
//               fontSize: 13,
//               fontWeight: FontWeight.w500,
//               color: AppColors.textMuted,
//             ),
//           ),
//           const SizedBox(height: 4),
//           Text(
//             sub,
//             style: const TextStyle(
//               fontFamily: 'Poppins',
//               fontSize: 11,
//               color: AppColors.textMuted,
//             ),
//             textAlign: TextAlign.center,
//           ),
//         ],
//       ),
//     );
//   }

//   Color _statusColor(String status) {
//     switch (status.toLowerCase()) {
//       case 'delivered':
//         return const Color(0xFF10B981);
//       case 'shipped':
//         return AppColors.accentBlue;
//       case 'ordered':
//         return const Color(0xFF8B5CF6);
//       case 'cancelled':
//         return Colors.red;
//       default:
//         return const Color(0xFFF59E0B);
//     }
//   }

//   IconData _statusIcon(String status) {
//     switch (status.toLowerCase()) {
//       case 'delivered':
//         return Icons.check_circle_outline;
//       case 'shipped':
//         return Icons.local_shipping_outlined;
//       case 'ordered':
//         return Icons.receipt_outlined;
//       case 'cancelled':
//         return Icons.cancel_outlined;
//       default:
//         return Icons.hourglass_empty_outlined;
//     }
//   }
// }

// // ─── ManageItemsSheet ─────────────────────────────────────────────────────────

// class ManageItemsSheet extends StatefulWidget {
//   final Map<String, dynamic> unit;
//   final String projectId;
//   final VoidCallback onUpdate;

//   const ManageItemsSheet({
//     Key? key,
//     required this.unit,
//     required this.projectId,
//     required this.onUpdate,
//   }) : super(key: key);

//   @override
//   _ManageItemsSheetState createState() => _ManageItemsSheetState();
// }

// class _ManageItemsSheetState extends State<ManageItemsSheet> {
//   late Map<String, dynamic> currentUnit;

//   @override
//   void initState() {
//     super.initState();
//     currentUnit = Map<String, dynamic>.from(widget.unit);
//   }

//   Future<void> _refreshUnit() async {
//     try {
//       final response = await CommonOrderService.getSingleProject(
//         widget.projectId,
//       );
//       if (response['ok']) {
//         final units = List<Map<String, dynamic>>.from(
//           response['data']['selectedUnits'] ?? [],
//         );
//         final updated = units.firstWhere(
//           (u) => u['_id'] == widget.unit['_id'],
//           orElse: () => currentUnit,
//         );
//         setState(() => currentUnit = updated);
//         widget.onUpdate();
//       }
//     } catch (_) {}
//   }

//   void _showAddSubItemDialog() {
//     final nameCtrl = TextEditingController();
//     final qtyCtrl = TextEditingController(text: '1');
//     String selectedUnit = 'nos';
//     final units = [
//       'nos',
//       'kg',
//       'ltr',
//       'mtr',
//       'sqft',
//       'cft',
//       'pcs',
//       'box',
//       'bag',
//     ];

//     _showSubItemDialog(
//       title: 'Add Sub Item',
//       nameCtrl: nameCtrl,
//       qtyCtrl: qtyCtrl,
//       selectedUnit: selectedUnit,
//       units: units,
//       confirmLabel: 'Add',
//       onConfirm: (name, qty, unit) async {
//         try {
//           final response = await ApiService.addCommonOrderSubItem(
//             orderId: widget.projectId,
//             subItemName: name,
//             quantity: qty,
//             unit: unit,
//           );
//           if (response.success) {
//             ToastHelper.showSuccess('Sub item added successfully');
//             _refreshUnit();
//           } else {
//             ToastHelper.showError(response.message);
//           }
//         } catch (_) {
//           ToastHelper.showError('Failed to add sub item');
//         }
//       },
//     );
//   }

//   void _showEditSubItemDialog(Map<String, dynamic> subItem) {
//     final nameCtrl = TextEditingController(text: subItem['subItemName']);
//     final qtyCtrl = TextEditingController(
//       text: subItem['quantity']?.toString() ?? '1',
//     );
//     String selectedUnit = subItem['unit'] ?? 'nos';
//     final units = [
//       'nos',
//       'kg',
//       'ltr',
//       'mtr',
//       'sqft',
//       'cft',
//       'pcs',
//       'box',
//       'bag',
//     ];

//     _showSubItemDialog(
//       title: 'Edit Sub Item',
//       nameCtrl: nameCtrl,
//       qtyCtrl: qtyCtrl,
//       selectedUnit: selectedUnit,
//       units: units,
//       confirmLabel: 'Save',
//       onConfirm: (name, qty, unit) async {
//         try {
//           final response = await ApiService.updateCommonOrderSubItem(
//             orderId: widget.projectId,
//             subItemId: subItem['_id'],
//             subItemName: name,
//             quantity: qty,
//             unit: unit,
//           );
//           if (response.success) {
//             ToastHelper.showSuccess('Sub item updated successfully');
//             _refreshUnit();
//           } else {
//             ToastHelper.showError(response.message);
//           }
//         } catch (_) {
//           ToastHelper.showError('Failed to update sub item');
//         }
//       },
//     );
//   }

//   void _showSubItemDialog({
//     required String title,
//     required TextEditingController nameCtrl,
//     required TextEditingController qtyCtrl,
//     required String selectedUnit,
//     required List<String> units,
//     required String confirmLabel,
//     required Function(String name, int qty, String unit) onConfirm,
//   }) {
//     String localUnit = selectedUnit;
//     showDialog(
//       context: context,
//       builder: (ctx) => StatefulBuilder(
//         builder: (ctx, setLocalState) => Dialog(
//           backgroundColor: Colors.transparent,
//           insetPadding: const EdgeInsets.symmetric(
//             horizontal: 24,
//             vertical: 24,
//           ),
//           child: Container(
//             decoration: BoxDecoration(
//               color: AppColors.bgCard,
//               borderRadius: BorderRadius.circular(20),
//             ),
//             padding: const EdgeInsets.all(20),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // Header
//                 Row(
//                   children: [
//                     Container(
//                       width: 32,
//                       height: 32,
//                       decoration: BoxDecoration(
//                         gradient: AppColors.gradient,
//                         borderRadius: BorderRadius.circular(9),
//                       ),
//                       child: const Icon(
//                         Icons.inventory_2_outlined,
//                         color: Colors.white,
//                         size: 15,
//                       ),
//                     ),
//                     const SizedBox(width: 10),
//                     Expanded(
//                       child: Text(
//                         title,
//                         style: const TextStyle(
//                           fontFamily: 'Poppins',
//                           fontSize: 15,
//                           fontWeight: FontWeight.w600,
//                           color: AppColors.textPrimary,
//                         ),
//                       ),
//                     ),
//                     GestureDetector(
//                       onTap: () => Navigator.of(ctx).pop(),
//                       child: Container(
//                         width: 28,
//                         height: 28,
//                         decoration: BoxDecoration(
//                           color: AppColors.bgItem,
//                           shape: BoxShape.circle,
//                         ),
//                         child: const Icon(
//                           Icons.close,
//                           size: 14,
//                           color: AppColors.textSecond,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 16),
//                 const Divider(height: 1, color: Color(0xFFEEEEEE)),
//                 const SizedBox(height: 16),
//                 _dialogField(
//                   controller: nameCtrl,
//                   label: 'Material Name',
//                   hint: 'e.g. Cement bags',
//                 ),
//                 const SizedBox(height: 12),
//                 Row(
//                   children: [
//                     Expanded(
//                       child: _dialogField(
//                         controller: qtyCtrl,
//                         label: 'Quantity',
//                         hint: '1',
//                         keyboardType: TextInputType.number,
//                       ),
//                     ),
//                     const SizedBox(width: 12),
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           const Text(
//                             'UNIT',
//                             style: TextStyle(
//                               fontFamily: 'Poppins',
//                               fontSize: 10,
//                               fontWeight: FontWeight.w600,
//                               color: AppColors.textMuted,
//                               letterSpacing: 0.5,
//                             ),
//                           ),
//                           const SizedBox(height: 5),
//                           Container(
//                             padding: const EdgeInsets.symmetric(horizontal: 12),
//                             decoration: BoxDecoration(
//                               color: AppColors.bgItem,
//                               borderRadius: BorderRadius.circular(10),
//                               border: Border.all(
//                                 color: AppColors.borderColor.withOpacity(0.2),
//                               ),
//                             ),
//                             child: DropdownButtonHideUnderline(
//                               child: DropdownButton<String>(
//                                 value: localUnit,
//                                 isExpanded: true,
//                                 icon: const Icon(
//                                   Icons.keyboard_arrow_down_rounded,
//                                   size: 16,
//                                   color: AppColors.textSecond,
//                                 ),
//                                 dropdownColor: AppColors.bgCard,
//                                 style: const TextStyle(
//                                   fontFamily: 'Poppins',
//                                   fontSize: 13,
//                                   color: AppColors.textPrimary,
//                                 ),
//                                 items: units
//                                     .map(
//                                       (u) => DropdownMenuItem(
//                                         value: u,
//                                         child: Text(u),
//                                       ),
//                                     )
//                                     .toList(),
//                                 onChanged: (val) {
//                                   if (val != null) {
//                                     setLocalState(() => localUnit = val);
//                                   }
//                                 },
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 20),
//                 Row(
//                   children: [
//                     Expanded(
//                       child: OutlinedButton(
//                         onPressed: () => Navigator.of(ctx).pop(),
//                         style: OutlinedButton.styleFrom(
//                           padding: const EdgeInsets.symmetric(vertical: 12),
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                           side: BorderSide(
//                             color: AppColors.borderColor.withOpacity(0.3),
//                           ),
//                         ),
//                         child: const Text(
//                           'Cancel',
//                           style: TextStyle(
//                             fontFamily: 'Poppins',
//                             color: AppColors.textSecond,
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
//                       ),
//                     ),
//                     const SizedBox(width: 12),
//                     Expanded(
//                       child: GestureDetector(
//                         onTap: () {
//                           if (nameCtrl.text.trim().isNotEmpty) {
//                             Navigator.of(ctx).pop();
//                             onConfirm(
//                               nameCtrl.text.trim(),
//                               int.tryParse(qtyCtrl.text) ?? 1,
//                               localUnit,
//                             );
//                           }
//                         },
//                         child: Container(
//                           padding: const EdgeInsets.symmetric(vertical: 12),
//                           decoration: BoxDecoration(
//                             gradient: AppColors.gradient,
//                             borderRadius: BorderRadius.circular(12),
//                             boxShadow: [
//                               BoxShadow(
//                                 color: AppColors.accentBlue.withOpacity(0.3),
//                                 blurRadius: 8,
//                                 offset: const Offset(0, 3),
//                               ),
//                             ],
//                           ),
//                           child: Center(
//                             child: Text(
//                               confirmLabel,
//                               style: const TextStyle(
//                                 fontFamily: 'Poppins',
//                                 fontWeight: FontWeight.w600,
//                                 color: Colors.white,
//                               ),
//                             ),
//                           ),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _dialogField({
//     required TextEditingController controller,
//     required String label,
//     required String hint,
//     TextInputType keyboardType = TextInputType.text,
//   }) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           label.toUpperCase(),
//           style: const TextStyle(
//             fontFamily: 'Poppins',
//             fontSize: 10,
//             fontWeight: FontWeight.w600,
//             color: AppColors.textMuted,
//             letterSpacing: 0.5,
//           ),
//         ),
//         const SizedBox(height: 5),
//         Container(
//           decoration: BoxDecoration(
//             color: AppColors.bgItem,
//             borderRadius: BorderRadius.circular(10),
//             border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
//           ),
//           child: TextField(
//             controller: controller,
//             keyboardType: keyboardType,
//             style: const TextStyle(
//               fontFamily: 'Poppins',
//               fontSize: 13,
//               color: AppColors.textPrimary,
//             ),
//             decoration: InputDecoration(
//               hintText: hint,
//               hintStyle: const TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: 13,
//                 color: AppColors.textMuted,
//               ),
//               border: InputBorder.none,
//               contentPadding: const EdgeInsets.symmetric(
//                 horizontal: 12,
//                 vertical: 10,
//               ),
//               isDense: true,
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   void _confirmDeleteSubItem(String subItemId) {
//     _showDeleteDialog(
//       title: 'Delete Sub Item',
//       message: 'Are you sure you want to delete this sub item?',
//       onConfirm: () async {
//         try {
//           final response = await ApiService.deleteCommonOrderSubItem(
//             orderId: widget.projectId,
//             subItemId: subItemId,
//           );
//           if (response.success) {
//             ToastHelper.showSuccess('Sub item deleted');
//             _refreshUnit();
//           } else {
//             ToastHelper.showError(response.message);
//           }
//         } catch (_) {
//           ToastHelper.showError('Failed to delete sub item');
//         }
//       },
//     );
//   }

//   void _confirmDeleteAllSubItems() {
//     _showDeleteDialog(
//       title: 'Delete All Sub Items',
//       message:
//           'Are you sure you want to delete all sub items? This cannot be undone.',
//       onConfirm: () async {
//         try {
//           final response = await ApiService.deleteAllCommonOrderSubItems(
//             orderId: widget.projectId,
//           );
//           if (response.success) {
//             ToastHelper.showSuccess('All sub items deleted');
//             _refreshUnit();
//           } else {
//             ToastHelper.showError(response.message);
//           }
//         } catch (_) {
//           ToastHelper.showError('Failed to delete all sub items');
//         }
//       },
//     );
//   }

//   void _showDeleteDialog({
//     required String title,
//     required String message,
//     required VoidCallback onConfirm,
//   }) {
//     showDialog(
//       context: context,
//       builder: (ctx) => Dialog(
//         backgroundColor: Colors.transparent,
//         insetPadding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
//         child: Container(
//           decoration: BoxDecoration(
//             color: AppColors.bgCard,
//             borderRadius: BorderRadius.circular(20),
//           ),
//           padding: const EdgeInsets.all(24),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Container(
//                 width: 50,
//                 height: 50,
//                 decoration: BoxDecoration(
//                   color: Colors.red.withOpacity(0.1),
//                   shape: BoxShape.circle,
//                 ),
//                 child: const Icon(
//                   Icons.delete_outline,
//                   color: Colors.red,
//                   size: 26,
//                 ),
//               ),
//               const SizedBox(height: 14),
//               Text(
//                 title,
//                 style: const TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: 16,
//                   fontWeight: FontWeight.w600,
//                   color: AppColors.textPrimary,
//                 ),
//               ),
//               const SizedBox(height: 8),
//               Text(
//                 message,
//                 textAlign: TextAlign.center,
//                 style: const TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: 13,
//                   color: AppColors.textSecond,
//                 ),
//               ),
//               const SizedBox(height: 24),
//               Row(
//                 children: [
//                   Expanded(
//                     child: OutlinedButton(
//                       onPressed: () => Navigator.of(ctx).pop(),
//                       style: OutlinedButton.styleFrom(
//                         padding: const EdgeInsets.symmetric(vertical: 13),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         side: BorderSide(
//                           color: AppColors.borderColor.withOpacity(0.3),
//                         ),
//                       ),
//                       child: const Text(
//                         'Cancel',
//                         style: TextStyle(
//                           fontFamily: 'Poppins',
//                           color: AppColors.textSecond,
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(width: 12),
//                   Expanded(
//                     child: ElevatedButton(
//                       onPressed: () {
//                         Navigator.of(ctx).pop();
//                         onConfirm();
//                       },
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Colors.red,
//                         padding: const EdgeInsets.symmetric(vertical: 13),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         elevation: 0,
//                       ),
//                       child: const Text(
//                         'Delete',
//                         style: TextStyle(
//                           fontFamily: 'Poppins',
//                           color: Colors.white,
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final subItems = List<Map<String, dynamic>>.from(
//       currentUnit['subItems'] ?? [],
//     );

//     return Container(
//       height: MediaQuery.of(context).size.height * 0.82,
//       decoration: const BoxDecoration(
//         color: AppColors.bgItem,
//         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       child: Column(
//         children: [
//           // Drag handle
//           Container(
//             width: 40,
//             height: 4,
//             margin: const EdgeInsets.only(top: 10, bottom: 4),
//             decoration: BoxDecoration(
//               color: AppColors.borderColor,
//               borderRadius: BorderRadius.circular(4),
//             ),
//           ),
//           // Sheet header
//           Padding(
//             padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
//             child: Row(
//               children: [
//                 Container(
//                   width: 32,
//                   height: 32,
//                   decoration: BoxDecoration(
//                     gradient: AppColors.gradient,
//                     borderRadius: BorderRadius.circular(9),
//                   ),
//                   child: const Icon(
//                     Icons.inventory_2_outlined,
//                     color: Colors.white,
//                     size: 15,
//                   ),
//                 ),
//                 const SizedBox(width: 10),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       const Text(
//                         'Manage Items',
//                         style: TextStyle(
//                           fontFamily: 'Poppins',
//                           fontSize: 15,
//                           fontWeight: FontWeight.w600,
//                           color: AppColors.textPrimary,
//                         ),
//                       ),
//                       Text(
//                         currentUnit['unitName'] ?? '',
//                         style: const TextStyle(
//                           fontFamily: 'Poppins',
//                           fontSize: 11,
//                           color: AppColors.textMuted,
//                         ),
//                         maxLines: 1,
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                     ],
//                   ),
//                 ),
//                 GestureDetector(
//                   onTap: () => Navigator.pop(context),
//                   child: Container(
//                     width: 30,
//                     height: 30,
//                     decoration: BoxDecoration(
//                       color: AppColors.bgItem,
//                       shape: BoxShape.circle,
//                       border: Border.all(
//                         color: AppColors.borderColor.withOpacity(0.2),
//                       ),
//                     ),
//                     child: const Icon(
//                       Icons.close,
//                       size: 15,
//                       color: AppColors.textSecond,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           const Divider(height: 1, color: Color(0xFFEEEEEE)),

//           // Action row
//           Padding(
//             padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
//             child: Row(
//               children: [
//                 Expanded(
//                   child: GestureDetector(
//                     onTap: _showAddSubItemDialog,
//                     child: Container(
//                       padding: const EdgeInsets.symmetric(vertical: 11),
//                       decoration: BoxDecoration(
//                         gradient: AppColors.gradient,
//                         borderRadius: BorderRadius.circular(12),
//                         boxShadow: [
//                           BoxShadow(
//                             color: AppColors.accentBlue.withOpacity(0.3),
//                             blurRadius: 8,
//                             offset: const Offset(0, 3),
//                           ),
//                         ],
//                       ),
//                       child: const Row(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Icon(Icons.add, color: Colors.white, size: 15),
//                           SizedBox(width: 6),
//                           Text(
//                             'Add Sub Item',
//                             style: TextStyle(
//                               fontFamily: 'Poppins',
//                               fontSize: 13,
//                               fontWeight: FontWeight.w600,
//                               color: Colors.white,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),
//                 if (subItems.isNotEmpty) ...[
//                   const SizedBox(width: 10),
//                   GestureDetector(
//                     onTap: _confirmDeleteAllSubItems,
//                     child: Container(
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 14,
//                         vertical: 11,
//                       ),
//                       decoration: BoxDecoration(
//                         color: Colors.red.withOpacity(0.08),
//                         borderRadius: BorderRadius.circular(12),
//                         border: Border.all(color: Colors.red.withOpacity(0.2)),
//                       ),
//                       child: const Row(
//                         children: [
//                           Icon(
//                             Icons.delete_sweep_outlined,
//                             size: 15,
//                             color: Colors.red,
//                           ),
//                           SizedBox(width: 5),
//                           Text(
//                             'Clear All',
//                             style: TextStyle(
//                               fontFamily: 'Poppins',
//                               fontSize: 13,
//                               fontWeight: FontWeight.w600,
//                               color: Colors.red,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ],
//               ],
//             ),
//           ),

//           // Sub items list
//           Expanded(
//             child: subItems.isEmpty
//                 ? Center(
//                     child: Column(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         Icon(
//                           Icons.inventory_2_outlined,
//                           size: 44,
//                           color: AppColors.textMuted.withOpacity(0.4),
//                         ),
//                         const SizedBox(height: 12),
//                         const Text(
//                           'No sub items added yet',
//                           style: TextStyle(
//                             fontFamily: 'Poppins',
//                             fontSize: 14,
//                             color: AppColors.textMuted,
//                           ),
//                         ),
//                       ],
//                     ),
//                   )
//                 : ListView.builder(
//                     padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
//                     itemCount: subItems.length,
//                     itemBuilder: (_, i) => _subItemCard(subItems[i]),
//                   ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _subItemCard(Map<String, dynamic> subItem) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 10),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.03),
//             blurRadius: 6,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//       child: Row(
//         children: [
//           Container(
//             width: 38,
//             height: 38,
//             decoration: BoxDecoration(
//               color: AppColors.accentBlue.withOpacity(0.08),
//               borderRadius: BorderRadius.circular(10),
//             ),
//             child: const Icon(
//               Icons.inventory_2_outlined,
//               color: AppColors.accentBlue,
//               size: 18,
//             ),
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   subItem['subItemName'] ?? 'Sub Item',
//                   style: const TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: 13,
//                     fontWeight: FontWeight.w600,
//                     color: AppColors.textPrimary,
//                   ),
//                   maxLines: 1,
//                   overflow: TextOverflow.ellipsis,
//                 ),
//                 const SizedBox(height: 2),
//                 Row(
//                   children: [
//                     Text(
//                       'Ref: ${subItem['refId'] ?? 'N/A'}',
//                       style: const TextStyle(
//                         fontFamily: 'Poppins',
//                         fontSize: 10,
//                         color: AppColors.textMuted,
//                       ),
//                     ),
//                     const SizedBox(width: 10),
//                     Container(
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 6,
//                         vertical: 2,
//                       ),
//                       decoration: BoxDecoration(
//                         color: AppColors.accentBlue.withOpacity(0.08),
//                         borderRadius: BorderRadius.circular(10),
//                       ),
//                       child: Text(
//                         '${subItem['quantity'] ?? 1} ${subItem['unit'] ?? 'nos'}',
//                         style: const TextStyle(
//                           fontFamily: 'Poppins',
//                           fontSize: 10,
//                           fontWeight: FontWeight.w600,
//                           color: AppColors.accentBlue,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//           GestureDetector(
//             onTap: () => _showEditSubItemDialog(subItem),
//             child: Container(
//               width: 28,
//               height: 28,
//               decoration: BoxDecoration(
//                 color: AppColors.accentBlue.withOpacity(0.1),
//                 borderRadius: BorderRadius.circular(7),
//               ),
//               child: const Icon(
//                 Icons.edit_outlined,
//                 size: 13,
//                 color: AppColors.accentBlue,
//               ),
//             ),
//           ),
//           const SizedBox(width: 6),
//           GestureDetector(
//             onTap: () => _confirmDeleteSubItem(subItem['_id']),
//             child: Container(
//               width: 28,
//               height: 28,
//               decoration: BoxDecoration(
//                 color: Colors.red.withOpacity(0.1),
//                 borderRadius: BorderRadius.circular(7),
//               ),
//               child: const Icon(
//                 Icons.delete_outline,
//                 size: 13,
//                 color: Colors.red,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/services/orders/common_order_apis.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/views/orders/export_order_material_page.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// COMMON ORDER DETAILS PAGE
// ═══════════════════════════════════════════════════════════════════════════════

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
  bool _isSaving = false;

  bool get _canManage =>
      widget.userRole == UserRole.owner ||
      widget.userRole == UserRole.staff ||
      widget.userRole == UserRole.cto ||
      widget.userRole == UserRole.worker;

  @override
  void initState() {
    super.initState();
    _fetchProjectDetails();
  }

  Future<void> _fetchProjectDetails() async {
    setState(() => _isLoading = true);
    try {
      final response = await CommonOrderService.getSingleProject(
        widget.projectId,
      );
      if (response['ok'] == true) {
        setState(() {
          _project = response['data'];
          _uploadedFiles = List<Map<String, dynamic>>.from(
            _project?['uploadedFiles'] ??
                _project?['images'] ??
                _project?['files'] ??
                _project?['uploads'] ??
                [],
          );
        });
      } else {
        ToastHelper.showError(
          response['message'] ?? 'Failed to load project details.',
        );
      }
    } catch (e) {
      ToastHelper.showError(
        'An error occurred while fetching project details.',
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // ── DATA HELPERS ────────────────────────────────────────────────────────────

  Map<String, dynamic> get _currentOrder =>
      (_project?['currentOrder'] as Map<String, dynamic>?) ?? {};

  List<Map<String, dynamic>> get _currentSubItems =>
      List<Map<String, dynamic>>.from(_currentOrder['subItems'] ?? []);

  List<Map<String, dynamic>> get _orderedItems =>
      List<Map<String, dynamic>>.from(_project?['orderedItems'] ?? []);

  String get _orderNumber =>
      _currentOrder['orderMaterialNumber']?.toString() ?? '';

  // ── BUILD ───────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    return Scaffold(
      backgroundColor: AppColors.bgItem,
      appBar: _buildAppBar(),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.accentBlue),
            )
          : _project == null
          ? const Center(
              child: Text(
                'Project details not available.',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  color: AppColors.textSecond,
                ),
              ),
            )
          : SafeArea(
              child: RefreshIndicator(
                onRefresh: _fetchProjectDetails,
                color: AppColors.accentBlue,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildShopDetails(r),
                      const SizedBox(height: 12),
                      _buildDeliveryLocation(r),
                      const SizedBox(height: 12),
                      _buildImageUploadSection(r),
                      const SizedBox(height: 12),
                      _buildCreateMaterialOrder(r),
                      const SizedBox(height: 12),
                      if (_orderedItems.isNotEmpty) _buildOrderHistory(r),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  // ── APP BAR ─────────────────────────────────────────────────────────────────

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: AppColors.textSecond),
        onPressed: () => Navigator.of(context).pop(),
      ),
      titleSpacing: 0,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _project?['projectName']?.toString() ?? 'Common Order',
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          ShaderMask(
            shaderCallback: (b) => AppColors.gradient.createShader(b),
            child: const Text(
              'Common Ordering Material',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 10,
                color: Colors.white,
                fontWeight: FontWeight.w400,
              ),
            ),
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
  }

  // ── SECTION SHELL ────────────────────────────────────────────────────────────

  Widget _sectionCard({
    required IconData icon,
    required String title,
    required List<Widget> children,
    VoidCallback? onEdit,
    Widget? trailing,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.12)),
        boxShadow: [
          BoxShadow(
            color: AppColors.accentBlue.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 12, 0),
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    gradient: AppColors.gradient,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: Colors.white, size: 15),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (trailing != null) trailing,
                if (onEdit != null && _canManage)
                  GestureDetector(
                    onTap: onEdit,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.bgItem,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFE0E7FF)),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.edit_outlined,
                            size: 12,
                            color: AppColors.accentBlue,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Edit',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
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
          const SizedBox(height: 10),
          Container(height: 1, color: AppColors.borderColor.withOpacity(0.1)),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: children,
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.textMuted,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              (value == null || value.isEmpty) ? '-' : value,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── SHOP DETAILS ─────────────────────────────────────────────────────────────

  Widget _buildShopDetails(ResponsiveHelper r) {
    final details = (_project?['shopDetails'] as Map<String, dynamic>?) ?? {};
    return _sectionCard(
      icon: Icons.storefront_outlined,
      title: 'Shop Details',
      onEdit: () => _showEditDialog(
        title: 'Shop Details',
        icon: Icons.storefront_outlined,
        fields: {
          'shopName': details['shopName'],
          'contactPerson': details['contactPerson'],
          'phoneNumber': details['phoneNumber'],
          'address': details['address'],
        },
        labels: {
          'shopName': 'Shop Name',
          'contactPerson': 'Contact Person',
          'phoneNumber': 'Phone Number',
          'address': 'Address',
        },
        icons: {
          'shopName': Icons.store_outlined,
          'contactPerson': Icons.person_outline,
          'phoneNumber': Icons.phone_outlined,
          'address': Icons.location_on_outlined,
        },
        onSave: (data) async {
          await CommonOrderService.updateShopDetails(widget.projectId, {
            'shopName': data['shopName'] ?? '',
            'contactPerson': data['contactPerson'] ?? '',
            'phoneNumber': data['phoneNumber'] ?? '',
            'address': data['address'] ?? '',
          });
          _fetchProjectDetails();
        },
      ),
      children: [
        _infoRow('Shop Name', details['shopName']),
        _infoRow('Contact Person', details['contactPerson']),
        _infoRow('Phone', details['phoneNumber']),
        _infoRow('Address', details['address']),
      ],
    );
  }

  // ── DELIVERY LOCATION ────────────────────────────────────────────────────────

  Widget _buildDeliveryLocation(ResponsiveHelper r) {
    final details =
        (_project?['deliveryLocationDetails'] as Map<String, dynamic>?) ?? {};
    return _sectionCard(
      icon: Icons.local_shipping_outlined,
      title: 'Delivery Location',
      onEdit: () => _showEditDialog(
        title: 'Delivery Location',
        icon: Icons.local_shipping_outlined,
        fields: {
          'siteName': details['siteName'],
          'siteSupervisor': details['siteSupervisor'],
          'phoneNumber': details['phoneNumber'],
          'address': details['address'],
        },
        labels: {
          'siteName': 'Site Name',
          'siteSupervisor': 'Supervisor',
          'phoneNumber': 'Phone Number',
          'address': 'Address',
        },
        icons: {
          'siteName': Icons.place_outlined,
          'siteSupervisor': Icons.person_outline,
          'phoneNumber': Icons.phone_outlined,
          'address': Icons.location_on_outlined,
        },
        onSave: (data) async {
          await CommonOrderService.updateDeliveryLocation(widget.projectId, {
            'siteName': data['siteName'] ?? '',
            'siteSupervisor': data['siteSupervisor'] ?? '',
            'phoneNumber': data['phoneNumber'] ?? '',
            'address': data['address'] ?? '',
          });
          _fetchProjectDetails();
        },
      ),
      children: [
        _infoRow('Site Name', details['siteName']),
        _infoRow('Supervisor', details['siteSupervisor']),
        _infoRow('Phone', details['phoneNumber']),
        _infoRow('Address', details['address']),
      ],
    );
  }

  // ── IMAGE UPLOAD ─────────────────────────────────────────────────────────────

  Widget _buildImageUploadSection(ResponsiveHelper r) {
    return _sectionCard(
      icon: Icons.cloud_upload_outlined,
      title: 'Upload Images / PDFs',
      trailing: _canManage
          ? GestureDetector(
              onTap: _isUploading ? null : _showUploadOptions,
              child: Opacity(
                opacity: _isUploading ? 0.55 : 1.0,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: const BoxDecoration(
                    gradient: AppColors.gradient,
                    borderRadius: BorderRadius.all(Radius.circular(8)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _isUploading
                          ? const SizedBox(
                              width: 11,
                              height: 11,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(
                              Icons.add,
                              size: 12,
                              color: Colors.white,
                            ),
                      const SizedBox(width: 4),
                      Text(
                        _isUploading ? 'Uploading...' : 'Upload',
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          : null,
      children: [
        if (_uploadedFiles.isEmpty)
          _emptyState(
            Icons.cloud_upload_outlined,
            'No files uploaded yet',
            'Tap Upload to add images or PDFs',
          )
        else
          ..._uploadedFiles.map((f) => _buildFileCard(r, f)).toList(),
      ],
    );
  }

  Widget _buildFileCard(ResponsiveHelper r, Map<String, dynamic> file) {
    final url = file['url']?.toString() ?? '';
    final isImage =
        url.toLowerCase().contains('.png') ||
        url.toLowerCase().contains('.jpg') ||
        url.toLowerCase().contains('.jpeg');

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.bgItem,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: isImage
                  ? const Color(0xFFEEF3FF)
                  : const Color(0xFFFEF2F2),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(
              isImage ? Icons.image_outlined : Icons.picture_as_pdf,
              size: 18,
              color: isImage ? AppColors.accentBlue : const Color(0xFFEF4444),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              file['pdfName']?.toString() ??
                  (isImage ? 'Image File' : 'PDF File'),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 6),
          if (url.isNotEmpty)
            _iconBtn(
              icon: Icons.open_in_new_rounded,
              color: AppColors.accentBlue,
              bgColor: const Color(0xFFEEF3FF),
              onTap: () => _openUrl(url),
            ),
          const SizedBox(width: 6),
          _iconBtn(
            icon: Icons.delete_outline_rounded,
            color: const Color(0xFFEF4444),
            bgColor: const Color(0xFFFEF2F2),
            onTap: () => _confirmDeleteFile(file['_id']?.toString() ?? ''),
          ),
        ],
      ),
    );
  }

  // ── CREATE MATERIAL ORDER ────────────────────────────────────────────────────

  Widget _buildCreateMaterialOrder(ResponsiveHelper r) {
    final subItems = _currentSubItems;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.12)),
        boxShadow: [
          BoxShadow(
            color: AppColors.accentBlue.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 12, 0),
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    gradient: AppColors.gradient,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.list_alt_outlined,
                    color: Colors.white,
                    size: 15,
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Create Material Order',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                // Order ID badge
                if (_orderNumber.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.bgItem,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppColors.borderColor.withOpacity(0.2),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'ORDER ID',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 8,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textMuted,
                            letterSpacing: 0.4,
                          ),
                        ),
                        ShaderMask(
                          shaderCallback: (b) =>
                              AppColors.gradient.createShader(b),
                          child: Text(
                            _orderNumber,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                // Delete All
                if (_canManage && subItems.isNotEmpty) ...[
                  const SizedBox(width: 6),
                  GestureDetector(
                    onTap: _isSaving ? null : _confirmDeleteAllSubItems,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF2F2),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: const Color(0xFFEF4444).withOpacity(0.3),
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.delete_sweep_outlined,
                            size: 12,
                            color: Color(0xFFEF4444),
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Delete All',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFFEF4444),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 10),
          Container(height: 1, color: AppColors.borderColor.withOpacity(0.1)),
          const SizedBox(height: 10),

          // Instruction bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    gradient: AppColors.gradient,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'INSTRUCTION',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 8,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Flexible(
                  child: Text(
                    'Tap a row to edit  •  Swipe left to delete',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      color: AppColors.textMuted,
                      fontStyle: FontStyle.italic,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Table header
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.bgItem,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.borderColor.withOpacity(0.15),
              ),
            ),
            child: const Row(
              children: [
                SizedBox(
                  width: 44,
                  child: Text(
                    'Ref ID',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Material Name',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textMuted,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(width: 8),
                SizedBox(
                  width: 44,
                  child: Text(
                    'Qty',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
                SizedBox(width: 8),
                SizedBox(
                  width: 52,
                  child: Text(
                    'Unit',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
                SizedBox(width: 8),
                SizedBox(width: 28),
              ],
            ),
          ),
          const SizedBox(height: 6),

          // Add new item row (always shown)
          _AddSubItemRow(
            projectId: widget.projectId,
            onAdded: _fetchProjectDetails,
          ),

          // Existing items
          if (subItems.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: _emptyState(
                Icons.inbox_outlined,
                'No sub-items yet',
                'Start typing in the row above to add items',
              ),
            )
          else
            ...subItems.map(
              (item) => _SubItemRow(
                item: item,
                projectId: widget.projectId,
                onUpdated: _fetchProjectDetails,
                onDeleted: _fetchProjectDetails,
              ),
            ),

          const SizedBox(height: 12),

          // Submit Order button
          if (_canManage && subItems.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              child: GestureDetector(
                onTap: _isSaving ? null : _submitOrder,
                child: Opacity(
                  opacity: _isSaving ? 0.6 : 1.0,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    decoration: const BoxDecoration(
                      gradient: AppColors.gradient,
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.send_rounded,
                          color: Colors.white,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _isSaving ? 'Submitting...' : 'Submit Order',
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            )
          else
            const SizedBox(height: 4),
        ],
      ),
    );
  }

  // ── ORDER HISTORY ────────────────────────────────────────────────────────────

  Widget _buildOrderHistory(ResponsiveHelper r) {
    return _sectionCard(
      icon: Icons.history_outlined,
      title: 'Order History',
      children: _orderedItems
          .map((order) => _buildOrderHistoryCard(r, order))
          .toList(),
    );
  }

  Widget _buildOrderHistoryCard(
    ResponsiveHelper r,
    Map<String, dynamic> order,
  ) {
    final orderNumber = order['orderMaterialNumber']?.toString() ?? '';
    final subItems = (order['subItems'] as List?) ?? [];
    final isSynced = order['isSyncWithProcurement'] == true;
    final pdfLink = order['pdfLink'] as Map<String, dynamic>?;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.bgItem,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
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
                    ShaderMask(
                      shaderCallback: (b) => AppColors.gradient.createShader(b),
                      child: Text(
                        orderNumber,
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${subItems.length} item${subItems.length == 1 ? '' : 's'}',
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              if (isSynced)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFECFDF5),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFCCFBEF)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_circle_rounded,
                        size: 11,
                        color: Color(0xFF10B981),
                      ),
                      SizedBox(width: 4),
                      Text(
                        'In Procurement',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF10B981),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),

          if (subItems.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(height: 1, color: AppColors.borderColor.withOpacity(0.1)),
            const SizedBox(height: 8),
            ...subItems
                .take(3)
                .map<Widget>(
                  (si) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.fiber_manual_record,
                          size: 6,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            si['subItemName']?.toString() ?? '',
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 11,
                              color: AppColors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${si['quantity']} ${si['unit']}',
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 11,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            if (subItems.length > 3)
              Text(
                '+${subItems.length - 3} more',
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 10,
                  color: AppColors.textMuted,
                ),
              ),
          ],

          const SizedBox(height: 10),
          Container(height: 1, color: AppColors.borderColor.withOpacity(0.1)),
          const SizedBox(height: 8),

          Row(
            children: [
              // Generate PDF
              if (_canManage)
                _textActionBtn(
                  label: 'Generate PDF',
                  icon: Icons.picture_as_pdf_outlined,
                  onTap: () => _generatePdfForOrder(order),
                ),
              if (_canManage) const SizedBox(width: 6),
              // View
              _textActionBtn(
                label: 'View',
                icon: Icons.visibility_outlined,
                onTap: () => _navigateToExportOrderMaterial(order),
              ),
              if (pdfLink != null && pdfLink['url'] != null) ...[
                const SizedBox(width: 6),
                _textActionBtn(
                  label: 'Download',
                  icon: Icons.download_rounded,
                  onTap: () => _openUrl(pdfLink['url'].toString()),
                ),
              ],
              const Spacer(),
              // Send to Procurement
              if (_canManage && !isSynced)
                GestureDetector(
                  onTap: () => _sendOrderToProcurement(order),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFECFDF5),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFCCFBEF)),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.send_outlined,
                          size: 12,
                          color: Color(0xFF10B981),
                        ),
                        SizedBox(width: 4),
                        Text(
                          'To Procurement',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF10B981),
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
  }

  // ── SHARED WIDGETS ───────────────────────────────────────────────────────────

  Widget _emptyState(IconData icon, String title, String subtitle) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28),
      decoration: BoxDecoration(
        color: AppColors.bgItem,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 34, color: AppColors.textMuted),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecond,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 11,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _iconBtn({
    required IconData icon,
    required Color color,
    required Color bgColor,
    VoidCallback? onTap,
  }) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, size: 16, color: color),
    ),
  );

  Widget _textActionBtn({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: AppColors.bgItem,
          borderRadius: BorderRadius.circular(7),
          border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: AppColors.accentBlue),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.accentBlue,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'delivered':
        return const Color(0xFF10B981);
      case 'shipped':
        return AppColors.accentBlue;
      case 'ordered':
        return const Color(0xFF10B981);
      case 'cancelled':
        return const Color(0xFFEF4444);
      default:
        return const Color(0xFFF59E0B);
    }
  }

  // ── ACTIONS ──────────────────────────────────────────────────────────────────

  Future<void> _submitOrder() async {
    setState(() => _isSaving = true);
    try {
      final response = await CommonOrderService.submitCurrentOrder(
        widget.projectId,
      );
      if (response['ok'] == true) {
        ToastHelper.showSuccess('Order submitted successfully');
        _fetchProjectDetails();
      } else {
        ToastHelper.showError(response['message'] ?? 'Failed to submit order');
      }
    } catch (e) {
      ToastHelper.showError('Failed to submit order');
    } finally {
      setState(() => _isSaving = false);
    }
  }

  Future<void> _confirmDeleteAllSubItems() async {
    final ok = await _showConfirmDialog(
      title: 'Delete All Items',
      content:
          'Are you sure you want to delete all material sub-items? This cannot be undone.',
    );
    if (ok != true) return;
    setState(() => _isSaving = true);
    try {
      final response = await CommonOrderService.deleteAllCurrentOrderSubItems(
        widget.projectId,
      );
      if (response['ok'] == true) {
        ToastHelper.showSuccess('All items deleted');
        _fetchProjectDetails();
      } else {
        ToastHelper.showError(response['message'] ?? 'Failed to delete items');
      }
    } catch (e) {
      ToastHelper.showError('Failed to delete items');
    } finally {
      setState(() => _isSaving = false);
    }
  }

  Future<void> _generatePdfForOrder(Map<String, dynamic> order) async {
    try {
      final orderItemId = order['_id']?.toString() ?? '';
      final response = await CommonOrderService.generateOrderedItemPdfLink(
        widget.projectId,
        widget.organization.id,
        orderItemId,
      );
      if (response['ok'] == true) {
        ToastHelper.showSuccess('PDF generated');
        _fetchProjectDetails();
      } else {
        ToastHelper.showError(response['message'] ?? 'Failed to generate PDF');
      }
    } catch (e) {
      ToastHelper.showError('Failed to generate PDF');
    }
  }

  Future<void> _sendOrderToProcurement(Map<String, dynamic> order) async {
    final orderItemId = order['_id']?.toString() ?? '';
    try {
      final response = await CommonOrderService.sendOrderItemToProcurement(
        widget.projectId,
        orderItemId,
        widget.organization.id,
      );
      if (response['ok'] == true) {
        ToastHelper.showSuccess('Sent to procurement');
        _fetchProjectDetails();
      } else {
        ToastHelper.showError(response['message'] ?? 'Failed to send');
      }
    } catch (e) {
      ToastHelper.showError('Failed to send to procurement');
    }
  }

  void _confirmDeleteFile(String fileId) async {
    final ok = await _showConfirmDialog(
      title: 'Delete File',
      content: 'Are you sure you want to delete this file?',
    );
    if (ok != true) return;
    try {
      final response = await ApiService.deleteCommonOrderImage(
        orderId: widget.projectId,
        imageId: fileId,
      );
      if (response.success) {
        ToastHelper.showSuccess('File deleted');
        _fetchProjectDetails();
      } else {
        ToastHelper.showError(response.message);
      }
    } catch (e) {
      ToastHelper.showError('Failed to delete file');
    }
  }

  Future<void> _openUrl(String url) async {
    if (url.isEmpty) return;
    try {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (_) {
      ToastHelper.showError('Cannot open URL');
    }
  }

  void _navigateToExportOrderMaterial(Map<String, dynamic> order) {
    final orderItemId = order['_id']?.toString() ?? '';
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ExportOrderMaterialPage(
          projectId: widget.projectId,
          orderItemId: orderItemId,
          organizationId: widget.organization.id,
        ),
      ),
    );
  }

  // ── DIALOGS ──────────────────────────────────────────────────────────────────

  Future<bool?> _showConfirmDialog({
    required String title,
    required String content,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        titlePadding: EdgeInsets.zero,
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(
            gradient: AppColors.gradient,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    color: Colors.white,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.pop(ctx, false),
                child: const Icon(Icons.close, color: Colors.white, size: 18),
              ),
            ],
          ),
        ),
        content: Text(
          content,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 13,
            color: AppColors.textSecond,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Cancel',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.textSecond,
              ),
            ),
          ),
          GestureDetector(
            onTap: () => Navigator.pop(ctx, true),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFEF4444),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'Confirm',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showEditDialog({
    required String title,
    required IconData icon,
    required Map<String, dynamic> fields,
    required Map<String, String> labels,
    required Map<String, IconData> icons,
    required Function(Map<String, String>) onSave,
  }) {
    final controllers = {
      for (var k in fields.keys)
        k: TextEditingController(text: fields[k]?.toString() ?? ''),
    };

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        titlePadding: EdgeInsets.zero,
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(
            gradient: AppColors.gradient,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Row(
            children: [
              Icon(icon, color: Colors.white, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    color: Colors.white,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.pop(ctx),
                child: const Icon(Icons.close, color: Colors.white, size: 18),
              ),
            ],
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: fields.keys
                .map(
                  (k) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: TextField(
                      controller: controllers[k],
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13,
                        color: AppColors.textPrimary,
                      ),
                      decoration: InputDecoration(
                        labelText: labels[k] ?? k,
                        labelStyle: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 13,
                          color: AppColors.textMuted,
                        ),
                        prefixIcon: Icon(
                          icons[k] ?? Icons.edit_outlined,
                          size: 18,
                          color: AppColors.accentBlue,
                        ),
                        filled: true,
                        fillColor: AppColors.bgItem,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: AppColors.borderColor,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Cancel',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.textSecond,
              ),
            ),
          ),
          GestureDetector(
            onTap: () {
              onSave({for (var k in controllers.keys) k: controllers[k]!.text});
              Navigator.pop(ctx);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: const BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.all(Radius.circular(10)),
              ),
              child: const Text(
                'Save',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showUploadOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.borderColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Upload File',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            _uploadOption(Icons.camera_alt_outlined, 'Take Photo', () {
              Navigator.pop(context);
              _pickImageFromCamera();
            }),
            _uploadOption(
              Icons.photo_library_outlined,
              'Choose from Gallery',
              () {
                Navigator.pop(context);
                _pickImageFromGallery();
              },
            ),
            _uploadOption(Icons.picture_as_pdf_outlined, 'Choose PDF', () {
              Navigator.pop(context);
              _pickPdfFile();
            }),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _uploadOption(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.bgItem,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: AppColors.accentBlue),
            const SizedBox(width: 12),
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImageFromCamera() async {
    try {
      final XFile? image = await ImagePicker().pickImage(
        source: ImageSource.camera,
      );
      if (image != null) await _uploadFiles([image.path]);
    } catch (e) {
      ToastHelper.showError('Failed to capture image');
    }
  }

  Future<void> _pickImageFromGallery() async {
    try {
      final List<XFile> images = await ImagePicker().pickMultiImage();
      if (images.isNotEmpty)
        await _uploadFiles(images.map((i) => i.path).toList());
    } catch (e) {
      ToastHelper.showError('Failed to pick images');
    }
  }

  Future<void> _pickPdfFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        allowMultiple: true,
      );
      if (result != null) {
        final paths = result.paths
            .where((p) => p != null)
            .cast<String>()
            .toList();
        if (paths.isNotEmpty) await _uploadFiles(paths);
      }
    } catch (e) {
      ToastHelper.showError('Failed to pick PDF');
    }
  }

  Future<void> _uploadFiles(List<String> filePaths) async {
    setState(() => _isUploading = true);
    try {
      final response = await ApiService.uploadCommonOrderFiles(
        orderId: widget.projectId,
        filePaths: filePaths,
      );
      if (response.success) {
        ToastHelper.showSuccess('Files uploaded successfully');
        _fetchProjectDetails();
      } else {
        ToastHelper.showError(response.message);
      }
    } catch (e) {
      ToastHelper.showError('Failed to upload files');
    } finally {
      setState(() => _isUploading = false);
    }
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// ADD SUB ITEM ROW  (inline editable input row)
// ═══════════════════════════════════════════════════════════════════════════════

class _AddSubItemRow extends StatefulWidget {
  final String projectId;
  final VoidCallback onAdded;

  const _AddSubItemRow({required this.projectId, required this.onAdded});

  @override
  State<_AddSubItemRow> createState() => _AddSubItemRowState();
}

class _AddSubItemRowState extends State<_AddSubItemRow> {
  final _nameCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController(text: '1');
  String _unit = 'nos';
  bool _saving = false;

  static const _units = [
    'nos',
    'kg',
    'ltr',
    'mtr',
    'sqft',
    'cft',
    'pcs',
    'box',
    'bag',
    'roll',
    'cm',
    'mm',
  ];

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty) return;
    setState(() => _saving = true);
    try {
      final response = await ApiService.addCommonOrderSubItem(
        orderId: widget.projectId,
        subItemName: _nameCtrl.text.trim(),
        quantity: int.tryParse(_qtyCtrl.text) ?? 1,
        unit: _unit,
      );
      if (response.success) {
        _nameCtrl.clear();
        _qtyCtrl.text = '1';
        setState(() => _unit = 'nos');
        ToastHelper.showSuccess('Item added');
        widget.onAdded();
      } else {
        ToastHelper.showError(response.message);
      }
    } catch (e) {
      ToastHelper.showError('Failed to add item');
    } finally {
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFBBF7D0)),
      ),
      child: Row(
        children: [
          // Ref ID placeholder — fixed width matches header
          const SizedBox(
            width: 44,
            child: Text(
              'New',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 11,
                color: AppColors.textMuted,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Material Name — Expanded, same as header
          Expanded(
            child: TextField(
              controller: _nameCtrl,
              onSubmitted: (_) => _save(),
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                color: AppColors.textPrimary,
              ),
              decoration: const InputDecoration(
                hintText: 'Material name...',
                hintStyle: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Quantity — fixed width matches header
          SizedBox(
            width: 44,
            child: TextField(
              controller: _qtyCtrl,
              keyboardType: TextInputType.number,
              onSubmitted: (_) => _save(),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                color: AppColors.textPrimary,
              ),
              decoration: const InputDecoration(
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Unit dropdown — fixed width matches header
          SizedBox(
            width: 52,
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _unit,
                isDense: true,
                isExpanded: true,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  color: AppColors.textPrimary,
                ),
                items: _units
                    .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _unit = v);
                },
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Save button — fixed width matches header trailing space
          SizedBox(
            width: 28,
            height: 28,
            child: GestureDetector(
              onTap: _saving ? null : _save,
              child: Container(
                decoration: BoxDecoration(
                  gradient: AppColors.gradient,
                  borderRadius: BorderRadius.circular(7),
                ),
                child: _saving
                    ? const Padding(
                        padding: EdgeInsets.all(6),
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(
                        Icons.check_rounded,
                        size: 16,
                        color: Colors.white,
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// SUB ITEM ROW  (existing item — tap to edit, swipe to delete)
// ═══════════════════════════════════════════════════════════════════════════════

class _SubItemRow extends StatefulWidget {
  final Map<String, dynamic> item;
  final String projectId;
  final VoidCallback onUpdated;
  final VoidCallback onDeleted;

  const _SubItemRow({
    required this.item,
    required this.projectId,
    required this.onUpdated,
    required this.onDeleted,
  });

  @override
  State<_SubItemRow> createState() => _SubItemRowState();
}

class _SubItemRowState extends State<_SubItemRow> {
  bool _editing = false;
  bool _saving = false;
  late TextEditingController _nameCtrl;
  late TextEditingController _qtyCtrl;
  late String _unit;

  static const _units = [
    'nos',
    'kg',
    'ltr',
    'mtr',
    'sqft',
    'cft',
    'pcs',
    'box',
    'bag',
    'roll',
    'cm',
    'mm',
  ];

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(
      text: widget.item['subItemName']?.toString() ?? '',
    );
    _qtyCtrl = TextEditingController(
      text: widget.item['quantity']?.toString() ?? '1',
    );
    final rawUnit = widget.item['unit']?.toString() ?? 'nos';
    _unit = _units.contains(rawUnit) ? rawUnit : 'nos';
  }

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty) return;
    setState(() => _saving = true);
    try {
      final response = await ApiService.updateCommonOrderSubItem(
        orderId: widget.projectId,
        subItemId: widget.item['_id']?.toString() ?? '',
        subItemName: _nameCtrl.text.trim(),
        quantity: int.tryParse(_qtyCtrl.text) ?? 1,
        unit: _unit,
      );
      if (response.success) {
        setState(() => _editing = false);
        ToastHelper.showSuccess('Item updated');
        widget.onUpdated();
      } else {
        ToastHelper.showError(response.message);
      }
    } catch (e) {
      ToastHelper.showError('Failed to update item');
    } finally {
      setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    setState(() => _saving = true);
    try {
      final response = await ApiService.deleteCommonOrderSubItem(
        orderId: widget.projectId,
        subItemId: widget.item['_id']?.toString() ?? '',
      );
      if (response.success) {
        ToastHelper.showSuccess('Item deleted');
        widget.onDeleted();
      } else {
        ToastHelper.showError(response.message);
      }
    } catch (e) {
      ToastHelper.showError('Failed to delete item');
    } finally {
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(widget.item['_id']?.toString() ?? UniqueKey().toString()),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
        decoration: BoxDecoration(
          color: const Color(0xFFFEF2F2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(
          Icons.delete_outline_rounded,
          color: Color(0xFFEF4444),
        ),
      ),
      confirmDismiss: (_) async {
        await _delete();
        return false;
      },
      child: GestureDetector(
        onTap: () => setState(() => _editing = !_editing),
        child: Container(
          margin: const EdgeInsets.fromLTRB(16, 3, 16, 3),
          padding: EdgeInsets.symmetric(
            horizontal: 12,
            vertical: _editing ? 8 : 6,
          ),
          decoration: BoxDecoration(
            color: _editing ? const Color(0xFFFFFBEB) : Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: _editing
                  ? const Color(0xFFFDE68A)
                  : AppColors.borderColor.withOpacity(0.15),
            ),
          ),
          child: _editing ? _editingView() : _displayView(),
        ),
      ),
    );
  }

  Widget _displayView() {
    return Row(
      children: [
        // Ref — fixed width matches header
        SizedBox(
          width: 44,
          child: Text(
            widget.item['refId']?.toString() ?? '-',
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 11,
              color: AppColors.textMuted,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 8),
        // Name — Expanded, clipped
        Expanded(
          child: Text(
            widget.item['subItemName']?.toString() ?? '',
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 8),
        // Qty — fixed width matches header
        SizedBox(
          width: 44,
          child: Text(
            '${widget.item['quantity'] ?? 1}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(width: 8),
        // Unit — fixed width matches header
        SizedBox(
          width: 52,
          child: Text(
            widget.item['unit']?.toString() ?? 'nos',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(width: 8),
        // Edit icon — fixed width matches save button
        const SizedBox(
          width: 28,
          child: Icon(
            Icons.edit_outlined,
            size: 14,
            color: AppColors.textMuted,
          ),
        ),
      ],
    );
  }

  Widget _editingView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            // Ref label
            const SizedBox(
              width: 44,
              child: Text(
                'Edit',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 9,
                  color: AppColors.textMuted,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
            const SizedBox(width: 8),
            // Name input
            Expanded(
              child: TextField(
                controller: _nameCtrl,
                autofocus: true,
                onSubmitted: (_) => _save(),
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  color: AppColors.textPrimary,
                ),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
            const SizedBox(width: 8),
            // Qty input — fixed width
            SizedBox(
              width: 44,
              child: TextField(
                controller: _qtyCtrl,
                keyboardType: TextInputType.number,
                onSubmitted: (_) => _save(),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  color: AppColors.textPrimary,
                ),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
            const SizedBox(width: 8),
            // Unit dropdown — fixed width
            SizedBox(
              width: 52,
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _unit,
                  isDense: true,
                  isExpanded: true,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    color: AppColors.textPrimary,
                  ),
                  items: _units
                      .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _unit = v);
                  },
                ),
              ),
            ),
            const SizedBox(width: 8),
            // Save button — fixed width
            SizedBox(
              width: 28,
              height: 28,
              child: GestureDetector(
                onTap: _saving ? null : _save,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: AppColors.gradient,
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: _saving
                      ? const Padding(
                          padding: EdgeInsets.all(6),
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(
                          Icons.check_rounded,
                          size: 16,
                          color: Colors.white,
                        ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            GestureDetector(
              onTap: () => setState(() => _editing = false),
              child: const Text(
                'Cancel',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11,
                  color: AppColors.textMuted,
                ),
              ),
            ),
            const SizedBox(width: 16),
            GestureDetector(
              onTap: _saving ? null : _delete,
              child: const Text(
                'Delete',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFEF4444),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
