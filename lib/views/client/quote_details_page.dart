// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:vertical_living/models/project.dart';
// import 'package:vertical_living/models/user_role.dart';
// import 'package:vertical_living/services/payment/payment_apis.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/utils/toast_helper.dart';

// class QuoteDetailsPage extends StatefulWidget {
//   final Project project;
//   final UserRole userRole;
//   final String quoteId;
//   final String quoteNo;

//   const QuoteDetailsPage({
//     Key? key,
//     required this.project,
//     required this.userRole,
//     required this.quoteId,
//     required this.quoteNo,
//   }) : super(key: key);

//   @override
//   _QuoteDetailsPageState createState() => _QuoteDetailsPageState();
// }

// class _QuoteDetailsPageState extends State<QuoteDetailsPage> {
//   bool _loading = true;
//   Map<String, dynamic>? _quoteData;
//   String? _error;

//   @override
//   void initState() {
//     super.initState();
//     _fetchQuoteDetails();
//   }

//   Future<void> _fetchQuoteDetails() async {
//     setState(() {
//       _loading = true;
//       _error = null;
//     });
//     try {
//       final data = await PaymentConfirmationService.getSingleQuote(widget.project.id, widget.quoteId);
//       setState(() {
//         _quoteData = data;
//         _loading = false;
//       });
//     } catch (e) {

//       String errorMessage;
//       if (e.toString().contains('Cannot GET')) {
//         errorMessage = "API endpoint not found. Please check if the server route '/api/paymentconfirmation/getsinglequote/' is configured correctly.";
//       } else {
//         errorMessage = "Failed to load quote details: ${e.toString()}";
//       }

//       setState(() {
//         _error = errorMessage;
//         _loading = false;
//       });
//       ToastHelper.showError(errorMessage);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final responsive = ResponsiveHelper(context);
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Quote Details - ${widget.quoteNo}'),
//         actions: [
//           IconButton(
//             icon: Icon(Icons.refresh),
//             onPressed: _fetchQuoteDetails,
//           ),
//         ],
//       ),
//       body: _buildBody(responsive),
//     );
//   }

//   Widget _buildBody(ResponsiveHelper responsive) {
//     if (_loading) {
//       return const Center(child: CircularProgressIndicator());
//     }
//     if (_error != null) {
//       return Center(
//         child: Padding(
//           padding: const EdgeInsets.all(16.0),
//           child: Text(_error!, textAlign: TextAlign.center),
//         ),
//       );
//     }
//     if (_quoteData == null) {
//       return const Center(child: Text("No quote data available."));
//     }

//     final quoteDetails = _quoteData!['quoteId'];
//     if (quoteDetails == null) {
//       return const Center(child: Text("Quote details are missing in the API response."));
//     }
//     final furnitures = quoteDetails['furnitures'] as List<dynamic>? ?? [];

