import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/models/project.dart';
import 'package:vertical_living/models/user_role.dart';

import '../../services/payment/payment_apis.dart';

class ScheduleApprovalPage extends StatefulWidget {
  final Project? project;
  final UserRole? userRole;
  
  const ScheduleApprovalPage({Key? key, this.project, this.userRole}) : super(key: key);

  @override
  State<ScheduleApprovalPage> createState() => _ScheduleApprovalPageState();
}

class _ScheduleApprovalPageState extends State<ScheduleApprovalPage> {
  Map<String, dynamic>? _scheduleData;
  bool _loading = false;
  final _clientNotesController = TextEditingController();
  final _mdNotesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _checkAuthAndLoadData();
  }

  @override
  void dispose() {
    _clientNotesController.dispose();
    _mdNotesController.dispose();
    super.dispose();
  }

  void _checkAuthAndLoadData() {
    if (!_isAuthenticated()) {
      ToastHelper.showError('Access denied. Please login.');
      Navigator.pop(context);
      return;
    }
    _loadScheduleData();
  }

  bool _isAuthenticated() {
    return widget.userRole != null && widget.project != null;
  }

  bool _canAccessSchedule() {
    if (widget.userRole == null) return false;
    return widget.userRole == UserRole.owner || 
           widget.userRole == UserRole.cto || 
           widget.userRole == UserRole.staff || 
           widget.userRole == UserRole.client;
  }

  bool _canUpdateDueDate() {
    if (widget.userRole == null) return false;
    return widget.userRole == UserRole.owner || 
           widget.userRole == UserRole.cto || 
           widget.userRole == UserRole.staff;
  }

  bool _canUpdateClientApproval() {
    if (widget.userRole == null) return false;
    return widget.userRole == UserRole.owner || widget.userRole == UserRole.client;
  }

  bool _canUpdateMdApproval() {
    if (widget.userRole == null) return false;
    return widget.userRole == UserRole.owner || 
           widget.userRole == UserRole.cto || 
           widget.userRole == UserRole.staff;
  }

  Future<void> _loadScheduleData() async {
    if (!_canAccessSchedule()) {
      ToastHelper.showError('You do not have permission to view this page');
      return;
    }

    setState(() => _loading = true);
    try {
      final data = await PaymentConfirmationService.getPaymentSchedule(widget.project!.id);
      setState(() {
        _scheduleData = data;
        _clientNotesController.text = data['clientNotes'] ?? '';
        _mdNotesController.text = data['mdNotes'] ?? '';
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      ToastHelper.showError('Failed to load schedule data');
    }
  }

  Future<void> _updateDueDate() async {
    print('📅 SchedulePage: _updateDueDate called');
    print('🔐 SchedulePage: Can update due date: ${_canUpdateDueDate()}');
    
    if (!_canUpdateDueDate()) {
      ToastHelper.showError('You do not have permission to update due date');
      return;
    }

    final selectedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (selectedDate != null) {
      print('📅 SchedulePage: Selected date: $selectedDate');
      print('📅 SchedulePage: ISO string: ${selectedDate.toIso8601String()}');
      print('📅 SchedulePage: Project ID: ${widget.project!.id}');
      
      setState(() => _loading = true);
      try {
        await PaymentConfirmationService.updateDueDate(
          widget.project!.id, 
          selectedDate.toIso8601String()
        );
        print('✅ SchedulePage: Due date updated successfully');
        ToastHelper.showSuccess('Due date updated successfully');
        await _loadScheduleData();
      } catch (e) {
        print('❌ SchedulePage: Update due date failed: $e');
        setState(() => _loading = false);
        String errorMessage = 'Failed to update due date';
        if (e.toString().contains('permission')) {
          errorMessage = 'You do not have permission to update due date';
        } else if (e.toString().contains('not found')) {
          errorMessage = 'Schedule not found';
        }
        ToastHelper.showError(errorMessage);
      }
    }
  }

  Future<void> _updateClientApproval(String status) async {
    if (!_canUpdateClientApproval()) {
      ToastHelper.showError('You do not have permission to update client approval');
      return;
    }

    setState(() => _loading = true);
    try {
      await PaymentConfirmationService.updateClientApprovalStatus(widget.project!.id, status);
      ToastHelper.showSuccess('Client approval status updated');
      await _loadScheduleData();
    } catch (e) {
      setState(() => _loading = false);
      ToastHelper.showError('Failed to update client approval status');
    }
  }

  Future<void> _updateClientNotes() async {
    if (!_canUpdateClientApproval()) {
      ToastHelper.showError('You do not have permission to update client notes');
      return;
    }

    setState(() => _loading = true);
    try {
      await PaymentConfirmationService.updateClientNotes(
        widget.project!.id, 
        _clientNotesController.text
      );
      ToastHelper.showSuccess('Client notes updated successfully');
      await _loadScheduleData();
    } catch (e) {
      setState(() => _loading = false);
      ToastHelper.showError('Failed to update client notes');
    }
  }

  Future<void> _updateMdApproval(String status) async {
    if (!_canUpdateMdApproval()) {
      ToastHelper.showError('You do not have permission to update MD approval');
      return;
    }

    if (_mdNotesController.text.trim().isEmpty) {
      ToastHelper.showError('Notes are required for MD approval');
      return;
    }

    setState(() => _loading = true);
    try {
      await PaymentConfirmationService.updateMdApprovalStatus(widget.project!.id, status);
      await PaymentConfirmationService.updateMdNotes(widget.project!.id, _mdNotesController.text);
      ToastHelper.showSuccess('MD approval status updated');
      await _loadScheduleData();
    } catch (e) {
      setState(() => _loading = false);
      ToastHelper.showError('Failed to update MD approval status');
    }
  }

  Future<void> _updateMdNotes() async {
    if (!_canUpdateMdApproval()) {
      ToastHelper.showError('You do not have permission to update MD notes');
      return;
    }

    if (_mdNotesController.text.trim().isEmpty) {
      ToastHelper.showError('Notes are required');
      return;
    }

    setState(() => _loading = true);
    try {
      await PaymentConfirmationService.updateMdNotes(widget.project!.id, _mdNotesController.text);
      ToastHelper.showSuccess('MD notes updated successfully');
      await _loadScheduleData();
    } catch (e) {
      setState(() => _loading = false);
      ToastHelper.showError('Failed to update MD notes');
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: Text(
          'Schedule Approval',
          style: TextStyle(
            fontSize: r.getFontSize(18),
            fontWeight: FontWeight.w700,
            color: const Color(0xFF1F2937),
          ),
        ),
        actions: [
          IconButton(
            onPressed: _loadScheduleData,
            icon: Icon(Icons.refresh, color: const Color(0xFF2563EB)),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.all(r.getSpacing(16)),
              child: Column(
                children: [
                  _buildDueDateSection(r),
                  SizedBox(height: r.getSpacing(16)),
                  _buildClientApprovalSection(r),
                  SizedBox(height: r.getSpacing(16)),
                  _buildMdApprovalSection(r),
                ],
              ),
            ),
    );
  }

  Widget _buildDueDateSection(ResponsiveHelper r) {
    final dueDate = _scheduleData?['dueDate'];
    
    return Card(
      child: Padding(
        padding: EdgeInsets.all(r.getSpacing(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Payment Due Date',
                  style: TextStyle(
                    fontSize: r.getFontSize(16),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (_canUpdateDueDate())
                  IconButton(
                    onPressed: _updateDueDate,
                    icon: Icon(Icons.edit, size: r.getIconSize(20)),
                    tooltip: 'Edit Due Date',
                  ),
              ],
            ),
            SizedBox(height: r.getSpacing(8)),
            Text(
              dueDate != null 
                ? DateFormat('dd MMM yyyy').format(DateTime.parse(dueDate))
                : 'Not set',
              style: TextStyle(fontSize: r.getFontSize(14)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClientApprovalSection(ResponsiveHelper r) {
    final status = _scheduleData?['clientApprovalStatus'] ?? 'pending';
    final approvedAt = _scheduleData?['clientApprovedAt'];
    
    return Card(
      child: Padding(
        padding: EdgeInsets.all(r.getSpacing(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Client Approval',
              style: TextStyle(
                fontSize: r.getFontSize(16),
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: r.getSpacing(12)),
            Row(
              children: [
                Text('Status: ', style: TextStyle(fontSize: r.getFontSize(14))),
                if (_canUpdateClientApproval()) ...[
                  _buildStatusChip(r, 'pending', status == 'pending', () => _updateClientApproval('pending')),
                  SizedBox(width: r.getSpacing(8)),
                  _buildStatusChip(r, 'approved', status == 'approved', () => _updateClientApproval('approved')),
                  SizedBox(width: r.getSpacing(8)),
                  _buildStatusChip(r, 'rejected', status == 'rejected', () => _updateClientApproval('rejected')),
                ] else ...[
                  Text(status, style: TextStyle(fontSize: r.getFontSize(14), fontWeight: FontWeight.w600)),
                ],
              ],
            ),
            if (approvedAt != null) ...[
              SizedBox(height: r.getSpacing(8)),
              Text(
                'Approved on: ${DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.parse(approvedAt))}',
                style: TextStyle(fontSize: r.getFontSize(12), color: Colors.grey[600]),
              ),
            ],
            SizedBox(height: r.getSpacing(12)),
            TextField(
              controller: _clientNotesController,
              decoration: const InputDecoration(
                labelText: 'Client Notes',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
              enabled: _canUpdateClientApproval(),
            ),
            if (_canUpdateClientApproval()) ...[
              SizedBox(height: r.getSpacing(8)),
              ElevatedButton(
                onPressed: _updateClientNotes,
                child: const Text('Save Notes'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMdApprovalSection(ResponsiveHelper r) {
    final status = _scheduleData?['mdApprovalStatus'] ?? 'pending';
    final approvedAt = _scheduleData?['mdApprovedAt'];
    
    return Card(
      child: Padding(
        padding: EdgeInsets.all(r.getSpacing(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'MD Approval',
              style: TextStyle(
                fontSize: r.getFontSize(16),
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: r.getSpacing(12)),
            Row(
              children: [
                Text('Status: ', style: TextStyle(fontSize: r.getFontSize(14))),
                if (_canUpdateMdApproval()) ...[
                  _buildStatusChip(r, 'pending', status == 'pending', () => _updateMdApproval('pending')),
                  SizedBox(width: r.getSpacing(8)),
                  _buildStatusChip(r, 'approved', status == 'approved', () => _updateMdApproval('approved')),
                  SizedBox(width: r.getSpacing(8)),
                  _buildStatusChip(r, 'rejected', status == 'rejected', () => _updateMdApproval('rejected')),
                ] else ...[
                  Text(status, style: TextStyle(fontSize: r.getFontSize(14), fontWeight: FontWeight.w600)),
                ],
              ],
            ),
            if (approvedAt != null) ...[
              SizedBox(height: r.getSpacing(8)),
              Text(
                'Approved on: ${DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.parse(approvedAt))}',
                style: TextStyle(fontSize: r.getFontSize(12), color: Colors.grey[600]),
              ),
            ],
            SizedBox(height: r.getSpacing(12)),
            TextField(
              controller: _mdNotesController,
              decoration: const InputDecoration(
                labelText: 'MD Notes',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
              enabled: _canUpdateMdApproval(),
            ),
            if (_canUpdateMdApproval()) ...[
              SizedBox(height: r.getSpacing(8)),
              ElevatedButton(
                onPressed: _updateMdNotes,
                child: const Text('Save Details'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(ResponsiveHelper r, String label, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: r.getSpacing(12),
          vertical: r.getSpacing(6),
        ),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF2563EB) : Colors.grey[200],
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: r.getFontSize(12),
            color: isSelected ? Colors.white : Colors.black87,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}


