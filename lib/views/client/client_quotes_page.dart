// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';

// import 'package:vertical_living/models/project.dart';
// import 'package:vertical_living/models/user_role.dart';
// import 'package:vertical_living/services/payment/payment_apis.dart';
// import 'package:flutter/foundation.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'package:vertical_living/views/client/quote_details_page.dart';

// class ClientQuotesPage extends StatefulWidget {
//   final Project? project;
//   final UserRole? userRole;

//   const ClientQuotesPage({Key? key, this.project, this.userRole}) : super(key: key);

//   @override
//   State<ClientQuotesPage> createState() => _ClientQuotesPageState();
// }

// class _ClientQuotesPageState extends State<ClientQuotesPage> {
//   List<dynamic> _quotes = [];
//   bool _loading = false;

//   @override
//   void initState() {
//     super.initState();
//     _checkAuthAndLoadData();
//   }

//   void _checkAuthAndLoadData() {
//     if (!_isAuthenticated()) {
//       ToastHelper.showError('Access denied. Please login.');
//       Navigator.pop(context);
//       return;
//     }
//     _loadQuotes();
//   }

//   bool _isAuthenticated() {
//     return widget.userRole != null && widget.project != null;
//   }

//   bool _canAccessQuotes() {
//     if (widget.userRole == null) return false;
//     return widget.userRole == UserRole.owner ||
//            widget.userRole == UserRole.cto ||
//            widget.userRole == UserRole.staff ||
//            widget.userRole == UserRole.client;
//   }

//   Future<void> _loadQuotes() async {
//     if (!_canAccessQuotes()) {
//       ToastHelper.showError('You do not have permission to view this page');
//       return;
//     }

//     setState(() => _loading = true);
//     try {
//       final quotes = await PaymentConfirmationService.getAllQuotes(widget.project!.id);
//       setState(() {
//         _quotes = quotes;
//         _loading = false;
//       });
//     } catch (e, stackTrace) {
//       setState(() => _loading = false);
//       debugPrint('Error loading quotes: $e');
//       debugPrint(stackTrace.toString());
//       ToastHelper.showError('Failed to load quotes. Check debug console for details.');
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
//         title: Text(
//           'Client Quotes',
//           style: TextStyle(
//             fontSize: r.getFontSize(18),
//             fontWeight: FontWeight.w700,
//             color: const Color(0xFF1F2937),
//           ),
//         ),
//         actions: [
//           IconButton(
//             onPressed: _loadQuotes,
//             icon: Icon(Icons.refresh, color: const Color(0xFF2563EB)),
//             tooltip: 'Refresh',
//           ),
//         ],
//       ),
//       body: _loading
//           ? const Center(child: CircularProgressIndicator())
//           : _quotes.isEmpty
//               ? _buildEmptyState(r)
//               : ListView.builder(
//                   padding: EdgeInsets.all(r.getSpacing(16)),
//                   itemCount: _quotes.length,
//                   itemBuilder: (context, index) {
//                     return _buildQuoteCard(r, _quotes[index]);
//                   },
//                 ),
//     );
//   }

