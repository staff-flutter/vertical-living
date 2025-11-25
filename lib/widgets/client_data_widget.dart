import 'package:flutter/material.dart';
import '../models/room_item.dart';
import '../services/requirement_form_service.dart';
import '../services/api_service_auth.dart';
import '../utiils/responsive_helper.dart';
import '../utiils/toast_helper.dart';

class ClientDataWidget extends StatefulWidget {
  final String projectId;
  final String organizationId;
  final String? token;
  final ClientData? initialData;
  final Function(ClientData) onDataUpdated;
  final bool isEditable;

  const ClientDataWidget({
    Key? key,
    required this.projectId,
    required this.organizationId,
    this.token,
    this.initialData,
    required this.onDataUpdated,
    this.isEditable = true,
  }) : super(key: key);

  @override
  State<ClientDataWidget> createState() => _ClientDataWidgetState();
}

class _ClientDataWidgetState extends State<ClientDataWidget> {
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _whatsappController;
  late TextEditingController _locationController;
  bool _isLoading = false;
  List<Map<String, dynamic>> _projectClients = [];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialData?.clientName ?? '');
    _emailController = TextEditingController(text: widget.initialData?.email ?? '');
    _whatsappController = TextEditingController(text: widget.initialData?.whatsapp ?? '');
    _locationController = TextEditingController(text: widget.initialData?.location ?? '');
    _loadProjectClients();
  }

  @override
  void didUpdateWidget(ClientDataWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialData != widget.initialData) {
      _nameController.text = widget.initialData?.clientName ?? '';
      _emailController.text = widget.initialData?.email ?? '';
      _whatsappController.text = widget.initialData?.whatsapp ?? '';
      _locationController.text = widget.initialData?.location ?? '';
    }
  }

  Future<void> _loadProjectClients() async {
    try {
      final response = await ApiService().getClientsByProject(
        orgId: widget.organizationId,
        projectId: widget.projectId,
      );
      if (response.success && response.data != null) {
        setState(() => _projectClients = response.data!);
      }
    } catch (e) {
      // Handle silently
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _whatsappController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _saveClientData() async {
    if (!_validateInputs()) return;

    if (widget.token == null) {
      ToastHelper.showError('No valid token for updating client data');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final clientData = ClientData(
        clientName: _nameController.text.trim(),
        email: _emailController.text.trim(),
        whatsapp: _whatsappController.text.trim(),
        location: _locationController.text.trim(),
      );

      final response = await RequirementFormService.updateClientData(
        projectId: widget.projectId,
        token: widget.token!,
        clientData: clientData.toMap(),
      );

      if (response.success) {
        widget.onDataUpdated(clientData);
        ToastHelper.showSuccess('Client data updated successfully');
      } else {
        ToastHelper.showError(response.message);
      }
    } catch (e) {
      ToastHelper.showError('Failed to update client data: ${e.toString()}');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  bool _validateInputs() {
    if (_nameController.text.trim().isEmpty) {
      ToastHelper.showError('Please enter client name');
      return false;
    }
    if (_emailController.text.trim().isEmpty) {
      ToastHelper.showError('Please enter email address');
      return false;
    }
    if (!_isValidEmail(_emailController.text.trim())) {
      ToastHelper.showError('Please enter a valid email address');
      return false;
    }
    if (_whatsappController.text.trim().isEmpty) {
      ToastHelper.showError('Please enter WhatsApp number');
      return false;
    }
    if (_locationController.text.trim().isEmpty) {
      ToastHelper.showError('Please enter location');
      return false;
    }
    return true;
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: EdgeInsets.all(responsive.getSpacing(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.person,
                color: const Color(0xFF2563EB),
                size: responsive.getIconSize(24),
              ),
              SizedBox(width: responsive.getSpacing(12)),
              Expanded(
                child: Text(
                  'Client Information',
                  style: TextStyle(
                    fontSize: responsive.getFontSize(16),
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1F2937),
                  ),
                ),
              ),
              if (widget.isEditable)
                ElevatedButton.icon(
                  onPressed: _isLoading ? null : _saveClientData,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  icon: _isLoading
                      ? SizedBox(
                          width: responsive.getIconSize(16),
                          height: responsive.getIconSize(16),
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Icon(Icons.save, size: responsive.getIconSize(18)),
                  label: Text(
                    _isLoading ? 'Saving...' : 'Save',
                    style: TextStyle(
                      fontSize: responsive.getFontSize(14),
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: responsive.getSpacing(20)),
          
          // Client data status indicator
          Container(
            padding: EdgeInsets.all(responsive.getSpacing(12)),
            decoration: BoxDecoration(
              color: widget.initialData?.clientName.isNotEmpty == true 
                  ? const Color(0xFFECFDF5) 
                  : const Color(0xFFFEF3C7),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: widget.initialData?.clientName.isNotEmpty == true 
                    ? const Color(0xFFBBF7D0) 
                    : const Color(0xFFFDE68A),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  widget.initialData?.clientName.isNotEmpty == true 
                      ? Icons.check_circle 
                      : Icons.info,
                  color: widget.initialData?.clientName.isNotEmpty == true 
                      ? const Color(0xFF059669) 
                      : const Color(0xFFD97706),
                  size: responsive.getIconSize(20),
                ),
                SizedBox(width: responsive.getSpacing(8)),
                Expanded(
                  child: Text(
                    'Client Details are Read-only in this view',
                    style: TextStyle(
                      fontSize: responsive.getFontSize(14),
                      fontWeight: FontWeight.w500,
                      color: widget.initialData?.clientName.isNotEmpty == true 
                          ? const Color(0xFF059669) 
                          : const Color(0xFFD97706),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: responsive.getSpacing(20)),
          
          // Project Clients Section
          if (_projectClients.isNotEmpty) ...[
            _buildProjectClientsSection(responsive),
            SizedBox(height: responsive.getSpacing(20)),
          ],
          
          // Client Name
          _buildInputField(
            controller: _nameController,
            label: 'Client Name *',
            icon: Icons.person_outline,
            responsive: responsive,
            hintText: _projectClients.isNotEmpty
                ? (_projectClients.first['clientName'] ?? _projectClients.first['name'] ?? 'Enter client full name')
                : 'Enter client full name',
          ),
          SizedBox(height: responsive.getSpacing(16)),
          
          // Email
          _buildInputField(
            controller: _emailController,
            label: 'Email Address *',
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            responsive: responsive,
            hintText: _projectClients.isNotEmpty
                ? (_projectClients.first['email'] ?? 'Enter client email address')
                : 'Enter client email address',
          ),
          SizedBox(height: responsive.getSpacing(16)),
          
          // WhatsApp
          _buildInputField(
            controller: _whatsappController,
            label: 'WhatsApp Number *',
            icon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
            responsive: responsive,
            hintText: _projectClients.isNotEmpty
                ? (_projectClients.first['phoneNo'] ?? _projectClients.first['whatsapp'] ?? 'Enter WhatsApp number with country code')
                : 'Enter WhatsApp number with country code',
          ),
          SizedBox(height: responsive.getSpacing(16)),
          
          // Location
          _buildInputField(
            controller: _locationController,
            label: 'Location/Address *',
            icon: Icons.location_on_outlined,
            maxLines: 3,
            responsive: responsive,
            hintText: _projectClients.isNotEmpty
                ? (_projectClients.first['address'] ?? _projectClients.first['location'] ?? 'Enter complete address with city and state')
                : 'Enter complete address with city and state',
          ),
          
          // if (!widget.isEditable && widget.initialData != null) ...[
          //   SizedBox(height: responsive.getSpacing(16)),
          //   Container(
          //     padding: EdgeInsets.all(responsive.getSpacing(12)),
          //     decoration: BoxDecoration(
          //       color: const Color(0xFFF0F9FF),
          //       borderRadius: BorderRadius.circular(8),
          //       border: Border.all(color: const Color(0xFFBAE6FD)),
          //     ),
          //     child: Row(
          //       children: [
          //         Icon(
          //           Icons.info_outline,
          //           color: const Color(0xFF0284C7),
          //           size: responsive.getIconSize(20),
          //         ),
          //         SizedBox(width: responsive.getSpacing(8)),
          //         Expanded(
          //           child: Text(
          //             'Client data is read-only in this view',
          //             style: TextStyle(
          //               fontSize: responsive.getFontSize(12),
          //               color: const Color(0xFF0284C7),
          //             ),
          //           ),
          //         ),
          //       ],
          //     ),
          //   ),
          // ],
        ],
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required ResponsiveHelper responsive,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? hintText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: responsive.getFontSize(14),
            fontWeight: FontWeight.w600,
            color: const Color(0xFF374151),
          ),
        ),
        SizedBox(height: responsive.getSpacing(8)),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          enabled: widget.isEditable,
          decoration: InputDecoration(
            prefixIcon: Icon(
              icon,
              color: widget.isEditable ? const Color(0xFF6B7280) : const Color(0xFF9CA3AF),
              size: responsive.getIconSize(20),
            ),
            hintText: hintText ?? 'Enter $label',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFF2563EB), width: 2),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
            ),
            filled: true,
            fillColor: widget.isEditable ? Colors.white : const Color(0xFFF9FAFB),
            contentPadding: EdgeInsets.symmetric(
              horizontal: responsive.getSpacing(12),
              vertical: responsive.getSpacing(12),
            ),
          ),
          style: TextStyle(
            fontSize: responsive.getFontSize(14),
            color: widget.isEditable ? const Color(0xFF1F2937) : const Color(0xFF6B7280),
          ),
        ),
      ],
    );
  }

  Widget _buildProjectClientsSection(ResponsiveHelper responsive) {
    return Container(
      padding: EdgeInsets.all(responsive.getSpacing(12)),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F9FF),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFBAE6FD)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.people, color: const Color(0xFF0284C7), size: responsive.getIconSize(20)),
              SizedBox(width: responsive.getSpacing(8)),
              Text(
                'Assigned Clients (${_projectClients.length})',
                style: TextStyle(
                  fontSize: responsive.getFontSize(14),
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF0284C7),
                ),
              ),
            ],
          ),
          SizedBox(height: responsive.getSpacing(12)),
          ..._projectClients.take(3).map((client) => Padding(
            padding: EdgeInsets.only(bottom: responsive.getSpacing(8)),
            child: Row(
              children: [
                Container(
                  width: responsive.getIconContainerSize(32),
                  height: responsive.getIconContainerSize(32),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0284C7),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: Text(
                      (client['clientName'] ?? client['name'] ?? 'C')[0].toUpperCase(),
                      style: TextStyle(
                        fontSize: responsive.getFontSize(12),
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: responsive.getSpacing(8)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        client['clientName'] ?? client['name'] ?? 'Unknown Client',
                        style: TextStyle(
                          fontSize: responsive.getFontSize(12),
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF0284C7),
                        ),
                      ),
                      if (client['email'] != null)
                        Text(
                          client['email'],
                          style: TextStyle(
                            fontSize: responsive.getFontSize(10),
                            color: const Color(0xFF0369A1),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          )).toList(),
          if (_projectClients.length > 3)
            Text(
              '+${_projectClients.length - 3} more clients',
              style: TextStyle(
                fontSize: responsive.getFontSize(12),
                color: const Color(0xFF0369A1),
                fontStyle: FontStyle.italic,
              ),
            ),
        ],
      ),
    );
  }
}