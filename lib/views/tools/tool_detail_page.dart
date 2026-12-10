// // import 'package:flutter/material.dart';
// // import 'package:vertical_living/services/tools/tool_master_service.dart';
// // import 'package:vertical_living/utils/responsive_helper.dart';
// // import 'package:vertical_living/utils/toast_helper.dart';
// // import 'package:intl/intl.dart';
// // import 'package:image_picker/image_picker.dart';
// // import 'dart:io'; // For date formatting

// // class ToolDetailsPage extends StatefulWidget {
// //   final String toolId;

// //   const ToolDetailsPage({super.key, required this.toolId});

// //   @override
// //   State<ToolDetailsPage> createState() => _ToolDetailsPageState();
// // }

// // class _ToolDetailsPageState extends State<ToolDetailsPage> {
// //   Map<String, dynamic>? _toolData;
// //   List<Map<String, dynamic>> _toolHistory = [];
// //   bool _isLoading = true;
// //   bool _isEditing = false;
// //   bool _isSaving = false;
// //   bool _isUploadingImages = false;
// //   final ImagePicker _picker = ImagePicker();

// //   // Controllers for editable fields
// //   final TextEditingController _toolNameController = TextEditingController();
// //   final TextEditingController _brandController = TextEditingController();
// //   final TextEditingController _modelNumberController = TextEditingController();
// //   final TextEditingController _purchaseDateController = TextEditingController();
// //   final TextEditingController _purchaseValueController =
// //       TextEditingController();
// //   final TextEditingController _remarksController = TextEditingController();

// //   String? _selectedCategory;
// //   String? _selectedConditionalStatus;
// //   String? _selectedSearchRoom;

// //   // Dropdown options (can be fetched from API)
// //   final List<String> _categories = [
// //     'Hand Tools',
// //     'Power Tools',
// //     'Measuring Tools',
// //     'Safety Equipment',
// //     'Laser Level',
// //   ];
// //   final List<String> _conditionalStatuses = [
// //     'good',
// //     'damaged',
// //     'maintenance',
// //     'new',
// //   ];
// //   final List<String> _searchRooms = [
// //     'Central Site Store',
// //     'Warehouse A',
// //     'Shop Floor C',
// //   ]; // Example

// //   @override
// //   void initState() {
// //     super.initState();
// //     _loadToolDetails();
// //   }

// //   @override
// //   void dispose() {
// //     _toolNameController.dispose();
// //     _brandController.dispose();
// //     _modelNumberController.dispose();
// //     _purchaseDateController.dispose();
// //     _purchaseValueController.dispose();
// //     _remarksController.dispose();
// //     super.dispose();
// //   }

// //   Future<void> _loadToolDetails() async {
// //     setState(() => _isLoading = true);
// //     try {
// //       final response = await ToolMasterService.getTool(widget.toolId);
// //       if (response['ok'] == true && response['data'] != null) {
// //         setState(() {
// //           _toolData = response['data'];
// //           _populateControllers();
// //         });
// //         await _loadToolHistory();
// //       } else {
// //         ToastHelper.showError('Failed to load tool details');
// //       }
// //     } catch (e) {
// //       ToastHelper.showError('Failed to load tool details');
// //     } finally {
// //       setState(() => _isLoading = false);
// //     }
// //   }

// //   Future<void> _loadToolHistory() async {
// //     try {
// //       final response = await ToolMasterService.getToolHistory(
// //         toolId: widget.toolId,
// //         organizationId: _toolData?['organizationId'] ?? '',
// //       );
// //       if (response['ok'] == true && response['data'] != null) {
// //         setState(() {
// //           _toolHistory = List<Map<String, dynamic>>.from(
// //             response['data'] ?? [],
// //           );
// //         });
// //       }
// //     } catch (e) {
// //       print('Failed to load tool history: $e');
// //     }
// //   }

// //   void _populateControllers() {
// //     if (_toolData != null) {
// //       _toolNameController.text = _toolData!['toolName'] ?? '';
// //       _brandController.text = _toolData!['brand'] ?? '';
// //       _modelNumberController.text = _toolData!['modelNumber'] ?? '';
// //       _purchaseDateController.text = _toolData!['purchaseDate'] != null
// //           ? DateFormat(
// //               'dd-MM-yyyy',
// //             ).format(DateTime.parse(_toolData!['purchaseDate']))
// //           : '';
// //       _purchaseValueController.text =
// //           _toolData!['purchaseValue']?.toString() ?? '';
// //       _remarksController.text = _toolData!['remarks'] ?? '';

// //       String? fetchedCategory = _toolData!['toolCategory'];
// //       _selectedCategory = _categories.contains(fetchedCategory)
// //           ? fetchedCategory
// //           : null;

// //       String? fetchedConditionalStatus = _toolData!['conditionStatus'];
// //       _selectedConditionalStatus =
// //           _conditionalStatuses.contains(fetchedConditionalStatus)
// //           ? fetchedConditionalStatus
// //           : null;

// //       String? fetchedSearchRoom = _toolData!['toolRoomId']?['toolRoomName'];
// //       _selectedSearchRoom = _searchRooms.contains(fetchedSearchRoom)
// //           ? fetchedSearchRoom
// //           : null;
// //     }
// //   }

// //   Future<void> _updateToolDetails() async {
// //     setState(() => _isSaving = true);
// //     try {
// //       final response = await ToolMasterService.updateToolContent(
// //         id: widget.toolId,
// //         toolName: _toolNameController.text,
// //         brand: _brandController.text,
// //         modelNumber: _modelNumberController.text,
// //         purchaseDate: _purchaseDateController.text.isNotEmpty
// //             ? DateFormat('yyyy-MM-dd').format(
// //                 DateFormat('dd-MM-yyyy').parse(_purchaseDateController.text),
// //               )
// //             : null,
// //         purchaseValue: double.tryParse(_purchaseValueController.text),
// //         remarks: _remarksController.text,
// //         toolCategory: _selectedCategory,
// //         conditionStatus: _selectedConditionalStatus,
// //         toolRoomId: _getToolRoomId(),
// //       );

// //       if (response['ok'] == true) {
// //         ToastHelper.showSuccess('Tool details updated successfully');
// //         setState(() => _isEditing = false);
// //         _loadToolDetails();
// //       } else {
// //         ToastHelper.showError(
// //           response['message'] ?? 'Failed to update tool details',
// //         );
// //       }
// //     } catch (e) {
// //       ToastHelper.showError('Failed to update tool details');
// //     } finally {
// //       setState(() => _isSaving = false);
// //     }
// //   }

// //   String? _getToolRoomId() {
// //     if (_selectedSearchRoom == null) return null;
// //     // You might need to maintain a mapping of room names to IDs
// //     // For now, return the current toolRoomId if room name matches
// //     if (_toolData?['toolRoomId']?['toolRoomName'] == _selectedSearchRoom) {
// //       return _toolData?['toolRoomId']?['_id'];
// //     }
// //     return null;
// //   }

// //   Future<void> _uploadImages() async {
// //     try {
// //       final List<XFile> images = await _picker.pickMultiImage();
// //       if (images.isEmpty) return;

// //       setState(() => _isUploadingImages = true);

// //       final List<String> filePaths = images.map((image) => image.path).toList();

// //       final response = await ToolMasterService.updateToolImages(
// //         id: widget.toolId,
// //         filePaths: filePaths,
// //       );

// //       if (response['ok'] == true) {
// //         ToastHelper.showSuccess('Images uploaded successfully');
// //         _loadToolDetails();
// //       } else {
// //         ToastHelper.showError(response['message'] ?? 'Failed to upload images');
// //       }
// //     } catch (e) {
// //       ToastHelper.showError('Failed to upload images');
// //     } finally {
// //       setState(() => _isUploadingImages = false);
// //     }
// //   }

// //   Color _getStatusColor(String? status) {
// //     switch (status?.toLowerCase()) {
// //       case 'good':
// //         return const Color(0xFF10B981);
// //       case 'damaged':
// //         return const Color(0xFFEF4444);
// //       case 'maintenance':
// //         return const Color(0xFFF59E0B);
// //       default:
// //         return const Color(0xFF10B981);
// //     }
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     final r = ResponsiveHelper(context);

// //     return Scaffold(
// //       backgroundColor: const Color(0xFFF8FAFC),
// //       appBar: AppBar(
// //         title: Column(
// //           crossAxisAlignment: CrossAxisAlignment.start,
// //           children: [
// //             const Text(
// //               'Tool Details',
// //               style: TextStyle(
// //                 color: Colors.white,
// //                 fontWeight: FontWeight.w600,
// //               ),
// //             ),
// //             Text(
// //               _toolData?['toolCode'] ?? 'Loading...',
// //               style: TextStyle(
// //                 fontSize: r.getFontSize(12),
// //                 color: Colors.white70,
// //               ),
// //             ),
// //           ],
// //         ),
// //         leading: IconButton(
// //           icon: const Icon(Icons.arrow_back, color: Colors.white),
// //           onPressed: () => Navigator.pop(context),
// //         ),
// //         backgroundColor: const Color(0xFF3B82F6),
// //         elevation: 0,
// //         actions: [
// //           Padding(
// //             padding: const EdgeInsets.symmetric(horizontal: 8.0),
// //             child: _isEditing
// //                 ? ElevatedButton.icon(
// //                     onPressed: _isSaving ? null : _updateToolDetails,
// //                     icon: _isSaving
// //                         ? const SizedBox(
// //                             height: 16,
// //                             width: 16,
// //                             child: CircularProgressIndicator(
// //                               strokeWidth: 2,
// //                               valueColor: AlwaysStoppedAnimation<Color>(
// //                                 Colors.white,
// //                               ),
// //                             ),
// //                           )
// //                         : const Icon(Icons.save, color: Colors.white, size: 18),
// //                     label: Text(
// //                       _isSaving ? 'Saving...' : 'Save',
// //                       style: const TextStyle(color: Colors.white, fontSize: 14),
// //                     ),
// //                     style: ElevatedButton.styleFrom(
// //                       backgroundColor: const Color(0xFF10B981),
// //                       shape: RoundedRectangleBorder(
// //                         borderRadius: BorderRadius.circular(8),
// //                       ),
// //                     ),
// //                   )
// //                 : ElevatedButton.icon(
// //                     onPressed: () => setState(() => _isEditing = true),
// //                     icon: const Icon(Icons.edit, color: Colors.white, size: 18),
// //                     label: const Text(
// //                       'Edit',
// //                       style: TextStyle(color: Colors.white, fontSize: 14),
// //                     ),
// //                     style: ElevatedButton.styleFrom(
// //                       backgroundColor: Colors.white.withOpacity(0.2),
// //                       shape: RoundedRectangleBorder(
// //                         borderRadius: BorderRadius.circular(8),
// //                       ),
// //                     ),
// //                   ),
// //           ),
// //         ],
// //       ),
// //       body: _isLoading
// //           ? const Center(child: CircularProgressIndicator())
// //           : _toolData == null
// //           ? const Center(child: Text('No tool data available'))
// //           : SingleChildScrollView(
// //               padding: r.getPagePadding(),
// //               child: Column(
// //                 crossAxisAlignment: CrossAxisAlignment.start,
// //                 children: [
// //                   _buildAvailStatusSection(r),
// //                   SizedBox(height: r.getSpacing(24)),
// //                   _buildCurrentStatusSection(r),
// //                   SizedBox(height: r.getSpacing(24)),

// //                   _buildSectionHeader(
// //                     r,
// //                     'IDENTITY & BRAND',
// //                     Icons.info_outline,
// //                   ),
// //                   SizedBox(height: r.getSpacing(16)),
// //                   _buildIdentityAndBrandSection(r),
// //                   SizedBox(height: r.getSpacing(24)),

// //                   _buildSectionHeader(r, 'PROCUREMENT', Icons.receipt_long),
// //                   SizedBox(height: r.getSpacing(16)),
// //                   _buildProcurementSection(r),
// //                   SizedBox(height: r.getSpacing(24)),

// //                   _buildSectionHeader(
// //                     r,
// //                     'GALLERY',
// //                     Icons.photo_library_outlined,
// //                   ),
// //                   SizedBox(height: r.getSpacing(16)),
// //                   _buildGallerySection(r),
// //                   SizedBox(height: r.getSpacing(24)),

// //                   _buildSectionHeader(
// //                     r,
// //                     'ADD NEW PHOTOS',
// //                     Icons.add_photo_alternate_outlined,
// //                   ),
// //                   SizedBox(height: r.getSpacing(16)),
// //                   _buildAddNewPhotosSection(r),
// //                   SizedBox(height: r.getSpacing(24)),

// //                   _buildSectionHeader(r, 'Tool Log History', Icons.history),
// //                   SizedBox(height: r.getSpacing(16)),
// //                   _buildToolLogHistorySection(r),
// //                   SizedBox(height: r.getSpacing(32)),
// //                 ],
// //               ),
// //             ),
// //     );
// //   }

