import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/services/quote/quote_variant_apis.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:url_launcher/url_launcher.dart';

class QuoteVariantDetailsPage extends StatefulWidget {
  final String organizationId;
  final String quoteId;

  const QuoteVariantDetailsPage({
    Key? key,
    required this.organizationId,
    required this.quoteId,
  }) : super(key: key);

  @override
  _QuoteVariantDetailsPageState createState() => _QuoteVariantDetailsPageState();
}

class _QuoteVariantDetailsPageState extends State<QuoteVariantDetailsPage> {
  bool _isLoading = true;
  Map<String, dynamic>? _quoteDetails;
  Map<String, dynamic>? _calculatedQuote;

  List<Map<String, dynamic>> _allPlywoods = [];
  List<Map<String, dynamic>> _allLaminates = [];
  List<String> _plywoodBrands = [];
  List<String> _laminateBrands = [];
  double _singleLabourCost = 0.0;

  @override
  void initState() {
    super.initState();
    _fetchInitialData();
  }

  Future<void> _fetchInitialData() async {
    setState(() => _isLoading = true);
    try {
      final results = await Future.wait([
        QuoteVariantApi.getSingleQuote(widget.organizationId, widget.quoteId),
        QuoteVariantApi.getMaterialItems(widget.organizationId, 'Plywood'),
        QuoteVariantApi.getMaterialItems(widget.organizationId, 'Laminate'),
        QuoteVariantApi.getSingleLabourSalary(widget.organizationId),
      ]);

      final quoteResponse = results[0];
      final plywoodResponse = results[1];
      final laminateResponse = results[2];
      final labourResponse = results[3];

      if (quoteResponse['ok'] == true &&
          plywoodResponse['ok'] == true &&
          laminateResponse['ok'] == true &&
          labourResponse['ok'] == true) {
        final allPlywoods = List<Map<String, dynamic>>.from(plywoodResponse['data']);
        final allLaminates = List<Map<String, dynamic>>.from(laminateResponse['data']);
        final quoteData = quoteResponse['data'] as Map<String, dynamic>;

        // Initialize selected brands for each furniture item
        final List<dynamic> furnitures = quoteData['furnitures'] ?? [];
        final defaultPlywoodBrand = allPlywoods.isNotEmpty ? (allPlywoods.first['data']?['Brand'] as String?) : null;
        final defaultLaminateBrand = allLaminates.isNotEmpty ? (allLaminates.first['data']?['Brand'] as String?) : null;

        for (var furniture in furnitures) {
          furniture['selectedPlywoodBrand'] = defaultPlywoodBrand;
          furniture['selectedLaminateBrand'] = defaultLaminateBrand;
          
          // Use first item's values as common values
          final coreMaterials = furniture['coreMaterials'] as List<dynamic>? ?? [];
          if (coreMaterials.isNotEmpty) {
            final firstItem = coreMaterials.first;
            furniture['commonCarpenters'] = (firstItem['carpenters'] ?? 2).toDouble();
            furniture['commonDays'] = (firstItem['days'] ?? 3).toDouble();
            furniture['commonProfitLabour'] = (firstItem['profitOnLabour'] ?? 30).toDouble();
          } else {
            furniture['commonCarpenters'] = 2.0;
            furniture['commonDays'] = 3.0;
            furniture['commonProfitLabour'] = 30.0;
          }
        }

        setState(() {
          _quoteDetails = quoteData;
          _calculatedQuote = Map.from(_quoteDetails!);
          _allPlywoods = allPlywoods;
          _allLaminates = allLaminates;
          _plywoodBrands = allPlywoods.map((e) => e['data']?['Brand'] as String).where((b) => b != null).toSet().toList();
          _laminateBrands = allLaminates.map((e) => e['data']?['Brand'] as String).where((b) => b != null).toSet().toList();
          _singleLabourCost = (labourResponse['data'] as num).toDouble();
        });

        _recalculateQuote();
      } else {
        ToastHelper.showError("Failed to load initial data");
      }
    } catch (e) {
      ToastHelper.showError(e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _recalculateQuote() {
    if (_calculatedQuote == null) return;
    setState(() {
      final furnitures = _calculatedQuote!['furnitures'] as List<dynamic>;
      for (var furniture in furnitures) {
        _calculateAllRowTotals(furniture);
        furniture['furnitureTotal'] = _calculateFurnitureTotal(furniture);
      }
      _calculatedQuote!['grandTotal'] = _calculateTotalCost(furnitures);
    });
  }
  
  void _calculateAllRowTotals(Map<String, dynamic> furniture) {
    final coreMaterials = furniture['coreMaterials'] as List<dynamic>? ?? [];
    final commonCarpenters = (furniture['commonCarpenters'] ?? 0).toDouble();
    final commonDays = (furniture['commonDays'] ?? 0).toDouble();
    final commonProfitLabour = (furniture['commonProfitLabour'] ?? 0).toDouble();
    
    // Calculate total labour cost for this furniture
    double totalLabourCost = _singleLabourCost * commonCarpenters * commonDays;
    double totalLabourWithProfit = totalLabourCost * (1 + commonProfitLabour / 100);
    double labourPerItem = coreMaterials.isNotEmpty ? totalLabourWithProfit / coreMaterials.length : 0.0;
    
    // Core Materials
    for (var item in coreMaterials) {
        double plywoodCost = 0.0;
        final plywoodNos = item['plywoodNos'];
        if (plywoodNos != null) {
            final thickness = (plywoodNos['thickness'] ?? 0).toDouble();
            final quantity = (plywoodNos['quantity'] ?? 0).toDouble();
            final sqftPerUnit = 32.0; // 32 sqft per unit as per example
            final rate = _getPlywoodRate(furniture['selectedPlywoodBrand'], thickness);
            plywoodCost = quantity * sqftPerUnit * rate;
            }

        double laminateCost = 0.0;
        final laminateNos = item['laminateNos'];
        if (laminateNos != null) {
            final thickness = (laminateNos['thickness'] ?? 0).toDouble();
            final quantity = (laminateNos['quantity'] ?? 0).toDouble();
            final sqftPerUnit = 32.0; // 32 sqft per unit as per example
            final rate = _getLaminateRate(furniture['selectedLaminateBrand'], thickness);
            laminateCost = quantity * sqftPerUnit * rate;
            }

        final profitOnMaterial = (item['profitOnMaterial'] ?? 0).toDouble();
        double materialCost = plywoodCost + laminateCost;
        double materialWithProfit = materialCost * (1 + profitOnMaterial / 100);
        
        item['rowTotal'] = materialWithProfit + labourPerItem;
        }

    // Other Materials (Fittings, Glues, Non-Branded)
    for (var materials in [furniture['fittingsAndAccessories'], furniture['glues'], furniture['nonBrandMaterials']]) {
        if (materials != null) {
            for (var item in materials) {
                final cost = (item['cost'] ?? 0).toDouble();
                final quantity = (item['quantity'] ?? 0).toDouble();
                final profitOnMaterial = (item['profitOnMaterial'] ?? 0).toDouble();

                double baseCost = cost * quantity;
                double profit = baseCost * (profitOnMaterial / 100);
                item['rowTotal'] = baseCost + profit;
                }
        }
    }
  }
  
  double _calculateTotalCost(List<dynamic> furnitures) {
    double total = 0.0;
    for (var furniture in furnitures) {
      for (var materials in [
        furniture['coreMaterials'],
        furniture['fittingsAndAccessories'],
        furniture['glues'],
        furniture['nonBrandMaterials']
      ]) {
        if (materials != null) {
          for (var item in materials) {
            total += (item['rowTotal'] ?? 0).toDouble();
          }
        }
      }
    }
    return total;
  }

  double _calculateFurnitureTotal(Map<String, dynamic> furniture) {
    double furnitureTotal = 0.0;
    for (var materials in [
        furniture['coreMaterials'],
        furniture['fittingsAndAccessories'],
        furniture['glues'],
        furniture['nonBrandMaterials']
    ]) {
        if (materials != null) {
            for (var item in materials) {
                furnitureTotal += (item['rowTotal'] ?? 0).toDouble();
            }
        }
    }
    return furnitureTotal;
  }
  
  double _getPlywoodRate(String? brand, double thickness) {
    if (brand == null) {
      return 0.0;
    }
    final plywood = _allPlywoods.firstWhere(
      (p) {
        final pBrand = p['data']?['Brand'];
        final pThickness = (p['data']?['thickness (mm)'] ?? 0).toDouble();
        return pBrand == brand && pThickness == thickness;
      },
      orElse: () => <String, dynamic>{},
    );
    final rate = (plywood['data']?['Rs'] ?? 0).toDouble();
    return rate;
  }
  
  double _getLaminateRate(String? brand, double thickness) {
    if (brand == null) {
      return 0.0;
    }
    final laminate = _allLaminates.firstWhere(
      (l) {
        final lBrand = l['data']?['Brand'];
        final lThickness = (l['data']?['thickness'] ?? 0).toDouble();
        return lBrand == brand && lThickness == thickness;
      },
      orElse: () => <String, dynamic>{},
    );
    final rate = (laminate['data']?['Rs'] ?? 0).toDouble();
    return rate;
  }

  Future<void> _generatePdf() async {
    if (_calculatedQuote == null) return;
    try {
      final response = await QuoteVariantApi.generatePdf(widget.quoteId, {
        'brandName': 'Default Brand',
        'organizationId': widget.organizationId,
        'projectId': _calculatedQuote!['projectId']['_id'],
        'furnitures': _calculatedQuote!['furnitures'],
        'grandTotal': _calculatedQuote!['grandTotal'],
        'notes': _calculatedQuote!['notes'],
      });
      if (response['ok'] == true) {
        final url = response['data']['url'];
        if (await canLaunchUrl(Uri.parse(url))) {
          await launchUrl(Uri.parse(url));
        } else {
          ToastHelper.showError('Could not open PDF');
        }
      } else {
        ToastHelper.showError(response['message'] ?? 'Failed to generate PDF');
      }
    } catch (e) {
      ToastHelper.showError(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(_calculatedQuote?['projectId']?['projectName'] ?? 'Quote Details'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ElevatedButton(onPressed: _generatePdf, child: Text("Generate Quote for Client")),
          )
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _calculatedQuote == null
                ? const Center(child: Text('Could not load quote details.'))
                : SingleChildScrollView(
                    padding: EdgeInsets.all(responsive.getSpacing(16)),
                    child: _buildQuoteDetails(responsive, _calculatedQuote!),
                  ),
      ),
    );
  }

  Widget _buildQuoteDetails(ResponsiveHelper responsive, Map<String, dynamic> quote) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSummaryCards(responsive, quote),
        SizedBox(height: responsive.getSpacing(24)),
        ..._buildFurnituresSection(responsive, quote['furnitures'] ?? []),
      ],
    );
  }

