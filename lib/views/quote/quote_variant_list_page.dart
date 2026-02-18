import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/models/project.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/services/quote/quote_variant_apis.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/views/quote/quote_variant_details_page.dart';
import 'package:vertical_living/widgets/logout_widget.dart';

class QuoteVariantListPage extends StatefulWidget {
  final String organizationId;
  final UserRole userRole;

  const QuoteVariantListPage({
    Key? key,
    required this.organizationId,
    required this.userRole,
  }) : super(key: key);

  @override
  State<QuoteVariantListPage> createState() => _QuoteVariantListPageState();
}

class _QuoteVariantListPageState extends State<QuoteVariantListPage> {
  bool _isLoading = true;
  List<Map<String, dynamic>> _quotes = [];
  List<Map<String, dynamic>> _filteredQuotes = [];
  List<Map<String, dynamic>> projects = [];
  bool _isFilterCollapsed = true;

  final TextEditingController _searchController = TextEditingController();
  DateTime? _selectedDate;
  String? selectedProjectId;

  @override
  void initState() {
    super.initState();
    _fetchInitialData();
  }

  Future<void> _fetchInitialData() async {
    await Future.wait([_fetchQuotes(), _fetchProjects()]);
  }

  Future<void> _fetchProjects() async {
    setState(() => _isLoading = true);
    try {
      final response = await QuoteVariantApi.getProjects(widget.organizationId);
      if (response['ok'] == true && response['data'] != null) {
        projects = List<Map<String, dynamic>>.from(response['data']);
        if (projects.isNotEmpty) {
          selectedProjectId = projects.first['id']?.toString() ?? projects.first['_id']?.toString();
        } else {
          selectedProjectId = null;
        }
      } else {
        projects = [];
        selectedProjectId = null;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(response['message'] ?? "Failed to load projects")),
        );
      }
    } catch (e) {
      projects = [];
      selectedProjectId = null;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to load projects")),
      );
    }
    setState(() => _isLoading = false);
    if (selectedProjectId != null) _fetchQuotes();
  }

  Future<void> _fetchQuotes() async {
    setState(() => _isLoading = true);
    try {
      final response = await QuoteVariantApi.getAllQuotes(widget.organizationId);
      if (response['ok'] == true) {
        setState(() {
          _quotes = List<Map<String, dynamic>>.from(response['data']);
          _filteredQuotes = _quotes;
        });
      } else {
        ToastHelper.showError(response['message'] ?? 'Failed to load quotes');
      }
    } catch (e) {
      ToastHelper.showError(e.toString());
    }
    setState(() => _isLoading = false);
  }

  void _filterQuotes() {
    setState(() {
      _filteredQuotes = _quotes.where((quote) {
        final quoteNo = quote['quoteNo']?.toString().toLowerCase() ?? '';
        final search = _searchController.text.toLowerCase();
        final createdAt = DateTime.parse(quote['createdAt']);

        final matchesSearch = quoteNo.contains(search);
        final matchesDate = _selectedDate == null ||
            (createdAt.year == _selectedDate!.year &&
                createdAt.month == _selectedDate!.month &&
                createdAt.day == _selectedDate!.day);
        final matchesProject =
            selectedProjectId == null || quote['projectId']?['_id'] == selectedProjectId;

        return matchesSearch && matchesDate && matchesProject;
      }).toList();
    });
  }

  Future<void> _deleteQuote(String quoteId) async {
    try {
      final response = await QuoteVariantApi.deleteQuote(quoteId);
      if (response['ok'] == true) {
        ToastHelper.showSuccess('Quote deleted successfully');
        _fetchQuotes();
      } else {
        ToastHelper.showError(response['message'] ?? 'Failed to delete quote');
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
        title: const Text('Quote Variant Generator'),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _fetchInitialData,
          child: Column(
            children: [
              _buildFilterSection(responsive),
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : _filteredQuotes.isEmpty
                        ? const Center(child: Text('No quotes found.'))
                        : ListView.builder(
                            padding: EdgeInsets.all(responsive.getSpacing(16)),
                            itemCount: _filteredQuotes.length,
                            itemBuilder: (context, index) {
                              final quote = _filteredQuotes[index];
                              return _buildQuoteCard(responsive, quote);
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterSection(ResponsiveHelper responsive) {
    return Card(
      margin: EdgeInsets.all(8),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ExpansionPanelList(
        elevation: 0,
        expandedHeaderPadding: EdgeInsets.zero,
        expansionCallback: (int index, bool isExpanded) {
          setState(() {
            _isFilterCollapsed = !isExpanded;
          });
        },
        children: [
          ExpansionPanel(
            backgroundColor: Colors.transparent,
            headerBuilder: (BuildContext context, bool isExpanded) {
              return ListTile(
                leading: Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.teal.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.filter_list, color: Colors.teal, size: 20),
                ),
                title: Text('Filters', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.teal.shade700)),
              );
            },
            body: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.teal.withOpacity(0.05), Colors.cyan.withOpacity(0.02)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Padding(
                padding: EdgeInsets.all(responsive.getSpacing(16)),
                child: Column(
                  children: [
                    TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        labelText: 'Search by Quote No',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        prefixIcon: Icon(Icons.search, color: Colors.teal),
                        suffixIcon: IconButton(
                          icon: Icon(Icons.search, color: Colors.teal),
                          onPressed: _filterQuotes,
                        ),
                      ),
                      onSubmitted: (_) => _filterQuotes(),
                    ),
                    SizedBox(height: responsive.getSpacing(16)),
                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      value: selectedProjectId != null &&
                          projects.any((p) =>
                              (p['id']?.toString() ?? p['_id']?.toString()) == selectedProjectId)
                          ? selectedProjectId
                          : null,
                      items: projects.map<DropdownMenuItem<String>>((project) {
                        final id = project['id']?.toString() ?? project['_id']?.toString();
                        final name = project['projectName']?.toString() ??
                            project['name']?.toString() ??
                            'Unknown Project';
                        return DropdownMenuItem<String>(
                          value: id,
                          child: Text(name),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedProjectId = value;
                        });
                        if (value != null) _filterQuotes();
                      },
                      decoration: InputDecoration(
                        labelText: "Select Project",
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        prefixIcon: Icon(Icons.folder, color: Colors.teal),
                      ),
                    ),
                    SizedBox(height: responsive.getSpacing(16)),
                    Row(
                      children: [
                        Icon(Icons.calendar_today, color: Colors.teal, size: 20),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(_selectedDate == null
                              ? 'No date selected'
                              : 'Date: ${DateFormat.yMd().format(_selectedDate!)}',
                            style: TextStyle(color: Colors.teal.shade700)),
                        ),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.teal,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: _selectedDate ?? DateTime.now(),
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2101),
                            );
                            if (picked != null && picked != _selectedDate) {
                              setState(() => _selectedDate = picked);
                              _filterQuotes();
                            }
                          },
                          child: const Text('Select Date'),
                        )
                      ],
                    ),
                  ],
                ),
              ),
            ),
            isExpanded: !_isFilterCollapsed,
          ),
        ],
      ),
    );
  }

  Widget _buildQuoteCard(ResponsiveHelper responsive, Map<String, dynamic> quote) {
    final projectName = quote['projectId']?['projectName'] ?? 'N/A';
    final quoteNo = quote['quoteNo'] ?? 'N/A';
    final createdAt = DateTime.parse(quote['createdAt']);
    final furnitureCount = (quote['furnitures'] as List?)?.length ?? 0;

    return Card(
      margin: EdgeInsets.only(bottom: responsive.getSpacing(16)),
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      shadowColor: Colors.blue.withOpacity(0.3),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue.withOpacity(0.05), Colors.indigo.withOpacity(0.02)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.blue.withOpacity(0.1), width: 1),
        ),
        child: Padding(
          padding: EdgeInsets.all(responsive.getSpacing(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.description, color: Colors.blue, size: 20),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text('Project: $projectName', 
                      style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue.shade700, fontSize: 16)),
                  ),
                ],
              ),
              SizedBox(height: responsive.getSpacing(12)),
              _buildInfoRow(Icons.receipt, 'Quote No', quoteNo, Colors.green),
              SizedBox(height: responsive.getSpacing(8)),
              _buildInfoRow(Icons.calendar_today, 'Created on', DateFormat.yMd().add_jm().format(createdAt), Colors.orange),
              SizedBox(height: responsive.getSpacing(8)),
              _buildInfoRow(Icons.chair, 'Furnitures', furnitureCount.toString(), Colors.purple),
              SizedBox(height: responsive.getSpacing(16)),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ElevatedButton.icon(
                    icon: Icon(Icons.visibility, size: 16),
                    label: const Text('View'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      elevation: 4,
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => QuoteVariantDetailsPage(
                            organizationId: widget.organizationId,
                            quoteId: quote['_id'],
                          ),
                        ),
                      );
                    },
                  ),
                  SizedBox(width: responsive.getSpacing(8)),
                  ElevatedButton.icon(
                    icon: Icon(Icons.delete, size: 16),
                    label: const Text('Delete'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      elevation: 4,
                    ),
                    onPressed: () => _deleteQuote(quote['_id']),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 16),
        SizedBox(width: 8),
        Text('$label: ', style: TextStyle(color: Colors.grey.shade600, fontSize: 14)),
        Expanded(
          child: Text(value, style: TextStyle(fontWeight: FontWeight.w500, color:Colors.grey.shade700)),
        ),
      ],
    );
  }
}
