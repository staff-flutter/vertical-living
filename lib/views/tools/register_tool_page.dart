// // import 'package:flutter/material.dart';
// // import 'package:vertical_living/services/tools/tool_master_service.dart';
// // import 'package:vertical_living/utils/responsive_helper.dart';
// // import 'package:vertical_living/utils/toast_helper.dart';
// // import 'package:intl/intl.dart';
// // import 'package:image_picker/image_picker.dart';
// // import 'dart:io'; // For date formatting

// // class RegisterToolPages extends StatefulWidget {
// //   const RegisterToolPages({super.key});

// //   @override
// //   State<RegisterToolPages> createState() => _RegisterToolPagesState();
// // }

// // class _RegisterToolPagesState extends State<RegisterToolPages> {
// //   final TextEditingController _toolNameController = TextEditingController();
// //   final TextEditingController _brandController = TextEditingController();
// //   final TextEditingController _modelNumberController = TextEditingController();
// //   final TextEditingController _purchaseDateController = TextEditingController();
// //   final TextEditingController _purchaseValueController = TextEditingController();
// //   final TextEditingController _remarksController = TextEditingController();

// //   String? _selectedCategory;
// //   String? _selectedConditionalStatus;
// //   String? _selectedSearchRoom;
// //   List<XFile> _selectedImages = [];
// //   bool _isUploading = false;
// //   final ImagePicker _picker = ImagePicker();

// //   final List<String> _categories = ['Carpentry', 'Hand Tools', 'Power Tools', 'Measuring Tools', 'Safety Equipment', 'Laser Level'];
// //   final List<String> _conditionalStatuses = ['new', 'Used', 'Damaged', 'Under Maintenance'];
// //   final List<String> _searchRooms = ['Enter Tool Room Name...', 'Central Site Store', 'Warehouse A', 'Shop Floor C']; // Example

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

// //   Future<void> _registerTool() async {
// //     const String organizationId = '6881a8c24a56bad430507bb8';

// //     if (_toolNameController.text.isEmpty || _selectedCategory == null) {
// //       ToastHelper.showError('Tool Name and Category are required.');
// //       return;
// //     }

// //     setState(() => _isUploading = true);
// //     try {
// //       final List<String> filePaths = _selectedImages.map((image) => image.path).toList();

// //       final Map<String, dynamic> response = await ToolMasterService.createTool(
// //         organizationId: organizationId,
// //         toolName: _toolNameController.text,
// //         toolCategory: _selectedCategory!,
// //         brand: _brandController.text.isNotEmpty ? _brandController.text : null,
// //         modelNumber: _modelNumberController.text.isNotEmpty ? _modelNumberController.text : null,
// //         purchaseDate: _purchaseDateController.text.isNotEmpty ? _purchaseDateController.text : null,
// //         purchaseValue: double.tryParse(_purchaseValueController.text),
// //         remarks: _remarksController.text.isNotEmpty ? _remarksController.text : null,
// //         filePaths: filePaths.isNotEmpty ? filePaths : null,
// //       );

// //       if (response['ok'] == true) {
// //         ToastHelper.showSuccess('Tool registered successfully!');
// //         Navigator.pop(context);
// //       } else {
// //         ToastHelper.showError(response['message'] ?? 'Failed to register tool.');
// //       }
// //     } catch (e) {
// //       ToastHelper.showError('Failed to register tool: $e');
// //     } finally {
// //       setState(() => _isUploading = false);
// //     }
// //   }

// //   Future<void> _pickImages() async {
// //     try {
// //       final List<XFile> images = await _picker.pickMultiImage();
// //       setState(() => _selectedImages = images);
// //     } catch (e) {
// //       ToastHelper.showError('Failed to pick images');
// //     }
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     final r = ResponsiveHelper(context);

// //     return Scaffold(
// //       backgroundColor: const Color(0xFFF8FAFC),
// //       appBar: AppBar(
// //         title: const Text(
// //           'Register Tool',
// //           style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
// //         ),
// //         backgroundColor: const Color(0xFF3B82F6),
// //         elevation: 0,
// //         iconTheme: const IconThemeData(color: Colors.white),
// //         leading: IconButton(
// //           icon: const Icon(Icons.arrow_back),
// //           onPressed: () => Navigator.pop(context),
// //         ),
// //         actions: [
// //           Padding(
// //             padding: const EdgeInsets.symmetric(horizontal: 8.0),
// //             child: ElevatedButton.icon(
// //               onPressed: _isUploading ? null : _registerTool,
// //               icon: _isUploading
// //                   ? const SizedBox(
// //                       width: 16,
// //                       height: 16,
// //                       child: CircularProgressIndicator(
// //                         strokeWidth: 2,
// //                         valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
// //                       ),
// //                     )
// //                   : const Icon(Icons.save, color: Colors.white, size: 18),
// //               label: Text(
// //                 _isUploading ? 'Saving...' : 'Save',
// //                 style: const TextStyle(color: Colors.white),
// //               ),
// //               style: ElevatedButton.styleFrom(
// //                 backgroundColor: const Color(0xFF10B981),
// //                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
// //               ),
// //             ),
// //           ),
// //         ],
// //       ),
// //       body: SingleChildScrollView(
// //         padding: r.getPagePadding(),
// //         child: Column(
// //           crossAxisAlignment: CrossAxisAlignment.start,
// //           children: [
// //             _buildSectionHeader(r, 'IDENTITY & BRAND', Icons.info_outline),
// //             SizedBox(height: r.getSpacing(16)),
// //             _buildIdentityAndBrandSection(r),
// //             SizedBox(height: r.getSpacing(24)),

// //             _buildSectionHeader(r, 'PROCUREMENT', Icons.receipt_long),
// //             SizedBox(height: r.getSpacing(16)),
// //             _buildProcurementSection(r),
// //             SizedBox(height: r.getSpacing(24)),

