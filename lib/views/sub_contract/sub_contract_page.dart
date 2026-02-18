import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/services/sub_contract_service.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/views/sub_contract/create_sub_contract_page.dart';
import 'package:vertical_living/views/sub_contract/sub_contract_details_page.dart';

import '../../models/user_role.dart';

class SubContractPage extends StatefulWidget {
  final String organizationId;
  final String userRole;

  const SubContractPage({
    Key? key,
    required this.organizationId,
    required this.userRole,
  }) : super(key: key);

  @override
  _SubContractPageState createState() => _SubContractPageState();
}

class _SubContractPageState extends State<SubContractPage> {
  Future<Map<String, dynamic>>? _subContractsFuture;

  // Filter controllers and variables
  final _searchController = TextEditingController();
  final _workerNameController = TextEditingController();
  String? _selectedStatus;
  DateTime? _commencementFrom;
  DateTime? _commencementTo;
  RangeValues _labourCostRange = const RangeValues(0, 100000);
  RangeValues _materialCostRange = const RangeValues(0, 100000);
  RangeValues _totalCostRange = const RangeValues(0, 100000);

  // Pagination
  int _currentPage = 1;
  final int _limit = 10;
  bool _isLoadingMore = false;
  final List<Map<String, dynamic>> _subContracts = [];
  int _totalPages = 1;

  final ScrollController _scrollController = ScrollController();
  bool _isFiltersExpanded = false;