  Widget _buildSummaryCards(ResponsiveHelper responsive, Map<String, dynamic> quote) {
    final grandTotal = (quote['grandTotal'] ?? 0).toDouble();
    final rawCost = _calculateRawCost(quote['furnitures'] ?? []);
    final profitAmount = grandTotal - rawCost;
    final profitPercent = rawCost > 0 ? (profitAmount / rawCost) * 100 : 0;

    return Wrap(
      spacing: responsive.getSpacing(12),
      runSpacing: responsive.getSpacing(12),
      children: [
        _buildSummaryCard(responsive, 'Project Cost (without profit)', rawCost, Colors.blue),
        _buildSummaryCard(responsive, 'Client Quote Amount (with profit)', grandTotal, Colors.green),
        _buildSummaryCard(responsive, 'Profit Amount', profitAmount, Colors.purple, subtext: '${profitPercent.toStringAsFixed(2)}%'),
        _buildSummaryCard(responsive, 'Single Labour Cost', _singleLabourCost, Colors.orange),
      ],
    );
  }

  double _calculateRawCost(List<dynamic> furnitures) {
    double total = 0.0;
    for (var furniture in furnitures) {
      final coreMaterials = furniture['coreMaterials'] as List<dynamic>? ?? [];
      final carpenters = (furniture['commonCarpenters'] ?? 0).toDouble();
      final days = (furniture['commonDays'] ?? 0).toDouble();
      
      // Calculate total labour cost for this furniture (without profit)
      double totalLabourCost = _singleLabourCost * carpenters * days;
      
      for (var item in coreMaterials) {
        // Calculate raw material cost without profit
        double plywoodCost = 0.0;
        final plywoodNos = item['plywoodNos'];
        if (plywoodNos != null) {
          final thickness = (plywoodNos['thickness'] ?? 0).toDouble();
          final quantity = (plywoodNos['quantity'] ?? 0).toDouble();
          final sqftPerUnit = 32.0;
          final rate = _getPlywoodRate(furniture['selectedPlywoodBrand'], thickness);
          plywoodCost = quantity * sqftPerUnit * rate;
        }
        
        double laminateCost = 0.0;
        final laminateNos = item['laminateNos'];
        if (laminateNos != null) {
          final thickness = (laminateNos['thickness'] ?? 0).toDouble();
          final quantity = (laminateNos['quantity'] ?? 0).toDouble();
          final sqftPerUnit = 32.0;
          final rate = _getLaminateRate(furniture['selectedLaminateBrand'], thickness);
          laminateCost = quantity * sqftPerUnit * rate;
        }
        
        total += plywoodCost + laminateCost;
      }
      
      // Add total labour cost once per furniture
      total += totalLabourCost;
      
      // Add other materials raw cost
      for (var materials in [furniture['fittingsAndAccessories'], furniture['glues'], furniture['nonBrandMaterials']]) {
        if (materials != null) {
          for (var item in materials) {
            final cost = (item['cost'] ?? 0).toDouble();
            final quantity = (item['quantity'] ?? 0).toDouble();
            total += cost * quantity;
          }
        }
      }
    }
    return total;
  }

