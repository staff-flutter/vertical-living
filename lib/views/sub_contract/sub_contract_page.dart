// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:vertical_living/services/sub_contract_service.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/views/sub_contract/create_sub_contract_page.dart';
// import 'package:vertical_living/views/sub_contract/sub_contract_details_page.dart';

// import '../../models/user_role.dart';

// class SubContractPage extends StatefulWidget {
//   final String organizationId;
//   final String userRole;

//   const SubContractPage({
//     Key? key,
//     required this.organizationId,
//     required this.userRole,
//   }) : super(key: key);

//   @override
//   _SubContractPageState createState() => _SubContractPageState();
// }

// class _SubContractPageState extends State<SubContractPage> {
//   Future<Map<String, dynamic>>? _subContractsFuture;

//   // Filter controllers and variables
//   final _searchController = TextEditingController();
//   final _workerNameController = TextEditingController();
//   String? _selectedStatus;
//   DateTime? _commencementFrom;
//   DateTime? _commencementTo;
//   RangeValues _labourCostRange = const RangeValues(0, 100000);
//   RangeValues _materialCostRange = const RangeValues(0, 100000);
//   RangeValues _totalCostRange = const RangeValues(0, 100000);

//   // Pagination
//   int _currentPage = 1;
//   final int _limit = 10;
//   bool _isLoadingMore = false;
//   final List<Map<String, dynamic>> _subContracts = [];
//   int _totalPages = 1;

//   final ScrollController _scrollController = ScrollController();
//   bool _isFiltersExpanded = false;

//   @override
//   void initState() {
//     super.initState();
//     _fetchSubContracts();
//     _scrollController.addListener(_onScroll);
//   }

//   void _onScroll() {
//     if (_scrollController.position.pixels >=
//             _scrollController.position.maxScrollExtent &&
//         !_isLoadingMore &&
//         _currentPage < _totalPages) {
//       _fetchSubContracts(loadMore: true);
//     }
//   }

//   void _fetchSubContracts({bool loadMore = false}) async {
//     if (loadMore) {
//       setState(() {
//         _isLoadingMore = true;
//         _currentPage++;
//       });
//     } else {
//       setState(() {
//         _currentPage = 1;
//         _subContracts.clear();
//       });
//     }

//     final future = SubContractService.getAllSubContracts(
//       organizationId: widget.organizationId,
//       page: _currentPage,
//       limit: _limit,
//       search: _searchController.text.isNotEmpty ? _searchController.text : null,
//       status: _selectedStatus,
//       // workerName: _workerNameController.text.isNotEmpty ? _workerNameController.text : null, // Corrected parameter name
//       dateOfCommencementFrom: _commencementFrom?.toIso8601String(),
//       dateOfCommencementTo: _commencementTo?.toIso8601String(),
//       labourCostMin: _labourCostRange.start,
//       labourCostMax: _labourCostRange.end,
//       materialCostMin: _materialCostRange.start,
//       materialCostMax: _materialCostRange.end,
//       totalCostMin: _totalCostRange.start,
//       totalCostMax: _totalCostRange.end,
//     );

//     if (!loadMore) {
//       setState(() {
//         _subContractsFuture = future;
//       });
//     }

//     try {
//       final result = await future;
//       if (result['ok'] == true) {
//         final data = result['data'];
//         final newSubContracts =
//             List<Map<String, dynamic>>.from(data['subContracts']);
//         setState(() {
//           _subContracts.addAll(newSubContracts);
//           _totalPages = data['pagination']['totalPages'] ?? 1;
//         });
//       }
//     } catch (e) {
//       // Error is handled by the FutureBuilder
//     } finally {
//       if (loadMore) {
//         setState(() {
//           _isLoadingMore = false;
//         });
//       }
//     }
//   }

//   void _resetFilters() {
//     setState(() {
//       _searchController.clear();
//       _workerNameController.clear();
//       _selectedStatus = null;
//       _commencementFrom = null;
//       _commencementTo = null;
//       _labourCostRange = const RangeValues(0, 100000);
//       _materialCostRange = const RangeValues(0, 100000);
//       _totalCostRange = const RangeValues(0, 100000);
//       _fetchSubContracts();
//     });
//   }

