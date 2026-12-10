// import 'package:flutter/material.dart';
// import 'package:vertical_living/services/tools/tool_master_service.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/utils/toast_helper.dart';

// class ToolDetailsPage extends StatefulWidget {
//   final String toolId;

//   const ToolDetailsPage({Key? key, required this.toolId}) : super(key: key);

//   @override
//   State<ToolDetailsPage> createState() => _ToolDetailsPageState();
// }

// class _ToolDetailsPageState extends State<ToolDetailsPage> {
//   Map<String, dynamic>? _toolData;
//   bool _isLoading = true;
//   bool _isEditing = false;
//   bool _isSaving = false;

//   final TextEditingController _toolNameController = TextEditingController();
//   final TextEditingController _brandController = TextEditingController();
//   final TextEditingController _modelNumberController = TextEditingController();
//   final TextEditingController _purchaseDateController = TextEditingController();
//   final TextEditingController _purchaseValueController =
//       TextEditingController();
//   final TextEditingController _remarksController = TextEditingController();

//   String? _selectedCategory;
//   String? _selectedConditionalStatus;
//   String? _selectedSearchRoom;

//   final List<String> _categories = [
//     'Carpentry',
//     'Plumbing',
//     'Electrical',
//     'General',
//   ]; // Example categories
//   final List<String> _conditionalStatuses = [
//     'new',
//     'used',
//     'damaged',
//     'maintenance',
//   ]; // Example statuses
//   final List<String> _searchRooms = [
//     'Central Site Store',
//     'Warehouse A',
//     'Workshop B',
//   ]; // Example rooms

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
//       } else {
//         ToastHelper.showError('Failed to load tool details');
//       }
//     } catch (e) {
//       ToastHelper.showError('Failed to load tool details: $e');
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }

//   void _populateControllers() {
//     if (_toolData != null) {
//       _toolNameController.text = _toolData!['toolName'] ?? '';
//       _brandController.text = _toolData!['brand'] ?? '';
//       _modelNumberController.text = _toolData!['modelNumber'] ?? '';
//       _purchaseDateController.text = _toolData!['purchaseDate'] ?? '';
//       _purchaseValueController.text =
//           _toolData!['purchaseValue']?.toString() ?? '';
//       _remarksController.text = _toolData!['remarks'] ?? '';
//       _selectedCategory = _toolData!['toolCategory'];
//       _selectedConditionalStatus = _toolData!['conditionalStatus'];
//       _selectedSearchRoom =
//           _toolData!['toolRoomId']; // Assuming toolRoomId is the ID for the room
//     }
//   }

//   Future<void> _updateTool() async {
//     setState(() => _isSaving = true);
//     try {
//       final response = await ToolMasterService.updateToolContent(
//         id: widget.toolId,
//         toolName: _toolNameController.text.trim(),
//         brand: _brandController.text.trim(),
//         modelNumber: _modelNumberController.text.trim(),
//         purchaseDate: _purchaseDateController.text.trim(),
//         purchaseValue: double.tryParse(_purchaseValueController.text.trim()),
//         remarks: _remarksController.text.trim(),
//         toolCategory: _selectedCategory,
//         // conditionalStatus: _selectedConditionalStatus, // API doesn't have this field
//         toolRoomId: _selectedSearchRoom,
//       );

//       if (response['ok'] == true) {
//         ToastHelper.showSuccess('Tool updated successfully!');
//         setState(() => _isEditing = false);
//         _loadToolDetails(); // Reload to ensure latest data is displayed
//       } else {
//         ToastHelper.showError(response['message'] ?? 'Failed to update tool');
//       }
//     } catch (e) {
//       ToastHelper.showError('Failed to update tool: $e');
//     } finally {
//       setState(() => _isSaving = false);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final r = ResponsiveHelper(context);

