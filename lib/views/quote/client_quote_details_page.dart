import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/services/quote/client_quote_apis.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';

class ClientQuoteDetailsPage extends StatefulWidget {
  final String organizationId;
  final String quoteId;

  const ClientQuoteDetailsPage({
    Key? key,
    required this.organizationId,
    required this.quoteId,
  }) : super(key: key);

  @override
  _ClientQuoteDetailsPageState createState() => _ClientQuoteDetailsPageState();
}

class _ClientQuoteDetailsPageState extends State<ClientQuoteDetailsPage> {
  bool _isLoading = true;
  bool _isProcessing = false;
  Map<String, dynamic>? _quote;
  String _selectedTemplate = 'type 1';
  bool _showStats = true;

  @override
  void initState() {
    super.initState();
    _fetchQuoteDetails();
  }

  Future<void> _fetchQuoteDetails() async {
    setState(() => _isLoading = true);
    try {
      final response = await ClientQuoteApis.getSingleClientQuote(widget.organizationId, widget.quoteId);
      if (response['ok'] == true) {
        setState(() {
          _quote = response['data'];
        });
      } else {
        ToastHelper.showError(response['message'] ?? 'Failed to load quote details');
      }
    } catch (e) {
      ToastHelper.showError('Error loading quote details: ${e.toString()}');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _selectQuote() async {
    final confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm'),
        content: const Text('Are you sure want to send this quotation to payment?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('OK')),
        ],
      ),
    );

    if (confirm == true) {
      setState(() => _isProcessing = true);
      try {
        final response = await ClientQuoteApis.storeToPaymentStage(widget.organizationId, widget.quoteId);
        if (response['ok'] == true) {
          ToastHelper.showSuccess(response['message'] ?? 'Quote sent to payment stage');
        } else {
          ToastHelper.showError(response['message'] ?? 'Failed to send quote');
        }
      } finally {
        setState(() => _isProcessing = false);
      }
    }
  }