//   @override
//   void dispose() {
//     _searchController.dispose();
//     _workerNameController.dispose();
//     _scrollController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final responsive = ResponsiveHelper(context);
//     bool isMobile = responsive.isMobile;

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Sub Contracts'),
//         actions: [
//           Padding(
//             padding: const EdgeInsets.only(right: 16.0),
//             child: ElevatedButton.icon(
//               icon: const Icon(Icons.add),
//               label: const Text('Create'),
//               onPressed: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                     builder: (context) => CreateSubContractPage(
//                       organizationId: widget.organizationId,
//                       userRole: widget.userRole,
//                     ),
//                   ),
//                 ).then((value) {
//                   if (value == true) {
//                     _fetchSubContracts();
//                   }
//                 });
//               },
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.blue,
//                 foregroundColor: Colors.white,
//               ),
//             ),
//           ),
//         ],
//       ),
//       body: SafeArea(
//         child: Column(
//           children: [
//             _buildCollapsibleFilters(responsive),
//             Expanded(
//               child: FutureBuilder<Map<String, dynamic>>(
//                 future: _subContractsFuture,
//                 builder: (context, snapshot) {
//                   if (snapshot.connectionState == ConnectionState.waiting &&
//                       _subContracts.isEmpty) {
//                     return const Center(child: CircularProgressIndicator());
//                   } else if (snapshot.hasError) {
//                     return Center(
//                         child: Text('Error: ${snapshot.error.toString()}'));
//                   } else if (_subContracts.isEmpty) {
//                     return const Center(child: Text('No sub-contracts found.'));
//                   }

