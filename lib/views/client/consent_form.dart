// import 'dart:ui';

// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:intl/intl.dart';

// import 'package:vertical_living/models/project.dart';
// import 'package:vertical_living/models/user_role.dart';
// import 'package:vertical_living/services/payment/payment_apis.dart';
// import 'package:vertical_living/utiils/responsive_helper.dart';
// import 'package:vertical_living/utiils/toast_helper.dart';

// class ClientConsentPage extends StatefulWidget {
//   final Project? project;
//   final UserRole? userRole;

//   const ClientConsentPage({Key? key, this.project, this.userRole}) : super(key: key);

//   @override
//   State<ClientConsentPage> createState() => _ClientConsentPageState();
// }

// class _ClientConsentPageState extends State<ClientConsentPage> {
//   String? _generatedLink;
//   bool _isConsentRequired = true;
//   String? _agreedByClientId;
//   DateTime? _agreedAt;
//   bool _loading = false;

//   @override
//   void initState() {
//     super.initState();
//     _loadConsentData();
//   }

//   Future<void> _loadConsentData() async {
//     if (widget.project == null) return;

//     setState(() => _loading = true);
//     try {
//       final data = await PaymentConfirmationService.getPaymentConfirmation(widget.project!.id);

//       final consent = data['paymentClientConsent'];

//       setState(() {
//         _isConsentRequired = data['isConsentRequired'] ?? true;
//         if (consent != null) {
//           // Check isAgreed field instead of agreedByClientId
//           final isAgreed = consent['isAgreed'] ?? false;
//           _agreedByClientId = isAgreed ? 'client' : null;

//           if (consent['agreedAt'] != null) {
//             _agreedAt = DateTime.parse(consent['agreedAt']);

//           }
//         }
//         _loading = false;
//       });
//     } catch (e) {

//       setState(() => _loading = false);
//       ToastHelper.showError('Failed to load consent data');
//     }
//   }

//   bool _canToggleConsent() {
//     if (widget.userRole == null || _loading) return false;

//     return widget.userRole == UserRole.owner || widget.userRole == UserRole.cto || widget.userRole == UserRole.staff;
//   }

//   bool _canGenerateLink() {
//     if (widget.userRole == null || widget.project == null || _loading) return false;

//     return (widget.userRole == UserRole.owner || widget.userRole == UserRole.cto || widget.userRole == UserRole.staff) && _isConsentRequired && _agreedByClientId == null;
//   }

//   Future<void> _toggleConsent() async {
//     if (widget.project == null) return;

//     setState(() => _loading = true);
//     try {
//       final result = await PaymentConfirmationService.toggleConsent(widget.project!.id);
//       setState(() {
//         _isConsentRequired = result;
//         _loading = false;
//       });
//       ToastHelper.showSuccess('Consent requirement updated');
//     } catch (e) {
//       setState(() => _loading = false);
//       ToastHelper.showError('Failed to toggle consent requirement');
//     }
//   }

//   Future<void> _generateConsentLink() async {
//     if (widget.project == null) return;

