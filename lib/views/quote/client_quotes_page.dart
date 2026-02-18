import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/services/quote/client_quote_apis.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/views/quote/client_quote_details_page.dart';

class ClientQuotesPage extends StatefulWidget {
  final String organizationId;

  const ClientQuotesPage({Key? key, required this.organizationId}) : super(key: key);

  @override
  _ClientQuotesPageState createState() => _ClientQuotesPageState();
}

class _ClientQuotesPageState extends State<ClientQuotesPage> {
  bool _isLoading = true;
  List<dynamic> _quotes = [];
  List<dynamic> _projects = [];
  String? _selectedProjectId;
  DateTime? _selectedDate;
  final _quoteNoController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchProjects();
    _fetchQuotes();
  }

  Future<void> _fetchProjects() async {
    final apiService = ApiService();
    final res = await apiService.getAllProjects(orgId: widget.organizationId);
    if (res.success && res.data != null) {
      setState(() {
        _projects = res.data!;
      });
    }
  }

  Future<void> _fetchQuotes() async {
    setState(() => _isLoading = true);
    try {
      final response = await ClientQuoteApis.getAllClientQuotes(
        widget.organizationId,
        projectId: _selectedProjectId,
        quoteNo: _quoteNoController.text,
        createdAt: _selectedDate != null ? DateFormat('yyyy-MM-dd').format(_selectedDate!) : null,
      );
      if (response['ok'] == true) {
        setState(() {
          _quotes = response['data'];
        });
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quotes for Clients'),
      ),
      body: Column(
        children: [
          _buildFilters(responsive),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _buildQuotesGrid(responsive),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters(ResponsiveHelper responsive) {
    return Padding(
      padding: EdgeInsets.all(responsive.getSpacing(16)),
      child: ExpansionTile(
        title: const Text("Filters"),
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _quoteNoController,
                  decoration: const InputDecoration(
                    labelText: 'Search by Quote No',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.search),
                onPressed: _fetchQuotes,
              ),
            ],
          ),
          SizedBox(height: responsive.getSpacing(16)),
          InkWell(
            onTap: () async {
              final date = await showDatePicker(
                context: context,
                initialDate: _selectedDate ?? DateTime.now(),
                firstDate: DateTime(2020),
                lastDate: DateTime.now(),
              );
              if (date != null) {
                setState(() => _selectedDate = date);
                _fetchQuotes();
              }
            },
            child: InputDecorator(
              decoration: const InputDecoration(
                labelText: 'Created Date',
                border: OutlineInputBorder(),
              ),
              child: Text(
                _selectedDate != null ? DateFormat('dd-MM-yyyy').format(_selectedDate!) : 'dd-mm-yyyy',
              ),
            ),
          ),
          SizedBox(height: responsive.getSpacing(16)),
          DropdownButtonFormField<String>(
            value: _selectedProjectId,
            decoration: const InputDecoration(
              labelText: 'Select Project',
              border: OutlineInputBorder(),
            ),
            items: _projects.map((project) {
              return DropdownMenuItem<String>(
                value: project['_id'],
                child: Text(project['projectName']),
              );
            }).toList(),
            onChanged: (value) {
              setState(() => _selectedProjectId = value);
              _fetchQuotes();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildQuotesGrid(ResponsiveHelper responsive) {
    return GridView.builder(
      padding: EdgeInsets.all(responsive.getSpacing(16)),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: responsive.isMobile ? 1 : (responsive.isTablet ? 2 : 4),
        crossAxisSpacing: responsive.getSpacing(16),
        mainAxisSpacing: responsive.getSpacing(16),
        childAspectRatio: responsive.isMobile ? 2.5 : 3.5,
      ),
      itemCount: _quotes.length,
      itemBuilder: (context, index) {
        final quote = _quotes[index];
        return _buildQuoteCard(quote, responsive);
      },
    );
  }

  Widget _buildQuoteCard(Map<String, dynamic> quote, ResponsiveHelper responsive) {
    final project = quote['projectId'];
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: Colors.blue),
      ),
      child: Padding(
        padding: EdgeInsets.all(responsive.getSpacing(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Project: ${project?['projectName'] ?? 'N/A'}',
              style: const TextStyle(fontWeight: FontWeight.bold),
              overflow: TextOverflow.ellipsis,
            ),
            Text('Quote No: ${quote['quoteNo'] ?? 'N/A'}'),
            Text('Created on: ${DateFormat('dd-MM-yyyy - hh:mm a').format(DateTime.parse(quote['createdAt']))}'),
            Text('Furnitures: ${quote['furnitures']?.length ?? 0}'),
            const Flexible(child: SizedBox()),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton(
                child: const Text('View'),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ClientQuoteDetailsPage(
                        organizationId: widget.organizationId,
                        quoteId: quote['_id'],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