//   Widget _buildEmptyState(ResponsiveHelper r) {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Icon(
//             Icons.article_outlined,
//             size: r.getIconSize(64),
//             color: Colors.grey[400],
//           ),
//           SizedBox(height: r.getSpacing(16)),
//           Text(
//             'No Quotes Available',
//             style: TextStyle(
//               fontSize: r.getFontSize(18),
//               fontWeight: FontWeight.w600,
//               color: Colors.grey[600],
//             ),
//           ),
//           SizedBox(height: r.getSpacing(8)),
//           Text(
//             'Quotes will appear here once they are created',
//             style: TextStyle(
//               fontSize: r.getFontSize(14),
//               color: Colors.grey[500],
//             ),
//             textAlign: TextAlign.center,
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildQuoteCard(ResponsiveHelper r, Map<String, dynamic> quote) {
//     final quoteId = quote['_id'] ?? 'N/A';
//     final quoteNo = quote['quoteNo'] ?? 'N/A';
//     final grandTotal = quote['grandTotal'] ?? 0;
//     final status = quote['status'] ?? '';
//     final createdAt = quote['createdAt'];
//     final furnitures = quote['furnitures'] as List<dynamic>? ?? [];

//     return GestureDetector(
//       onTap: () {
//         // Debug statement to verify the quote ID before navigation
//         debugPrint('Tapped on Quote No: $quoteNo with ID: $quoteId');

//         if (quoteId == 'N/A') {
//           ToastHelper.showError('This quote has an invalid ID and cannot be opened.');
//           return;
//         }

//         if (widget.project != null && widget.userRole != null) {
//           Navigator.push(
//             context,
//             MaterialPageRoute(
//               builder: (context) => QuoteDetailsPage(
//                 project: widget.project!,
//                 userRole: widget.userRole!,
//                 quoteId: quoteId,
//                 quoteNo: quoteNo,
//               ),
//             ),
//           );
//         } else {
//           ToastHelper.showError("Project or user data is missing.");
//         }
//       },
//       child: Card(
//         margin: EdgeInsets.only(bottom: r.getSpacing(12)),
//         child: Padding(
//           padding: EdgeInsets.all(r.getSpacing(16)),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Text(
//                     'Quote No: $quoteNo',
//                     style: TextStyle(
//                       fontSize: r.getFontSize(16),
//                       fontWeight: FontWeight.w700,
//                       color: const Color(0xFF2563EB),
//                     ),
//                   ),
//                   Container(
//                     padding: EdgeInsets.symmetric(
//                       horizontal: r.getSpacing(8),
//                       vertical: r.getSpacing(4),
//                     ),
//                     decoration: BoxDecoration(
//                       color: const Color(0xFF10B981),
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: Text(
//                       '${status}', style: TextStyle(
//                         fontSize: r.getFontSize(14),
//                         fontWeight: FontWeight.w700,
//                         color: Colors.white,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//               SizedBox(height: r.getSpacing(12)),
//               // if (createdAt != null)
//                 Text(
//                   'This quote includes all pricing details and is ready for client review.', style: TextStyle(
//                     fontSize: r.getFontSize(12),
//                     color: Colors.black,
//                   ),
//                 ),

//               SizedBox(height: r.getSpacing(12)),

//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

import 'package:vertical_living/models/project.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/services/payment/payment_apis.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/views/client/quote_details_page.dart';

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

class ClientQuotesPage extends StatefulWidget {
  final Project? project;
  final UserRole? userRole;

  const ClientQuotesPage({Key? key, this.project, this.userRole})
    : super(key: key);

  @override
  State<ClientQuotesPage> createState() => _ClientQuotesPageState();
}

class _ClientQuotesPageState extends State<ClientQuotesPage> {
  List<dynamic> _quotes = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _checkAuthAndLoadData();
  }

  // ── Auth & permissions ────────────────────────────────────────────────────

  void _checkAuthAndLoadData() {
    if (!_isAuthenticated()) {
      ToastHelper.showError('Access denied. Please login.');
      Navigator.pop(context);
      return;
    }
    _loadQuotes();
  }

  bool _isAuthenticated() => widget.userRole != null && widget.project != null;

  bool _canAccessQuotes() {
    if (widget.userRole == null) return false;
    return widget.userRole == UserRole.owner ||
        widget.userRole == UserRole.cto ||
        widget.userRole == UserRole.staff ||
        widget.userRole == UserRole.client;
  }

  // ── Loader ────────────────────────────────────────────────────────────────

  Future<void> _loadQuotes() async {
    if (!_canAccessQuotes()) {
      ToastHelper.showError('You do not have permission to view this page');
      return;
    }
    setState(() => _loading = true);
    try {
      final quotes = await PaymentConfirmationService.getAllQuotes(
        widget.project!.id,
      );
      setState(() {
        _quotes = quotes;
        _loading = false;
      });
    } catch (e, stack) {
      setState(() => _loading = false);
      debugPrint('Error loading quotes: $e\n$stack');
      ToastHelper.showError('Failed to load quotes');
    }
  }

  // ── Status helpers ────────────────────────────────────────────────────────

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return const Color(0xFF10B981);
      case 'rejected':
        return const Color(0xFFEF4444);
      case 'pending':
        return const Color(0xFFF97316);
      default:
        return _accentBlue;
    }
  }

  Color _statusBg(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return const Color(0xFFECFDF5);
      case 'rejected':
        return const Color(0xFFFFF0F0);
      case 'pending':
        return const Color(0xFFFFF7ED);
      default:
        return _bgItem;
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
              'Client Quotes',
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
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: _loadQuotes,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: _bgItem,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: _borderColor.withOpacity(0.25)),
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
        ],
      ),

      // ── Body ───────────────────────────────────────────────────────────────
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: _accentBlue))
          : RefreshIndicator(
              color: _accentBlue,
              onRefresh: _loadQuotes,
              child: _quotes.isEmpty
                  ? _buildEmptyState(r)
                  : ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.all(r.getSpacing(16)),
                      itemCount: _quotes.length,
                      itemBuilder: (_, i) => _buildQuoteCard(r, _quotes[i]),
                    ),
            ),
    );
  }

  // ── Empty state ───────────────────────────────────────────────────────────

  Widget _buildEmptyState(ResponsiveHelper r) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(height: MediaQuery.of(context).size.height * 0.25),
        Center(
          child: Column(
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  gradient: _gradient,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Center(
                  child: Icon(
                    Icons.article_outlined,
                    color: Colors.white,
                    size: 34,
                  ),
                ),
              ),
              SizedBox(height: r.getSpacing(16)),
              Text(
                'No Quotes Available',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.getFontSize(16),
                  fontWeight: FontWeight.w600,
                  color: _textPrimary,
                ),
              ),
              SizedBox(height: r.getSpacing(6)),
              Text(
                'Quotes will appear here once they are created',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.getFontSize(12),
                  color: _textMuted,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── Quote card ────────────────────────────────────────────────────────────

  Widget _buildQuoteCard(ResponsiveHelper r, Map<String, dynamic> quote) {
    final quoteId = quote['_id'] ?? 'N/A';
    final quoteNo = quote['quoteNo'] ?? 'N/A';
    final grandTotal = quote['grandTotal'] ?? 0;
    final status = (quote['status'] ?? 'pending') as String;

    return GestureDetector(
      onTap: () {
        debugPrint('Tapped on Quote No: $quoteNo with ID: $quoteId');

        if (quoteId == 'N/A') {
          ToastHelper.showError(
            'This quote has an invalid ID and cannot be opened.',
          );
          return;
        }

        if (widget.project != null && widget.userRole != null) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => QuoteDetailsPage(
                project: widget.project!,
                userRole: widget.userRole!,
                quoteId: quoteId,
                quoteNo: quoteNo,
              ),
            ),
          );
        } else {
          ToastHelper.showError('Project or user data is missing.');
        }
      },
      child: Container(
        margin: EdgeInsets.only(bottom: r.getSpacing(12)),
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
        child: Padding(
          padding: EdgeInsets.all(r.getSpacing(16)),
          child: Row(
            children: [
              // ── Icon container ─────────────────────────────────────
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: _gradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(
                  child: Icon(
                    Icons.receipt_long_outlined,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),

              const SizedBox(width: 14),

              // ── Info ───────────────────────────────────────────────
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Quote number
                    ShaderMask(
                      shaderCallback: (b) => _gradient.createShader(b),
                      child: Text(
                        'Quote No: $quoteNo',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: r.getFontSize(13),
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Includes all pricing details for client review.',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: r.getFontSize(11),
                        color: _textMuted,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 10),

              // ── Status badge + arrow ───────────────────────────────
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _statusBg(status),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: _statusColor(status).withOpacity(0.30),
                      ),
                    ),
                    child: Text(
                      status[0].toUpperCase() + status.substring(1),
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: r.getFontSize(10),
                        fontWeight: FontWeight.w600,
                        color: _statusColor(status),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Icon(
                    Icons.arrow_forward_ios,
                    size: 13,
                    color: _textMuted,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
