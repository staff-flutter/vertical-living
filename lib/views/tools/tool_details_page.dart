import 'package:flutter/material.dart';
import 'package:vertical_living/services/tools/tool_master_service.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';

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

  final TextEditingController _toolNameController = TextEditingController();
  final TextEditingController _brandController = TextEditingController();
  final TextEditingController _modelNumberController = TextEditingController();
  final TextEditingController _purchaseDateController = TextEditingController();
  final TextEditingController _purchaseValueController = TextEditingController();
  final TextEditingController _remarksController = TextEditingController();

  String? _selectedCategory;
  String? _selectedConditionalStatus;
  String? _selectedSearchRoom;

  final List<String> _categories = ['Carpentry', 'Plumbing', 'Electrical', 'General']; // Example categories
  final List<String> _conditionalStatuses = ['new', 'used', 'damaged', 'maintenance']; // Example statuses
  final List<String> _searchRooms = ['Central Site Store', 'Warehouse A', 'Workshop B']; // Example rooms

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
      } else {
        ToastHelper.showError('Failed to load tool details');
      }
    } catch (e) {
      ToastHelper.showError('Failed to load tool details: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _populateControllers() {
    if (_toolData != null) {
      _toolNameController.text = _toolData!['toolName'] ?? '';
      _brandController.text = _toolData!['brand'] ?? '';
      _modelNumberController.text = _toolData!['modelNumber'] ?? '';
      _purchaseDateController.text = _toolData!['purchaseDate'] ?? '';
      _purchaseValueController.text = _toolData!['purchaseValue']?.toString() ?? '';
      _remarksController.text = _toolData!['remarks'] ?? '';
      _selectedCategory = _toolData!['toolCategory'];
      _selectedConditionalStatus = _toolData!['conditionalStatus'];
      _selectedSearchRoom = _toolData!['toolRoomId']; // Assuming toolRoomId is the ID for the room
    }
  }

  Future<void> _updateTool() async {
    setState(() => _isSaving = true);
    try {
      final response = await ToolMasterService.updateToolContent(
        id: widget.toolId,
        toolName: _toolNameController.text.trim(),
        brand: _brandController.text.trim(),
        modelNumber: _modelNumberController.text.trim(),
        purchaseDate: _purchaseDateController.text.trim(),
        purchaseValue: double.tryParse(_purchaseValueController.text.trim()),
        remarks: _remarksController.text.trim(),
        toolCategory: _selectedCategory,
        // conditionalStatus: _selectedConditionalStatus, // API doesn't have this field
        toolRoomId: _selectedSearchRoom,
      );

      if (response['ok'] == true) {
        ToastHelper.showSuccess('Tool updated successfully!');
        setState(() => _isEditing = false);
        _loadToolDetails(); // Reload to ensure latest data is displayed
      } else {
        ToastHelper.showError(response['message'] ?? 'Failed to update tool');
      }
    } catch (e) {
      ToastHelper.showError('Failed to update tool: $e');
    } finally {
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);

    return SafeArea(
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          title: Text(
            'Tool Details',
            style: TextStyle(
              fontSize: r.getFontSize(18),
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          backgroundColor: const Color(0xFF3B82F6),
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.white),
          actions: [
            if (!_isEditing)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: r.getSpacing(8)),
                child: ElevatedButton.icon(
                  onPressed: () {
                    setState(() {
                      _isEditing = true;
                    });
                  },
                  icon: const Icon(Icons.edit, color: Colors.white),
                  label: const Text('Edit Details', style: TextStyle(color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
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
                        _buildIdentityAndBrandSection(r),
                        SizedBox(height: r.getSpacing(32)),
                        _buildProcurementSection(r),
                        SizedBox(height: r.getSpacing(32)),
                        _buildRemarksSection(r),
                        SizedBox(height: r.getSpacing(32)),
                        _buildGallerySection(r),
                        SizedBox(height: r.getSpacing(32)),
                        _buildAddNewPhotosSection(r),
                        SizedBox(height: r.getSpacing(32)),
                        _buildCurrentStatusSection(r),
                        SizedBox(height: r.getSpacing(32)),
                        _buildToolLogHistorySection(r),
                        SizedBox(height: r.getSpacing(40)),
                        if (_isEditing) _buildActionButtons(r),
                      ],
                    ),
                  ),
      ),
    );
  }

  Widget _buildSectionHeader(ResponsiveHelper r, String title, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFF3B82F6).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: const Color(0xFF3B82F6),
            size: r.getIconSize(20),
          ),
        ),
        SizedBox(width: r.getSpacing(12)),
        Text(
          title,
          style: TextStyle(
            fontSize: r.getFontSize(18),
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1F2937),
          ),
        ),
      ],
    );
  }

  Widget _buildTextInputField(
    ResponsiveHelper r,
    TextEditingController controller,
    String labelText,
    String hintText,
    IconData icon,
  ) {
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
      child: TextFormField(
        controller: controller,
        enabled: _isEditing,
        decoration: InputDecoration(
          labelText: labelText,
          hintText: hintText,
          prefixIcon: Icon(icon, color: const Color(0xFF6B7280)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: EdgeInsets.all(r.getSpacing(16)),
        ),
      ),
    );
  }

  Widget _buildDropdownField(
    ResponsiveHelper r,
    String? selectedValue,
    List<String> items,
    String labelText,
    IconData icon,
    Function(String?) onChanged,
  ) {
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
      child: DropdownButtonFormField<String>(
        value: selectedValue,
        onChanged: _isEditing ? onChanged : null,
        decoration: InputDecoration(
          labelText: labelText,
          prefixIcon: Icon(icon, color: const Color(0xFF6B7280)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: EdgeInsets.all(r.getSpacing(16)),
        ),
        items: items.map((item) => DropdownMenuItem<String>(
          value: item,
          child: Text(item),
        )).toList(),
      ),
    );
  }

  Widget _buildIdentityAndBrandSection(ResponsiveHelper r) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(r, 'IDENTITY & BRAND', Icons.badge),
        SizedBox(height: r.getSpacing(16)),
        _buildTextInputField(r, _toolNameController, 'Tool Name', 'e.g., Plumb Bob', Icons.handyman),
        SizedBox(height: r.getSpacing(20)),
        _buildDropdownField(
          r,
          _selectedCategory,
          _categories,
          'Category',
          Icons.category,
          (newValue) {
            setState(() {
              _selectedCategory = newValue;
            });
          },
        ),
        SizedBox(height: r.getSpacing(20)),
        _buildTextInputField(r, _brandController, 'Brand', 'e.g., Brand 1', Icons.branding_watermark),
        SizedBox(height: r.getSpacing(20)),
        _buildTextInputField(r, _modelNumberController, 'Model Number', 'e.g., BE-23BD', Icons.numbers),
        SizedBox(height: r.getSpacing(20)),
        _buildDropdownField(
          r,
          _selectedConditionalStatus,
          _conditionalStatuses,
          'Conditional Status',
          Icons.check_circle_outline,
          (newValue) {
            setState(() {
              _selectedConditionalStatus = newValue;
            });
          },
        ),
        SizedBox(height: r.getSpacing(20)),
        _buildDropdownField(
          r,
          _selectedSearchRoom,
          _searchRooms,
          'Search Room',
          Icons.room,
          (newValue) {
            setState(() {
              _selectedSearchRoom = newValue;
            });
          },
        ),
      ],
    );
  }

  Widget _buildProcurementSection(ResponsiveHelper r) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(r, 'PROCUREMENT', Icons.shopping_cart),
        SizedBox(height: r.getSpacing(16)),
        _buildTextInputField(r, _purchaseDateController, 'Purchase Date', 'DD-MM-YYYY', Icons.calendar_today),
        SizedBox(height: r.getSpacing(20)),
        _buildTextInputField(r, _purchaseValueController, 'Purchase Value (₹)', '10000', Icons.currency_rupee),
      ],
    );
  }

  Widget _buildRemarksSection(ResponsiveHelper r) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(r, 'Remarks & Maintenance Notes', Icons.notes),
        SizedBox(height: r.getSpacing(16)),
        Container(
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
          child: TextFormField(
            controller: _remarksController,
            enabled: _isEditing,
            maxLines: 5,
            decoration: InputDecoration(
              hintText: 'first tool',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: EdgeInsets.all(r.getSpacing(16)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGallerySection(ResponsiveHelper r) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(r, 'GALLERY', Icons.image),
        SizedBox(height: r.getSpacing(16)),
        // TODO: Implement image gallery display
        Container(
          height: 150,
          width: double.infinity,
          color: Colors.grey[200],
          alignment: Alignment.center,
          child: const Text('Image Gallery Placeholder'),
        ),
      ],
    );
  }

  Widget _buildAddNewPhotosSection(ResponsiveHelper r) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(r, 'ADD NEW PHOTOS', Icons.add_a_photo),
        SizedBox(height: r.getSpacing(16)),
        // TODO: Implement add new photos functionality
        Container(
          height: 100,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.grey[100],
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.cloud_upload, size: 40, color: Colors.grey),
              Text('DRAG OR CLICK TO UPLOAD TOOL IMAGES', style: TextStyle(color: Colors.grey)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCurrentStatusSection(ResponsiveHelper r) {
    // This will likely come from the toolData and might not be editable directly here
    String currentStatus = _toolData?['availabilityStatus'] ?? 'N/A';
    Color statusColor = _getStatusColor(currentStatus);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(r, 'CURRENT STATUS', Icons.info_outline),
        SizedBox(height: r.getSpacing(16)),
        Container(
          padding: EdgeInsets.all(r.getSpacing(16)),
          decoration: BoxDecoration(
            color: statusColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: statusColor.withOpacity(0.5)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Current Status',
                style: TextStyle(
                  fontSize: r.getFontSize(14),
                  color: const Color(0xFF6B7280),
                ),
              ),
              Text(
                currentStatus.toUpperCase(),
                style: TextStyle(
                  fontSize: r.getFontSize(16),
                  fontWeight: FontWeight.bold,
                  color: statusColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildToolLogHistorySection(ResponsiveHelper r) {
    // TODO: Implement tool log history display
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(r, 'Tool Log History', Icons.history),
        SizedBox(height: r.getSpacing(16)),
        Container(
          height: 200,
          width: double.infinity,
          color: Colors.grey[100],
          alignment: Alignment.center,
          child: const Text('Tool Log History Placeholder'),
        ),
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'good':
        return Colors.green;
      case 'damaged':
        return Colors.red;
      case 'maintenance':
        return Colors.orange;
      case 'in use':
        return Colors.blue;
      case 'available':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  Widget _buildActionButtons(ResponsiveHelper r) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: () {
              setState(() {
                _isEditing = false;
                _populateControllers(); // Revert changes
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.grey[300],
              foregroundColor: Colors.black87,
              padding: EdgeInsets.symmetric(vertical: r.getSpacing(16)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'Cancel',
              style: TextStyle(fontSize: r.getFontSize(16)),
            ),
          ),
        ),
        SizedBox(width: r.getSpacing(16)),
        Expanded(
          child: ElevatedButton(
            onPressed: _isSaving ? null : _updateTool,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3B82F6),
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(vertical: r.getSpacing(16)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: _isSaving
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Text(
                    'Save Changes',
                    style: TextStyle(fontSize: r.getFontSize(16)),
                  ),
          ),
        ),
      ],
    );
  }
}