//     setState(() => _loading = true);
//     try {
//       final link = await PaymentConfirmationService.generatePaymentConsentLink(widget.project!.id);
//       setState(() {
//         _generatedLink = link;
//         _loading = false;
//       });
//       ToastHelper.showSuccess('Consent link generated successfully');
//     } catch (e) {
//       setState(() => _loading = false);
//       ToastHelper.showError('Failed to generate consent link');
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final r = ResponsiveHelper(context);
//     return Scaffold(
//       backgroundColor: const Color(0xFFF5F7FA),
//       appBar: AppBar(
//         backgroundColor: Colors.white,
//         elevation: 1,
//         titleSpacing: 0,
//         title: Row(
//           children: [
//             Icon(Icons.link_rounded, color: const Color(0xFF2563EB), size: r.getIconSize(20)),
//             SizedBox(width: r.getSpacing(8)),
//             Text('Client Consent', style: TextStyle(fontSize: r.getFontSize(18), fontWeight: FontWeight.w700, color: const Color(0xFF1F2937))),
//           ],
//         ),
//         actions: [
//           IconButton(
//             onPressed: _loadConsentData,
//             icon: Icon(Icons.refresh, color: const Color(0xFF2563EB)),
//             tooltip: 'Refresh',
//           ),
//           Padding(
//             padding: EdgeInsets.only(right: r.getSpacing(12)),
//             child: ElevatedButton(
//               onPressed: _canToggleConsent() ? _toggleConsent : null,
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: const Color(0xFFDC2626),
//                 elevation: 0,
//                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//               ),
//               child: Text('Make Optional', style: TextStyle(fontSize: r.getFontSize(12), fontWeight: FontWeight.w700, color: Colors.white)),
//             ),
//           ),
//         ],
//       ),
//       body: SingleChildScrollView(
//         padding: EdgeInsets.all(r.getSpacing(12)),
//         child: Column(
//           children: [
//             _SectionHeader(label: 'Consent Status', icon: Icons.info_outline),
//             SizedBox(height: r.getSpacing(8)),
//             Container(
//               width: double.infinity,
//               decoration: BoxDecoration(
//                 color: _agreedByClientId != null ? const Color(0xFFD1FAE5) : const Color(0xFFFEE2E2),
//                 borderRadius: BorderRadius.circular(10),
//                 border: Border.all(color: _agreedByClientId != null ? const Color(0xFF10B981) : const Color(0xFFFCA5A5)),
//               ),
//               padding: EdgeInsets.all(r.getSpacing(12)),
//               child: Row(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Icon(_agreedByClientId != null ? Icons.check_circle : Icons.error, color: _agreedByClientId != null ? const Color(0xFF10B981) : const Color(0xFFDC2626)),
//                   SizedBox(width: r.getSpacing(10)),
//                   Expanded(
//                     child: Text(
//                       _agreedByClientId != null
//                         ? 'Client has agreed on ${_agreedAt != null ? DateFormat('dd MMM yyyy, hh:mm a').format(_agreedAt!) : 'Unknown date'}'
//                         : _isConsentRequired
//                           ? 'Client has not yet agreed.\n${_generatedLink != null ? 'Consent link generated.' : 'No consent link generated.'}'
//                           : 'Consent is marked as optional.',
//                       style: TextStyle(fontSize: r.getFontSize(12), color: const Color(0xFF1F2937)),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             SizedBox(height: r.getSpacing(16)),
//             _SectionHeader(label: 'Consent Link', icon: Icons.link),
//             SizedBox(height: r.getSpacing(8)),
//             SizedBox(
//               width: double.infinity,
//               height: r.getButtonHeight(),
//               child: ElevatedButton.icon(
//                 onPressed: _canGenerateLink() ? _generateConsentLink : null,
//                 style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), elevation: 0),
//                 icon: const Icon(Icons.flash_on),
//                 label: Text('Generate Consent Link', style: TextStyle(fontWeight: FontWeight.w700, fontSize: r.getFontSize(14), color: Colors.white)),
//               ),
//             ),
//             if (_generatedLink != null) ...[
//               SizedBox(height: r.getSpacing(10)),
//               Container(
//                 width: double.infinity,
//                 padding: EdgeInsets.all(r.getSpacing(10)),
//                 decoration: BoxDecoration(color: const Color(0xFFF3F4F6), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFE5E7EB))),
//                 child: Row(
//                   children: [
//                     Expanded(
//                       child: Text(_generatedLink!, style: TextStyle(fontSize: r.getFontSize(12))),
//                     ),
//                     IconButton(
//                       onPressed: () {
//                         Clipboard.setData(ClipboardData(text: _generatedLink!));
//                         ToastHelper.showSuccess('Link copied to clipboard');
//                       },
//                       icon: Icon(Icons.copy, size: r.getIconSize(16)),
//                       tooltip: 'Copy Link',
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//             SizedBox(height: r.getSpacing(16)),
//             _SectionHeader(label: 'Consent Form Content', icon: Icons.description_outlined),
//             SizedBox(height: r.getSpacing(8)),
//             Container(
//               width: double.infinity,
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(12),
//                 border: Border.all(color: const Color(0xFFE5E7EB)),
//               ),
//               // FIXED HEIGHT + OWN SCROLL
//               constraints: const BoxConstraints(maxHeight: 380), // tweak for your layout
//               child: SingleChildScrollView(
//                 padding: EdgeInsets.all(r.getSpacing(16)),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         'Payment Terms & Client Consent',
//                         style: TextStyle(
//                           fontSize: r.getFontSize(20),
//                           fontWeight: FontWeight.w800,
//                           color: const Color(0xFF2563EB),
//                         ),
//                       ),
//                       SizedBox(height: r.getSpacing(12)),
//                       // Put your long content below. It will scroll inside this box.
//                       Text(
//                         'This agreement confirms that the client agrees to the full payment terms as outlined below for the execution of the project. '
//                             'Payments will be released according to the milestone schedule after approvals by Client and MD. '
//                             'Delays beyond the due date may incur late fees as per policy. Refunds, if any, will follow the dispute resolution process and payment gateway policies. '
//                             'Any taxes and gateway charges are applicable as per invoice. '
//                             'Project-related media/documents may be stored and processed to deliver the service and for compliance. '
//                             'By proceeding, the client consents to the above terms and authorizes the team to execute the project as per the approved scope.',
//                         style: TextStyle(fontSize: r.getFontSize(12), color: const Color(0xFF374151), height: 1.55),
//                       ),
//                       SizedBox(height: r.getSpacing(12)),
//                       // More sections allowed; all will remain scrollable
//                       Text(
//                         'Notes',
//                         style: TextStyle(fontSize: r.getFontSize(14), fontWeight: FontWeight.w700, color: const Color(0xFF1F2937)),
//                       ),
//                       SizedBox(height: r.getSpacing(6)),
//                       Text(
//                         '• Links generated for consent may expire or be revoked for security reasons.\n'
//                             '• Keep your registered email active for receiving updates and status notifications.',
//                         style: TextStyle(fontSize: r.getFontSize(12), color: const Color(0xFF4B5563), height: 1.55),
//                       ),
//                     ],
//                   ),
//                 ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class _SectionHeader extends StatelessWidget {
//   final String label;
//   final IconData icon;
//   const _SectionHeader({Key? key, required this.label, required this.icon}) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     final r = ResponsiveHelper(context);
//     return Container(
//       width: double.infinity,
//       decoration: BoxDecoration(color: const Color(0xFFF3F4F6), borderRadius: BorderRadius.circular(10)),
//       padding: EdgeInsets.symmetric(horizontal: r.getSpacing(12), vertical: r.getSpacing(10)),
//       child: Row(
//         children: [
//           Icon(icon, color: const Color(0xFF2563EB)),
//           SizedBox(width: r.getSpacing(8)),
//           Text(label, style: TextStyle(fontSize: r.getFontSize(14), fontWeight: FontWeight.w800, color: const Color(0xFF1F2937))),
//         ],
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import 'package:vertical_living/models/project.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/services/payment/payment_apis.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';

