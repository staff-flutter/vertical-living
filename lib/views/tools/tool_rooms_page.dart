// import 'package:flutter/material.dart';
// import 'package:vertical_living/models/organization.dart';
// import 'package:vertical_living/models/user_role.dart';
// import 'package:vertical_living/services/tools/tool_room_service.dart';
// import 'package:vertical_living/services/tools/tool_otp_service.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'package:vertical_living/views/tools/tool_placeholder_screens.dart'
//     hide CreateToolRoomPage;
// import 'package:vertical_living/views/tools/add_tool_room_page.dart';
// import 'package:vertical_living/views/tools/tool_room_details_page.dart';

// class ToolRoomsPage extends StatefulWidget {
//   final Organization organization;
//   final UserRole userRole;

//   const ToolRoomsPage({
//     Key? key,
//     required this.organization,
//     required this.userRole,
//   }) : super(key: key);

//   @override
//   State<ToolRoomsPage> createState() => _ToolRoomsPageState();
// }

// class _ToolRoomsPageState extends State<ToolRoomsPage> {
//   List<Map<String, dynamic>> _toolRooms = [];
//   List<Map<String, dynamic>> _filteredToolRooms = [];
//   bool _isLoading = true;
//   bool _isFiltersExpanded = false;

//   // Filter controllers
//   final _searchController = TextEditingController();
//   final _locationController = TextEditingController();
//   String _selectedStatus = 'All';

//   @override
//   void initState() {
//     super.initState();
//     _loadToolRooms();
//     _searchController.addListener(_applyFilters);
//     _locationController.addListener(_applyFilters);
//   }

//   @override
//   void dispose() {
//     _searchController.dispose();
//     _locationController.dispose();
//     super.dispose();
//   }

//   Future<void> _loadToolRooms() async {
//     setState(() => _isLoading = true);
//     try {
//       final response = await ToolOtpService.getAllToolRooms(
//         widget.organization.id,
//       );
//       if (response['ok'] == true) {
//         setState(() {
//           _toolRooms = List<Map<String, dynamic>>.from(response['data'] ?? []);
//           _filteredToolRooms = _toolRooms;
//         });
//       } else {
//         ToastHelper.showError(
//           response['message'] ?? 'Failed to load tool rooms',
//         );
//       }
//     } catch (e) {
//       ToastHelper.showError('Failed to load tool rooms');
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }

//   void _applyFilters() {
//     final searchQuery = _searchController.text.toLowerCase();
//     final locationQuery = _locationController.text.toLowerCase();

//     setState(() {
//       _filteredToolRooms = _toolRooms.where((room) {
//         final name = (room['toolRoomName'] ?? '').toLowerCase();
//         final location = (room['location'] ?? '').toLowerCase();
//         final isActive = room['isActive'] ?? true;

//         bool matchesSearch = name.contains(searchQuery);
//         bool matchesLocation = location.contains(locationQuery);
//         bool matchesStatus =
//             _selectedStatus == 'All' ||
//             (_selectedStatus == 'Active' && isActive) ||
//             (_selectedStatus == 'Inactive' && !isActive);

//         return matchesSearch && matchesLocation && matchesStatus;
//       }).toList();
//     });
//   }

//   Future<void> _deleteToolRoom(String id) async {
//     final confirmed = await showDialog<bool>(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Delete Tool Room'),
//         content: const Text('Are you sure you want to delete this tool room?'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context, false),
//             child: const Text('Cancel'),
//           ),
//           ElevatedButton(
//             onPressed: () => Navigator.pop(context, true),
//             style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
//             child: const Text('Delete'),
//           ),
//         ],
//       ),
//     );

//     if (confirmed == true) {
//       try {
//         final response = await ToolRoomService.deleteToolRoom(id);
//         if (response['ok'] == true) {
//           ToastHelper.showSuccess('Tool room deleted successfully');
//           _loadToolRooms();
//         } else {
//           ToastHelper.showError(
//             response['message'] ?? 'Failed to delete tool room',
//           );
//         }
//       } catch (e) {
//         ToastHelper.showError('Failed to delete tool room');
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final r = ResponsiveHelper(context);

//     return SafeArea(
//       child: Scaffold(
//         backgroundColor: const Color(0xFFF8FAFC),
//         appBar: AppBar(
//           title: Text(
//             'Tool Rooms',
//             style: TextStyle(
//               fontSize: r.getFontSize(18),
//               fontWeight: FontWeight.w600,
//               color: Colors.white,
//             ),
//           ),
//           backgroundColor: const Color(0xFF3B82F6),
//           elevation: 0,
//           iconTheme: const IconThemeData(color: Colors.white),
//           actions: [
//             IconButton(
//               onPressed: () => Navigator.push(
//                 context,
//                 MaterialPageRoute(
//                   builder: (context) => CreateToolRoomPage(
//                     organization: widget.organization,
//                     userRole: widget.userRole,
//                   ),
//                 ),
//               ).then((_) => _loadToolRooms()),
//               icon: const Icon(Icons.add),
//             ),
//           ],
//         ),
//         body: _isLoading
//             ? const Center(child: CircularProgressIndicator())
//             : Column(
//                 children: [
//                   _buildFiltersSection(r),
//                   Expanded(child: _buildToolRoomsTable(r)),
//                 ],
//               ),
//         floatingActionButton: FloatingActionButton(
//           onPressed: () => Navigator.push(
//             context,
//             MaterialPageRoute(
//               builder: (context) => CreateToolRoomPage(
//                 organization: widget.organization,
//                 userRole: widget.userRole,
//               ),
//             ),
//           ).then((_) => _loadToolRooms()),
//           backgroundColor: const Color(0xFF3B82F6),
//           child: const Icon(Icons.add, color: Colors.white),
//         ),
//       ),
//     );
//   }