//     return SafeArea(
//       child: Scaffold(
//         backgroundColor: const Color(0xFFF8FAFC),
//         appBar: AppBar(
//           title: Text(
//             'Tool Details',
//             style: TextStyle(
//               fontSize: r.getFontSize(18),
//               fontWeight: FontWeight.w600,
//               color: Colors.white,
//             ),
//           ),
//           backgroundColor: const Color(0xFF3B82F6),
//           elevation: 0,
//           iconTheme: const IconThemeData(color: Colors.white),
//           actions: [
//             if (!_isEditing)
//               Padding(
//                 padding: EdgeInsets.symmetric(horizontal: r.getSpacing(8)),
//                 child: ElevatedButton.icon(
//                   onPressed: () {
//                     setState(() {
//                       _isEditing = true;
//                     });
//                   },
//                   icon: const Icon(Icons.edit, color: Colors.white),
//                   label: const Text(
//                     'Edit Details',
//                     style: TextStyle(color: Colors.white),
//                   ),
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.blueAccent,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                   ),
//                 ),
//               ),
//           ],
//         ),
//         body: _isLoading
//             ? const Center(child: CircularProgressIndicator())
//             : _toolData == null
//             ? const Center(child: Text('No tool data available'))
//             : SingleChildScrollView(
//                 padding: r.getPagePadding(),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     _buildIdentityAndBrandSection(r),
//                     SizedBox(height: r.getSpacing(32)),
//                     _buildProcurementSection(r),
//                     SizedBox(height: r.getSpacing(32)),
//                     _buildRemarksSection(r),
//                     SizedBox(height: r.getSpacing(32)),
//                     _buildGallerySection(r),
//                     SizedBox(height: r.getSpacing(32)),
//                     _buildAddNewPhotosSection(r),
//                     SizedBox(height: r.getSpacing(32)),
//                     _buildCurrentStatusSection(r),
//                     SizedBox(height: r.getSpacing(32)),
//                     _buildToolLogHistorySection(r),
//                     SizedBox(height: r.getSpacing(40)),
//                     if (_isEditing) _buildActionButtons(r),
//                   ],
//                 ),
//               ),
//       ),
//     );
//   }

//   Widget _buildSectionHeader(ResponsiveHelper r, String title, IconData icon) {
//     return Row(
//       children: [
//         Container(
//           padding: const EdgeInsets.all(8),
//           decoration: BoxDecoration(
//             color: const Color(0xFF3B82F6).withOpacity(0.1),
//             borderRadius: BorderRadius.circular(8),
//           ),
//           child: Icon(
//             icon,
//             color: const Color(0xFF3B82F6),
//             size: r.getIconSize(20),
//           ),
//         ),
//         SizedBox(width: r.getSpacing(12)),
//         Text(
//           title,
//           style: TextStyle(
//             fontSize: r.getFontSize(18),
//             fontWeight: FontWeight.w600,
//             color: const Color(0xFF1F2937),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildTextInputField(
//     ResponsiveHelper r,
//     TextEditingController controller,
//     String labelText,
//     String hintText,
//     IconData icon,
//   ) {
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
//       child: TextFormField(
//         controller: controller,
//         enabled: _isEditing,
//         decoration: InputDecoration(
//           labelText: labelText,
//           hintText: hintText,
//           prefixIcon: Icon(icon, color: const Color(0xFF6B7280)),
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//             borderSide: BorderSide.none,
//           ),
//           filled: true,
//           fillColor: Colors.white,
//           contentPadding: EdgeInsets.all(r.getSpacing(16)),
//         ),
//       ),
//     );
//   }

//   Widget _buildDropdownField(
//     ResponsiveHelper r,
//     String? selectedValue,
//     List<String> items,
//     String labelText,
//     IconData icon,
//     Function(String?) onChanged,
//   ) {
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
//       child: DropdownButtonFormField<String>(
//         value: selectedValue,
//         onChanged: _isEditing ? onChanged : null,
//         decoration: InputDecoration(
//           labelText: labelText,
//           prefixIcon: Icon(icon, color: const Color(0xFF6B7280)),
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//             borderSide: BorderSide.none,
//           ),
//           filled: true,
//           fillColor: Colors.white,
//           contentPadding: EdgeInsets.all(r.getSpacing(16)),
//         ),
//         items: items
//             .map(
//               (item) =>
//                   DropdownMenuItem<String>(value: item, child: Text(item)),
//             )
//             .toList(),
//       ),
//     );
//   }

//   Widget _buildIdentityAndBrandSection(ResponsiveHelper r) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         _buildSectionHeader(r, 'IDENTITY & BRAND', Icons.badge),
//         SizedBox(height: r.getSpacing(16)),
//         _buildTextInputField(
//           r,
//           _toolNameController,
//           'Tool Name',
//           'e.g., Plumb Bob',
//           Icons.handyman,
//         ),
//         SizedBox(height: r.getSpacing(20)),
//         _buildDropdownField(
//           r,
//           _selectedCategory,
//           _categories,
//           'Category',
//           Icons.category,
//           (newValue) {
//             setState(() {
//               _selectedCategory = newValue;
//             });
//           },
//         ),
//         SizedBox(height: r.getSpacing(20)),
//         _buildTextInputField(
//           r,
//           _brandController,
//           'Brand',
//           'e.g., Brand 1',
//           Icons.branding_watermark,
//         ),
//         SizedBox(height: r.getSpacing(20)),
//         _buildTextInputField(
//           r,
//           _modelNumberController,
//           'Model Number',
//           'e.g., BE-23BD',
//           Icons.numbers,
//         ),
//         SizedBox(height: r.getSpacing(20)),
//         _buildDropdownField(
//           r,
//           _selectedConditionalStatus,
//           _conditionalStatuses,
//           'Conditional Status',
//           Icons.check_circle_outline,
//           (newValue) {
//             setState(() {
//               _selectedConditionalStatus = newValue;
//             });
//           },
//         ),
//         SizedBox(height: r.getSpacing(20)),
//         _buildDropdownField(
//           r,
//           _selectedSearchRoom,
//           _searchRooms,
//           'Search Room',
//           Icons.room,
//           (newValue) {
//             setState(() {
//               _selectedSearchRoom = newValue;
//             });
//           },
//         ),
//       ],
//     );
//   }

