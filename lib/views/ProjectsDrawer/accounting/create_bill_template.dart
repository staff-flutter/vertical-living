import 'package:flutter/material.dart';

import '../../../services/accounting/design_bill_service.dart';
import '../../../services/core/api_service_auth.dart';

class CreateBillPdfPage extends StatefulWidget {
  final String organizationId;
  const CreateBillPdfPage({super.key, required this.organizationId});

  @override
  State<CreateBillPdfPage> createState() => _CreateBillPdfPageState();
}

class _CreateBillPdfPageState extends State<CreateBillPdfPage> {
  bool _isLoading = false;
  bool _showTemplates = false;

  // Data
  List<Map<String, dynamic>> _templates = [];
  List<Map<String, dynamic>> _projects = [];
  Map<String, dynamic>? _selectedTemplate;

  // Form
  final _customerNameCtrl = TextEditingController();
  String? _selectedProjectId;

  @override
  void initState() {
    super.initState();
    _fetchInitialData();
  }

  Future<void> _fetchInitialData() async {
    setState(() => _isLoading = true);
    await Future.wait([
      _fetchTemplates(),
      _fetchProjects(),
    ]);
    setState(() => _isLoading = false);
  }

  Future<void> _fetchTemplates() async {
    final res = await BillPdfService.getAllTemplates(organizationId: widget.organizationId);
    if (res.success) {
      _templates = res.data ?? [];
      if (_templates.isNotEmpty) {
        _selectTemplate(_templates.first);
      }
    }
  }

  Future<void> _fetchProjects() async {
    final apiService = ApiService();
    final res = await apiService.getAllProjects(orgId: widget.organizationId);
    if (res.success && res.data != null) {
      _projects = List<Map<String, dynamic>>.from(res.data!);
    }
  }

  void _selectTemplate(Map<String, dynamic> template) {
    setState(() {
      _selectedTemplate = template;
    });
  }

  Future<void> _saveBill() async {
    if (_selectedTemplate == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please select a template")));
      return;
    }
    if (_customerNameCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please enter customer name")));
      return;
    }

    setState(() => _isLoading = true);

    final res = await BillPdfService.createBill(
      templateId: _selectedTemplate!['_id'],
      organizationId: widget.organizationId,
      customerName: _customerNameCtrl.text,
      projectId: _selectedProjectId,
    );

    setState(() => _isLoading = false);

    if (res.success) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Bill Saved Successfully")));
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE5E7EB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            // Customer Name
            Expanded(
              flex: 2,
              child: SizedBox(
                height: 40,
                child: TextField(
                  controller: _customerNameCtrl,
                  decoration: const InputDecoration(
                    hintText: "Customer Name",
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 10),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            // Project Selector
            Expanded(
              flex: 2,
              child: Container(
                height: 40,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(4),
                  color: Colors.white,
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedProjectId,
                    hint: const Text("Select Project"),
                    isExpanded: true,
                    items: [
                      const DropdownMenuItem(value: null, child: Text("No Project")),
                      ..._projects.map((p) => DropdownMenuItem(
                        value: p['_id'] ?? p['id'],
                        child: Text(p['projectName'] ?? p['name'] ?? 'Unknown', overflow: TextOverflow.ellipsis),
                      ))
                    ],
                    onChanged: (v) => setState(() => _selectedProjectId = v),
                  ),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => setState(() => _showTemplates = !_showTemplates),
            child: Text(_showTemplates ? "Hide Templates" : "Show Templates"),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: _isLoading ? null : _saveBill,
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB), foregroundColor: Colors.white),
            child: _isLoading
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Text("Save Bill"),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Row(
        children: [
          // TEMPLATE SELECTOR (Left Panel)
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: _showTemplates ? 250 : 0,
            color: Colors.white,
            child: _showTemplates
                ? Column(
              children: [
                const Padding(
                  padding: EdgeInsets.all(12.0),
                  child: Text("SELECT A TEMPLATE", style: TextStyle(fontWeight: FontWeight.bold)),
                ),
                const Divider(height: 1),
                Expanded(
                  child: ListView.builder(
                    itemCount: _templates.length,
                    itemBuilder: (context, index) {
                      final t = _templates[index];
                      final isSelected = _selectedTemplate != null && _selectedTemplate!['_id'] == t['_id'];
                      return InkWell(
                        onTap: () => _selectTemplate(t),
                        child: Container(
                          color: isSelected ? Colors.blue.withOpacity(0.1) : null,
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            children: [
                              // Mock Preview Icon
                              Container(
                                height: 120, width: double.infinity,
                                decoration: BoxDecoration(
                                    border: Border.all(color: isSelected ? Colors.blue : Colors.grey.shade300, width: isSelected ? 2 : 1),
                                    color: Colors.grey.shade100
                                ),
                                child: const Center(child: Icon(Icons.receipt_long, color: Colors.grey, size: 40)),
                              ),
                              const SizedBox(height: 8),
                              Text(t['templateName'] ?? 'Unnamed Template', style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            )
                : null,
          ),

          if (_showTemplates) const VerticalDivider(width: 1),

          // PREVIEW AREA (Center)
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Container(
                  width: 595, // A4 Width approx
                  height: 842, // A4 Height approx
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, spreadRadius: 2)],
                  ),
                  child: _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : _buildPreviewContent(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewContent() {
    if (_selectedTemplate == null) {
      return const Center(child: Text("Please select a template from the sidebar"));
    }

    // Render basic bill structure for preview
    return Stack(
      children: [
        // Watermark / Brand
        Positioned(
            top: 30, right: 30,
            child: Text("VERTICAL LIVING", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blue[800]))
        ),

        // Content
        Padding(
          padding: const EdgeInsets.all(50.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 60),
              // Template specific headers
              Text(_selectedTemplate!['templateName'] ?? "INVOICE", style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
              const SizedBox(height: 40),

              // Bill To Section (Updates with form input)
              const Text("BILL TO:", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
              const SizedBox(height: 5),
              Text(
                  _customerNameCtrl.text.isEmpty ? "[Customer Name]" : _customerNameCtrl.text,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500)
              ),

              const SizedBox(height: 40),
              // Mock Items Table
              Table(
                border: TableBorder(bottom: BorderSide(color: Colors.grey.shade300)),
                children: const [
                  TableRow(children: [
                    Padding(padding: EdgeInsets.all(8.0), child: Text("ITEM", style: TextStyle(fontWeight: FontWeight.bold))),
                    Padding(padding: EdgeInsets.all(8.0), child: Text("QTY", style: TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.center)),
                    Padding(padding: EdgeInsets.all(8.0), child: Text("PRICE", style: TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.right)),
                  ]),
                  TableRow(children: [
                    Padding(padding: EdgeInsets.all(8.0), child: Text("Item description example")),
                    Padding(padding: EdgeInsets.all(8.0), child: Text("1", textAlign: TextAlign.center)),
                    Padding(padding: EdgeInsets.all(8.0), child: Text("\$0.00", textAlign: TextAlign.right)),
                  ]),
                ],
              ),

              const Spacer(),
              // Footer
              Center(child: Text("Thank you for your business!", style: TextStyle(color: Colors.grey[600]))),
            ],
          ),
        )
      ],
    );
  }
}