//   Widget _buildFiltersSection(ResponsiveHelper r) {
//     return Container(
//       margin: r.getPagePadding(),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 10,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Column(
//         children: [
//           InkWell(
//             onTap: () {
//               setState(() {
//                 _isFiltersExpanded = !_isFiltersExpanded;
//               });
//             },
//             child: Container(
//               padding: r.getCardPadding(),
//               child: Row(
//                 children: [
//                   const Icon(Icons.filter_list, color: Color(0xFF3B82F6)),
//                   SizedBox(width: r.getSpacing(8)),
//                   Text(
//                     'Filters',
//                     style: TextStyle(
//                       fontSize: r.getFontSize(16),
//                       fontWeight: FontWeight.w600,
//                       color: const Color(0xFF1F2937),
//                     ),
//                   ),
//                   const Spacer(),
//                   Icon(
//                     _isFiltersExpanded ? Icons.expand_less : Icons.expand_more,
//                     color: const Color(0xFF6B7280),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           if (_isFiltersExpanded) ...[
//             const Divider(height: 1),
//             Padding(
//               padding: r.getCardPadding(),
//               child: Column(
//                 children: [
//                   Row(
//                     children: [
//                       Expanded(
//                         child: TextField(
//                           controller: _searchController,
//                           decoration: InputDecoration(
//                             labelText: 'Search Room',
//                             hintText: 'Enter room name...',
//                             prefixIcon: const Icon(Icons.search),
//                             border: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(8),
//                             ),
//                           ),
//                         ),
//                       ),
//                       SizedBox(width: r.getSpacing(16)),
//                       Expanded(
//                         child: TextField(
//                           controller: _locationController,
//                           decoration: InputDecoration(
//                             labelText: 'Physical Location',
//                             hintText: 'Enter location...',
//                             prefixIcon: const Icon(Icons.location_on),
//                             border: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(8),
//                             ),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                   SizedBox(height: r.getSpacing(16)),
//                   Row(
//                     children: [
//                       Expanded(
//                         child: DropdownButtonFormField<String>(
//                           value: _selectedStatus,
//                           decoration: InputDecoration(
//                             labelText: 'Operational Status',
//                             border: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(8),
//                             ),
//                           ),
//                           items: ['All', 'Active', 'Inactive']
//                               .map(
//                                 (status) => DropdownMenuItem(
//                                   value: status,
//                                   child: Text(status),
//                                 ),
//                               )
//                               .toList(),
//                           onChanged: (value) {
//                             setState(() {
//                               _selectedStatus = value!;
//                             });
//                             _applyFilters();
//                           },
//                         ),
//                       ),
//                       SizedBox(width: r.getSpacing(16)),
//                       ElevatedButton(
//                         onPressed: () {
//                           _searchController.clear();
//                           _locationController.clear();
//                           setState(() {
//                             _selectedStatus = 'All';
//                           });
//                           _applyFilters();
//                         },
//                         child: const Text('Clear'),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ],
//       ),
//     );
//   }

//   Widget _buildToolRoomsTable(ResponsiveHelper r) {
//     if (_filteredToolRooms.isEmpty) {
//       return Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(Icons.store_outlined, size: 64, color: Colors.grey[400]),
//             SizedBox(height: r.getSpacing(16)),
//             Text(
//               'No tool rooms found',
//               style: TextStyle(
//                 fontSize: r.getFontSize(16),
//                 color: Colors.grey[600],
//               ),
//             ),
//           ],
//         ),
//       );
//     }

//     return Container(
//       margin: r.getPagePadding(),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 10,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: SingleChildScrollView(
//         scrollDirection: Axis.horizontal,
//         child: DataTable(
//           columns: const [
//             DataColumn(label: Text('S.NO')),
//             DataColumn(label: Text('Room Name/ID')),
//             DataColumn(label: Text('Location')),
//             DataColumn(label: Text('In-Charge')),
//             DataColumn(label: Text('Timings')),
//             DataColumn(label: Text('Status')),
//             DataColumn(label: Text('Action')),
//           ],
//           rows: _filteredToolRooms.asMap().entries.map((entry) {
//             final index = entry.key;
//             final room = entry.value;