//   Widget _buildProcurementSection(ResponsiveHelper r) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         _buildSectionHeader(r, 'PROCUREMENT', Icons.shopping_cart),
//         SizedBox(height: r.getSpacing(16)),
//         _buildTextInputField(
//           r,
//           _purchaseDateController,
//           'Purchase Date',
//           'DD-MM-YYYY',
//           Icons.calendar_today,
//         ),
//         SizedBox(height: r.getSpacing(20)),
//         _buildTextInputField(
//           r,
//           _purchaseValueController,
//           'Purchase Value (₹)',
//           '10000',
//           Icons.currency_rupee,
//         ),
//       ],
//     );
//   }

//   Widget _buildRemarksSection(ResponsiveHelper r) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         _buildSectionHeader(r, 'Remarks & Maintenance Notes', Icons.notes),
//         SizedBox(height: r.getSpacing(16)),
//         Container(
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(12),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withOpacity(0.05),
//                 blurRadius: 10,
//                 offset: const Offset(0, 2),
//               ),
//             ],
//           ),
//           child: TextFormField(
//             controller: _remarksController,
//             enabled: _isEditing,
//             maxLines: 5,
//             decoration: InputDecoration(
//               hintText: 'first tool',
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(12),
//                 borderSide: BorderSide.none,
//               ),
//               filled: true,
//               fillColor: Colors.white,
//               contentPadding: EdgeInsets.all(r.getSpacing(16)),
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildGallerySection(ResponsiveHelper r) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         _buildSectionHeader(r, 'GALLERY', Icons.image),
//         SizedBox(height: r.getSpacing(16)),
//         // TODO: Implement image gallery display
//         Container(
//           height: 150,
//           width: double.infinity,
//           color: Colors.grey[200],
//           alignment: Alignment.center,
//           child: const Text('Image Gallery Placeholder'),
//         ),
//       ],
//     );
//   }