// ─── UI tokens (mirrors SampleDesignFilesPage) ────────────────────────────────
const _gradient = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFF5B89FF), Color(0xFFA4B9FF)],
);
const _accentBlue = Color(0xFF5B89FF);
const _textPrimary = Color(0xFF343D49);
const _textSecond = Color(0xFF64748B);
const _textMuted = Color(0xFF94A3B8);
const _bgCard = Color(0xFFF8FAFF);
const _bgItem = Color(0xFFF1F5FF);
const _borderColor = Color(0xFF5B89FF);
// ─────────────────────────────────────────────────────────────────────────────

class ClientConsentPage extends StatefulWidget {
  final Project? project;
  final UserRole? userRole;

  const ClientConsentPage({Key? key, this.project, this.userRole})
    : super(key: key);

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
      final data = await PaymentConfirmationService.getPaymentConfirmation(
        widget.project!.id,
      );
      final consent = data['paymentClientConsent'];
      setState(() {
        _isConsentRequired = data['isConsentRequired'] ?? true;
        if (consent != null) {
          final isAgreed = consent['isAgreed'] ?? false;
          _agreedByClientId = isAgreed ? 'client' : null;
          if (consent['agreedAt'] != null) {
            _agreedAt = DateTime.parse(consent['agreedAt']);
          }
        }
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
      ToastHelper.showError('Failed to load consent data');
    }
  }

  bool _canToggleConsent() {
    if (widget.userRole == null || _loading) return false;
    return widget.userRole == UserRole.owner ||
        widget.userRole == UserRole.cto ||
        widget.userRole == UserRole.staff;
  }

  bool _canGenerateLink() {
    if (widget.userRole == null || widget.project == null || _loading)
      return false;
    return (widget.userRole == UserRole.owner ||
            widget.userRole == UserRole.cto ||
            widget.userRole == UserRole.staff) &&
        _isConsentRequired &&
        _agreedByClientId == null;
  }