  Widget _buildSummaryCard(ResponsiveHelper responsive, String title, num value, Color color, {String? subtext}) {
    return Container(
      padding: EdgeInsets.all(responsive.getSpacing(12)),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.1), color.withOpacity(0.05)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border(left: BorderSide(color: color, width: 4)),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.2),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontSize: responsive.getFontSize(12), color: color.withOpacity(0.8), fontWeight: FontWeight.w600)),
          SizedBox(height: responsive.getSpacing(4)),
          Text(NumberFormat.currency(symbol: '₹').format(value), style: TextStyle(fontSize: responsive.getFontSize(14), fontWeight: FontWeight.bold, color: color)),
          if (subtext != null) ...[
            SizedBox(height: responsive.getSpacing(4)),
            Text(subtext, style: TextStyle(fontSize: responsive.getFontSize(11), color: Colors.black54)),
          ]
        ],
      ),
    );
  }

  List<Widget> _buildFurnituresSection(ResponsiveHelper responsive, List<dynamic> furnitures) {
    return furnitures.map((furniture) => _buildFurnitureCard(responsive, furniture)).toList();
  }

  Widget _buildFurnitureCard(ResponsiveHelper responsive, Map<String, dynamic> furniture) {
    final furnitureName = furniture['furnitureName'] ?? 'N/A';
    final furnitureTotal = furniture['furnitureTotal'] ?? 0;
    final rawCost = _calculateFurnitureRawCost(furniture);

    final selectedPlywoodBrand = furniture['selectedPlywoodBrand'];
    final selectedLaminateBrand = furniture['selectedLaminateBrand'];

    return Card(
      margin: EdgeInsets.only(bottom: responsive.getSpacing(16)),
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      shadowColor: Colors.blue.withOpacity(0.3),
      child: ExpansionTile(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(child: Text(furnitureName, style: TextStyle(fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis)),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('Product Total: ${NumberFormat.currency(symbol: '₹').format(furnitureTotal)}', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                Text('Raw Cost (no profit): ${NumberFormat.currency(symbol: '₹').format(rawCost)}', style: TextStyle(fontSize: responsive.getFontSize(8), color: Colors.black)),
              ],
            )
          ],
        ),
        children: [
          Padding(
            padding: EdgeInsets.all(responsive.getSpacing(16)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _buildBrandDropdown(
                        'Select Plywood Brand',
                        selectedPlywoodBrand,
                        _plywoodBrands,
                        (val) {
                          setState(() => furniture['selectedPlywoodBrand'] = val);
                          _recalculateQuote();
                        },
                      ),
                    ),
                    SizedBox(width: responsive.getSpacing(16)),
                    Expanded(
                      child: _buildBrandDropdown(
                        'Select Laminate Brand',
                        selectedLaminateBrand,
                        _laminateBrands,
                        (val) {
                          setState(() => furniture['selectedLaminateBrand'] = val);
                          _recalculateQuote();
                        },
                      ),
                    ),
                  ],
                ),
                SizedBox(height: responsive.getSpacing(16)),
                if (selectedPlywoodBrand != null)
                  _buildRatesTable('Available Thickness & Rates for $selectedPlywoodBrand', selectedPlywoodBrand, _allPlywoods, isPlywood: true),
                SizedBox(height: responsive.getSpacing(16)),
                if (selectedLaminateBrand != null)
                  _buildRatesTable('Laminate Rates for $selectedLaminateBrand', selectedLaminateBrand, _allLaminates, isPlywood: false),
                SizedBox(height: responsive.getSpacing(16)),
                _buildCommonFields(responsive, furniture),
                SizedBox(height: responsive.getSpacing(16)),
                _buildMaterialTable(responsive, 'Core Materials', furniture['coreMaterials'] ?? [], furniture),
                SizedBox(height: responsive.getSpacing(16)),
                _buildMaterialTable(responsive, 'Fittings & Accessories', furniture['fittingsAndAccessories'] ?? [], furniture),
                SizedBox(height: responsive.getSpacing(16)),
                _buildMaterialTable(responsive, 'Glues', furniture['glues'] ?? [], furniture),
                SizedBox(height: responsive.getSpacing(16)),
                _buildMaterialTable(responsive, 'Non-Branded Materials', furniture['nonBrandMaterials'] ?? [], furniture),
              ],
            ),
          )
        ],
      ),
    );
  }

  double _calculateFurnitureRawCost(Map<String, dynamic> furniture) {
    double total = 0.0;
    final coreMaterials = furniture['coreMaterials'] as List<dynamic>? ?? [];
    final commonCarpenters = (furniture['commonCarpenters'] ?? 0).toDouble();
    final commonDays = (furniture['commonDays'] ?? 0).toDouble();
    
    // Calculate total labour cost for this furniture (without profit)
    double totalLabourCost = _singleLabourCost * commonCarpenters * commonDays;
    
    for (var item in coreMaterials) {
      double plywoodCost = 0.0;
      final plywoodNos = item['plywoodNos'];
      if (plywoodNos != null) {
        final thickness = (plywoodNos['thickness'] ?? 0).toDouble();
        final quantity = (plywoodNos['quantity'] ?? 0).toDouble();
        final sqftPerUnit = 32.0;
        final rate = _getPlywoodRate(furniture['selectedPlywoodBrand'], thickness);
        plywoodCost = quantity * sqftPerUnit * rate;
      }
      
      double laminateCost = 0.0;
      final laminateNos = item['laminateNos'];
      if (laminateNos != null) {
        final thickness = (laminateNos['thickness'] ?? 0).toDouble();
        final quantity = (laminateNos['quantity'] ?? 0).toDouble();
        final sqftPerUnit = 32.0;
        final rate = _getLaminateRate(furniture['selectedLaminateBrand'], thickness);
        laminateCost = quantity * sqftPerUnit * rate;
      }
      
      total += plywoodCost + laminateCost;
    }
    
    // Add total labour cost once per furniture
    total += totalLabourCost;
    
    for (var materials in [furniture['fittingsAndAccessories'], furniture['glues'], furniture['nonBrandMaterials']]) {
      if (materials != null) {
        for (var item in materials) {
          final cost = (item['cost'] ?? 0).toDouble();
          final quantity = (item['quantity'] ?? 0).toDouble();
          total += cost * quantity;
        }
      }
    }
    
    return total;
  }

  Widget _buildCommonFields(ResponsiveHelper responsive, Map<String, dynamic> furniture) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.orange.withOpacity(0.1), Colors.deepOrange.withOpacity(0.05)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: EdgeInsets.all(responsive.getSpacing(12)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.settings, color: Colors.orange, size: 20),
                  SizedBox(width: 8),
                  Text('Common Settings for All Items', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange.shade700)),
                ],
              ),
              SizedBox(height: responsive.getSpacing(8)),
              Row(
                children: [
                  Expanded(
                    child: _buildCommonField('Carpenters', furniture, 'commonCarpenters'),
                  ),
                  SizedBox(width: responsive.getSpacing(16)),
                  Expanded(
                    child: _buildCommonField('Days', furniture, 'commonDays'),
                  ),
                  SizedBox(width: responsive.getSpacing(16)),
                  Expanded(
                    child: _buildCommonField('Profit Labour %', furniture, 'commonProfitLabour'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCommonField(String label, Map<String, dynamic> furniture, String field) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
        SizedBox(height: 4),
        TextFormField(
          initialValue: (furniture[field] ?? 0).toString(),
          keyboardType: TextInputType.number,
          decoration: InputDecoration(border: OutlineInputBorder(), isDense: true),
          onChanged: (value) {
            furniture[field] = double.tryParse(value) ?? 0;
            _recalculateQuote();
          },
        ),
      ],
    );
  }

  Widget _buildBrandDropdown(String label, String? selected, List<String> items, ValueChanged<String?> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
        DropdownButton<String>(
          isExpanded: true,
          value: selected,
          items: items.map((e) => DropdownMenuItem(value: e, child: Text(e, overflow: TextOverflow.ellipsis))).toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }
  
  Widget _buildRatesTable(String title, String brand, List<Map<String, dynamic>> allMaterials, {required bool isPlywood}) {
    final brandMaterials = allMaterials.where((m) => m['data']?['Brand'] == brand).toList();
    if (brandMaterials.isEmpty) return SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
        SizedBox(height: 8),
        DataTable(
          columns: [
            DataColumn(label: Text(isPlywood ? 'THICKNESS (mm)' : 'THICKNESS')),
            DataColumn(label: Text('RATE (₹/SQFT)')),
          ],
          rows: brandMaterials.map((material) {
            final data = material['data'];
            final thickness = isPlywood ? data['thickness (mm)'] : data['thickness'];
            return DataRow(
              cells: [
                DataCell(Text(thickness?.toString() ?? 'N/A')),
                DataCell(Text(NumberFormat.currency(symbol: '₹').format(data['Rs'] ?? 0))),
              ]
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildMaterialTable(ResponsiveHelper responsive, String title, List<dynamic> materials, Map<String, dynamic> furniture) {
    if (materials.isEmpty) return SizedBox.shrink();

    List<DataColumn> columns;
    if (title == 'Core Materials') {
      columns = const [
        DataColumn(label: Text('Image')),
        DataColumn(label: Text('Item Name')),
        DataColumn(label: Text('Plywood Qty')),
        DataColumn(label: Text('Plywood Thk')),
        DataColumn(label: Text('Laminate Qty')),
        DataColumn(label: Text('Laminate Thk')),
        DataColumn(label: Text('Carpenters\n(Common)')),
        DataColumn(label: Text('Days\n(Common)')),
        DataColumn(label: Text('Profit Material %')),
        DataColumn(label: Text('Profit Labour %')),
        DataColumn(label: Text('Total')),
      ];
    } else {
      columns = const [
        DataColumn(label: Text('Item Name')),
        DataColumn(label: Text('Description')),
        DataColumn(label: Text('Qty')),
        DataColumn(label: Text('Cost')),
        DataColumn(label: Text('Profit Material %')),
        DataColumn(label: Text('Total')),
      ];
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$title (Total: ${NumberFormat.currency(symbol: '₹').format(materials.fold<double>(0.0, (sum, item) => sum + ((item['rowTotal'] ?? 0).toDouble())))})', style: TextStyle(fontWeight: FontWeight.bold)),
        SizedBox(height: responsive.getSpacing(8)),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: columns,
            rows: materials.map((item) {
              Widget imageWidget = SizedBox(width: 40, height: 40);
              if (item['imageUrl'] != null) {
                final imageUrl = item['imageUrl'] as String;
                if (imageUrl.startsWith('http')) {
                  imageWidget = Image.network(imageUrl, width: 40, height: 40, fit: BoxFit.cover, errorBuilder: (c, o, s) => Icon(Icons.error));
                } else if (imageUrl.isNotEmpty && File(imageUrl).existsSync()) {
                  imageWidget = Image.file(File(imageUrl), width: 40, height: 40, fit: BoxFit.cover, errorBuilder: (c, o, s) => Icon(Icons.error));
                }
              }

              if (title == 'Core Materials') {
                return DataRow(cells: [
                  DataCell(imageWidget),
                  DataCell(Text(item['itemName'] ?? '')),
                  DataCell(Text(item['plywoodNos']?['quantity']?.toString() ?? '')),
                  DataCell(Text(item['plywoodNos']?['thickness']?.toString() ?? '')),
                  DataCell(Text(item['laminateNos']?['quantity']?.toString() ?? '')),
                  DataCell(Text(item['laminateNos']?['thickness']?.toString() ?? '')),
                  DataCell(Text('${furniture['commonCarpenters'] ?? 0}')),
                  DataCell(Text('${furniture['commonDays'] ?? 0}')),
                  DataCell(_buildEditableField(item, 'profitOnMaterial')),
                  DataCell(Text('-')),
                  DataCell(Text(NumberFormat.currency(symbol: '₹').format(item['rowTotal'] ?? 0))),
                ]);
              } else {
                return DataRow(cells: [
                  DataCell(Text(item['itemName'] ?? '')),
                  DataCell(Text(item['description'] ?? '')),
                  DataCell(Text(item['quantity']?.toString() ?? '')),
                  DataCell(Text(NumberFormat.currency(symbol: '₹').format(item['cost'] ?? 0))),
                  DataCell(_buildEditableField(item, 'profitOnMaterial')),
                  DataCell(Text(NumberFormat.currency(symbol: '₹').format(item['rowTotal'] ?? 0))),
                ]);
              }
            }).toList(),
          ),
        )
      ],
    );
  }
  
  Widget _buildEditableField(Map<String, dynamic> item, String field) {
    return SizedBox(
      width: 60,
      child: TextFormField(
        initialValue: (item[field] ?? 0).toString(),
        keyboardType: TextInputType.number,
        decoration: InputDecoration(border: OutlineInputBorder(), isDense: true),
        onChanged: (value) {
          item[field] = double.tryParse(value) ?? 0;
          _recalculateQuote();
        },
      ),
    );
  }
}