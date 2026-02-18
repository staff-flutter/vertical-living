import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:vertical_living/models/project.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/services/payment/payment_apis.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';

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
  _QuoteDetailsPageState createState() => _QuoteDetailsPageState();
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
      final data = await PaymentConfirmationService.getSingleQuote(widget.project.id, widget.quoteId);
      setState(() {
        _quoteData = data;
        _loading = false;
      });
    } catch (e) {

      String errorMessage;
      if (e.toString().contains('Cannot GET')) {
        errorMessage = "API endpoint not found. Please check if the server route '/api/paymentconfirmation/getsinglequote/' is configured correctly.";
      } else {
        errorMessage = "Failed to load quote details: ${e.toString()}";
      }
      
      setState(() {
        _error = errorMessage;
        _loading = false;
      });
      ToastHelper.showError(errorMessage);
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    return Scaffold(
      appBar: AppBar(
        title: Text('Quote Details - ${widget.quoteNo}'),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: _fetchQuoteDetails,
          ),
        ],
      ),
      body: _buildBody(responsive),
    );
  }

  Widget _buildBody(ResponsiveHelper responsive) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(_error!, textAlign: TextAlign.center),
        ),
      );
    }
    if (_quoteData == null) {
      return const Center(child: Text("No quote data available."));
    }

    final quoteDetails = _quoteData!['quoteId'];
    if (quoteDetails == null) {
      return const Center(child: Text("Quote details are missing in the API response."));
    }
    final furnitures = quoteDetails['furnitures'] as List<dynamic>? ?? [];

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(responsive.getSpacing(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  'Total Cost: ₹${quoteDetails['grandTotal']}',
                  style: TextStyle(
                    fontSize: responsive.getFontSize(18),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: responsive.getSpacing(16)),
            ...furnitures.map((furniture) => _buildFurnitureCard(responsive, furniture)).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildFurnitureCard(ResponsiveHelper responsive, Map<String, dynamic> furniture) {
    return Card(
      margin: EdgeInsets.only(bottom: responsive.getSpacing(16)),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ExpansionTile(
        tilePadding: EdgeInsets.all(responsive.getSpacing(16)),
        childrenPadding: EdgeInsets.all(responsive.getSpacing(16)),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Product: ${furniture['furnitureName'] ?? 'Unnamed Product'}',
              style: TextStyle(
                fontSize: responsive.getFontSize(16),
                fontWeight: FontWeight.bold,
                color: Colors.blue[700],
              ),
            ),
            SizedBox(height: responsive.getSpacing(8)),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.green[100],
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Total: ₹${furniture['furnitureTotal'] ?? 0}',
                style: TextStyle(
                  fontSize: responsive.getFontSize(14),
                  fontWeight: FontWeight.bold,
                  color: Colors.green[700],
                ),
              ),
            ),
          ],
        ),
        children: [
          _buildCoreMaterialsTable(responsive, furniture['coreMaterials'] as List<dynamic>? ?? [], furniture['coreMaterialsTotal']),
          SizedBox(height: responsive.getSpacing(12)),
          _buildFittingsTable(responsive, furniture['fittingsAndAccessories'] as List<dynamic>? ?? [], furniture['fittingsAndAccessoriesTotal']),
          SizedBox(height: responsive.getSpacing(12)),
          _buildGluesTable(responsive, furniture['glues'] as List<dynamic>? ?? [], furniture['gluesTotal']),
          SizedBox(height: responsive.getSpacing(12)),
          _buildNonBrandedTable(responsive, furniture['nonBrandMaterials'] as List<dynamic>? ?? [], furniture['nonBrandMaterialsTotal']),
        ],
      ),
    );
  }
  
  Widget _buildCoreMaterialsTable(ResponsiveHelper responsive, List<dynamic> items, num total) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Core Materials (Total: ₹$total)', style: TextStyle(fontWeight: FontWeight.bold)),
        SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: const [
              DataColumn(label: Text('IMAGE')),
              DataColumn(label: Text('ITEM NAME')),
              DataColumn(label: Text('PLYWOOD QTY')),
              DataColumn(label: Text('PLYWOOD THK')),
              DataColumn(label: Text('LAMINATE QTY')),
              DataColumn(label: Text('LAMINATE THK')),
              DataColumn(label: Text('NO. OF CARPENTERS / DAY')),
              DataColumn(label: Text('NO. OF DAYS')),
              DataColumn(label: Text('TOTAL')),
              DataColumn(label: Text('ACTIONS')),
            ],
            rows: items.map((item) => DataRow(
              cells: [
                DataCell(Text(item['imageUrl'] ?? '-')),
                DataCell(Text(item['itemName'] ?? '')),
                DataCell(Text(item['plywoodNos']?['quantity']?.toString() ?? '0')),
                DataCell(Text(item['plywoodNos']?['thickness']?.toString() ?? '0')),
                DataCell(Text(item['laminateNos']?['quantity']?.toString() ?? '0')),
                DataCell(Text(item['laminateNos']?['thickness']?.toString() ?? '0')),
                DataCell(Text(item['carpenters']?.toString() ?? '0')),
                DataCell(Text(item['days']?.toString() ?? '0')),
                DataCell(Text('₹${item['rowTotal']}')),
                DataCell(Text('-')),
              ],
            )).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildFittingsTable(ResponsiveHelper responsive, List<dynamic> items, num total) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Fittings & Accessories (Total: ₹$total)', style: TextStyle(fontWeight: FontWeight.bold)),
        SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: const [
              DataColumn(label: Text('ITEM NAME')),
              DataColumn(label: Text('DESCRIPTION')),
              DataColumn(label: Text('QUANTITY')),
              DataColumn(label: Text('COST')),
              DataColumn(label: Text('TOTAL')),
              DataColumn(label: Text('ACTIONS')),
            ],
            rows: items.map((item) => DataRow(
              cells: [
                DataCell(Text(item['itemName'] ?? '')),
                DataCell(Text(item['description'] ?? '-')),
                DataCell(Text(item['quantity']?.toString() ?? '0')),
                DataCell(Text(item['cost']?.toString() ?? '0')),
                DataCell(Text('₹${item['rowTotal']}')),
                DataCell(Text('-')),
              ],
            )).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildGluesTable(ResponsiveHelper responsive, List<dynamic> items, num total) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Glues (Total: ₹$total)', style: TextStyle(fontWeight: FontWeight.bold)),
        SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: const [
              DataColumn(label: Text('ITEM NAME')),
              DataColumn(label: Text('DESCRIPTION')),
              DataColumn(label: Text('QUANTITY')),
              DataColumn(label: Text('COST')),
              DataColumn(label: Text('TOTAL')),
              DataColumn(label: Text('ACTIONS')),
            ],
            rows: items.map((item) => DataRow(
              cells: [
                DataCell(Text(item['itemName'] ?? '')),
                DataCell(Text(item['description'] ?? '-')),
                DataCell(Text(item['quantity']?.toString() ?? '0')),
                DataCell(Text(item['cost']?.toString() ?? '0')),
                DataCell(Text('₹${item['rowTotal']}')),
                DataCell(Text('-')),
              ],
            )).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildNonBrandedTable(ResponsiveHelper responsive, List<dynamic> items, num total) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Non-Branded Materials (Total: ₹$total)', style: TextStyle(fontWeight: FontWeight.bold)),
        SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: const [
              DataColumn(label: Text('ITEM NAME')),
              DataColumn(label: Text('DESCRIPTION')),
              DataColumn(label: Text('QUANTITY')),
              DataColumn(label: Text('COST')),
              DataColumn(label: Text('TOTAL')),
              DataColumn(label: Text('ACTIONS')),
            ],
            rows: items.map((item) => DataRow(
              cells: [
                DataCell(Text(item['itemName'] ?? '')),
                DataCell(Text(item['description'] ?? '-')),
                DataCell(Text(item['quantity']?.toString() ?? '0')),
                DataCell(Text(item['cost']?.toString() ?? '0')),
                DataCell(Text('₹${item['rowTotal']}')),
                DataCell(Text('-')),
              ],
            )).toList(),
          ),
        ),
      ],
    );
  }
}
