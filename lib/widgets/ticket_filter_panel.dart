import 'package:flutter/material.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';

class TicketFilterPanel extends StatefulWidget {
  final String organizationId;
  final Function(Map<String, dynamic>) onFiltersChanged;
  
  const TicketFilterPanel({
    super.key,
    required this.organizationId,
    required this.onFiltersChanged,
  });

  @override
  State<TicketFilterPanel> createState() => _TicketFilterPanelState();
}

class _TicketFilterPanelState extends State<TicketFilterPanel> {
  bool _isExpanded = false;
  String _searchQuery = '';
  String? _selectedProjectId;
  bool _myTickets = false;
  bool _unresolvedTasks = false;
  List<Map<String, dynamic>> _projects = [];
  bool _loadingProjects = true;

  @override
  void initState() {
    super.initState();
    _loadProjects();
  }

  Future<void> _loadProjects() async {
    try {
      final apiService = ApiService();
      final response = await apiService.getProjects(widget.organizationId);
      if (response.success && response.data != null) {
        setState(() {
          _projects = List<Map<String, dynamic>>.from(response.data!);
          _loadingProjects = false;
        });
      } else {
        setState(() => _loadingProjects = false);
      }
    } catch (e) {
      print('Error loading projects: $e');
      setState(() => _loadingProjects = false);
    }
  }

  void _applyFilters() {
    final filters = {
      'search': _searchQuery,
      'projectId': _selectedProjectId,
      'myTickets': _myTickets,
      'unresolvedTasks': _unresolvedTasks,
    };
    widget.onFiltersChanged(filters);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          // Filter Header
          InkWell(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            child: Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.filter_list, color: Colors.blue, size: 24),
                  const SizedBox(width: 8),
                  Text(
                    'Filters',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    _isExpanded ? Icons.expand_less : Icons.expand_more,
                    color: Colors.grey,
                  ),
                ],
              ),
            ),
          ),
          
          // Collapsible Content
          if (_isExpanded) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Search Input
                  const Text('Search', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  TextField(
                    decoration: const InputDecoration(
                      hintText: 'description, projects, staff...',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(4.0)),
                        borderSide: BorderSide(color: Colors.grey),
                      ),
                      contentPadding: EdgeInsets.symmetric(vertical: 0, horizontal: 10),
                    ),
                    onChanged: (value) {
                      setState(() => _searchQuery = value);
                      _applyFilters();
                    },
                  ),
                  const SizedBox(height: 20),

                  // Project Dropdown
                  const Text('Select Project', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  _loadingProjects
                      ? const LinearProgressIndicator()
                      : Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10.0),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade400),
                            borderRadius: BorderRadius.circular(4.0),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              isExpanded: true,
                              value: _selectedProjectId,
                              icon: const Icon(Icons.arrow_drop_down),
                              style: const TextStyle(color: Colors.black, fontSize: 16),
                              items: [
                                const DropdownMenuItem<String>(
                                  value: null,
                                  child: Text('All Projects'),
                                ),
                                ..._projects.map<DropdownMenuItem<String>>((project) {
                                  return DropdownMenuItem<String>(
                                    value: project['_id'],
                                    child: Text(project['projectName'] ?? 'Unknown Project'),
                                  );
                                }).toList(),
                              ],
                              onChanged: (String? newValue) {
                                setState(() => _selectedProjectId = newValue);
                                _applyFilters();
                              },
                            ),
                          ),
                        ),
                  const SizedBox(height: 20),

                  // Checkbox Filters
                  Row(
                    children: [
                      Checkbox(
                        value: _myTickets,
                        onChanged: (bool? newValue) {
                          setState(() => _myTickets = newValue ?? false);
                          _applyFilters();
                        },
                        activeColor: Colors.blue,
                      ),
                      const Text('My Tickets', style: TextStyle(color: Colors.blue)),
                    ],
                  ),

                  Row(
                    children: [
                      Checkbox(
                        value: _unresolvedTasks,
                        onChanged: (bool? newValue) {
                          setState(() => _unresolvedTasks = newValue ?? false);
                          _applyFilters();
                        },
                        activeColor: Colors.blue,
                      ),
                      const Text('Unresolved Tasks', style: TextStyle(color: Colors.blue)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}