// //   Widget _buildSectionHeader(ResponsiveHelper r, String title, IconData icon) {
// //     return Container(
// //       padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
// //       decoration: BoxDecoration(
// //         gradient: LinearGradient(
// //           colors: [
// //             const Color(0xFF3B82F6).withOpacity(0.1),
// //             Colors.transparent,
// //           ],
// //           begin: Alignment.centerLeft,
// //           end: Alignment.centerRight,
// //         ),
// //         borderRadius: BorderRadius.circular(12),
// //         border: Border.all(color: const Color(0xFF3B82F6).withOpacity(0.2)),
// //       ),
// //       child: Row(
// //         children: [
// //           Container(
// //             padding: const EdgeInsets.all(8),
// //             decoration: BoxDecoration(
// //               color: const Color(0xFF3B82F6),
// //               borderRadius: BorderRadius.circular(8),
// //             ),
// //             child: Icon(icon, color: Colors.white, size: r.getIconSize(20)),
// //           ),
// //           SizedBox(width: r.getSpacing(12)),
// //           Text(
// //             title,
// //             style: TextStyle(
// //               fontSize: r.getFontSize(16),
// //               fontWeight: FontWeight.w700,
// //               color: const Color(0xFF1F2937),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildIdentityAndBrandSection(ResponsiveHelper r) {
// //     return Container(
// //       padding: r.getCardPadding(),
// //       decoration: BoxDecoration(
// //         color: Colors.white,
// //         borderRadius: BorderRadius.circular(16),
// //         boxShadow: [
// //           BoxShadow(
// //             color: Colors.black.withOpacity(0.08),
// //             blurRadius: 20,
// //             offset: const Offset(0, 4),
// //           ),
// //         ],
// //       ),
// //       child: Column(
// //         children: [
// //           // Changed to Column layout to prevent overflow
// //           _buildTextField(
// //             controller: _toolNameController,
// //             label: 'Tool Name',
// //             hint: 'Enter tool name',
// //             readOnly: !_isEditing,
// //             icon: Icons.build,
// //           ),
// //           SizedBox(height: r.getSpacing(16)),
// //           _buildDropdownField(
// //             value: _selectedCategory,
// //             label: 'Category',
// //             hint: 'Select category',
// //             items: _categories,
// //             onChanged: (newValue) =>
// //                 setState(() => _selectedCategory = newValue),
// //             readOnly: !_isEditing,
// //             icon: Icons.category,
// //           ),
// //           SizedBox(height: r.getSpacing(16)),
// //           _buildTextField(
// //             controller: _brandController,
// //             label: 'Brand',
// //             hint: 'Enter brand name',
// //             readOnly: !_isEditing,
// //             icon: Icons.business,
// //           ),
// //           SizedBox(height: r.getSpacing(16)),
// //           _buildTextField(
// //             controller: _modelNumberController,
// //             label: 'Model Number',
// //             hint: 'Enter model number',
// //             readOnly: !_isEditing,
// //             icon: Icons.confirmation_number,
// //           ),
// //           SizedBox(height: r.getSpacing(16)),
// //           _buildDropdownField(
// //             value: _selectedConditionalStatus,
// //             label: 'Conditional Status',
// //             hint: 'Select status',
// //             items: _conditionalStatuses,
// //             onChanged: (newValue) =>
// //                 setState(() => _selectedConditionalStatus = newValue),
// //             readOnly: !_isEditing,
// //             icon: Icons.info,
// //           ),
// //           SizedBox(height: r.getSpacing(16)),
// //           _buildDropdownField(
// //             value: _selectedSearchRoom,
// //             label: 'Storage Location',
// //             hint: 'Select location',
// //             items: _searchRooms,
// //             onChanged: (newValue) =>
// //                 setState(() => _selectedSearchRoom = newValue),
// //             readOnly: !_isEditing,
// //             icon: Icons.location_on,
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildProcurementSection(ResponsiveHelper r) {
// //     return Container(
// //       padding: r.getCardPadding(),
// //       decoration: BoxDecoration(
// //         color: Colors.white,
// //         borderRadius: BorderRadius.circular(16),
// //         boxShadow: [
// //           BoxShadow(
// //             color: Colors.black.withOpacity(0.08),
// //             blurRadius: 20,
// //             offset: const Offset(0, 4),
// //           ),
// //         ],
// //       ),
// //       child: Column(
// //         children: [
// //           _buildTextField(
// //             controller: _purchaseDateController,
// //             label: 'Purchase Date',
// //             hint: 'Select purchase date',
// //             readOnly: !_isEditing,
// //             suffixIcon: Icons.calendar_today,
// //             icon: Icons.event,
// //             onTap: _isEditing
// //                 ? () async {
// //                     DateTime? pickedDate = await showDatePicker(
// //                       context: context,
// //                       initialDate: DateTime.now(),
// //                       firstDate: DateTime(2000),
// //                       lastDate: DateTime(2101),
// //                     );
// //                     if (pickedDate != null) {
// //                       String formattedDate = DateFormat(
// //                         'dd-MM-yyyy',
// //                       ).format(pickedDate);
// //                       setState(
// //                         () => _purchaseDateController.text = formattedDate,
// //                       );
// //                     }
// //                   }
// //                 : null,
// //           ),
// //           SizedBox(height: r.getSpacing(16)),
// //           _buildTextField(
// //             controller: _purchaseValueController,
// //             label: 'Purchase Value (₹)',
// //             hint: 'Enter purchase amount',
// //             keyboardType: TextInputType.number,
// //             readOnly: !_isEditing,
// //             icon: Icons.currency_rupee,
// //           ),
// //           SizedBox(height: r.getSpacing(16)),
// //           _buildTextField(
// //             controller: _remarksController,
// //             label: 'Remarks & Maintenance Notes',
// //             hint: 'Enter any additional notes',
// //             maxLines: 3,
// //             readOnly: !_isEditing,
// //             icon: Icons.note,
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildGallerySection(ResponsiveHelper r) {
// //     final List<Map<String, dynamic>> images = _toolData?['toolImages'] != null
// //         ? List<Map<String, dynamic>>.from(_toolData!['toolImages'])
// //         : [];

// //     return Container(
// //       padding: r.getCardPadding(),
// //       decoration: BoxDecoration(
// //         color: Colors.white,
// //         borderRadius: BorderRadius.circular(16),
// //         boxShadow: [
// //           BoxShadow(
// //             color: Colors.black.withOpacity(0.08),
// //             blurRadius: 20,
// //             offset: const Offset(0, 4),
// //           ),
// //         ],
// //       ),
// //       child: images.isEmpty
// //           ? Container(
// //               height: 150,
// //               child: Center(
// //                 child: Column(
// //                   mainAxisAlignment: MainAxisAlignment.center,
// //                   children: [
// //                     Icon(
// //                       Icons.photo_library_outlined,
// //                       size: 48,
// //                       color: Colors.grey.shade400,
// //                     ),
// //                     SizedBox(height: r.getSpacing(8)),
// //                     Text(
// //                       'No images available',
// //                       style: TextStyle(color: Colors.grey.shade600),
// //                     ),
// //                   ],
// //                 ),
// //               ),
// //             )
// //           : GridView.builder(
// //               shrinkWrap: true,
// //               physics: const NeverScrollableScrollPhysics(),
// //               gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
// //                 crossAxisCount: 3,
// //                 crossAxisSpacing: 12,
// //                 mainAxisSpacing: 12,
// //                 childAspectRatio: 1,
// //               ),
// //               itemCount: images.length,
// //               itemBuilder: (context, index) {
// //                 final image = images[index];
// //                 return GestureDetector(
// //                   onTap: () => _showFullScreenGallery(context, images, index),
// //                   child: ClipRRect(
// //                     borderRadius: BorderRadius.circular(8),
// //                     child: Image.network(
// //                       image['url'] ?? '',
// //                       fit: BoxFit.cover,
// //                       errorBuilder: (context, error, stackTrace) => Container(
// //                         color: Colors.grey.shade200,
// //                         child: Icon(
// //                           Icons.broken_image,
// //                           color: Colors.grey.shade400,
// //                         ),
// //                       ),
// //                     ),
// //                   ),
// //                 );
// //               },
// //             ),
// //     );
// //   }

// //   void _showFullScreenGallery(
// //     BuildContext context,
// //     List<Map<String, dynamic>> images,
// //     int initialIndex,
// //   ) {
// //     Navigator.push(
// //       context,
// //       MaterialPageRoute(
// //         builder: (context) =>
// //             _FullScreenGallery(images: images, initialIndex: initialIndex),
// //       ),
// //     );
// //   }

// //   Widget _buildAddNewPhotosSection(ResponsiveHelper r) {
// //     return GestureDetector(
// //       onTap: _isUploadingImages ? null : _uploadImages,
// //       child: Container(
// //         height: 150,
// //         width: double.infinity,
// //         decoration: BoxDecoration(
// //           color: Colors.white,
// //           borderRadius: BorderRadius.circular(16),
// //           boxShadow: [
// //             BoxShadow(
// //               color: Colors.black.withOpacity(0.08),
// //               blurRadius: 20,
// //               offset: const Offset(0, 4),
// //             ),
// //           ],
// //           border: Border.all(
// //             color: _isUploadingImages
// //                 ? Colors.grey.shade300
// //                 : const Color(0xFF3B82F6).withOpacity(0.3),
// //             width: 2,
// //             style: BorderStyle.solid,
// //           ),
// //         ),
// //         child: Center(
// //           child: _isUploadingImages
// //               ? Column(
// //                   mainAxisAlignment: MainAxisAlignment.center,
// //                   children: [
// //                     const CircularProgressIndicator(),
// //                     SizedBox(height: r.getSpacing(12)),
// //                     Text(
// //                       'Uploading images...',
// //                       style: TextStyle(
// //                         fontSize: r.getFontSize(14),
// //                         color: Colors.grey.shade600,
// //                       ),
// //                     ),
// //                   ],
// //                 )
// //               : Column(
// //                   mainAxisAlignment: MainAxisAlignment.center,
// //                   children: [
// //                     Container(
// //                       padding: const EdgeInsets.all(16),
// //                       decoration: BoxDecoration(
// //                         color: const Color(0xFF3B82F6).withOpacity(0.1),
// //                         shape: BoxShape.circle,
// //                       ),
// //                       child: Icon(
// //                         Icons.add_photo_alternate,
// //                         size: 32,
// //                         color: const Color(0xFF3B82F6),
// //                       ),
// //                     ),
// //                     SizedBox(height: r.getSpacing(12)),
// //                     Text(
// //                       'TAP TO UPLOAD TOOL IMAGES',
// //                       style: TextStyle(
// //                         fontSize: r.getFontSize(14),
// //                         fontWeight: FontWeight.w600,
// //                         color: const Color(0xFF3B82F6),
// //                       ),
// //                     ),
// //                     SizedBox(height: r.getSpacing(4)),
// //                     Text(
// //                       'Select multiple images from gallery',
// //                       style: TextStyle(
// //                         fontSize: r.getFontSize(12),
// //                         color: Colors.grey.shade600,
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _buildAvailStatusSection(ResponsiveHelper r) {
// //     final String? currentStatus = _toolData?['availabilityStatus'] ?? 'Good';
// //     return Container(
// //       padding: r.getCardPadding(),
// //       decoration: BoxDecoration(
// //         gradient: LinearGradient(
// //           colors: [
// //             _getStatusColor(currentStatus).withOpacity(0.15),
// //             _getStatusColor(currentStatus).withOpacity(0.05),
// //           ],
// //           begin: Alignment.topLeft,
// //           end: Alignment.bottomRight,
// //         ),
// //         borderRadius: BorderRadius.circular(16),
// //         border: Border.all(
// //           color: _getStatusColor(currentStatus).withOpacity(0.3),
// //         ),
// //       ),
// //       child: Row(
// //         children: [
// //           Container(
// //             padding: const EdgeInsets.all(16),
// //             decoration: BoxDecoration(
// //               color: _getStatusColor(currentStatus),
// //               borderRadius: BorderRadius.circular(12),
// //             ),
// //             child: Icon(
// //               Icons.handyman_outlined,
// //               color: Colors.white,
// //               size: r.getIconSize(28),
// //             ),
// //           ),
// //           SizedBox(width: r.getSpacing(16)),
// //           Expanded(
// //             child: Column(
// //               crossAxisAlignment: CrossAxisAlignment.start,
// //               children: [
// //                 Text(
// //                   'Availability Status',
// //                   style: TextStyle(
// //                     fontSize: r.getFontSize(12),
// //                     fontWeight: FontWeight.w600,
// //                     color: Colors.grey.shade700,
// //                     letterSpacing: 0.5,
// //                   ),
// //                 ),
// //                 SizedBox(height: r.getSpacing(4)),
// //                 Text(
// //                   currentStatus!,
// //                   style: TextStyle(
// //                     fontSize: r.getFontSize(20),
// //                     fontWeight: FontWeight.w700,
// //                     color: _getStatusColor(currentStatus),
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),
// //           Container(
// //             padding: const EdgeInsets.all(8),
// //             decoration: BoxDecoration(
// //               color: _getStatusColor(currentStatus).withOpacity(0.2),
// //               borderRadius: BorderRadius.circular(8),
// //             ),
// //             child: Icon(
// //               Icons.info_outline,
// //               color: _getStatusColor(currentStatus),
// //               size: r.getIconSize(20),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildCurrentStatusSection(ResponsiveHelper r) {
// //     final String? currentStatus = _toolData?['conditionStatus'] ?? 'Good';
// //     return Container(
// //       padding: r.getCardPadding(),
// //       decoration: BoxDecoration(
// //         gradient: LinearGradient(
// //           colors: [
// //             _getStatusColor(currentStatus).withOpacity(0.15),
// //             _getStatusColor(currentStatus).withOpacity(0.05),
// //           ],
// //           begin: Alignment.topLeft,
// //           end: Alignment.bottomRight,
// //         ),
// //         borderRadius: BorderRadius.circular(16),
// //         border: Border.all(
// //           color: _getStatusColor(currentStatus).withOpacity(0.3),
// //         ),
// //       ),
// //       child: Row(
// //         children: [
// //           Container(
// //             padding: const EdgeInsets.all(16),
// //             decoration: BoxDecoration(
// //               color: _getStatusColor(currentStatus),
// //               borderRadius: BorderRadius.circular(12),
// //             ),
// //             child: Icon(
// //               Icons.handyman_outlined,
// //               color: Colors.white,
// //               size: r.getIconSize(28),
// //             ),
// //           ),
// //           SizedBox(width: r.getSpacing(16)),
// //           Expanded(
// //             child: Column(
// //               crossAxisAlignment: CrossAxisAlignment.start,
// //               children: [
// //                 Text(
// //                   'CONDITION STATUS',
// //                   style: TextStyle(
// //                     fontSize: r.getFontSize(12),
// //                     fontWeight: FontWeight.w600,
// //                     color: Colors.grey.shade700,
// //                     letterSpacing: 0.5,
// //                   ),
// //                 ),
// //                 SizedBox(height: r.getSpacing(4)),
// //                 Text(
// //                   currentStatus!,
// //                   style: TextStyle(
// //                     fontSize: r.getFontSize(20),
// //                     fontWeight: FontWeight.w700,
// //                     color: _getStatusColor(currentStatus),
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),
// //           Container(
// //             padding: const EdgeInsets.all(8),
// //             decoration: BoxDecoration(
// //               color: _getStatusColor(currentStatus).withOpacity(0.2),
// //               borderRadius: BorderRadius.circular(8),
// //             ),
// //             child: Icon(
// //               Icons.info_outline,
// //               color: _getStatusColor(currentStatus),
// //               size: r.getIconSize(20),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildToolLogHistorySection(ResponsiveHelper r) {
// //     if (_toolHistory.isEmpty) {
// //       return Container(
// //         padding: r.getCardPadding(),
// //         decoration: BoxDecoration(
// //           color: Colors.white,
// //           borderRadius: BorderRadius.circular(16),
// //           boxShadow: [
// //             BoxShadow(
// //               color: Colors.black.withOpacity(0.08),
// //               blurRadius: 20,
// //               offset: const Offset(0, 4),
// //             ),
// //           ],
// //         ),
// //         child: Container(
// //           height: 120,
// //           child: Center(
// //             child: Column(
// //               mainAxisAlignment: MainAxisAlignment.center,
// //               children: [
// //                 Icon(Icons.history, size: 48, color: Colors.grey.shade400),
// //                 SizedBox(height: r.getSpacing(8)),
// //                 Text(
// //                   'No history available',
// //                   style: TextStyle(color: Colors.grey.shade600),
// //                 ),
// //               ],
// //             ),
// //           ),
// //         ),
// //       );
// //     }

// //     return ListView.builder(
// //       shrinkWrap: true,
// //       physics: const NeverScrollableScrollPhysics(),
// //       itemCount: _toolHistory.length,
// //       itemBuilder: (context, index) {
// //         final log = _toolHistory[index];
// //         final bool isIssue = log['eventType'] == 'ISSUE';
// //         final Color eventColor = isIssue
// //             ? const Color(0xFF10B981)
// //             : const Color(0xFFF59E0B);
// //         final DateTime date = DateTime.parse(log['date']);
// //         final String formattedDate = DateFormat('dd-MM-yyyy').format(date);
// //         final String formattedTime = DateFormat('hh:mm:ss a').format(date);

// //         return Padding(
// //           padding: const EdgeInsets.symmetric(vertical: 8.0),
// //           child: Row(
// //             crossAxisAlignment: CrossAxisAlignment.start,
// //             children: [
// //               Column(
// //                 children: [
// //                   Container(
// //                     padding: const EdgeInsets.all(8),
// //                     decoration: BoxDecoration(
// //                       color: eventColor,
// //                       shape: BoxShape.circle,
// //                     ),
// //                     child: Icon(
// //                       isIssue ? Icons.arrow_upward : Icons.arrow_downward,
// //                       color: Colors.white,
// //                       size: 16,
// //                     ),
// //                   ),
// //                   if (index < _toolHistory.length - 1)
// //                     Container(
// //                       width: 2,
// //                       height: 80,
// //                       color: Colors.grey.shade300,
// //                     ),
// //                 ],
// //               ),
// //               SizedBox(width: r.getSpacing(16)),
// //               Expanded(
// //                 child: Container(
// //                   padding: r.getCardPadding(),
// //                   decoration: BoxDecoration(
// //                     color: Colors.white,
// //                     borderRadius: BorderRadius.circular(12),
// //                     boxShadow: [
// //                       BoxShadow(
// //                         color: Colors.black.withOpacity(0.05),
// //                         blurRadius: 10,
// //                         offset: const Offset(0, 2),
// //                       ),
// //                     ],
// //                   ),
// //                   child: Column(
// //                     crossAxisAlignment: CrossAxisAlignment.start,
// //                     children: [
// //                       Row(
// //                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //                         children: [
// //                           Container(
// //                             padding: const EdgeInsets.symmetric(
// //                               horizontal: 12,
// //                               vertical: 6,
// //                             ),
// //                             decoration: BoxDecoration(
// //                               color: eventColor.withOpacity(0.15),
// //                               borderRadius: BorderRadius.circular(20),
// //                             ),
// //                             child: Text(
// //                               log['eventType'],
// //                               style: TextStyle(
// //                                 color: eventColor,
// //                                 fontWeight: FontWeight.w600,
// //                                 fontSize: 12,
// //                               ),
// //                             ),
// //                           ),
// //                           Text(
// //                             '$formattedDate  $formattedTime',
// //                             style: TextStyle(
// //                               fontSize: r.getFontSize(12),
// //                               color: Colors.grey.shade600,
// //                             ),
// //                           ),
// //                         ],
// //                       ),
// //                       SizedBox(height: r.getSpacing(12)),
// //                       _buildLogDetailRow(
// //                         r,
// //                         Icons.person_outline,
// //                         'Worker',
// //                         log['workerName'],
// //                       ),
// //                       _buildLogDetailRow(
// //                         r,
// //                         Icons.assignment_outlined,
// //                         'Project',
// //                         log['projectId'],
// //                       ),
// //                       _buildLogDetailRow(
// //                         r,
// //                         Icons.storage_outlined,
// //                         'Storage',
// //                         log['roomData'],
// //                       ),
// //                       _buildLogDetailRow(
// //                         r,
// //                         Icons.person,
// //                         'Staff',
// //                         log['staffName'],
// //                       ),
// //                       if (log['status'] != null)
// //                         _buildLogDetailRow(
// //                           r,
// //                           Icons.check_circle_outline,
// //                           'Status',
// //                           log['status'],
// //                           textColor: _getStatusColor(log['status']),
// //                         ),
// //                       if (log['photos'] != null &&
// //                           (log['photos'] as List).isNotEmpty)
// //                         _buildLogDetailRow(
// //                           r,
// //                           Icons.image_outlined,
// //                           'Photos',
// //                           '${(log['photos'] as List).length} files',
// //                         ),
// //                     ],
// //                   ),
// //                 ),
// //               ),
// //             ],
// //           ),
// //         );
// //       },
// //     );
// //   }

// //   Widget _buildLogDetailRow(
// //     ResponsiveHelper r,
// //     IconData icon,
// //     String label,
// //     String? value, {
// //     Color? textColor,
// //   }) {
// //     return Padding(
// //       padding: const EdgeInsets.symmetric(vertical: 4.0),
// //       child: Row(
// //         children: [
// //           Icon(icon, size: r.getIconSize(16), color: Colors.grey.shade600),
// //           SizedBox(width: r.getSpacing(8)),
// //           Text(
// //             '$label:',
// //             style: TextStyle(
// //               fontSize: r.getFontSize(14),
// //               fontWeight: FontWeight.w500,
// //               color: Colors.grey.shade700,
// //             ),
// //           ),
// //           SizedBox(width: r.getSpacing(8)),
// //           Text(
// //             value ?? 'N/A',
// //             style: TextStyle(
// //               fontSize: r.getFontSize(14),
// //               color: textColor ?? Colors.black87,
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildTextField({
// //     required TextEditingController controller,
// //     required String label,
// //     required String hint,
// //     bool readOnly = false,
// //     TextInputType keyboardType = TextInputType.text,
// //     int maxLines = 1,
// //     IconData? suffixIcon,
// //     IconData? icon,
// //     VoidCallback? onTap,
// //   }) {
// //     return TextFormField(
// //       controller: controller,
// //       readOnly: readOnly,
// //       keyboardType: keyboardType,
// //       maxLines: maxLines,
// //       onTap: onTap,
// //       decoration: InputDecoration(
// //         labelText: label,
// //         hintText: hint,
// //         prefixIcon: icon != null
// //             ? Icon(icon, color: const Color(0xFF3B82F6))
// //             : null,
// //         suffixIcon: suffixIcon != null
// //             ? Icon(suffixIcon, color: Colors.grey.shade500)
// //             : null,
// //         border: OutlineInputBorder(
// //           borderRadius: BorderRadius.circular(12),
// //           borderSide: BorderSide(color: Colors.grey.shade300),
// //         ),
// //         focusedBorder: OutlineInputBorder(
// //           borderRadius: BorderRadius.circular(12),
// //           borderSide: const BorderSide(color: Color(0xFF3B82F6), width: 2),
// //         ),
// //         enabledBorder: OutlineInputBorder(
// //           borderRadius: BorderRadius.circular(12),
// //           borderSide: BorderSide(color: Colors.grey.shade300),
// //         ),
// //         filled: true,
// //         fillColor: readOnly ? Colors.grey.shade50 : Colors.white,
// //         contentPadding: const EdgeInsets.symmetric(
// //           horizontal: 16,
// //           vertical: 16,
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _buildDropdownField<T>({
// //     required T? value,
// //     required String label,
// //     required String hint,
// //     required List<T> items,
// //     required ValueChanged<T?> onChanged,
// //     bool readOnly = false,
// //     IconData? icon,
// //   }) {
// //     return DropdownButtonFormField<T>(
// //       value: value,
// //       isExpanded: true,
// //       decoration: InputDecoration(
// //         labelText: label,
// //         hintText: hint,
// //         prefixIcon: icon != null
// //             ? Icon(icon, color: const Color(0xFF3B82F6))
// //             : null,
// //         border: OutlineInputBorder(
// //           borderRadius: BorderRadius.circular(12),
// //           borderSide: BorderSide(color: Colors.grey.shade300),
// //         ),
// //         focusedBorder: OutlineInputBorder(
// //           borderRadius: BorderRadius.circular(12),
// //           borderSide: const BorderSide(color: Color(0xFF3B82F6), width: 2),
// //         ),
// //         enabledBorder: OutlineInputBorder(
// //           borderRadius: BorderRadius.circular(12),
// //           borderSide: BorderSide(color: Colors.grey.shade300),
// //         ),
// //         filled: true,
// //         fillColor: readOnly ? Colors.grey.shade50 : Colors.white,
// //         contentPadding: const EdgeInsets.symmetric(
// //           horizontal: 16,
// //           vertical: 16,
// //         ),
// //       ),
// //       items: items.map<DropdownMenuItem<T>>((T item) {
// //         return DropdownMenuItem<T>(
// //           value: item,
// //           child: Text(item.toString(), style: const TextStyle(fontSize: 14)),
// //         );
// //       }).toList(),
// //       onChanged: readOnly ? null : onChanged,
// //     );
// //   }
// // }

// // class _FullScreenGallery extends StatefulWidget {
// //   final List<Map<String, dynamic>> images;
// //   final int initialIndex;

// //   const _FullScreenGallery({required this.images, required this.initialIndex});

// //   @override
// //   State<_FullScreenGallery> createState() => _FullScreenGalleryState();
// // }

// // class _FullScreenGalleryState extends State<_FullScreenGallery> {
// //   late PageController _pageController;
// //   late int _currentIndex;

// //   @override
// //   void initState() {
// //     super.initState();
// //     _currentIndex = widget.initialIndex;
// //     _pageController = PageController(initialPage: widget.initialIndex);
// //   }

// //   @override
// //   void dispose() {
// //     _pageController.dispose();
// //     super.dispose();
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       backgroundColor: Colors.black,
// //       appBar: AppBar(
// //         backgroundColor: Colors.black,
// //         iconTheme: const IconThemeData(color: Colors.white),
// //         title: Text(
// //           '${_currentIndex + 1} of ${widget.images.length}',
// //           style: const TextStyle(color: Colors.white),
// //         ),
// //         elevation: 0,
// //       ),
// //       body: PageView.builder(
// //         controller: _pageController,
// //         onPageChanged: (index) => setState(() => _currentIndex = index),
// //         itemCount: widget.images.length,
// //         itemBuilder: (context, index) {
// //           final image = widget.images[index];
// //           return InteractiveViewer(
// //             child: Center(
// //               child: Image.network(
// //                 image['url'] ?? '',
// //                 fit: BoxFit.contain,
// //                 errorBuilder: (context, error, stackTrace) => const Center(
// //                   child: Icon(
// //                     Icons.broken_image,
// //                     color: Colors.white,
// //                     size: 64,
// //                   ),
// //                 ),
// //               ),
// //             ),
// //           );
// //         },
// //       ),
// //     );
// //   }
// // }
// import 'package:flutter/material.dart';
// import 'package:vertical_living/services/tools/tool_master_service.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'package:vertical_living/theme/app_colors.dart';
// import 'package:intl/intl.dart';
// import 'package:image_picker/image_picker.dart';
// import 'dart:io';

// class ToolDetailsPage extends StatefulWidget {
//   final String toolId;

//   const ToolDetailsPage({super.key, required this.toolId});

//   @override
//   State<ToolDetailsPage> createState() => _ToolDetailsPageState();
// }

// class _ToolDetailsPageState extends State<ToolDetailsPage> {
//   Map<String, dynamic>? _toolData;
//   List<Map<String, dynamic>> _toolHistory = [];
//   bool _isLoading = true;
//   bool _isEditing = false;
//   bool _isSaving = false;
//   bool _isUploadingImages = false;
//   final ImagePicker _picker = ImagePicker();

//   // Controllers
//   final TextEditingController _toolNameController = TextEditingController();
//   final TextEditingController _brandController = TextEditingController();
//   final TextEditingController _modelNumberController = TextEditingController();
//   final TextEditingController _purchaseDateController = TextEditingController();
//   final TextEditingController _purchaseValueController =
//       TextEditingController();
//   final TextEditingController _remarksController = TextEditingController();

//   // Warranty controllers (added from RegisterTool)
//   final TextEditingController _warrantyExpiresController =
//       TextEditingController();
//   final TextEditingController _serviceLocationController =
//       TextEditingController();
//   final TextEditingController _warrantyPolicyController =
//       TextEditingController();

//   String? _selectedCategory;
//   String? _selectedConditionalStatus;
//   String? _selectedSearchRoom;

//   final List<String> _categories = [
//     'Carpentry',
//     'Tiling',
//     'Electrical',
//     'Plumbing',
//     'False ceiling',
//     'Painting',
//     'Finishing',
//     'Measurement',
//     'Hand Tools',
//     'Power Tools',
//     'Safety',
//     'Cleaning',
//     'Other',
//   ];
//   final List<String> _conditionalStatuses = [
//     'New',
//     'Good',
//     'Repair',
//     'Damaged',
//     'Maintenance',
//   ];
//   final List<String> _searchRooms = [
//     'Central Site Store',
//     'Warehouse A',
//     'Shop Floor C',
//   ];

//   @override
//   void initState() {
//     super.initState();
//     _loadToolDetails();
//   }

//   @override
//   void dispose() {
//     _toolNameController.dispose();
//     _brandController.dispose();
//     _modelNumberController.dispose();
//     _purchaseDateController.dispose();
//     _purchaseValueController.dispose();
//     _remarksController.dispose();
//     _warrantyExpiresController.dispose();
//     _serviceLocationController.dispose();
//     _warrantyPolicyController.dispose();
//     super.dispose();
//   }

//   Future<void> _loadToolDetails() async {
//     setState(() => _isLoading = true);
//     try {
//       final response = await ToolMasterService.getTool(widget.toolId);
//       if (response['ok'] == true && response['data'] != null) {
//         setState(() {
//           _toolData = response['data'];
//           _populateControllers();
//         });
//         await _loadToolHistory();
//       } else {
//         ToastHelper.showError('Failed to load tool details');
//       }
//     } catch (e) {
//       ToastHelper.showError('Failed to load tool details');
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }

//   Future<void> _loadToolHistory() async {
//     try {
//       final response = await ToolMasterService.getToolHistory(
//         toolId: widget.toolId,
//         organizationId: _toolData?['organizationId'] ?? '',
//       );
//       if (response['ok'] == true && response['data'] != null) {
//         setState(() {
//           _toolHistory = List<Map<String, dynamic>>.from(
//             response['data'] ?? [],
//           );
//         });
//       }
//     } catch (e) {
//       debugPrint('Failed to load tool history: $e');
//     }
//   }

//   void _populateControllers() {
//     if (_toolData == null) return;
//     _toolNameController.text = _toolData!['toolName'] ?? '';
//     _brandController.text = _toolData!['brand'] ?? '';
//     _modelNumberController.text = _toolData!['modelNumber'] ?? '';
//     _purchaseDateController.text = _toolData!['purchaseDate'] != null
//         ? DateFormat(
//             'dd-MM-yyyy',
//           ).format(DateTime.parse(_toolData!['purchaseDate']))
//         : '';
//     _purchaseValueController.text =
//         _toolData!['purchaseValue']?.toString() ?? '';
//     _remarksController.text = _toolData!['remarks'] ?? '';

//     // Warranty fields
//     _warrantyExpiresController.text = _toolData!['warrantyExpires'] != null
//         ? DateFormat(
//             'dd-MM-yyyy',
//           ).format(DateTime.parse(_toolData!['warrantyExpires']))
//         : '';
//     _serviceLocationController.text = _toolData!['serviceLocation'] ?? '';
//     _warrantyPolicyController.text = _toolData!['warrantyPolicy'] ?? '';

//     final fetchedCategory = _toolData!['toolCategory'] as String?;
//     _selectedCategory = _categories.contains(fetchedCategory)
//         ? fetchedCategory
//         : null;

//     final fetchedCondition = _toolData!['conditionStatus'] as String?;
//     _selectedConditionalStatus = _conditionalStatuses.contains(fetchedCondition)
//         ? fetchedCondition
//         : null;

//     final fetchedRoom = _toolData!['toolRoomId']?['toolRoomName'] as String?;
//     _selectedSearchRoom = _searchRooms.contains(fetchedRoom)
//         ? fetchedRoom
//         : null;
//   }

//   Future<void> _updateToolDetails() async {
//     setState(() => _isSaving = true);
//     try {
//       final response = await ToolMasterService.updateToolContent(
//         id: widget.toolId,
//         toolName: _toolNameController.text,
//         brand: _brandController.text,
//         modelNumber: _modelNumberController.text,
//         purchaseDate: _purchaseDateController.text.isNotEmpty
//             ? DateFormat('yyyy-MM-dd').format(
//                 DateFormat('dd-MM-yyyy').parse(_purchaseDateController.text),
//               )
//             : null,
//         purchaseValue: double.tryParse(_purchaseValueController.text),
//         remarks: _remarksController.text,
//         toolCategory: _selectedCategory,
//         conditionStatus: _selectedConditionalStatus,
//         toolRoomId: _getToolRoomId(),
//       );
//       if (response['ok'] == true) {
//         ToastHelper.showSuccess('Tool details updated successfully');
//         setState(() => _isEditing = false);
//         _loadToolDetails();
//       } else {
//         ToastHelper.showError(
//           response['message'] ?? 'Failed to update tool details',
//         );
//       }
//     } catch (e) {
//       ToastHelper.showError('Failed to update tool details');
//     } finally {
//       setState(() => _isSaving = false);
//     }
//   }

//   String? _getToolRoomId() {
//     if (_selectedSearchRoom == null) return null;
//     if (_toolData?['toolRoomId']?['toolRoomName'] == _selectedSearchRoom) {
//       return _toolData?['toolRoomId']?['_id'];
//     }
//     return null;
//   }

//   Future<void> _uploadImages() async {
//     try {
//       final List<XFile> images = await _picker.pickMultiImage();
//       if (images.isEmpty) return;
//       setState(() => _isUploadingImages = true);
//       final List<String> filePaths = images.map((img) => img.path).toList();
//       final response = await ToolMasterService.updateToolImages(
//         id: widget.toolId,
//         filePaths: filePaths,
//       );
//       if (response['ok'] == true) {
//         ToastHelper.showSuccess('Images uploaded successfully');
//         _loadToolDetails();
//       } else {
//         ToastHelper.showError(response['message'] ?? 'Failed to upload images');
//       }
//     } catch (e) {
//       ToastHelper.showError('Failed to upload images');
//     } finally {
//       setState(() => _isUploadingImages = false);
//     }
//   }

//   Future<DateTime?> _pickDate() => showDatePicker(
//     context: context,
//     initialDate: DateTime.now(),
//     firstDate: DateTime(2000),
//     lastDate: DateTime(2101),
//     builder: (context, child) => Theme(
//       data: Theme.of(context).copyWith(
//         colorScheme: ColorScheme.light(
//           primary: AppColors.accentBlue,
//           onSurface: AppColors.textPrimary,
//         ),
//       ),
//       child: child!,
//     ),
//   );

//   Color _getStatusColor(String? status) {
//     switch (status?.toLowerCase()) {
//       case 'good':
//       case 'new':
//         return const Color(0xFF10B981);
//       case 'damaged':
//         return const Color(0xFFEF4444);
//       case 'maintenance':
//       case 'repair':
//         return const Color(0xFFF59E0B);
//       default:
//         return const Color(0xFF10B981);
//     }
//   }

//   IconData _getStatusIcon(String? status) {
//     switch (status?.toLowerCase()) {
//       case 'good':
//       case 'new':
//         return Icons.check_circle_outline;
//       case 'damaged':
//         return Icons.cancel_outlined;
//       case 'maintenance':
//       case 'repair':
//         return Icons.build_circle_outlined;
//       default:
//         return Icons.check_circle_outline;
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.bgItem,
//       appBar: _buildAppBar(),
//       body: _isLoading
//           ? const Center(
//               child: CircularProgressIndicator(color: AppColors.accentBlue),
//             )
//           : _toolData == null
//           ? const Center(
//               child: Text(
//                 'No tool data available',
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   color: AppColors.textMuted,
//                 ),
//               ),
//             )
//           : SingleChildScrollView(
//               padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   // ── Status chips row ──────────────────────────────
//                   _buildStatusChipsRow(),
//                   const SizedBox(height: 20),

//                   // ── Identity & Brand ──────────────────────────────
//                   _sectionHeader('IDENTITY & BRAND', Icons.info_outline),
//                   const SizedBox(height: 12),
//                   _card(_buildIdentitySection()),
//                   const SizedBox(height: 20),

//                   // ── Procurement ───────────────────────────────────
//                   _sectionHeader('PROCUREMENT', Icons.receipt_long_outlined),
//                   const SizedBox(height: 12),
//                   _card(_buildProcurementSection()),
//                   const SizedBox(height: 20),

//                   // ── Notes & Remarks ───────────────────────────────
//                   _sectionHeader('NOTES & REMARKS', Icons.note_outlined),
//                   const SizedBox(height: 12),
//                   _card(
//                     _buildTextField(
//                       controller: _remarksController,
//                       label: 'Remarks & Maintenance Notes',
//                       hint:
//                           'Describe current condition or missing accessories...',
//                       icon: Icons.note_outlined,
//                       maxLines: 4,
//                       readOnly: !_isEditing,
//                     ),
//                   ),
//                   const SizedBox(height: 20),

//                   // ── Warranty & Service ────────────────────────────
//                   _sectionHeader('WARRANTY & SERVICE', Icons.verified_outlined),
//                   const SizedBox(height: 12),
//                   _card(_buildWarrantySection()),
//                   const SizedBox(height: 20),

//                   // ── Gallery ───────────────────────────────────────
//                   _sectionHeader('GALLERY', Icons.photo_library_outlined),
//                   const SizedBox(height: 12),
//                   _card(_buildGallerySection()),
//                   const SizedBox(height: 20),

//                   // ── Add New Photos ────────────────────────────────
//                   _sectionHeader(
//                     'ADD NEW PHOTOS',
//                     Icons.add_photo_alternate_outlined,
//                   ),
//                   const SizedBox(height: 12),
//                   _buildAddNewPhotosSection(),
//                   const SizedBox(height: 20),

//                   // ── Tool Log History ──────────────────────────────
//                   _sectionHeader('TOOL LOG HISTORY', Icons.history_outlined),
//                   const SizedBox(height: 12),
//                   _buildToolLogHistorySection(),
//                   const SizedBox(height: 32),
//                 ],
//               ),
//             ),
//     );
//   }

//   // ── AppBar ─────────────────────────────────────────────────────────────────

//   AppBar _buildAppBar() {
//     return AppBar(
//       backgroundColor: AppColors.bgItem,
//       elevation: 0,
//       titleSpacing: 0,
//       leading: IconButton(
//         icon: const Icon(Icons.arrow_back, color: AppColors.textSecond),
//         onPressed: () => Navigator.pop(context),
//       ),
//       title: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           const Text(
//             'Tool Details',
//             style: TextStyle(
//               fontFamily: 'Poppins',
//               fontSize: 17,
//               fontWeight: FontWeight.w600,
//               color: AppColors.textPrimary,
//             ),
//           ),
//           ShaderMask(
//             shaderCallback: (b) => AppColors.gradient.createShader(b),
//             child: Text(
//               _toolData?['toolCode'] ?? 'Loading...',
//               style: const TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: 11,
//                 color: Colors.white,
//                 fontWeight: FontWeight.w400,
//               ),
//             ),
//           ),
//         ],
//       ),
//       actions: [
//         Padding(
//           padding: const EdgeInsets.only(right: 14),
//           child: GestureDetector(
//             onTap: _isEditing
//                 ? (_isSaving ? null : _updateToolDetails)
//                 : () => setState(() => _isEditing = true),
//             child: Container(
//               padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
//               decoration: BoxDecoration(
//                 gradient: (_isSaving) ? null : AppColors.gradient,
//                 color: _isSaving ? AppColors.textMuted.withOpacity(0.15) : null,
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               child: Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   if (_isSaving)
//                     const SizedBox(
//                       width: 13,
//                       height: 13,
//                       child: CircularProgressIndicator(
//                         strokeWidth: 2,
//                         color: AppColors.textMuted,
//                       ),
//                     )
//                   else
//                     Icon(
//                       _isEditing ? Icons.save_outlined : Icons.edit_outlined,
//                       color: Colors.white,
//                       size: 14,
//                     ),
//                   const SizedBox(width: 5),
//                   Text(
//                     _isSaving
//                         ? 'Saving...'
//                         : _isEditing
//                         ? 'Save'
//                         : 'Edit',
//                     style: TextStyle(
//                       fontFamily: 'Poppins',
//                       fontSize: 12,
//                       fontWeight: FontWeight.w600,
//                       color: _isSaving ? AppColors.textMuted : Colors.white,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   // ── Status chips row ───────────────────────────────────────────────────────

//   Widget _buildStatusChipsRow() {
//     final availStatus = _toolData?['availabilityStatus'] ?? 'Available';
//     final condStatus = _toolData?['conditionStatus'] ?? 'Good';

//     return Row(
//       children: [
//         Expanded(
//           child: _statusChip(
//             label: 'AVAILABILITY',
//             value: availStatus,
//             color: _getStatusColor(availStatus),
//             icon: _getStatusIcon(availStatus),
//           ),
//         ),
//         const SizedBox(width: 10),
//         Expanded(
//           child: _statusChip(
//             label: 'CONDITION',
//             value: condStatus,
//             color: _getStatusColor(condStatus),
//             icon: _getStatusIcon(condStatus),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _statusChip({
//     required String label,
//     required String value,
//     required Color color,
//     required IconData icon,
//   }) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: color.withOpacity(0.25)),
//         boxShadow: [
//           BoxShadow(
//             color: color.withOpacity(0.08),
//             blurRadius: 8,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(6),
//             decoration: BoxDecoration(
//               color: color.withOpacity(0.12),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Icon(icon, color: color, size: 14),
//           ),
//           const SizedBox(width: 8),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   label,
//                   style: TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: 9,
//                     fontWeight: FontWeight.w700,
//                     letterSpacing: 0.6,
//                     color: AppColors.textMuted,
//                   ),
//                 ),
//                 Text(
//                   value,
//                   style: TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: 12,
//                     fontWeight: FontWeight.w600,
//                     color: color,
//                   ),
//                   overflow: TextOverflow.ellipsis,
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ── Section helpers ────────────────────────────────────────────────────────

//   Widget _sectionHeader(String title, IconData icon) => Row(
//     children: [
//       Container(
//         width: 30,
//         height: 30,
//         decoration: BoxDecoration(
//           gradient: AppColors.gradient,
//           borderRadius: BorderRadius.circular(8),
//         ),
//         child: Icon(icon, color: Colors.white, size: 15),
//       ),
//       const SizedBox(width: 10),
//       Text(
//         title,
//         style: const TextStyle(
//           fontFamily: 'Poppins',
//           fontSize: 12,
//           fontWeight: FontWeight.w700,
//           letterSpacing: 0.8,
//           color: AppColors.textPrimary,
//         ),
//       ),
//       const SizedBox(width: 12),
//       Expanded(
//         child: Container(height: 1, color: Colors.black.withOpacity(0.06)),
//       ),
//     ],
//   );

//   Widget _card(Widget child) => Container(
//     padding: const EdgeInsets.all(16),
//     decoration: BoxDecoration(
//       color: Colors.white,
//       borderRadius: BorderRadius.circular(16),
//       boxShadow: [
//         BoxShadow(
//           color: Colors.black.withOpacity(0.04),
//           blurRadius: 8,
//           offset: const Offset(0, 2),
//         ),
//       ],
//     ),
//     child: child,
//   );

//   // ── Identity section ───────────────────────────────────────────────────────

//   Widget _buildIdentitySection() => Column(
//     children: [
//       _buildTextField(
//         controller: _toolNameController,
//         label: 'Tool Name',
//         hint: 'e.g., Bosch Hammer Drill',
//         icon: Icons.build_outlined,
//         readOnly: !_isEditing,
//       ),
//       const SizedBox(height: 14),
//       _buildDropdown(
//         value: _selectedCategory,
//         label: 'Category',
//         hint: 'Select category',
//         items: _categories,
//         onChanged: (v) => setState(() => _selectedCategory = v),
//         icon: Icons.category_outlined,
//         readOnly: !_isEditing,
//       ),
//       const SizedBox(height: 14),
//       _buildTextField(
//         controller: _brandController,
//         label: 'Brand',
//         hint: 'Enter brand name',
//         icon: Icons.business_outlined,
//         readOnly: !_isEditing,
//       ),
//       const SizedBox(height: 14),
//       _buildTextField(
//         controller: _modelNumberController,
//         label: 'Model Number',
//         hint: 'Required for issue',
//         icon: Icons.confirmation_number_outlined,
//         readOnly: !_isEditing,
//       ),
//       const SizedBox(height: 14),
//       _buildDropdown(
//         value: _selectedConditionalStatus,
//         label: 'Condition Status',
//         hint: 'Select status',
//         items: _conditionalStatuses,
//         onChanged: (v) => setState(() => _selectedConditionalStatus = v),
//         icon: Icons.info_outline,
//         readOnly: !_isEditing,
//       ),
//       const SizedBox(height: 14),
//       _buildDropdown(
//         value: _selectedSearchRoom,
//         label: 'Storage Location',
//         hint: 'Select location',
//         items: _searchRooms,
//         onChanged: (v) => setState(() => _selectedSearchRoom = v),
//         icon: Icons.location_on_outlined,
//         readOnly: !_isEditing,
//       ),
//     ],
//   );

//   // ── Procurement section ────────────────────────────────────────────────────

//   Widget _buildProcurementSection() => Column(
//     children: [
//       _buildTextField(
//         controller: _purchaseDateController,
//         label: 'Purchase Date',
//         hint: 'dd-mm-yyyy',
//         icon: Icons.event_outlined,
//         suffixIcon: Icons.calendar_today_outlined,
//         readOnly: true,
//         onTap: _isEditing
//             ? () async {
//                 final d = await _pickDate();
//                 if (d != null) {
//                   setState(
//                     () => _purchaseDateController.text = DateFormat(
//                       'dd-MM-yyyy',
//                     ).format(d),
//                   );
//                 }
//               }
//             : null,
//       ),
//       const SizedBox(height: 14),
//       _buildTextField(
//         controller: _purchaseValueController,
//         label: 'Purchase Value (₹)',
//         hint: 'Enter purchase amount',
//         icon: Icons.currency_rupee_outlined,
//         keyboardType: TextInputType.number,
//         readOnly: !_isEditing,
//       ),
//     ],
//   );

//   // ── Warranty section ───────────────────────────────────────────────────────

//   Widget _buildWarrantySection() => Column(
//     children: [
//       Row(
//         children: [
//           Expanded(
//             child: _buildTextField(
//               controller: _warrantyExpiresController,
//               label: 'Warranty Expires',
//               hint: 'dd-mm-yyyy',
//               icon: Icons.event_outlined,
//               suffixIcon: Icons.calendar_today_outlined,
//               readOnly: true,
//               onTap: _isEditing
//                   ? () async {
//                       final d = await _pickDate();
//                       if (d != null) {
//                         setState(
//                           () => _warrantyExpiresController.text = DateFormat(
//                             'dd-MM-yyyy',
//                           ).format(d),
//                         );
//                       }
//                     }
//                   : null,
//             ),
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: _buildTextField(
//               controller: _serviceLocationController,
//               label: 'Service Center',
//               hint: 'e.g. Authorized Bosch Center',
//               icon: Icons.location_on_outlined,
//               readOnly: !_isEditing,
//             ),
//           ),
//         ],
//       ),
//       const SizedBox(height: 14),
//       _buildTextField(
//         controller: _warrantyPolicyController,
//         label: 'Warranty Policy Details',
//         hint: 'e.g. 1 Year limited warranty on motor',
//         icon: Icons.shield_outlined,
//         maxLines: 3,
//         readOnly: !_isEditing,
//       ),
//     ],
//   );

//   // ── Gallery section ────────────────────────────────────────────────────────

//   Widget _buildGallerySection() {
//     final List<Map<String, dynamic>> images = _toolData?['toolImages'] != null
//         ? List<Map<String, dynamic>>.from(_toolData!['toolImages'])
//         : [];

//     if (images.isEmpty) {
//       return SizedBox(
//         height: 100,
//         child: Center(
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Icon(
//                 Icons.photo_library_outlined,
//                 size: 36,
//                 color: AppColors.textMuted,
//               ),
//               const SizedBox(height: 6),
//               const Text(
//                 'No images available',
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: 12,
//                   color: AppColors.textMuted,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       );
//     }

//     return GridView.builder(
//       shrinkWrap: true,
//       physics: const NeverScrollableScrollPhysics(),
//       gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//         crossAxisCount: 3,
//         crossAxisSpacing: 10,
//         mainAxisSpacing: 10,
//         childAspectRatio: 1,
//       ),
//       itemCount: images.length,
//       itemBuilder: (context, index) {
//         final image = images[index];
//         return GestureDetector(
//           onTap: () => _showFullScreenGallery(context, images, index),
//           child: ClipRRect(
//             borderRadius: BorderRadius.circular(10),
//             child: Image.network(
//               image['url'] ?? '',
//               fit: BoxFit.cover,
//               errorBuilder: (_, __, ___) => Container(
//                 color: AppColors.bgItem,
//                 child: const Icon(
//                   Icons.broken_image,
//                   color: AppColors.textMuted,
//                 ),
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }

//   void _showFullScreenGallery(
//     BuildContext context,
//     List<Map<String, dynamic>> images,
//     int initialIndex,
//   ) {
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (context) =>
//             _FullScreenGallery(images: images, initialIndex: initialIndex),
//       ),
//     );
//   }

//   // ── Add photos section ─────────────────────────────────────────────────────

//   Widget _buildAddNewPhotosSection() {
//     return GestureDetector(
//       onTap: _isUploadingImages ? null : _uploadImages,
//       child: Container(
//         padding: const EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(16),
//           border: Border.all(
//             color: _isUploadingImages
//                 ? AppColors.borderColor.withOpacity(0.2)
//                 : AppColors.accentBlue.withOpacity(0.25),
//             width: 1.5,
//           ),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.04),
//               blurRadius: 8,
//               offset: const Offset(0, 2),
//             ),
//           ],
//         ),
//         child: _isUploadingImages
//             ? const SizedBox(
//                 height: 80,
//                 child: Center(
//                   child: Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       CircularProgressIndicator(color: AppColors.accentBlue),
//                       SizedBox(height: 8),
//                       Text(
//                         'Uploading images...',
//                         style: TextStyle(
//                           fontFamily: 'Poppins',
//                           fontSize: 12,
//                           color: AppColors.textMuted,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               )
//             : Column(
//                 children: [
//                   Container(
//                     width: 52,
//                     height: 52,
//                     decoration: BoxDecoration(
//                       gradient: AppColors.gradient,
//                       borderRadius: BorderRadius.circular(14),
//                     ),
//                     child: const Icon(
//                       Icons.add_photo_alternate_outlined,
//                       color: Colors.white,
//                       size: 24,
//                     ),
//                   ),
//                   const SizedBox(height: 10),
//                   ShaderMask(
//                     shaderCallback: (b) => AppColors.gradient.createShader(b),
//                     child: const Text(
//                       'TAP TO UPLOAD TOOL IMAGES',
//                       style: TextStyle(
//                         fontFamily: 'Poppins',
//                         fontSize: 12,
//                         fontWeight: FontWeight.w700,
//                         color: Colors.white,
//                         letterSpacing: 0.4,
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 4),
//                   const Text(
//                     'Select multiple images from gallery',
//                     style: TextStyle(
//                       fontFamily: 'Poppins',
//                       fontSize: 11,
//                       color: AppColors.textMuted,
//                     ),
//                   ),
//                 ],
//               ),
//       ),
//     );
//   }

//   // ── Tool Log History ───────────────────────────────────────────────────────

//   Widget _buildToolLogHistorySection() {
//     if (_toolHistory.isEmpty) {
//       return Container(
//         padding: const EdgeInsets.symmetric(vertical: 28),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(14),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.03),
//               blurRadius: 6,
//               offset: const Offset(0, 2),
//             ),
//           ],
//         ),
//         child: const Center(
//           child: Column(
//             children: [
//               Icon(Icons.history, size: 32, color: AppColors.textMuted),
//               SizedBox(height: 8),
//               Text(
//                 'No history available',
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: 12,
//                   color: AppColors.textMuted,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       );
//     }

//     return ListView.builder(
//       shrinkWrap: true,
//       physics: const NeverScrollableScrollPhysics(),
//       itemCount: _toolHistory.length,
//       itemBuilder: (context, index) {
//         final log = _toolHistory[index];
//         final bool isIssue = log['eventType'] == 'ISSUE';
//         final Color eventColor = isIssue
//             ? const Color(0xFF10B981)
//             : const Color(0xFFF59E0B);
//         final DateTime date = DateTime.parse(log['date']);
//         final String formattedDate = DateFormat('dd-MM-yyyy').format(date);
//         final String formattedTime = DateFormat('hh:mm a').format(date);

//         return Padding(
//           padding: const EdgeInsets.only(bottom: 10),
//           child: Row(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // Timeline dot + line
//               Column(
//                 children: [
//                   Container(
//                     padding: const EdgeInsets.all(7),
//                     decoration: BoxDecoration(
//                       color: eventColor,
//                       shape: BoxShape.circle,
//                     ),
//                     child: Icon(
//                       isIssue ? Icons.arrow_upward : Icons.arrow_downward,
//                       color: Colors.white,
//                       size: 12,
//                     ),
//                   ),
//                   if (index < _toolHistory.length - 1)
//                     Container(
//                       width: 2,
//                       height: 70,
//                       color: Colors.black.withOpacity(0.06),
//                     ),
//                 ],
//               ),
//               const SizedBox(width: 12),
//               Expanded(
//                 child: Container(
//                   padding: const EdgeInsets.all(14),
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.circular(12),
//                     border: Border.all(color: eventColor.withOpacity(0.15)),
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.black.withOpacity(0.03),
//                         blurRadius: 6,
//                         offset: const Offset(0, 2),
//                       ),
//                     ],
//                   ),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(
//                         children: [
//                           Container(
//                             padding: const EdgeInsets.symmetric(
//                               horizontal: 10,
//                               vertical: 4,
//                             ),
//                             decoration: BoxDecoration(
//                               color: eventColor.withOpacity(0.12),
//                               borderRadius: BorderRadius.circular(20),
//                             ),
//                             child: Text(
//                               log['eventType'] ?? '',
//                               style: TextStyle(
//                                 fontFamily: 'Poppins',
//                                 color: eventColor,
//                                 fontWeight: FontWeight.w600,
//                                 fontSize: 11,
//                               ),
//                             ),
//                           ),
//                           const Spacer(),
//                           Text(
//                             '$formattedDate  $formattedTime',
//                             style: const TextStyle(
//                               fontFamily: 'Poppins',
//                               fontSize: 10,
//                               color: AppColors.textMuted,
//                             ),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 10),
//                       _logRow(
//                         Icons.person_outline,
//                         'Worker',
//                         log['workerName'],
//                       ),
//                       _logRow(
//                         Icons.assignment_outlined,
//                         'Project',
//                         log['projectId'],
//                       ),
//                       _logRow(
//                         Icons.storage_outlined,
//                         'Storage',
//                         log['roomData'],
//                       ),
//                       _logRow(Icons.person, 'Staff', log['staffName']),
//                       if (log['status'] != null)
//                         _logRow(
//                           Icons.check_circle_outline,
//                           'Status',
//                           log['status'],
//                           textColor: _getStatusColor(log['status']),
//                         ),
//                       if (log['photos'] != null &&
//                           (log['photos'] as List).isNotEmpty)
//                         _logRow(
//                           Icons.image_outlined,
//                           'Photos',
//                           '${(log['photos'] as List).length} files',
//                         ),
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }

//   Widget _logRow(
//     IconData icon,
//     String label,
//     String? value, {
//     Color? textColor,
//   }) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 3),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Icon(icon, size: 14, color: AppColors.textMuted),
//           const SizedBox(width: 6),
//           Text(
//             '$label: ',
//             style: const TextStyle(
//               fontFamily: 'Poppins',
//               fontSize: 12,
//               fontWeight: FontWeight.w500,
//               color: AppColors.textSecond,
//             ),
//           ),
//           Expanded(
//             child: Text(
//               value ?? 'N/A',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: 12,
//                 color: textColor ?? AppColors.textPrimary,
//               ),
//               overflow: TextOverflow.ellipsis,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ── Field widgets ──────────────────────────────────────────────────────────

//   Widget _buildTextField({
//     required TextEditingController controller,
//     required String label,
//     required String hint,
//     bool readOnly = false,
//     TextInputType keyboardType = TextInputType.text,
//     int maxLines = 1,
//     IconData? icon,
//     IconData? suffixIcon,
//     VoidCallback? onTap,
//   }) => TextFormField(
//     controller: controller,
//     readOnly: readOnly,
//     keyboardType: keyboardType,
//     maxLines: maxLines,
//     onTap: onTap,
//     style: const TextStyle(
//       fontFamily: 'Poppins',
//       fontSize: 13,
//       color: AppColors.textPrimary,
//     ),
//     decoration: InputDecoration(
//       labelText: label,
//       hintText: hint,
//       labelStyle: const TextStyle(
//         fontFamily: 'Poppins',
//         fontSize: 13,
//         color: AppColors.textSecond,
//       ),
//       hintStyle: TextStyle(
//         fontFamily: 'Poppins',
//         fontSize: 12,
//         color: AppColors.textMuted.withOpacity(0.6),
//       ),
//       prefixIcon: icon != null
//           ? Icon(icon, color: AppColors.accentBlue, size: 18)
//           : null,
//       suffixIcon: suffixIcon != null
//           ? Icon(suffixIcon, color: AppColors.textMuted, size: 18)
//           : null,
//       filled: true,
//       fillColor: readOnly
//           ? AppColors.bgItem.withOpacity(0.7)
//           : AppColors.bgItem,
//       contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
//       border: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(10),
//         borderSide: BorderSide.none,
//       ),
//       enabledBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(10),
//         borderSide: BorderSide(color: AppColors.borderColor.withOpacity(0.2)),
//       ),
//       focusedBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(10),
//         borderSide: BorderSide(color: AppColors.accentBlue.withOpacity(0.5)),
//       ),
//     ),
//   );

//   Widget _buildDropdown<T>({
//     required T? value,
//     required String label,
//     required String hint,
//     required List<T> items,
//     required ValueChanged<T?> onChanged,
//     IconData? icon,
//     bool readOnly = false,
//   }) => DropdownButtonFormField<T>(
//     value: value,
//     isExpanded: true,
//     dropdownColor: Colors.white,
//     style: const TextStyle(
//       fontFamily: 'Poppins',
//       fontSize: 13,
//       color: AppColors.textPrimary,
//     ),
//     decoration: InputDecoration(
//       labelText: label,
//       hintText: hint,
//       labelStyle: const TextStyle(
//         fontFamily: 'Poppins',
//         fontSize: 13,
//         color: AppColors.textSecond,
//       ),
//       hintStyle: TextStyle(
//         fontFamily: 'Poppins',
//         fontSize: 12,
//         color: AppColors.textMuted.withOpacity(0.6),
//       ),
//       prefixIcon: icon != null
//           ? Icon(icon, color: AppColors.accentBlue, size: 18)
//           : null,
//       filled: true,
//       fillColor: readOnly
//           ? AppColors.bgItem.withOpacity(0.7)
//           : AppColors.bgItem,
//       contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
//       border: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(10),
//         borderSide: BorderSide.none,
//       ),
//       enabledBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(10),
//         borderSide: BorderSide(color: AppColors.borderColor.withOpacity(0.2)),
//       ),
//       focusedBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(10),
//         borderSide: BorderSide(color: AppColors.accentBlue.withOpacity(0.5)),
//       ),
//     ),
//     items: items
//         .map(
//           (item) => DropdownMenuItem<T>(
//             value: item,
//             child: Text(
//               item.toString(),
//               style: const TextStyle(fontFamily: 'Poppins', fontSize: 13),
//             ),
//           ),
//         )
//         .toList(),
//     onChanged: readOnly ? null : onChanged,
//   );
// }

// // ── Full-screen gallery ────────────────────────────────────────────────────────

// class _FullScreenGallery extends StatefulWidget {
//   final List<Map<String, dynamic>> images;
//   final int initialIndex;

//   const _FullScreenGallery({required this.images, required this.initialIndex});

//   @override
//   State<_FullScreenGallery> createState() => _FullScreenGalleryState();
// }

// class _FullScreenGalleryState extends State<_FullScreenGallery> {
//   late PageController _pageController;
//   late int _currentIndex;

//   @override
//   void initState() {
//     super.initState();
//     _currentIndex = widget.initialIndex;
//     _pageController = PageController(initialPage: widget.initialIndex);
//   }

//   @override
//   void dispose() {
//     _pageController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.black,
//       appBar: AppBar(
//         backgroundColor: Colors.black,
//         iconTheme: const IconThemeData(color: Colors.white),
//         title: Text(
//           '${_currentIndex + 1} of ${widget.images.length}',
//           style: const TextStyle(
//             fontFamily: 'Poppins',
//             color: Colors.white,
//             fontSize: 14,
//           ),
//         ),
//         elevation: 0,
//       ),
//       body: PageView.builder(
//         controller: _pageController,
//         onPageChanged: (index) => setState(() => _currentIndex = index),
//         itemCount: widget.images.length,
//         itemBuilder: (context, index) {
//           final image = widget.images[index];
//           return InteractiveViewer(
//             child: Center(
//               child: Image.network(
//                 image['url'] ?? '',
//                 fit: BoxFit.contain,
//                 errorBuilder: (_, __, ___) => const Center(
//                   child: Icon(
//                     Icons.broken_image,
//                     color: Colors.white,
//                     size: 64,
//                   ),
//                 ),
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }
// }
// import 'package:flutter/material.dart';
// import 'package:vertical_living/services/tools/tool_master_service.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'package:vertical_living/theme/app_colors.dart';
// import 'package:intl/intl.dart';
// import 'package:image_picker/image_picker.dart';
// import 'dart:io';

// class ToolDetailsPage extends StatefulWidget {
//   final String toolId;
//   const ToolDetailsPage({super.key, required this.toolId});

//   @override
//   State<ToolDetailsPage> createState() => _ToolDetailsPageState();
// }

// class _ToolDetailsPageState extends State<ToolDetailsPage> {
//   Map<String, dynamic>? _toolData;
//   List<Map<String, dynamic>> _toolHistory = [];
//   bool _isLoading = true;
//   bool _isEditing = false;
//   bool _isSaving = false;
//   bool _isUploadingImages = false;
//   final ImagePicker _picker = ImagePicker();

//   // ── Controllers ────────────────────────────────────────────────────────────
//   final _toolNameCtrl = TextEditingController();
//   final _brandCtrl = TextEditingController();
//   final _modelCtrl = TextEditingController();
//   final _purchaseDateCtrl = TextEditingController();
//   final _purchaseValCtrl = TextEditingController();
//   final _remarksCtrl = TextEditingController();
//   // Warranty
//   final _warrantyDateCtrl = TextEditingController();
//   final _serviceLocCtrl = TextEditingController();
//   final _warrantyDurCtrl = TextEditingController();
//   final _warrantyDetCtrl = TextEditingController();

//   String? _selectedCategory;
//   String? _selectedCondition;
//   String? _selectedRoom;

//   final _categories = [
//     'Carpentry',
//     'Tiling',
//     'Electrical',
//     'Plumbing',
//     'False ceiling',
//     'Painting',
//     'Finishing',
//     'Measurement',
//     'Hand Tools',
//     'Power Tools',
//     'Safety',
//     'Cleaning',
//     'Other',
//   ];
//   final _conditions = ['New', 'Good', 'Repair', 'Damaged', 'Maintenance'];
//   final _rooms = ['Central Site Store', 'Warehouse A', 'Shop Floor C'];

//   // ── Lifecycle ──────────────────────────────────────────────────────────────

//   @override
//   void initState() {
//     super.initState();
//     _load();
//   }

//   @override
//   void dispose() {
//     for (final c in [
//       _toolNameCtrl,
//       _brandCtrl,
//       _modelCtrl,
//       _purchaseDateCtrl,
//       _purchaseValCtrl,
//       _remarksCtrl,
//       _warrantyDateCtrl,
//       _serviceLocCtrl,
//       _warrantyDurCtrl,
//       _warrantyDetCtrl,
//     ]) {
//       c.dispose();
//     }
//     super.dispose();
//   }

//   // ── Data ───────────────────────────────────────────────────────────────────

//   Future<void> _load() async {
//     setState(() => _isLoading = true);
//     try {
//       final res = await ToolMasterService.getTool(widget.toolId);
//       if (res['ok'] == true && res['data'] != null) {
//         setState(() {
//           _toolData = res['data'];
//           _populate();
//         });
//         await _loadHistory();
//       } else {
//         ToastHelper.showError('Failed to load tool details');
//       }
//     } catch (_) {
//       ToastHelper.showError('Failed to load tool details');
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }

//   Future<void> _loadHistory() async {
//     try {
//       final res = await ToolMasterService.getToolHistory(
//         toolId: widget.toolId,
//         organizationId: _toolData?['organizationId'] ?? '',
//       );
//       if (res['ok'] == true && res['data'] != null) {
//         setState(
//           () =>
//               _toolHistory = List<Map<String, dynamic>>.from(res['data'] ?? []),
//         );
//       }
//     } catch (e) {
//       debugPrint('History error: $e');
//     }
//   }

//   void _populate() {
//     if (_toolData == null) return;
//     final d = _toolData!;
//     _toolNameCtrl.text = d['toolName'] ?? '';
//     _brandCtrl.text = d['brand'] ?? '';
//     _modelCtrl.text = d['modelNumber'] ?? '';
//     _purchaseValCtrl.text = d['purchaseValue']?.toString() ?? '';
//     _remarksCtrl.text = d['remarks'] ?? '';
//     _purchaseDateCtrl.text = _isoToDisp(d['purchaseDate']);
//     _warrantyDateCtrl.text = _isoToDisp(d['warrantyDate']);
//     _serviceLocCtrl.text = d['serviceLocation'] ?? '';
//     _warrantyDurCtrl.text = d['warrantyDuration'] ?? '';
//     _warrantyDetCtrl.text = d['warrantyDetails'] ?? '';

//     final cat = d['toolCategory'] as String?;
//     final cond = d['conditionStatus'] as String?;
//     final room = d['toolRoomId']?['toolRoomName'] as String?;
//     _selectedCategory = _categories.contains(cat) ? cat : null;
//     _selectedCondition = _conditions.contains(cond) ? cond : null;
//     _selectedRoom = _rooms.contains(room) ? room : null;
//   }

//   String _isoToDisp(dynamic raw) {
//     if (raw == null || raw.toString().isEmpty) return '';
//     try {
//       return DateFormat('dd-MM-yyyy').format(DateTime.parse(raw.toString()));
//     } catch (_) {
//       return '';
//     }
//   }

//   String _dispToIso(String d) {
//     if (d.isEmpty) return '';
//     try {
//       return DateFormat('yyyy-MM-dd').format(DateFormat('dd-MM-yyyy').parse(d));
//     } catch (_) {
//       return '';
//     }
//   }

//   // ── Save ───────────────────────────────────────────────────────────────────

//   Future<void> _save() async {
//     setState(() => _isSaving = true);
//     try {
//       String? _roomId;

//       final roomData = _toolData?['toolRoomId'];

//       if (_selectedRoom != null &&
//           roomData != null &&
//           roomData['toolRoomName'] == _selectedRoom) {
//         _roomId = roomData['_id'];
//       }
//       print({
//         "warrantyDate": _warrantyDateCtrl.text,
//         "serviceLocation": _serviceLocCtrl.text,
//         "warrantyDuration": _warrantyDurCtrl.text,
//         "warrantyDetails": _warrantyDetCtrl.text,
//       });
//       final res = await ToolMasterService.updateToolContent(
//         id: widget.toolId,
//         toolName: _toolNameCtrl.text.trim().isNotEmpty
//             ? _toolNameCtrl.text.trim()
//             : null,
//         brand: _brandCtrl.text.trim().isNotEmpty
//             ? _brandCtrl.text.trim()
//             : null,
//         modelNumber: _modelCtrl.text.trim().isNotEmpty
//             ? _modelCtrl.text.trim()
//             : null,
//         purchaseDate: _purchaseDateCtrl.text.isNotEmpty
//             ? _dispToIso(_purchaseDateCtrl.text)
//             : null,
//         purchaseValue: double.tryParse(_purchaseValCtrl.text),
//         remarks: _remarksCtrl.text.trim().isNotEmpty
//             ? _remarksCtrl.text.trim()
//             : null,
//         toolCategory: _selectedCategory,
//         conditionStatus: _selectedCondition,
//         toolRoomId: _roomId,
//         // Warranty
//         warrantyDate: _warrantyDateCtrl.text.isNotEmpty
//             ? _dispToIso(_warrantyDateCtrl.text)
//             : null,
//         serviceLocation: _serviceLocCtrl.text.trim().isNotEmpty
//             ? _serviceLocCtrl.text.trim()
//             : null,
//         warrantyDuration: _warrantyDurCtrl.text.trim().isNotEmpty
//             ? _warrantyDurCtrl.text.trim()
//             : null,
//         warrantyDetails: _warrantyDetCtrl.text.trim().isNotEmpty
//             ? _warrantyDetCtrl.text.trim()
//             : null,
//       );

//       if (res['ok'] == true) {
//         ToastHelper.showSuccess('Tool details updated successfully');
//         setState(() => _isEditing = false);
//         _load();
//       } else {
//         ToastHelper.showError(
//           res['message'] ?? 'Failed to update tool details',
//         );
//       }
//     } //catch (_) {
//     //   ToastHelper.showError('Failed to update tool details');
//     // }
//     catch (e, s) {
//       print(e);
//       print(s);
//       ToastHelper.showError('Failed to update tool details');
//     } finally {
//       setState(() => _isSaving = false);
//     }
//   }

//   // ── Images ─────────────────────────────────────────────────────────────────

//   Future<void> _uploadImages() async {
//     try {
//       final imgs = await _picker.pickMultiImage();
//       if (imgs.isEmpty) return;
//       setState(() => _isUploadingImages = true);
//       final res = await ToolMasterService.updateToolImages(
//         id: widget.toolId,
//         filePaths: imgs.map((i) => i.path).toList(),
//       );
//       if (res['ok'] == true) {
//         ToastHelper.showSuccess('Images uploaded successfully');
//         _load();
//       } else {
//         ToastHelper.showError(res['message'] ?? 'Failed to upload images');
//       }
//     } catch (_) {
//       ToastHelper.showError('Failed to upload images');
//     } finally {
//       setState(() => _isUploadingImages = false);
//     }
//   }

//   Future<void> _pickDate(TextEditingController ctrl) async {
//     final d = await showDatePicker(
//       context: context,
//       initialDate: DateTime.now(),
//       firstDate: DateTime(2000),
//       lastDate: DateTime(2101),
//       builder: (ctx, child) => Theme(
//         data: Theme.of(ctx).copyWith(
//           colorScheme: ColorScheme.light(
//             primary: AppColors.accentBlue,
//             onSurface: AppColors.textPrimary,
//           ),
//         ),
//         child: child!,
//       ),
//     );
//     if (d != null)
//       setState(() => ctrl.text = DateFormat('dd-MM-yyyy').format(d));
//   }

//   // ── Status helpers ─────────────────────────────────────────────────────────

//   Color _statusColor(String? s) {
//     switch (s?.toLowerCase()) {
//       case 'good':
//       case 'new':
//         return const Color(0xFF10B981);
//       case 'damaged':
//         return const Color(0xFFEF4444);
//       case 'maintenance':
//       case 'repair':
//         return const Color(0xFFF59E0B);
//       default:
//         return const Color(0xFF10B981);
//     }
//   }

//   IconData _statusIcon(String? s) {
//     switch (s?.toLowerCase()) {
//       case 'damaged':
//         return Icons.cancel_outlined;
//       case 'maintenance':
//       case 'repair':
//         return Icons.build_circle_outlined;
//       default:
//         return Icons.check_circle_outline;
//     }
//   }

//   // ══════════════════════════════════════════════════════════════════════════
//   // BUILD
//   // ══════════════════════════════════════════════════════════════════════════

//   @override
//   Widget build(BuildContext context) => Scaffold(
//     backgroundColor: AppColors.bgItem,
//     appBar: _appBar(),
//     body: _isLoading
//         ? const Center(
//             child: CircularProgressIndicator(color: AppColors.accentBlue),
//           )
//         : _toolData == null
//         ? const Center(
//             child: Text(
//               'No tool data available',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 color: AppColors.textMuted,
//               ),
//             ),
//           )
//         : SingleChildScrollView(
//             padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 _statusChips(),
//                 const SizedBox(height: 20),
//                 _sec('IDENTITY & BRAND', Icons.info_outline),
//                 const SizedBox(height: 12),
//                 _card(_identitySection()),
//                 const SizedBox(height: 20),
//                 _sec('PROCUREMENT', Icons.receipt_long_outlined),
//                 const SizedBox(height: 12),
//                 _card(_procurementSection()),
//                 const SizedBox(height: 20),
//                 _sec('NOTES & REMARKS', Icons.note_outlined),
//                 const SizedBox(height: 12),
//                 _card(
//                   _field(
//                     ctrl: _remarksCtrl,
//                     label: 'Remarks & Maintenance Notes',
//                     hint: 'Describe condition or missing accessories...',
//                     icon: Icons.note_outlined,
//                     maxLines: 4,
//                     readOnly: !_isEditing,
//                   ),
//                 ),
//                 const SizedBox(height: 20),
//                 _sec('WARRANTY & SERVICE', Icons.verified_outlined),
//                 const SizedBox(height: 12),
//                 _card(_warrantySection()),
//                 const SizedBox(height: 20),
//                 _sec('GALLERY', Icons.photo_library_outlined),
//                 const SizedBox(height: 12),
//                 _card(_gallery()),
//                 const SizedBox(height: 20),
//                 _sec('ADD NEW PHOTOS', Icons.add_photo_alternate_outlined),
//                 const SizedBox(height: 12),
//                 _addPhotos(),
//                 const SizedBox(height: 20),
//                 _sec('TOOL LOG HISTORY', Icons.history_outlined),
//                 const SizedBox(height: 12),
//                 _logHistory(),
//                 const SizedBox(height: 32),
//               ],
//             ),
//           ),
//   );

//   // ── AppBar ─────────────────────────────────────────────────────────────────

//   AppBar _appBar() => AppBar(
//     backgroundColor: AppColors.bgItem,
//     elevation: 0,
//     titleSpacing: 0,
//     leading: IconButton(
//       icon: const Icon(Icons.arrow_back, color: AppColors.textSecond),
//       onPressed: () => Navigator.pop(context),
//     ),
//     title: Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         const Text(
//           'Tool Details',
//           style: TextStyle(
//             fontFamily: 'Poppins',
//             fontSize: 17,
//             fontWeight: FontWeight.w600,
//             color: AppColors.textPrimary,
//           ),
//         ),
//         ShaderMask(
//           shaderCallback: (b) => AppColors.gradient.createShader(b),
//           child: Text(
//             _toolData?['toolCode'] ?? 'Loading...',
//             style: const TextStyle(
//               fontFamily: 'Poppins',
//               fontSize: 11,
//               color: Colors.white,
//               fontWeight: FontWeight.w400,
//             ),
//           ),
//         ),
//       ],
//     ),
//     actions: [
//       if (_isEditing)
//         Padding(
//           padding: const EdgeInsets.only(right: 6),
//           child: GestureDetector(
//             onTap: _isSaving
//                 ? null
//                 : () {
//                     setState(() => _isEditing = false);
//                     _populate();
//                   },
//             child: Container(
//               padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
//               decoration: BoxDecoration(
//                 color: AppColors.textMuted.withOpacity(0.12),
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               child: const Text(
//                 'Cancel',
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: 12,
//                   fontWeight: FontWeight.w600,
//                   color: AppColors.textSecond,
//                 ),
//               ),
//             ),
//           ),
//         ),
//       Padding(
//         padding: const EdgeInsets.only(right: 14),
//         child: GestureDetector(
//           onTap: _isSaving
//               ? null
//               : (_isEditing ? _save : () => setState(() => _isEditing = true)),
//           child: Container(
//             padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
//             decoration: BoxDecoration(
//               gradient: _isSaving ? null : AppColors.gradient,
//               color: _isSaving ? AppColors.textMuted.withOpacity(0.15) : null,
//               borderRadius: BorderRadius.circular(20),
//             ),
//             child: Row(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 if (_isSaving)
//                   const SizedBox(
//                     width: 13,
//                     height: 13,
//                     child: CircularProgressIndicator(
//                       strokeWidth: 2,
//                       color: AppColors.textMuted,
//                     ),
//                   )
//                 else
//                   Icon(
//                     _isEditing ? Icons.save_outlined : Icons.edit_outlined,
//                     color: Colors.white,
//                     size: 14,
//                   ),
//                 const SizedBox(width: 5),
//                 Text(
//                   _isSaving
//                       ? 'Saving...'
//                       : _isEditing
//                       ? 'Save'
//                       : 'Edit',
//                   style: TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: 12,
//                     fontWeight: FontWeight.w600,
//                     color: _isSaving ? AppColors.textMuted : Colors.white,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     ],
//   );

//   // ── Status chips ───────────────────────────────────────────────────────────

//   Widget _statusChips() {
//     final avail = _toolData?['availabilityStatus'] ?? 'Available';
//     final cond = _toolData?['conditionStatus'] ?? 'Good';
//     return Row(
//       children: [
//         Expanded(child: _chip('AVAILABILITY', avail)),
//         const SizedBox(width: 10),
//         Expanded(child: _chip('CONDITION', cond)),
//       ],
//     );
//   }

//   Widget _chip(String label, String value) {
//     final color = _statusColor(value);
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: color.withOpacity(0.25)),
//         boxShadow: [
//           BoxShadow(
//             color: color.withOpacity(0.08),
//             blurRadius: 8,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(6),
//             decoration: BoxDecoration(
//               color: color.withOpacity(0.12),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Icon(_statusIcon(value), color: color, size: 14),
//           ),
//           const SizedBox(width: 8),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   label,
//                   style: const TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: 9,
//                     fontWeight: FontWeight.w700,
//                     letterSpacing: 0.6,
//                     color: AppColors.textMuted,
//                   ),
//                 ),
//                 Text(
//                   value,
//                   style: TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: 12,
//                     fontWeight: FontWeight.w600,
//                     color: color,
//                   ),
//                   overflow: TextOverflow.ellipsis,
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ── Section helpers ────────────────────────────────────────────────────────

//   Widget _sec(String title, IconData icon) => Row(
//     children: [
//       Container(
//         width: 30,
//         height: 30,
//         decoration: BoxDecoration(
//           gradient: AppColors.gradient,
//           borderRadius: BorderRadius.circular(8),
//         ),
//         child: Icon(icon, color: Colors.white, size: 15),
//       ),
//       const SizedBox(width: 10),
//       Text(
//         title,
//         style: const TextStyle(
//           fontFamily: 'Poppins',
//           fontSize: 12,
//           fontWeight: FontWeight.w700,
//           letterSpacing: 0.8,
//           color: AppColors.textPrimary,
//         ),
//       ),
//       const SizedBox(width: 12),
//       Expanded(
//         child: Container(height: 1, color: Colors.black.withOpacity(0.06)),
//       ),
//     ],
//   );

//   Widget _card(Widget child) => Container(
//     width: double.infinity,
//     padding: const EdgeInsets.all(16),
//     decoration: BoxDecoration(
//       color: Colors.white,
//       borderRadius: BorderRadius.circular(16),
//       boxShadow: [
//         BoxShadow(
//           color: Colors.black.withOpacity(0.04),
//           blurRadius: 8,
//           offset: const Offset(0, 2),
//         ),
//       ],
//     ),
//     child: child,
//   );

//   // ── Sections ───────────────────────────────────────────────────────────────

//   Widget _identitySection() => Column(
//     children: [
//       _field(
//         ctrl: _toolNameCtrl,
//         label: 'Tool Name',
//         hint: 'e.g., Bosch Hammer Drill',
//         icon: Icons.build_outlined,
//         readOnly: !_isEditing,
//       ),
//       const SizedBox(height: 14),
//       _drop(
//         value: _selectedCategory,
//         label: 'Category',
//         hint: 'Select category',
//         items: _categories,
//         onChanged: (v) => setState(() => _selectedCategory = v),
//         icon: Icons.category_outlined,
//         readOnly: !_isEditing,
//       ),
//       const SizedBox(height: 14),
//       _field(
//         ctrl: _brandCtrl,
//         label: 'Brand',
//         hint: 'Enter brand name',
//         icon: Icons.business_outlined,
//         readOnly: !_isEditing,
//       ),
//       const SizedBox(height: 14),
//       _field(
//         ctrl: _modelCtrl,
//         label: 'Model Number',
//         hint: 'Required for issue',
//         icon: Icons.confirmation_number_outlined,
//         readOnly: !_isEditing,
//       ),
//       const SizedBox(height: 14),
//       _drop(
//         value: _selectedCondition,
//         label: 'Condition Status',
//         hint: 'Select status',
//         items: _conditions,
//         onChanged: (v) => setState(() => _selectedCondition = v),
//         icon: Icons.info_outline,
//         readOnly: !_isEditing,
//       ),
//       const SizedBox(height: 14),
//       _drop(
//         value: _selectedRoom,
//         label: 'Storage Location',
//         hint: 'Select location',
//         items: _rooms,
//         onChanged: (v) => setState(() => _selectedRoom = v),
//         icon: Icons.location_on_outlined,
//         readOnly: !_isEditing,
//       ),
//     ],
//   );

//   Widget _procurementSection() => Column(
//     children: [
//       _field(
//         ctrl: _purchaseDateCtrl,
//         label: 'Purchase Date',
//         hint: 'dd-mm-yyyy',
//         icon: Icons.event_outlined,
//         suffixIcon: Icons.calendar_today_outlined,
//         readOnly: true,
//         onTap: _isEditing ? () => _pickDate(_purchaseDateCtrl) : null,
//       ),
//       const SizedBox(height: 14),
//       _field(
//         ctrl: _purchaseValCtrl,
//         label: 'Purchase Value (₹)',
//         hint: 'Enter purchase amount',
//         icon: Icons.currency_rupee_outlined,
//         keyboardType: TextInputType.number,
//         readOnly: !_isEditing,
//       ),
//     ],
//   );

//   Widget _warrantySection() => Column(
//     children: [
//       Row(
//         children: [
//           Expanded(
//             child: _field(
//               ctrl: _warrantyDateCtrl,
//               label: 'Warranty Expires',
//               hint: 'dd-mm-yyyy',
//               icon: Icons.event_outlined,
//               suffixIcon: Icons.calendar_today_outlined,
//               readOnly: true,
//               onTap: _isEditing ? () => _pickDate(_warrantyDateCtrl) : null,
//             ),
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: _field(
//               ctrl: _serviceLocCtrl,
//               label: 'Service Center',
//               hint: 'e.g. Bosch Service',
//               icon: Icons.location_on_outlined,
//               readOnly: !_isEditing,
//             ),
//           ),
//         ],
//       ),
//       const SizedBox(height: 14),
//       _field(
//         ctrl: _warrantyDurCtrl,
//         label: 'Warranty Duration',
//         hint: 'e.g. 1 Year, 6 Months',
//         icon: Icons.timelapse_outlined,
//         readOnly: !_isEditing,
//       ),
//       const SizedBox(height: 14),
//       _field(
//         ctrl: _warrantyDetCtrl,
//         label: 'Warranty Details',
//         hint: 'e.g. 1 Year limited warranty on motor',
//         icon: Icons.shield_outlined,
//         maxLines: 3,
//         readOnly: !_isEditing,
//       ),
//     ],
//   );

//   // ── Gallery ────────────────────────────────────────────────────────────────

//   Widget _gallery() {
//     final imgs = _toolData?['toolImages'] != null
//         ? List<Map<String, dynamic>>.from(_toolData!['toolImages'])
//         : <Map<String, dynamic>>[];
//     if (imgs.isEmpty) {
//       return const SizedBox(
//         height: 100,
//         child: Center(
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Icon(
//                 Icons.photo_library_outlined,
//                 size: 36,
//                 color: AppColors.textMuted,
//               ),
//               SizedBox(height: 6),
//               Text(
//                 'No images available',
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: 12,
//                   color: AppColors.textMuted,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       );
//     }
//     return GridView.builder(
//       shrinkWrap: true,
//       physics: const NeverScrollableScrollPhysics(),
//       gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//         crossAxisCount: 3,
//         crossAxisSpacing: 10,
//         mainAxisSpacing: 10,
//         childAspectRatio: 1,
//       ),
//       itemCount: imgs.length,
//       itemBuilder: (ctx, i) => GestureDetector(
//         onTap: () => Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (_) => _FullScreenGallery(images: imgs, initialIndex: i),
//           ),
//         ),
//         child: ClipRRect(
//           borderRadius: BorderRadius.circular(10),
//           child: Image.network(
//             imgs[i]['url'] ?? '',
//             fit: BoxFit.cover,
//             errorBuilder: (_, __, ___) => Container(
//               color: AppColors.bgItem,
//               child: const Icon(Icons.broken_image, color: AppColors.textMuted),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   // ── Add photos ─────────────────────────────────────────────────────────────

//   Widget _addPhotos() => GestureDetector(
//     onTap: _isUploadingImages ? null : _uploadImages,
//     child: Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(
//           color: _isUploadingImages
//               ? AppColors.borderColor.withOpacity(0.2)
//               : AppColors.accentBlue.withOpacity(0.25),
//           width: 1.5,
//         ),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.04),
//             blurRadius: 8,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: _isUploadingImages
//           ? const SizedBox(
//               height: 80,
//               child: Center(
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     CircularProgressIndicator(color: AppColors.accentBlue),
//                     SizedBox(height: 8),
//                     Text(
//                       'Uploading images...',
//                       style: TextStyle(
//                         fontFamily: 'Poppins',
//                         fontSize: 12,
//                         color: AppColors.textMuted,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             )
//           : Column(
//               children: [
//                 Container(
//                   width: 52,
//                   height: 52,
//                   decoration: BoxDecoration(
//                     gradient: AppColors.gradient,
//                     borderRadius: BorderRadius.circular(14),
//                   ),
//                   child: const Icon(
//                     Icons.add_photo_alternate_outlined,
//                     color: Colors.white,
//                     size: 24,
//                   ),
//                 ),
//                 const SizedBox(height: 10),
//                 ShaderMask(
//                   shaderCallback: (b) => AppColors.gradient.createShader(b),
//                   child: const Text(
//                     'TAP TO UPLOAD TOOL IMAGES',
//                     style: TextStyle(
//                       fontFamily: 'Poppins',
//                       fontSize: 12,
//                       fontWeight: FontWeight.w700,
//                       color: Colors.white,
//                       letterSpacing: 0.4,
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 const Text(
//                   'Select multiple images from gallery',
//                   style: TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: 11,
//                     color: AppColors.textMuted,
//                   ),
//                 ),
//               ],
//             ),
//     ),
//   );

//   // ── Log history ────────────────────────────────────────────────────────────

//   Widget _logHistory() {
//     if (_toolHistory.isEmpty) {
//       return Container(
//         padding: const EdgeInsets.symmetric(vertical: 28),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(14),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.03),
//               blurRadius: 6,
//               offset: const Offset(0, 2),
//             ),
//           ],
//         ),
//         child: const Center(
//           child: Column(
//             children: [
//               Icon(Icons.history, size: 32, color: AppColors.textMuted),
//               SizedBox(height: 8),
//               Text(
//                 'No history available',
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: 12,
//                   color: AppColors.textMuted,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       );
//     }
//     return ListView.builder(
//       shrinkWrap: true,
//       physics: const NeverScrollableScrollPhysics(),
//       itemCount: _toolHistory.length,
//       itemBuilder: (ctx, i) {
//         final log = _toolHistory[i];
//         final isIssue = log['eventType'] == 'ISSUE';
//         final color = isIssue
//             ? const Color(0xFF10B981)
//             : const Color(0xFFF59E0B);
//         final date = DateTime.tryParse(log['date'] ?? '') ?? DateTime.now();
//         return Padding(
//           padding: const EdgeInsets.only(bottom: 10),
//           child: Row(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Column(
//                 children: [
//                   Container(
//                     padding: const EdgeInsets.all(7),
//                     decoration: BoxDecoration(
//                       color: color,
//                       shape: BoxShape.circle,
//                     ),
//                     child: Icon(
//                       isIssue ? Icons.arrow_upward : Icons.arrow_downward,
//                       color: Colors.white,
//                       size: 12,
//                     ),
//                   ),
//                   if (i < _toolHistory.length - 1)
//                     Container(
//                       width: 2,
//                       height: 70,
//                       color: Colors.black.withOpacity(0.06),
//                     ),
//                 ],
//               ),
//               const SizedBox(width: 12),
//               Expanded(
//                 child: Container(
//                   padding: const EdgeInsets.all(14),
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.circular(12),
//                     border: Border.all(color: color.withOpacity(0.15)),
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.black.withOpacity(0.03),
//                         blurRadius: 6,
//                         offset: const Offset(0, 2),
//                       ),
//                     ],
//                   ),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(
//                         children: [
//                           Container(
//                             padding: const EdgeInsets.symmetric(
//                               horizontal: 10,
//                               vertical: 4,
//                             ),
//                             decoration: BoxDecoration(
//                               color: color.withOpacity(0.12),
//                               borderRadius: BorderRadius.circular(20),
//                             ),
//                             child: Text(
//                               log['eventType'] ?? '',
//                               style: TextStyle(
//                                 fontFamily: 'Poppins',
//                                 color: color,
//                                 fontWeight: FontWeight.w600,
//                                 fontSize: 11,
//                               ),
//                             ),
//                           ),
//                           const Spacer(),
//                           Text(
//                             DateFormat('dd-MM-yyyy  hh:mm a').format(date),
//                             style: const TextStyle(
//                               fontFamily: 'Poppins',
//                               fontSize: 10,
//                               color: AppColors.textMuted,
//                             ),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 10),
//                       _lRow(Icons.person_outline, 'Worker', log['workerName']),
//                       _lRow(
//                         Icons.assignment_outlined,
//                         'Project',
//                         log['projectId'],
//                       ),
//                       _lRow(Icons.storage_outlined, 'Storage', log['roomData']),
//                       _lRow(Icons.person, 'Staff', log['staffName']),
//                       if (log['status'] != null)
//                         _lRow(
//                           Icons.check_circle_outline,
//                           'Status',
//                           log['status'],
//                           textColor: _statusColor(log['status']),
//                         ),
//                       if (log['photos'] != null &&
//                           (log['photos'] as List).isNotEmpty)
//                         _lRow(
//                           Icons.image_outlined,
//                           'Photos',
//                           '${(log['photos'] as List).length} files',
//                         ),
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }

//   Widget _lRow(
//     IconData icon,
//     String label,
//     String? value, {
//     Color? textColor,
//   }) => Padding(
//     padding: const EdgeInsets.symmetric(vertical: 3),
//     child: Row(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Icon(icon, size: 14, color: AppColors.textMuted),
//         const SizedBox(width: 6),
//         Text(
//           '$label: ',
//           style: const TextStyle(
//             fontFamily: 'Poppins',
//             fontSize: 12,
//             fontWeight: FontWeight.w500,
//             color: AppColors.textSecond,
//           ),
//         ),
//         Expanded(
//           child: Text(
//             value ?? 'N/A',
//             style: TextStyle(
//               fontFamily: 'Poppins',
//               fontSize: 12,
//               color: textColor ?? AppColors.textPrimary,
//             ),
//             overflow: TextOverflow.ellipsis,
//           ),
//         ),
//       ],
//     ),
//   );

//   // ── Field widgets ──────────────────────────────────────────────────────────

//   InputDecoration _dec(
//     String label,
//     String hint,
//     IconData? icon,
//     IconData? suffix,
//     bool readOnly,
//   ) => InputDecoration(
//     labelText: label,
//     hintText: hint,
//     labelStyle: const TextStyle(
//       fontFamily: 'Poppins',
//       fontSize: 13,
//       color: AppColors.textSecond,
//     ),
//     hintStyle: TextStyle(
//       fontFamily: 'Poppins',
//       fontSize: 12,
//       color: AppColors.textMuted.withOpacity(0.6),
//     ),
//     prefixIcon: icon != null
//         ? Icon(icon, color: AppColors.accentBlue, size: 18)
//         : null,
//     suffixIcon: suffix != null
//         ? Icon(suffix, color: AppColors.textMuted, size: 18)
//         : null,
//     filled: true,
//     fillColor: readOnly ? AppColors.bgItem.withOpacity(0.7) : AppColors.bgItem,
//     contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
//     border: OutlineInputBorder(
//       borderRadius: BorderRadius.circular(10),
//       borderSide: BorderSide.none,
//     ),
//     enabledBorder: OutlineInputBorder(
//       borderRadius: BorderRadius.circular(10),
//       borderSide: BorderSide(color: AppColors.borderColor.withOpacity(0.2)),
//     ),
//     focusedBorder: OutlineInputBorder(
//       borderRadius: BorderRadius.circular(10),
//       borderSide: BorderSide(color: AppColors.accentBlue.withOpacity(0.5)),
//     ),
//   );

//   Widget _field({
//     required TextEditingController ctrl,
//     required String label,
//     required String hint,
//     bool readOnly = false,
//     TextInputType keyboardType = TextInputType.text,
//     int maxLines = 1,
//     IconData? icon,
//     IconData? suffixIcon,
//     VoidCallback? onTap,
//   }) => TextFormField(
//     controller: ctrl,
//     readOnly: readOnly,
//     keyboardType: keyboardType,
//     maxLines: maxLines,
//     onTap: onTap,
//     style: const TextStyle(
//       fontFamily: 'Poppins',
//       fontSize: 13,
//       color: AppColors.textPrimary,
//     ),
//     decoration: _dec(label, hint, icon, suffixIcon, readOnly),
//   );

//   Widget _drop<T>({
//     required T? value,
//     required String label,
//     required String hint,
//     required List<T> items,
//     required ValueChanged<T?> onChanged,
//     IconData? icon,
//     bool readOnly = false,
//   }) => DropdownButtonFormField<T>(
//     value: value,
//     isExpanded: true,
//     dropdownColor: Colors.white,
//     style: const TextStyle(
//       fontFamily: 'Poppins',
//       fontSize: 13,
//       color: AppColors.textPrimary,
//     ),
//     decoration: _dec(label, hint, icon, null, readOnly),
//     items: items
//         .map(
//           (item) => DropdownMenuItem<T>(
//             value: item,
//             child: Text(
//               item.toString(),
//               style: const TextStyle(fontFamily: 'Poppins', fontSize: 13),
//             ),
//           ),
//         )
//         .toList(),
//     onChanged: readOnly ? null : onChanged,
//   );
// }

// // ════════════════════════════════════════════════════════════════════════════
// // Full-screen gallery
// // ════════════════════════════════════════════════════════════════════════════

// class _FullScreenGallery extends StatefulWidget {
//   final List<Map<String, dynamic>> images;
//   final int initialIndex;
//   const _FullScreenGallery({required this.images, required this.initialIndex});

//   @override
//   State<_FullScreenGallery> createState() => _FullScreenGalleryState();
// }

// class _FullScreenGalleryState extends State<_FullScreenGallery> {
//   late PageController _pc;
//   late int _cur;

//   @override
//   void initState() {
//     super.initState();
//     _cur = widget.initialIndex;
//     _pc = PageController(initialPage: widget.initialIndex);
//   }

//   @override
//   void dispose() {
//     _pc.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) => Scaffold(
//     backgroundColor: Colors.black,
//     appBar: AppBar(
//       backgroundColor: Colors.black,
//       iconTheme: const IconThemeData(color: Colors.white),
//       title: Text(
//         '${_cur + 1} of ${widget.images.length}',
//         style: const TextStyle(
//           fontFamily: 'Poppins',
//           color: Colors.white,
//           fontSize: 14,
//         ),
//       ),
//       elevation: 0,
//     ),
//     body: PageView.builder(
//       controller: _pc,
//       onPageChanged: (i) => setState(() => _cur = i),
//       itemCount: widget.images.length,
//       itemBuilder: (_, i) => InteractiveViewer(
//         child: Center(
//           child: Image.network(
//             widget.images[i]['url'] ?? '',
//             fit: BoxFit.contain,
//             errorBuilder: (_, __, ___) => const Center(
//               child: Icon(Icons.broken_image, color: Colors.white, size: 64),
//             ),
//           ),
//         ),
//       ),
//     ),
//   );
// }
import 'package:flutter/material.dart';
import 'package:vertical_living/services/tools/tool_master_service.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';

class ToolDetailsPage extends StatefulWidget {
  final String toolId;
  const ToolDetailsPage({super.key, required this.toolId});

  @override
  State<ToolDetailsPage> createState() => _ToolDetailsPageState();
}

class _ToolDetailsPageState extends State<ToolDetailsPage> {
  Map<String, dynamic>? _toolData;
  List<Map<String, dynamic>> _toolHistory = [];
  bool _isLoading = true;
  bool _isEditing = false;
  bool _isSaving = false;
  bool _isUploadingImages = false;
  final ImagePicker _picker = ImagePicker();

  // ── Controllers ────────────────────────────────────────────────────────────
  final _toolNameCtrl = TextEditingController();
  final _brandCtrl = TextEditingController();
  final _modelCtrl = TextEditingController();
  final _purchaseDateCtrl = TextEditingController();
  final _purchaseValCtrl = TextEditingController();
  final _remarksCtrl = TextEditingController();
  final _warrantyDateCtrl = TextEditingController();
  final _serviceLocCtrl = TextEditingController();
  final _warrantyDurCtrl = TextEditingController();
  final _warrantyDetCtrl = TextEditingController();

  String? _selectedCategory;
  String? _selectedCondition;
  String? _selectedRoom;

  final _categories = [
    'Carpentry',
    'Tiling',
    'Electrical',
    'Plumbing',
    'False ceiling',
    'Painting',
    'Finishing',
    'Measurement',
    'Hand Tools',
    'Power Tools',
    'Safety',
    'Cleaning',
    'Other',
  ];
  final _conditions = ['New', 'Good', 'Repair', 'Damaged', 'Maintenance'];
  final _rooms = ['Central Site Store', 'Warehouse A', 'Shop Floor C'];

  // ── Lifecycle ──────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final c in [
      _toolNameCtrl,
      _brandCtrl,
      _modelCtrl,
      _purchaseDateCtrl,
      _purchaseValCtrl,
      _remarksCtrl,
      _warrantyDateCtrl,
      _serviceLocCtrl,
      _warrantyDurCtrl,
      _warrantyDetCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  // ── Data ───────────────────────────────────────────────────────────────────

  Future<void> _load() async {
    setState(() => _isLoading = true);
    try {
      final res = await ToolMasterService.getTool(widget.toolId);
      if (res['ok'] == true && res['data'] != null) {
        setState(() {
          _toolData = res['data'];
          _populate();
        });
        await _loadHistory();
      } else {
        ToastHelper.showError('Failed to load tool details');
      }
    } catch (_) {
      ToastHelper.showError('Failed to load tool details');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadHistory() async {
    try {
      final res = await ToolMasterService.getToolHistory(
        toolId: widget.toolId,
        organizationId: _toolData?['organizationId'] ?? '',
      );
      if (res['ok'] == true && res['data'] != null) {
        setState(
          () =>
              _toolHistory = List<Map<String, dynamic>>.from(res['data'] ?? []),
        );
      }
    } catch (e) {
      debugPrint('History error: $e');
    }
  }

  // ── FIX 1: always call .toString() so integers (e.g. warrantyDuration: 4)
  //           populate the controller correctly instead of being silently dropped.
  // ── FIX 2: read the correct API field names that appear in the response:
  //           conditionStatus (not conditionalStatus),
  //           warrantyDuration, warrantyDetails, serviceLocation.
  void _populate() {
    if (_toolData == null) return;
    final d = _toolData!;

    _toolNameCtrl.text = (d['toolName'] ?? '').toString();
    _brandCtrl.text = (d['brand'] ?? '').toString();
    _modelCtrl.text = (d['modelNumber'] ?? '').toString();
    _purchaseValCtrl.text = (d['purchaseValue'] ?? '').toString();
    _remarksCtrl.text = (d['remarks'] ?? '').toString();

    // Warranty fields:
    // warrantyDuration comes as integer or string (e.g. 4 or "4 months")
    _warrantyDurCtrl.text = (d['warrantyDuration'] ?? '').toString();
    _serviceLocCtrl.text = (d['serviceLocation'] ?? '').toString();
    // warrantyDetails is a plain string description
    _warrantyDetCtrl.text = (d['warrantyDetails'] ?? '').toString();
    // warrantyDate — only populate if field exists in API
    _warrantyDateCtrl.text = _isoToDisp(d['warrantyDate']);

    // Date fields – convert ISO to display format
    _purchaseDateCtrl.text = _isoToDisp(d['purchaseDate']);

    // Dropdowns – use the correct API field names
    final cat = d['toolCategory'] as String?;
    // API uses conditionStatus, not conditionalStatus
    final cond = d['conditionStatus'] as String?;
    // toolRoomId may be null or a populated object
    final roomRaw = d['toolRoomId'];
    final room = roomRaw is Map ? roomRaw['toolRoomName']?.toString() : null;

    _selectedCategory = _categories.contains(cat) ? cat : null;
    _selectedCondition = _conditions.contains(cond) ? cond : null;
    _selectedRoom = _rooms.contains(room) ? room : null;
  }

  String _isoToDisp(dynamic raw) {
    if (raw == null || raw.toString().isEmpty) return '';
    try {
      return DateFormat('dd-MM-yyyy').format(DateTime.parse(raw.toString()));
    } catch (_) {
      return '';
    }
  }

  String _dispToIso(String d) {
    if (d.isEmpty) return '';
    try {
      return DateFormat('yyyy-MM-dd').format(DateFormat('dd-MM-yyyy').parse(d));
    } catch (_) {
      return '';
    }
  }

  // ── Save ───────────────────────────────────────────────────────────────────

  // ── FIX 3: warranty fields were being passed to updateToolContent but
  //           updateToolContent must include them in its API call.
  //           Confirmed the named params match ToolMasterService.updateToolContent.
  Future<void> _save() async {
    setState(() => _isSaving = true);
    try {
      String? roomId;
      final roomData = _toolData?['toolRoomId'];
      if (_selectedRoom != null &&
          roomData is Map &&
          roomData['toolRoomName'] == _selectedRoom) {
        roomId = roomData['_id']?.toString();
      }

      final res = await ToolMasterService.updateToolContent(
        id: widget.toolId,
        toolName: _toolNameCtrl.text.trim().isNotEmpty
            ? _toolNameCtrl.text.trim()
            : null,
        brand: _brandCtrl.text.trim().isNotEmpty
            ? _brandCtrl.text.trim()
            : null,
        modelNumber: _modelCtrl.text.trim().isNotEmpty
            ? _modelCtrl.text.trim()
            : null,
        purchaseDate: _purchaseDateCtrl.text.isNotEmpty
            ? _dispToIso(_purchaseDateCtrl.text)
            : null,
        purchaseValue: double.tryParse(_purchaseValCtrl.text),
        remarks: _remarksCtrl.text.trim().isNotEmpty
            ? _remarksCtrl.text.trim()
            : null,
        toolCategory: _selectedCategory,
        conditionStatus: _selectedCondition,
        toolRoomId: roomId,
        // ── Warranty fields ──
        warrantyDate: _warrantyDateCtrl.text.isNotEmpty
            ? _dispToIso(_warrantyDateCtrl.text)
            : null,
        serviceLocation: _serviceLocCtrl.text.trim().isNotEmpty
            ? _serviceLocCtrl.text.trim()
            : null,
        warrantyDuration: _warrantyDurCtrl.text.trim().isNotEmpty
            ? _warrantyDurCtrl.text.trim()
            : null,
        warrantyDetails: _warrantyDetCtrl.text.trim().isNotEmpty
            ? _warrantyDetCtrl.text.trim()
            : null,
      );

      if (res['ok'] == true) {
        ToastHelper.showSuccess('Tool details updated successfully');
        setState(() => _isEditing = false);
        _load();
      } else {
        ToastHelper.showError(
          res['message'] ?? 'Failed to update tool details',
        );
      }
    } catch (e, s) {
      debugPrint('Save error: $e\n$s');
      ToastHelper.showError('Failed to update tool details');
    } finally {
      setState(() => _isSaving = false);
    }
  }

  // ── Images ─────────────────────────────────────────────────────────────────

  Future<void> _uploadImages() async {
    try {
      final imgs = await _picker.pickMultiImage();
      if (imgs.isEmpty) return;
      setState(() => _isUploadingImages = true);
      final res = await ToolMasterService.updateToolImages(
        id: widget.toolId,
        filePaths: imgs.map((i) => i.path).toList(),
      );
      if (res['ok'] == true) {
        ToastHelper.showSuccess('Images uploaded successfully');
        _load();
      } else {
        ToastHelper.showError(res['message'] ?? 'Failed to upload images');
      }
    } catch (_) {
      ToastHelper.showError('Failed to upload images');
    } finally {
      setState(() => _isUploadingImages = false);
    }
  }

  Future<void> _pickDate(TextEditingController ctrl) async {
    final d = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: ColorScheme.light(
            primary: AppColors.accentBlue,
            onSurface: AppColors.textPrimary,
          ),
        ),
        child: child!,
      ),
    );
    if (d != null)
      setState(() => ctrl.text = DateFormat('dd-MM-yyyy').format(d));
  }

  // ── Status helpers ─────────────────────────────────────────────────────────

  Color _statusColor(String? s) {
    switch (s?.toLowerCase()) {
      case 'good':
      case 'new':
      case 'available':
        return const Color(0xFF10B981);
      case 'damaged':
        return const Color(0xFFEF4444);
      case 'maintenance':
      case 'repair':
        return const Color(0xFFF59E0B);
      case 'issued':
      case 'in use':
        return AppColors.accentBlue;
      default:
        return const Color(0xFF10B981);
    }
  }

  IconData _statusIcon(String? s) {
    switch (s?.toLowerCase()) {
      case 'damaged':
        return Icons.cancel_outlined;
      case 'maintenance':
      case 'repair':
        return Icons.build_circle_outlined;
      case 'issued':
      case 'in use':
        return Icons.engineering_outlined;
      default:
        return Icons.check_circle_outline;
    }
  }

  // ══════════════════════════════════════════════════════════════════════════
  // BUILD
  // ══════════════════════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.bgItem,
    appBar: _appBar(),
    body: _isLoading
        ? const Center(
            child: CircularProgressIndicator(color: AppColors.accentBlue),
          )
        : _toolData == null
        ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ShaderMask(
                  shaderCallback: (b) => AppColors.gradient.createShader(b),
                  child: const Icon(
                    Icons.build_outlined,
                    size: 52,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'No tool data available',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 15,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          )
        : SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _statusChips(),
                const SizedBox(height: 20),
                _sec('IDENTITY & BRAND', Icons.info_outline),
                const SizedBox(height: 12),
                _card(_identitySection()),
                const SizedBox(height: 20),
                _sec('PROCUREMENT', Icons.receipt_long_outlined),
                const SizedBox(height: 12),
                _card(_procurementSection()),
                const SizedBox(height: 20),
                _sec('NOTES & REMARKS', Icons.note_outlined),
                const SizedBox(height: 12),
                _card(
                  _field(
                    ctrl: _remarksCtrl,
                    label: 'Remarks & Maintenance Notes',
                    hint: 'Describe condition or missing accessories...',
                    icon: Icons.note_outlined,
                    maxLines: 4,
                    readOnly: !_isEditing,
                  ),
                ),
                const SizedBox(height: 20),
                _sec('WARRANTY & SERVICE', Icons.verified_outlined),
                const SizedBox(height: 12),
                _card(_warrantySection()),
                const SizedBox(height: 20),
                _sec('WARRANTY MEDIA', Icons.cloud_upload_outlined),
                const SizedBox(height: 12),
                _card(_warrantyMediaSection()),
                const SizedBox(height: 20),
                _sec('GALLERY', Icons.photo_library_outlined),
                const SizedBox(height: 12),
                _card(_gallery()),
                const SizedBox(height: 20),
                _sec('ADD NEW PHOTOS', Icons.add_photo_alternate_outlined),
                const SizedBox(height: 12),
                _addPhotos(),
                const SizedBox(height: 20),
                _sec('TOOL LOG HISTORY', Icons.history_outlined),
                const SizedBox(height: 12),
                _logHistory(),
                const SizedBox(height: 32),
              ],
            ),
          ),
  );

  // ── AppBar ─────────────────────────────────────────────────────────────────

  AppBar _appBar() => AppBar(
    backgroundColor: AppColors.bgItem,
    elevation: 0,
    titleSpacing: 0,
    leading: IconButton(
      icon: const Icon(Icons.arrow_back, color: AppColors.textSecond),
      onPressed: () => Navigator.pop(context),
    ),
    title: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'Tool Details',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        ShaderMask(
          shaderCallback: (b) => AppColors.gradient.createShader(b),
          child: Text(
            _toolData?['toolCode'] ?? 'Loading...',
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 11,
              color: Colors.white,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ],
    ),
    actions: [
      if (_isEditing)
        Padding(
          padding: const EdgeInsets.only(right: 6),
          child: GestureDetector(
            onTap: _isSaving
                ? null
                : () {
                    setState(() => _isEditing = false);
                    _populate();
                  },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: AppColors.textMuted.withOpacity(0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'Cancel',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecond,
                ),
              ),
            ),
          ),
        ),
      Padding(
        padding: const EdgeInsets.only(right: 14),
        child: GestureDetector(
          onTap: _isSaving
              ? null
              : (_isEditing ? _save : () => setState(() => _isEditing = true)),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              gradient: _isSaving ? null : AppColors.gradient,
              color: _isSaving ? AppColors.textMuted.withOpacity(0.15) : null,
              borderRadius: BorderRadius.circular(20),
              boxShadow: _isSaving
                  ? []
                  : [
                      BoxShadow(
                        color: AppColors.accentBlue.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_isSaving)
                  const SizedBox(
                    width: 13,
                    height: 13,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.textMuted,
                    ),
                  )
                else
                  Icon(
                    _isEditing ? Icons.save_outlined : Icons.edit_outlined,
                    color: Colors.white,
                    size: 14,
                  ),
                const SizedBox(width: 5),
                Text(
                  _isSaving ? 'Saving...' : (_isEditing ? 'Save' : 'Edit'),
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _isSaving ? AppColors.textMuted : Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ],
  );

  // ── Status chips ───────────────────────────────────────────────────────────

  Widget _statusChips() {
    final avail = _toolData?['availabilityStatus'] ?? 'Available';
    final cond = _toolData?['conditionStatus'] ?? 'Good';
    return Row(
      children: [
        Expanded(child: _chip('AVAILABILITY', avail)),
        const SizedBox(width: 10),
        Expanded(child: _chip('CONDITION', cond)),
      ],
    );
  }

  Widget _chip(String label, String value) {
    final color = _statusColor(value);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.25)),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(_statusIcon(value), color: color, size: 14),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    color: AppColors.textMuted,
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Section helpers ────────────────────────────────────────────────────────

  Widget _sec(String title, IconData icon) => Row(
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
      Text(
        title,
        style: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
          color: AppColors.textPrimary,
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Container(height: 1, color: Colors.black.withOpacity(0.06)),
      ),
    ],
  );

  Widget _card(Widget child) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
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
    child: child,
  );

  // ── Content sections ───────────────────────────────────────────────────────

  Widget _identitySection() => Column(
    children: [
      _field(
        ctrl: _toolNameCtrl,
        label: 'Tool Name',
        hint: 'e.g., Bosch Hammer Drill',
        icon: Icons.build_outlined,
        readOnly: !_isEditing,
      ),
      const SizedBox(height: 14),
      _drop(
        value: _selectedCategory,
        label: 'Category',
        hint: 'Select category',
        items: _categories,
        onChanged: (v) => setState(() => _selectedCategory = v),
        icon: Icons.category_outlined,
        readOnly: !_isEditing,
      ),
      const SizedBox(height: 14),
      _field(
        ctrl: _brandCtrl,
        label: 'Brand',
        hint: 'Enter brand name',
        icon: Icons.business_outlined,
        readOnly: !_isEditing,
      ),
      const SizedBox(height: 14),
      _field(
        ctrl: _modelCtrl,
        label: 'Model Number',
        hint: 'Required for issue',
        icon: Icons.confirmation_number_outlined,
        readOnly: !_isEditing,
      ),
      const SizedBox(height: 14),
      _drop(
        value: _selectedCondition,
        label: 'Condition Status',
        hint: 'Select status',
        items: _conditions,
        onChanged: (v) => setState(() => _selectedCondition = v),
        icon: Icons.info_outline,
        readOnly: !_isEditing,
      ),
      const SizedBox(height: 14),
      _drop(
        value: _selectedRoom,
        label: 'Storage Location',
        hint: 'Select location',
        items: _rooms,
        onChanged: (v) => setState(() => _selectedRoom = v),
        icon: Icons.location_on_outlined,
        readOnly: !_isEditing,
      ),
    ],
  );

  Widget _procurementSection() => Column(
    children: [
      _field(
        ctrl: _purchaseDateCtrl,
        label: 'Purchase Date',
        hint: 'dd-mm-yyyy',
        icon: Icons.event_outlined,
        suffixIcon: Icons.calendar_today_outlined,
        readOnly: true,
        onTap: _isEditing ? () => _pickDate(_purchaseDateCtrl) : null,
      ),
      const SizedBox(height: 14),
      _field(
        ctrl: _purchaseValCtrl,
        label: 'Purchase Value (₹)',
        hint: 'Enter purchase amount',
        icon: Icons.currency_rupee_outlined,
        keyboardType: TextInputType.number,
        readOnly: !_isEditing,
      ),
    ],
  );

  Widget _warrantySection() => Column(
    children: [
      // Row 1: Warranty Expires In (duration text) + Service Center
      LayoutBuilder(
        builder: (ctx, constraints) {
          final wide = constraints.maxWidth > 400;
          // warrantyDuration from API: "4" (text, not a date)
          final durField = _field(
            ctrl: _warrantyDurCtrl,
            label: 'Warranty Expires In',
            hint: 'e.g. 1 Year, 6 Months',
            icon: Icons.timelapse_outlined,
            readOnly: !_isEditing,
          );
          final locField = _field(
            ctrl: _serviceLocCtrl,
            label: 'Service Location / Center',
            hint: 'e.g. Bosch Service Center',
            icon: Icons.location_on_outlined,
            readOnly: !_isEditing,
          );
          return wide
              ? Row(
                  children: [
                    Expanded(child: durField),
                    const SizedBox(width: 12),
                    Expanded(child: locField),
                  ],
                )
              : Column(
                  children: [durField, const SizedBox(height: 14), locField],
                );
        },
      ),
      const SizedBox(height: 14),
      // warrantyDetails from API: "dccvgnh"
      _field(
        ctrl: _warrantyDetCtrl,
        label: 'Warranty Policy Details',
        hint: 'e.g. 1 Year limited warranty on motor',
        icon: Icons.shield_outlined,
        maxLines: 3,
        readOnly: !_isEditing,
      ),
    ],
  );

  // ── Warranty Media ─────────────────────────────────────────────────────────

  Widget _warrantyMediaSection() {
    final warrantyFiles = _toolData?['warrantyFiles'] != null
        ? List<dynamic>.from(_toolData!['warrantyFiles'])
        : <dynamic>[];

    final photoProofs = warrantyFiles.where((f) {
      final url = (f is Map ? f['url'] : f.toString()).toLowerCase();
      return url.endsWith('.jpg') ||
          url.endsWith('.jpeg') ||
          url.endsWith('.png') ||
          url.endsWith('.webp');
    }).toList();

    final pdfProofs = warrantyFiles.where((f) {
      final url = (f is Map ? f['url'] : f.toString()).toLowerCase();
      return url.endsWith('.pdf');
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Photo Proofs ──────────────────────────────────────────
        Row(
          children: [
            const Text(
              'PHOTO PROOFS',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.0,
                color: AppColors.textSecond,
              ),
            ),
            const Spacer(),
            if (_isEditing)
              GestureDetector(
                onTap: () =>
                    ToastHelper.showError('Warranty image upload coming soon.'),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    gradient: AppColors.gradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.add, color: Colors.white, size: 12),
                      SizedBox(width: 4),
                      Text(
                        'ADD',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        photoProofs.isEmpty
            ? _emptyBox('No image proofs uploaded.')
            : SizedBox(
                height: 80,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: photoProofs.length,
                  itemBuilder: (_, i) {
                    final url = photoProofs[i] is Map
                        ? photoProofs[i]['url'] ?? ''
                        : photoProofs[i].toString();
                    return Container(
                      margin: const EdgeInsets.only(right: 8),
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppColors.borderColor.withOpacity(0.2),
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.network(
                          url,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            color: AppColors.bgItem,
                            child: const Icon(
                              Icons.broken_image,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

        const SizedBox(height: 16),
        Container(height: 1, color: Colors.black.withOpacity(0.05)),
        const SizedBox(height: 16),

        // ── Document Proofs ───────────────────────────────────────
        Row(
          children: [
            const Text(
              'DOCUMENT PROOFS (PDF)',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.0,
                color: AppColors.textSecond,
              ),
            ),
            const Spacer(),
            if (_isEditing)
              GestureDetector(
                onTap: () => ToastHelper.showError('PDF upload coming soon.'),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    gradient: AppColors.gradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.add, color: Colors.white, size: 12),
                      SizedBox(width: 4),
                      Text(
                        'ADD',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        pdfProofs.isEmpty
            ? _emptyBox('No PDF documents found.')
            : Column(
                children: pdfProofs.map((f) {
                  final url = f is Map ? f['url'] ?? '' : f.toString();
                  final name = f is Map
                      ? f['filename'] ?? f['name'] ?? 'PDF Document'
                      : 'PDF Document';
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.bgItem,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.borderColor.withOpacity(0.2),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.picture_as_pdf_outlined,
                            color: Colors.red,
                            size: 16,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            name.toString(),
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
                      ],
                    ),
                  );
                }).toList(),
              ),
      ],
    );
  }

  Widget _emptyBox(String text) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(vertical: 20),
    decoration: BoxDecoration(
      color: AppColors.bgItem,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: AppColors.borderColor.withOpacity(0.15)),
    ),
    child: Center(
      child: Text(
        text,
        style: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 12,
          color: AppColors.textMuted,
        ),
      ),
    ),
  );

  Widget _gallery() {
    final imgs = _toolData?['toolImages'] != null
        ? List<Map<String, dynamic>>.from(_toolData!['toolImages'])
        : <Map<String, dynamic>>[];
    if (imgs.isEmpty) {
      return const SizedBox(
        height: 100,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.photo_library_outlined,
                size: 36,
                color: AppColors.textMuted,
              ),
              SizedBox(height: 6),
              Text(
                'No images available',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      );
    }
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 1,
      ),
      itemCount: imgs.length,
      itemBuilder: (ctx, i) => GestureDetector(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => _FullScreenGallery(images: imgs, initialIndex: i),
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.network(
            imgs[i]['url'] ?? '',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              color: AppColors.bgItem,
              child: const Icon(Icons.broken_image, color: AppColors.textMuted),
            ),
          ),
        ),
      ),
    );
  }

  // ── Add photos ─────────────────────────────────────────────────────────────

  Widget _addPhotos() => GestureDetector(
    onTap: _isUploadingImages ? null : _uploadImages,
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _isUploadingImages
              ? AppColors.borderColor.withOpacity(0.2)
              : AppColors.accentBlue.withOpacity(0.25),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: _isUploadingImages
          ? const SizedBox(
              height: 80,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: AppColors.accentBlue),
                    SizedBox(height: 8),
                    Text(
                      'Uploading images...',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : Column(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    gradient: AppColors.gradient,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.add_photo_alternate_outlined,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(height: 10),
                ShaderMask(
                  shaderCallback: (b) => AppColors.gradient.createShader(b),
                  child: const Text(
                    'TAP TO UPLOAD TOOL IMAGES',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Select multiple images from gallery',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 11,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
    ),
  );

  // ── Log history ────────────────────────────────────────────────────────────

  Widget _logHistory() {
    if (_toolHistory.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 28),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: const Center(
          child: Column(
            children: [
              Icon(Icons.history, size: 32, color: AppColors.textMuted),
              SizedBox(height: 8),
              Text(
                'No history available',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      );
    }
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _toolHistory.length,
      itemBuilder: (ctx, i) {
        final log = _toolHistory[i];
        final isIssue = log['eventType'] == 'ISSUE';
        final color = isIssue
            ? const Color(0xFF10B981)
            : const Color(0xFFF59E0B);
        final date = DateTime.tryParse(log['date'] ?? '') ?? DateTime.now();
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isIssue ? Icons.arrow_upward : Icons.arrow_downward,
                      color: Colors.white,
                      size: 12,
                    ),
                  ),
                  if (i < _toolHistory.length - 1)
                    Container(
                      width: 2,
                      height: 70,
                      color: Colors.black.withOpacity(0.06),
                    ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: color.withOpacity(0.15)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 6,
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
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: color.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              log['eventType'] ?? '',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                color: color,
                                fontWeight: FontWeight.w600,
                                fontSize: 11,
                              ),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            DateFormat('dd-MM-yyyy  hh:mm a').format(date),
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 10,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      _lRow(Icons.person_outline, 'Worker', log['workerName']),
                      _lRow(
                        Icons.assignment_outlined,
                        'Project',
                        log['projectId'],
                      ),
                      _lRow(Icons.storage_outlined, 'Storage', log['roomData']),
                      _lRow(Icons.person, 'Staff', log['staffName']),
                      if (log['status'] != null)
                        _lRow(
                          Icons.check_circle_outline,
                          'Status',
                          log['status'],
                          textColor: _statusColor(log['status']),
                        ),
                      if (log['photos'] != null &&
                          (log['photos'] as List).isNotEmpty)
                        _lRow(
                          Icons.image_outlined,
                          'Photos',
                          '${(log['photos'] as List).length} files',
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _lRow(
    IconData icon,
    String label,
    String? value, {
    Color? textColor,
  }) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 14, color: AppColors.textMuted),
        const SizedBox(width: 6),
        Text(
          '$label: ',
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecond,
          ),
        ),
        Expanded(
          child: Text(
            value ?? 'N/A',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12,
              color: textColor ?? AppColors.textPrimary,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    ),
  );

  // ── Field widgets ──────────────────────────────────────────────────────────

  InputDecoration _dec(
    String label,
    String hint,
    IconData? icon,
    IconData? suffix,
    bool readOnly,
  ) => InputDecoration(
    labelText: label,
    hintText: hint,
    labelStyle: const TextStyle(
      fontFamily: 'Poppins',
      fontSize: 13,
      color: AppColors.textSecond,
    ),
    hintStyle: TextStyle(
      fontFamily: 'Poppins',
      fontSize: 12,
      color: AppColors.textMuted.withOpacity(0.6),
    ),
    prefixIcon: icon != null
        ? Icon(icon, color: AppColors.accentBlue, size: 18)
        : null,
    suffixIcon: suffix != null
        ? Icon(suffix, color: AppColors.textMuted, size: 18)
        : null,
    filled: true,
    fillColor: readOnly ? AppColors.bgItem.withOpacity(0.7) : AppColors.bgItem,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: AppColors.borderColor.withOpacity(0.2)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: AppColors.accentBlue.withOpacity(0.5)),
    ),
  );

  Widget _field({
    required TextEditingController ctrl,
    required String label,
    required String hint,
    bool readOnly = false,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    IconData? icon,
    IconData? suffixIcon,
    VoidCallback? onTap,
  }) => TextFormField(
    controller: ctrl,
    readOnly: readOnly,
    keyboardType: keyboardType,
    maxLines: maxLines,
    onTap: onTap,
    style: const TextStyle(
      fontFamily: 'Poppins',
      fontSize: 13,
      color: AppColors.textPrimary,
    ),
    decoration: _dec(label, hint, icon, suffixIcon, readOnly),
  );

  Widget _drop<T>({
    required T? value,
    required String label,
    required String hint,
    required List<T> items,
    required ValueChanged<T?> onChanged,
    IconData? icon,
    bool readOnly = false,
  }) => DropdownButtonFormField<T>(
    value: value,
    isExpanded: true,
    dropdownColor: Colors.white,
    style: const TextStyle(
      fontFamily: 'Poppins',
      fontSize: 13,
      color: AppColors.textPrimary,
    ),
    decoration: _dec(label, hint, icon, null, readOnly),
    items: items
        .map(
          (item) => DropdownMenuItem<T>(
            value: item,
            child: Text(
              item.toString(),
              style: const TextStyle(fontFamily: 'Poppins', fontSize: 13),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        )
        .toList(),
    onChanged: readOnly ? null : onChanged,
  );
}

// ════════════════════════════════════════════════════════════════════════════
// Full-screen gallery
// ════════════════════════════════════════════════════════════════════════════

class _FullScreenGallery extends StatefulWidget {
  final List<Map<String, dynamic>> images;
  final int initialIndex;
  const _FullScreenGallery({required this.images, required this.initialIndex});

  @override
  State<_FullScreenGallery> createState() => _FullScreenGalleryState();
}

class _FullScreenGalleryState extends State<_FullScreenGallery> {
  late PageController _pc;
  late int _cur;

  @override
  void initState() {
    super.initState();
    _cur = widget.initialIndex;
    _pc = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.black,
    appBar: AppBar(
      backgroundColor: Colors.black,
      iconTheme: const IconThemeData(color: Colors.white),
      title: Text(
        '${_cur + 1} of ${widget.images.length}',
        style: const TextStyle(
          fontFamily: 'Poppins',
          color: Colors.white,
          fontSize: 14,
        ),
      ),
      elevation: 0,
    ),
    body: PageView.builder(
      controller: _pc,
      onPageChanged: (i) => setState(() => _cur = i),
      itemCount: widget.images.length,
      itemBuilder: (_, i) => InteractiveViewer(
        child: Center(
          child: Image.network(
            widget.images[i]['url'] ?? '',
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Center(
              child: Icon(Icons.broken_image, color: Colors.white, size: 64),
            ),
          ),
        ),
      ),
    ),
  );
}