  Future<void> _toggleConsent() async {
    if (widget.project == null) return;
    setState(() => _loading = true);
    try {
      final result = await PaymentConfirmationService.toggleConsent(
        widget.project!.id,
      );
      setState(() {
        _isConsentRequired = result;
        _loading = false;
      });
      ToastHelper.showSuccess('Consent requirement updated');
    } catch (_) {
      setState(() => _loading = false);
      ToastHelper.showError('Failed to toggle consent requirement');
    }
  }

  Future<void> _generateConsentLink() async {
    if (widget.project == null) return;
    setState(() => _loading = true);
    try {
      final link = await PaymentConfirmationService.generatePaymentConsentLink(
        widget.project!.id,
      );
      setState(() {
        _generatedLink = link;
        _loading = false;
      });
      ToastHelper.showSuccess('Consent link generated successfully');
    } catch (_) {
      setState(() => _loading = false);
      ToastHelper.showError('Failed to generate consent link');
    }
  }

  // ═══════════════════════════════════════════════════════════════════════════
  //  BUILD
  // ═══════════════════════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);

    return Scaffold(
      backgroundColor: _bgItem,

      // ── AppBar ─────────────────────────────────────────────────────────────
      appBar: AppBar(
        backgroundColor: _bgItem,
        elevation: 0,
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: _textSecond,
            size: 18,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Client Consent',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: r.getFontSize(17),
                fontWeight: FontWeight.w500,
                color: _textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    gradient: _gradient,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                ShaderMask(
                  shaderCallback: (b) => _gradient.createShader(b),
                  child: Text(
                    'Payment Stage',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.getFontSize(11),
                      color: Colors.white,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          // Refresh
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: GestureDetector(
              onTap: _loadConsentData,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: _bgItem,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _borderColor.withOpacity(0.25),
                    width: 1,
                  ),
                ),
                child: ShaderMask(
                  shaderCallback: (b) => _gradient.createShader(b),
                  child: const Icon(
                    Icons.refresh,
                    size: 18,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
          // Make Optional
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: _canToggleConsent() ? _toggleConsent : null,
              child: Opacity(
                opacity: _canToggleConsent() ? 1.0 : 0.45,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFFEF4444).withOpacity(0.4),
                    ),
                    color: const Color(0xFFFFF0F0),
                  ),
                  child: Text(
                    'Make Optional',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.getFontSize(11),
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFFEF4444),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),

      // ── Body ───────────────────────────────────────────────────────────────
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: _accentBlue))
          : RefreshIndicator(
              color: _accentBlue,
              onRefresh: _loadConsentData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.all(r.getSpacing(16)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Consent Status Card ─────────────────────────────
                    _buildStatusCard(r),
                    SizedBox(height: r.getSpacing(16)),

                    // ── Generate Link Card ──────────────────────────────
                    _buildGenerateLinkCard(r),
                    SizedBox(height: r.getSpacing(16)),

                    // ── Consent Form Content ────────────────────────────
                    _buildConsentFormCard(r),

                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
    );
  }

  // ── Consent Status Card ───────────────────────────────────────────────────

