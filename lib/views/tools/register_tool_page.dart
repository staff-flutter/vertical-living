import 'package:flutter/material.dart';
import 'package:vertical_living/services/tools/tool_master_service.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io'; // For date formatting

class RegisterToolPages extends StatefulWidget {
  const RegisterToolPages({super.key});

  @override
  State<RegisterToolPages> createState() => _RegisterToolPagesState();
}

class _RegisterToolPagesState extends State<RegisterToolPages> {
  final TextEditingController _toolNameController = TextEditingController();
  final TextEditingController _brandController = TextEditingController();
  final TextEditingController _modelNumberController = TextEditingController();
  final TextEditingController _purchaseDateController = TextEditingController();
  final TextEditingController _purchaseValueController = TextEditingController();
  final TextEditingController _remarksController = TextEditingController();

  String? _selectedCategory;
  String? _selectedConditionalStatus;
  String? _selectedSearchRoom;
  List<XFile> _selectedImages = [];
  bool _isUploading = false;
  final ImagePicker _picker = ImagePicker();

  final List<String> _categories = ['Carpentry', 'Hand Tools', 'Power Tools', 'Measuring Tools', 'Safety Equipment', 'Laser Level'];
  final List<String> _conditionalStatuses = ['new', 'Used', 'Damaged', 'Under Maintenance'];
  final List<String> _searchRooms = ['Enter Tool Room Name...', 'Central Site Store', 'Warehouse A', 'Shop Floor C']; // Example

  @override
  void dispose() {
    _toolNameController.dispose();
    _brandController.dispose();
    _modelNumberController.dispose();
    _purchaseDateController.dispose();
    _purchaseValueController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  Future<void> _registerTool() async {
    const String organizationId = '6881a8c24a56bad430507bb8';

    if (_toolNameController.text.isEmpty || _selectedCategory == null) {
      ToastHelper.showError('Tool Name and Category are required.');
      return;
    }

    setState(() => _isUploading = true);
    try {
      final List<String> filePaths = _selectedImages.map((image) => image.path).toList();
      
      final Map<String, dynamic> response = await ToolMasterService.createTool(
        organizationId: organizationId,
        toolName: _toolNameController.text,
        toolCategory: _selectedCategory!,
        brand: _brandController.text.isNotEmpty ? _brandController.text : null,
        modelNumber: _modelNumberController.text.isNotEmpty ? _modelNumberController.text : null,
        purchaseDate: _purchaseDateController.text.isNotEmpty ? _purchaseDateController.text : null,
        purchaseValue: double.tryParse(_purchaseValueController.text),
        remarks: _remarksController.text.isNotEmpty ? _remarksController.text : null,
        filePaths: filePaths.isNotEmpty ? filePaths : null,
      );

      if (response['ok'] == true) {
        ToastHelper.showSuccess('Tool registered successfully!');
        Navigator.pop(context);
      } else {
        ToastHelper.showError(response['message'] ?? 'Failed to register tool.');
      }
    } catch (e) {
      ToastHelper.showError('Failed to register tool: $e');
    } finally {
      setState(() => _isUploading = false);
    }
  }

  Future<void> _pickImages() async {
    try {
      final List<XFile> images = await _picker.pickMultiImage();
      setState(() => _selectedImages = images);
    } catch (e) {
      ToastHelper.showError('Failed to pick images');
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Register Tool',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        backgroundColor: const Color(0xFF3B82F6),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: ElevatedButton.icon(
              onPressed: _isUploading ? null : _registerTool,
              icon: _isUploading 
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Icon(Icons.save, color: Colors.white, size: 18),
              label: Text(
                _isUploading ? 'Saving...' : 'Save',
                style: const TextStyle(color: Colors.white),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF10B981),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: r.getPagePadding(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(r, 'IDENTITY & BRAND', Icons.info_outline),
            SizedBox(height: r.getSpacing(16)),
            _buildIdentityAndBrandSection(r),
            SizedBox(height: r.getSpacing(24)),

            _buildSectionHeader(r, 'PROCUREMENT', Icons.receipt_long),
            SizedBox(height: r.getSpacing(16)),
            _buildProcurementSection(r),
            SizedBox(height: r.getSpacing(24)),

            _buildSectionHeader(r, 'UPLOAD PHOTOS', Icons.cloud_upload_outlined),
            SizedBox(height: r.getSpacing(16)),
            _buildUploadPhotosSection(r),
            SizedBox(height: r.getSpacing(32)),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(ResponsiveHelper r, String title, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [const Color(0xFF3B82F6).withOpacity(0.1), Colors.transparent],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF3B82F6).withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF3B82F6),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Colors.white, size: r.getIconSize(20)),
          ),
          SizedBox(width: r.getSpacing(12)),
          Text(
            title,
            style: TextStyle(
              fontSize: r.getFontSize(16),
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1F2937),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIdentityAndBrandSection(ResponsiveHelper r) {
    return Container(
      padding: r.getCardPadding(),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildTextField(
            controller: _toolNameController,
            label: 'Tool Name',
            hint: 'e.g., Bosch Hammer Drill',
            icon: Icons.build,
          ),
          SizedBox(height: r.getSpacing(16)),
          _buildDropdownField(
            value: _selectedCategory,
            label: 'Category',
            hint: 'Select category',
            items: _categories,
            onChanged: (newValue) => setState(() => _selectedCategory = newValue),
            icon: Icons.category,
          ),
          SizedBox(height: r.getSpacing(16)),
          _buildTextField(
            controller: _brandController,
            label: 'Brand',
            hint: 'Enter brand name',
            icon: Icons.business,
          ),
          SizedBox(height: r.getSpacing(16)),
          _buildTextField(
            controller: _modelNumberController,
            label: 'Model Number',
            hint: 'Required for issue',
            icon: Icons.confirmation_number,
          ),
          SizedBox(height: r.getSpacing(16)),
          _buildDropdownField(
            value: _selectedConditionalStatus,
            label: 'Conditional Status',
            hint: 'Select status',
            items: _conditionalStatuses,
            onChanged: (newValue) => setState(() => _selectedConditionalStatus = newValue),
            icon: Icons.info,
          ),
          SizedBox(height: r.getSpacing(16)),
          _buildDropdownField(
            value: _selectedSearchRoom,
            label: 'Storage Location',
            hint: 'Select location',
            items: _searchRooms,
            onChanged: (newValue) => setState(() => _selectedSearchRoom = newValue),
            icon: Icons.location_on,
          ),
        ],
      ),
    );
  }

