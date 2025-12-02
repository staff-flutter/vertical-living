import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import 'package:vertical_living/models/project.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/services/payment/payment_apis.dart';
import 'package:vertical_living/utiils/responsive_helper.dart';
import 'package:vertical_living/utiils/toast_helper.dart';

class ClientConsentPage extends StatefulWidget {
  final Project? project;
  final UserRole? userRole;
  
  const ClientConsentPage({Key? key, this.project, this.userRole}) : super(key: key);

  @override
  State<ClientConsentPage> createState() => _ClientConsentPageState();
}

class _ClientConsentPageState extends State<ClientConsentPage> {
  String? _generatedLink;
  bool _isConsentRequired = true;
  String? _agreedByClientId;
  DateTime? _agreedAt;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadConsentData();
  }

  Future<void> _loadConsentData() async {
    if (widget.project == null) return;
    
    setState(() => _loading = true);
    try {
      final data = await PaymentConfirmationService.getPaymentConfirmation(widget.project!.id);
      print('📝 ConsentPage: Full API response: ${data.toString()}');
      
      final consent = data['paymentClientConsent'];
      print('📝 ConsentPage: Consent data: ${consent.toString()}');
      
      setState(() {
        _isConsentRequired = data['isConsentRequired'] ?? true;
        if (consent != null) {
          // Check isAgreed field instead of agreedByClientId
          final isAgreed = consent['isAgreed'] ?? false;
          _agreedByClientId = isAgreed ? 'client' : null;
          print('📝 ConsentPage: Is agreed: $isAgreed');
          print('📝 ConsentPage: Agreed by client ID: $_agreedByClientId');
          if (consent['agreedAt'] != null) {
            _agreedAt = DateTime.parse(consent['agreedAt']);
            print('📝 ConsentPage: Agreed at: $_agreedAt');
          }
        }
        _loading = false;
      });
    } catch (e) {
      print('❌ ConsentPage: Load consent data error: $e');
      setState(() => _loading = false);
      ToastHelper.showError('Failed to load consent data');
    }
  }

  bool _canToggleConsent() {
    if (widget.userRole == null || _loading) return false;
    print('🔍 ConsentPage: Toggle consent check - Role: ${widget.userRole}, Loading: $_loading');
    return widget.userRole == UserRole.owner || widget.userRole == UserRole.cto || widget.userRole == UserRole.staff;
  }

  bool _canGenerateLink() {
    if (widget.userRole == null || widget.project == null || _loading) return false;
    print('🔍 ConsentPage: Generate link check - Role: ${widget.userRole}, Required: $_isConsentRequired, Agreed: $_agreedByClientId, Loading: $_loading');
    return (widget.userRole == UserRole.owner || widget.userRole == UserRole.cto || widget.userRole == UserRole.staff) && _isConsentRequired && _agreedByClientId == null;
  }

  Future<void> _toggleConsent() async {
    if (widget.project == null) return;
    
    setState(() => _loading = true);
    try {
      final result = await PaymentConfirmationService.toggleConsent(widget.project!.id);
      setState(() {
        _isConsentRequired = result;
        _loading = false;
      });
      ToastHelper.showSuccess('Consent requirement updated');
    } catch (e) {
      setState(() => _loading = false);
      ToastHelper.showError('Failed to toggle consent requirement');
    }
  }

  Future<void> _generateConsentLink() async {
    if (widget.project == null) return;
    
    setState(() => _loading = true);
    try {
      final link = await PaymentConfirmationService.generatePaymentConsentLink(widget.project!.id);
      setState(() {
        _generatedLink = link;
        _loading = false;
      });
      ToastHelper.showSuccess('Consent link generated successfully');
    } catch (e) {
      setState(() => _loading = false);
      ToastHelper.showError('Failed to generate consent link');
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
        titleSpacing: 0,
        title: Row(
          children: [
            Icon(Icons.link_rounded, color: const Color(0xFF2563EB), size: r.getIconSize(20)),
            SizedBox(width: r.getSpacing(8)),
            Text('Client Consent', style: TextStyle(fontSize: r.getFontSize(18), fontWeight: FontWeight.w700, color: const Color(0xFF1F2937))),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _loadConsentData,
            icon: Icon(Icons.refresh, color: const Color(0xFF2563EB)),
            tooltip: 'Refresh',
          ),
          Padding(
            padding: EdgeInsets.only(right: r.getSpacing(12)),
            child: ElevatedButton(
              onPressed: _canToggleConsent() ? _toggleConsent : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFDC2626),
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: Text('Make Optional', style: TextStyle(fontSize: r.getFontSize(12), fontWeight: FontWeight.w700, color: Colors.white)),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(r.getSpacing(12)),
        child: Column(
          children: [
            _SectionHeader(label: 'Consent Status', icon: Icons.info_outline),
            SizedBox(height: r.getSpacing(8)),
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: _agreedByClientId != null ? const Color(0xFFD1FAE5) : const Color(0xFFFEE2E2),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _agreedByClientId != null ? const Color(0xFF10B981) : const Color(0xFFFCA5A5)),
              ),
              padding: EdgeInsets.all(r.getSpacing(12)),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(_agreedByClientId != null ? Icons.check_circle : Icons.error, color: _agreedByClientId != null ? const Color(0xFF10B981) : const Color(0xFFDC2626)),
                  SizedBox(width: r.getSpacing(10)),
                  Expanded(
                    child: Text(
                      _agreedByClientId != null 
                        ? 'Client has agreed on ${_agreedAt != null ? DateFormat('dd MMM yyyy, hh:mm a').format(_agreedAt!) : 'Unknown date'}'
                        : _isConsentRequired 
                          ? 'Client has not yet agreed.\n${_generatedLink != null ? 'Consent link generated.' : 'No consent link generated.'}'
                          : 'Consent is marked as optional.',
                      style: TextStyle(fontSize: r.getFontSize(12), color: const Color(0xFF1F2937)),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: r.getSpacing(16)),
            _SectionHeader(label: 'Consent Link', icon: Icons.link),
            SizedBox(height: r.getSpacing(8)),
            SizedBox(
              width: double.infinity,
              height: r.getButtonHeight(),
              child: ElevatedButton.icon(
                onPressed: _canGenerateLink() ? _generateConsentLink : null,
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), elevation: 0),
                icon: const Icon(Icons.flash_on),
                label: Text('Generate Consent Link', style: TextStyle(fontWeight: FontWeight.w700, fontSize: r.getFontSize(14), color: Colors.white)),
              ),
            ),
            if (_generatedLink != null) ...[
              SizedBox(height: r.getSpacing(10)),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(r.getSpacing(10)),
                decoration: BoxDecoration(color: const Color(0xFFF3F4F6), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFE5E7EB))),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(_generatedLink!, style: TextStyle(fontSize: r.getFontSize(12))),
                    ),
                    IconButton(
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: _generatedLink!));
                        ToastHelper.showSuccess('Link copied to clipboard');
                      },
                      icon: Icon(Icons.copy, size: r.getIconSize(16)),
                      tooltip: 'Copy Link',
                    ),
                  ],
                ),
              ),
            ],
            SizedBox(height: r.getSpacing(16)),
            _SectionHeader(label: 'Consent Form Content', icon: Icons.description_outlined),
            SizedBox(height: r.getSpacing(8)),
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              // FIXED HEIGHT + OWN SCROLL
              constraints: const BoxConstraints(maxHeight: 380), // tweak for your layout
              child: SingleChildScrollView(
                padding: EdgeInsets.all(r.getSpacing(16)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Payment Terms & Client Consent',
                        style: TextStyle(
                          fontSize: r.getFontSize(20),
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF2563EB),
                        ),
                      ),
                      SizedBox(height: r.getSpacing(12)),
                      // Put your long content below. It will scroll inside this box.
                      Text(
                        'This agreement confirms that the client agrees to the full payment terms as outlined below for the execution of the project. '
                            'Payments will be released according to the milestone schedule after approvals by Client and MD. '
                            'Delays beyond the due date may incur late fees as per policy. Refunds, if any, will follow the dispute resolution process and payment gateway policies. '
                            'Any taxes and gateway charges are applicable as per invoice. '
                            'Project-related media/documents may be stored and processed to deliver the service and for compliance. '
                            'By proceeding, the client consents to the above terms and authorizes the team to execute the project as per the approved scope.',
                        style: TextStyle(fontSize: r.getFontSize(12), color: const Color(0xFF374151), height: 1.55),
                      ),
                      SizedBox(height: r.getSpacing(12)),
                      // More sections allowed; all will remain scrollable
                      Text(
                        'Notes',
                        style: TextStyle(fontSize: r.getFontSize(14), fontWeight: FontWeight.w700, color: const Color(0xFF1F2937)),
                      ),
                      SizedBox(height: r.getSpacing(6)),
                      Text(
                        '• Links generated for consent may expire or be revoked for security reasons.\n'
                            '• Keep your registered email active for receiving updates and status notifications.',
                        style: TextStyle(fontSize: r.getFontSize(12), color: const Color(0xFF4B5563), height: 1.55),
                      ),
                    ],
                  ),
                ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String label;
  final IconData icon;
  const _SectionHeader({Key? key, required this.label, required this.icon}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(color: const Color(0xFFF3F4F6), borderRadius: BorderRadius.circular(10)),
      padding: EdgeInsets.symmetric(horizontal: r.getSpacing(12), vertical: r.getSpacing(10)),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF2563EB)),
          SizedBox(width: r.getSpacing(8)),
          Text(label, style: TextStyle(fontSize: r.getFontSize(14), fontWeight: FontWeight.w800, color: const Color(0xFF1F2937))),
        ],
      ),
    );
  }
}