//                   return ListView.builder(
//                     controller: _scrollController,
//                     padding: const EdgeInsets.all(16),
//                     itemCount: _subContracts.length + (_isLoadingMore ? 1 : 0),
//                     itemBuilder: (context, index) {
//                       if (index == _subContracts.length) {
//                         return const Center(child: CircularProgressIndicator());
//                       }
//                       final subContract = _subContracts[index];
//                       return _SubContractCard(
//                         subContract: subContract,
//                         onTap: () {
//                           Navigator.push(
//                             context,
//                             MaterialPageRoute(
//                               builder: (context) => SubContractDetailsPage(
//                                 subContractId: subContract['_id'],
//                               ),
//                             ),
//                           ).then((value) {
//                             if (value == true) {
//                               _fetchSubContracts();
//                             }
//                           });
//                         },
//                         onDelete: () async {
//                           final confirm = await showDialog<bool>(
//                             context: context,
//                             builder: (context) => AlertDialog(
//                               title: const Text('Delete Sub Contract?'),
//                               content: const Text(
//                                   'Are you sure you want to delete this sub contract?'),
//                               actions: [
//                                 TextButton(
//                                   onPressed: () =>
//                                       Navigator.of(context).pop(false),
//                                   child: const Text('Cancel'),
//                                 ),
//                                 TextButton(
//                                   onPressed: () =>
//                                       Navigator.of(context).pop(true),
//                                   child: const Text('Delete'),
//                                 ),
//                               ],
//                             ),
//                           );
//                           if (confirm == true) {
//                             final res = await SubContractService.deleteSubContract(
//                                 subContract['_id']);
//                             if (res['ok'] == true) {
//                               _fetchSubContracts();
//                             } else {
//                               ScaffoldMessenger.of(context).showSnackBar(
//                                 SnackBar(
//                                   content: Text(
//                                       res['message'] ?? 'Failed to delete'),
//                                 ),
//                               );
//                             }
//                           }
//                         },
//                       );
//                     },
//                   );
//                 },
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildCollapsibleFilters(ResponsiveHelper responsive) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         boxShadow: [
//           BoxShadow(
//             color: Colors.grey.withOpacity(0.1),
//             blurRadius: 4,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Column(
//         children: [
//           InkWell(
//             onTap: () => setState(() => _isFiltersExpanded = !_isFiltersExpanded),
//             child: Container(
//               padding: const EdgeInsets.all(16),
//               child: Row(
//                 children: [
//                   const Icon(Icons.filter_list),
//                   const SizedBox(width: 8),
//                   const Text('Filters', style: TextStyle(fontWeight: FontWeight.w600)),
//                   const Spacer(),
//                   TextButton(
//                     onPressed: _resetFilters,
//                     child: const Text('Clear All'),
//                   ),
//                   Icon(_isFiltersExpanded ? Icons.expand_less : Icons.expand_more),
//                 ],
//               ),
//             ),
//           ),
//           if (_isFiltersExpanded)
//             Container(
//               padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
//               child: Column(
//                 children: [
//                   Row(
//                     children: [
//                       Expanded(
//                         child: TextField(
//                           controller: _searchController,
//                           decoration: const InputDecoration(
//                             hintText: 'Work name, worker name...',
//                             border: OutlineInputBorder(),
//                             isDense: true,
//                             prefixIcon: Icon(Icons.search),
//                           ),
//                           onSubmitted: (_) => _fetchSubContracts(),
//                         ),
//                       ),
//                       const SizedBox(width: 12),
//                       SizedBox(
//                         width: 120,
//                         child: DropdownButtonFormField<String>(
//                           value: _selectedStatus,
//                           decoration: const InputDecoration(
//                             labelText: 'Status',
//                             border: OutlineInputBorder(),
//                             isDense: true,
//                           ),
//                           items: ['pending', 'accepted', 'rejected']
//                               .map((status) => DropdownMenuItem(
//                                   value: status, child: Text(status)))
//                               .toList(),
//                           onChanged: (value) {
//                             setState(() => _selectedStatus = value);
//                             _fetchSubContracts();
//                           },
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 12),
//                   TextField(
//                     controller: _workerNameController,
//                     decoration: const InputDecoration(
//                       hintText: 'Filter by worker name...',
//                       labelText: 'Worker Name',
//                       border: OutlineInputBorder(),
//                       isDense: true,
//                     ),
//                     onSubmitted: (_) => _fetchSubContracts(),
//                   ),
//                   const SizedBox(height: 12),
//                   Row(
//                     children: [
//                       Expanded(
//                         child: InkWell(
//                           onTap: () async {
//                             final pickedDate = await showDatePicker(
//                               context: context,
//                               initialDate: _commencementFrom ?? DateTime.now(),
//                               firstDate: DateTime(2000),
//                               lastDate: DateTime(2101),
//                             );
//                             if (pickedDate != null) {
//                               setState(() => _commencementFrom = pickedDate);
//                               _fetchSubContracts();
//                             }
//                           },
//                           child: InputDecorator(
//                             decoration: const InputDecoration(
//                               labelText: 'From Date',
//                               border: OutlineInputBorder(),
//                               isDense: true,
//                             ),
//                             child: Text(
//                               _commencementFrom != null
//                                   ? DateFormat('dd-MM-yyyy').format(_commencementFrom!)
//                                   : 'Select date',
//                             ),
//                           ),
//                         ),
//                       ),
//                       const SizedBox(width: 12),
//                       Expanded(
//                         child: InkWell(
//                           onTap: () async {
//                             final pickedDate = await showDatePicker(
//                                 context: context,
//                                 initialDate: _commencementTo ?? DateTime.now(),
//                                 firstDate: DateTime(2000),
//                                 lastDate: DateTime(2101),
//                             );
//                             if (pickedDate != null) {
//                               setState(() => _commencementTo = pickedDate);
//                               _fetchSubContracts();
//                             }
//                           },
//                           child: InputDecorator(
//                             decoration: const InputDecoration(
//                               labelText: 'To Date',
//                               border: OutlineInputBorder(),
//                               isDense: true,
//                             ),
//                             child: Text(
//                               _commencementTo != null
//                                   ? DateFormat('dd-MM-yyyy').format(_commencementTo!)
//                                   : 'Select date',
//                             ),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 12),
//                   Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       const Text('Labour Cost Range', style: TextStyle(fontWeight: FontWeight.w500)),
//                       RangeSlider(
//                         values: _labourCostRange,
//                         min: 0,
//                         max: 100000,
//                         divisions: 100,
//                         labels: RangeLabels(
//                           '₹${_labourCostRange.start.round()}',
//                           '₹${_labourCostRange.end.round()}',
//                         ),
//                         onChanged: (values) => setState(() => _labourCostRange = values),
//                         onChangeEnd: (_) => _fetchSubContracts(),
//                       ),
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           Text('Min: ₹${_labourCostRange.start.round()}'),
//                           Text('Max: ₹${_labourCostRange.end.round()}'),
//                         ],
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 12),
//                   Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       const Text('Material Cost Range', style: TextStyle(fontWeight: FontWeight.w500)),
//                       RangeSlider(
//                         values: _materialCostRange,
//                         min: 0,
//                         max: 100000,
//                         divisions: 100,
//                         labels: RangeLabels(
//                           '₹${_materialCostRange.start.round()}',
//                           '₹${_materialCostRange.end.round()}',
//                         ),
//                         onChanged: (values) => setState(() => _materialCostRange = values),
//                         onChangeEnd: (_) => _fetchSubContracts(),
//                       ),
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           Text('Min: ₹${_materialCostRange.start.round()}'),
//                           Text('Max: ₹${_materialCostRange.end.round()}'),
//                         ],
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 12),
//                   Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       const Text('Total Cost Range', style: TextStyle(fontWeight: FontWeight.w500)),
//                       RangeSlider(
//                         values: _totalCostRange,
//                         min: 0,
//                         max: 100000,
//                         divisions: 100,
//                         labels: RangeLabels(
//                           '₹${_totalCostRange.start.round()}',
//                           '₹${_totalCostRange.end.round()}',
//                         ),
//                         onChanged: (values) => setState(() => _totalCostRange = values),
//                         onChangeEnd: (_) => _fetchSubContracts(),
//                       ),
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           Text('Min: ₹${_totalCostRange.start.round()}'),
//                           Text('Max: ₹${_totalCostRange.end.round()}'),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//         ],
//       ),
//     );
//   }

