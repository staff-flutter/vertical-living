import 'dart:core';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../services/api_service_auth.dart';
import '../../services/internal_quote_apis.dart';

const allowedRoles = {'owner', 'staff', 'CTO'};

class InternalQuoteEntryPage extends StatefulWidget {
  final String userRole;
  final String organizationID;

  InternalQuoteEntryPage({required this.userRole, required this.organizationID});
  @override
  State<InternalQuoteEntryPage> createState() => _InternalQuoteEntryPageState();
}

class _InternalQuoteEntryPageState extends State<InternalQuoteEntryPage> {
  String? selectedProjectId;
  String? selectedQuoteType;
  String _selectedProjectValue = 'Select Project';
  List<Map<String, dynamic>> projects = [];
  List<Map<String, dynamic>> quotes = [];
  bool _loading = true;
  bool _filterExpanded = false;
  DateTime? filterDate;
  final apiService = ApiService();

  @override
  void initState() {
    super.initState();
    if (_canAccess) _fetchProjects();
  }

  bool get _canAccess => allowedRoles.contains(widget.userRole.toLowerCase());

  Future<void> _fetchProjects() async {
    setState(() => _loading = true);
    final res = await apiService.getAllProjects(orgId: widget.organizationID);
    if (res.success && res.data != null) {
      projects = res.data!;
      // Always keep selectedProjectId in sync with the available project list
      if (projects.isNotEmpty) {
        final valid = projects.any((p) => p['id']?.toString() == selectedProjectId);
        selectedProjectId = valid ? selectedProjectId : projects.first['id']?.toString();
      } else {
        selectedProjectId = null;
      }
    } else {
      projects = [];
      selectedProjectId = null;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res.message ?? "Failed to load projects")),
      );
    }
    setState(() => _loading = false);
    if (selectedProjectId != null) _fetchQuotes();
  }

  Future<void> _fetchQuotes() async {
    setState(() => _loading = true);
    final result = await QuoteGenerateService.getQuotes(
      organizationId: widget.organizationID,
      projectId: selectedProjectId,
    );
    quotes = result.map<Map<String, dynamic>>((e) => Map<String, dynamic>.from(e as Map)).toList();
    setState(() => _loading = false);
  }

  Future<void> _deleteQuote(String id) async {
    final ok = await QuoteGenerateService.deleteQuote(id);
    if (ok) {
      await _fetchQuotes();
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Quote deleted successfully')));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete quote')));
    }
  }

  Future<void> _startCreateProduct(BuildContext context) async {
    if (projects.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("No projects loaded")),
      );
      return;
    }
    final res = await showDialog<String>(
      context: context,
      builder: (ctx) => ProductNameAndProjectDialog(projects: projects,),
    );
    if (res != null && res.trim().isNotEmpty && selectedProjectId != null) {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ProductEntryFormPage(
            organizationId: widget.organizationID,
            projectId: selectedProjectId!,
            mode: ProductPageMode.create,
            quoteData: null,
            onSaveOrUpdate: (bool success) async {
              if (success) await _fetchQuotes();
            },
            productName: res,
          ),
        ),
      );
    }
  }

  Future<void> _startEditProduct(Map quote) async {
    final fixedQuote = Map<String, dynamic>.from(quote as Map);
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductEntryFormPage(
          organizationId: widget.organizationID,
          projectId: selectedProjectId!,
          mode: ProductPageMode.edit,
          quoteData: fixedQuote,
          onSaveOrUpdate: (bool success) async {
            if (success) await _fetchQuotes();
          },
          productName: fixedQuote['productName'] ??
              (fixedQuote['furnitures']?[0]['productName'] ?? ''),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_canAccess) {
      return SafeArea(
        child: Scaffold(
          appBar: AppBar(
            elevation: 0,
            backgroundColor: Colors.white,
            title: Text('Internal Quote Entry', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          body: Center(
            child: Text(
              "Access denied.\nOnly Owner, Staff, or CTO can view this page.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, color: Colors.red, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      );
    }
    final isWide = MediaQuery.of(context).size.width > 480;
    final validProjectId = projects.any((p) => p['id']?.toString() == selectedProjectId)
        ? selectedProjectId
        : (projects.isNotEmpty ? projects.first['id']?.toString() : null);

    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.white,
          title: Row(
            children: [
              Icon(Icons.description, color: Color(0xFF2563EB)),
              SizedBox(width: 8),
              Expanded(
                child: Text('Internal Quote Entry', style: TextStyle(fontWeight: FontWeight.bold, fontSize: isWide ? 21 : 17)),
              ),
              if (quotes.isNotEmpty)
                Text("Grand Total: ₹0", style: TextStyle(color: Colors.green[700], fontSize: isWide ? 16 : 14)),
              SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: validProjectId == null ? null : () => _startCreateProduct(context),
                icon: Icon(Icons.add, size: 20),
                label: Text("Product"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF2563EB),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ],
          ),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              child: ExpansionTile(
                onExpansionChanged: (exp) => setState(() => _filterExpanded = exp),
                initiallyExpanded: _filterExpanded,
                title: Text("Filters", style: TextStyle(fontWeight: FontWeight.w600, fontSize: isWide ? 16 : 14)),
                children: [
                  Row(
                    children: [
              Expanded(
              child: DropdownButtonFormField<String>(
                isExpanded: true,
                value: selectedProjectId != null && projects.any((p) => p['id']?.toString() == selectedProjectId)
                    ? selectedProjectId
                    : null,
                items: projects.map<DropdownMenuItem<String>>((project) {
                  final id = project['id']?.toString() ?? project['_id']?.toString();
                  final name = project['projectName']?.toString() ?? project['name']?.toString() ?? 'Unknown Project';
                  return DropdownMenuItem<String>(
                    value: id,
                    child: Text(name),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedProjectId = value;
                    _fetchQuotes();
                  });
                },
                decoration: InputDecoration(labelText: "Select Project", border: OutlineInputBorder()),
                validator: (value) => value == null || value.isEmpty ? 'Required' : null,
              ),
            ),

            SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          isExpanded: true,
                          value: selectedQuoteType,
                          items: ["single", "residential"].map((q) => DropdownMenuItem(
                            value: q, child: Text(_capitalize(q)),
                          )).toList(),
                          onChanged: (v) => setState(() => selectedQuoteType = v),
                          decoration: InputDecoration(labelText: "Select QuoteType", border: OutlineInputBorder()),
                        ),
                      ),
    ]),

                  SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: InputDatePickerFormField(
                          initialDate: filterDate ?? DateTime.now(),
                          firstDate: DateTime(2021),
                          lastDate: DateTime(2100),
                          fieldLabelText: "Created Date",
                          onDateSubmitted: (d) => setState(() => filterDate = d),
                        ),
                      ),
                      SizedBox(width: 12),
                      OutlinedButton(
                        onPressed: _fetchQuotes,
                        child: Text("Apply Filters"),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Divider(height: 2),
            Expanded(
              child: _loading
                  ? Center(child: CircularProgressIndicator())
                  : quotes.isEmpty
                  ? _NoQuotesFoundWidget()
                  : ListView.builder(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                itemCount: quotes.length,
                itemBuilder: (context, idx) => QuoteCard(
                  quote: quotes[idx],
                  onEdit: () => _startEditProduct(quotes[idx]),
                  onDelete: () async => await _deleteQuote(quotes[idx]['_id']),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _capitalize(String s) => s.isNotEmpty ? s[0].toUpperCase() + s.substring(1) : s;
}

// --- Dialog for Product Name (no overflow) ---
class ProductNameAndProjectDialog extends StatefulWidget {
  final List<Map<String, dynamic>> projects;

  ProductNameAndProjectDialog({required this.projects});
  @override
  State<ProductNameAndProjectDialog> createState() => _ProductNameAndProjectDialogState();
}

class _ProductNameAndProjectDialogState extends State<ProductNameAndProjectDialog> {
  String? selectedProjectId;
  final TextEditingController nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.projects.isNotEmpty) {
      selectedProjectId = widget.projects.first['id']?.toString() ?? widget.projects.first['_id']?.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
      title: Text("Add New Product"),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(hintText: "Enter Product Name", border: OutlineInputBorder()),
            ),
            SizedBox(height: 16),
            DropdownButtonFormField<String>(
              isExpanded: true,
              value: selectedProjectId,
              hint: Text("Select Project"),
              items: widget.projects.map((proj) {
                final id = proj['id']?.toString() ?? proj['_id']?.toString();
                final name = proj['projectName']?.toString() ?? proj['name']?.toString() ?? "Unnamed Project";
                return DropdownMenuItem<String>(
                  value: id,
                  child: Text(name),
                );
              }).toList(),
              onChanged: (v) => setState(() => selectedProjectId = v),
              decoration: InputDecoration(labelText: "Project", border: OutlineInputBorder()),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text("Cancel")),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(context, {
              'productName': nameController.text.trim(),
              'projectId': selectedProjectId,
            });
          },
          child: Text("Create"),
        )
      ],
    );
  }
}


class _NoQuotesFoundWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.insert_drive_file, size: 60, color: Color(0xFFCBD5E1)),
          SizedBox(height: 14),
          Text("No Quotes Found", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF2563EB))),
          SizedBox(height: 9),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 18),
            child: Text(
              "You haven't generated any quote variants yet.\nPlease create a quote by clicking + Product.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black45),
            ),
          ),
        ],
      ),
    );
  }
}