// //             _buildSectionHeader(r, 'UPLOAD PHOTOS', Icons.cloud_upload_outlined),
// //             SizedBox(height: r.getSpacing(16)),
// //             _buildUploadPhotosSection(r),
// //             SizedBox(height: r.getSpacing(32)),
// //           ],
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _buildSectionHeader(ResponsiveHelper r, String title, IconData icon) {
// //     return Container(
// //       padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
// //       decoration: BoxDecoration(
// //         gradient: LinearGradient(
// //           colors: [const Color(0xFF3B82F6).withOpacity(0.1), Colors.transparent],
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
// //           _buildTextField(
// //             controller: _toolNameController,
// //             label: 'Tool Name',
// //             hint: 'e.g., Bosch Hammer Drill',
// //             icon: Icons.build,
// //           ),
// //           SizedBox(height: r.getSpacing(16)),
// //           _buildDropdownField(
// //             value: _selectedCategory,
// //             label: 'Category',
// //             hint: 'Select category',
// //             items: _categories,
// //             onChanged: (newValue) => setState(() => _selectedCategory = newValue),
// //             icon: Icons.category,
// //           ),
// //           SizedBox(height: r.getSpacing(16)),
// //           _buildTextField(
// //             controller: _brandController,
// //             label: 'Brand',
// //             hint: 'Enter brand name',
// //             icon: Icons.business,
// //           ),
// //           SizedBox(height: r.getSpacing(16)),
// //           _buildTextField(
// //             controller: _modelNumberController,
// //             label: 'Model Number',
// //             hint: 'Required for issue',
// //             icon: Icons.confirmation_number,
// //           ),
// //           SizedBox(height: r.getSpacing(16)),
// //           _buildDropdownField(
// //             value: _selectedConditionalStatus,
// //             label: 'Conditional Status',
// //             hint: 'Select status',
// //             items: _conditionalStatuses,
// //             onChanged: (newValue) => setState(() => _selectedConditionalStatus = newValue),
// //             icon: Icons.info,
// //           ),
// //           SizedBox(height: r.getSpacing(16)),
// //           _buildDropdownField(
// //             value: _selectedSearchRoom,
// //             label: 'Storage Location',
// //             hint: 'Select location',
// //             items: _searchRooms,
// //             onChanged: (newValue) => setState(() => _selectedSearchRoom = newValue),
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
// //             hint: DateFormat('dd-MM-yyyy').format(DateTime.now()),
// //             suffixIcon: Icons.calendar_today,
// //             icon: Icons.event,
// //             onTap: () async {
// //               DateTime? pickedDate = await showDatePicker(
// //                 context: context,
// //                 initialDate: DateTime.now(),
// //                 firstDate: DateTime(2000),
// //                 lastDate: DateTime(2101),
// //               );
// //               if (pickedDate != null) {
// //                 String formattedDate = DateFormat('dd-MM-yyyy').format(pickedDate);
// //                 setState(() => _purchaseDateController.text = formattedDate);
// //               }
// //             },
// //           ),
// //           SizedBox(height: r.getSpacing(16)),
// //           _buildTextField(
// //             controller: _purchaseValueController,
// //             label: 'Purchase Value (₹)',
// //             hint: 'Enter purchase amount',
// //             keyboardType: TextInputType.number,
// //             icon: Icons.currency_rupee,
// //           ),
// //           SizedBox(height: r.getSpacing(16)),
// //           _buildTextField(
// //             controller: _remarksController,
// //             label: 'Remarks & Maintenance Notes',
// //             hint: 'Describe current condition or missing accessories...',
// //             maxLines: 3,
// //             icon: Icons.note,
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildUploadPhotosSection(ResponsiveHelper r) {
// //     return GestureDetector(
// //       onTap: _isUploading ? null : _pickImages,
// //       child: Container(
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
// //           border: Border.all(
// //             color: _selectedImages.isNotEmpty
// //                 ? const Color(0xFF10B981)
// //                 : const Color(0xFF3B82F6).withOpacity(0.3),
// //             width: 2,
// //           ),
// //         ),
// //         child: Column(
// //           children: [
// //             if (_selectedImages.isEmpty)
// //               Container(
// //                 height: 120,
// //                 child: Center(
// //                   child: Column(
// //                     mainAxisAlignment: MainAxisAlignment.center,
// //                     children: [
// //                       Container(
// //                         padding: const EdgeInsets.all(16),
// //                         decoration: BoxDecoration(
// //                           color: const Color(0xFF3B82F6).withOpacity(0.1),
// //                           shape: BoxShape.circle,
// //                         ),
// //                         child: Icon(
// //                           Icons.add_photo_alternate,
// //                           size: 32,
// //                           color: const Color(0xFF3B82F6),
// //                         ),
// //                       ),
// //                       SizedBox(height: r.getSpacing(12)),
// //                       Text(
// //                         'TAP TO UPLOAD TOOL IMAGES',
// //                         style: TextStyle(
// //                           fontSize: r.getFontSize(14),
// //                           fontWeight: FontWeight.w600,
// //                           color: const Color(0xFF3B82F6),
// //                         ),
// //                       ),
// //                       SizedBox(height: r.getSpacing(4)),
// //                       Text(
// //                         'Select multiple images from gallery',
// //                         style: TextStyle(
// //                           fontSize: r.getFontSize(12),
// //                           color: Colors.grey.shade600,
// //                         ),
// //                       ),
// //                     ],
// //                   ),
// //                 ),
// //               )
// //             else
// //               Column(
// //                 crossAxisAlignment: CrossAxisAlignment.start,
// //                 children: [
// //                   Row(
// //                     children: [
// //                       Icon(Icons.check_circle, color: const Color(0xFF10B981), size: 20),
// //                       SizedBox(width: r.getSpacing(8)),
// //                       Text(
// //                         '${_selectedImages.length} images selected',
// //                         style: TextStyle(
// //                           fontSize: r.getFontSize(14),
// //                           fontWeight: FontWeight.w600,
// //                           color: const Color(0xFF10B981),
// //                         ),
// //                       ),
// //                       const Spacer(),
// //                       TextButton(
// //                         onPressed: _pickImages,
// //                         child: const Text('Change'),
// //                       ),
// //                     ],
// //                   ),
// //                   SizedBox(height: r.getSpacing(12)),
// //                   Container(
// //                     height: 80,
// //                     child: ListView.builder(
// //                       scrollDirection: Axis.horizontal,
// //                       itemCount: _selectedImages.length,
// //                       itemBuilder: (context, index) {
// //                         return Container(
// //                           margin: const EdgeInsets.only(right: 8),
// //                           width: 80,
// //                           height: 80,
// //                           decoration: BoxDecoration(
// //                             borderRadius: BorderRadius.circular(8),
// //                             border: Border.all(color: Colors.grey.shade300),
// //                           ),
// //                           child: ClipRRect(
// //                             borderRadius: BorderRadius.circular(8),
// //                             child: Image.file(
// //                               File(_selectedImages[index].path),
// //                               fit: BoxFit.cover,
// //                             ),
// //                           ),
// //                         );
// //                       },
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //           ],
// //         ),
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
// //         prefixIcon: icon != null ? Icon(icon, color: const Color(0xFF3B82F6)) : null,
// //         suffixIcon: suffixIcon != null ? Icon(suffixIcon, color: Colors.grey.shade500) : null,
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
// //         fillColor: Colors.white,
// //         contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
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
// //         prefixIcon: icon != null ? Icon(icon, color: const Color(0xFF3B82F6)) : null,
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
// //         fillColor: Colors.white,
// //         contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
// //       ),
// //       items: items.map<DropdownMenuItem<T>>((T item) {
// //         return DropdownMenuItem<T>(
// //           value: item,
// //           child: Text(
// //             item.toString(),
// //             style: const TextStyle(fontSize: 14),
// //           ),
// //         );
// //       }).toList(),
// //       onChanged: readOnly ? null : onChanged,
// //     );
// //   }
// // }
// import 'package:flutter/material.dart';
// import 'package:vertical_living/models/organization.dart';
// import 'package:vertical_living/services/tools/tool_master_service.dart';
// import 'package:vertical_living/theme/app_colors.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'package:intl/intl.dart';
// import 'package:image_picker/image_picker.dart';
// import 'dart:io';
// import 'package:vertical_living/services/tools/tool_room_service.dart';

// class RegisterToolPages extends StatefulWidget {
//   final Organization organization;

//   const RegisterToolPages({super.key, required this.organization});

//   @override
//   State<RegisterToolPages> createState() => _RegisterToolPagesState();
// }

// class _RegisterToolPagesState extends State<RegisterToolPages> {
//   // Identity
//   final TextEditingController _toolNameController = TextEditingController();
//   final TextEditingController _brandController = TextEditingController();
//   final TextEditingController _modelNumberController = TextEditingController();

//   // Procurement
//   final TextEditingController _purchaseDateController = TextEditingController();
//   final TextEditingController _purchaseValueController =
//       TextEditingController();
//   final TextEditingController _remarksController = TextEditingController();

//   // Warranty
//   final TextEditingController _warrantyExpiresController =
//       TextEditingController();
//   final TextEditingController _warrantyDurController = TextEditingController();
//   final TextEditingController _serviceLocationController =
//       TextEditingController();
//   final TextEditingController _warrantyPolicyController =
//       TextEditingController();

//   // Tool Log
//   final TextEditingController _logNoteController = TextEditingController();

//   String? _selectedCategory;
//   String? _selectedConditionalStatus;
//   String? _selectedSearchRoom;

//   List<XFile> _selectedImages = [];
//   List<XFile> _warrantyImages = [];
//   final List<Map<String, String>> _logEntries = [];

//   bool _isUploading = false;
//   final ImagePicker _picker = ImagePicker();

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
//   @override
//   void initState() {
//     super.initState();
//     _fetchToolRooms();
//   }

//   final List<String> _conditionalStatuses = ['New', 'Good', 'Repair'];
//   List<String> _searchRooms = [];
//   bool _isLoadingRooms = false;
//   Future<void> _fetchToolRooms() async {
//     setState(() => _isLoadingRooms = true);

//     try {
//       final String organizationId = widget.organization.id;
//       final response = await ToolRoomService.getAllToolRooms(
//         organizationId: organizationId,
//       );

//       print("ROOM RESPONSE: $response");

//       if (response['ok'] == true) {
//         final List rooms = response['data'] ?? [];

//         setState(() {
//           _searchRooms = rooms
//               .map<String>((room) => room['toolRoomName'].toString())
//               .toList();
//         });

//         print("ROOMS: $_searchRooms");
//       } else {
//         ToastHelper.showError(
//           response['message'] ?? 'Failed to load tool rooms',
//         );
//       }
//     } catch (e) {
//       print("ROOM FETCH ERROR: $e");
//       ToastHelper.showError('Failed to load tool rooms');
//     } finally {
//       setState(() => _isLoadingRooms = false);
//     }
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
//     _warrantyDurController.dispose(); // ← ADD THIS
//     _serviceLocationController.dispose();
//     _warrantyPolicyController.dispose();
//     _logNoteController.dispose();
//     super.dispose();
//   }

//   Future<void> _registerTool() async {
//     final String organizationId = widget.organization.id;
//     if (_toolNameController.text.isEmpty || _selectedCategory == null) {
//       ToastHelper.showError('Tool Name and Category are required.');
//       return;
//     }
//     setState(() => _isUploading = true);
//     try {
//       final filePaths = _selectedImages.map((i) => i.path).toList();
//       final response = await ToolMasterService.createTool(
//         organizationId: organizationId,
//         toolName: _toolNameController.text,
//         toolCategory: _selectedCategory!,
//         brand: _brandController.text.isNotEmpty ? _brandController.text : null,
//         modelNumber: _modelNumberController.text.isNotEmpty
//             ? _modelNumberController.text
//             : null,
//         purchaseDate: _purchaseDateController.text.isNotEmpty
//             ? _purchaseDateController.text
//             : null,
//         purchaseValue: double.tryParse(_purchaseValueController.text),
//         remarks: _remarksController.text.isNotEmpty
//             ? _remarksController.text
//             : null,
//         filePaths: filePaths.isNotEmpty ? filePaths : null,
//         warrantyDate: _warrantyExpiresController.text.isNotEmpty
//             ? _dispToIso(_warrantyExpiresController.text)
//             : null,
//         warrantyDuration: _warrantyDurController.text.isNotEmpty
//             ? _warrantyDurController.text
//             : null,
//         serviceLocation: _serviceLocationController.text.isNotEmpty
//             ? _serviceLocationController.text
//             : null,
//         warrantyDetails: _warrantyPolicyController.text.isNotEmpty
//             ? _warrantyPolicyController.text
//             : null,
//       );
//       if (response['ok'] == true) {
//         ToastHelper.showSuccess('Tool registered successfully!');
//         Navigator.pop(context);
//       } else {
//         ToastHelper.showError(
//           response['message'] ?? 'Failed to register tool.',
//         );
//       }
//     } catch (e) {
//       ToastHelper.showError('Failed to register tool: $e');
//     } finally {
//       setState(() => _isUploading = false);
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

//   Future<void> _pickImages() async {
//     try {
//       final images = await _picker.pickMultiImage();
//       setState(() => _selectedImages = images);
//     } catch (e) {
//       ToastHelper.showError('Failed to pick images');
//     }
//   }

//   Future<void> _pickWarrantyImages() async {
//     try {
//       final images = await _picker.pickMultiImage();
//       setState(() => _warrantyImages = images);
//     } catch (e) {
//       ToastHelper.showError('Failed to pick images');
//     }
//   }

//   void _addLogEntry() {
//     final note = _logNoteController.text.trim();
//     if (note.isEmpty) return;
//     setState(() {
//       _logEntries.insert(0, {
//         'note': note,
//         'date': DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now()),
//       });
//       _logNoteController.clear();
//     });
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

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.bgItem,
//       appBar: AppBar(
//         backgroundColor: AppColors.bgItem,
//         elevation: 0,
//         titleSpacing: 0,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: AppColors.textSecond),
//           onPressed: () => Navigator.pop(context),
//         ),
//         title: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             const Text(
//               'Register Tool',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: 17,
//                 fontWeight: FontWeight.w600,
//                 color: AppColors.textPrimary,
//               ),
//             ),
//             ShaderMask(
//               shaderCallback: (b) => AppColors.gradient.createShader(b),
//               child: const Text(
//                 'Add a new tool to the registry',
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: 11,
//                   color: Colors.white,
//                   fontWeight: FontWeight.w400,
//                 ),
//               ),
//             ),
//           ],
//         ),
//         actions: [
//           Padding(
//             padding: const EdgeInsets.only(right: 14),
//             child: GestureDetector(
//               onTap: _isUploading ? null : _registerTool,
//               child: Container(
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 14,
//                   vertical: 7,
//                 ),
//                 decoration: BoxDecoration(
//                   gradient: _isUploading ? null : AppColors.gradient,
//                   color: _isUploading
//                       ? AppColors.textMuted.withOpacity(0.15)
//                       : null,
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//                 child: Row(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     if (_isUploading)
//                       const SizedBox(
//                         width: 13,
//                         height: 13,
//                         child: CircularProgressIndicator(
//                           strokeWidth: 2,
//                           color: AppColors.textMuted,
//                         ),
//                       )
//                     else
//                       const Icon(
//                         Icons.save_outlined,
//                         color: Colors.white,
//                         size: 14,
//                       ),
//                     const SizedBox(width: 5),
//                     Text(
//                       _isUploading ? 'Saving...' : 'Save',
//                       style: TextStyle(
//                         fontFamily: 'Poppins',
//                         fontSize: 12,
//                         fontWeight: FontWeight.w600,
//                         color: _isUploading
//                             ? AppColors.textMuted
//                             : Colors.white,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             _sectionHeader('IDENTITY & BRAND', Icons.info_outline),
//             const SizedBox(height: 12),
//             _card(_buildIdentitySection()),
//             const SizedBox(height: 20),

//             _sectionHeader('PROCUREMENT', Icons.receipt_long_outlined),
//             const SizedBox(height: 12),
//             _card(_buildProcurementSection()),
//             const SizedBox(height: 20),

//             _sectionHeader('NOTES & REMARKS', Icons.note_outlined),
//             const SizedBox(height: 12),
//             _card(
//               _buildTextField(
//                 controller: _remarksController,
//                 label: 'Remarks & Maintenance Notes',
//                 hint: 'Describe current condition or missing accessories...',
//                 icon: Icons.note_outlined,
//                 maxLines: 4,
//               ),
//             ),
//             const SizedBox(height: 20),

//             _sectionHeader('WARRANTY & SERVICE', Icons.verified_outlined),
//             const SizedBox(height: 12),
//             _card(_buildWarrantySection()),
//             const SizedBox(height: 20),

//             _sectionHeader('WARRANTY MEDIA', Icons.cloud_upload_outlined),
//             const SizedBox(height: 12),
//             _buildWarrantyMediaSection(),
//             const SizedBox(height: 20),

//             _sectionHeader('TOOL PHOTOS', Icons.photo_library_outlined),
//             const SizedBox(height: 12),
//             _buildToolPhotosSection(),
//             const SizedBox(height: 20),

//             _sectionHeader('TOOL LOG HISTORY', Icons.history_outlined),
//             const SizedBox(height: 12),
//             _buildLogHistorySection(),
//           ],
//         ),
//       ),
//     );
//   }

//   // ── Helpers ───────────────────────────────────────────────────────────────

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

//   Widget _gradientAddBtn(VoidCallback onTap) => GestureDetector(
//     onTap: onTap,
//     child: Container(
//       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
//       decoration: BoxDecoration(
//         gradient: AppColors.gradient,
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: const Row(
//         children: [
//           Icon(Icons.add, color: Colors.white, size: 12),
//           SizedBox(width: 4),
//           Text(
//             'ADD',
//             style: TextStyle(
//               fontFamily: 'Poppins',
//               fontSize: 10,
//               fontWeight: FontWeight.w700,
//               color: Colors.white,
//             ),
//           ),
//         ],
//       ),
//     ),
//   );

//   Widget _emptyBox(String text) => Container(
//     width: double.infinity,
//     padding: const EdgeInsets.symmetric(vertical: 20),
//     decoration: BoxDecoration(
//       color: AppColors.bgItem,
//       borderRadius: BorderRadius.circular(10),
//       border: Border.all(color: AppColors.borderColor.withOpacity(0.15)),
//     ),
//     child: Center(
//       child: Text(
//         text,
//         style: const TextStyle(
//           fontFamily: 'Poppins',
//           fontSize: 12,
//           color: AppColors.textMuted,
//         ),
//       ),
//     ),
//   );

//   // ── Sections ──────────────────────────────────────────────────────────────

//   Widget _buildIdentitySection() => Column(
//     children: [
//       _buildTextField(
//         controller: _toolNameController,
//         label: 'Tool Name',
//         hint: 'e.g., Bosch Hammer Drill',
//         icon: Icons.build_outlined,
//       ),
//       const SizedBox(height: 14),
//       _buildDropdown(
//         value: _selectedCategory,
//         label: 'Category',
//         hint: 'Select category',
//         items: _categories,
//         onChanged: (v) => setState(() => _selectedCategory = v),
//         icon: Icons.category_outlined,
//       ),
//       const SizedBox(height: 14),
//       _buildTextField(
//         controller: _brandController,
//         label: 'Brand',
//         hint: 'Enter brand name',
//         icon: Icons.business_outlined,
//       ),
//       const SizedBox(height: 14),
//       _buildTextField(
//         controller: _modelNumberController,
//         label: 'Model Number',
//         hint: 'Required for issue',
//         icon: Icons.confirmation_number_outlined,
//       ),
//       const SizedBox(height: 14),
//       _buildDropdown(
//         value: _selectedConditionalStatus,
//         label: 'Condition Status',
//         hint: 'Select status',
//         items: _conditionalStatuses,
//         onChanged: (v) => setState(() => _selectedConditionalStatus = v),
//         icon: Icons.info_outline,
//       ),
//       const SizedBox(height: 14),
//       _buildDropdown(
//         value: _selectedSearchRoom,
//         label: 'Storage Location',
//         hint: 'Select location',
//         items: _searchRooms,
//         onChanged: (v) => setState(() => _selectedSearchRoom = v),
//         icon: Icons.location_on_outlined,
//       ),
//     ],
//   );

//   Widget _buildProcurementSection() => Column(
//     children: [
//       _buildTextField(
//         controller: _purchaseDateController,
//         label: 'Purchase Date',
//         hint: 'dd-mm-yyyy',
//         icon: Icons.event_outlined,
//         suffixIcon: Icons.calendar_today_outlined,
//         readOnly: true,
//         onTap: () async {
//           final d = await _pickDate();
//           if (d != null)
//             setState(
//               () => _purchaseDateController.text = DateFormat(
//                 'dd-MM-yyyy',
//               ).format(d),
//             );
//         },
//       ),
//       const SizedBox(height: 14),
//       _buildTextField(
//         controller: _purchaseValueController,
//         label: 'Purchase Value (₹)',
//         hint: 'Enter purchase amount',
//         icon: Icons.currency_rupee_outlined,
//         keyboardType: TextInputType.number,
//       ),
//     ],
//   );

//   Widget _buildWarrantySection() => Column(
//     children: [
//       _buildTextField(
//         controller: _warrantyExpiresController,
//         label: 'Warranty Expiry Date',
//         hint: 'dd-mm-yyyy',
//         icon: Icons.event_outlined,
//         suffixIcon: Icons.calendar_today_outlined,
//         readOnly: true,
//         onTap: () async {
//           final d = await _pickDate();
//           if (d != null)
//             setState(
//               () => _warrantyExpiresController.text = DateFormat(
//                 'dd-MM-yyyy',
//               ).format(d),
//             );
//         },
//       ),
//       const SizedBox(height: 14),
//       _buildTextField(
//         controller: _warrantyDurController, // add this controller
//         label: 'Warranty Duration',
//         hint: 'e.g. 1 Year, 6 Months',
//         icon: Icons.timelapse_outlined,
//       ),
//       const SizedBox(height: 14),
//       _buildTextField(
//         controller: _serviceLocationController,
//         label: 'Service Location / Center',
//         hint: 'e.g. Authorized Bosch Center',
//         icon: Icons.location_on_outlined,
//       ),
//       const SizedBox(height: 14),
//       _buildTextField(
//         controller: _warrantyPolicyController,
//         label: 'Warranty Policy Details',
//         hint: 'e.g. 1 Year limited warranty on motor',
//         icon: Icons.shield_outlined,
//         maxLines: 3,
//       ),
//     ],
//   );
//   Widget _buildWarrantyMediaSection() => _card(
//     Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         // Photo proofs
//         Row(
//           children: [
//             const Text(
//               'PHOTO PROOFS',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: 10,
//                 fontWeight: FontWeight.w700,
//                 letterSpacing: 1.0,
//                 color: AppColors.textSecond,
//               ),
//             ),
//             const Spacer(),
//             _gradientAddBtn(_pickWarrantyImages),
//           ],
//         ),
//         const SizedBox(height: 10),
//         _warrantyImages.isEmpty
//             ? _emptyBox('No image proofs uploaded.')
//             : SizedBox(
//                 height: 72,
//                 child: ListView.builder(
//                   scrollDirection: Axis.horizontal,
//                   itemCount: _warrantyImages.length,
//                   itemBuilder: (_, i) => Container(
//                     margin: const EdgeInsets.only(right: 8),
//                     width: 72,
//                     height: 72,
//                     decoration: BoxDecoration(
//                       borderRadius: BorderRadius.circular(10),
//                       border: Border.all(
//                         color: AppColors.borderColor.withOpacity(0.2),
//                       ),
//                     ),
//                     child: ClipRRect(
//                       borderRadius: BorderRadius.circular(10),
//                       child: Image.file(
//                         File(_warrantyImages[i].path),
//                         fit: BoxFit.cover,
//                       ),
//                     ),
//                   ),
//                 ),
//               ),

//         const SizedBox(height: 16),
//         Container(height: 1, color: Colors.black.withOpacity(0.05)),
//         const SizedBox(height: 16),

//         // Document proofs
//         Row(
//           children: [
//             const Text(
//               'DOCUMENT PROOFS (PDF)',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: 10,
//                 fontWeight: FontWeight.w700,
//                 letterSpacing: 1.0,
//                 color: AppColors.textSecond,
//               ),
//             ),
//             const Spacer(),
//             _gradientAddBtn(
//               () => ToastHelper.showError('PDF picker not yet connected.'),
//             ),
//           ],
//         ),
//         const SizedBox(height: 10),
//         _emptyBox('No PDF documents found.'),
//       ],
//     ),
//   );

//   Widget _buildToolPhotosSection() => GestureDetector(
//     onTap: _isUploading ? null : _pickImages,
//     child: Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(
//           color: _selectedImages.isNotEmpty
//               ? AppColors.accentBlue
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
//       child: _selectedImages.isEmpty
//           ? Column(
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
//             )
//           : Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   children: [
//                     ShaderMask(
//                       shaderCallback: (b) => AppColors.gradient.createShader(b),
//                       child: const Icon(
//                         Icons.check_circle,
//                         color: Colors.white,
//                         size: 16,
//                       ),
//                     ),
//                     const SizedBox(width: 8),
//                     ShaderMask(
//                       shaderCallback: (b) => AppColors.gradient.createShader(b),
//                       child: Text(
//                         '${_selectedImages.length} image${_selectedImages.length == 1 ? '' : 's'} selected',
//                         style: const TextStyle(
//                           fontFamily: 'Poppins',
//                           fontSize: 13,
//                           fontWeight: FontWeight.w600,
//                           color: Colors.white,
//                         ),
//                       ),
//                     ),
//                     const Spacer(),
//                     GestureDetector(
//                       onTap: _pickImages,
//                       child: ShaderMask(
//                         shaderCallback: (b) =>
//                             AppColors.gradient.createShader(b),
//                         child: const Text(
//                           'Change',
//                           style: TextStyle(
//                             fontFamily: 'Poppins',
//                             fontSize: 12,
//                             fontWeight: FontWeight.w600,
//                             color: Colors.white,
//                           ),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 12),
//                 SizedBox(
//                   height: 80,
//                   child: ListView.builder(
//                     scrollDirection: Axis.horizontal,
//                     itemCount: _selectedImages.length,
//                     itemBuilder: (_, i) => Container(
//                       margin: const EdgeInsets.only(right: 8),
//                       width: 80,
//                       height: 80,
//                       decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(10),
//                         border: Border.all(
//                           color: AppColors.borderColor.withOpacity(0.2),
//                         ),
//                       ),
//                       child: ClipRRect(
//                         borderRadius: BorderRadius.circular(10),
//                         child: Image.file(
//                           File(_selectedImages[i].path),
//                           fit: BoxFit.cover,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//     ),
//   );

//   Widget _buildLogHistorySection() => Column(
//     children: [
//       _card(
//         Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text(
//               'Add Log Entry',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: 12,
//                 fontWeight: FontWeight.w600,
//                 color: AppColors.textSecond,
//               ),
//             ),
//             const SizedBox(height: 10),
//             Row(
//               crossAxisAlignment: CrossAxisAlignment.end,
//               children: [
//                 Expanded(
//                   child: _buildTextField(
//                     controller: _logNoteController,
//                     label: 'Log Note',
//                     hint: 'e.g. Sent for servicing, blade replaced...',
//                     icon: Icons.edit_note_outlined,
//                     maxLines: 2,
//                   ),
//                 ),
//                 const SizedBox(width: 10),
//                 GestureDetector(
//                   onTap: _addLogEntry,
//                   child: Container(
//                     height: 48,
//                     width: 48,
//                     decoration: BoxDecoration(
//                       gradient: AppColors.gradient,
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: const Icon(
//                       Icons.add_rounded,
//                       color: Colors.white,
//                       size: 22,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//       const SizedBox(height: 12),
//       if (_logEntries.isEmpty)
//         Container(
//           width: double.infinity,
//           padding: const EdgeInsets.symmetric(vertical: 28),
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(14),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withOpacity(0.03),
//                 blurRadius: 6,
//                 offset: const Offset(0, 2),
//               ),
//             ],
//           ),
//           child: const Column(
//             children: [
//               Icon(Icons.history, size: 32, color: AppColors.textMuted),
//               SizedBox(height: 8),
//               Text(
//                 'No log entries yet.',
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: 12,
//                   color: AppColors.textMuted,
//                 ),
//               ),
//             ],
//           ),
//         )
//       else
//         ...List.generate(_logEntries.length, (i) {
//           final entry = _logEntries[i];
//           return Container(
//             margin: const EdgeInsets.only(bottom: 10),
//             padding: const EdgeInsets.all(14),
//             decoration: BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.circular(12),
//               border: Border.all(
//                 color: AppColors.borderColor.withOpacity(0.12),
//               ),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.black.withOpacity(0.03),
//                   blurRadius: 6,
//                   offset: const Offset(0, 2),
//                 ),
//               ],
//             ),
//             child: Row(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Container(
//                   width: 34,
//                   height: 34,
//                   decoration: BoxDecoration(
//                     color: AppColors.accentBlue.withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                   child: const Icon(
//                     Icons.history_outlined,
//                     size: 16,
//                     color: AppColors.accentBlue,
//                   ),
//                 ),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         entry['note'] ?? '',
//                         style: const TextStyle(
//                           fontFamily: 'Poppins',
//                           fontSize: 13,
//                           fontWeight: FontWeight.w500,
//                           color: AppColors.textPrimary,
//                         ),
//                       ),
//                       const SizedBox(height: 3),
//                       Text(
//                         entry['date'] ?? '',
//                         style: const TextStyle(
//                           fontFamily: 'Poppins',
//                           fontSize: 10,
//                           color: AppColors.textMuted,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 GestureDetector(
//                   onTap: () => setState(() => _logEntries.removeAt(i)),
//                   child: const Icon(
//                     Icons.close_rounded,
//                     size: 16,
//                     color: AppColors.textMuted,
//                   ),
//                 ),
//               ],
//             ),
//           );
//         }),
//     ],
//   );

//   // ── Field widgets ─────────────────────────────────────────────────────────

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
//       fillColor: AppColors.bgItem,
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
//       fillColor: AppColors.bgItem,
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
//     onChanged: onChanged,
//   );
// }
import 'package:flutter/material.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/services/tools/tool_master_service.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:vertical_living/services/tools/tool_room_service.dart';

class RegisterToolPages extends StatefulWidget {
  final Organization organization;

  const RegisterToolPages({super.key, required this.organization});

  @override
  State<RegisterToolPages> createState() => _RegisterToolPagesState();
}

class _RegisterToolPagesState extends State<RegisterToolPages> {
  // ── Controllers ────────────────────────────────────────────────────────────

  // Identity
  final _toolNameController = TextEditingController();
  final _brandController = TextEditingController();
  final _modelNumberController = TextEditingController();

  // Procurement
  final _purchaseDateController = TextEditingController();
  final _purchaseValueController = TextEditingController();
  final _remarksController = TextEditingController();

  // Warranty
  final _warrantyDateController = TextEditingController();
  final _warrantyDurController = TextEditingController();
  final _serviceLocationController = TextEditingController();
  final _warrantyPolicyController = TextEditingController();

  // Log
  final _logNoteController = TextEditingController();

  // ── State ──────────────────────────────────────────────────────────────────

  String? _selectedCategory;
  String? _selectedCondition;

  // Room: store both name (for display) and id (for API)
  String? _selectedRoomId;

  List<XFile> _selectedImages = [];
  List<XFile> _warrantyImages = [];
  final List<Map<String, String>> _logEntries = [];

  bool _isUploading = false;
  bool _isLoadingRooms = false;

  // Each entry: {'id': '...', 'name': '...'}
  List<Map<String, String>> _rooms = [];

  final ImagePicker _picker = ImagePicker();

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

  final _conditions = ['New', 'Good', 'Repair'];

  // ── Lifecycle ──────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    _fetchToolRooms();
  }

  @override
  void dispose() {
    _toolNameController.dispose();
    _brandController.dispose();
    _modelNumberController.dispose();
    _purchaseDateController.dispose();
    _purchaseValueController.dispose();
    _remarksController.dispose();
    _warrantyDateController.dispose();
    _warrantyDurController.dispose();
    _serviceLocationController.dispose();
    _warrantyPolicyController.dispose();
    _logNoteController.dispose();
    super.dispose();
  }

  // ── Rooms ──────────────────────────────────────────────────────────────────

  Future<void> _fetchToolRooms() async {
    setState(() => _isLoadingRooms = true);
    try {
      final res = await ToolRoomService.getAllToolRooms(
        organizationId: widget.organization.id,
      );
      if (res['ok'] == true) {
        final List raw = res['data'] ?? [];
        setState(() {
          _rooms = raw
              .map<Map<String, String>>(
                (r) => {
                  'id': r['_id']?.toString() ?? '',
                  'name': r['toolRoomName']?.toString() ?? '',
                },
              )
              .toList();
        });
      } else {
        ToastHelper.showError(res['message'] ?? 'Failed to load tool rooms');
      }
    } catch (e) {
      debugPrint('Room fetch error: $e');
      ToastHelper.showError('Failed to load tool rooms');
    } finally {
      setState(() => _isLoadingRooms = false);
    }
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  String _dispToIso(String d) {
    if (d.isEmpty) return '';
    try {
      return DateFormat('yyyy-MM-dd').format(DateFormat('dd-MM-yyyy').parse(d));
    } catch (_) {
      return '';
    }
  }

  Future<DateTime?> _pickDate() => showDatePicker(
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

  // ── Register ───────────────────────────────────────────────────────────────

  Future<void> _registerTool() async {
    if (_toolNameController.text.trim().isEmpty || _selectedCategory == null) {
      ToastHelper.showError('Tool Name and Category are required.');
      return;
    }

    // Debug — remove after confirming warranty fields are saving
    debugPrint(
      'WARRANTY DEBUG:'
      ' dur="${_warrantyDurController.text}"'
      ' loc="${_serviceLocationController.text}"'
      ' details="${_warrantyPolicyController.text}"'
      ' date="${_warrantyDateController.text}"',
    );

    setState(() => _isUploading = true);
    try {
      final filePaths = _selectedImages.map((i) => i.path).toList();
      debugPrint('WARRANTY DATE: ${_warrantyDateController.text}');
      debugPrint('WARRANTY DUR: ${_warrantyDurController.text}');
      debugPrint('WARRANTY LOC: ${_serviceLocationController.text}');
      debugPrint('WARRANTY DETAILS: ${_warrantyPolicyController.text}');

      final response = await ToolMasterService.createTool(
        organizationId: widget.organization.id,
        toolName: _toolNameController.text.trim(),
        toolCategory: _selectedCategory!,
        brand: _brandController.text.trim().isNotEmpty
            ? _brandController.text.trim()
            : null,
        modelNumber: _modelNumberController.text.trim().isNotEmpty
            ? _modelNumberController.text.trim()
            : null,
        purchaseDate: _purchaseDateController.text.isNotEmpty
            ? _dispToIso(_purchaseDateController.text)
            : null,
        purchaseValue: double.tryParse(_purchaseValueController.text),
        remarks: _remarksController.text.trim().isNotEmpty
            ? _remarksController.text.trim()
            : null,
        toolRoomId: _selectedRoomId,
        filePaths: _selectedImages.isNotEmpty
            ? _selectedImages.map((i) => i.path).toList()
            : null,
        warrantyDuration: _warrantyDurController.text.trim().isNotEmpty
            ? _warrantyDurController.text.trim()
            : null,
        serviceLocation: _serviceLocationController.text.trim().isNotEmpty
            ? _serviceLocationController.text.trim()
            : null,
        warrentyDetails: _warrantyPolicyController.text.trim().isNotEmpty
            ? _warrantyPolicyController.text.trim()
            : null,
      );

      if (response['ok'] == true) {
        ToastHelper.showSuccess('Tool registered successfully!');
        Navigator.pop(context);
      } else {
        ToastHelper.showError(
          response['message'] ?? 'Failed to register tool.',
        );
      }
    } catch (e) {
      debugPrint('Register error: $e');
      ToastHelper.showError('Failed to register tool: $e');
    } finally {
      setState(() => _isUploading = false);
    }
  }

  // ── Image pickers ──────────────────────────────────────────────────────────

  Future<void> _pickImages() async {
    try {
      final imgs = await _picker.pickMultiImage();
      setState(() => _selectedImages = imgs);
    } catch (_) {
      ToastHelper.showError('Failed to pick images');
    }
  }

  Future<void> _pickWarrantyImages() async {
    try {
      final imgs = await _picker.pickMultiImage();
      setState(() => _warrantyImages = imgs);
    } catch (_) {
      ToastHelper.showError('Failed to pick images');
    }
  }

  // ── Log ────────────────────────────────────────────────────────────────────

  void _addLogEntry() {
    final note = _logNoteController.text.trim();
    if (note.isEmpty) return;
    setState(() {
      _logEntries.insert(0, {
        'note': note,
        'date': DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now()),
      });
      _logNoteController.clear();
    });
  }

  // ══════════════════════════════════════════════════════════════════════════
  // BUILD
  // ══════════════════════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.bgItem,
    appBar: _appBar(),
    body: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
              ctrl: _remarksController,
              label: 'Remarks & Maintenance Notes',
              hint: 'Describe current condition or missing accessories...',
              icon: Icons.note_outlined,
              maxLines: 4,
            ),
          ),
          const SizedBox(height: 20),

          _sec('WARRANTY & SERVICE', Icons.verified_outlined),
          const SizedBox(height: 12),
          _card(_warrantySection()),
          const SizedBox(height: 20),

          _sec('WARRANTY MEDIA', Icons.cloud_upload_outlined),
          const SizedBox(height: 12),
          _warrantyMediaSection(),
          const SizedBox(height: 20),

          _sec('TOOL PHOTOS', Icons.photo_library_outlined),
          const SizedBox(height: 12),
          _toolPhotosSection(),
          const SizedBox(height: 20),

          _sec('TOOL LOG HISTORY', Icons.history_outlined),
          const SizedBox(height: 12),
          _logHistorySection(),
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
          'Register Tool',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        ShaderMask(
          shaderCallback: (b) => AppColors.gradient.createShader(b),
          child: const Text(
            'Add a new tool to the registry',
            style: TextStyle(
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
      Padding(
        padding: const EdgeInsets.only(right: 14),
        child: GestureDetector(
          onTap: _isUploading ? null : _registerTool,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              gradient: _isUploading ? null : AppColors.gradient,
              color: _isUploading
                  ? AppColors.textMuted.withOpacity(0.15)
                  : null,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_isUploading)
                  const SizedBox(
                    width: 13,
                    height: 13,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.textMuted,
                    ),
                  )
                else
                  const Icon(
                    Icons.save_outlined,
                    color: Colors.white,
                    size: 14,
                  ),
                const SizedBox(width: 5),
                Text(
                  _isUploading ? 'Saving...' : 'Save',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _isUploading ? AppColors.textMuted : Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ],
  );

  // ── Section header ─────────────────────────────────────────────────────────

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

  Widget _addBtn(VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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
  );

  // ── Content sections ───────────────────────────────────────────────────────

  Widget _identitySection() => Column(
    children: [
      _field(
        ctrl: _toolNameController,
        label: 'Tool Name',
        hint: 'e.g., Bosch Hammer Drill',
        icon: Icons.build_outlined,
      ),
      const SizedBox(height: 14),
      _drop<String>(
        value: _selectedCategory,
        label: 'Category',
        hint: 'Select category',
        items: _categories,
        onChanged: (v) => setState(() => _selectedCategory = v),
        icon: Icons.category_outlined,
      ),
      const SizedBox(height: 14),
      _field(
        ctrl: _brandController,
        label: 'Brand',
        hint: 'Enter brand name',
        icon: Icons.business_outlined,
      ),
      const SizedBox(height: 14),
      _field(
        ctrl: _modelNumberController,
        label: 'Model Number',
        hint: 'Required for issue',
        icon: Icons.confirmation_number_outlined,
      ),
      const SizedBox(height: 14),
      _drop<String>(
        value: _selectedCondition,
        label: 'Condition Status',
        hint: 'Select status',
        items: _conditions,
        onChanged: (v) => setState(() => _selectedCondition = v),
        icon: Icons.info_outline,
      ),
      const SizedBox(height: 14),
      // Room dropdown — value is the room _id, display is the name
      DropdownButtonFormField<String>(
        value: _selectedRoomId,
        isExpanded: true,
        dropdownColor: Colors.white,
        style: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 13,
          color: AppColors.textPrimary,
        ),
        decoration: _dec(
          'Storage Location',
          'Select location',
          Icons.location_on_outlined,
          null,
          false,
        ),
        items: _rooms
            .map(
              (r) => DropdownMenuItem<String>(
                value: r['id'],
                child: Text(
                  r['name']!,
                  style: const TextStyle(fontFamily: 'Poppins', fontSize: 13),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            )
            .toList(),
        onChanged: (id) => setState(() => _selectedRoomId = id),
      ),
    ],
  );

  Widget _procurementSection() => Column(
    children: [
      _field(
        ctrl: _purchaseDateController,
        label: 'Purchase Date',
        hint: 'dd-mm-yyyy',
        icon: Icons.event_outlined,
        suffixIcon: Icons.calendar_today_outlined,
        readOnly: true,
        onTap: () async {
          final d = await _pickDate();
          if (d != null)
            setState(
              () => _purchaseDateController.text = DateFormat(
                'dd-MM-yyyy',
              ).format(d),
            );
        },
      ),
      const SizedBox(height: 14),
      _field(
        ctrl: _purchaseValueController,
        label: 'Purchase Value (₹)',
        hint: 'Enter purchase amount',
        icon: Icons.currency_rupee_outlined,
        keyboardType: TextInputType.number,
      ),
    ],
  );

  Widget _warrantySection() => Column(
    children: [
      _field(
        ctrl: _warrantyDateController,
        label: 'Warranty Expiry Date',
        hint: 'dd-mm-yyyy',
        icon: Icons.event_outlined,
        suffixIcon: Icons.calendar_today_outlined,
        readOnly: true,
        onTap: () async {
          final d = await _pickDate();
          if (d != null)
            setState(
              () => _warrantyDateController.text = DateFormat(
                'dd-MM-yyyy',
              ).format(d),
            );
        },
      ),
      const SizedBox(height: 14),
      _field(
        ctrl: _warrantyDurController,
        label: 'Warranty Duration',
        hint: 'e.g. 1 Year, 6 Months',
        icon: Icons.timelapse_outlined,
      ),
      const SizedBox(height: 14),
      _field(
        ctrl: _serviceLocationController,
        label: 'Service Location / Center',
        hint: 'e.g. Authorized Bosch Center',
        icon: Icons.location_on_outlined,
      ),
      const SizedBox(height: 14),
      _field(
        ctrl: _warrantyPolicyController,
        label: 'Warranty Policy Details',
        hint: 'e.g. 1 Year limited warranty on motor',
        icon: Icons.shield_outlined,
        maxLines: 3,
      ),
    ],
  );

  Widget _warrantyMediaSection() => _card(
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
            _addBtn(_pickWarrantyImages),
          ],
        ),
        const SizedBox(height: 10),
        _warrantyImages.isEmpty
            ? _emptyBox('No image proofs uploaded.')
            : SizedBox(
                height: 72,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _warrantyImages.length,
                  itemBuilder: (_, i) => Container(
                    margin: const EdgeInsets.only(right: 8),
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.borderColor.withOpacity(0.2),
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.file(
                        File(_warrantyImages[i].path),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              ),
        const SizedBox(height: 16),
        Container(height: 1, color: Colors.black.withOpacity(0.05)),
        const SizedBox(height: 16),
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
            _addBtn(() => ToastHelper.showError('PDF picker coming soon.')),
          ],
        ),
        const SizedBox(height: 10),
        _emptyBox('No PDF documents found.'),
      ],
    ),
  );

  Widget _toolPhotosSection() => GestureDetector(
    onTap: _isUploading ? null : _pickImages,
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _selectedImages.isNotEmpty
              ? AppColors.accentBlue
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
      child: _selectedImages.isEmpty
          ? Column(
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
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ShaderMask(
                      shaderCallback: (b) => AppColors.gradient.createShader(b),
                      child: const Icon(
                        Icons.check_circle,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                    const SizedBox(width: 8),
                    ShaderMask(
                      shaderCallback: (b) => AppColors.gradient.createShader(b),
                      child: Text(
                        '${_selectedImages.length} image${_selectedImages.length == 1 ? '' : 's'} selected',
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: _pickImages,
                      child: ShaderMask(
                        shaderCallback: (b) =>
                            AppColors.gradient.createShader(b),
                        child: const Text(
                          'Change',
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
                const SizedBox(height: 12),
                SizedBox(
                  height: 80,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _selectedImages.length,
                    itemBuilder: (_, i) => Container(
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
                        child: Image.file(
                          File(_selectedImages[i].path),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    ),
  );

  Widget _logHistorySection() => Column(
    children: [
      _card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Add Log Entry',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecond,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: _field(
                    ctrl: _logNoteController,
                    label: 'Log Note',
                    hint: 'e.g. Sent for servicing, blade replaced...',
                    icon: Icons.edit_note_outlined,
                    maxLines: 2,
                  ),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: _addLogEntry,
                  child: Container(
                    height: 48,
                    width: 48,
                    decoration: BoxDecoration(
                      gradient: AppColors.gradient,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.add_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      if (_logEntries.isEmpty)
        Container(
          width: double.infinity,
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
          child: const Column(
            children: [
              Icon(Icons.history, size: 32, color: AppColors.textMuted),
              SizedBox(height: 8),
              Text(
                'No log entries yet.',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        )
      else
        ...List.generate(_logEntries.length, (i) {
          final e = _logEntries[i];
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.borderColor.withOpacity(0.12),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: AppColors.accentBlue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.history_outlined,
                    size: 16,
                    color: AppColors.accentBlue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        e['note'] ?? '',
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        e['date'] ?? '',
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 10,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => setState(() => _logEntries.removeAt(i)),
                  child: const Icon(
                    Icons.close_rounded,
                    size: 16,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          );
        }),
    ],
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
  }) => DropdownButtonFormField<T>(
    value: value,
    isExpanded: true,
    dropdownColor: Colors.white,
    style: const TextStyle(
      fontFamily: 'Poppins',
      fontSize: 13,
      color: AppColors.textPrimary,
    ),
    decoration: _dec(label, hint, icon, null, false),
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
    onChanged: onChanged,
  );
}