  Widget _buildProcurementSection(ResponsiveHelper r) {
    return Container(
      padding: r.getCardPadding(),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildTextField(
            controller: _purchaseDateController,
            label: 'Purchase Date',
            hint: DateFormat('dd-MM-yyyy').format(DateTime.now()),
            suffixIcon: Icons.calendar_today,
            icon: Icons.event,
            onTap: () async {
              DateTime? pickedDate = await showDatePicker(
                context: context,
                initialDate: DateTime.now(),
                firstDate: DateTime(2000),
                lastDate: DateTime(2101),
              );
              if (pickedDate != null) {
                String formattedDate = DateFormat('dd-MM-yyyy').format(pickedDate);
                setState(() => _purchaseDateController.text = formattedDate);
              }
            },
          ),
          SizedBox(height: r.getSpacing(16)),
          _buildTextField(
            controller: _purchaseValueController,
            label: 'Purchase Value (₹)',
            hint: 'Enter purchase amount',
            keyboardType: TextInputType.number,
            icon: Icons.currency_rupee,
          ),
          SizedBox(height: r.getSpacing(16)),
          _buildTextField(
            controller: _remarksController,
            label: 'Remarks & Maintenance Notes',
            hint: 'Describe current condition or missing accessories...',
            maxLines: 3,
            icon: Icons.note,
          ),
        ],
      ),
    );
  }

  Widget _buildUploadPhotosSection(ResponsiveHelper r) {
    return GestureDetector(
      onTap: _isUploading ? null : _pickImages,
      child: Container(
        padding: r.getCardPadding(),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(
            color: _selectedImages.isNotEmpty 
                ? const Color(0xFF10B981) 
                : const Color(0xFF3B82F6).withOpacity(0.3),
            width: 2,
          ),
        ),
        child: Column(
          children: [
            if (_selectedImages.isEmpty)
              Container(
                height: 120,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF3B82F6).withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.add_photo_alternate,
                          size: 32,
                          color: const Color(0xFF3B82F6),
                        ),
                      ),
                      SizedBox(height: r.getSpacing(12)),
                      Text(
                        'TAP TO UPLOAD TOOL IMAGES',
                        style: TextStyle(
                          fontSize: r.getFontSize(14),
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF3B82F6),
                        ),
                      ),
                      SizedBox(height: r.getSpacing(4)),
                      Text(
                        'Select multiple images from gallery',
                        style: TextStyle(
                          fontSize: r.getFontSize(12),
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.check_circle, color: const Color(0xFF10B981), size: 20),
                      SizedBox(width: r.getSpacing(8)),
                      Text(
                        '${_selectedImages.length} images selected',
                        style: TextStyle(
                          fontSize: r.getFontSize(14),
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF10B981),
                        ),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: _pickImages,
                        child: const Text('Change'),
                      ),
                    ],
                  ),
                  SizedBox(height: r.getSpacing(12)),
                  Container(
                    height: 80,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _selectedImages.length,
                      itemBuilder: (context, index) {
                        return Container(
                          margin: const EdgeInsets.only(right: 8),
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(
                              File(_selectedImages[index].path),
                              fit: BoxFit.cover,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    bool readOnly = false,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    IconData? suffixIcon,
    IconData? icon,
    VoidCallback? onTap,
  }) {
    return TextFormField(
      controller: controller,
      readOnly: readOnly,
      keyboardType: keyboardType,
      maxLines: maxLines,
      onTap: onTap,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: icon != null ? Icon(icon, color: const Color(0xFF3B82F6)) : null,
        suffixIcon: suffixIcon != null ? Icon(suffixIcon, color: Colors.grey.shade500) : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF3B82F6), width: 2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
    );
  }

  Widget _buildDropdownField<T>({
    required T? value,
    required String label,
    required String hint,
    required List<T> items,
    required ValueChanged<T?> onChanged,
    bool readOnly = false,
    IconData? icon,
  }) {
    return DropdownButtonFormField<T>(
      value: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: icon != null ? Icon(icon, color: const Color(0xFF3B82F6)) : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF3B82F6), width: 2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      items: items.map<DropdownMenuItem<T>>((T item) {
        return DropdownMenuItem<T>(
          value: item,
          child: Text(
            item.toString(),
            style: const TextStyle(fontSize: 14),
          ),
        );
      }).toList(),
      onChanged: readOnly ? null : onChanged,
    );
  }
}