//   Widget _buildAddNewPhotosSection(ResponsiveHelper r) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         _buildSectionHeader(r, 'ADD NEW PHOTOS', Icons.add_a_photo),
//         SizedBox(height: r.getSpacing(16)),
//         // TODO: Implement add new photos functionality
//         Container(
//           height: 100,
//           width: double.infinity,
//           decoration: BoxDecoration(
//             color: Colors.grey[100],
//             border: Border.all(color: Colors.grey[300]!),
//             borderRadius: BorderRadius.circular(12),
//           ),
//           alignment: Alignment.center,
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: const [
//               Icon(Icons.cloud_upload, size: 40, color: Colors.grey),
//               Text(
//                 'DRAG OR CLICK TO UPLOAD TOOL IMAGES',
//                 style: TextStyle(color: Colors.grey),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildCurrentStatusSection(ResponsiveHelper r) {
//     // This will likely come from the toolData and might not be editable directly here
//     String currentStatus = _toolData?['availabilityStatus'] ?? 'N/A';
//     Color statusColor = _getStatusColor(currentStatus);

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         _buildSectionHeader(r, 'CURRENT STATUS', Icons.info_outline),
//         SizedBox(height: r.getSpacing(16)),
//         Container(
//           padding: EdgeInsets.all(r.getSpacing(16)),
//           decoration: BoxDecoration(
//             color: statusColor.withOpacity(0.1),
//             borderRadius: BorderRadius.circular(12),
//             border: Border.all(color: statusColor.withOpacity(0.5)),
//           ),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text(
//                 'Current Status',
//                 style: TextStyle(
//                   fontSize: r.getFontSize(14),
//                   color: const Color(0xFF6B7280),
//                 ),
//               ),
//               Text(
//                 currentStatus.toUpperCase(),
//                 style: TextStyle(
//                   fontSize: r.getFontSize(16),
//                   fontWeight: FontWeight.bold,
//                   color: statusColor,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildToolLogHistorySection(ResponsiveHelper r) {
//     // TODO: Implement tool log history display
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         _buildSectionHeader(r, 'Tool Log History', Icons.history),
//         SizedBox(height: r.getSpacing(16)),
//         Container(
//           height: 200,
//           width: double.infinity,
//           color: Colors.grey[100],
//           alignment: Alignment.center,
//           child: const Text('Tool Log History Placeholder'),
//         ),
//       ],
//     );
//   }

//   Color _getStatusColor(String status) {
//     switch (status.toLowerCase()) {
//       case 'good':
//         return Colors.green;
//       case 'damaged':
//         return Colors.red;
//       case 'maintenance':
//         return Colors.orange;
//       case 'in use':
//         return Colors.blue;
//       case 'available':
//         return Colors.green;
//       default:
//         return Colors.grey;
//     }
//   }

//   Widget _buildActionButtons(ResponsiveHelper r) {
//     return Row(
//       children: [
//         Expanded(
//           child: ElevatedButton(
//             onPressed: () {
//               setState(() {
//                 _isEditing = false;
//                 _populateControllers(); // Revert changes
//               });
//             },
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.grey[300],
//               foregroundColor: Colors.black87,
//               padding: EdgeInsets.symmetric(vertical: r.getSpacing(16)),
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(12),
//               ),
//             ),
//             child: Text(
//               'Cancel',
//               style: TextStyle(fontSize: r.getFontSize(16)),
//             ),
//           ),
//         ),
//         SizedBox(width: r.getSpacing(16)),
//         Expanded(
//           child: ElevatedButton(
//             onPressed: _isSaving ? null : _updateTool,
//             style: ElevatedButton.styleFrom(
//               backgroundColor: const Color(0xFF3B82F6),
//               foregroundColor: Colors.white,
//               padding: EdgeInsets.symmetric(vertical: r.getSpacing(16)),
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(12),
//               ),
//             ),
//             child: _isSaving
//                 ? const SizedBox(
//                     height: 20,
//                     width: 20,
//                     child: CircularProgressIndicator(
//                       strokeWidth: 2,
//                       valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
//                     ),
//                   )
//                 : Text(
//                     'Save Changes',
//                     style: TextStyle(fontSize: r.getFontSize(16)),
//                   ),
//           ),
//         ),
//       ],
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

import 'package:vertical_living/services/tools/tool_master_service.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/theme/app_colors.dart';

class ToolDetailsPage extends StatefulWidget {
  final String toolId;

  const ToolDetailsPage({Key? key, required this.toolId}) : super(key: key);

  @override
  State<ToolDetailsPage> createState() => _ToolDetailsPageState();
}

class _ToolDetailsPageState extends State<ToolDetailsPage> {
  Map<String, dynamic>? _toolData;
  bool _isLoading = true;
  bool _isEditing = false;
  bool _isSaving = false;

  // ── Controllers ───────────────────────────────────────────────────────────
  final _toolNameCtrl = TextEditingController();
  final _brandCtrl = TextEditingController();
  final _modelCtrl = TextEditingController();
  final _purchaseDateCtrl = TextEditingController();
  final _purchaseValueCtrl = TextEditingController();
  final _remarksCtrl = TextEditingController();
  final _warrantyExpiresCtrl = TextEditingController();
  final _serviceLocationCtrl = TextEditingController();
  final _warrantyPolicyCtrl = TextEditingController();
  final _logNoteCtrl = TextEditingController();

  String? _selectedCategory;
  String? _selectedConditionalStatus;
  String? _selectedSearchRoom;

  List<XFile> _newToolImages = [];
  List<XFile> _newWarrantyImages = [];
  final List<Map<String, String>> _logEntries = [];

  final _picker = ImagePicker();

  final List<String> _categories = [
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
  final List<String> _conditionalStatuses = ['New', 'Good', 'Repair'];
  final List<String> _searchRooms = [
    'Central Site Store',
    'Warehouse A',
    'Workshop B',
  ];

  @override
  void initState() {
    super.initState();
    _loadToolDetails();
  }

  @override
  void dispose() {
    _toolNameCtrl.dispose();
    _brandCtrl.dispose();
    _modelCtrl.dispose();
    _purchaseDateCtrl.dispose();
    _purchaseValueCtrl.dispose();
    _remarksCtrl.dispose();
    _warrantyExpiresCtrl.dispose();
    _serviceLocationCtrl.dispose();
    _warrantyPolicyCtrl.dispose();
    _logNoteCtrl.dispose();
    super.dispose();
  }

  // ── Data ──────────────────────────────────────────────────────────────────

  Future<void> _loadToolDetails() async {
    setState(() => _isLoading = true);
    try {
      final res = await ToolMasterService.getTool(widget.toolId);
      if (res['ok'] == true && res['data'] != null) {
        setState(() {
          _toolData = res['data'];
          _populate();
        });
      } else {
        ToastHelper.showError('Failed to load tool details');
      }
    } catch (e) {
      ToastHelper.showError('Failed to load tool details');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _populate() {
    if (_toolData == null) return;
    _toolNameCtrl.text = _toolData!['toolName'] ?? '';
    _brandCtrl.text = _toolData!['brand'] ?? '';
    _modelCtrl.text = _toolData!['modelNumber'] ?? '';
    _purchaseDateCtrl.text = _toolData!['purchaseDate'] ?? '';
    _purchaseValueCtrl.text = _toolData!['purchaseValue']?.toString() ?? '';
    _remarksCtrl.text = _toolData!['remarks'] ?? '';
    _warrantyExpiresCtrl.text = _toolData!['warrantyExpires'] ?? '';
    _serviceLocationCtrl.text = _toolData!['serviceLocation'] ?? '';
    _warrantyPolicyCtrl.text = _toolData!['warrantyPolicy'] ?? '';
    _selectedCategory = _toolData!['toolCategory'];
    _selectedConditionalStatus = _toolData!['conditionalStatus'];
    _selectedSearchRoom = _toolData!['toolRoomId'];
  }

  Future<void> _saveTool() async {
    if (_toolNameCtrl.text.trim().isEmpty) {
      ToastHelper.showError('Tool name is required');
      return;
    }
    setState(() => _isSaving = true);
    try {
      final res = await ToolMasterService.updateToolContent(
        id: widget.toolId,
        toolName: _toolNameCtrl.text.trim(),
        brand: _brandCtrl.text.trim(),
        modelNumber: _modelCtrl.text.trim(),
        purchaseDate: _purchaseDateCtrl.text.trim(),
        purchaseValue: double.tryParse(_purchaseValueCtrl.text.trim()),
        remarks: _remarksCtrl.text.trim(),
        toolCategory: _selectedCategory,
        toolRoomId: _selectedSearchRoom,
      );
      if (res['ok'] == true) {
        ToastHelper.showSuccess('Tool updated successfully');
        setState(() => _isEditing = false);
        _loadToolDetails();
      } else {
        ToastHelper.showError(res['message'] ?? 'Failed to update tool');
      }
    } catch (e) {
      ToastHelper.showError('Failed to update tool');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _cancelEdit() {
    setState(() {
      _isEditing = false;
      _populate();
    });
  }

  // ── Image helpers ─────────────────────────────────────────────────────────

  Future<void> _pickToolImages() async {
    try {
      final imgs = await _picker.pickMultiImage();
      setState(() => _newToolImages = imgs);
    } catch (_) {
      ToastHelper.showError('Failed to pick images');
    }
  }

  Future<void> _pickWarrantyImages() async {
    try {
      final imgs = await _picker.pickMultiImage();
      setState(() => _newWarrantyImages = imgs);
    } catch (_) {
      ToastHelper.showError('Failed to pick images');
    }
  }

  // ── Log helpers ───────────────────────────────────────────────────────────

  void _addLog() {
    final note = _logNoteCtrl.text.trim();
    if (note.isEmpty) return;
    setState(() {
      _logEntries.insert(0, {
        'note': note,
        'date': DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now()),
      });
      _logNoteCtrl.clear();
    });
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

  // ── Status helper ─────────────────────────────────────────────────────────

  Color _statusColor(String s) {
    switch (s.toLowerCase()) {
      case 'available':
      case 'good':
        return const Color(0xFF10B981);
      case 'damaged':
        return const Color(0xFFEF4444);
      case 'maintenance':
        return const Color(0xFFF59E0B);
      case 'in use':
        return AppColors.accentBlue;
      default:
        return AppColors.textMuted;
    }
  }

  // ══════════════════════════════════════════════════════════════════════════
  //  BUILD
  // ══════════════════════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgItem,
      appBar: _buildAppBar(),
      bottomNavigationBar: _isEditing ? _buildSaveBar() : null,
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.accentBlue),
            )
          : _toolData == null
          ? _buildErrorState()
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Current status banner ──
                  _buildStatusBanner(),
                  const SizedBox(height: 20),

                  _sectionHeader('IDENTITY & BRAND', Icons.info_outline),
                  const SizedBox(height: 12),
                  _card(_buildIdentitySection()),
                  const SizedBox(height: 20),

                  _sectionHeader('PROCUREMENT', Icons.receipt_long_outlined),
                  const SizedBox(height: 12),
                  _card(_buildProcurementSection()),
                  const SizedBox(height: 20),

                  _sectionHeader('NOTES & REMARKS', Icons.note_outlined),
                  const SizedBox(height: 12),
                  _card(
                    _buildTextField(
                      ctrl: _remarksCtrl,
                      label: 'Remarks & Maintenance Notes',
                      hint: 'Describe condition, missing accessories...',
                      icon: Icons.note_outlined,
                      maxLines: 4,
                    ),
                  ),
                  const SizedBox(height: 20),

                  _sectionHeader('WARRANTY & SERVICE', Icons.verified_outlined),
                  const SizedBox(height: 12),
                  _card(_buildWarrantySection()),
                  const SizedBox(height: 20),

                  _sectionHeader('WARRANTY MEDIA', Icons.cloud_upload_outlined),
                  const SizedBox(height: 12),
                  _buildWarrantyMediaSection(),
                  const SizedBox(height: 20),

                  _sectionHeader('TOOL GALLERY', Icons.photo_library_outlined),
                  const SizedBox(height: 12),
                  _buildGallerySection(),
                  const SizedBox(height: 20),

                  _sectionHeader('TOOL LOG HISTORY', Icons.history_outlined),
                  const SizedBox(height: 12),
                  _buildLogHistorySection(),
                  const SizedBox(height: 8),
                ],
              ),
            ),
    );
  }

  // ── APP BAR ───────────────────────────────────────────────────────────────

  PreferredSizeWidget _buildAppBar() => AppBar(
    backgroundColor: Colors.white,
    elevation: 0,
    leading: IconButton(
      icon: const Icon(Icons.arrow_back, color: AppColors.textSecond),
      onPressed: () => Navigator.pop(context),
    ),
    titleSpacing: 0,
    title: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'Tool Details',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        ShaderMask(
          shaderCallback: (b) => AppColors.gradient.createShader(b),
          child: const Text(
            'View & manage tool information',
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
    actions: [
      if (!_isLoading && !_isEditing)
        Padding(
          padding: const EdgeInsets.only(right: 14),
          child: GestureDetector(
            onTap: () => setState(() => _isEditing = true),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.edit_outlined, color: Colors.white, size: 13),
                  SizedBox(width: 5),
                  Text(
                    'Edit',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      if (_isEditing)
        Padding(
          padding: const EdgeInsets.only(right: 14),
          child: GestureDetector(
            onTap: _cancelEdit,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: const Color(0xFFEF4444).withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0xFFEF4444).withOpacity(0.3),
                ),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.close_rounded, color: Color(0xFFEF4444), size: 13),
                  SizedBox(width: 5),
                  Text(
                    'Cancel',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFEF4444),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
    ],
    bottom: PreferredSize(
      preferredSize: const Size.fromHeight(1),
      child: Container(
        height: 1,
        color: AppColors.borderColor.withOpacity(0.12),
      ),
    ),
  );

  // ── SAVE BAR ──────────────────────────────────────────────────────────────

  Widget _buildSaveBar() => SafeArea(
    top: false,
    child: Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: AppColors.borderColor.withOpacity(0.15)),
        ),
      ),
      child: SizedBox(
        height: 52,
        child: ElevatedButton(
          onPressed: _isSaving ? null : _saveTool,
          style: ElevatedButton.styleFrom(
            padding: EdgeInsets.zero,
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: Ink(
            decoration: BoxDecoration(
              gradient: _isSaving ? null : AppColors.gradient,
              color: _isSaving ? AppColors.textMuted.withOpacity(0.3) : null,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(
              child: _isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.save_outlined,
                          color: Colors.white,
                          size: 16,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Save Changes',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    ),
  );

  // ── STATUS BANNER ─────────────────────────────────────────────────────────

  Widget _buildStatusBanner() {
    final status = (_toolData?['availabilityStatus'] ?? 'Unknown').toString();
    final color = _statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.info_outline, color: color, size: 16),
          ),
          const SizedBox(width: 12),
          const Text(
            'Current Status',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecond,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: color.withOpacity(0.3)),
            ),
            child: Text(
              status.toUpperCase(),
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── SECTION HEADER ────────────────────────────────────────────────────────

  Widget _sectionHeader(String title, IconData icon) => Row(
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

  // ── CARD WRAPPER ──────────────────────────────────────────────────────────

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

  // ── IDENTITY SECTION ──────────────────────────────────────────────────────

  Widget _buildIdentitySection() => Column(
    children: [
      _buildTextField(
        ctrl: _toolNameCtrl,
        label: 'Tool Name',
        hint: 'e.g., Bosch Hammer Drill',
        icon: Icons.build_outlined,
      ),
      const SizedBox(height: 14),
      _buildDropdown(
        value: _selectedCategory,
        label: 'Category',
        hint: 'Select category',
        items: _categories,
        icon: Icons.category_outlined,
        onChanged: (v) => setState(() => _selectedCategory = v),
      ),
      const SizedBox(height: 14),
      _buildTextField(
        ctrl: _brandCtrl,
        label: 'Brand',
        hint: 'e.g., Bosch',
        icon: Icons.business_outlined,
      ),
      const SizedBox(height: 14),
      _buildTextField(
        ctrl: _modelCtrl,
        label: 'Model Number',
        hint: 'e.g., BE-23BD',
        icon: Icons.confirmation_number_outlined,
      ),
      const SizedBox(height: 14),
      _buildDropdown(
        value: _selectedConditionalStatus,
        label: 'Condition Status',
        hint: 'Select status',
        items: _conditionalStatuses,
        icon: Icons.info_outline,
        onChanged: (v) => setState(() => _selectedConditionalStatus = v),
      ),
      const SizedBox(height: 14),
      _buildDropdown(
        value: _selectedSearchRoom,
        label: 'Storage Location',
        hint: 'Select location',
        items: _searchRooms,
        icon: Icons.location_on_outlined,
        onChanged: (v) => setState(() => _selectedSearchRoom = v),
      ),
    ],
  );

  // ── PROCUREMENT SECTION ───────────────────────────────────────────────────

  Widget _buildProcurementSection() => Column(
    children: [
      _buildTextField(
        ctrl: _purchaseDateCtrl,
        label: 'Purchase Date',
        hint: 'dd-mm-yyyy',
        icon: Icons.event_outlined,
        suffixIcon: Icons.calendar_today_outlined,
        readOnly: true,
        onTap: () async {
          if (!_isEditing) return;
          final d = await _pickDate();
          if (d != null) {
            setState(
              () => _purchaseDateCtrl.text = DateFormat('dd-MM-yyyy').format(d),
            );
          }
        },
      ),
      const SizedBox(height: 14),
      _buildTextField(
        ctrl: _purchaseValueCtrl,
        label: 'Purchase Value (₹)',
        hint: 'Enter purchase amount',
        icon: Icons.currency_rupee_outlined,
        keyboardType: TextInputType.number,
      ),
    ],
  );

  // ── WARRANTY SECTION ──────────────────────────────────────────────────────

  Widget _buildWarrantySection() => Column(
    children: [
      Row(
        children: [
          Expanded(
            child: _buildTextField(
              ctrl: _warrantyExpiresCtrl,
              label: 'Warranty Expires',
              hint: 'dd-mm-yyyy',
              icon: Icons.event_outlined,
              suffixIcon: Icons.calendar_today_outlined,
              readOnly: true,
              onTap: () async {
                if (!_isEditing) return;
                final d = await _pickDate();
                if (d != null) {
                  setState(
                    () => _warrantyExpiresCtrl.text = DateFormat(
                      'dd-MM-yyyy',
                    ).format(d),
                  );
                }
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildTextField(
              ctrl: _serviceLocationCtrl,
              label: 'Service Center',
              hint: 'Authorized center name',
              icon: Icons.location_on_outlined,
            ),
          ),
        ],
      ),
      const SizedBox(height: 14),
      _buildTextField(
        ctrl: _warrantyPolicyCtrl,
        label: 'Warranty Policy Details',
        hint: 'e.g. 1 Year limited warranty on motor',
        icon: Icons.shield_outlined,
        maxLines: 3,
      ),
    ],
  );

  // ── WARRANTY MEDIA ────────────────────────────────────────────────────────

  Widget _buildWarrantyMediaSection() => _card(
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Photo proofs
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
            if (_isEditing) _gradientAddBtn(_pickWarrantyImages),
          ],
        ),
        const SizedBox(height: 10),
        _newWarrantyImages.isEmpty
            ? _emptyBox('No image proofs uploaded.')
            : SizedBox(
                height: 72,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _newWarrantyImages.length,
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
                        File(_newWarrantyImages[i].path),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              ),

        const SizedBox(height: 16),
        Container(height: 1, color: Colors.black.withOpacity(0.05)),
        const SizedBox(height: 16),

        // Document proofs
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
              _gradientAddBtn(
                () => ToastHelper.showError('PDF picker not yet connected.'),
              ),
          ],
        ),
        const SizedBox(height: 10),
        _emptyBox('No PDF documents found.'),
      ],
    ),
  );

  // ── GALLERY SECTION ───────────────────────────────────────────────────────

  Widget _buildGallerySection() {
    // Existing images from API
    final List existingImgs = (_toolData?['images'] as List?) ?? [];

    return Column(
      children: [
        // Existing images
        if (existingImgs.isNotEmpty) ...[
          _card(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'EXISTING PHOTOS',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                    color: AppColors.textSecond,
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 80,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: existingImgs.length,
                    itemBuilder: (_, i) {
                      final url = existingImgs[i]['url']?.toString() ?? '';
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
                          child: url.isNotEmpty
                              ? Image.network(
                                  url,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => const Icon(
                                    Icons.broken_image,
                                    color: AppColors.textMuted,
                                  ),
                                )
                              : const Icon(
                                  Icons.image_outlined,
                                  color: AppColors.textMuted,
                                ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],

        // Add new photos (only in edit mode OR always show upload box)
        GestureDetector(
          onTap: _isEditing ? _pickToolImages : null,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: _newToolImages.isNotEmpty
                    ? AppColors.accentBlue
                    : AppColors.accentBlue.withOpacity(_isEditing ? 0.25 : 0.1),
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
            child: _newToolImages.isEmpty
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          gradient: _isEditing
                              ? AppColors.gradient
                              : const LinearGradient(
                                  colors: [
                                    Color(0xFFCBD5E1),
                                    Color(0xFFCBD5E1),
                                  ],
                                ),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.add_photo_alternate_outlined,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _isEditing
                            ? 'TAP TO UPLOAD TOOL IMAGES'
                            : 'EDIT TO ADD NEW PHOTOS',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: _isEditing
                              ? AppColors.accentBlue
                              : AppColors.textMuted,
                          letterSpacing: 0.4,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _isEditing
                            ? 'Select multiple images from gallery'
                            : 'Tap Edit to upload new tool photos',
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 11,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          ShaderMask(
                            shaderCallback: (b) =>
                                AppColors.gradient.createShader(b),
                            child: const Icon(
                              Icons.check_circle,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                          const SizedBox(width: 8),
                          ShaderMask(
                            shaderCallback: (b) =>
                                AppColors.gradient.createShader(b),
                            child: Text(
                              '${_newToolImages.length} image${_newToolImages.length == 1 ? '' : 's'} selected',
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
                            onTap: _pickToolImages,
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
                          itemCount: _newToolImages.length,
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
                                File(_newToolImages[i].path),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  // ── LOG HISTORY SECTION ───────────────────────────────────────────────────

  Widget _buildLogHistorySection() => Column(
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
                  child: _buildTextField(
                    ctrl: _logNoteCtrl,
                    label: 'Log Note',
                    hint: 'e.g. Sent for servicing, blade replaced...',
                    icon: Icons.edit_note_outlined,
                    maxLines: 2,
                    enabled: true, // always allow log entry
                  ),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: _addLog,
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

      // Existing log from API
      ...(() {
        final List apiLogs = (_toolData?['toolLogs'] as List?) ?? [];
        return apiLogs.map<Widget>((log) {
          final note = (log['note'] ?? log['message'] ?? '').toString();
          final date = (log['createdAt'] ?? '').toString();
          String fmt = date;
          try {
            fmt = DateFormat(
              'dd MMM yyyy, hh:mm a',
            ).format(DateTime.parse(date).toLocal());
          } catch (_) {}
          return _logCard(note, fmt);
        }).toList();
      })(),

      // Locally added entries
      ..._logEntries
          .map(
            (e) => _logCard(
              e['note'] ?? '',
              e['date'] ?? '',
              onDelete: () => setState(() => _logEntries.remove(e)),
            ),
          )
          .toList(),

      if (_logEntries.isEmpty &&
          ((_toolData?['toolLogs'] as List?) ?? []).isEmpty)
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
        ),
    ],
  );

  Widget _logCard(String note, String date, {VoidCallback? onDelete}) =>
      Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.borderColor.withOpacity(0.12)),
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
                    note,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    date,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 10,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            if (onDelete != null)
              GestureDetector(
                onTap: onDelete,
                child: const Icon(
                  Icons.close_rounded,
                  size: 16,
                  color: AppColors.textMuted,
                ),
              ),
          ],
        ),
      );

  // ── ERROR STATE ───────────────────────────────────────────────────────────

  Widget _buildErrorState() => Center(
    child: Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: const Color(0xFFEF4444).withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.error_outline_rounded,
              color: Color(0xFFEF4444),
              size: 30,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Could not load tool details.',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 14,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: _loadToolDetails,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'Retry',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  // ── SHARED WIDGET HELPERS ─────────────────────────────────────────────────

  Widget _gradientAddBtn(VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        gradient: AppColors.gradient,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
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

  Widget _buildTextField({
    required TextEditingController ctrl,
    required String label,
    required String hint,
    bool readOnly = false,
    bool? enabled,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    IconData? icon,
    IconData? suffixIcon,
    VoidCallback? onTap,
  }) {
    final active = enabled ?? _isEditing;
    return TextFormField(
      controller: ctrl,
      readOnly: readOnly,
      enabled: active,
      keyboardType: keyboardType,
      maxLines: maxLines,
      onTap: onTap,
      style: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 13,
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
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
        suffixIcon: suffixIcon != null
            ? Icon(suffixIcon, color: AppColors.textMuted, size: 18)
            : null,
        filled: true,
        fillColor: active ? Colors.white : AppColors.bgItem,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: AppColors.borderColor.withOpacity(0.2)),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
            color: AppColors.borderColor.withOpacity(0.12),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: AppColors.accentBlue.withOpacity(0.5)),
        ),
      ),
    );
  }

  Widget _buildDropdown<T>({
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
    onChanged: _isEditing ? onChanged : null,
    style: const TextStyle(
      fontFamily: 'Poppins',
      fontSize: 13,
      color: AppColors.textPrimary,
    ),
    decoration: InputDecoration(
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
      filled: true,
      fillColor: _isEditing ? Colors.white : AppColors.bgItem,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: AppColors.borderColor.withOpacity(0.2)),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: AppColors.borderColor.withOpacity(0.12)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: AppColors.accentBlue.withOpacity(0.5)),
      ),
    ),
    items: items
        .map(
          (item) => DropdownMenuItem<T>(
            value: item,
            child: Text(
              item.toString(),
              style: const TextStyle(fontFamily: 'Poppins', fontSize: 13),
            ),
          ),
        )
        .toList(),
  );
}