//             return DataRow(
//               cells: [
//                 DataCell(Text('${index + 1}')),
//                 DataCell(
//                   InkWell(
//                     onTap: () async {
//                       await Navigator.push(
//                         context,
//                         MaterialPageRoute(
//                           builder: (context) =>
//                               ToolRoomDetailsPage(toolRoomId: room['_id']),
//                         ),
//                       );
//                       _loadToolRooms();
//                     },
//                     child: Text(
//                       room['toolRoomName'] ?? '',
//                       style: const TextStyle(
//                         color: Color(0xFF3B82F6),
//                         decoration: TextDecoration.underline,
//                       ),
//                     ),
//                   ),
//                 ),
//                 DataCell(Text(room['location'] ?? 'N/A')),
//                 DataCell(Text(room['inchargeUser']?['staffName'] ?? 'N/A')),
//                 DataCell(
//                   Text(
//                     '${room['allowedIssueFrom'] ?? ''} - ${room['allowedIssueTo'] ?? ''}',
//                   ),
//                 ),
//                 DataCell(
//                   Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 8,
//                       vertical: 4,
//                     ),
//                     decoration: BoxDecoration(
//                       color: (room['isActive'] ?? true)
//                           ? const Color(0xFF10B981).withOpacity(0.1)
//                           : const Color(0xFFEF4444).withOpacity(0.1),
//                       borderRadius: BorderRadius.circular(4),
//                     ),
//                     child: Text(
//                       (room['isActive'] ?? true) ? 'Active' : 'Inactive',
//                       style: TextStyle(
//                         color: (room['isActive'] ?? true)
//                             ? const Color(0xFF10B981)
//                             : const Color(0xFFEF4444),
//                         fontSize: 12,
//                       ),
//                     ),
//                   ),
//                 ),
//                 DataCell(
//                   IconButton(
//                     onPressed: () => _deleteToolRoom(room['_id']),
//                     icon: const Icon(Icons.delete, color: Colors.red),
//                   ),
//                 ),
//               ],
//             );
//           }).toList(),
//         ),
//       ),
//     );
//   }
// }
// import 'package:flutter/material.dart';
// import 'package:vertical_living/models/organization.dart';
// import 'package:vertical_living/models/user_role.dart';
// import 'package:vertical_living/services/tools/tool_room_service.dart';
// import 'package:vertical_living/services/tools/tool_otp_service.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'package:vertical_living/theme/app_colors.dart';
// import 'package:vertical_living/views/tools/tool_placeholder_screens.dart'
//     hide CreateToolRoomPage;
// import 'package:vertical_living/views/tools/add_tool_room_page.dart';
// import 'package:vertical_living/views/tools/tool_room_details_page.dart';

// class ToolRoomsPage extends StatefulWidget {
//   final Organization organization;
//   final UserRole userRole;

//   const ToolRoomsPage({
//     Key? key,
//     required this.organization,
//     required this.userRole,
//   }) : super(key: key);

//   @override
//   State<ToolRoomsPage> createState() => _ToolRoomsPageState();
// }

// class _ToolRoomsPageState extends State<ToolRoomsPage> {
//   List<Map<String, dynamic>> _toolRooms = [];
//   List<Map<String, dynamic>> _filteredToolRooms = [];
//   bool _isLoading = true;
//   bool _isFiltersExpanded = false;

//   final _searchController = TextEditingController();
//   final _locationController = TextEditingController();
//   String _selectedStatus = 'All';

//   @override
//   void initState() {
//     super.initState();
//     _loadToolRooms();
//     _searchController.addListener(_applyFilters);
//     _locationController.addListener(_applyFilters);
//   }

//   @override
//   void dispose() {
//     _searchController.dispose();
//     _locationController.dispose();
//     super.dispose();
//   }

//   Future<void> _loadToolRooms() async {
//     setState(() => _isLoading = true);
//     try {
//       final response = await ToolOtpService.getAllToolRooms(
//         widget.organization.id,
//       );
//       if (response['ok'] == true) {
//         setState(() {
//           _toolRooms = List<Map<String, dynamic>>.from(response['data'] ?? []);
//           _filteredToolRooms = _toolRooms;
//         });
//       } else {
//         ToastHelper.showError(
//           response['message'] ?? 'Failed to load tool rooms',
//         );
//       }
//     } catch (e) {
//       ToastHelper.showError('Failed to load tool rooms');
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }

//   void _applyFilters() {
//     final searchQuery = _searchController.text.toLowerCase();
//     final locationQuery = _locationController.text.toLowerCase();
//     setState(() {
//       _filteredToolRooms = _toolRooms.where((room) {
//         final name = (room['toolRoomName'] ?? '').toLowerCase();
//         final location = (room['location'] ?? '').toLowerCase();
//         final isActive = room['isActive'] ?? true;
//         final matchesSearch = name.contains(searchQuery);
//         final matchesLocation = location.contains(locationQuery);
//         final matchesStatus =
//             _selectedStatus == 'All' ||
//             (_selectedStatus == 'Active' && isActive) ||
//             (_selectedStatus == 'Inactive' && !isActive);
//         return matchesSearch && matchesLocation && matchesStatus;
//       }).toList();
//     });
//   }

//   /// Extract incharge name from the populated inchargeUser object
//   /// API returns: inchargeUser: { staffName: "Staff2", role: "staff", ... }
//   String _extractInchargeName(dynamic inchargeRaw) {
//     if (inchargeRaw == null) return 'N/A';
//     if (inchargeRaw is Map) {
//       return inchargeRaw['staffName']?.toString() ??
//           inchargeRaw['name']?.toString() ??
//           inchargeRaw['empName']?.toString() ??
//           'N/A';
//     }
//     return 'N/A';
//   }