  Widget _buildStatusCard(ResponsiveHelper r) {
    final agreed = _agreedByClientId != null;

    return Container(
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
      padding: EdgeInsets.all(r.getSpacing(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  gradient: _gradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Center(
                  child: Icon(
                    Icons.info_outline,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Consent Status',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.getFontSize(14),
                  fontWeight: FontWeight.w600,
                  color: _textPrimary,
                ),
              ),
            ],
          ),

          SizedBox(height: r.getSpacing(14)),

          // Status pill
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(r.getSpacing(14)),
            decoration: BoxDecoration(
              color: agreed ? const Color(0xFFECFDF5) : const Color(0xFFFFF7ED),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: agreed
                    ? const Color(0xFF10B981).withOpacity(0.35)
                    : const Color(0xFFF97316).withOpacity(0.35),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  agreed ? Icons.check_circle : Icons.hourglass_top_rounded,
                  color: agreed
                      ? const Color(0xFF10B981)
                      : const Color(0xFFF97316),
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    agreed
                        ? 'Client agreed on ${_agreedAt != null ? DateFormat('dd MMM yyyy, hh:mm a').format(_agreedAt!) : 'Unknown date'}'
                        : _isConsentRequired
                        ? 'Client has not yet agreed.\n${_generatedLink != null ? 'Consent link has been generated.' : 'No consent link generated yet.'}'
                        : 'Consent is marked as optional.',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.getFontSize(12),
                      color: _textPrimary,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Generate Link Card ────────────────────────────────────────────────────

  Widget _buildGenerateLinkCard(ResponsiveHelper r) {
    return Container(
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
      padding: EdgeInsets.all(r.getSpacing(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  gradient: _gradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Center(
                  child: Icon(
                    Icons.link_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Consent Link',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.getFontSize(14),
                  fontWeight: FontWeight.w600,
                  color: _textPrimary,
                ),
              ),
            ],
          ),

          SizedBox(height: r.getSpacing(14)),

          // Generate button
          GestureDetector(
            onTap: _canGenerateLink() ? _generateConsentLink : null,
            child: Opacity(
              opacity: _canGenerateLink() ? 1.0 : 0.5,
              child: Container(
                width: double.infinity,
                height: 48,
                decoration: BoxDecoration(
                  gradient: _gradient,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: _accentBlue.withOpacity(0.28),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.flash_on, color: Colors.white, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        'Generate Consent Link',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w600,
                          fontSize: r.getFontSize(13),
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Generated link display
          if (_generatedLink != null) ...[
            SizedBox(height: r.getSpacing(12)),
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                horizontal: r.getSpacing(12),
                vertical: r.getSpacing(10),
              ),
              decoration: BoxDecoration(
                color: _bgItem,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _borderColor.withOpacity(0.20)),
              ),
              child: Row(
                children: [
                  ShaderMask(
                    shaderCallback: (b) => _gradient.createShader(b),
                    child: const Icon(
                      Icons.link,
                      size: 16,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _generatedLink!,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: r.getFontSize(11),
                        color: _textSecond,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: _generatedLink!));
                      ToastHelper.showSuccess('Link copied to clipboard');
                    },
                    child: Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: ShaderMask(
                        shaderCallback: (b) => _gradient.createShader(b),
                        child: const Icon(
                          Icons.copy,
                          size: 16,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ── Consent Form Content Card ─────────────────────────────────────────────

  Widget _buildConsentFormCard(ResponsiveHelper r) {
    return Container(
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
      padding: EdgeInsets.all(r.getSpacing(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  gradient: _gradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Center(
                  child: Icon(
                    Icons.description_outlined,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Consent Form Content',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.getFontSize(14),
                  fontWeight: FontWeight.w600,
                  color: _textPrimary,
                ),
              ),
            ],
          ),

          SizedBox(height: r.getSpacing(14)),

          // Title
          ShaderMask(
            shaderCallback: (b) => _gradient.createShader(b),
            child: Text(
              'Payment Terms & Client Consent',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: r.getFontSize(15),
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),

          SizedBox(height: r.getSpacing(10)),

          Container(
            padding: EdgeInsets.all(r.getSpacing(14)),
            decoration: BoxDecoration(
              color: _bgItem,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _borderColor.withOpacity(0.15)),
            ),
            child: Text(
              'This agreement confirms that the client agrees to the full payment terms as outlined below for the execution of the project. '
              'Payments will be released according to the milestone schedule after approvals by Client and MD. '
              'Delays beyond the due date may incur late fees as per policy. Refunds, if any, will follow the dispute resolution process and payment gateway policies. '
              'Any taxes and gateway charges are applicable as per invoice. '
              'Project-related media/documents may be stored and processed to deliver the service and for compliance. '
              'By proceeding, the client consents to the above terms and authorizes the team to execute the project as per the approved scope.',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: r.getFontSize(12),
                color: _textSecond,
                height: 1.6,
              ),
            ),
          ),

          SizedBox(height: r.getSpacing(12)),

          // Notes section
          Row(
            children: [
              ShaderMask(
                shaderCallback: (b) => _gradient.createShader(b),
                child: const Icon(
                  Icons.sticky_note_2_outlined,
                  size: 16,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                'Notes',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.getFontSize(13),
                  fontWeight: FontWeight.w600,
                  color: _textPrimary,
                ),
              ),
            ],
          ),
          SizedBox(height: r.getSpacing(8)),
          _noteItem(
            r,
            'Links generated for consent may expire or be revoked for security reasons.',
          ),
          SizedBox(height: r.getSpacing(6)),
          _noteItem(
            r,
            'Keep your registered email active for receiving updates and status notifications.',
          ),
        ],
      ),
    );
  }

  Widget _noteItem(ResponsiveHelper r, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 5),
          width: 5,
          height: 5,
          decoration: const BoxDecoration(
            gradient: _gradient,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: r.getFontSize(12),
              color: _textMuted,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }
}