class QuoteCard extends StatelessWidget {
  final Map quote;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  QuoteCard({required this.quote, required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 7, horizontal: 2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Project: ${quote['projectName'] ?? 'N/A'}", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            SizedBox(height: 7),
            Text("Quote No: ${quote['quoteNo'] ?? 'N/A'}  | Furnitures: ${quote['furnitures']?.length ?? 0}"),
            SizedBox(height: 5),
            Row(
              children: [
                ElevatedButton.icon(onPressed: onEdit, icon: Icon(Icons.edit), label: Text("Edit")),
                SizedBox(width: 11),
                ElevatedButton.icon(
                  onPressed: onDelete,
                  icon: Icon(Icons.delete, color: Color(0xFFDC2626)),
                  label: Text("Delete"),
                  style: ElevatedButton.styleFrom(backgroundColor: Color(0xFFDC2626)),
                )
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
  late List<Map<String, dynamic>> coreMaterials;
  late List<Map<String, dynamic>> fittings;
  late List<Map<String, dynamic>> glues;
  late List<Map<String, dynamic>> nonBranded;
  int total = 0;
  XFile? pickedImage;

  @override
  void initState() {
    super.initState();
    if (widget.mode == ProductPageMode.edit && widget.quoteData != null) {
      coreMaterials = List<Map<String, dynamic>>.from(widget.quoteData?['coreMaterials'] ?? []);
      fittings = List<Map<String, dynamic>>.from(widget.quoteData?['fittings'] ?? []);
      glues = List<Map<String, dynamic>>.from(widget.quoteData?['glues'] ?? []);
      nonBranded = List<Map<String, dynamic>>.from(widget.quoteData?['nonBranded'] ?? []);
      total = widget.quoteData?['total'] ?? 0;
    } else {
      coreMaterials = [{}];
      fittings = [{}];
      glues = [{}];
      nonBranded = [{}];
    }
  }

  void _addRow(List<Map<String, dynamic>> section) => setState(() => section.add({}));
  void _removeRow(List<Map<String, dynamic>> section, int idx) => setState(() => section.removeAt(idx));
  Future<void> _pickImage() async {
    final res = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (res != null) setState(() => pickedImage = res);
  }

  void _updateTotal() {
    setState(() {
      total = 0;
      for (final row in coreMaterials) total += int.tryParse(row['cost']?.toString() ?? '0') ?? 0;
      for (final row in fittings) total += int.tryParse(row['cost']?.toString() ?? '0') ?? 0;
      for (final row in glues) total += int.tryParse(row['cost']?.toString() ?? '0') ?? 0;
      for (final row in nonBranded) total += int.tryParse(row['cost']?.toString() ?? '0') ?? 0;
    });
  }

  Future<void> _saveOrUpdate() async {
    bool success = false;
    if (widget.mode == ProductPageMode.create) {
      await QuoteGenerateService.createQuote(
        organizationId: widget.organizationId,
        projectId: widget.projectId,
        furnitures: [
          {
            "productName": widget.productName,
            "coreMaterials": coreMaterials,
            "fittings": fittings,
            "glues": glues,
            "nonBranded": nonBranded,
          }
        ],
        grandTotal: total,
      );
      success = true;
    } else {
      await QuoteGenerateService.editQuote(
        organizationId: widget.organizationId,
        projectId: widget.projectId,
        id: widget.quoteData?['_id'].toString() ?? "",
        furnitures: [
          {
            "productName": widget.productName,
            "coreMaterials": coreMaterials,
            "fittings": fittings,
            "glues": glues,
            "nonBranded": nonBranded,
          }
        ],
        grandTotal: total,
      );
      success = true;
    }
    if (success) {
      Navigator.pop(context, true);
      await widget.onSaveOrUpdate(success);
    }
  }

  Widget _section(String sectionName, List<Map<String, dynamic>> rows, List<String> fields, {String? addLabel}) {
    return ExpansionTile(
      title: Text(sectionName, style: TextStyle(fontWeight: FontWeight.w700)),
      initiallyExpanded: true,
      children: [
        for (int i = 0; i < rows.length; i++)
          Row(
            children: [
              ...fields.map((field) => Flexible(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4),
                  child: TextFormField(
                    decoration: InputDecoration(hintText: field, border: OutlineInputBorder(), isDense: true),
                    initialValue: rows[i][field]?.toString() ?? "",
                    onChanged: (val) {
                      rows[i][field] = val;
                      _updateTotal();
                    },
                  ),
                ),
              )),
              IconButton(
                icon: Icon(Icons.delete_outline_rounded, color: Colors.red),
                tooltip: "Remove Row",
                onPressed: () => _removeRow(rows, i),
              )
            ],
          ),
        Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: ElevatedButton(
            onPressed: () => _addRow(rows),
            child: Text(addLabel ?? "+ Add Row"),
            style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF2563EB)),
          ),
        )
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final fields = {
      "Core Materials": ["Item Name", "Qty", "THK", "Cost", "Remarks"],
      "Fittings": ["Item Name", "Description", "Quantity", "Cost", "Profit %"],
      "Glues": ["Item Name", "Description", "Quantity", "Cost", "Profit %"],
      "Non-Branded Materials": ["Item Name", "Description", "Quantity", "Cost"],
    };

    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.productName),
          actions: [if (widget.mode == ProductPageMode.edit) Padding(
            padding: const EdgeInsets.only(right: 18.0), child: Chip(label: Text("Edit")),
          )],
        ),
        body: Padding(
          padding: const EdgeInsets.all(8.0),
          child: ListView(
            children: [
              Row(
                children: [
                  Text("Upload Image:", style: TextStyle(fontWeight: FontWeight.w500)),
                  IconButton(onPressed: _pickImage, icon: Icon(Icons.image)),
                  if (pickedImage != null)
                    Padding(
                      padding: EdgeInsets.all(4),
                      child: Image.file(File(pickedImage!.path), width: 38, height: 38),
                    )
                ],
              ),
              _section("Core Materials", coreMaterials, fields["Core Materials"]!, addLabel: "+ Add Core Material"),
              _section("Fittings", fittings, fields["Fittings"]!, addLabel: "+ Add Fittings Item"),
              _section("Glues", glues, fields["Glues"]!, addLabel: "+ Add Glues Item"),
              _section("Non-Branded Materials", nonBranded, fields["Non-Branded Materials"]!, addLabel: "+ Add Non-Branded Materials Item"),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 5),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text("Product Total: ₹$total", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green[900], fontSize: 18)),
                  ],
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                        onPressed: _saveOrUpdate,
                        child: Text(widget.mode == ProductPageMode.edit ? "Update Quote" : "Save Quote"),
                        style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF2563EB))),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(onPressed: () => Navigator.pop(context), child: Text("Cancel")),
                  )
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}
