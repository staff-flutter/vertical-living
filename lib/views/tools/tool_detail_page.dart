import 'package:flutter/material.dart';
import 'package:vertical_living/services/tools/tool_master_service.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io'; // For date formatting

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

  // Controllers for editable fields
  final TextEditingController _toolNameController = TextEditingController();
  final TextEditingController _brandController = TextEditingController();
  final TextEditingController _modelNumberController = TextEditingController();
  final TextEditingController _purchaseDateController = TextEditingController();
  final TextEditingController _purchaseValueController = TextEditingController();
  final TextEditingController _remarksController = TextEditingController();

  String? _selectedCategory;
  String? _selectedConditionalStatus;
  String? _selectedSearchRoom;

  // Dropdown options (can be fetched from API)
  final List<String> _categories = ['Hand Tools', 'Power Tools', 'Measuring Tools', 'Safety Equipment', 'Laser Level'];
  final List<String> _conditionalStatuses = ['good', 'damaged', 'maintenance', 'new'];
  final List<String> _searchRooms = ['Central Site Store', 'Warehouse A', 'Shop Floor C']; // Example

  @override
  void initState() {
    super.initState();
    _loadToolDetails();
  }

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

  Future<void> _loadToolDetails() async {
    setState(() => _isLoading = true);
    try {
      final response = await ToolMasterService.getTool(widget.toolId);
      if (response['ok'] == true && response['data'] != null) {
        setState(() {
          _toolData = response['data'];
          _populateControllers();
        });
        await _loadToolHistory();
      } else {
        ToastHelper.showError('Failed to load tool details');
      }
    } catch (e) {
      ToastHelper.showError('Failed to load tool details');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadToolHistory() async {
    try {
      final response = await ToolMasterService.getToolHistory(
        toolId: widget.toolId,
        organizationId: _toolData?['organizationId'] ?? '',
      );
      if (response['ok'] == true && response['data'] != null) {
        setState(() {
          _toolHistory = List<Map<String, dynamic>>.from(response['data'] ?? []);
        });
      }
    } catch (e) {
      print('Failed to load tool history: $e');
    }
  }

  void _populateControllers() {
    if (_toolData != null) {
      _toolNameController.text = _toolData!['toolName'] ?? '';
      _brandController.text = _toolData!['brand'] ?? '';
      _modelNumberController.text = _toolData!['modelNumber'] ?? '';
      _purchaseDateController.text = _toolData!['purchaseDate'] != null
          ? DateFormat('dd-MM-yyyy').format(DateTime.parse(_toolData!['purchaseDate']))
          : '';
      _purchaseValueController.text = _toolData!['purchaseValue']?.toString() ?? '';
      _remarksController.text = _toolData!['remarks'] ?? '';

      String? fetchedCategory = _toolData!['toolCategory'];
      _selectedCategory = _categories.contains(fetchedCategory) ? fetchedCategory : null;

      String? fetchedConditionalStatus = _toolData!['conditionStatus'];
      _selectedConditionalStatus = _conditionalStatuses.contains(fetchedConditionalStatus) ? fetchedConditionalStatus : null;

      String? fetchedSearchRoom = _toolData!['toolRoomId']?['toolRoomName'];
      _selectedSearchRoom = _searchRooms.contains(fetchedSearchRoom) ? fetchedSearchRoom : null;
    }
  }

  Future<void> _updateToolDetails() async {
    setState(() => _isSaving = true);
    try {
      final response = await ToolMasterService.updateToolContent(
        id: widget.toolId,
        toolName: _toolNameController.text,
        brand: _brandController.text,
        modelNumber: _modelNumberController.text,
        purchaseDate: _purchaseDateController.text.isNotEmpty 
            ? DateFormat('yyyy-MM-dd').format(DateFormat('dd-MM-yyyy').parse(_purchaseDateController.text))
            : null,
        purchaseValue: double.tryParse(_purchaseValueController.text),
        remarks: _remarksController.text,
        toolCategory: _selectedCategory,
        conditionStatus: _selectedConditionalStatus,
        toolRoomId: _getToolRoomId(),
      );

      if (response['ok'] == true) {
        ToastHelper.showSuccess('Tool details updated successfully');
        setState(() => _isEditing = false);
        _loadToolDetails();
      } else {
        ToastHelper.showError(response['message'] ?? 'Failed to update tool details');
      }
    } catch (e) {
      ToastHelper.showError('Failed to update tool details');
    } finally {
      setState(() => _isSaving = false);
    }
  }

  String? _getToolRoomId() {
    if (_selectedSearchRoom == null) return null;
    // You might need to maintain a mapping of room names to IDs
    // For now, return the current toolRoomId if room name matches
    if (_toolData?['toolRoomId']?['toolRoomName'] == _selectedSearchRoom) {
      return _toolData?['toolRoomId']?['_id'];
    }
    return null;
  }

  Future<void> _uploadImages() async {
    try {
      final List<XFile> images = await _picker.pickMultiImage();
      if (images.isEmpty) return;

      setState(() => _isUploadingImages = true);
      
      final List<String> filePaths = images.map((image) => image.path).toList();
      
      final response = await ToolMasterService.updateToolImages(
        id: widget.toolId,
        filePaths: filePaths,
      );

      if (response['ok'] == true) {
        ToastHelper.showSuccess('Images uploaded successfully');
        _loadToolDetails();
      } else {
        ToastHelper.showError(response['message'] ?? 'Failed to upload images');
      }
    } catch (e) {
      ToastHelper.showError('Failed to upload images');
    } finally {
      setState(() => _isUploadingImages = false);
    }
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'good':
        return const Color(0xFF10B981);
      case 'damaged':
        return const Color(0xFFEF4444);
      case 'maintenance':
        return const Color(0xFFF59E0B);
      default:
        return const Color(0xFF10B981);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Tool Details', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
            Text(
              _toolData?['toolCode'] ?? 'Loading...', 
              style: TextStyle(fontSize: r.getFontSize(12), color: Colors.white70),
            ),
          ],
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        backgroundColor: const Color(0xFF3B82F6),
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: _isEditing
                ? ElevatedButton.icon(
                    onPressed: _isSaving ? null : _updateToolDetails,
                    icon: _isSaving
                        ? const SizedBox(
                            height: 16,
                            width: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2, 
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white)
                            ),
                          )
                        : const Icon(Icons.save, color: Colors.white, size: 18),
                    label: Text(
                      _isSaving ? 'Saving...' : 'Save',
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF10B981),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  )
                : ElevatedButton.icon(
                    onPressed: () => setState(() => _isEditing = true),
                    icon: const Icon(Icons.edit, color: Colors.white, size: 18),
                    label: const Text('Edit', style: TextStyle(color: Colors.white, fontSize: 14)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white.withOpacity(0.2),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _toolData == null
              ? const Center(child: Text('No tool data available'))
              : SingleChildScrollView(
                  padding: r.getPagePadding(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildAvailStatusSection(r),
                      SizedBox(height: r.getSpacing(24)),
                      _buildCurrentStatusSection(r),
                      SizedBox(height: r.getSpacing(24)),
                      
                      _buildSectionHeader(r, 'IDENTITY & BRAND', Icons.info_outline),
                      SizedBox(height: r.getSpacing(16)),
                      _buildIdentityAndBrandSection(r),
                      SizedBox(height: r.getSpacing(24)),

                      _buildSectionHeader(r, 'PROCUREMENT', Icons.receipt_long),
                      SizedBox(height: r.getSpacing(16)),
                      _buildProcurementSection(r),
                      SizedBox(height: r.getSpacing(24)),

                      _buildSectionHeader(r, 'GALLERY', Icons.photo_library_outlined),
                      SizedBox(height: r.getSpacing(16)),
                      _buildGallerySection(r),
                      SizedBox(height: r.getSpacing(24)),

                      _buildSectionHeader(r, 'ADD NEW PHOTOS', Icons.add_photo_alternate_outlined),
                      SizedBox(height: r.getSpacing(16)),
                      _buildAddNewPhotosSection(r),
                      SizedBox(height: r.getSpacing(24)),

                      _buildSectionHeader(r, 'Tool Log History', Icons.history),
                      SizedBox(height: r.getSpacing(16)),
                      _buildToolLogHistorySection(r),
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
          // Changed to Column layout to prevent overflow
          _buildTextField(
            controller: _toolNameController,
            label: 'Tool Name',
            hint: 'Enter tool name',
            readOnly: !_isEditing,
            icon: Icons.build,
          ),
          SizedBox(height: r.getSpacing(16)),
          _buildDropdownField(
            value: _selectedCategory,
            label: 'Category',
            hint: 'Select category',
            items: _categories,
            onChanged: (newValue) => setState(() => _selectedCategory = newValue),
            readOnly: !_isEditing,
            icon: Icons.category,
          ),
          SizedBox(height: r.getSpacing(16)),
          _buildTextField(
            controller: _brandController,
            label: 'Brand',
            hint: 'Enter brand name',
            readOnly: !_isEditing,
            icon: Icons.business,
          ),
          SizedBox(height: r.getSpacing(16)),
          _buildTextField(
            controller: _modelNumberController,
            label: 'Model Number',
            hint: 'Enter model number',
            readOnly: !_isEditing,
            icon: Icons.confirmation_number,
          ),
          SizedBox(height: r.getSpacing(16)),
          _buildDropdownField(
            value: _selectedConditionalStatus,
            label: 'Conditional Status',
            hint: 'Select status',
            items: _conditionalStatuses,
            onChanged: (newValue) => setState(() => _selectedConditionalStatus = newValue),
            readOnly: !_isEditing,
            icon: Icons.info,
          ),
          SizedBox(height: r.getSpacing(16)),
          _buildDropdownField(
            value: _selectedSearchRoom,
            label: 'Storage Location',
            hint: 'Select location',
            items: _searchRooms,
            onChanged: (newValue) => setState(() => _selectedSearchRoom = newValue),
            readOnly: !_isEditing,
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
            hint: 'Select purchase date',
            readOnly: !_isEditing,
            suffixIcon: Icons.calendar_today,
            icon: Icons.event,
            onTap: _isEditing
                ? () async {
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
                  }
                : null,
          ),
          SizedBox(height: r.getSpacing(16)),
          _buildTextField(
            controller: _purchaseValueController,
            label: 'Purchase Value (₹)',
            hint: 'Enter purchase amount',
            keyboardType: TextInputType.number,
            readOnly: !_isEditing,
            icon: Icons.currency_rupee,
          ),
          SizedBox(height: r.getSpacing(16)),
          _buildTextField(
            controller: _remarksController,
            label: 'Remarks & Maintenance Notes',
            hint: 'Enter any additional notes',
            maxLines: 3,
            readOnly: !_isEditing,
            icon: Icons.note,
          ),
        ],
      ),
    );
  }

  Widget _buildGallerySection(ResponsiveHelper r) {
    final List<Map<String, dynamic>> images = _toolData?['toolImages'] != null
        ? List<Map<String, dynamic>>.from(_toolData!['toolImages'])
        : [];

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
      child: images.isEmpty
          ? Container(
              height: 150,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.photo_library_outlined, size: 48, color: Colors.grey.shade400),
                    SizedBox(height: r.getSpacing(8)),
                    Text(
                      'No images available',
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  ],
                ),
              ),
            )
          : GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1,
              ),
              itemCount: images.length,
              itemBuilder: (context, index) {
                final image = images[index];
                return GestureDetector(
                  onTap: () => _showFullScreenGallery(context, images, index),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      image['url'] ?? '',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: Colors.grey.shade200,
                        child: Icon(Icons.broken_image, color: Colors.grey.shade400),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }

  void _showFullScreenGallery(BuildContext context, List<Map<String, dynamic>> images, int initialIndex) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => _FullScreenGallery(
          images: images,
          initialIndex: initialIndex,
        ),
      ),
    );
  }

  Widget _buildAddNewPhotosSection(ResponsiveHelper r) {
    return GestureDetector(
      onTap: _isUploadingImages ? null : _uploadImages,
      child: Container(
        height: 150,
        width: double.infinity,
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
            color: _isUploadingImages ? Colors.grey.shade300 : const Color(0xFF3B82F6).withOpacity(0.3),
            width: 2,
            style: BorderStyle.solid,
          ),
        ),
        child: Center(
          child: _isUploadingImages
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CircularProgressIndicator(),
                    SizedBox(height: r.getSpacing(12)),
                    Text(
                      'Uploading images...',
                      style: TextStyle(
                        fontSize: r.getFontSize(14),
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                )
              : Column(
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
      ),
    );
  }
  Widget _buildAvailStatusSection(ResponsiveHelper r) {
    final String? currentStatus = _toolData?['availabilityStatus'] ?? 'Good';
    return Container(
      padding: r.getCardPadding(),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            _getStatusColor(currentStatus).withOpacity(0.15),
            _getStatusColor(currentStatus).withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _getStatusColor(currentStatus).withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _getStatusColor(currentStatus),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
                Icons.handyman_outlined,
                color: Colors.white,
                size: r.getIconSize(28)
            ),
          ),
          SizedBox(width: r.getSpacing(16)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Availability Status',
                  style: TextStyle(
                    fontSize: r.getFontSize(12),
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade700,
                    letterSpacing: 0.5,
                  ),
                ),
                SizedBox(height: r.getSpacing(4)),
                Text(
                  currentStatus!,
                  style: TextStyle(
                    fontSize: r.getFontSize(20),
                    fontWeight: FontWeight.w700,
                    color: _getStatusColor(currentStatus),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _getStatusColor(currentStatus).withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.info_outline,
              color: _getStatusColor(currentStatus),
              size: r.getIconSize(20),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentStatusSection(ResponsiveHelper r) {
    final String? currentStatus = _toolData?['conditionStatus'] ?? 'Good';
    return Container(
      padding: r.getCardPadding(),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            _getStatusColor(currentStatus).withOpacity(0.15),
            _getStatusColor(currentStatus).withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _getStatusColor(currentStatus).withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _getStatusColor(currentStatus),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.handyman_outlined, 
              color: Colors.white, 
              size: r.getIconSize(28)
            ),
          ),
          SizedBox(width: r.getSpacing(16)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'CONDITION STATUS',
                  style: TextStyle(
                    fontSize: r.getFontSize(12),
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade700,
                    letterSpacing: 0.5,
                  ),
                ),
                SizedBox(height: r.getSpacing(4)),
                Text(
                  currentStatus!,
                  style: TextStyle(
                    fontSize: r.getFontSize(20),
                    fontWeight: FontWeight.w700,
                    color: _getStatusColor(currentStatus),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _getStatusColor(currentStatus).withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.info_outline,
              color: _getStatusColor(currentStatus),
              size: r.getIconSize(20),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToolLogHistorySection(ResponsiveHelper r) {
    if (_toolHistory.isEmpty) {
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
        child: Container(
          height: 120,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.history, size: 48, color: Colors.grey.shade400),
                SizedBox(height: r.getSpacing(8)),
                Text(
                  'No history available',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _toolHistory.length,
      itemBuilder: (context, index) {
        final log = _toolHistory[index];
        final bool isIssue = log['eventType'] == 'ISSUE';
        final Color eventColor = isIssue ? const Color(0xFF10B981) : const Color(0xFFF59E0B);
        final DateTime date = DateTime.parse(log['date']);
        final String formattedDate = DateFormat('dd-MM-yyyy').format(date);
        final String formattedTime = DateFormat('hh:mm:ss a').format(date);

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: eventColor,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isIssue ? Icons.arrow_upward : Icons.arrow_downward,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                  if (index < _toolHistory.length - 1)
                    Container(
                      width: 2,
                      height: 80,
                      color: Colors.grey.shade300,
                    ),
                ],
              ),
              SizedBox(width: r.getSpacing(16)),
              Expanded(
                child: Container(
                  padding: r.getCardPadding(),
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: eventColor.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              log['eventType'],
                              style: TextStyle(
                                color: eventColor,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          Text(
                            '$formattedDate  $formattedTime',
                            style: TextStyle(
                              fontSize: r.getFontSize(12),
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: r.getSpacing(12)),
                      _buildLogDetailRow(r, Icons.person_outline, 'Worker', log['workerName']),
                      _buildLogDetailRow(r, Icons.assignment_outlined, 'Project', log['projectId']),
                      _buildLogDetailRow(r, Icons.storage_outlined, 'Storage', log['roomData']),
                      _buildLogDetailRow(r, Icons.person, 'Staff', log['staffName']),
                      if (log['status'] != null)
                        _buildLogDetailRow(
                          r,
                          Icons.check_circle_outline,
                          'Status',
                          log['status'],
                          textColor: _getStatusColor(log['status']),
                        ),
                      if (log['photos'] != null && (log['photos'] as List).isNotEmpty)
                        _buildLogDetailRow(
                          r,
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

  Widget _buildLogDetailRow(ResponsiveHelper r, IconData icon, String label, String? value, {Color? textColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(icon, size: r.getIconSize(16), color: Colors.grey.shade600),
          SizedBox(width: r.getSpacing(8)),
          Text(
            '$label:',
            style: TextStyle(fontSize: r.getFontSize(14), fontWeight: FontWeight.w500, color: Colors.grey.shade700),
          ),
          SizedBox(width: r.getSpacing(8)),
          Text(
            value ?? 'N/A',
            style: TextStyle(fontSize: r.getFontSize(14), color: textColor ?? Colors.black87),
          ),
        ],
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
        fillColor: readOnly ? Colors.grey.shade50 : Colors.white,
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
        fillColor: readOnly ? Colors.grey.shade50 : Colors.white,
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

class _FullScreenGallery extends StatefulWidget {
  final List<Map<String, dynamic>> images;
  final int initialIndex;

  const _FullScreenGallery({
    required this.images,
    required this.initialIndex,
  });

  @override
  State<_FullScreenGallery> createState() => _FullScreenGalleryState();
}

class _FullScreenGalleryState extends State<_FullScreenGallery> {
  late PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          '${_currentIndex + 1} of ${widget.images.length}',
          style: const TextStyle(color: Colors.white),
        ),
        elevation: 0,
      ),
      body: PageView.builder(
        controller: _pageController,
        onPageChanged: (index) => setState(() => _currentIndex = index),
        itemCount: widget.images.length,
        itemBuilder: (context, index) {
          final image = widget.images[index];
          return InteractiveViewer(
            child: Center(
              child: Image.network(
                image['url'] ?? '',
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => const Center(
                  child: Icon(
                    Icons.broken_image,
                    color: Colors.white,
                    size: 64,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }}