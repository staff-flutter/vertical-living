// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:vertical_living/services/pincode%20module/pincode_service.dart';
// import 'package:vertical_living/theme/app_colors.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/views/ProjectsDrawer/pincodemodule/regional_audit_screen.dart';

// /// Pincode Master — mobile version of the web "Pincode Master" screen.
// /// organizationId is passed in via constructor per navigation convention.
// class PincodeMasterScreen extends StatefulWidget {
//   final String organizationId;

//   const PincodeMasterScreen({super.key, required this.organizationId});

//   @override
//   State<PincodeMasterScreen> createState() => _PincodeMasterScreenState();
// }

// class _PincodeMasterScreenState extends State<PincodeMasterScreen> {
//   final ScrollController _scrollController = ScrollController();
//   final TextEditingController _searchController = TextEditingController();
//   Timer? _debounce;

//   final List<Map<String, dynamic>> _pincodes = [];

//   bool _isLoading = false;
//   bool _isLoadingMore = false;
//   bool _hasMore = true;
//   String? _error;

//   int _page = 1;
//   final int _limit = 15;

//   String? _selectedServiceStatus; // null = All Status
//   String? _selectedUrbanClassification; // null = All

//   // NOTE: exact enum values are inferred from the web UI dropdowns
//   // (Service Status / Urban Classification). Confirm against backend and adjust.
//   final List<String> _serviceStatusOptions = [
//     'Serviceable',
//     'Restricted',
//     'Unserviceable',
//   ];
//   final List<String> _urbanClassificationOptions = [
//     'Urban',
//     'Semi-Urban',
//     'Rural',
//   ];

//   @override
//   void initState() {
//     super.initState();
//     _fetchPincodes(reset: true);
//     _scrollController.addListener(_onScroll);
//   }

//   @override
//   void dispose() {
//     _debounce?.cancel();
//     _scrollController.dispose();
//     _searchController.dispose();
//     super.dispose();
//   }

//   void _onScroll() {
//     if (_scrollController.position.pixels >=
//         _scrollController.position.maxScrollExtent - 200) {
//       if (!_isLoadingMore && _hasMore && !_isLoading) {
//         _fetchPincodes();
//       }
//     }
//   }

//   void _onSearchChanged(String value) {
//     _debounce?.cancel();
//     _debounce = Timer(const Duration(milliseconds: 500), () {
//       _fetchPincodes(reset: true);
//     });
//   }

//   Future<void> _fetchPincodes({bool reset = false}) async {
//     if (reset) {
//       _page = 1;
//       _hasMore = true;
//       setState(() {
//         _isLoading = true;
//         _error = null;
//       });
//     } else {
//       setState(() => _isLoadingMore = true);
//     }

//     final response = await PincodeService.getAllPincodes(
//       organizationId: widget.organizationId,
//       page: _page,
//       limit: _limit,
//       search: _searchController.text.trim().isEmpty
//           ? null
//           : _searchController.text.trim(),
//       serviceStatus: _selectedServiceStatus,
//       urbanClassification: _selectedUrbanClassification,
//     );
//     if (!mounted) return;

//     if (response['ok'] == true) {
//       final List<dynamic> data = response['data'] ?? [];
//       final pagination = response['pagination'];
//       setState(() {
//         if (reset) _pincodes.clear();
//         _pincodes.addAll(data.cast<Map<String, dynamic>>());
//         _isLoading = false;
//         _isLoadingMore = false;
//         if (pagination != null && pagination['hasMore'] != null) {
//           _hasMore = pagination['hasMore'] == true;
//         } else {
//           _hasMore = data.length == _limit;
//         }
//         if (_hasMore) _page++;
//       });
//     } else {
//       setState(() {
//         _isLoading = false;
//         _isLoadingMore = false;
//         _error = response['message']?.toString() ?? 'Failed to load pincodes';
//       });
//     }
//   }

//   Future<void> _confirmDelete(Map<String, dynamic> pincode) async {
//     final confirmed = await showDialog<bool>(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//         title: const Text(
//           'Delete Pincode',
//           style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600),
//         ),
//         content: Text(
//           'Remove ${pincode['pincode'] ?? ''} from the master list? This cannot be undone.',
//           style: const TextStyle(
//             fontFamily: 'Poppins',
//             color: AppColors.textSecond,
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(ctx, false),
//             child: const Text(
//               'Cancel',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 color: AppColors.textSecond,
//               ),
//             ),
//           ),
//           TextButton(
//             onPressed: () => Navigator.pop(ctx, true),
//             child: const Text(
//               'Delete',
//               style: TextStyle(fontFamily: 'Poppins', color: Colors.red),
//             ),
//           ),
//         ],
//       ),
//     );

//     if (confirmed != true) return;

//     final id = pincode['_id'] ?? pincode['id'];
//     if (id == null) return;

//     final response = await PincodeService.deletePincode(id.toString());
//     if (!mounted) return;