//   Future<void> _deleteToolRoom(String id) async {
//     final confirmed = await showDialog<bool>(
//       context: context,
//       builder: (ctx) => Dialog(
//         backgroundColor: Colors.transparent,
//         insetPadding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
//         child: Container(
//           decoration: BoxDecoration(
//             color: AppColors.bgCard,
//             borderRadius: BorderRadius.circular(20),
//           ),
//           padding: const EdgeInsets.all(24),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Container(
//                 width: 50,
//                 height: 50,
//                 decoration: BoxDecoration(
//                   color: Colors.red.withOpacity(0.1),
//                   shape: BoxShape.circle,
//                 ),
//                 child: const Icon(
//                   Icons.delete_outline,
//                   color: Colors.red,
//                   size: 26,
//                 ),
//               ),
//               const SizedBox(height: 14),
//               const Text(
//                 'Delete Tool Room',
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: 16,
//                   fontWeight: FontWeight.w600,
//                   color: AppColors.textPrimary,
//                 ),
//               ),
//               const SizedBox(height: 8),
//               const Text(
//                 'Are you sure you want to delete this tool room?',
//                 textAlign: TextAlign.center,
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: 13,
//                   color: AppColors.textSecond,
//                 ),
//               ),
//               const SizedBox(height: 24),
//               Row(
//                 children: [
//                   Expanded(
//                     child: OutlinedButton(
//                       onPressed: () => Navigator.pop(ctx, false),
//                       style: OutlinedButton.styleFrom(
//                         padding: const EdgeInsets.symmetric(vertical: 13),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         side: BorderSide(
//                           color: AppColors.borderColor.withOpacity(0.3),
//                         ),
//                       ),
//                       child: const Text(
//                         'Cancel',
//                         style: TextStyle(
//                           fontFamily: 'Poppins',
//                           color: AppColors.textSecond,
//                         ),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(width: 12),
//                   Expanded(
//                     child: ElevatedButton(
//                       onPressed: () => Navigator.pop(ctx, true),
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Colors.red,
//                         padding: const EdgeInsets.symmetric(vertical: 13),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         elevation: 0,
//                       ),
//                       child: const Text(
//                         'Delete',
//                         style: TextStyle(
//                           fontFamily: 'Poppins',
//                           color: Colors.white,
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//     );

//     if (confirmed == true) {
//       try {
//         final response = await ToolRoomService.deleteToolRoom(id);
//         if (response['ok'] == true) {
//           ToastHelper.showSuccess('Tool room deleted successfully');
//           _loadToolRooms();
//         } else {
//           ToastHelper.showError(response['message'] ?? 'Failed to delete');
//         }
//       } catch (e) {
//         ToastHelper.showError('Failed to delete tool room');
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final r = ResponsiveHelper(context);
//     return SafeArea(
//       child: Scaffold(
//         backgroundColor: AppColors.bgItem,
//         appBar: _buildAppBar(r),
//         floatingActionButton: _buildFab(),
//         body: _isLoading
//             ? const Center(
//                 child: CircularProgressIndicator(color: AppColors.accentBlue),
//               )
//             : Column(
//                 children: [
//                   _buildFiltersSection(r),
//                   Expanded(child: _buildRoomsList(r)),
//                 ],
//               ),
//       ),
//     );
//   }

//   // ── AppBar ──────────────────────────────────────────────────────────────

//   AppBar _buildAppBar(ResponsiveHelper r) => AppBar(
//     backgroundColor: AppColors.bgItem,
//     elevation: 0,
//     iconTheme: const IconThemeData(color: AppColors.textSecond),
//     titleSpacing: 0,
//     title: Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           'Tool Rooms',
//           style: TextStyle(
//             fontFamily: 'Poppins',
//             fontSize: r.getFontSize(17),
//             fontWeight: FontWeight.w600,
//             color: AppColors.textPrimary,
//           ),
//         ),
//         Row(
//           children: [
//             Container(
//               width: 6,
//               height: 6,
//               decoration: const BoxDecoration(
//                 gradient: AppColors.gradient,
//                 shape: BoxShape.circle,
//               ),
//             ),
//             const SizedBox(width: 5),
//             ShaderMask(
//               shaderCallback: (b) => AppColors.gradient.createShader(b),
//               child: Text(
//                 'Manage storage rooms and access',
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: r.getFontSize(10),
//                   color: Colors.white,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ],
//     ),
//   );

//   // ── FAB ──────────────────────────────────────────────────────────────────

//   Widget _buildFab() => FloatingActionButton.extended(
//     onPressed: () => Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (_) => CreateToolRoomPage(
//           organization: widget.organization,
//           userRole: widget.userRole,
//         ),
//       ),
//     ).then((_) => _loadToolRooms()),
//     backgroundColor: AppColors.accentBlue,
//     icon: const Icon(Icons.add, color: Colors.white),
//     label: const Text(
//       'Add Room',
//       style: TextStyle(
//         fontFamily: 'Poppins',
//         fontWeight: FontWeight.w600,
//         color: Colors.white,
//       ),
//     ),
//   );

//   // ── Filters ──────────────────────────────────────────────────────────────

//   Widget _buildFiltersSection(ResponsiveHelper r) {
//     final hasActive =
//         _searchController.text.isNotEmpty ||
//         _locationController.text.isNotEmpty ||
//         _selectedStatus != 'All';

