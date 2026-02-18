import 'package:flutter/material.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/services/tools/tool_otp_service.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class HandoverHubPage extends StatefulWidget {
  final Organization organization;
  final UserRole userRole;

  const HandoverHubPage({
    Key? key,
    required this.organization,
    required this.userRole,
  }) : super(key: key);

  @override
  State<HandoverHubPage> createState() => _HandoverHubPageState();
}

class _HandoverHubPageState extends State<HandoverHubPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  
  // Form controllers
  final _toolSearchController = TextEditingController();
  final _workerSearchController = TextEditingController();
  final _projectSearchController = TextEditingController();
  final _roomSearchController = TextEditingController();
  final _otpController = TextEditingController();
  
  // Data lists
  List<Map<String, dynamic>> _tools = [];
  List<Map<String, dynamic>> _workers = [];
  List<Map<String, dynamic>> _projects = [];
  List<Map<String, dynamic>> _toolRooms = [];
  List<Map<String, dynamic>> _filteredTools = [];
  List<Map<String, dynamic>> _filteredWorkers = [];
  List<Map<String, dynamic>> _filteredProjects = [];
  List<Map<String, dynamic>> _filteredToolRooms = [];
  
  // Selected values
  Map<String, dynamic>? _selectedTool;
  Map<String, dynamic>? _selectedWorker;
  Map<String, dynamic>? _selectedProject;
  Map<String, dynamic>? _selectedToolRoom;
  DateTime? _selectedReturnDate;
  String _selectedCondition = 'Good';
  List<File> _evidencePhotos = [];
  final ImagePicker _picker = ImagePicker();
  
  // Loading states
  bool _isLoading = true;
  bool _isGeneratingOtp = false;
  bool _isEnteringOtp = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
    
    // Add listeners for search
    _toolSearchController.addListener(_filterTools);
    _workerSearchController.addListener(_filterWorkers);
    _projectSearchController.addListener(_filterProjects);
    _roomSearchController.addListener(_filterToolRooms);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _toolSearchController.dispose();
    _workerSearchController.dispose();
    _projectSearchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      await Future.wait([
        _loadTools(),
        _loadWorkers(),
        _loadProjects(),
        _loadToolRooms(),
      ]);
    } catch (e) {
      ToastHelper.showError('Failed to load data');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadTools() async {
    try {
      final response = await ToolOtpService.getAllTools(widget.organization.id);
      if (response['ok'] == true) {
        final allTools = List<Map<String, dynamic>>.from(response['data'] ?? []);
        // Filter to show only available tools
        final availableTools = allTools.where((tool) {
          final status = tool['status']?.toString().toLowerCase();
          return status == 'available' || status == 'idle' || status == null;
        }).toList();
        
        setState(() {
          _tools = availableTools;
          _filteredTools = availableTools;
        });
        print('Loaded ${availableTools.length} available tools out of ${allTools.length} total tools');
      }
    } catch (e) {
      print('Error loading tools: $e');
    }
  }

  Future<void> _loadWorkers() async {
    try {
      final response = await ApiService.dio.get('/api/getusers/${widget.organization.id}/worker');
      if (response.data['ok'] == true) {
        setState(() {
          _workers = List<Map<String, dynamic>>.from(response.data['data'] ?? []);
          _filteredWorkers = _workers;
        });
      }
    } catch (e) {
      print('Error loading workers: $e');
    }
  }

  Future<void> _loadProjects() async {
    try {
      final response = await ApiService.dio.get('/api/project/getprojects/${widget.organization.id}');
      if (response.data['ok'] == true) {
        setState(() {
          _projects = List<Map<String, dynamic>>.from(response.data['data'] ?? []);
          _filteredProjects = _projects;
        });
      }
    } catch (e) {
      print('Error loading projects: $e');
    }
  }

  void _filterTools() {
    final query = _toolSearchController.text.toLowerCase();
    setState(() {
      _filteredTools = _tools.where((tool) {
        final name = (tool['toolName'] ?? '').toLowerCase();
        final code = (tool['toolCode'] ?? '').toLowerCase();
        return name.contains(query) || code.contains(query);
      }).toList();
    });
  }

  void _filterWorkers() {
    final query = _workerSearchController.text.toLowerCase();
    setState(() {
      _filteredWorkers = _workers.where((worker) {
        final name = (worker['workerName'] ?? '').toLowerCase();
        return name.contains(query);
      }).toList();
    });
  }

  void _filterProjects() {
    final query = _projectSearchController.text.toLowerCase();
    setState(() {
      _filteredProjects = _projects.where((project) {
        final name = (project['projectName'] ?? '').toLowerCase();
        return name.contains(query);
      }).toList();
    });
  }

  Future<void> _loadToolRooms() async {
    try {
      final response = await ToolOtpService.getAllToolRooms(widget.organization.id);
      if (response['ok'] == true) {
        setState(() {
          _toolRooms = List<Map<String, dynamic>>.from(response['data'] ?? []);
          _filteredToolRooms = _toolRooms;
        });
      }
    } catch (e) {
      print('Error loading tool rooms: $e');
    }
  }

  void _filterToolRooms() {
    final query = _roomSearchController.text.toLowerCase();
    setState(() {
      _filteredToolRooms = _toolRooms.where((room) {
        final name = (room['toolRoomName'] ?? '').toLowerCase();
        return name.contains(query);
      }).toList();
    });
  }

  Future<void> _generateIssueOtp() async {
    // Validate all required fields
    if (_selectedTool == null) {
      ToastHelper.showError('Please select a tool');
      return;
    }
    if (_selectedWorker == null) {
      ToastHelper.showError('Please select a worker');
      return;
    }
    if (_selectedProject == null) {
      ToastHelper.showError('Please select a project');
      return;
    }
    if (_selectedReturnDate == null) {
      ToastHelper.showError('Please select return date');
      return;
    }

    setState(() => _isGeneratingOtp = true);
    try {
      print('Generating OTP with data:');
      print('Tool: ${_selectedTool!['toolName']} (ID: ${_selectedTool!['_id']})');
      print('Worker: ${_selectedWorker!['workerName']} (ID: ${_selectedWorker!['_id']})');
      print('Project: ${_selectedProject!['projectName']} (ID: ${_selectedProject!['_id']})');
      print('Organization ID: ${widget.organization.id}');
      print('Return Date: ${_selectedReturnDate!.toIso8601String()}');
      
      final response = await ToolOtpService.generateIssueOtp(
        toolId: _selectedTool!['_id'],
        toolWorkerId: _selectedWorker!['_id'],
        projectId: _selectedProject!['_id'],
        toolRoomId: _selectedTool!['toolRoomId'] ?? '',
        organizationId: widget.organization.id,
        expectedReturnDate: _selectedReturnDate!.toIso8601String(),
      );

      print('OTP Response: $response');
      if (response['ok'] == true) {
        ToastHelper.showSuccess('OTP generated and sent to worker');
        _clearForm();
      } else {
        final errorMsg = response['message'] ?? 'Failed to generate OTP';
        print('❌ OTP Generation Failed: $errorMsg');
        ToastHelper.showError(errorMsg);
      }
    } catch (e) {
      print('❌ OTP Generation Exception: $e');
      ToastHelper.showError('Error: ${e.toString()}');
    } finally {
      setState(() => _isGeneratingOtp = false);
    }
  }

  void _clearForm() {
    setState(() {
      _selectedTool = null;
      _selectedWorker = null;
      _selectedProject = null;
      _selectedReturnDate = null;
      _evidencePhotos.clear();
    });
    _toolSearchController.clear();
    _workerSearchController.clear();
    _projectSearchController.clear();
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.camera);
    if (image != null) {
      setState(() {
        _evidencePhotos.add(File(image.path));
      });
    }
  }

  Future<void> _generateReturnOtp() async {
    if (_selectedTool == null || _selectedWorker == null || _selectedToolRoom == null) {
      ToastHelper.showError('Please fill all required fields');
      return;
    }

    setState(() => _isGeneratingOtp = true);
    try {
      final photoPaths = _evidencePhotos.map((file) => file.path).toList();
      
      final response = await ToolOtpService.generateReturnOtp(
        toolId: _selectedTool!['_id'],
        toolWorkerId: _selectedWorker!['_id'],
        returnCondition: _selectedCondition,
        toolRoomId: _selectedToolRoom!['_id'],
        organizationId: widget.organization.id,
        photoPaths: photoPaths.isNotEmpty ? photoPaths : null,
      );

      if (response['ok'] == true) {
        ToastHelper.showSuccess('Return OTP generated and sent to worker');
        _clearForm();
      } else {
        ToastHelper.showError(response['message'] ?? 'Failed to generate return OTP');
      }
    } catch (e) {
      ToastHelper.showError('Failed to generate return OTP');
    } finally {
      setState(() => _isGeneratingOtp = false);
    }
  }

  Future<void> _resendIssueOtp() async {
    // This would need a transaction ID from previous OTP generation
    ToastHelper.showError('Please generate a new OTP instead');
  }

  Future<void> _verifyOtp() async {
    if (_otpController.text.trim().length != 6) {
      ToastHelper.showError('Please enter a valid 6-digit OTP');
      return;
    }

    setState(() => _isEnteringOtp = true);
    try {
      final response = await ToolOtpService.enterIssueOtp(
        otp: _otpController.text.trim(),
        organizationId: widget.organization.id,
      );

      if (response['ok'] == true) {
        ToastHelper.showSuccess('OTP verified successfully! Tool handover completed.');
        _otpController.clear();
      } else {
        ToastHelper.showError(response['message'] ?? 'Invalid OTP');
      }
    } catch (e) {
      ToastHelper.showError('Failed to verify OTP');
    } finally {
      setState(() => _isEnteringOtp = false);
    }
  }

  void _viewImage(File image) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.black,
            iconTheme: const IconThemeData(color: Colors.white),
          ),
          backgroundColor: Colors.black,
          body: Center(
            child: InteractiveViewer(
              child: Image.file(image),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    
    return SafeArea(
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          title: Text(
            'Tool Management Protocol',
            style: TextStyle(
              fontSize: r.getFontSize(18),
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          backgroundColor: const Color(0xFF3B82F6),
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.white),
          bottom: TabBar(
            controller: _tabController,
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: const [
              Tab(text: 'Issue Asset'),
              Tab(text: 'Collect Return'),
              Tab(text: 'Tool Handover'),
            ],
          ),
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(
                controller: _tabController,
                children: [
                  _buildIssueAssetTab(r),
                  _buildCollectReturnTab(r),
                  _buildToolHandoverTab(r),
                ],
              ),
      ),
    );
  }

  Widget _buildIssueAssetTab(ResponsiveHelper r) {
    return SingleChildScrollView(
      padding: r.getPagePadding(),
      child: Column(
        children: [
          _buildToolIdentificationCard(r),
          SizedBox(height: r.getSpacing(20)),
          _buildOperationalContextCard(r),
          SizedBox(height: r.getSpacing(20)),
          _buildReturnOtpCard(r),
        ],
      ),
    );
  }

  Widget _buildCollectReturnTab(ResponsiveHelper r) {
    return SingleChildScrollView(
      padding: r.getPagePadding(),
      child: Column(
        children: [
          _buildToolIdentificationCard(r),
          SizedBox(height: r.getSpacing(20)),
          _buildReturnOperationalContextCard(r),
          SizedBox(height: r.getSpacing(20)),
          _buildReturnAssessmentCard(r),
        ],
      ),
    );
  }

  Widget _buildToolHandoverTab(ResponsiveHelper r) {
    return SingleChildScrollView(
      padding: r.getPagePadding(),
      child: Column(
        children: [
          _buildOtpEntryCard(r),
        ],
      ),
    );
  }

  Widget _buildToolIdentificationCard(ResponsiveHelper r) {
    return Container(
      width: double.infinity,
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
          Text(
            'Tool Identification',
            style: TextStyle(
              fontSize: r.getFontSize(18),
              fontWeight: FontWeight.w600,
              color: const Color(0xFF1F2937),
            ),
          ),
          SizedBox(height: r.getSpacing(16)),
          DropdownButtonFormField<Map<String, dynamic>>(
            value: _selectedTool,
            decoration: InputDecoration(
              labelText: 'Select Tool',
              prefixIcon: const Icon(Icons.build),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            items: _tools.map((tool) {
              final status = tool['status']?.toString() ?? 'Available';
              return DropdownMenuItem<Map<String, dynamic>>(
                value: tool,
                child: Container(
                  constraints: const BoxConstraints(maxHeight: 20),
                  child: Text(
                    '${tool['toolName'] ?? ''} - ${tool['toolCode'] ?? ''} ($status)',
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedTool = value;
              });
            },
            isExpanded: true,
          ),
        ],
      ),
    );
  }

  Widget _buildOperationalContextCard(ResponsiveHelper r) {
    return Container(
      width: double.infinity,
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
          Text(
            'Operational Context',
            style: TextStyle(
              fontSize: r.getFontSize(18),
              fontWeight: FontWeight.w600,
              color: const Color(0xFF1F2937),
            ),
          ),
          SizedBox(height: r.getSpacing(16)),
          DropdownButtonFormField<Map<String, dynamic>>(
            value: _selectedWorker,
            decoration: InputDecoration(
              labelText: 'Tool Taker (Field Worker)',
              prefixIcon: const Icon(Icons.person),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            items: _workers.map((worker) {
              return DropdownMenuItem<Map<String, dynamic>>(
                value: worker,
                child: Container(
                  constraints: const BoxConstraints(maxHeight: 20),
                  child: Text(
                    worker['workerName'] ?? '',
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedWorker = value;
              });
            },
            isExpanded: true,
          ),
          SizedBox(height: r.getSpacing(16)),
          DropdownButtonFormField<Map<String, dynamic>>(
            value: _selectedProject,
            decoration: InputDecoration(
              labelText: 'Project',
              prefixIcon: const Icon(Icons.work),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            items: _projects.map((project) {
              return DropdownMenuItem<Map<String, dynamic>>(
                value: project,
                child: Container(
                  constraints: const BoxConstraints(maxHeight: 20),
                  child: Text(
                    project['projectName'] ?? '',
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedProject = value;
              });
            },
            isExpanded: true,
          ),
        ],
      ),
    );
  }

  Widget _buildReturnOtpCard(ResponsiveHelper r) {
    return Container(
      width: double.infinity,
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
          Text(
            'Return & OTP',
            style: TextStyle(
              fontSize: r.getFontSize(18),
              fontWeight: FontWeight.w600,
              color: const Color(0xFF1F2937),
            ),
          ),
          SizedBox(height: r.getSpacing(16)),
          InkWell(
            onTap: () async {
              final date = await showDatePicker(
                context: context,
                initialDate: DateTime.now().add(const Duration(days: 7)),
                firstDate: DateTime.now(),
                lastDate: DateTime.now().add(const Duration(days: 365)),
              );
              if (date != null) {
                setState(() {
                  _selectedReturnDate = date;
                });
              }
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today),
                  SizedBox(width: r.getSpacing(12)),
                  Text(
                    _selectedReturnDate != null
                        ? 'Target Return Date: ${_selectedReturnDate!.day}/${_selectedReturnDate!.month}/${_selectedReturnDate!.year}'
                        : 'Select Target Return Date',
                    style: TextStyle(
                      fontSize: r.getFontSize(16),
                      color: _selectedReturnDate != null ? Colors.black : Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: r.getSpacing(20)),
          SizedBox(
            width: double.infinity,
            height: r.getButtonHeight(),
            child: ElevatedButton(
              onPressed: _isGeneratingOtp ? null : _generateIssueOtp,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF10B981),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: _isGeneratingOtp
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Text(
                      'Generate Issue OTP',
                      style: TextStyle(
                        fontSize: r.getFontSize(16),
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
            ),
          ),
          SizedBox(height: r.getSpacing(8)),
          Text(
            'A security code will be dispatched to the worker\'s device',
            style: TextStyle(
              fontSize: r.getFontSize(14),
              color: const Color(0xFF6B7280),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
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
        return const Color(0xFF6B7280);
    }
  }

  Widget _buildSearchableDropdown(
    ResponsiveHelper r,
    String label,
    IconData icon,
    List<Map<String, dynamic>> items,
    Map<String, dynamic>? selectedItem,
    TextEditingController controller,
    String Function(Map<String, dynamic>) getTitle,
    String Function(Map<String, dynamic>) getSubtitle,
    Function(Map<String, dynamic>) onSelect,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller,
          decoration: InputDecoration(
            labelText: label,
            hintText: 'Search...',
            prefixIcon: Icon(icon),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        if (items.isNotEmpty && controller.text.isNotEmpty)
          Container(
            margin: EdgeInsets.only(top: r.getSpacing(8)),
            constraints: const BoxConstraints(maxHeight: 150),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
            ),
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return ListTile(
                  title: Text(getTitle(item)),
                  subtitle: Text(getSubtitle(item)),
                  onTap: () => onSelect(item),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildReturnOperationalContextCard(ResponsiveHelper r) {
    return Container(
      width: double.infinity,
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
          Text(
            'Operational Context',
            style: TextStyle(
              fontSize: r.getFontSize(18),
              fontWeight: FontWeight.w600,
              color: const Color(0xFF1F2937),
            ),
          ),
          SizedBox(height: r.getSpacing(16)),
          DropdownButtonFormField<Map<String, dynamic>>(
            value: _selectedWorker,
            decoration: InputDecoration(
              labelText: 'Tool Taker (Field Worker)',
              prefixIcon: const Icon(Icons.person),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            items: _workers.map((worker) {
              return DropdownMenuItem<Map<String, dynamic>>(
                value: worker,
                child: Container(
                  constraints: const BoxConstraints(maxHeight: 20),
                  child: Text(
                    worker['workerName'] ?? '',
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedWorker = value;
              });
            },
            isExpanded: true,
          ),
          SizedBox(height: r.getSpacing(16)),
          DropdownButtonFormField<Map<String, dynamic>>(
            value: _selectedProject,
            decoration: InputDecoration(
              labelText: 'Project',
              prefixIcon: const Icon(Icons.work),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            items: _projects.map((project) {
              return DropdownMenuItem<Map<String, dynamic>>(
                value: project,
                child: Container(
                  constraints: const BoxConstraints(maxHeight: 20),
                  child: Text(
                    project['projectName'] ?? '',
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedProject = value;
              });
            },
            isExpanded: true,
          ),
          SizedBox(height: r.getSpacing(16)),
          DropdownButtonFormField<Map<String, dynamic>>(
            value: _selectedToolRoom,
            decoration: InputDecoration(
              labelText: 'Search Room',
              prefixIcon: const Icon(Icons.store),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            items: _toolRooms.map((room) {
              return DropdownMenuItem<Map<String, dynamic>>(
                value: room,
                child: Container(
                  constraints: const BoxConstraints(maxHeight: 20),
                  child: Text(
                    room['toolRoomName'] ?? '',
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedToolRoom = value;
              });
            },
            isExpanded: true,
          ),
        ],
      ),
    );
  }

  Widget _buildReturnAssessmentCard(ResponsiveHelper r) {
    return Container(
      width: double.infinity,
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
          Text(
            'Return Assessment & OTP',
            style: TextStyle(
              fontSize: r.getFontSize(18),
              fontWeight: FontWeight.w600,
              color: const Color(0xFF1F2937),
            ),
          ),
          SizedBox(height: r.getSpacing(16)),
          DropdownButtonFormField<String>(
            value: _selectedCondition,
            decoration: InputDecoration(
              labelText: 'Condition Assessment',
              prefixIcon: const Icon(Icons.assessment),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            items: ['Good', 'Damaged'].map((condition) {
              return DropdownMenuItem(
                value: condition,
                child: Text(condition),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedCondition = value!;
              });
            },
          ),
          SizedBox(height: r.getSpacing(16)),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                if (_evidencePhotos.isEmpty) ...[
                  Icon(Icons.camera_alt, size: 48, color: Colors.grey[400]),
                  SizedBox(height: r.getSpacing(8)),
                  Text('Add Physical Evidence'),
                  SizedBox(height: r.getSpacing(8)),
                  ElevatedButton(
                    onPressed: _pickImage,
                    child: const Text('Take Photo'),
                  ),
                ] else ...[
                  Text('Evidence Photos (${_evidencePhotos.length})'),
                  SizedBox(height: r.getSpacing(8)),
                  SizedBox(
                    height: 100,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _evidencePhotos.length + 1,
                      itemBuilder: (context, index) {
                        if (index == _evidencePhotos.length) {
                          return GestureDetector(
                            onTap: _pickImage,
                            child: Container(
                              width: 80,
                              margin: const EdgeInsets.only(right: 8),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.add_a_photo),
                            ),
                          );
                        }
                        return GestureDetector(
                          onTap: () => _viewImage(_evidencePhotos[index]),
                          child: Container(
                            width: 80,
                            margin: const EdgeInsets.only(right: 8),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.file(
                                _evidencePhotos[index],
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(height: r.getSpacing(20)),
          SizedBox(
            width: double.infinity,
            height: r.getButtonHeight(),
            child: ElevatedButton(
              onPressed: _isGeneratingOtp ? null : _generateReturnOtp,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEF4444),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: _isGeneratingOtp
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Text(
                      'Generate Return OTP',
                      style: TextStyle(
                        fontSize: r.getFontSize(16),
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOtpEntryCard(ResponsiveHelper r) {
    return Container(
      width: double.infinity,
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
          Text(
            'Enter OTP',
            style: TextStyle(
              fontSize: r.getFontSize(18),
              fontWeight: FontWeight.w600,
              color: const Color(0xFF1F2937),
            ),
          ),
          SizedBox(height: r.getSpacing(16)),
          TextField(
            controller: _otpController,
            keyboardType: TextInputType.number,
            maxLength: 6,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: r.getFontSize(24),
              fontWeight: FontWeight.w600,
              letterSpacing: 8,
            ),
            decoration: InputDecoration(
              labelText: '6-Digit OTP Code',
              hintText: '000000',
              prefixIcon: const Icon(Icons.lock),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          SizedBox(height: r.getSpacing(20)),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: _isEnteringOtp ? null : _verifyOtp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF8B5CF6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: _isEnteringOtp
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          'Verify OTP',
                          style: TextStyle(
                            fontSize: r.getFontSize(16),
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
              SizedBox(width: r.getSpacing(12)),
              Expanded(
                child: OutlinedButton(
                  onPressed: _isGeneratingOtp ? null : _resendIssueOtp,
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFF8B5CF6)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    'Resend OTP',
                    style: TextStyle(
                      fontSize: r.getFontSize(16),
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF8B5CF6),
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: r.getSpacing(8)),
          Text(
            'Enter the 6-digit code to complete the handover process',
            style: TextStyle(
              fontSize: r.getFontSize(14),
              color: const Color(0xFF6B7280),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}