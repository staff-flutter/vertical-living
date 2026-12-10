import 'dart:core';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/utils/responsive_helper.dart';

import '../../services/quote/internal_quote_apis.dart';

const allowedRoles = {'owner', 'staff', 'CTO'};

class InternalQuoteEntryPage extends StatefulWidget {
  final String userRole;
  final String organizationID;

  InternalQuoteEntryPage({
    required this.userRole,
    required this.organizationID,
  });

  @override
  State<InternalQuoteEntryPage> createState() => _InternalQuoteEntryPageState();
}

class _InternalQuoteEntryPageState extends State<InternalQuoteEntryPage> {
  String? selectedProjectId;
  String? selectedQuoteType;
  List<Map<String, dynamic>> projects = [];
  List<Map<String, dynamic>> quotes = [];
  bool _loading = true;
  bool _filterExpanded = false;
  DateTime? filterDate;
  final apiService = ApiService();

  bool get _canAccess => allowedRoles.contains(widget.userRole.toLowerCase());

  @override
  void initState() {
    super.initState();
    if (_canAccess) _fetchProjects();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Refresh data when page becomes visible
    if (_canAccess && selectedProjectId != null) {
      _fetchQuotes();
    }
  }

  Future<void> _fetchProjects() async {
    setState(() => _loading = true);
    final res = await apiService.getAllProjects(orgId: widget.organizationID);
    if (res.success && res.data != null) {
      projects = List<Map<String, dynamic>>.from(res.data!);
      if (projects.isNotEmpty) {
        // default to first project id
        selectedProjectId =
            projects.first['id']?.toString() ??
            projects.first['_id']?.toString();
      } else {
        selectedProjectId = null;
      }
    } else {
      projects = [];
      selectedProjectId = null;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(res.message)));
    }
    setState(() => _loading = false);
    if (selectedProjectId != null) _fetchQuotes();
  }

  Future<void> _fetchQuotes() async {
    if (selectedProjectId == null) return;
    setState(() => _loading = true);
    final result = await InternalQuoteAPIs.getQuotes(
      organizationId: widget.organizationID,
      projectId: selectedProjectId,
    );
    quotes = result
        .map<Map<String, dynamic>>((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    setState(() => _loading = false);
  }

  Future<void> _deleteQuote(String id) async {
    final ok = await InternalQuoteAPIs.deleteQuote(id);
    if (ok) {
      await _fetchQuotes();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Quote deleted successfully')),
      );
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Failed to delete quote')));
    }
  }

  Future<void> _startCreateProduct(BuildContext context) async {
    if (projects.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("No projects loaded")));
      return;
    }

    final res = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (ctx) => ProductNameAndProjectDialog(projects: projects),
    );

    if (res == null) return;

    final productName = (res['productName'] as String?)?.trim() ?? '';
    final projectIdFromDialog = res['projectId']?.toString();

    if (productName.isEmpty || projectIdFromDialog == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please enter product name and select project"),
        ),
      );
      return;
    }

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductEntryFormPage(
          organizationId: widget.organizationID,
          projectId: projectIdFromDialog,
          mode: ProductPageMode.create,
          quoteData: null,
          onSaveOrUpdate: (bool success) async {
            if (success) await _fetchQuotes();
          },
          productName: productName,
        ),
      ),
    );

    // Force refresh quotes when returning from create page
    if (result == true) {
      await _fetchQuotes();
    }
  }

  Future<void> _startEditProduct(Map quote) async {
    final fixedQuote = Map<String, dynamic>.from(quote);
    // Handle both string and object project IDs
    String projectId;
    if (fixedQuote['projectId'] is Map) {
      projectId =
          fixedQuote['projectId']['_id']?.toString() ?? selectedProjectId!;
    } else {
      projectId = fixedQuote['projectId']?.toString() ?? selectedProjectId!;
    }

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductEntryFormPage(
          organizationId: widget.organizationID,
          projectId: projectId,
          mode: ProductPageMode.edit,
          quoteData: fixedQuote,
          onSaveOrUpdate: (bool success) async {
            if (success) await _fetchQuotes();
          },
          productName:
              fixedQuote['productName'] ??
              (fixedQuote['furnitures']?[0]['furnitureName'] ?? ''),
        ),
      ),
    );

    // Force refresh quotes when returning from edit page
    if (result == true) {
      await _fetchQuotes();
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    if (!_canAccess) {
      return SafeArea(
        child: Scaffold(
          appBar: AppBar(
            elevation: 0,
            backgroundColor: Colors.white,
            title: Text(
              'Internal Quote Entry',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: responsive.getFontSize(18),
              ),
            ),
          ),
          body: Center(
            child: Padding(
              padding: EdgeInsets.all(responsive.getSpacing(16)),
              child: Text(
                "Access denied.\nOnly Owner, Staff, or CTO can view this page.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: responsive.getFontSize(18),
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.white,
          title: Row(
            children: [
              Icon(
                Icons.description,
                color: const Color(0xFF2563EB),
                size: responsive.getIconSize(24),
              ),
              SizedBox(width: responsive.getSpacing(8)),
              Expanded(
                child: Text(
                  'Internal Quote Entry',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: responsive.getFontSize(18),
                  ),
                ),
              ),
              SizedBox(width: responsive.getSpacing(8)),
            ],
          ),
        ),
        body: Column(
          children: [
            // Filters
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: responsive.getSpacing(12),
                vertical: responsive.getSpacing(8),
              ),
              child: ExpansionTile(
                onExpansionChanged: (exp) =>
                    setState(() => _filterExpanded = exp),
                initiallyExpanded: _filterExpanded,
                title: Text(
                  "Filters",
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: responsive.getFontSize(16),
                  ),
                ),
                children: [
                  Padding(
                    padding: EdgeInsets.all(responsive.getSpacing(8)),
                    child: Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            isExpanded: true,
                            value:
                                selectedProjectId != null &&
                                    projects.any(
                                      (p) =>
                                          (p['id']?.toString() ??
                                              p['_id']?.toString()) ==
                                          selectedProjectId,
                                    )
                                ? selectedProjectId
                                : null,
                            items: projects.map<DropdownMenuItem<String>>((
                              project,
                            ) {
                              final id =
                                  project['id']?.toString() ??
                                  project['_id']?.toString();
                              final name =
                                  project['projectName']?.toString() ??
                                  project['name']?.toString() ??
                                  'Unknown Project';
                              return DropdownMenuItem<String>(
                                value: id,
                                child: Text(
                                  name,
                                  style: TextStyle(
                                    fontSize: responsive.getFontSize(14),
                                  ),
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                selectedProjectId = value;
                              });
                              if (value != null) _fetchQuotes();
                            },
                            decoration: InputDecoration(
                              labelText: "Select Project",
                              labelStyle: TextStyle(
                                fontSize: responsive.getFontSize(14),
                              ),
                              border: const OutlineInputBorder(),
                            ),
                          ),
                        ),
                        SizedBox(width: responsive.getSpacing(12)),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            isExpanded: true,
                            value: selectedQuoteType,
                            items: ["single", "residential"]
                                .map(
                                  (q) => DropdownMenuItem(
                                    value: q,
                                    child: Text(
                                      _capitalize(q),
                                      style: TextStyle(
                                        fontSize: responsive.getFontSize(14),
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) =>
                                setState(() => selectedQuoteType = v),
                            decoration: InputDecoration(
                              labelText: "Select QuoteType",
                              labelStyle: TextStyle(
                                fontSize: responsive.getFontSize(14),
                              ),
                              border: const OutlineInputBorder(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: responsive.getSpacing(12)),
                  Row(
                    children: [
                      Expanded(
                        child: InputDatePickerFormField(
                          initialDate: filterDate ?? DateTime.now(),
                          firstDate: DateTime(2021),
                          lastDate: DateTime(2100),
                          fieldLabelText: "Created Date",
                          onDateSubmitted: (d) =>
                              setState(() => filterDate = d),
                        ),
                      ),
                      const SizedBox(width: 12),
                      OutlinedButton(
                        onPressed: _fetchQuotes,
                        child: const Text("Apply Filters"),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(height: 2),

            // Project & Product section
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: responsive.getSpacing(12),
                vertical: responsive.getSpacing(8),
              ),
              child: Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 1,
                child: Padding(
                  padding: EdgeInsets.all(responsive.getSpacing(12)),
                  child: Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          isExpanded: true,
                          value:
                              selectedProjectId != null &&
                                  projects.any(
                                    (p) =>
                                        (p['id']?.toString() ??
                                            p['_id']?.toString()) ==
                                        selectedProjectId,
                                  )
                              ? selectedProjectId
                              : null,
                          items: projects.map<DropdownMenuItem<String>>((
                            project,
                          ) {
                            final id =
                                project['id']?.toString() ??
                                project['_id']?.toString();
                            final name =
                                project['projectName']?.toString() ??
                                project['name']?.toString() ??
                                'Unknown Project';
                            return DropdownMenuItem<String>(
                              value: id,
                              child: Text(
                                name,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: responsive.getFontSize(14),
                                ),
                              ),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              selectedProjectId = value;
                            });
                            if (value != null) _fetchQuotes();
                          },
                          decoration: InputDecoration(
                            labelText: "Select Project",
                            labelStyle: TextStyle(
                              fontSize: responsive.getFontSize(14),
                            ),
                            border: const OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                      ),
                      SizedBox(width: responsive.getSpacing(12)),
                      SizedBox(
                        height: responsive.getButtonHeight(),
                        child: ElevatedButton.icon(
                          onPressed: selectedProjectId == null
                              ? null
                              : () => _startCreateProduct(context),
                          icon: Icon(
                            Icons.add,
                            size: responsive.getIconSize(20),
                          ),
                          label: Text(
                            "Product",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: responsive.getFontSize(14),
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2563EB),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Quotes list
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : quotes.isEmpty
                  ? RefreshIndicator(
                      onRefresh: _fetchQuotes,
                      child: SingleChildScrollView(
                        physics: AlwaysScrollableScrollPhysics(),
                        child: Container(
                          height: MediaQuery.of(context).size.height * 0.6,
                          child: _NoQuotesFoundWidget(responsive: responsive),
                        ),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _fetchQuotes,
                      child: ListView.builder(
                        padding: EdgeInsets.symmetric(
                          horizontal: responsive.getSpacing(12),
                          vertical: responsive.getSpacing(8),
                        ),
                        itemCount: quotes.length,
                        itemBuilder: (context, idx) => QuoteCard(
                          quote: quotes[idx],
                          responsive: responsive,
                          onEdit: () => _startEditProduct(quotes[idx]),
                          onDelete: () async =>
                              await _deleteQuote(quotes[idx]['_id']),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  static String _capitalize(String s) =>
      s.isNotEmpty ? s[0].toUpperCase() + s.substring(1) : s;
}

// --- Dialog for Product Name & Project ---
class ProductNameAndProjectDialog extends StatefulWidget {
  final List<Map<String, dynamic>> projects;

  ProductNameAndProjectDialog({required this.projects});

  @override
  State<ProductNameAndProjectDialog> createState() =>
      _ProductNameAndProjectDialogState();
}

class _ProductNameAndProjectDialogState
    extends State<ProductNameAndProjectDialog> {
  String? selectedProjectId;
  final TextEditingController nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.projects.isNotEmpty) {
      selectedProjectId =
          widget.projects.first['id']?.toString() ??
          widget.projects.first['_id']?.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
      title: const Text("Add New Product"),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                hintText: "Enter Product Name",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              isExpanded: true,
              value: selectedProjectId,
              hint: const Text("Select Project"),
              items: widget.projects.map((proj) {
                final id = proj['id']?.toString() ?? proj['_id']?.toString();
                final name =
                    proj['projectName']?.toString() ??
                    proj['name']?.toString() ??
                    "Unnamed Project";
                return DropdownMenuItem<String>(value: id, child: Text(name));
              }).toList(),
              onChanged: (v) => setState(() => selectedProjectId = v),
              decoration: const InputDecoration(
                labelText: "Project",
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancel"),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(context, {
              'productName': nameController.text.trim(),
              'projectId': selectedProjectId,
            });
          },
          child: const Text("Create"),
        ),
      ],
    );
  }
}

class _NoQuotesFoundWidget extends StatelessWidget {
  final ResponsiveHelper responsive;

  const _NoQuotesFoundWidget({required this.responsive});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(responsive.getSpacing(16)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.insert_drive_file,
              size: responsive.getIconSize(60),
              color: const Color(0xFFCBD5E1),
            ),
            SizedBox(height: responsive.getSpacing(16)),
            Text(
              "No Quotes Found",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: responsive.getFontSize(18),
                color: const Color(0xFF2563EB),
              ),
            ),
            SizedBox(height: responsive.getSpacing(12)),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: responsive.getSpacing(16),
              ),
              child: Text(
                "You haven't generated any quote variants yet.\nPlease create a quote by clicking Product.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.black45,
                  fontSize: responsive.getFontSize(14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class QuoteCard extends StatelessWidget {
  final Map quote;
  final ResponsiveHelper responsive;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const QuoteCard({
    required this.quote,
    required this.responsive,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(
        vertical: responsive.getSpacing(8),
        horizontal: responsive.getSpacing(4),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(responsive.getSpacing(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Project: ${quote['projectId']['projectName'] ?? 'N/A'}",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: responsive.getFontSize(16),
              ),
            ),
            SizedBox(height: responsive.getSpacing(12)),
            Text(
              "Quote No: ${quote['quoteNo'] ?? 'N/A'}",
              style: TextStyle(fontSize: responsive.getFontSize(14)),
            ),
            SizedBox(height: responsive.getSpacing(12)),
            Text(
              "Furnitures: ${quote['furnitures']?.length ?? 0}",
              style: TextStyle(fontSize: responsive.getFontSize(14)),
            ),
            SizedBox(height: responsive.getSpacing(12)),
            Text(
              "Created On: ${quote['createdAt']?.toString().substring(0, 10) ?? 'N/A'} ",
              style: TextStyle(fontSize: responsive.getFontSize(14)),
            ),
            SizedBox(height: responsive.getSpacing(12)),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onEdit,
                    icon: Icon(Icons.edit, size: responsive.getIconSize(18)),
                    label: Text(
                      "Edit",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: responsive.getFontSize(14),
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: responsive.getSpacing(12)),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onDelete,
                    icon: Icon(
                      Icons.delete,
                      color: Colors.white,
                      size: responsive.getIconSize(18),
                    ),
                    label: Text(
                      "Delete",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: responsive.getFontSize(14),
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFDC2626),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

enum ProductPageMode { create, edit }

class ProductEntryFormPage extends StatefulWidget {
  final String organizationId;
  final String projectId;
  final ProductPageMode mode;
  final Map<String, dynamic>? quoteData;
  final Future<void> Function(bool) onSaveOrUpdate;
  final String productName;

  ProductEntryFormPage({
    required this.organizationId,
    required this.projectId,
    required this.mode,
    required this.quoteData,
    required this.onSaveOrUpdate,
    required this.productName,
  });

  @override
  State<ProductEntryFormPage> createState() => _ProductEntryFormPageState();
}

class _ProductEntryFormPageState extends State<ProductEntryFormPage> {
  List<Map<String, dynamic>> furnitures = [];
  int total = 0;
  XFile? pickedImage;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.mode == ProductPageMode.edit && widget.quoteData != null) {
      furnitures = List<Map<String, dynamic>>.from(
        widget.quoteData?['furnitures'] ?? [],
      );
      total = widget.quoteData?['grandTotal'] ?? 0;
      // Ensure all sections have proper structure
      for (var furniture in furnitures) {
        furniture['coreMaterials'] = _safeListConversion(
          furniture['coreMaterials'],
        );
        furniture['fittingsAndAccessories'] = _safeListConversion(
          furniture['fittingsAndAccessories'],
        );
        furniture['glues'] = _safeListConversion(furniture['glues']);
        furniture['nonBrandMaterials'] = _safeListConversion(
          furniture['nonBrandMaterials'],
        );
      }
    } else {
      furnitures = [
        {
          "furnitureName": widget.productName,
          "coreMaterials": [{}],
          "fittingsAndAccessories": [{}],
          "glues": [{}],
          "nonBrandMaterials": [{}],
        },
      ];
    }
    // Calculate initial total
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateTotal();
    });
  }

  List<Map<String, dynamic>> _safeListConversion(dynamic data) {
    if (data is List) {
      final converted = data.map((item) {
        if (item is Map) {
          return Map<String, dynamic>.from(item);
        }
        return <String, dynamic>{};
      }).toList();
      // Return the list as is, even if it contains empty maps
      return converted.isEmpty ? [{}] : converted;
    }
    return [{}];
  }

  void _removeRow(List<Map<String, dynamic>> section, int idx) {
    setState(() {
      section.removeAt(idx);
      // Add empty placeholder if section becomes empty
      if (section.isEmpty) {
        section.add({});
      }
    });
    _updateTotal();
  }

  void _showImageDialog(BuildContext context, String imageUrl) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Stack(
            children: [
              Center(
                child: Container(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width * 0.9,
                    maxHeight: MediaQuery.of(context).size.height * 0.8,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: imageUrl.startsWith('http')
                        ? Image.network(
                            imageUrl,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                padding: EdgeInsets.all(20),
                                color: Colors.grey[300],
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.error,
                                      size: 50,
                                      color: Colors.red,
                                    ),
                                    SizedBox(height: 10),
                                    Text('Failed to load image'),
                                  ],
                                ),
                              );
                            },
                          )
                        : Image.file(
                            File(imageUrl),
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                padding: EdgeInsets.all(20),
                                color: Colors.grey[300],
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.error,
                                      size: 50,
                                      color: Colors.red,
                                    ),
                                    SizedBox(height: 10),
                                    Text('Failed to load image'),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ),
              ),
              Positioned(
                top: 40,
                right: 20,
                child: IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(Icons.close, color: Colors.white, size: 30),
                  style: IconButton.styleFrom(backgroundColor: Colors.black54),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _updateTotal() {
    int newTotal = 0;

    // Calculate total labour cost across all furniture items
    double totalLabourCost = 0.0;
    int totalCoreItems = 0;

    for (final furniture in furnitures) {
      final coreMaterials = furniture['coreMaterials'] as List? ?? [];
      for (final item in coreMaterials) {
        if (item is Map && item.isNotEmpty) {
          totalCoreItems++;
          final carpenters = item['carpenters'] ?? 0;
          final days = item['days'] ?? 0;
          final profitLabour = item['profitOnLabour'] ?? 0;

          double itemLabourCost = carpenters * days * 1300.0;
          double itemLabourWithProfit =
              itemLabourCost * (1 + profitLabour / 100);
          totalLabourCost += itemLabourWithProfit;
        }
      }
    }

    // Distribute labour cost per item
    double labourPerItem = totalCoreItems > 0
        ? totalLabourCost / totalCoreItems
        : 0.0;
    for (final furniture in furnitures) {
      int furnitureTotal = 0;

      // Process core materials with distributed labour
      final coreMaterials = furniture['coreMaterials'] as List? ?? [];
      for (int i = 0; i < coreMaterials.length; i++) {
        final item = coreMaterials[i];
        if (item is Map && item.isNotEmpty) {
          // Calculate material cost
          final plywoodQty = item['plywoodNos']?['quantity'] ?? 0;
          final laminateQty = item['laminateNos']?['quantity'] ?? 0;
          final profitMaterial = item['profitOnMaterial'] ?? 0;

          double materialCost = (plywoodQty * 1.0) + (laminateQty * 1.0);
          double materialWithProfit = materialCost * (1 + profitMaterial / 100);

          // Add distributed labour cost
          double itemTotal = materialWithProfit + labourPerItem;
          item['rowTotal'] = itemTotal.round();
          furnitureTotal += itemTotal.round();
        }
      }

      // Process other sections normally
      final sections = {
        'fittingsAndAccessories': 'Fittings',
        'glues': 'Glues',
        'nonBrandMaterials': 'Non-Branded Materials',
      };

      for (final entry in sections.entries) {
        final sectionKey = entry.key;
        final rows = furniture[sectionKey] as List? ?? [];

        for (int i = 0; i < rows.length; i++) {
          final row = rows[i];
          if (row is Map && row.isNotEmpty) {
            final rowTotal =
                int.tryParse(row['rowTotal']?.toString() ?? '0') ?? 0;
            furnitureTotal += rowTotal;
          }
        }
      }

      furniture['furnitureTotal'] = furnitureTotal;
      newTotal += furnitureTotal;
    }

    setState(() {
      total = newTotal;
    });
  }

  int _getSectionTotal(List<Map<String, dynamic>> rows) {
    int sectionTotal = 0;
    for (final row in rows) {
      sectionTotal += int.tryParse(row['rowTotal']?.toString() ?? '0') ?? 0;
    }
    return sectionTotal;
  }

  int _calculateCoreMaterialRowTotal(Map<String, dynamic> item) {
    final plywoodQty = item['plywoodNos']?['quantity'] ?? 0;
    final laminateQty = item['laminateNos']?['quantity'] ?? 0;
    final carpenters = item['carpenters'] ?? 0;
    final days = item['days'] ?? 0;
    final profitMaterial = item['profitOnMaterial'] ?? 0;
    final profitLabour = item['profitOnLabour'] ?? 0;

    // Material cost calculation (₹1 per quantity as per requirements)
    final plywoodRate = 1.0;
    final laminateRate = 1.0;
    double materialCost =
        (plywoodQty * plywoodRate) + (laminateQty * laminateRate);
    double materialWithProfit = materialCost * (1 + profitMaterial / 100);

    // Labour cost calculation (₹1300 per head per day)
    final labourCostPerHead = 1300.0;
    double totalLabourCost = carpenters * days * labourCostPerHead;
    double labourWithProfit = totalLabourCost * (1 + profitLabour / 100);

    // Total labour cost needs to be distributed across all furniture items
    // For now, we'll calculate the full cost per item and let the UI handle distribution
    double totalItemCost = materialWithProfit + labourWithProfit;

    return totalItemCost.round();
  }

  int _calculateOtherMaterialRowTotal(Map<String, dynamic> item) {
    final quantity = item['quantity'] ?? 0;
    final cost = item['cost'] ?? 0;
    final profit = item['profitOnMaterial'] ?? 0;

    int baseTotal = quantity * cost;
    int profitAmount = (baseTotal * profit / 100).round();

    return baseTotal + profitAmount;
  }

  List<Map<String, String>> _getDisplayFields(
    String sectionName,
    Map<String, dynamic> item,
  ) {
    if (sectionName == "Core Materials") {
      return [
        {
          'label': 'Plywood Qty',
          'value': item['plywoodNos']?['quantity']?.toString() ?? 'N/A',
        },
        {
          'label': 'Plywood THK',
          'value': item['plywoodNos']?['thickness']?.toString() ?? 'N/A',
        },
        {
          'label': 'Laminate Qty',
          'value': item['laminateNos']?['quantity']?.toString() ?? 'N/A',
        },
        {
          'label': 'Laminate THK',
          'value': item['laminateNos']?['thickness']?.toString() ?? 'N/A',
        },
        {
          'label': 'Carpenters',
          'value': item['carpenters']?.toString() ?? 'N/A',
        },
        {'label': 'Days', 'value': item['days']?.toString() ?? 'N/A'},
        {
          'label': 'Profit Material',
          'value': item['profitOnMaterial']?.toString() ?? 'N/A',
        },
        {
          'label': 'Profit Labour',
          'value': item['profitOnLabour']?.toString() ?? 'N/A',
        },
        {'label': 'Total', 'value': item['rowTotal']?.toString() ?? 'N/A'},
      ];
    } else {
      return [
        {
          'label': 'Description',
          'value': item['description']?.toString() ?? 'N/A',
        },
        {'label': 'Quantity', 'value': item['quantity']?.toString() ?? 'N/A'},
        {'label': 'Cost', 'value': item['cost']?.toString() ?? 'N/A'},
        {
          'label': 'Profit %',
          'value': item['profitOnMaterial']?.toString() ?? 'N/A',
        },
        {'label': 'Total', 'value': item['rowTotal']?.toString() ?? 'N/A'},
      ];
    }
  }

  Future<void> _saveOrUpdate() async {
    for (int i = 0; i < furnitures.length; i++) {}
    setState(() => _isLoading = true);
    try {
      // Clean furniture data by removing server IDs for proper updates
      final cleanFurnitures = furnitures.map((furniture) {
        final cleanFurniture = Map<String, dynamic>.from(furniture);
        cleanFurniture.remove('_id');
        cleanFurniture.remove('furnitureTotal');

        // Clean each section
        for (final sectionKey in [
          'coreMaterials',
          'fittingsAndAccessories',
          'glues',
          'nonBrandMaterials',
        ]) {
          if (cleanFurniture[sectionKey] is List) {
            cleanFurniture[sectionKey] = (cleanFurniture[sectionKey] as List)
                .map((item) {
                  if (item is Map && item.isNotEmpty) {
                    final cleanItem = Map<String, dynamic>.from(item);
                    cleanItem.remove('_id');
                    cleanItem['plywoodNos']?.remove('_id');
                    cleanItem['laminateNos']?.remove('_id');
                    return cleanItem;
                  }
                  return item;
                })
                .toList();
          }
        }
        return cleanFurniture;
      }).toList();

      if (widget.mode == ProductPageMode.create) {
        await InternalQuoteAPIs.createQuote(
          organizationId: widget.organizationId,
          projectId: widget.projectId,
          furnitures: cleanFurnitures,
          grandTotal: total,
        );
      } else {
        await InternalQuoteAPIs.editQuote(
          organizationId: widget.organizationId,
          projectId: widget.projectId,
          id: widget.quoteData?['_id'].toString() ?? "",
          furnitures: cleanFurnitures,
          grandTotal: total,
        );
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Quote ${widget.mode == ProductPageMode.create ? "created" : "updated"} successfully',
          ),
        ),
      );
      await widget.onSaveOrUpdate(true);
      // Force a small delay to ensure server has processed the update
      await Future.delayed(Duration(milliseconds: 500));
      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to save quote: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Widget _furnitureSection(
    int furnitureIndex,
    Map<String, dynamic> furniture,
    Map<String, List<String>> fields,
  ) {
    final responsive = ResponsiveHelper(context);
    final furnitureName =
        furniture['furnitureName'] ?? 'Furniture ${furnitureIndex + 1}';

    return Card(
      margin: EdgeInsets.all(responsive.getSpacing(8)),
      child: Padding(
        padding: EdgeInsets.all(responsive.getSpacing(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              furnitureName,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: responsive.getFontSize(18),
                color: const Color(0xFF2563EB),
              ),
            ),
            SizedBox(height: responsive.getSpacing(16)),
            _section(
              "Core Materials",
              _safeListConversion(furniture['coreMaterials']),
              fields["Core Materials"]!,
              furnitureIndex,
            ),
            _section(
              "Fittings",
              _safeListConversion(furniture['fittingsAndAccessories']),
              fields["Fittings"]!,
              furnitureIndex,
            ),
            _section(
              "Glues",
              _safeListConversion(furniture['glues']),
              fields["Glues"]!,
              furnitureIndex,
            ),
            _section(
              "Non-Branded Materials",
              _safeListConversion(furniture['nonBrandMaterials']),
              fields["Non-Branded Materials"]!,
              furnitureIndex,
            ),
            Card(
              color: Colors.green[50],
              child: Padding(
                padding: EdgeInsets.all(responsive.getSpacing(16)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      "Product Total: ₹${furniture['furnitureTotal']}",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.green[900],
                        fontSize: responsive.getFontSize(18),
                      ),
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

  Widget _section(
    String sectionName,
    List<Map<String, dynamic>> rows,
    List<String> fields,
    int furnitureIndex,
  ) {
    final responsive = ResponsiveHelper(context);

    return Card(
      margin: EdgeInsets.all(responsive.getSpacing(8)),
      child: Padding(
        padding: EdgeInsets.all(responsive.getSpacing(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        sectionName,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: responsive.getFontSize(16),
                        ),
                      ),
                      SizedBox(width: responsive.getSpacing(8)),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: responsive.getSpacing(8),
                          vertical: responsive.getSpacing(4),
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green[100],
                          borderRadius: BorderRadius.circular(
                            responsive.getSpacing(4),
                          ),
                        ),
                        child: Text(
                          'Total ₹${_getSectionTotal(rows)}',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: responsive.getFontSize(14),
                            color: Colors.green[800],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _showAddItemDialog(
                    sectionName,
                    rows,
                    fields,
                    furnitureIndex,
                  ),
                  icon: Icon(Icons.add, size: responsive.getIconSize(18)),
                  label: Text(
                    "Add",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: responsive.getFontSize(12),
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        responsive.getSpacing(6),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: responsive.getSpacing(12)),
            if (rows.isEmpty || (rows.length == 1 && rows[0].isEmpty))
              Container(
                padding: EdgeInsets.all(responsive.getSpacing(16)),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(responsive.getSpacing(8)),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: Colors.grey[600],
                      size: responsive.getIconSize(20),
                    ),
                    SizedBox(width: responsive.getSpacing(8)),
                    Expanded(
                      child: Text(
                        "No items added yet. Click 'Add' to get started.",
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: responsive.getFontSize(14),
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else
              ...rows.asMap().entries.map((entry) {
                final index = entry.key;
                final item = entry.value;
                if (item.isEmpty) return SizedBox.shrink();

                return Card(
                  key: ValueKey(
                    '${sectionName}_${index}_${item['rowTotal']}_${item['plywoodNos']?['quantity'] ?? item['quantity']}',
                  ),
                  margin: EdgeInsets.only(bottom: responsive.getSpacing(8)),
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      responsive.getSpacing(8),
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(responsive.getSpacing(12)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            if (sectionName == "Core Materials" &&
                                item['imageUrl'] != null)
                              GestureDetector(
                                onTap: () {
                                  _showImageDialog(context, item['imageUrl']);
                                },
                                child: Container(
                                  margin: EdgeInsets.only(
                                    right: responsive.getSpacing(8),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child:
                                        item['imageUrl'].toString().startsWith(
                                          'http',
                                        )
                                        ? Image.network(
                                            item['imageUrl'],
                                            width: 40,
                                            height: 40,
                                            fit: BoxFit.cover,
                                          )
                                        : Image.file(
                                            File(item['imageUrl']),
                                            width: 40,
                                            height: 40,
                                            fit: BoxFit.cover,
                                          ),
                                  ),
                                ),
                              ),
                            Expanded(
                              child: Text(
                                item[fields[0]]?.toString() ?? 'Unnamed Item',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: responsive.getFontSize(16),
                                  color: const Color(0xFF2563EB),
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  padding: EdgeInsets.all(
                                    responsive.getSpacing(2),
                                  ),
                                  constraints: BoxConstraints(
                                    minWidth: responsive.getSpacing(24),
                                    minHeight: responsive.getSpacing(24),
                                  ),
                                  icon: Icon(
                                    Icons.edit,
                                    color: Colors.blue,
                                    size: responsive.getIconSize(16),
                                  ),
                                  onPressed: () => _showEditItemDialog(
                                    sectionName,
                                    rows,
                                    fields,
                                    furnitureIndex,
                                    index,
                                  ),
                                ),
                                IconButton(
                                  padding: EdgeInsets.all(
                                    responsive.getSpacing(2),
                                  ),
                                  constraints: BoxConstraints(
                                    minWidth: responsive.getSpacing(24),
                                    minHeight: responsive.getSpacing(24),
                                  ),
                                  icon: Icon(
                                    Icons.delete,
                                    color: Colors.red,
                                    size: responsive.getIconSize(16),
                                  ),
                                  onPressed: () => _removeRow(rows, index),
                                ),
                              ],
                            ),
                          ],
                        ),
                        SizedBox(height: responsive.getSpacing(8)),
                        Builder(
                          builder: (context) {
                            // Force rebuild of display fields
                            final displayFields = _getDisplayFields(
                              sectionName,
                              item,
                            );
                            return Wrap(
                              spacing: responsive.getSpacing(16),
                              runSpacing: responsive.getSpacing(4),
                              children: displayFields.map((fieldData) {
                                return Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: responsive.getSpacing(8),
                                    vertical: responsive.getSpacing(4),
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.grey[100],
                                    borderRadius: BorderRadius.circular(
                                      responsive.getSpacing(4),
                                    ),
                                  ),
                                  child: Text(
                                    "${fieldData['label']}: ${fieldData['value']}",
                                    style: TextStyle(
                                      fontSize: responsive.getFontSize(12),
                                      color: Colors.grey[700],
                                    ),
                                  ),
                                );
                              }).toList(),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
          ],
        ),
      ),
    );
  }

  void _showAddItemDialog(
    String sectionName,
    List<Map<String, dynamic>> rows,
    List<String> fields,
    int furnitureIndex,
  ) {
    _showItemDialog(sectionName, rows, fields, furnitureIndex, null);
  }

  void _showEditItemDialog(
    String sectionName,
    List<Map<String, dynamic>> rows,
    List<String> fields,
    int furnitureIndex,
    int index,
  ) {
    _showItemDialog(sectionName, rows, fields, furnitureIndex, index);
  }

  void _showItemDialog(
    String sectionName,
    List<Map<String, dynamic>> rows,
    List<String> fields,
    int furnitureIndex,
    int? editIndex,
  ) {
    final responsive = ResponsiveHelper(context);
    final controllers = <String, TextEditingController>{};
    XFile? selectedImage;

    // Initialize controllers with existing data if editing
    if (sectionName == "Core Materials" && editIndex != null) {
      controllers['itemName'] = TextEditingController(
        text: rows[editIndex]['itemName']?.toString() ?? '',
      );
      controllers['plywoodQuantity'] = TextEditingController(
        text: rows[editIndex]['plywoodNos']?['quantity']?.toString() ?? '0',
      );
      controllers['plywoodThickness'] = TextEditingController(
        text: rows[editIndex]['plywoodNos']?['thickness']?.toString() ?? '0.0',
      );
      controllers['laminateQuantity'] = TextEditingController(
        text: rows[editIndex]['laminateNos']?['quantity']?.toString() ?? '0.0',
      );
      controllers['laminateThickness'] = TextEditingController(
        text: rows[editIndex]['laminateNos']?['thickness']?.toString() ?? '',
      );
      controllers['carpenters'] = TextEditingController(
        text: rows[editIndex]['carpenters']?.toString() ?? '',
      );
      controllers['days'] = TextEditingController(
        text: rows[editIndex]['days']?.toString() ?? '',
      );
      controllers['profitOnMaterial'] = TextEditingController(
        text: rows[editIndex]['profitOnMaterial']?.toString() ?? '',
      );
      controllers['profitOnLabour'] = TextEditingController(
        text: rows[editIndex]['profitOnLabour']?.toString() ?? '',
      );
      controllers['remarks'] = TextEditingController(
        text: rows[editIndex]['remarks']?.toString() ?? '',
      );
    } else {
      for (final field in fields) {
        final initialValue = editIndex != null
            ? rows[editIndex][field]?.toString() ?? ''
            : '';
        controllers[field] = TextEditingController(text: initialValue);
      }
    }

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        child: Container(
          width: MediaQuery.of(context).size.width * 0.9,
          child: AlertDialog(
            // contentPadding: EdgeInsets.all(responsive.getSpacing(20)),
            // insetPadding: EdgeInsets.symmetric(
            //   horizontal: responsive.getSpacing(5),
            //   vertical: responsive.getSpacing(25),
            // ),
            title: Text(
              '${editIndex != null ? "Edit" : "Add"} $sectionName Item',
              style: TextStyle(
                fontSize: responsive.getFontSize(16),
                fontWeight: FontWeight.w600,
              ),
            ),
            content: StatefulBuilder(
              builder: (context, setDialogState) => SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (sectionName == "Core Materials") ...[
                      Container(
                        padding: EdgeInsets.all(responsive.getSpacing(12)),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey[300]!),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Upload Image:"),
                            SizedBox(height: responsive.getSpacing(8)),
                            Row(
                              children: [
                                ElevatedButton.icon(
                                  onPressed: () async {
                                    try {
                                      final picker = ImagePicker();
                                      final res = await picker.pickImage(
                                        source: ImageSource.gallery,
                                        maxWidth: 1024,
                                        maxHeight: 1024,
                                        imageQuality: 80,
                                      );
                                      if (res != null) {
                                        setDialogState(
                                          () => selectedImage = res,
                                        );
                                      } else {}
                                    } catch (e) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Error picking image: $e',
                                          ),
                                        ),
                                      );
                                    }
                                  },
                                  icon: Icon(Icons.photo_library, size: 16),
                                  label: Text('Gallery'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.blue,
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                            if (selectedImage != null) ...[
                              SizedBox(height: responsive.getSpacing(8)),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.file(
                                  File(selectedImage!.path),
                                  width: 100,
                                  height: 100,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      SizedBox(height: responsive.getSpacing(12)),
                    ],
                    Wrap(
                      spacing: responsive.getSpacing(45),
                      runSpacing: responsive.getSpacing(16),
                      children: fields
                          .map(
                            (field) => SizedBox(
                              width: MediaQuery.of(context).size.width * 0.96,
                              child: TextField(
                                controller: controllers[field],
                                decoration: InputDecoration(
                                  labelText: field,
                                  labelStyle: TextStyle(
                                    fontSize: responsive.getFontSize(14),
                                  ),
                                  border: const OutlineInputBorder(),
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  final newItem = <String, dynamic>{};

                  if (sectionName == "Core Materials") {
                    newItem['itemName'] = controllers['itemName']?.text ?? '';
                    newItem['imageUrl'] =
                        selectedImage?.path ??
                        (editIndex != null
                            ? rows[editIndex]['imageUrl']
                            : null);
                    newItem['plywoodNos'] = {
                      'quantity':
                          int.tryParse(
                            controllers['plywoodQuantity']?.text ?? '0',
                          ) ??
                          0,
                      'thickness':
                          double.tryParse(
                            controllers['plywoodThickness']?.text ?? '0',
                          ) ??
                          0,
                    };
                    newItem['laminateNos'] = {
                      'quantity':
                          int.tryParse(
                            controllers['laminateQuantity']?.text ?? '0',
                          ) ??
                          0,
                      'thickness':
                          double.tryParse(
                            controllers['laminateThickness']?.text ?? '0',
                          ) ??
                          0,
                    };
                    newItem['carpenters'] =
                        int.tryParse(controllers['carpenters']?.text ?? '0') ??
                        0;
                    newItem['days'] =
                        int.tryParse(controllers['days']?.text ?? '0') ?? 0;
                    newItem['profitOnMaterial'] =
                        double.tryParse(
                          controllers['profitOnMaterial']?.text ?? '0',
                        ) ??
                        0;
                    newItem['profitOnLabour'] =
                        double.tryParse(
                          controllers['profitOnLabour']?.text ?? '0',
                        ) ??
                        0;
                    newItem['remarks'] = controllers['remarks']?.text;
                    // Calculate rowTotal for core materials (simplified calculation)
                    newItem['rowTotal'] = _calculateCoreMaterialRowTotal(
                      newItem,
                    );
                    // Remove server-generated IDs to force complete replacement
                    newItem.remove('_id');
                    newItem['plywoodNos']?.remove('_id');
                    newItem['laminateNos']?.remove('_id');
                  } else {
                    for (final field in fields) {
                      if (field == 'quantity' || field == 'cost') {
                        newItem[field] =
                            int.tryParse(controllers[field]?.text ?? '0') ?? 0;
                      } else if (field == 'profitOnMaterial') {
                        newItem[field] =
                            double.tryParse(controllers[field]?.text ?? '0') ??
                            0;
                      } else {
                        newItem[field] = controllers[field]?.text ?? '';
                      }
                    }
                    // Calculate rowTotal for other materials
                    newItem['rowTotal'] = _calculateOtherMaterialRowTotal(
                      newItem,
                    );
                  }

                  setState(() {
                    if (editIndex != null) {
                      rows[editIndex] = newItem;
                      // Force update the furniture section reference
                      final sectionKey = sectionName == 'Core Materials'
                          ? 'coreMaterials'
                          : sectionName == 'Fittings'
                          ? 'fittingsAndAccessories'
                          : sectionName == 'Glues'
                          ? 'glues'
                          : 'nonBrandMaterials';
                      furnitures[furnitureIndex][sectionKey] = rows;
                    } else {
                      // Remove empty placeholder if exists
                      if (rows.length == 1 && rows[0].isEmpty) {
                        rows.clear();
                      }
                      rows.add(newItem);
                      // Force update the furniture section reference for new items too
                      final sectionKey = sectionName == 'Core Materials'
                          ? 'coreMaterials'
                          : sectionName == 'Fittings'
                          ? 'fittingsAndAccessories'
                          : sectionName == 'Glues'
                          ? 'glues'
                          : 'nonBrandMaterials';
                      furnitures[furnitureIndex][sectionKey] = rows;
                    }
                    _updateTotal();
                  });

                  Navigator.pop(ctx);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                ),
                child: Text(
                  editIndex != null ? 'Update' : 'Add',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    final fields = {
      "Core Materials": [
        "itemName",
        "plywoodQuantity",
        "plywoodThickness",
        "laminateQuantity",
        "laminateThickness",
        "carpenters",
        "days",
        "profitOnMaterial",
        "profitOnLabour",
        "remarks",
      ],
      "Fittings": [
        "itemName",
        "description",
        "quantity",
        "cost",
        "profitOnMaterial",
      ],
      "Glues": [
        "itemName",
        "description",
        "quantity",
        "cost",
        "profitOnMaterial",
      ],
      "Non-Branded Materials": [
        "itemName",
        "description",
        "quantity",
        "cost",
        "profitOnMaterial",
      ],
    };
    final projectName =
        widget.mode == ProductPageMode.edit && widget.quoteData != null
        ? widget.quoteData!['projectId']['projectName'] ?? 'Unknown Project'
        : widget.productName;

    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            projectName,
            style: TextStyle(
              fontSize: responsive.getFontSize(18),
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          actions: [
            Padding(
              padding: EdgeInsets.only(right: responsive.getSpacing(16)),
              child: Chip(
                label: Text(
                  "Grand Total: ${total}",
                  style: TextStyle(
                    color: Colors.green[700],
                    fontSize: responsive.getFontSize(14),
                  ),
                ),
              ),
            ),
          ],
        ),
        body: Padding(
          padding: EdgeInsets.all(responsive.getSpacing(12)),
          child: ListView(
            children: [
              // Furnitures
              ...furnitures.asMap().entries.map((entry) {
                final furnitureIndex = entry.key;
                final furniture = entry.value;
                return _furnitureSection(furnitureIndex, furniture, fields);
              }).toList(),

              // Total section
              Card(
                color: Colors.green[50],
                child: Padding(
                  padding: EdgeInsets.all(responsive.getSpacing(16)),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        "Grand Total: ₹$total",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.green[900],
                          fontSize: responsive.getFontSize(18),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: responsive.getSpacing(16)),

              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _saveOrUpdate,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2563EB),
                        padding: EdgeInsets.symmetric(
                          vertical: responsive.getSpacing(12),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: _isLoading
                          ? SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                          : Text(
                              widget.mode == ProductPageMode.edit
                                  ? "Update Quote"
                                  : "Save Quote",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: responsive.getFontSize(16),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),
                  SizedBox(width: responsive.getSpacing(12)),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.symmetric(
                          vertical: responsive.getSpacing(12),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        "Cancel",
                        style: TextStyle(
                          fontSize: responsive.getFontSize(16),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
                // ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