  @override
  void initState() {
    super.initState();
    _fetchSubContracts();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent &&
        !_isLoadingMore &&
        _currentPage < _totalPages) {
      _fetchSubContracts(loadMore: true);
    }
  }

  void _fetchSubContracts({bool loadMore = false}) async {
    if (loadMore) {
      setState(() {
        _isLoadingMore = true;
        _currentPage++;
      });
    } else {
      setState(() {
        _currentPage = 1;
        _subContracts.clear();
      });
    }

    final future = SubContractService.getAllSubContracts(
      organizationId: widget.organizationId,
      page: _currentPage,
      limit: _limit,
      search: _searchController.text.isNotEmpty ? _searchController.text : null,
      status: _selectedStatus,
      // workerName: _workerNameController.text.isNotEmpty ? _workerNameController.text : null, // Corrected parameter name
      dateOfCommencementFrom: _commencementFrom?.toIso8601String(),
      dateOfCommencementTo: _commencementTo?.toIso8601String(),
      labourCostMin: _labourCostRange.start,
      labourCostMax: _labourCostRange.end,
      materialCostMin: _materialCostRange.start,
      materialCostMax: _materialCostRange.end,
      totalCostMin: _totalCostRange.start,
      totalCostMax: _totalCostRange.end,
    );

    if (!loadMore) {
      setState(() {
        _subContractsFuture = future;
      });
    }

    try {
      final result = await future;
      if (result['ok'] == true) {
        final data = result['data'];
        final newSubContracts =
            List<Map<String, dynamic>>.from(data['subContracts']);
        setState(() {
          _subContracts.addAll(newSubContracts);
          _totalPages = data['pagination']['totalPages'] ?? 1;
        });
      }
    } catch (e) {
      // Error is handled by the FutureBuilder
    } finally {
      if (loadMore) {
        setState(() {
          _isLoadingMore = false;
        });
      }
    }
  }

  void _resetFilters() {
    setState(() {
      _searchController.clear();
      _workerNameController.clear();
      _selectedStatus = null;
      _commencementFrom = null;
      _commencementTo = null;
      _labourCostRange = const RangeValues(0, 100000);
      _materialCostRange = const RangeValues(0, 100000);
      _totalCostRange = const RangeValues(0, 100000);
      _fetchSubContracts();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _workerNameController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    bool isMobile = responsive.isMobile;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sub Contracts'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: ElevatedButton.icon(
              icon: const Icon(Icons.add),
              label: const Text('Create'),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CreateSubContractPage(
                      organizationId: widget.organizationId,
                      userRole: widget.userRole,
                    ),
                  ),
                ).then((value) {
                  if (value == true) {
                    _fetchSubContracts();
                  }
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildCollapsibleFilters(responsive),
            Expanded(
              child: FutureBuilder<Map<String, dynamic>>(
                future: _subContractsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting &&
                      _subContracts.isEmpty) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return Center(
                        child: Text('Error: ${snapshot.error.toString()}'));
                  } else if (_subContracts.isEmpty) {
                    return const Center(child: Text('No sub-contracts found.'));
                  }

                  return ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: _subContracts.length + (_isLoadingMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == _subContracts.length) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final subContract = _subContracts[index];
                      return _SubContractCard(
                        subContract: subContract,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => SubContractDetailsPage(
                                subContractId: subContract['_id'],
                              ),
                            ),
                          ).then((value) {
                            if (value == true) {
                              _fetchSubContracts();
                            }
                          });
                        },
                        onDelete: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Delete Sub Contract?'),
                              content: const Text(
                                  'Are you sure you want to delete this sub contract?'),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.of(context).pop(false),
                                  child: const Text('Cancel'),
                                ),
                                TextButton(
                                  onPressed: () =>
                                      Navigator.of(context).pop(true),
                                  child: const Text('Delete'),
                                ),
                              ],
                            ),
                          );
                          if (confirm == true) {
                            final res = await SubContractService.deleteSubContract(
                                subContract['_id']);
                            if (res['ok'] == true) {
                              _fetchSubContracts();
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                      res['message'] ?? 'Failed to delete'),
                                ),
                              );
                            }
                          }
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCollapsibleFilters(ResponsiveHelper responsive) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _isFiltersExpanded = !_isFiltersExpanded),
            child: Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.filter_list),
                  const SizedBox(width: 8),
                  const Text('Filters', style: TextStyle(fontWeight: FontWeight.w600)),
                  const Spacer(),
                  TextButton(
                    onPressed: _resetFilters,
                    child: const Text('Clear All'),
                  ),
                  Icon(_isFiltersExpanded ? Icons.expand_less : Icons.expand_more),
                ],
              ),
            ),
          ),
          if (_isFiltersExpanded)
            Container(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          decoration: const InputDecoration(
                            hintText: 'Work name, worker name...',
                            border: OutlineInputBorder(),
                            isDense: true,
                            prefixIcon: Icon(Icons.search),
                          ),
                          onSubmitted: (_) => _fetchSubContracts(),
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 120,
                        child: DropdownButtonFormField<String>(
                          value: _selectedStatus,
                          decoration: const InputDecoration(
                            labelText: 'Status',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                          items: ['pending', 'accepted', 'rejected']
                              .map((status) => DropdownMenuItem(
                                  value: status, child: Text(status)))
                              .toList(),
                          onChanged: (value) {
                            setState(() => _selectedStatus = value);
                            _fetchSubContracts();
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _workerNameController,
                    decoration: const InputDecoration(
                      hintText: 'Filter by worker name...',
                      labelText: 'Worker Name',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onSubmitted: (_) => _fetchSubContracts(),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () async {
                            final pickedDate = await showDatePicker(
                              context: context,
                              initialDate: _commencementFrom ?? DateTime.now(),
                              firstDate: DateTime(2000),
                              lastDate: DateTime(2101),
                            );
                            if (pickedDate != null) {
                              setState(() => _commencementFrom = pickedDate);
                              _fetchSubContracts();
                            }
                          },
                          child: InputDecorator(
                            decoration: const InputDecoration(
                              labelText: 'From Date',
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                            child: Text(
                              _commencementFrom != null
                                  ? DateFormat('dd-MM-yyyy').format(_commencementFrom!)
                                  : 'Select date',
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: InkWell(
                          onTap: () async {
                            final pickedDate = await showDatePicker(
                                context: context,
                                initialDate: _commencementTo ?? DateTime.now(),
                                firstDate: DateTime(2000),
                                lastDate: DateTime(2101),
                            );
                            if (pickedDate != null) {
                              setState(() => _commencementTo = pickedDate);
                              _fetchSubContracts();
                            }
                          },
                          child: InputDecorator(
                            decoration: const InputDecoration(
                              labelText: 'To Date',
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                            child: Text(
                              _commencementTo != null
                                  ? DateFormat('dd-MM-yyyy').format(_commencementTo!)
                                  : 'Select date',
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Labour Cost Range', style: TextStyle(fontWeight: FontWeight.w500)),
                      RangeSlider(
                        values: _labourCostRange,
                        min: 0,
                        max: 100000,
                        divisions: 100,
                        labels: RangeLabels(
                          '₹${_labourCostRange.start.round()}',
                          '₹${_labourCostRange.end.round()}',
                        ),
                        onChanged: (values) => setState(() => _labourCostRange = values),
                        onChangeEnd: (_) => _fetchSubContracts(),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Min: ₹${_labourCostRange.start.round()}'),
                          Text('Max: ₹${_labourCostRange.end.round()}'),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Material Cost Range', style: TextStyle(fontWeight: FontWeight.w500)),
                      RangeSlider(
                        values: _materialCostRange,
                        min: 0,
                        max: 100000,
                        divisions: 100,
                        labels: RangeLabels(
                          '₹${_materialCostRange.start.round()}',
                          '₹${_materialCostRange.end.round()}',
                        ),
                        onChanged: (values) => setState(() => _materialCostRange = values),
                        onChangeEnd: (_) => _fetchSubContracts(),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Min: ₹${_materialCostRange.start.round()}'),
                          Text('Max: ₹${_materialCostRange.end.round()}'),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Total Cost Range', style: TextStyle(fontWeight: FontWeight.w500)),
                      RangeSlider(
                        values: _totalCostRange,
                        min: 0,
                        max: 100000,
                        divisions: 100,
                        labels: RangeLabels(
                          '₹${_totalCostRange.start.round()}',
                          '₹${_totalCostRange.end.round()}',
                        ),
                        onChanged: (values) => setState(() => _totalCostRange = values),
                        onChangeEnd: (_) => _fetchSubContracts(),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Min: ₹${_totalCostRange.start.round()}'),
                          Text('Max: ₹${_totalCostRange.end.round()}'),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFilterDrawer(ResponsiveHelper responsive) {
    return Drawer(
      elevation: 0,
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Filters',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  TextButton(
                    onPressed: _resetFilters,
                    child: const Text('Clear All'),
                  )
                ],
              ),
              const SizedBox(height: 16),
              _buildFilterSection(
                title: 'Search',
                child: TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    hintText: 'Work name, worker name...',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  onSubmitted: (_) => _fetchSubContracts(),
                ),
              ),
              _buildFilterSection(
                title: 'Status',
                child: DropdownButtonFormField<String>(
                  value: _selectedStatus,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: ['pending', 'accepted', 'rejected']
                      .map((status) => DropdownMenuItem(
                          value: status, child: Text(status)))
                      .toList(),
                  onChanged: (value) {
                    setState(() => _selectedStatus = value);
                    _fetchSubContracts();
                  },
                ),
              ),
              _buildFilterSection(
                title: 'Worker Name',
                child: TextField(
                  controller: _workerNameController,
                  decoration: const InputDecoration(
                    hintText: 'Filter by worker name...',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  onSubmitted: (_) => _fetchSubContracts(),
                ),
              ),
              _buildFilterSection(
                title: 'Commencement From',
                child: _buildDatePicker((date) {
                  setState(() => _commencementFrom = date);
                  _fetchSubContracts();
                }, _commencementFrom),
              ),
              _buildFilterSection(
                title: 'Commencement To',
                child: _buildDatePicker((date) {
                  setState(() => _commencementTo = date);
                  _fetchSubContracts();
                }, _commencementTo),
              ),
              _buildFilterSection(
                  title: 'Labour Cost Range',
                  child: _buildRangeSlider(_labourCostRange, (values) {
                    setState(() => _labourCostRange = values);
                  }, () => _fetchSubContracts())),
              _buildFilterSection(
                  title: 'Material Cost Range',
                  child: _buildRangeSlider(_materialCostRange, (values) {
                    setState(() => _materialCostRange = values);
                  }, () => _fetchSubContracts())),
              _buildFilterSection(
                  title: 'Total Cost Range',
                  child: _buildRangeSlider(_totalCostRange, (values) {
                    setState(() => _totalCostRange = values);
                  }, () => _fetchSubContracts())),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterSection({required String title, required Widget child}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }

  Widget _buildDatePicker(Function(DateTime) onDateChanged, DateTime? initialDate) {
    return InkWell(
      onTap: () async {
        final pickedDate = await showDatePicker(
          context: context,
          initialDate: initialDate ?? DateTime.now(),
          firstDate: DateTime(2000),
          lastDate: DateTime(2101),
        );
        if (pickedDate != null) {
          onDateChanged(pickedDate);
        }
      },
      child: InputDecorator(
        decoration: const InputDecoration(
            border: OutlineInputBorder(), isDense: true),
        child: Text(initialDate != null
            ? DateFormat('dd-MM-yyyy').format(initialDate)
            : 'dd-mm-yyyy'),
      ),
    );
  }

  Widget _buildRangeSlider(RangeValues values,
      Function(RangeValues) onChanged, VoidCallback onChangeEnd) {
    return Column(
      children: [
        RangeSlider(
          values: values,
          min: 0,
          max: 100000,
          divisions: 100,
          labels: RangeLabels(
            '₹${values.start.round()}',
            '₹${values.end.round()}',
          ),
          onChanged: onChanged,
          onChangeEnd: (_) => onChangeEnd(),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Min: ₹${values.start.round()}'),
            Text('Max: ₹${values.end.round()}'),
          ],
        )
      ],
    );
  }
}

class _SubContractCard extends StatelessWidget {
  final Map<String, dynamic> subContract;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _SubContractCard({
    Key? key,
    required this.subContract,
    required this.onTap,
    required this.onDelete,
  }) : super(key: key);

  String _formatDate(String? dateString) {
    if (dateString == null) return 'N/A';
    try {
      final date = DateTime.parse(dateString);
      return DateFormat('dd MMM yyyy').format(date);
    } catch (e) {
      return 'N/A';
    }
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'accepted':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      case 'pending':
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = subContract['status'] ?? 'pending';

    return GestureDetector(
      onTap: onTap,
      child: Card(
        margin: const EdgeInsets.only(bottom: 16),
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text('#${subContract['_id'].substring(subContract['_id'].length - 6)}',
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _getStatusColor(status).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          status.toUpperCase(),
                          style: TextStyle(
                              color: _getStatusColor(status),
                              fontWeight: FontWeight.bold,
                              fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: onDelete,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                subContract['workName'] ?? 'Unnamed Work',
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Worker: ${subContract['workerName'] ?? 'N/A'}',
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildInfoColumn(Icons.calendar_today, 'Start',
                      _formatDate(subContract['dateOfCommencement'])),
                  _buildInfoColumn(Icons.calendar_today, 'End',
                      _formatDate(subContract['dateOfCompletion'])),
                ],
              ),
              const SizedBox(height: 16),
              _buildCostRow('Labour Cost:',
                  '₹${subContract['labourCost']?.toString() ?? '0'}'),
              const SizedBox(height: 8),
              _buildCostRow('Material Cost:',
                  '₹${subContract['materialCost']?.toString() ?? '0'}'),
              const Divider(height: 20),
              _buildCostRow('Total Cost:',
                  '₹${subContract['totalCost']?.toString() ?? '0'}',
                  isTotal: true),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Icon(Icons.image, size: 16, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text('Before: ${subContract['filesBeforeWork']?.length ?? 0} files'),
                  const SizedBox(width: 16),
                  const Icon(Icons.image, size: 16, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text('After: ${subContract['filesAfterWork']?.length ?? 0} files'),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoColumn(IconData icon, String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: Colors.grey),
            const SizedBox(width: 4),
            Text(label,
                style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildCostRow(String label, String value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: TextStyle(
                fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
                color: Colors.grey[700])),
        Text(value,
            style: TextStyle(
                fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
                color: Colors.black)),
      ],
    );
  }
}