  Widget _buildControls(ResponsiveHelper responsive) {
    return Container(
      padding: EdgeInsets.all(responsive.getSpacing(16)),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
      ),
      child: Row(
        children: [
          ElevatedButton(
            onPressed: _isProcessing ? null : _selectQuote,
            child: _isProcessing 
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Select Quote'),
          ),
          SizedBox(width: responsive.getSpacing(16)),
          const Text('Show Stats'),
          Switch(
            value: _showStats,
            onChanged: (value) => setState(() => _showStats = value),
          ),
          SizedBox(width: responsive.getSpacing(16)),
          DropdownButton<String>(
            value: _selectedTemplate,
            items: ['type 1', 'type 2', 'type 3'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
            onChanged: (value) {
              if (value != null) setState(() => _selectedTemplate = value);
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_quote?['projectId']?['projectName'] ?? 'Quote Details'),
            if (_quote != null)
              Text('₹${(_quote!['grandTotal'] ?? 0.0).toStringAsFixed(2)}',
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
      body: Stack(
        children: [
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _quote == null
                  ? const Center(child: Text('No quote details available.'))
                  : Column(
                      children: [
                        if (_quote != null) _buildControls(responsive),
                        Expanded(child: _buildTemplate(responsive)),
                      ],
                    ),
          if (_isProcessing)
            Container(
              color: Colors.black26,
              child: const Center(
                child: Card(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text('Processing...'),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTemplate(ResponsiveHelper responsive) {
    Widget content;
    switch (_selectedTemplate) {
      case 'type 2':
        content = _buildTemplate2(responsive);
        break;
      case 'type 3':
        content = _buildTemplate3(responsive);
        break;
      default:
        content = _buildTemplate1(responsive);
    }

    return SingleChildScrollView(
      padding: EdgeInsets.all(responsive.getSpacing(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _showStats
              ? content
              : ImageFiltered(
                  imageFilter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                  child: content,
                ),
          SizedBox(height: responsive.getSpacing(20)),
          Container(
            padding: EdgeInsets.all(responsive.getSpacing(12)),
            decoration: BoxDecoration(
              color: Colors.green.shade100,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'Total Estimate: ${NumberFormat.currency(symbol: '₹').format((_quote!['grandTotal'] ?? 0.0).toDouble())}',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: responsive.getFontSize(16)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTemplate1(ResponsiveHelper responsive) {
    final furnitures = _quote!['furnitures'] as List<dynamic>? ?? [];
    return Column(
      children: furnitures.map((furniture) => _buildFurnitureCardTemplate1(responsive, furniture)).toList(),
    );
  }

  Widget _buildFurnitureCardTemplate1(ResponsiveHelper responsive, Map<String, dynamic> furniture) {
    return Card(
      margin: EdgeInsets.only(bottom: responsive.getSpacing(16)),
      elevation: 4,
      child: Padding(
        padding: EdgeInsets.all(responsive.getSpacing(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Product 1: ${furniture['furnitureName'] ?? 'N/A'}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: responsive.getFontSize(16))),
                Text('Product Total: ${NumberFormat.currency(symbol: '₹').format((furniture['furnitureTotal'] ?? 0.0).toDouble())}', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
              ],
            ),
            SizedBox(height: responsive.getSpacing(16)),
            _buildMaterialTable(responsive, 'Core Materials', furniture['coreMaterials'] ?? [], furniture, true),
            SizedBox(height: responsive.getSpacing(16)),
            _buildMaterialTable(responsive, 'Fittings & Accessories', furniture['fittingsAndAccessories'] ?? [], furniture, false),
            SizedBox(height: responsive.getSpacing(16)),
            _buildMaterialTable(responsive, 'Glues', furniture['glues'] ?? [], furniture, false),
            SizedBox(height: responsive.getSpacing(16)),
            _buildMaterialTable(responsive, 'Non-Branded Materials', furniture['nonBrandMaterials'] ?? [], furniture, false),
          ],
        ),
      ),
    );
  }

  Widget _buildMaterialTable(ResponsiveHelper responsive, String title, List<dynamic> materials, Map<String, dynamic> furniture, bool isCore) {
    if (materials.isEmpty) return SizedBox.shrink();

    double total = 0.0;
    for (var item in materials) {
      total += (item['rowTotal'] ?? 0.0).toDouble();
    }

    List<DataColumn> columns;
    if (isCore) {
      columns = const [
        DataColumn(label: Text('Image')),
        DataColumn(label: Text('Item Name')),
        DataColumn(label: Text('Plywood Qty')),
        DataColumn(label: Text('Plywood Thk')),
        DataColumn(label: Text('Laminate Qty')),
        DataColumn(label: Text('Laminate Thk')),
        DataColumn(label: Text('No. of Carpenters/Day')),
        DataColumn(label: Text('No. of Days')),
        DataColumn(label: Text('Total')),
        DataColumn(label: Text('Actions')),
      ];
    } else {
      columns = const [
        DataColumn(label: Text('Item Name')),
        DataColumn(label: Text('Description')),
        DataColumn(label: Text('Quantity')),
        DataColumn(label: Text('Cost')),
        DataColumn(label: Text('Total')),
        DataColumn(label: Text('Actions')),
      ];
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$title (Total: ${NumberFormat.currency(symbol: '₹').format(total)})', style: TextStyle(fontWeight: FontWeight.bold)),
        SizedBox(height: responsive.getSpacing(8)),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: columns,
            rows: materials.map((item) {
              if (isCore) {
                return DataRow(cells: [
                  DataCell(Text(item['imageUrl'] ?? '-')),
                  DataCell(Text(item['itemName'] ?? '-')),
                  DataCell(Text(item['plywoodNos']?['quantity']?.toString() ?? '-')),
                  DataCell(Text(item['plywoodNos']?['thickness']?.toString() ?? '-')),
                  DataCell(Text(item['laminateNos']?['quantity']?.toString() ?? '-')),
                  DataCell(Text(item['laminateNos']?['thickness']?.toString() ?? '-')),
                  DataCell(Text(item['carpenters']?.toString() ?? '-')),
                  DataCell(Text(item['days']?.toString() ?? '-')),
                  DataCell(Text(NumberFormat.currency(symbol: '₹').format((item['rowTotal'] ?? 0.0).toDouble()))),
                  DataCell(Text('-')),
                ]);
              } else {
                return DataRow(cells: [
                  DataCell(Text(item['itemName'] ?? '-')),
                  DataCell(Text(item['description'] ?? '-')),
                  DataCell(Text(item['quantity']?.toString() ?? '-')),
                  DataCell(Text(NumberFormat.currency(symbol: '₹').format((item['cost'] ?? 0.0).toDouble()))),
                  DataCell(Text(NumberFormat.currency(symbol: '₹').format((item['rowTotal'] ?? 0.0).toDouble()))),
                  DataCell(Text('-')),
                ]);
              }
            }).toList(),
          ),
        )
      ],
    );
  }

  Widget _buildTemplate2(ResponsiveHelper responsive) {
    final furnitures = _quote!['furnitures'] as List<dynamic>? ?? [];
    return Column(
      children: furnitures.map((furniture) => _buildFurnitureCardTemplate2(responsive, furniture)).toList(),
    );
  }

  Widget _buildFurnitureCardTemplate2(ResponsiveHelper responsive, Map<String, dynamic> furniture) {
    return Card(
        margin: EdgeInsets.only(bottom: responsive.getSpacing(16)),
        elevation: 4,
        child: Padding(
          padding: EdgeInsets.all(responsive.getSpacing(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Product 1: ${furniture['furnitureName'] ?? 'N/A'}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: responsive.getFontSize(16))),
                  Text('Product Total: ${NumberFormat.currency(symbol: '₹').format((furniture['furnitureTotal'] ?? 0.0).toDouble())}', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                ],
              ),
              SizedBox(height: responsive.getSpacing(16)),
              _buildCoreMaterialSimpleTable(responsive, furniture['coreMaterials'] ?? []),
            ],
          ),
        ));
  }

  Widget _buildCoreMaterialSimpleTable(ResponsiveHelper responsive, List<dynamic> materials) {
    if (materials.isEmpty) return SizedBox.shrink();
    double total = 0.0;
    for (var item in materials) {
      total += (item['rowTotal'] ?? 0.0).toDouble();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Core Materials (Total: ${NumberFormat.currency(symbol: '₹').format(total)})', style: TextStyle(fontWeight: FontWeight.bold)),
        SizedBox(height: responsive.getSpacing(8)),
        DataTable(
          columns: const [
            DataColumn(label: Text('Image')),
            DataColumn(label: Text('Item Name')),
            DataColumn(label: Text('Total')),
          ],
          rows: materials
              .map((item) => DataRow(cells: [
                    DataCell(Text(item['imageUrl'] ?? '-')),
                    DataCell(Text(item['itemName'] ?? '-')),
                    DataCell(Text(NumberFormat.currency(symbol: '₹').format((item['rowTotal'] ?? 0.0).toDouble()))),
                  ]))
              .toList(),
        ),
      ],
    );
  }

  Widget _buildTemplate3(ResponsiveHelper responsive) {
    final furnitures = _quote!['furnitures'] as List<dynamic>? ?? [];
    return Column(
      children: furnitures.map((furniture) => _buildFurnitureCardTemplate3(responsive, furniture)).toList(),
    );
  }

  Widget _buildFurnitureCardTemplate3(ResponsiveHelper responsive, Map<String, dynamic> furniture) {
    final coreMaterials = furniture['coreMaterials'] ?? [];
    final fittings = furniture['fittingsAndAccessories'] ?? [];
    final glues = furniture['glues'] ?? [];
    final nonBrand = furniture['nonBrandMaterials'] ?? [];

    double coreTotal = 0.0;
    for (var item in coreMaterials) {
      coreTotal += (item['rowTotal'] ?? 0.0).toDouble();
    }
    double fittingsTotal = 0.0;
    for (var item in fittings) {
      fittingsTotal += (item['rowTotal'] ?? 0.0).toDouble();
    }
    double gluesTotal = 0.0;
    for (var item in glues) {
      gluesTotal += (item['rowTotal'] ?? 0.0).toDouble();
    }
    double nonBrandTotal = 0.0;
    for (var item in nonBrand) {
      nonBrandTotal += (item['rowTotal'] ?? 0.0).toDouble();
    }

    return Card(
        margin: EdgeInsets.only(bottom: responsive.getSpacing(16)),
        elevation: 4,
        child: Padding(
          padding: EdgeInsets.all(responsive.getSpacing(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Product 1: ${furniture['furnitureName'] ?? 'N/A'}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: responsive.getFontSize(16))),
                  Text('Product Total: ${NumberFormat.currency(symbol: '₹').format((furniture['furnitureTotal'] ?? 0.0).toDouble())}', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                ],
              ),
              SizedBox(height: responsive.getSpacing(16)),
              _buildSummaryRow(responsive, 'Core Materials', coreTotal, coreMaterials.isNotEmpty ? coreMaterials[0]['imageUrl'] : null),
              SizedBox(height: responsive.getSpacing(8)),
              _buildSummaryRow(responsive, 'Fittings & Accessories', fittingsTotal, null),
              SizedBox(height: responsive.getSpacing(8)),
              _buildSummaryRow(responsive, 'Glues', gluesTotal, null),
              SizedBox(height: responsive.getSpacing(8)),
              _buildSummaryRow(responsive, 'Non-Branded Materials', nonBrandTotal, null),
            ],
          ),
        ));
  }

  Widget _buildSummaryRow(ResponsiveHelper responsive, String title, double total, String? imageUrl) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('$title(Total: ${NumberFormat.currency(symbol: '₹').format(total)})'),
        if (imageUrl != null)
          Text(imageUrl)
        else
          const Text('-')
      ],
    );
  }
}