//     return Container(
//       margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.04),
//             blurRadius: 8,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Column(
//         children: [
//           InkWell(
//             borderRadius: BorderRadius.circular(16),
//             onTap: () =>
//                 setState(() => _isFiltersExpanded = !_isFiltersExpanded),
//             child: Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
//               child: Row(
//                 children: [
//                   Container(
//                     width: 30,
//                     height: 30,
//                     decoration: BoxDecoration(
//                       color: AppColors.accentBlue.withOpacity(0.1),
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                     child: Icon(
//                       Icons.filter_list,
//                       color: AppColors.accentBlue,
//                       size: 16,
//                     ),
//                   ),
//                   const SizedBox(width: 10),
//                   Text(
//                     'Filters',
//                     style: TextStyle(
//                       fontFamily: 'Poppins',
//                       fontSize: r.getFontSize(14),
//                       fontWeight: FontWeight.w600,
//                       color: AppColors.textPrimary,
//                     ),
//                   ),
//                   if (hasActive) ...[
//                     const SizedBox(width: 8),
//                     Container(
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 7,
//                         vertical: 2,
//                       ),
//                       decoration: BoxDecoration(
//                         color: AppColors.accentBlue,
//                         borderRadius: BorderRadius.circular(20),
//                       ),
//                       child: const Text(
//                         'Active',
//                         style: TextStyle(
//                           fontFamily: 'Poppins',
//                           fontSize: 9,
//                           color: Colors.white,
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                     ),
//                   ],
//                   const Spacer(),
//                   if (hasActive)
//                     GestureDetector(
//                       onTap: () {
//                         _searchController.clear();
//                         _locationController.clear();
//                         setState(() => _selectedStatus = 'All');
//                         _applyFilters();
//                       },
//                       child: Container(
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 10,
//                           vertical: 3,
//                         ),
//                         decoration: BoxDecoration(
//                           color: Colors.red.withOpacity(0.08),
//                           borderRadius: BorderRadius.circular(20),
//                         ),
//                         child: const Text(
//                           'Clear',
//                           style: TextStyle(
//                             fontFamily: 'Poppins',
//                             fontSize: 11,
//                             color: Colors.red,
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
//                       ),
//                     ),
//                   const SizedBox(width: 8),
//                   Icon(
//                     _isFiltersExpanded
//                         ? Icons.keyboard_arrow_up_rounded
//                         : Icons.keyboard_arrow_down_rounded,
//                     color: AppColors.textSecond,
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           if (_isFiltersExpanded) ...[
//             const Divider(height: 1, color: Color(0xFFEEEEEE)),
//             Padding(
//               padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
//               child: Column(
//                 children: [
//                   Row(
//                     children: [
//                       Expanded(
//                         child: _filterField(
//                           _searchController,
//                           'Search by name...',
//                           Icons.search,
//                         ),
//                       ),
//                       const SizedBox(width: 10),
//                       Expanded(
//                         child: _filterField(
//                           _locationController,
//                           'Area or site...',
//                           Icons.location_on_outlined,
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 10),
//                   _statusDropdown(r),
//                 ],
//               ),
//             ),
//           ],
//         ],
//       ),
//     );
//   }

//   Widget _filterField(TextEditingController ctrl, String hint, IconData icon) {
//     return SizedBox(
//       height: 42,
//       child: TextField(
//         controller: ctrl,
//         style: const TextStyle(
//           fontFamily: 'Poppins',
//           fontSize: 13,
//           color: AppColors.textPrimary,
//         ),
//         decoration: InputDecoration(
//           hintText: hint,
//           hintStyle: const TextStyle(
//             fontFamily: 'Poppins',
//             fontSize: 12,
//             color: AppColors.textMuted,
//           ),
//           prefixIcon: Icon(icon, size: 16, color: AppColors.textSecond),
//           filled: true,
//           fillColor: AppColors.bgItem,
//           contentPadding: const EdgeInsets.symmetric(
//             horizontal: 10,
//             vertical: 0,
//           ),
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(10),
//             borderSide: BorderSide.none,
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _statusDropdown(ResponsiveHelper r) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 12),
//       decoration: BoxDecoration(
//         color: AppColors.bgItem,
//         borderRadius: BorderRadius.circular(10),
//       ),
//       child: DropdownButtonHideUnderline(
//         child: DropdownButton<String>(
//           value: _selectedStatus,
//           isExpanded: true,
//           dropdownColor: AppColors.bgCard,
//           icon: const Icon(
//             Icons.keyboard_arrow_down_rounded,
//             color: AppColors.textSecond,
//             size: 18,
//           ),
//           style: const TextStyle(
//             fontFamily: 'Poppins',
//             fontSize: 13,
//             color: AppColors.textPrimary,
//           ),
//           items: [
//             'All',
//             'Active',
//             'Inactive',
//           ].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
//           onChanged: (v) {
//             setState(() => _selectedStatus = v!);
//             _applyFilters();
//           },
//         ),
//       ),
//     );
//   }

//   // ── Rooms List ──────────────────────────────────────────────────────────

//   Widget _buildRoomsList(ResponsiveHelper r) {
//     if (_filteredToolRooms.isEmpty) {
//       return Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(
//               Icons.store_outlined,
//               size: r.getIconSize(52),
//               color: AppColors.textMuted,
//             ),
//             SizedBox(height: r.getSpacing(14)),
//             Text(
//               'No tool rooms found',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: r.getFontSize(15),
//                 fontWeight: FontWeight.w600,
//                 color: AppColors.textPrimary,
//               ),
//             ),
//             SizedBox(height: r.getSpacing(6)),
//             Text(
//               'Tap + Add Room to create one',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: r.getFontSize(12),
//                 color: AppColors.textMuted,
//               ),
//             ),
//           ],
//         ),
//       );
//     }

//     return RefreshIndicator(
//       color: AppColors.accentBlue,
//       onRefresh: _loadToolRooms,
//       child: ListView.separated(
//         padding: const EdgeInsets.fromLTRB(16, 14, 16, 100),
//         itemCount: _filteredToolRooms.length,
//         separatorBuilder: (_, __) => const SizedBox(height: 10),
//         itemBuilder: (_, i) => _buildRoomCard(_filteredToolRooms[i], i, r),
//       ),
//     );
//   }

//   Widget _buildRoomCard(
//     Map<String, dynamic> room,
//     int index,
//     ResponsiveHelper r,
//   ) {
//     final name = room['toolRoomName']?.toString() ?? 'Unnamed Room';
//     final location = room['location']?.toString() ?? 'N/A';
//     final isActive = room['isActive'] ?? true;

//     // ── Correct extraction: API returns populated inchargeUser object
//     // inchargeUser: { staffName: "Staff2", role: "staff", _id: "...", ... }
//     final inchargeName = _extractInchargeName(room['inchargeUser']);