//   Widget _buildFilterDrawer(ResponsiveHelper responsive) {
//     return Drawer(
//       elevation: 0,
//       child: SingleChildScrollView(
//         child: Padding(
//           padding: const EdgeInsets.all(16.0),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   const Text('Filters',
//                       style:
//                           TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//                   TextButton(
//                     onPressed: _resetFilters,
//                     child: const Text('Clear All'),
//                   )
//                 ],
//               ),
//               const SizedBox(height: 16),
//               _buildFilterSection(
//                 title: 'Search',
//                 child: TextField(
//                   controller: _searchController,
//                   decoration: const InputDecoration(
//                     hintText: 'Work name, worker name...',
//                     border: OutlineInputBorder(),
//                     isDense: true,
//                   ),
//                   onSubmitted: (_) => _fetchSubContracts(),
//                 ),
//               ),
//               _buildFilterSection(
//                 title: 'Status',
//                 child: DropdownButtonFormField<String>(
//                   value: _selectedStatus,
//                   decoration: const InputDecoration(
//                     border: OutlineInputBorder(),
//                     isDense: true,
//                   ),
//                   items: ['pending', 'accepted', 'rejected']
//                       .map((status) => DropdownMenuItem(
//                           value: status, child: Text(status)))
//                       .toList(),
//                   onChanged: (value) {
//                     setState(() => _selectedStatus = value);
//                     _fetchSubContracts();
//                   },
//                 ),
//               ),
//               _buildFilterSection(
//                 title: 'Worker Name',
//                 child: TextField(
//                   controller: _workerNameController,
//                   decoration: const InputDecoration(
//                     hintText: 'Filter by worker name...',
//                     border: OutlineInputBorder(),
//                     isDense: true,
//                   ),
//                   onSubmitted: (_) => _fetchSubContracts(),
//                 ),
//               ),
//               _buildFilterSection(
//                 title: 'Commencement From',
//                 child: _buildDatePicker((date) {
//                   setState(() => _commencementFrom = date);
//                   _fetchSubContracts();
//                 }, _commencementFrom),
//               ),
//               _buildFilterSection(
//                 title: 'Commencement To',
//                 child: _buildDatePicker((date) {
//                   setState(() => _commencementTo = date);
//                   _fetchSubContracts();
//                 }, _commencementTo),
//               ),
//               _buildFilterSection(
//                   title: 'Labour Cost Range',
//                   child: _buildRangeSlider(_labourCostRange, (values) {
//                     setState(() => _labourCostRange = values);
//                   }, () => _fetchSubContracts())),
//               _buildFilterSection(
//                   title: 'Material Cost Range',
//                   child: _buildRangeSlider(_materialCostRange, (values) {
//                     setState(() => _materialCostRange = values);
//                   }, () => _fetchSubContracts())),
//               _buildFilterSection(
//                   title: 'Total Cost Range',
//                   child: _buildRangeSlider(_totalCostRange, (values) {
//                     setState(() => _totalCostRange = values);
//                   }, () => _fetchSubContracts())),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildFilterSection({required String title, required Widget child}) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8.0),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
//           const SizedBox(height: 8),
//           child,
//         ],
//       ),
//     );
//   }

//   Widget _buildDatePicker(Function(DateTime) onDateChanged, DateTime? initialDate) {
//     return InkWell(
//       onTap: () async {
//         final pickedDate = await showDatePicker(
//           context: context,
//           initialDate: initialDate ?? DateTime.now(),
//           firstDate: DateTime(2000),
//           lastDate: DateTime(2101),
//         );
//         if (pickedDate != null) {
//           onDateChanged(pickedDate);
//         }
//       },
//       child: InputDecorator(
//         decoration: const InputDecoration(
//             border: OutlineInputBorder(), isDense: true),
//         child: Text(initialDate != null
//             ? DateFormat('dd-MM-yyyy').format(initialDate)
//             : 'dd-mm-yyyy'),
//       ),
//     );
//   }

//   Widget _buildRangeSlider(RangeValues values,
//       Function(RangeValues) onChanged, VoidCallback onChangeEnd) {
//     return Column(
//       children: [
//         RangeSlider(
//           values: values,
//           min: 0,
//           max: 100000,
//           divisions: 100,
//           labels: RangeLabels(
//             '₹${values.start.round()}',
//             '₹${values.end.round()}',
//           ),
//           onChanged: onChanged,
//           onChangeEnd: (_) => onChangeEnd(),
//         ),
//         Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             Text('Min: ₹${values.start.round()}'),
//             Text('Max: ₹${values.end.round()}'),
//           ],
//         )
//       ],
//     );
//   }
// }

// class _SubContractCard extends StatelessWidget {
//   final Map<String, dynamic> subContract;
//   final VoidCallback onTap;
//   final VoidCallback onDelete;

//   const _SubContractCard({
//     Key? key,
//     required this.subContract,
//     required this.onTap,
//     required this.onDelete,
//   }) : super(key: key);

//   String _formatDate(String? dateString) {
//     if (dateString == null) return 'N/A';
//     try {
//       final date = DateTime.parse(dateString);
//       return DateFormat('dd MMM yyyy').format(date);
//     } catch (e) {
//       return 'N/A';
//     }
//   }