//     if (response['ok'] == true) {
//       setState(() => _pincodes.removeWhere((p) => (p['_id'] ?? p['id']) == id));
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text(
//             'Pincode deleted',
//             style: TextStyle(fontFamily: 'Poppins'),
//           ),
//         ),
//       );
//     } else {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(
//             response['message']?.toString() ?? 'Delete failed',
//             style: const TextStyle(fontFamily: 'Poppins'),
//           ),
//         ),
//       );
//     }
//   }

//   void _openFilterSheet() {
//     showModalBottomSheet(
//       context: context,
//       backgroundColor: Colors.white,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       builder: (ctx) {
//         String? tempStatus = _selectedServiceStatus;
//         String? tempUrban = _selectedUrbanClassification;
//         return StatefulBuilder(
//           builder: (ctx, setSheetState) {
//             final r = ResponsiveHelper(ctx);
//             return Padding(
//               padding: EdgeInsets.fromLTRB(
//                 r.space(20),
//                 r.space(20),
//                 r.space(20),
//                 r.space(20) + MediaQuery.of(ctx).viewInsets.bottom,
//               ),
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     'Filters',
//                     style: TextStyle(
//                       fontFamily: 'Poppins',
//                       fontSize: r.fs(18),
//                       fontWeight: FontWeight.w700,
//                       color: AppColors.textPrimary,
//                     ),
//                   ),
//                   SizedBox(height: r.space(16)),
//                   Text(
//                     'Service Status',
//                     style: TextStyle(
//                       fontFamily: 'Poppins',
//                       fontSize: r.fs(13),
//                       fontWeight: FontWeight.w600,
//                       color: AppColors.textSecond,
//                     ),
//                   ),
//                   SizedBox(height: r.space(8)),
//                   _buildDropdown<String?>(
//                     value: tempStatus,
//                     hint: 'All Status',
//                     items: [null, ..._serviceStatusOptions],
//                     labelBuilder: (v) => v ?? 'All Status',
//                     onChanged: (v) => setSheetState(() => tempStatus = v),
//                   ),
//                   SizedBox(height: r.space(16)),
//                   Text(
//                     'Urban Classification',
//                     style: TextStyle(
//                       fontFamily: 'Poppins',
//                       fontSize: r.fs(13),
//                       fontWeight: FontWeight.w600,
//                       color: AppColors.textSecond,
//                     ),
//                   ),
//                   SizedBox(height: r.space(8)),
//                   _buildDropdown<String?>(
//                     value: tempUrban,
//                     hint: 'All',
//                     items: [null, ..._urbanClassificationOptions],
//                     labelBuilder: (v) => v ?? 'All',
//                     onChanged: (v) => setSheetState(() => tempUrban = v),
//                   ),
//                   SizedBox(height: r.space(24)),
//                   Row(
//                     children: [
//                       Expanded(
//                         child: OutlinedButton(
//                           style: OutlinedButton.styleFrom(
//                             side: const BorderSide(
//                               color: AppColors.borderColor,
//                             ),
//                             padding: EdgeInsets.symmetric(
//                               vertical: r.space(14),
//                             ),
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(12),
//                             ),
//                           ),
//                           onPressed: () {
//                             setSheetState(() {
//                               tempStatus = null;
//                               tempUrban = null;
//                             });
//                           },
//                           child: const Text(
//                             'Reset',
//                             style: TextStyle(
//                               fontFamily: 'Poppins',
//                               color: AppColors.accentBlue,
//                             ),
//                           ),
//                         ),
//                       ),
//                       SizedBox(width: r.space(12)),
//                       Expanded(
//                         child: DecoratedBox(
//                           decoration: BoxDecoration(
//                             gradient: AppColors.gradient,
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                           child: ElevatedButton(
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor: Colors.transparent,
//                               shadowColor: Colors.transparent,
//                               padding: EdgeInsets.symmetric(
//                                 vertical: r.space(14),
//                               ),
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(12),
//                               ),
//                             ),
//                             onPressed: () {
//                               setState(() {
//                                 _selectedServiceStatus = tempStatus;
//                                 _selectedUrbanClassification = tempUrban;
//                               });
//                               Navigator.pop(ctx);
//                               _fetchPincodes(reset: true);
//                             },
//                             child: const Text(
//                               'Apply',
//                               style: TextStyle(
//                                 fontFamily: 'Poppins',
//                                 color: Colors.white,
//                                 fontWeight: FontWeight.w600,
//                               ),
//                             ),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             );
//           },
//         );
//       },
//     );
//   }

//   Widget _buildDropdown<T>({
//     required T value,
//     required String hint,
//     required List<T> items,
//     required String Function(T) labelBuilder,
//     required void Function(T?) onChanged,
//   }) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 14),
//       decoration: BoxDecoration(
//         color: AppColors.bgItem,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: AppColors.borderColor.withOpacity(0.25)),
//       ),
//       child: DropdownButtonHideUnderline(
//         child: DropdownButton<T>(
//           value: value,
//           isExpanded: true,
//           icon: const Icon(
//             Icons.keyboard_arrow_down_rounded,
//             color: AppColors.textSecond,
//           ),
//           style: const TextStyle(
//             fontFamily: 'Poppins',
//             color: AppColors.textPrimary,
//             fontSize: 14,
//           ),
//           items: items
//               .map(
//                 (e) =>
//                     DropdownMenuItem<T>(value: e, child: Text(labelBuilder(e))),
//               )
//               .toList(),
//           onChanged: onChanged,
//         ),
//       ),
//     );
//   }

//   Color _statusColor(String? status) {
//     switch (status?.toLowerCase()) {
//       case 'restricted':
//         return const Color(0xFFF59E0B);
//       case 'unserviceable':
//         return const Color(0xFFEF4444);
//       case 'serviceable':
//       case 'active':
//         return const Color(0xFF22C55E);
//       default:
//         return AppColors.textMuted;
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final r = ResponsiveHelper(context);

//     return Scaffold(
//       backgroundColor: AppColors.bgMain,
//       appBar: AppBar(
//         backgroundColor: Colors.transparent,
//         flexibleSpace: const DecoratedBox(
//           decoration: BoxDecoration(gradient: AppColors.gradient),
//         ),
//         title: Text(
//           'Pincode Master',
//           style: TextStyle(
//             fontFamily: 'Poppins',
//             fontSize: r.fs(18),
//             fontWeight: FontWeight.w700,
//             color: Colors.white,
//           ),
//         ),
//         centerTitle: false,
//         elevation: 0,
//         iconTheme: const IconThemeData(color: Colors.white),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.tune_rounded),
//             tooltip: 'Filters',
//             onPressed: _openFilterSheet,
//           ),
//         ],
//       ),
//       floatingActionButton: DecoratedBox(
//         decoration: BoxDecoration(
//           gradient: AppColors.gradient,
//           borderRadius: BorderRadius.circular(28),
//         ),
//         child: FloatingActionButton.extended(
//           backgroundColor: Colors.transparent,
//           elevation: 0,
//           onPressed: () {
//             // TODO: navigate to Create/Edit Pincode screen (organizationId: widget.organizationId)
//             ScaffoldMessenger.of(context).showSnackBar(
//               const SnackBar(
//                 content: Text(
//                   'Create Pincode screen coming next',
//                   style: TextStyle(fontFamily: 'Poppins'),
//                 ),
//               ),
//             );
//           },
//           icon: const Icon(Icons.add, color: Colors.white),
//           label: const Text(
//             'Add Pincode',
//             style: TextStyle(
//               fontFamily: 'Poppins',
//               color: Colors.white,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//         ),
//       ),
//       body: SafeArea(
//         child: Column(
//           children: [
//             Padding(
//               padding: EdgeInsets.fromLTRB(
//                 r.space(16),
//                 r.space(16),
//                 r.space(16),
//                 r.space(8),
//               ),
//               child: Container(
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(14),
//                   boxShadow: [
//                     BoxShadow(
//                       color: Colors.black.withOpacity(0.04),
//                       blurRadius: 8,
//                       offset: const Offset(0, 2),
//                     ),
//                   ],
//                 ),
//                 child: TextField(
//                   controller: _searchController,
//                   onChanged: _onSearchChanged,
//                   style: const TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: 14,
//                     color: AppColors.textPrimary,
//                   ),
//                   decoration: InputDecoration(
//                     hintText: 'Pincode, Area, Taluk...',
//                     hintStyle: const TextStyle(
//                       fontFamily: 'Poppins',
//                       color: AppColors.textMuted,
//                       fontSize: 14,
//                     ),
//                     prefixIcon: const Icon(
//                       Icons.search,
//                       color: AppColors.textMuted,
//                     ),
//                     suffixIcon: _searchController.text.isNotEmpty
//                         ? IconButton(
//                             icon: const Icon(
//                               Icons.close,
//                               color: AppColors.textMuted,
//                               size: 18,
//                             ),
//                             onPressed: () {
//                               _searchController.clear();
//                               _fetchPincodes(reset: true);
//                             },
//                           )
//                         : null,
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(14),
//                       borderSide: BorderSide.none,
//                     ),
//                     filled: true,
//                     fillColor: Colors.white,
//                     contentPadding: const EdgeInsets.symmetric(vertical: 14),
//                   ),
//                 ),
//               ),
//             ),
//             if (_selectedServiceStatus != null ||
//                 _selectedUrbanClassification != null)
//               Padding(
//                 padding: EdgeInsets.symmetric(horizontal: r.space(16)),
//                 child: Align(
//                   alignment: Alignment.centerLeft,
//                   child: Wrap(
//                     spacing: 8,
//                     children: [
//                       if (_selectedServiceStatus != null)
//                         Chip(
//                           label: Text(
//                             _selectedServiceStatus!,
//                             style: const TextStyle(
//                               fontFamily: 'Poppins',
//                               fontSize: 12,
//                             ),
//                           ),
//                           backgroundColor: AppColors.bgItem,
//                           onDeleted: () {
//                             setState(() => _selectedServiceStatus = null);
//                             _fetchPincodes(reset: true);
//                           },
//                         ),
//                       if (_selectedUrbanClassification != null)
//                         Chip(
//                           label: Text(
//                             _selectedUrbanClassification!,
//                             style: const TextStyle(
//                               fontFamily: 'Poppins',
//                               fontSize: 12,
//                             ),
//                           ),
//                           backgroundColor: AppColors.bgItem,
//                           onDeleted: () {
//                             setState(() => _selectedUrbanClassification = null);
//                             _fetchPincodes(reset: true);
//                           },
//                         ),
//                     ],
//                   ),
//                 ),
//               ),
//             Expanded(child: _buildBody(r)),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildBody(ResponsiveHelper r) {
//     if (_isLoading) {
//       return const Center(
//         child: CircularProgressIndicator(color: AppColors.accentBlue),
//       );
//     }

//     if (_error != null) {
//       return Center(
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             const Icon(
//               Icons.error_outline,
//               color: AppColors.textMuted,
//               size: 40,
//             ),
//             SizedBox(height: r.space(12)),
//             Text(
//               _error!,
//               style: const TextStyle(
//                 fontFamily: 'Poppins',
//                 color: AppColors.textSecond,
//               ),
//             ),
//             SizedBox(height: r.space(12)),
//             TextButton(
//               onPressed: () => _fetchPincodes(reset: true),
//               child: const Text(
//                 'Retry',
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   color: AppColors.accentBlue,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       );
//     }

//     if (_pincodes.isEmpty) {
//       return Center(
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             const Icon(
//               Icons.location_off_outlined,
//               color: AppColors.textMuted,
//               size: 40,
//             ),
//             SizedBox(height: r.space(12)),
//             const Text(
//               'No pincodes found',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 color: AppColors.textSecond,
//               ),
//             ),
//           ],
//         ),
//       );
//     }

//     return RefreshIndicator(
//       color: AppColors.accentBlue,
//       onRefresh: () => _fetchPincodes(reset: true),
//       child: ListView.builder(
//         controller: _scrollController,
//         padding: EdgeInsets.fromLTRB(
//           r.space(16),
//           r.space(8),
//           r.space(16),
//           r.space(24),
//         ),
//         itemCount: _pincodes.length + (_isLoadingMore ? 1 : 0),
//         itemBuilder: (ctx, index) {
//           if (index >= _pincodes.length) {
//             return const Padding(
//               padding: EdgeInsets.symmetric(vertical: 16),
//               child: Center(
//                 child: CircularProgressIndicator(color: AppColors.accentBlue),
//               ),
//             );
//           }
//           return _buildPincodeCard(_pincodes[index], r);
//         },
//       ),
//     );
//   }

//   // ── Card — restyled to match the Procurement page's card language:
//   // colored left accent strip, badges top-right, icon+text meta row,
//   // bottom action row with a View button + delete icon. ──────────────────
//   Widget _buildPincodeCard(Map<String, dynamic> pincode, ResponsiveHelper r) {
//     final String pincodeNumber = pincode['pincode']?.toString() ?? '-';
//     final String state = pincode['state']?.toString() ?? '';
//     final String areaName = pincode['areaName']?.toString() ?? '-';
//     final String localityName = pincode['localityName']?.toString() ?? '';
//     final String city =
//         (pincode['district'] ?? pincode['city'])?.toString() ?? '-';
//     final String serviceMode = pincode['serviceMode']?.toString() ?? '';
//     final String status =
//         (pincode['serviceStatus'] ?? pincode['availability'])?.toString() ??
//         '-';
//     final statusColor = _statusColor(status);

//     void openDetail() async {
//       final id = pincode['_id'] ?? pincode['id'];
//       if (id == null) return;
//       await Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (_) => RegionalAuditScreen(
//             organizationId: widget.organizationId,
//             pincodeId: id.toString(),
//           ),
//         ),
//       );
//       _fetchPincodes(reset: true);
//     }

//     return Container(
//       margin: EdgeInsets.only(bottom: r.space(12)),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(14),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 12,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: ClipRRect(
//         borderRadius: BorderRadius.circular(14),
//         child: Material(
//           color: Colors.white,
//           child: InkWell(
//             onTap: openDetail,
//             child: IntrinsicHeight(
//               child: Row(
//                 crossAxisAlignment: CrossAxisAlignment.stretch,
//                 children: [
//                   Container(width: 4, color: statusColor),
//                   Expanded(
//                     child: Padding(
//                       padding: EdgeInsets.all(r.space(14)),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Row(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Expanded(
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Text(
//                                       'PINCODE',
//                                       style: TextStyle(
//                                         fontFamily: 'Poppins',
//                                         fontSize: r.fs(9.5),
//                                         fontWeight: FontWeight.w700,
//                                         color: AppColors.textMuted,
//                                         letterSpacing: 0.5,
//                                       ),
//                                     ),
//                                     SizedBox(height: 2),
//                                     Text(
//                                       pincodeNumber,
//                                       style: TextStyle(
//                                         fontFamily: 'Poppins',
//                                         fontSize: r.fs(17),
//                                         fontWeight: FontWeight.w700,
//                                         color: AppColors.accentBlue,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                               Column(
//                                 crossAxisAlignment: CrossAxisAlignment.end,
//                                 children: [
//                                   if (serviceMode.isNotEmpty)
//                                     _pillBadge(
//                                       r,
//                                       label: serviceMode,
//                                       color: AppColors.accentBlue,
//                                     ),
//                                   SizedBox(height: r.space(6)),
//                                   _pillBadge(
//                                     r,
//                                     label: status,
//                                     color: statusColor,
//                                   ),
//                                 ],
//                               ),
//                             ],
//                           ),
//                           SizedBox(height: r.space(12)),
//                           Wrap(
//                             spacing: 16,
//                             runSpacing: 8,
//                             children: [
//                               _metaItem(
//                                 r,
//                                 Icons.location_on_outlined,
//                                 localityName.isNotEmpty
//                                     ? '$areaName • $localityName'
//                                     : areaName,
//                               ),
//                               _metaItem(r, Icons.location_city_outlined, city),
//                               if (state.isNotEmpty)
//                                 _metaItem(r, Icons.map_outlined, state),
//                             ],
//                           ),
//                           SizedBox(height: r.space(12)),
//                           Divider(
//                             color: AppColors.borderColor.withOpacity(0.1),
//                             height: 1,
//                           ),
//                           SizedBox(height: r.space(10)),
//                           Row(
//                             children: [
//                               Expanded(
//                                 child: OutlinedButton.icon(
//                                   onPressed: openDetail,
//                                   style: OutlinedButton.styleFrom(
//                                     side: BorderSide(
//                                       color: AppColors.accentBlue.withOpacity(
//                                         0.4,
//                                       ),
//                                     ),
//                                     foregroundColor: AppColors.accentBlue,
//                                     padding: EdgeInsets.symmetric(
//                                       vertical: r.space(9),
//                                     ),
//                                     shape: RoundedRectangleBorder(
//                                       borderRadius: BorderRadius.circular(10),
//                                     ),
//                                   ),
//                                   icon: const Icon(
//                                     Icons.visibility_outlined,
//                                     size: 16,
//                                   ),
//                                   label: Text(
//                                     'View',
//                                     style: TextStyle(
//                                       fontFamily: 'Poppins',
//                                       fontSize: r.fs(12.5),
//                                       fontWeight: FontWeight.w600,
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                               SizedBox(width: r.space(8)),
//                               Container(
//                                 decoration: BoxDecoration(
//                                   color: Colors.red.withOpacity(0.08),
//                                   borderRadius: BorderRadius.circular(10),
//                                 ),
//                                 child: IconButton(
//                                   icon: const Icon(
//                                     Icons.delete_outline,
//                                     color: Colors.redAccent,
//                                     size: 19,
//                                   ),
//                                   onPressed: () => _confirmDelete(pincode),
//                                   padding: EdgeInsets.symmetric(
//                                     horizontal: r.space(10),
//                                     vertical: r.space(9),
//                                   ),
//                                   constraints: const BoxConstraints(),
//                                   visualDensity: VisualDensity.compact,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _pillBadge(
//     ResponsiveHelper r, {
//     required String label,
//     required Color color,
//   }) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
//       decoration: BoxDecoration(
//         color: color.withOpacity(0.12),
//         borderRadius: BorderRadius.circular(20),
//       ),
//       child: Text(
//         label,
//         style: TextStyle(
//           fontFamily: 'Poppins',
//           fontSize: r.fs(10.5),
//           fontWeight: FontWeight.w700,
//           color: color,
//         ),
//       ),
//     );
//   }

//   Widget _metaItem(ResponsiveHelper r, IconData icon, String text) {
//     return Row(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         Icon(icon, size: 13, color: AppColors.textMuted),
//         SizedBox(width: 4),
//         ConstrainedBox(
//           constraints: const BoxConstraints(maxWidth: 160),
//           child: Text(
//             text,
//             style: TextStyle(
//               fontFamily: 'Poppins',
//               fontSize: r.fs(11.5),
//               color: AppColors.textSecond,
//               fontWeight: FontWeight.w500,
//             ),
//             maxLines: 1,
//             overflow: TextOverflow.ellipsis,
//           ),
//         ),
//       ],
//     );
//   }
// }
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:vertical_living/services/pincode%20module/pincode_service.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/views/ProjectsDrawer/pincodemodule/initializepincodesreen.dart';
import 'package:vertical_living/views/ProjectsDrawer/pincodemodule/regional_audit_screen.dart';

class PincodeMasterScreen extends StatefulWidget {
  final String organizationId;

  const PincodeMasterScreen({super.key, required this.organizationId});

  @override
  State<PincodeMasterScreen> createState() => _PincodeMasterScreenState();
}

class _PincodeMasterScreenState extends State<PincodeMasterScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  final List<Map<String, dynamic>> _pincodes = [];

  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  String? _error;

  int _page = 1;
  final int _limit = 15;

  String? _selectedServiceStatus; // null = All Status
  String? _selectedUrbanClassification; // null = All

  // NOTE: exact enum values are inferred from the web UI dropdowns
  // (Service Status / Urban Classification). Confirm against backend and adjust.
  final List<String> _serviceStatusOptions = [
    'Serviceable',
    'Restricted',
    'Unserviceable',
  ];
  final List<String> _urbanClassificationOptions = [
    'Urban',
    'Semi-Urban',
    'Rural',
  ];

  @override
  void initState() {
    super.initState();
    _fetchPincodes(reset: true);
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      if (!_isLoadingMore && _hasMore && !_isLoading) {
        _fetchPincodes();
      }
    }
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _fetchPincodes(reset: true);
    });
  }

  Future<void> _fetchPincodes({bool reset = false}) async {
    if (reset) {
      _page = 1;
      _hasMore = true;
      setState(() {
        _isLoading = true;
        _error = null;
      });
    } else {
      setState(() => _isLoadingMore = true);
    }

    final response = await PincodeService.getAllPincodes(
      organizationId: widget.organizationId,
      page: _page,
      limit: _limit,
      search: _searchController.text.trim().isEmpty
          ? null
          : _searchController.text.trim(),
      serviceStatus: _selectedServiceStatus,
      urbanClassification: _selectedUrbanClassification,
    );

    if (!mounted) return;

    if (response['ok'] == true) {
      final List<dynamic> data = response['data'] ?? [];
      final pagination = response['pagination'];
      setState(() {
        if (reset) _pincodes.clear();
        _pincodes.addAll(data.cast<Map<String, dynamic>>());
        _isLoading = false;
        _isLoadingMore = false;
        if (pagination != null && pagination['hasMore'] != null) {
          _hasMore = pagination['hasMore'] == true;
        } else {
          _hasMore = data.length == _limit;
        }
        if (_hasMore) _page++;
      });
    } else {
      setState(() {
        _isLoading = false;
        _isLoadingMore = false;
        _error = response['message']?.toString() ?? 'Failed to load pincodes';
      });
    }
  }

  Future<void> _confirmDelete(Map<String, dynamic> pincode) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Delete Pincode',
          style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600),
        ),
        content: Text(
          'Remove ${pincode['pincode'] ?? ''} from the master list? This cannot be undone.',
          style: const TextStyle(
            fontFamily: 'Poppins',
            color: AppColors.textSecond,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Cancel',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.textSecond,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Delete',
              style: TextStyle(fontFamily: 'Poppins', color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final id = pincode['_id'] ?? pincode['id'];
    if (id == null) return;

    final response = await PincodeService.deletePincode(id.toString());
    if (!mounted) return;

    if (response['ok'] == true) {
      setState(() => _pincodes.removeWhere((p) => (p['_id'] ?? p['id']) == id));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Pincode deleted',
            style: TextStyle(fontFamily: 'Poppins'),
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            response['message']?.toString() ?? 'Delete failed',
            style: const TextStyle(fontFamily: 'Poppins'),
          ),
        ),
      );
    }
  }

  void _openFilterSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        String? tempStatus = _selectedServiceStatus;
        String? tempUrban = _selectedUrbanClassification;
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final r = ResponsiveHelper(ctx);
            return Padding(
              padding: EdgeInsets.fromLTRB(
                r.space(20),
                r.space(20),
                r.space(20),
                r.space(20) + MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Filters',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.fs(18),
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: r.space(16)),
                  Text(
                    'Service Status',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.fs(13),
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecond,
                    ),
                  ),
                  SizedBox(height: r.space(8)),
                  _buildDropdown<String?>(
                    value: tempStatus,
                    hint: 'All Status',
                    items: [null, ..._serviceStatusOptions],
                    labelBuilder: (v) => v ?? 'All Status',
                    onChanged: (v) => setSheetState(() => tempStatus = v),
                  ),
                  SizedBox(height: r.space(16)),
                  Text(
                    'Urban Classification',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.fs(13),
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecond,
                    ),
                  ),
                  SizedBox(height: r.space(8)),
                  _buildDropdown<String?>(
                    value: tempUrban,
                    hint: 'All',
                    items: [null, ..._urbanClassificationOptions],
                    labelBuilder: (v) => v ?? 'All',
                    onChanged: (v) => setSheetState(() => tempUrban = v),
                  ),
                  SizedBox(height: r.space(24)),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(
                              color: AppColors.borderColor,
                            ),
                            padding: EdgeInsets.symmetric(
                              vertical: r.space(14),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () {
                            setSheetState(() {
                              tempStatus = null;
                              tempUrban = null;
                            });
                          },
                          child: const Text(
                            'Reset',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              color: AppColors.accentBlue,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: r.space(12)),
                      Expanded(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: AppColors.gradient,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              padding: EdgeInsets.symmetric(
                                vertical: r.space(14),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: () {
                              setState(() {
                                _selectedServiceStatus = tempStatus;
                                _selectedUrbanClassification = tempUrban;
                              });
                              Navigator.pop(ctx);
                              _fetchPincodes(reset: true);
                            },
                            child: const Text(
                              'Apply',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDropdown<T>({
    required T value,
    required String hint,
    required List<T> items,
    required String Function(T) labelBuilder,
    required void Function(T?) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.bgItem,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.25)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: AppColors.textSecond,
          ),
          style: const TextStyle(
            fontFamily: 'Poppins',
            color: AppColors.textPrimary,
            fontSize: 14,
          ),
          items: items
              .map(
                (e) =>
                    DropdownMenuItem<T>(value: e, child: Text(labelBuilder(e))),
              )
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  // ── Blue-only palette: every non-critical status uses accentBlue.
  // Red is reserved strictly for "Unserviceable" (destructive/blocking state),
  // matching the app-wide rule that red = destructive only. ────────────────
  Color _statusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'unserviceable':
        return const Color(0xFFEF4444);
      default:
        return AppColors.accentBlue;
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);

    return Scaffold(
      backgroundColor: AppColors.bgMain,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: Container(
          decoration: const BoxDecoration(gradient: AppColors.gradient),
          child: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            centerTitle: false,
            iconTheme: const IconThemeData(color: Colors.white),
            title: Text(
              'Pincode Master',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: r.fs(18),
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.tune_rounded, color: Colors.white),
                tooltip: 'Filters',
                onPressed: _openFilterSheet,
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: DecoratedBox(
        decoration: BoxDecoration(
          gradient: AppColors.gradient,
          borderRadius: BorderRadius.circular(28),
        ),
        child: FloatingActionButton.extended(
          backgroundColor: Colors.transparent,
          elevation: 0,
          onPressed: () async {
            final created = await Navigator.push<bool>(
              context,
              MaterialPageRoute(
                builder: (_) => InitializePincodeScreen(
                  organizationId: widget.organizationId,
                ),
              ),
            );
            if (created == true) {
              _fetchPincodes(reset: true);
            }
          },
          icon: const Icon(Icons.add, color: Colors.white),
          label: const Text(
            'Add Pincode',
            style: TextStyle(
              fontFamily: 'Poppins',
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                r.space(16),
                r.space(16),
                r.space(16),
                r.space(8),
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    color: AppColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Pincode, Area, Taluk...',
                    hintStyle: const TextStyle(
                      fontFamily: 'Poppins',
                      color: AppColors.textMuted,
                      fontSize: 14,
                    ),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: AppColors.textMuted,
                    ),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(
                              Icons.close,
                              color: AppColors.textMuted,
                              size: 18,
                            ),
                            onPressed: () {
                              _searchController.clear();
                              _fetchPincodes(reset: true);
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ),
            if (_selectedServiceStatus != null ||
                _selectedUrbanClassification != null)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: r.space(16)),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Wrap(
                    spacing: 8,
                    children: [
                      if (_selectedServiceStatus != null)
                        Chip(
                          label: Text(
                            _selectedServiceStatus!,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 12,
                            ),
                          ),
                          backgroundColor: AppColors.bgItem,
                          onDeleted: () {
                            setState(() => _selectedServiceStatus = null);
                            _fetchPincodes(reset: true);
                          },
                        ),
                      if (_selectedUrbanClassification != null)
                        Chip(
                          label: Text(
                            _selectedUrbanClassification!,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 12,
                            ),
                          ),
                          backgroundColor: AppColors.bgItem,
                          onDeleted: () {
                            setState(() => _selectedUrbanClassification = null);
                            _fetchPincodes(reset: true);
                          },
                        ),
                    ],
                  ),
                ),
              ),
            Expanded(child: _buildBody(r)),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(ResponsiveHelper r) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.accentBlue),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              color: AppColors.textMuted,
              size: 40,
            ),
            SizedBox(height: r.space(12)),
            Text(
              _error!,
              style: const TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.textSecond,
              ),
            ),
            SizedBox(height: r.space(12)),
            TextButton(
              onPressed: () => _fetchPincodes(reset: true),
              child: const Text(
                'Retry',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  color: AppColors.accentBlue,
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (_pincodes.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.location_off_outlined,
              color: AppColors.textMuted,
              size: 40,
            ),
            SizedBox(height: r.space(12)),
            const Text(
              'No pincodes found',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.textSecond,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.accentBlue,
      onRefresh: () => _fetchPincodes(reset: true),
      child: ListView.builder(
        controller: _scrollController,
        padding: EdgeInsets.fromLTRB(
          r.space(16),
          r.space(8),
          r.space(16),
          r.space(24),
        ),
        itemCount: _pincodes.length + (_isLoadingMore ? 1 : 0),
        itemBuilder: (ctx, index) {
          if (index >= _pincodes.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: CircularProgressIndicator(color: AppColors.accentBlue),
              ),
            );
          }
          return _buildPincodeCard(_pincodes[index], r);
        },
      ),
    );
  }

  // ── Card — restyled to match the Procurement page's card language:
  // colored left accent strip, badges top-right, icon+text meta row,
  // bottom action row with a View button + delete icon. ──────────────────
  Widget _buildPincodeCard(Map<String, dynamic> pincode, ResponsiveHelper r) {
    final String pincodeNumber = pincode['pincode']?.toString() ?? '-';
    final String state = pincode['state']?.toString() ?? '';
    final String areaName = pincode['areaName']?.toString() ?? '-';
    final String localityName = pincode['localityName']?.toString() ?? '';
    final String city =
        (pincode['district'] ?? pincode['city'])?.toString() ?? '-';
    final String serviceMode = pincode['serviceMode']?.toString() ?? '';
    final String status =
        (pincode['serviceStatus'] ?? pincode['availability'])?.toString() ??
        '-';
    final statusColor = _statusColor(status);

    void openDetail() async {
      final id = pincode['_id'] ?? pincode['id'];
      if (id == null) return;
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => RegionalAuditScreen(
            organizationId: widget.organizationId,
            pincodeId: id.toString(),
          ),
        ),
      );
      _fetchPincodes(reset: true);
    }

    return Container(
      margin: EdgeInsets.only(bottom: r.space(12)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Material(
          color: Colors.white,
          child: InkWell(
            onTap: openDetail,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(width: 4, color: statusColor),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.all(r.space(14)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'PINCODE',
                                      style: TextStyle(
                                        fontFamily: 'Poppins',
                                        fontSize: r.fs(9.5),
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textMuted,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                    SizedBox(height: 2),
                                    Text(
                                      pincodeNumber,
                                      style: TextStyle(
                                        fontFamily: 'Poppins',
                                        fontSize: r.fs(17),
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.accentBlue,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  if (serviceMode.isNotEmpty)
                                    _pillBadge(
                                      r,
                                      label: serviceMode,
                                      color: AppColors.accentBlue,
                                    ),
                                  SizedBox(height: r.space(6)),
                                  _pillBadge(
                                    r,
                                    label: status,
                                    color: statusColor,
                                  ),
                                ],
                              ),
                            ],
                          ),
                          SizedBox(height: r.space(12)),
                          Wrap(
                            spacing: 16,
                            runSpacing: 8,
                            children: [
                              _metaItem(
                                r,
                                Icons.location_on_outlined,
                                localityName.isNotEmpty
                                    ? '$areaName • $localityName'
                                    : areaName,
                              ),
                              _metaItem(r, Icons.location_city_outlined, city),
                              if (state.isNotEmpty)
                                _metaItem(r, Icons.map_outlined, state),
                            ],
                          ),
                          SizedBox(height: r.space(12)),
                          Divider(
                            color: AppColors.borderColor.withOpacity(0.1),
                            height: 1,
                          ),
                          SizedBox(height: r.space(10)),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: openDetail,
                                  style: OutlinedButton.styleFrom(
                                    side: BorderSide(
                                      color: AppColors.accentBlue.withOpacity(
                                        0.4,
                                      ),
                                    ),
                                    foregroundColor: AppColors.accentBlue,
                                    padding: EdgeInsets.symmetric(
                                      vertical: r.space(9),
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  icon: const Icon(
                                    Icons.visibility_outlined,
                                    size: 16,
                                  ),
                                  label: Text(
                                    'View',
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: r.fs(12.5),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(width: r.space(8)),
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.red.withOpacity(0.08),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: IconButton(
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: Colors.redAccent,
                                    size: 19,
                                  ),
                                  onPressed: () => _confirmDelete(pincode),
                                  padding: EdgeInsets.symmetric(
                                    horizontal: r.space(10),
                                    vertical: r.space(9),
                                  ),
                                  constraints: const BoxConstraints(),
                                  visualDensity: VisualDensity.compact,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _pillBadge(
    ResponsiveHelper r, {
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: r.fs(10.5),
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }

  Widget _metaItem(ResponsiveHelper r, IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: AppColors.textMuted),
        SizedBox(width: 4),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 160),
          child: Text(
            text,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: r.fs(11.5),
              color: AppColors.textSecond,
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