//     final issueFrom = room['allowedIssueFrom']?.toString() ?? '';
//     final issueTo = room['allowedIssueTo']?.toString() ?? '';
//     final timing = (issueFrom.isNotEmpty && issueTo.isNotEmpty)
//         ? '$issueFrom - $issueTo'
//         : 'Not set';

//     return GestureDetector(
//       onTap: () async {
//         await Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (_) => ToolRoomDetailsPage(toolRoomId: room['_id']),
//           ),
//         );
//         _loadToolRooms();
//       },
//       child: Container(
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(16),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.04),
//               blurRadius: 8,
//               offset: const Offset(0, 2),
//             ),
//           ],
//         ),
//         child: Column(
//           children: [
//             // ── Card header — white with left accent bar ──────────────
//             Container(
//               padding: const EdgeInsets.fromLTRB(0, 12, 14, 12),
//               child: Row(
//                 children: [
//                   // Left accent bar
//                   Container(
//                     width: 4,
//                     height: 44,
//                     decoration: BoxDecoration(
//                       gradient: AppColors.gradient,
//                       borderRadius: const BorderRadius.horizontal(
//                         right: Radius.circular(4),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(width: 12),
//                   Container(
//                     width: 36,
//                     height: 36,
//                     decoration: BoxDecoration(
//                       color: AppColors.accentBlue.withOpacity(0.1),
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                     child: Icon(
//                       Icons.store_outlined,
//                       color: AppColors.accentBlue,
//                       size: 18,
//                     ),
//                   ),
//                   const SizedBox(width: 10),
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           name,
//                           style: TextStyle(
//                             fontFamily: 'Poppins',
//                             fontSize: r.getFontSize(14),
//                             fontWeight: FontWeight.w600,
//                             color: AppColors.textPrimary,
//                           ),
//                           overflow: TextOverflow.ellipsis,
//                           maxLines: 1,
//                         ),
//                         Text(
//                           'ID: ${room['_id']?.toString().substring(0, 8).toUpperCase() ?? ''}',
//                           style: TextStyle(
//                             fontFamily: 'Poppins',
//                             fontSize: r.getFontSize(10),
//                             color: AppColors.textMuted,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   // Status badge
//                   Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 10,
//                       vertical: 4,
//                     ),
//                     decoration: BoxDecoration(
//                       color: isActive
//                           ? const Color(0xFF10B981).withOpacity(0.1)
//                           : const Color(0xFFEF4444).withOpacity(0.1),
//                       borderRadius: BorderRadius.circular(20),
//                       border: Border.all(
//                         color: isActive
//                             ? const Color(0xFF10B981).withOpacity(0.3)
//                             : const Color(0xFFEF4444).withOpacity(0.3),
//                       ),
//                     ),
//                     child: Text(
//                       isActive ? 'Active' : 'Inactive',
//                       style: TextStyle(
//                         fontFamily: 'Poppins',
//                         fontSize: r.getFontSize(11),
//                         fontWeight: FontWeight.w700,
//                         color: isActive
//                             ? const Color(0xFF10B981)
//                             : const Color(0xFFEF4444),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),

//             const Divider(height: 1, color: Color(0xFFEEEEEE)),

//             // ── Card body ─────────────────────────────────────────────
//             Padding(
//               padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
//               child: Column(
//                 children: [
//                   _infoRow(Icons.location_on_outlined, location, r),
//                   const SizedBox(height: 6),
//                   _infoRow(Icons.person_outline, inchargeName, r),
//                   const SizedBox(height: 6),
//                   _infoRow(Icons.access_time_outlined, timing, r),
//                 ],
//               ),
//             ),

//             const Divider(height: 1, color: Color(0xFFEEEEEE)),

//             // ── Card footer ───────────────────────────────────────────
//             Padding(
//               padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
//               child: Row(
//                 children: [
//                   Icon(
//                     Icons.open_in_new_outlined,
//                     size: 14,
//                     color: AppColors.accentBlue,
//                   ),
//                   const SizedBox(width: 5),
//                   Text(
//                     'View Details',
//                     style: TextStyle(
//                       fontFamily: 'Poppins',
//                       fontSize: r.getFontSize(12),
//                       fontWeight: FontWeight.w600,
//                       color: AppColors.accentBlue,
//                     ),
//                   ),
//                   const Spacer(),
//                   GestureDetector(
//                     onTap: () => _deleteToolRoom(room['_id']),
//                     child: Container(
//                       width: 30,
//                       height: 30,
//                       decoration: BoxDecoration(
//                         color: Colors.red.withOpacity(0.1),
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                       child: const Icon(
//                         Icons.delete_outline,
//                         color: Colors.red,
//                         size: 15,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _infoRow(IconData icon, String value, ResponsiveHelper r) {
//     return Row(
//       children: [
//         Icon(icon, size: 14, color: AppColors.textMuted),
//         const SizedBox(width: 8),
//         Expanded(
//           child: Text(
//             value,
//             style: TextStyle(
//               fontFamily: 'Poppins',
//               fontSize: r.getFontSize(12),
//               color: AppColors.textSecond,
//             ),
//             overflow: TextOverflow.ellipsis,
//             maxLines: 1,
//           ),
//         ),
//       ],
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/services/tools/tool_room_service.dart';
import 'package:vertical_living/services/tools/tool_otp_service.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/views/tools/tool_placeholder_screens.dart'
    hide CreateToolRoomPage;
import 'package:vertical_living/views/tools/add_tool_room_page.dart';
import 'package:vertical_living/views/tools/tool_room_details_page.dart';

class ToolRoomsPage extends StatefulWidget {
  final Organization organization;
  final UserRole userRole;

  const ToolRoomsPage({
    Key? key,
    required this.organization,
    required this.userRole,
  }) : super(key: key);

  @override
  State<ToolRoomsPage> createState() => _ToolRoomsPageState();
}

class _ToolRoomsPageState extends State<ToolRoomsPage> {
  List<Map<String, dynamic>> _toolRooms = [];
  List<Map<String, dynamic>> _filteredToolRooms = [];
  bool _isLoading = true;
  bool _isFiltersExpanded = false;

  final _searchController = TextEditingController();
  final _locationController = TextEditingController();
  String _selectedStatus = 'All';

  @override
  void initState() {
    super.initState();
    _loadToolRooms();
    _searchController.addListener(_applyFilters);
    _locationController.addListener(_applyFilters);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  // ─── Data ─────────────────────────────────────────────────────────────────

  Future<void> _loadToolRooms() async {
    setState(() => _isLoading = true);
    try {
      final response = await ToolOtpService.getAllToolRooms(
        widget.organization.id,
      );
      if (response['ok'] == true) {
        setState(() {
          _toolRooms = List<Map<String, dynamic>>.from(response['data'] ?? []);
          _filteredToolRooms = _toolRooms;
        });
      } else {
        ToastHelper.showError(
          response['message'] ?? 'Failed to load tool rooms',
        );
      }
    } catch (_) {
      ToastHelper.showError('Failed to load tool rooms');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _applyFilters() {
    final searchQ = _searchController.text.toLowerCase();
    final locationQ = _locationController.text.toLowerCase();
    setState(() {
      _filteredToolRooms = _toolRooms.where((room) {
        final name = (room['toolRoomName'] ?? '').toString().toLowerCase();
        final loc = (room['location'] ?? '').toString().toLowerCase();
        final isActive = room['isActive'] ?? true;
        final matchesSearch = name.contains(searchQ);
        final matchesLocation = loc.contains(locationQ);
        final matchesStatus =
            _selectedStatus == 'All' ||
            (_selectedStatus == 'Active' && isActive) ||
            (_selectedStatus == 'Inactive' && !isActive);
        return matchesSearch && matchesLocation && matchesStatus;
      }).toList();
    });
  }

  /// API returns inchargeUser as a populated object:
  /// { staffName: "Staff2", role: "staff", _id: "...", ... }
  /// Extract the display name robustly.
  String _extractInchargeName(dynamic raw) {
    if (raw == null) return 'N/A';
    if (raw is Map) {
      // Try every known key the API may use
      final name =
          raw['staffName']?.toString() ??
          raw['name']?.toString() ??
          raw['empName']?.toString() ??
          (raw['personalInfo'] is Map
              ? raw['personalInfo']['empName']?.toString()
              : null);
      if (name != null && name.trim().isNotEmpty) return name.trim();
    }
    return 'N/A';
  }

  // ─── Delete ───────────────────────────────────────────────────────────────

  Future<void> _deleteToolRoom(String id) async {
    final confirmed = await showDialog<bool>(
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
                'Delete Tool Room',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Are you sure you want to delete this tool room?',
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
                          fontWeight: FontWeight.w600,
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

    if (confirmed == true) {
      try {
        final response = await ToolRoomService.deleteToolRoom(id);
        if (response['ok'] == true) {
          ToastHelper.showSuccess('Tool room deleted successfully');
          _loadToolRooms();
        } else {
          ToastHelper.showError(response['message'] ?? 'Failed to delete');
        }
      } catch (_) {
        ToastHelper.showError('Failed to delete tool room');
      }
    }
  }

  // ─── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    return SafeArea(
      child: Scaffold(
        backgroundColor: AppColors.bgItem,
        appBar: _buildAppBar(r),
        floatingActionButton: _buildFab(),
        body: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.accentBlue),
              )
            : CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(child: _buildFiltersSection(r)),
                  _filteredToolRooms.isEmpty
                      ? SliverFillRemaining(
                          hasScrollBody: false,
                          child: _buildEmpty(r),
                        )
                      : SliverPadding(
                          padding: const EdgeInsets.fromLTRB(16, 10, 16, 100),
                          sliver: SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (_, i) => Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: _buildRoomCard(
                                  _filteredToolRooms[i],
                                  i,
                                  r,
                                ),
                              ),
                              childCount: _filteredToolRooms.length,
                            ),
                          ),
                        ),
                ],
              ),
      ),
    );
  }

  // ─── AppBar ───────────────────────────────────────────────────────────────

  AppBar _buildAppBar(ResponsiveHelper r) => AppBar(
    backgroundColor: AppColors.bgItem,
    elevation: 0,
    iconTheme: const IconThemeData(color: AppColors.textSecond),
    titleSpacing: 0,
    title: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Tool Rooms',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: r.getFontSize(17),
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
              child: Text(
                'Manage storage rooms and access',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.getFontSize(10),
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  );

  // ─── FAB ──────────────────────────────────────────────────────────────────

  Widget _buildFab() => FloatingActionButton.extended(
    onPressed: () => Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CreateToolRoomPage(
          organization: widget.organization,
          userRole: widget.userRole,
        ),
      ),
    ).then((_) => _loadToolRooms()),
    backgroundColor: AppColors.accentBlue,
    icon: const Icon(Icons.add, color: Colors.white),
    label: const Text(
      'Add Room',
      style: TextStyle(
        fontFamily: 'Poppins',
        fontWeight: FontWeight.w600,
        color: Colors.white,
      ),
    ),
  );

  // ─── Filters ──────────────────────────────────────────────────────────────

  Widget _buildFiltersSection(ResponsiveHelper r) {
    final hasActive =
        _searchController.text.isNotEmpty ||
        _locationController.text.isNotEmpty ||
        _selectedStatus != 'All';

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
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
                  Text(
                    'Filters',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.getFontSize(14),
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (hasActive) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.accentBlue,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Active',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 9,
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                  const Spacer(),
                  if (hasActive)
                    GestureDetector(
                      onTap: () {
                        _searchController.clear();
                        _locationController.clear();
                        setState(() => _selectedStatus = 'All');
                        _applyFilters();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 3,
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
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _filterField(
                          _searchController,
                          'Search by name...',
                          Icons.search,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _filterField(
                          _locationController,
                          'Area or site...',
                          Icons.location_on_outlined,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _statusDropdown(r),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _filterField(TextEditingController ctrl, String hint, IconData icon) {
    return SizedBox(
      height: 42,
      child: TextField(
        controller: ctrl,
        style: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 13,
          color: AppColors.textPrimary,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 12,
            color: AppColors.textMuted,
          ),
          prefixIcon: Icon(icon, size: 16, color: AppColors.textSecond),
          filled: true,
          fillColor: AppColors.bgItem,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 0,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _statusDropdown(ResponsiveHelper r) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.bgItem,
        borderRadius: BorderRadius.circular(10),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedStatus,
          isExpanded: true,
          dropdownColor: AppColors.bgCard,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: AppColors.textSecond,
            size: 18,
          ),
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 13,
            color: AppColors.textPrimary,
          ),
          items: [
            'All',
            'Active',
            'Inactive',
          ].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
          onChanged: (v) {
            setState(() => _selectedStatus = v!);
            _applyFilters();
          },
        ),
      ),
    );
  }

  // ─── Empty state ──────────────────────────────────────────────────────────

  Widget _buildEmpty(ResponsiveHelper r) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ShaderMask(
            shaderCallback: (b) => AppColors.gradient.createShader(b),
            child: Icon(
              Icons.store_outlined,
              size: r.getIconSize(52),
              color: Colors.white,
            ),
          ),
          SizedBox(height: r.getSpacing(14)),
          Text(
            'No tool rooms found',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: r.getFontSize(15),
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: r.getSpacing(6)),
          Text(
            'Tap + Add Room to create one',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: r.getFontSize(12),
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  // ─── Room card ────────────────────────────────────────────────────────────

  Widget _buildRoomCard(
    Map<String, dynamic> room,
    int index,
    ResponsiveHelper r,
  ) {
    final name = room['toolRoomName']?.toString() ?? 'Unnamed Room';
    // location is a direct string field on the room object
    final location = room['location']?.toString() ?? 'N/A';
    final isActive = room['isActive'] ?? true;
    // inchargeUser is a populated object: { staffName, role, _id, ... }
    final inchargeName = _extractInchargeName(room['inchargeUser']);
    final issueFrom = room['allowedIssueFrom']?.toString() ?? '';
    final issueTo = room['allowedIssueTo']?.toString() ?? '';
    final timing = (issueFrom.isNotEmpty && issueTo.isNotEmpty)
        ? '$issueFrom – $issueTo'
        : 'Not set';
    final statusColor = isActive
        ? const Color(0xFF10B981)
        : const Color(0xFFEF4444);

    return GestureDetector(
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ToolRoomDetailsPage(toolRoomId: room['_id']),
          ),
        );
        _loadToolRooms();
      },
      child: Container(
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
            // ── Header ─────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 12, 14, 12),
              child: Row(
                children: [
                  // Left gradient accent bar
                  Container(
                    width: 4,
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: AppColors.gradient,
                      borderRadius: const BorderRadius.horizontal(
                        right: Radius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.accentBlue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.store_outlined,
                      color: AppColors.accentBlue,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: r.getFontSize(14),
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          'ID: ${(room['_id']?.toString() ?? '').length >= 8 ? room['_id'].toString().substring(0, 8).toUpperCase() : room['_id']?.toString().toUpperCase() ?? ''}',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: r.getFontSize(10),
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Status badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: statusColor.withOpacity(0.3)),
                    ),
                    child: Text(
                      isActive ? 'Active' : 'Inactive',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: r.getFontSize(11),
                        fontWeight: FontWeight.w700,
                        color: statusColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const Divider(height: 1, color: Color(0xFFEEEEEE)),

            // ── Body info rows ─────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
              child: Column(
                children: [
                  _infoRow(Icons.location_on_outlined, location, r),
                  const SizedBox(height: 6),
                  _infoRow(Icons.person_outline, inchargeName, r),
                  const SizedBox(height: 6),
                  _infoRow(Icons.access_time_outlined, timing, r),
                ],
              ),
            ),

            const Divider(height: 1, color: Color(0xFFEEEEEE)),

            // ── Footer ─────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
              child: Row(
                children: [
                  ShaderMask(
                    shaderCallback: (b) => AppColors.gradient.createShader(b),
                    child: const Icon(
                      Icons.open_in_new_outlined,
                      size: 14,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 5),
                  ShaderMask(
                    shaderCallback: (b) => AppColors.gradient.createShader(b),
                    child: Text(
                      'View Details',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: r.getFontSize(12),
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => _deleteToolRoom(room['_id']),
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.delete_outline,
                        color: Colors.red,
                        size: 15,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String value, ResponsiveHelper r) {
    return Row(
      children: [
        Icon(icon, size: 14, color: AppColors.textMuted),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: r.getFontSize(12),
              color: AppColors.textSecond,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