//     return SafeArea(
//       child: SingleChildScrollView(
//         padding: EdgeInsets.all(responsive.getSpacing(16)),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.end,
//               children: [
//                 Text(
//                   'Total Cost: ₹${quoteDetails['grandTotal']}',
//                   style: TextStyle(
//                     fontSize: responsive.getFontSize(18),
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ],
//             ),
//             SizedBox(height: responsive.getSpacing(16)),
//             ...furnitures.map((furniture) => _buildFurnitureCard(responsive, furniture)).toList(),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildFurnitureCard(ResponsiveHelper responsive, Map<String, dynamic> furniture) {
//     return Card(
//       margin: EdgeInsets.only(bottom: responsive.getSpacing(16)),
//       elevation: 4,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: ExpansionTile(
//         tilePadding: EdgeInsets.all(responsive.getSpacing(16)),
//         childrenPadding: EdgeInsets.all(responsive.getSpacing(16)),
//         title: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               'Product: ${furniture['furnitureName'] ?? 'Unnamed Product'}',
//               style: TextStyle(
//                 fontSize: responsive.getFontSize(16),
//                 fontWeight: FontWeight.bold,
//                 color: Colors.blue[700],
//               ),
//             ),
//             SizedBox(height: responsive.getSpacing(8)),
//             Container(
//               padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//               decoration: BoxDecoration(
//                 color: Colors.green[100],
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               child: Text(
//                 'Total: ₹${furniture['furnitureTotal'] ?? 0}',
//                 style: TextStyle(
//                   fontSize: responsive.getFontSize(14),
//                   fontWeight: FontWeight.bold,
//                   color: Colors.green[700],
//                 ),
//               ),
//             ),
//           ],
//         ),
//         children: [
//           _buildCoreMaterialsTable(responsive, furniture['coreMaterials'] as List<dynamic>? ?? [], furniture['coreMaterialsTotal']),
//           SizedBox(height: responsive.getSpacing(12)),
//           _buildFittingsTable(responsive, furniture['fittingsAndAccessories'] as List<dynamic>? ?? [], furniture['fittingsAndAccessoriesTotal']),
//           SizedBox(height: responsive.getSpacing(12)),
//           _buildGluesTable(responsive, furniture['glues'] as List<dynamic>? ?? [], furniture['gluesTotal']),
//           SizedBox(height: responsive.getSpacing(12)),
//           _buildNonBrandedTable(responsive, furniture['nonBrandMaterials'] as List<dynamic>? ?? [], furniture['nonBrandMaterialsTotal']),
//         ],
//       ),
//     );
//   }

//   Widget _buildCoreMaterialsTable(ResponsiveHelper responsive, List<dynamic> items, num total) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text('Core Materials (Total: ₹$total)', style: TextStyle(fontWeight: FontWeight.bold)),
//         SizedBox(height: 8),
//         SingleChildScrollView(
//           scrollDirection: Axis.horizontal,
//           child: DataTable(
//             columns: const [
//               DataColumn(label: Text('IMAGE')),
//               DataColumn(label: Text('ITEM NAME')),
//               DataColumn(label: Text('PLYWOOD QTY')),
//               DataColumn(label: Text('PLYWOOD THK')),
//               DataColumn(label: Text('LAMINATE QTY')),
//               DataColumn(label: Text('LAMINATE THK')),
//               DataColumn(label: Text('NO. OF CARPENTERS / DAY')),
//               DataColumn(label: Text('NO. OF DAYS')),
//               DataColumn(label: Text('TOTAL')),
//               DataColumn(label: Text('ACTIONS')),
//             ],
//             rows: items.map((item) => DataRow(
//               cells: [
//                 DataCell(Text(item['imageUrl'] ?? '-')),
//                 DataCell(Text(item['itemName'] ?? '')),
//                 DataCell(Text(item['plywoodNos']?['quantity']?.toString() ?? '0')),
//                 DataCell(Text(item['plywoodNos']?['thickness']?.toString() ?? '0')),
//                 DataCell(Text(item['laminateNos']?['quantity']?.toString() ?? '0')),
//                 DataCell(Text(item['laminateNos']?['thickness']?.toString() ?? '0')),
//                 DataCell(Text(item['carpenters']?.toString() ?? '0')),
//                 DataCell(Text(item['days']?.toString() ?? '0')),
//                 DataCell(Text('₹${item['rowTotal']}')),
//                 DataCell(Text('-')),
//               ],
//             )).toList(),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildFittingsTable(ResponsiveHelper responsive, List<dynamic> items, num total) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text('Fittings & Accessories (Total: ₹$total)', style: TextStyle(fontWeight: FontWeight.bold)),
//         SizedBox(height: 8),
//         SingleChildScrollView(
//           scrollDirection: Axis.horizontal,
//           child: DataTable(
//             columns: const [
//               DataColumn(label: Text('ITEM NAME')),
//               DataColumn(label: Text('DESCRIPTION')),
//               DataColumn(label: Text('QUANTITY')),
//               DataColumn(label: Text('COST')),
//               DataColumn(label: Text('TOTAL')),
//               DataColumn(label: Text('ACTIONS')),
//             ],
//             rows: items.map((item) => DataRow(
//               cells: [
//                 DataCell(Text(item['itemName'] ?? '')),
//                 DataCell(Text(item['description'] ?? '-')),
//                 DataCell(Text(item['quantity']?.toString() ?? '0')),
//                 DataCell(Text(item['cost']?.toString() ?? '0')),
//                 DataCell(Text('₹${item['rowTotal']}')),
//                 DataCell(Text('-')),
//               ],
//             )).toList(),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildGluesTable(ResponsiveHelper responsive, List<dynamic> items, num total) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text('Glues (Total: ₹$total)', style: TextStyle(fontWeight: FontWeight.bold)),
//         SizedBox(height: 8),
//         SingleChildScrollView(
//           scrollDirection: Axis.horizontal,
//           child: DataTable(
//             columns: const [
//               DataColumn(label: Text('ITEM NAME')),
//               DataColumn(label: Text('DESCRIPTION')),
//               DataColumn(label: Text('QUANTITY')),
//               DataColumn(label: Text('COST')),
//               DataColumn(label: Text('TOTAL')),
//               DataColumn(label: Text('ACTIONS')),
//             ],
//             rows: items.map((item) => DataRow(
//               cells: [
//                 DataCell(Text(item['itemName'] ?? '')),
//                 DataCell(Text(item['description'] ?? '-')),
//                 DataCell(Text(item['quantity']?.toString() ?? '0')),
//                 DataCell(Text(item['cost']?.toString() ?? '0')),
//                 DataCell(Text('₹${item['rowTotal']}')),
//                 DataCell(Text('-')),
//               ],
//             )).toList(),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildNonBrandedTable(ResponsiveHelper responsive, List<dynamic> items, num total) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text('Non-Branded Materials (Total: ₹$total)', style: TextStyle(fontWeight: FontWeight.bold)),
//         SizedBox(height: 8),
//         SingleChildScrollView(
//           scrollDirection: Axis.horizontal,
//           child: DataTable(
//             columns: const [
//               DataColumn(label: Text('ITEM NAME')),
//               DataColumn(label: Text('DESCRIPTION')),
//               DataColumn(label: Text('QUANTITY')),
//               DataColumn(label: Text('COST')),
//               DataColumn(label: Text('TOTAL')),
//               DataColumn(label: Text('ACTIONS')),
//             ],
//             rows: items.map((item) => DataRow(
//               cells: [
//                 DataCell(Text(item['itemName'] ?? '')),
//                 DataCell(Text(item['description'] ?? '-')),
//                 DataCell(Text(item['quantity']?.toString() ?? '0')),
//                 DataCell(Text(item['cost']?.toString() ?? '0')),
//                 DataCell(Text('₹${item['rowTotal']}')),
//                 DataCell(Text('-')),
//               ],
//             )).toList(),
//           ),
//         ),
//       ],
//     );
//   }
// }
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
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

class QuoteDetailsPage extends StatefulWidget {
  final Project project;
  final UserRole userRole;
  final String quoteId;
  final String quoteNo;

  const QuoteDetailsPage({
    Key? key,
    required this.project,
    required this.userRole,
    required this.quoteId,
    required this.quoteNo,
  }) : super(key: key);

  @override
  State<QuoteDetailsPage> createState() => _QuoteDetailsPageState();
}

class _QuoteDetailsPageState extends State<QuoteDetailsPage> {
  bool _loading = true;
  Map<String, dynamic>? _quoteData;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchQuoteDetails();
  }

  Future<void> _fetchQuoteDetails() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await PaymentConfirmationService.getSingleQuote(
        widget.project.id,
        widget.quoteId,
      );
      setState(() {
        _quoteData = data;
        _loading = false;
      });
    } catch (e) {
      String msg = e.toString().contains('Cannot GET')
          ? 'API endpoint not found. Please check server configuration.'
          : 'Failed to load quote details: ${e.toString()}';
      setState(() {
        _error = msg;
        _loading = false;
      });
      ToastHelper.showError(msg);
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
              'Quote Details',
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
                    widget.quoteNo,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.getFontSize(11),
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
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
              onTap: _fetchQuoteDetails,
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

      body: _buildBody(r),
    );
  }

  // ── Body ──────────────────────────────────────────────────────────────────

  Widget _buildBody(ResponsiveHelper r) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: _accentBlue));
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(r.getSpacing(24)),
          child: Container(
            padding: EdgeInsets.all(r.getSpacing(16)),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF0F0),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: const Color(0xFFEF4444).withOpacity(0.30),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  color: Color(0xFFEF4444),
                  size: 22,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _error!,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.getFontSize(12),
                      color: _textSecond,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.left,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_quoteData == null) {
      return _buildEmptyState(r, 'No quote data available.');
    }

    final quoteDetails = _quoteData!['quoteId'];
    if (quoteDetails == null) {
      return _buildEmptyState(
        r,
        'Quote details are missing in the API response.',
      );
    }

    final grandTotal = quoteDetails['grandTotal'] ?? 0;
    final furnitures = quoteDetails['furnitures'] as List<dynamic>? ?? [];

    return SafeArea(
      child: RefreshIndicator(
        color: _accentBlue,
        onRefresh: _fetchQuoteDetails,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.all(r.getSpacing(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Grand Total Card ─────────────────────────────────
              _buildGrandTotalCard(r, grandTotal),
              SizedBox(height: r.getSpacing(16)),

              // ── Furniture count badge ────────────────────────────
              if (furnitures.isNotEmpty) ...[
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
                          Icons.chair_outlined,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Products (${furnitures.length})',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: r.getFontSize(14),
                        fontWeight: FontWeight.w600,
                        color: _textPrimary,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: r.getSpacing(12)),
              ],

              // ── Furniture cards ──────────────────────────────────
              ...furnitures
                  .map((f) => _buildFurnitureCard(r, f as Map<String, dynamic>))
                  .toList(),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  // ── Grand Total Card ──────────────────────────────────────────────────────

  Widget _buildGrandTotalCard(ResponsiveHelper r, dynamic total) {
    return Container(
      padding: EdgeInsets.all(r.getSpacing(16)),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF5B89FF), Color(0xFFA2B8FF), Color(0xFFA4B9FF)],
        ),
        boxShadow: [
          BoxShadow(
            color: _accentBlue.withOpacity(0.28),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.20),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withOpacity(0.30)),
            ),
            child: const Center(
              child: Icon(
                Icons.account_balance_wallet_outlined,
                color: Colors.white,
                size: 22,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Grand Total',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.getFontSize(12),
                  color: Colors.white.withOpacity(0.80),
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '₹$total',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.getFontSize(24),
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Furniture Card ────────────────────────────────────────────────────────

  Widget _buildFurnitureCard(
    ResponsiveHelper r,
    Map<String, dynamic> furniture,
  ) {
    final name = furniture['furnitureName'] as String? ?? 'Unnamed Product';
    final total = furniture['furnitureTotal'] ?? 0;
    final coreMaterials = furniture['coreMaterials'] as List<dynamic>? ?? [];
    final fittings =
        furniture['fittingsAndAccessories'] as List<dynamic>? ?? [];
    final glues = furniture['glues'] as List<dynamic>? ?? [];
    final nonBranded = furniture['nonBrandMaterials'] as List<dynamic>? ?? [];

    return Container(
      margin: EdgeInsets.only(bottom: r.getSpacing(12)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _borderColor.withOpacity(0.12)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: EdgeInsets.symmetric(
            horizontal: r.getSpacing(14),
            vertical: r.getSpacing(6),
          ),
          childrenPadding: EdgeInsets.zero,
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: _gradient,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Center(
              child: Icon(Icons.chair_outlined, color: Colors.white, size: 18),
            ),
          ),
          title: Text(
            name,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: r.getFontSize(13),
              fontWeight: FontWeight.w600,
              color: _textPrimary,
            ),
          ),
          subtitle: Row(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 4),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: const Color(0xFF10B981).withOpacity(0.30),
                  ),
                ),
                child: Text(
                  '₹$total',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.getFontSize(11),
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF10B981),
                  ),
                ),
              ),
            ],
          ),
          trailing: Icon(
            Icons.expand_more,
            size: r.getIconSize(18),
            color: _textMuted,
          ),
          children: [
            Container(
              margin: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              decoration: BoxDecoration(
                color: _bgItem,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _borderColor.withOpacity(0.10)),
              ),
              child: Column(
                children: [
                  if (coreMaterials.isNotEmpty)
                    _buildMaterialSection(
                      r,
                      title: 'Core Materials',
                      icon: Icons.layers_outlined,
                      total: furniture['coreMaterialsTotal'],
                      child: _buildCoreMaterialsList(r, coreMaterials),
                    ),
                  if (fittings.isNotEmpty)
                    _buildMaterialSection(
                      r,
                      title: 'Fittings & Accessories',
                      icon: Icons.build_outlined,
                      total: furniture['fittingsAndAccessoriesTotal'],
                      child: _buildGenericItemsList(r, fittings),
                    ),
                  if (glues.isNotEmpty)
                    _buildMaterialSection(
                      r,
                      title: 'Glues',
                      icon: Icons.water_drop_outlined,
                      total: furniture['gluesTotal'],
                      child: _buildGenericItemsList(r, glues),
                    ),
                  if (nonBranded.isNotEmpty)
                    _buildMaterialSection(
                      r,
                      title: 'Non-Branded Materials',
                      icon: Icons.category_outlined,
                      total: furniture['nonBrandMaterialsTotal'],
                      child: _buildGenericItemsList(r, nonBranded),
                    ),
                  if (coreMaterials.isEmpty &&
                      fittings.isEmpty &&
                      glues.isEmpty &&
                      nonBranded.isEmpty)
                    Padding(
                      padding: EdgeInsets.all(r.getSpacing(16)),
                      child: Text(
                        'No material details available.',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: r.getFontSize(12),
                          color: _textMuted,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Material section wrapper ──────────────────────────────────────────────

  Widget _buildMaterialSection(
    ResponsiveHelper r, {
    required String title,
    required IconData icon,
    required dynamic total,
    required Widget child,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            r.getSpacing(14),
            r.getSpacing(14),
            r.getSpacing(14),
            r.getSpacing(8),
          ),
          child: Row(
            children: [
              ShaderMask(
                shaderCallback: (b) => _gradient.createShader(b),
                child: Icon(icon, size: 15, color: Colors.white),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.getFontSize(12),
                    fontWeight: FontWeight.w600,
                    color: _textPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: _bgCard,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: _borderColor.withOpacity(0.20)),
                ),
                child: Text(
                  '₹$total',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.getFontSize(11),
                    fontWeight: FontWeight.w600,
                    color: _accentBlue,
                  ),
                ),
              ),
            ],
          ),
        ),
        child,
        Container(
          height: 1,
          margin: EdgeInsets.symmetric(horizontal: r.getSpacing(14)),
          color: _borderColor.withOpacity(0.08),
        ),
      ],
    );
  }

  // ── Core materials list ───────────────────────────────────────────────────

  Widget _buildCoreMaterialsList(ResponsiveHelper r, List<dynamic> items) {
    return Column(
      children: items.map((item) {
        final i = item as Map<String, dynamic>;
        return _itemRow(
          r,
          cells: [
            _cell(r, 'Item', i['itemName'] ?? '-'),
            _cell(
              r,
              'Plywood Qty',
              i['plywoodNos']?['quantity']?.toString() ?? '0',
            ),
            _cell(
              r,
              'Plywood Thk',
              i['plywoodNos']?['thickness']?.toString() ?? '0',
            ),
            _cell(
              r,
              'Laminate Qty',
              i['laminateNos']?['quantity']?.toString() ?? '0',
            ),
            _cell(
              r,
              'Laminate Thk',
              i['laminateNos']?['thickness']?.toString() ?? '0',
            ),
            _cell(r, 'Carpenters/Day', i['carpenters']?.toString() ?? '0'),
            _cell(r, 'Days', i['days']?.toString() ?? '0'),
            _cell(r, 'Row Total', '₹${i['rowTotal'] ?? 0}', highlight: true),
          ],
        );
      }).toList(),
    );
  }

  // ── Generic items list (fittings / glues / non-branded) ──────────────────

  Widget _buildGenericItemsList(ResponsiveHelper r, List<dynamic> items) {
    return Column(
      children: items.map((item) {
        final i = item as Map<String, dynamic>;
        return _itemRow(
          r,
          cells: [
            _cell(r, 'Item', i['itemName'] ?? '-'),
            _cell(r, 'Description', i['description'] ?? '-'),
            _cell(r, 'Qty', i['quantity']?.toString() ?? '0'),
            _cell(r, 'Cost', '₹${i['cost'] ?? 0}'),
            _cell(r, 'Row Total', '₹${i['rowTotal'] ?? 0}', highlight: true),
          ],
        );
      }).toList(),
    );
  }

  // ── Item row ──────────────────────────────────────────────────────────────

  Widget _itemRow(ResponsiveHelper r, {required List<Widget> cells}) {
    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: r.getSpacing(10),
        vertical: r.getSpacing(4),
      ),
      padding: EdgeInsets.all(r.getSpacing(10)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _borderColor.withOpacity(0.10)),
      ),
      child: Wrap(
        spacing: r.getSpacing(12),
        runSpacing: r.getSpacing(8),
        children: cells,
      ),
    );
  }

  // ── Cell helper ───────────────────────────────────────────────────────────

  Widget _cell(
    ResponsiveHelper r,
    String label,
    String value, {
    bool highlight = false,
  }) {
    return SizedBox(
      width: 90,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: r.getFontSize(9),
              color: _textMuted,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: r.getFontSize(12),
              color: highlight ? _accentBlue : _textPrimary,
              fontWeight: highlight ? FontWeight.w700 : FontWeight.w500,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // ── Empty state ───────────────────────────────────────────────────────────

  Widget _buildEmptyState(ResponsiveHelper r, String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              gradient: _gradient,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Center(
              child: Icon(
                Icons.receipt_long_outlined,
                color: Colors.white,
                size: 30,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: r.getFontSize(13),
              color: _textMuted,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