//   Color _getStatusColor(String? status) {
//     switch (status?.toLowerCase()) {
//       case 'accepted':
//         return Colors.green;
//       case 'rejected':
//         return Colors.red;
//       case 'pending':
//       default:
//         return Colors.orange;
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final status = subContract['status'] ?? 'pending';

//     return GestureDetector(
//       onTap: onTap,
//       child: Card(
//         margin: const EdgeInsets.only(bottom: 16),
//         elevation: 2,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//         child: Padding(
//           padding: const EdgeInsets.all(16.0),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Row(
//                     children: [
//                       Text('#${subContract['_id'].substring(subContract['_id'].length - 6)}',
//                           style: const TextStyle(fontWeight: FontWeight.bold)),
//                       const SizedBox(width: 8),
//                       Container(
//                         padding: const EdgeInsets.symmetric(
//                             horizontal: 8, vertical: 4),
//                         decoration: BoxDecoration(
//                           color: _getStatusColor(status).withOpacity(0.2),
//                           borderRadius: BorderRadius.circular(4),
//                         ),
//                         child: Text(
//                           status.toUpperCase(),
//                           style: TextStyle(
//                               color: _getStatusColor(status),
//                               fontWeight: FontWeight.bold,
//                               fontSize: 12),
//                         ),
//                       ),
//                     ],
//                   ),
//                   IconButton(
//                     icon: const Icon(Icons.delete, color: Colors.red),
//                     onPressed: onDelete,
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 16),
//               Text(
//                 subContract['workName'] ?? 'Unnamed Work',
//                 style:
//                     const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//               ),
//               const SizedBox(height: 8),
//               Text(
//                 'Worker: ${subContract['workerName'] ?? 'N/A'}',
//                 style: const TextStyle(fontSize: 14, color: Colors.grey),
//               ),
//               const SizedBox(height: 16),
//               const Divider(),
//               const SizedBox(height: 16),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   _buildInfoColumn(Icons.calendar_today, 'Start',
//                       _formatDate(subContract['dateOfCommencement'])),
//                   _buildInfoColumn(Icons.calendar_today, 'End',
//                       _formatDate(subContract['dateOfCompletion'])),
//                 ],
//               ),
//               const SizedBox(height: 16),
//               _buildCostRow('Labour Cost:',
//                   '₹${subContract['labourCost']?.toString() ?? '0'}'),
//               const SizedBox(height: 8),
//               _buildCostRow('Material Cost:',
//                   '₹${subContract['materialCost']?.toString() ?? '0'}'),
//               const Divider(height: 20),
//               _buildCostRow('Total Cost:',
//                   '₹${subContract['totalCost']?.toString() ?? '0'}',
//                   isTotal: true),
//               const SizedBox(height: 16),
//               Row(
//                 children: [
//                   const Icon(Icons.image, size: 16, color: Colors.grey),
//                   const SizedBox(width: 4),
//                   Text('Before: ${subContract['filesBeforeWork']?.length ?? 0} files'),
//                   const SizedBox(width: 16),
//                   const Icon(Icons.image, size: 16, color: Colors.grey),
//                   const SizedBox(width: 4),
//                   Text('After: ${subContract['filesAfterWork']?.length ?? 0} files'),
//                 ],
//               )
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildInfoColumn(IconData icon, String label, String value) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           children: [
//             Icon(icon, size: 14, color: Colors.grey),
//             const SizedBox(width: 4),
//             Text(label,
//                 style: const TextStyle(color: Colors.grey, fontSize: 12)),
//           ],
//         ),
//         const SizedBox(height: 4),
//         Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
//       ],
//     );
//   }

//   Widget _buildCostRow(String label, String value, {bool isTotal = false}) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Text(label,
//             style: TextStyle(
//                 fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
//                 color: Colors.grey[700])),
//         Text(value,
//             style: TextStyle(
//                 fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
//                 color: Colors.black)),
//       ],
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/services/sub_contract_service.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/views/sub_contract/create_sub_contract_page.dart';
import 'package:vertical_living/views/sub_contract/sub_contract_details_page.dart';
import 'package:vertical_living/theme/app_colors.dart';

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

  final _searchController = TextEditingController();
  final _workerNameController = TextEditingController();
  String? _selectedStatus;
  DateTime? _commencementFrom;
  DateTime? _commencementTo;
  RangeValues _labourCostRange = const RangeValues(0, 100000);
  RangeValues _materialCostRange = const RangeValues(0, 100000);
  RangeValues _totalCostRange = const RangeValues(0, 100000);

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
        final newSubContracts = List<Map<String, dynamic>>.from(
          data['subContracts'],
        );
        setState(() {
          _subContracts.addAll(newSubContracts);
          _totalPages = data['pagination']['totalPages'] ?? 1;
        });
      }
    } catch (e) {
      // handled by FutureBuilder
    } finally {
      if (loadMore) {
        setState(() => _isLoadingMore = false);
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

  bool get _hasActiveFilters =>
      _selectedStatus != null ||
      _commencementFrom != null ||
      _commencementTo != null ||
      _searchController.text.isNotEmpty ||
      _workerNameController.text.isNotEmpty;

  @override
  void dispose() {
    _searchController.dispose();
    _workerNameController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Determine list body state outside builder for sliver use
    final isLoading = _subContracts.isEmpty && (_subContractsFuture != null);

    return Scaffold(
      backgroundColor: AppColors.bgItem,
      appBar: _buildAppBar(),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.accentBlue,
          onRefresh: () async => _fetchSubContracts(),
          child: FutureBuilder<Map<String, dynamic>>(
            future: _subContractsFuture,
            builder: (context, snapshot) {
              // Build the list items (or state widgets) as slivers
              Widget listSliver;

              if (snapshot.connectionState == ConnectionState.waiting &&
                  _subContracts.isEmpty) {
                listSliver = const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: CircularProgressIndicator(
                      color: AppColors.accentBlue,
                    ),
                  ),
                );
              } else if (snapshot.hasError && _subContracts.isEmpty) {
                listSliver = SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Text(
                      'Error: ${snapshot.error}',
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        color: AppColors.textSecond,
                      ),
                    ),
                  ),
                );
              } else if (_subContracts.isEmpty) {
                listSliver = SliverFillRemaining(
                  hasScrollBody: false,
                  child: _buildEmpty(),
                );
              } else {
                listSliver = SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        if (index == _subContracts.length) {
                          return const Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(
                              child: CircularProgressIndicator(
                                color: AppColors.accentBlue,
                              ),
                            ),
                          );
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
                              if (value == true) _fetchSubContracts();
                            });
                          },
                          onDelete: () async {
                            final confirm = await _showDeleteDialog(context);
                            if (confirm == true) {
                              final res =
                                  await SubContractService.deleteSubContract(
                                    subContract['_id'],
                                  );
                              if (res['ok'] == true) {
                                _fetchSubContracts();
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      res['message'] ?? 'Failed to delete',
                                      style: const TextStyle(
                                        fontFamily: 'Poppins',
                                      ),
                                    ),
                                  ),
                                );
                              }
                            }
                          },
                        );
                      },
                      childCount:
                          _subContracts.length + (_isLoadingMore ? 1 : 0),
                    ),
                  ),
                );
              }

              return CustomScrollView(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  // Filters always sit at the top and grow freely
                  SliverToBoxAdapter(child: _buildCollapsibleFilters()),
                  // Contract list (or loading/empty state)
                  listSliver,
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.bgItem,
      elevation: 0,
      titleSpacing: 0,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Sub Contracts',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  gradient: AppColors.gradient,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 5),
              ShaderMask(
                shaderCallback: (b) => AppColors.gradient.createShader(b),
                child: const Text(
                  'Manage contractor agreements',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 10,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CreateSubContractPage(
                    organizationId: widget.organizationId,
                    userRole: widget.userRole,
                  ),
                ),
              ).then((value) {
                if (value == true) _fetchSubContracts();
              });
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accentBlue.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.add, color: Colors.white, size: 16),
                  SizedBox(width: 4),
                  Text(
                    'Create',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(top: 60),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ShaderMask(
              shaderCallback: (b) => AppColors.gradient.createShader(b),
              child: const Icon(
                Icons.assignment_outlined,
                size: 52,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'No sub-contracts found',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Try changing filters or create a new contract',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<bool?> _showDeleteDialog(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(20),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.delete_outline,
                  color: Colors.red,
                  size: 26,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Delete Sub Contract?',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Are you sure you want to delete this sub contract?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  color: AppColors.textSecond,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        side: BorderSide(
                          color: AppColors.borderColor.withOpacity(0.3),
                        ),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          color: AppColors.textSecond,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Delete',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCollapsibleFilters() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () =>
                setState(() => _isFiltersExpanded = !_isFiltersExpanded),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      gradient: AppColors.gradient,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: const Icon(
                      Icons.filter_list,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'Filters',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  if (_hasActiveFilters)
                    GestureDetector(
                      onTap: _resetFilters,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'Clear',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 11,
                            color: Colors.red,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(width: 8),
                  Icon(
                    _isFiltersExpanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: AppColors.textSecond,
                  ),
                ],
              ),
            ),
          ),
          if (_isFiltersExpanded) ...[
            const Divider(height: 1, color: Color(0xFFEEEEEE)),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Search
                  _filterLabel('Search'),
                  const SizedBox(height: 6),
                  _styledTextField(
                    controller: _searchController,
                    hint: 'Work name, worker name...',
                    prefixIcon: Icons.search,
                    onSubmitted: (_) => _fetchSubContracts(),
                  ),
                  const SizedBox(height: 12),

                  // Worker Name
                  _filterLabel('Worker Name'),
                  const SizedBox(height: 6),
                  _styledTextField(
                    controller: _workerNameController,
                    hint: 'Filter by worker name...',
                    prefixIcon: Icons.person_outline,
                    onSubmitted: (_) => _fetchSubContracts(),
                  ),
                  const SizedBox(height: 12),

                  // Status
                  _filterLabel('Status'),
                  const SizedBox(height: 6),
                  _styledDropdown<String>(
                    value: _selectedStatus,
                    hint: 'All Status',
                    items: [
                      const DropdownMenuItem(
                        value: null,
                        child: Text('All Status'),
                      ),
                      ...['pending', 'accepted', 'rejected'].map(
                        (s) => DropdownMenuItem(
                          value: s,
                          child: Text(
                            s[0].toUpperCase() + s.substring(1),
                            style: const TextStyle(fontFamily: 'Poppins'),
                          ),
                        ),
                      ),
                    ],
                    onChanged: (value) {
                      setState(() => _selectedStatus = value);
                      _fetchSubContracts();
                    },
                  ),
                  const SizedBox(height: 12),

                  // Date range
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _filterLabel('From Date'),
                            const SizedBox(height: 6),
                            _styledDatePicker(
                              date: _commencementFrom,
                              hint: 'Select date',
                              onTap: () async {
                                final picked = await showDatePicker(
                                  context: context,
                                  initialDate:
                                      _commencementFrom ?? DateTime.now(),
                                  firstDate: DateTime(2000),
                                  lastDate: DateTime(2101),
                                );
                                if (picked != null) {
                                  setState(() => _commencementFrom = picked);
                                  _fetchSubContracts();
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _filterLabel('To Date'),
                            const SizedBox(height: 6),
                            _styledDatePicker(
                              date: _commencementTo,
                              hint: 'Select date',
                              onTap: () async {
                                final picked = await showDatePicker(
                                  context: context,
                                  initialDate:
                                      _commencementTo ?? DateTime.now(),
                                  firstDate: DateTime(2000),
                                  lastDate: DateTime(2101),
                                );
                                if (picked != null) {
                                  setState(() => _commencementTo = picked);
                                  _fetchSubContracts();
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Labour Cost Range
                  _filterLabel('Labour Cost Range'),
                  _buildRangeSlider(
                    values: _labourCostRange,
                    onChanged: (v) => setState(() => _labourCostRange = v),
                    onChangeEnd: (_) => _fetchSubContracts(),
                  ),
                  const SizedBox(height: 4),

                  // Material Cost Range
                  _filterLabel('Material Cost Range'),
                  _buildRangeSlider(
                    values: _materialCostRange,
                    onChanged: (v) => setState(() => _materialCostRange = v),
                    onChangeEnd: (_) => _fetchSubContracts(),
                  ),
                  const SizedBox(height: 4),

                  // Total Cost Range
                  _filterLabel('Total Cost Range'),
                  _buildRangeSlider(
                    values: _totalCostRange,
                    onChanged: (v) => setState(() => _totalCostRange = v),
                    onChangeEnd: (_) => _fetchSubContracts(),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _filterLabel(String text) => Text(
    text,
    style: const TextStyle(
      fontFamily: 'Poppins',
      fontSize: 11,
      fontWeight: FontWeight.w600,
      color: AppColors.textMuted,
      letterSpacing: 0.4,
    ),
  );

  Widget _styledTextField({
    required TextEditingController controller,
    required String hint,
    required IconData prefixIcon,
    required Function(String) onSubmitted,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgItem,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
      ),
      child: TextField(
        controller: controller,
        style: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 13,
          color: AppColors.textPrimary,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 13,
            color: AppColors.textMuted,
          ),
          prefixIcon: Icon(prefixIcon, size: 16, color: AppColors.textMuted),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
          isDense: true,
        ),
        onSubmitted: onSubmitted,
      ),
    );
  }

  Widget _styledDropdown<T>({
    required T? value,
    required String hint,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.bgItem,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          hint: Text(
            hint,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13,
              color: AppColors.textMuted,
            ),
          ),
          dropdownColor: AppColors.bgCard,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: AppColors.textSecond,
          ),
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 13,
            color: AppColors.textPrimary,
          ),
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _styledDatePicker({
    required DateTime? date,
    required String hint,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.bgItem,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            ShaderMask(
              shaderCallback: (b) => AppColors.gradient.createShader(b),
              child: const Icon(
                Icons.calendar_today_outlined,
                size: 15,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                date != null ? DateFormat('dd MMM yyyy').format(date) : hint,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  color: date == null
                      ? AppColors.textMuted
                      : AppColors.textPrimary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRangeSlider({
    required RangeValues values,
    required ValueChanged<RangeValues> onChanged,
    required ValueChanged<RangeValues> onChangeEnd,
  }) {
    return Column(
      children: [
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: AppColors.accentBlue,
            inactiveTrackColor: AppColors.accentBlue.withOpacity(0.15),
            thumbColor: AppColors.accentBlue,
            overlayColor: AppColors.accentBlue.withOpacity(0.1),
            valueIndicatorColor: AppColors.accentBlue,
            valueIndicatorTextStyle: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 11,
              color: Colors.white,
            ),
          ),
          child: RangeSlider(
            values: values,
            min: 0,
            max: 100000,
            divisions: 100,
            labels: RangeLabels(
              '₹${values.start.round()}',
              '₹${values.end.round()}',
            ),
            onChanged: onChanged,
            onChangeEnd: onChangeEnd,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '₹${values.start.round()}',
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11,
                  color: AppColors.textMuted,
                ),
              ),
              Text(
                '₹${values.end.round()}',
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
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
      return DateFormat('dd MMM yyyy').format(DateTime.parse(dateString));
    } catch (e) {
      return 'N/A';
    }
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'accepted':
        return const Color(0xFF10B981);
      case 'rejected':
        return Colors.red;
      case 'pending':
      default:
        return const Color(0xFFF59E0B);
    }
  }

  IconData _getStatusIcon(String? status) {
    switch (status?.toLowerCase()) {
      case 'accepted':
        return Icons.check_circle_outline;
      case 'rejected':
        return Icons.cancel_outlined;
      case 'pending':
      default:
        return Icons.hourglass_empty_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = subContract['status'] ?? 'pending';
    final statusColor = _getStatusColor(status);
    final id = subContract['_id'] as String;
    final shortId = id.length >= 6 ? id.substring(id.length - 6) : id;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top row: ID + Status + Delete
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.accentBlue.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '#$shortId'.toUpperCase(),
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w700,
                          fontSize: 11,
                          letterSpacing: 0.4,
                          color: AppColors.accentBlue,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _getStatusIcon(status),
                            size: 12,
                            color: statusColor,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            status[0].toUpperCase() + status.substring(1),
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: statusColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: onDelete,
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.delete_outline,
                          size: 15,
                          color: Colors.red,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Work name
                Text(
                  subContract['workName'] ?? 'Unnamed Work',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.person_outline,
                      size: 13,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        subContract['workerName'] ?? 'N/A',
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 12,
                          color: AppColors.textSecond,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),
                const Divider(height: 1, color: Color(0xFFEEEEEE)),
                const SizedBox(height: 10),

                // Dates
                Row(
                  children: [
                    Expanded(
                      child: _buildDateInfo(
                        'Start',
                        _formatDate(subContract['dateOfCommencement']),
                        const Color(0xFF10B981),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildDateInfo(
                        'End',
                        _formatDate(subContract['dateOfCompletion']),
                        Colors.red,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),
                const Divider(height: 1, color: Color(0xFFEEEEEE)),
                const SizedBox(height: 10),

                // Costs
                _buildCostRow(
                  'Labour Cost',
                  '₹${subContract['labourCost']?.toString() ?? '0'}',
                  false,
                ),
                const SizedBox(height: 4),
                _buildCostRow(
                  'Material Cost',
                  '₹${subContract['materialCost']?.toString() ?? '0'}',
                  false,
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.accentBlue.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total Cost',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      ShaderMask(
                        shaderCallback: (b) =>
                            AppColors.gradient.createShader(b),
                        child: Text(
                          '₹${subContract['totalCost']?.toString() ?? '0'}',
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),
                const Divider(height: 1, color: Color(0xFFEEEEEE)),
                const SizedBox(height: 8),

                // Bottom row: files + view
                Row(
                  children: [
                    _buildFileChip(
                      Icons.photo_library_outlined,
                      'Before: ${subContract['filesBeforeWork']?.length ?? 0}',
                    ),
                    const SizedBox(width: 8),
                    _buildFileChip(
                      Icons.photo_camera_outlined,
                      'After: ${subContract['filesAfterWork']?.length ?? 0}',
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: onTap,
                      child: Row(
                        children: [
                          ShaderMask(
                            shaderCallback: (b) =>
                                AppColors.gradient.createShader(b),
                            child: const Icon(
                              Icons.visibility_outlined,
                              size: 15,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 5),
                          ShaderMask(
                            shaderCallback: (b) =>
                                AppColors.gradient.createShader(b),
                            child: const Text(
                              'View Details',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDateInfo(String label, String value, Color dotColor) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 3),
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 10,
                color: AppColors.textMuted,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              value,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCostRow(String label, String value, bool isTotal) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 12,
            color: AppColors.textSecond,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildFileChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.bgItem,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AppColors.textMuted),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 10,
              color: AppColors.textSecond,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
