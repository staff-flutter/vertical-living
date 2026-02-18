import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:vertical_living/models/project.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/services/payment/payment_apis.dart';
import 'package:flutter/foundation.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/views/client/quote_details_page.dart';

class ClientQuotesPage extends StatefulWidget {
  final Project? project;
  final UserRole? userRole;
  
  const ClientQuotesPage({Key? key, this.project, this.userRole}) : super(key: key);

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

  void _checkAuthAndLoadData() {
    if (!_isAuthenticated()) {
      ToastHelper.showError('Access denied. Please login.');
      Navigator.pop(context);
      return;
    }
    _loadQuotes();
  }

  bool _isAuthenticated() {
    return widget.userRole != null && widget.project != null;
  }

  bool _canAccessQuotes() {
    if (widget.userRole == null) return false;
    return widget.userRole == UserRole.owner || 
           widget.userRole == UserRole.cto || 
           widget.userRole == UserRole.staff || 
           widget.userRole == UserRole.client;
  }

  Future<void> _loadQuotes() async {
    if (!_canAccessQuotes()) {
      ToastHelper.showError('You do not have permission to view this page');
      return;
    }

    setState(() => _loading = true);
    try {
      final quotes = await PaymentConfirmationService.getAllQuotes(widget.project!.id);
      setState(() {
        _quotes = quotes;
        _loading = false;
      });
    } catch (e, stackTrace) {
      setState(() => _loading = false);
      debugPrint('Error loading quotes: $e');
      debugPrint(stackTrace.toString());
      ToastHelper.showError('Failed to load quotes. Check debug console for details.');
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
          'Client Quotes',
          style: TextStyle(
            fontSize: r.getFontSize(18),
            fontWeight: FontWeight.w700,
            color: const Color(0xFF1F2937),
          ),
        ),
        actions: [
          IconButton(
            onPressed: _loadQuotes,
            icon: Icon(Icons.refresh, color: const Color(0xFF2563EB)),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _quotes.isEmpty
              ? _buildEmptyState(r)
              : ListView.builder(
                  padding: EdgeInsets.all(r.getSpacing(16)),
                  itemCount: _quotes.length,
                  itemBuilder: (context, index) {
                    return _buildQuoteCard(r, _quotes[index]);
                  },
                ),
    );
  }

  Widget _buildEmptyState(ResponsiveHelper r) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.article_outlined,
            size: r.getIconSize(64),
            color: Colors.grey[400],
          ),
          SizedBox(height: r.getSpacing(16)),
          Text(
            'No Quotes Available',
            style: TextStyle(
              fontSize: r.getFontSize(18),
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: r.getSpacing(8)),
          Text(
            'Quotes will appear here once they are created',
            style: TextStyle(
              fontSize: r.getFontSize(14),
              color: Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildQuoteCard(ResponsiveHelper r, Map<String, dynamic> quote) {
    final quoteId = quote['_id'] ?? 'N/A';
    final quoteNo = quote['quoteNo'] ?? 'N/A';
    final grandTotal = quote['grandTotal'] ?? 0;
    final status = quote['status'] ?? '';
    final createdAt = quote['createdAt'];
    final furnitures = quote['furnitures'] as List<dynamic>? ?? [];
    
    return GestureDetector(
      onTap: () {
        // Debug statement to verify the quote ID before navigation
        debugPrint('Tapped on Quote No: $quoteNo with ID: $quoteId');

        if (quoteId == 'N/A') {
          ToastHelper.showError('This quote has an invalid ID and cannot be opened.');
          return;
        }

        if (widget.project != null && widget.userRole != null) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => QuoteDetailsPage(
                project: widget.project!,
                userRole: widget.userRole!,
                quoteId: quoteId,
                quoteNo: quoteNo,
              ),
            ),
          );
        } else {
          ToastHelper.showError("Project or user data is missing.");
        }
      },
      child: Card(
        margin: EdgeInsets.only(bottom: r.getSpacing(12)),
        child: Padding(
          padding: EdgeInsets.all(r.getSpacing(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Quote No: $quoteNo',
                    style: TextStyle(
                      fontSize: r.getFontSize(16),
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF2563EB),
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: r.getSpacing(8),
                      vertical: r.getSpacing(4),
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${status}', style: TextStyle(
                        fontSize: r.getFontSize(14),
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: r.getSpacing(12)),
              // if (createdAt != null)
                Text(
                  'This quote includes all pricing details and is ready for client review.', style: TextStyle(
                    fontSize: r.getFontSize(12),
                    color: Colors.black,
                  ),
                ),

              SizedBox(height: r.getSpacing(12)),

            ],
          ),
        ),
      ),
    );
  }
}