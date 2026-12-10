// import 'package:flutter/material.dart';
// import 'package:vertical_living/views/ProjectsDrawer/procurement_details_page.dart';

// import 'package:vertical_living/models/organization.dart';
// import 'package:vertical_living/models/user_role.dart';
// import 'package:vertical_living/services/core/api_service_auth.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'package:vertical_living/theme/app_colors.dart';

// import '../../services/procurement/procurement_apis.dart';

// class ProcurementListPage extends StatefulWidget {
//   final Organization organization;
//   final UserRole userRole;

//   const ProcurementListPage({
//     Key? key,
//     required this.organization,
//     required this.userRole,
//   }) : super(key: key);

//   @override
//   State<ProcurementListPage> createState() => _ProcurementListPageState();
// }

// class _ProcurementListPageState extends State<ProcurementListPage> {
//   bool _loading = true;
//   bool _filtersExpanded = true;

//   List<Map<String, dynamic>> _projects = [];
//   String _selectedProjectId = '';
//   bool _loadingProjects = true;

//   List<Map<String, dynamic>> _procurements = [];

//   bool get _canManage =>
//       widget.userRole == UserRole.owner ||
//       widget.userRole == UserRole.staff ||
//       widget.userRole == UserRole.cto;

//   @override
//   void initState() {
//     super.initState();
//     _initialize();
//   }

//   Future<void> _initialize() async {
//     await _loadProjects();

//     if (_selectedProjectId != null) {
//       await _loadProcurements();
//     } else {
//       setState(() => _loading = false);
//     }
//   }

//   Future<void> _loadProjects() async {
//     final api = ApiService();

//     setState(() => _loadingProjects = true);

//     try {
//       final res = await api.getProjects(widget.organization.id);

//       if (!mounted) return;

//       if (res.success && res.data != null) {
//         final projects = List<Map<String, dynamic>>.from(res.data!);

//         setState(() {
//           _projects = projects;

//           if (projects.isNotEmpty) {
//             _selectedProjectId = projects.first['_id']!.toString();
//           }

//           _loadingProjects = false;
//         });
//       } else {
//         setState(() {
//           _loadingProjects = false;
//           _loading = false;
//         });

//         ToastHelper.showError(res.message ?? 'Failed to load projects');
//       }
//     } catch (e) {
//       setState(() {
//         _loadingProjects = false;
//         _loading = false;
//       });

//       print(e);
//     }
//   }

//   Future<void> _loadProcurements() async {
//     print("LOAD PROCUREMENT CALLED");
//     print(_selectedProjectId);
//     print(widget.organization.id);
//     setState(() => _loading = true);
//     final res = await ProcurementApiService.getAllProcurements(
//       projectId: _selectedProjectId.isEmpty ? null : _selectedProjectId,
//       organizationId: widget.organization.id,
//     );
//     if (!mounted) return;
//     if (res.success && res.data != null) {
//       setState(() {
//         _procurements = List<Map<String, dynamic>>.from(res.data!);
//         _loading = false;
//       });
//     } else {
//       setState(() => _loading = false);
//       ToastHelper.showError(res.message ?? 'Failed to load procurements');
//     }
//   }

//   void _clearFilters() {
//     setState(() => _selectedProjectId = '');
//     _loadProcurements();
//   }

//   Future<void> _confirmDelete(String id) async {
//     final ok = await showDialog<bool>(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         backgroundColor: AppColors.bgCard,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//         titlePadding: EdgeInsets.zero,
//         title: Container(
//           padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//           decoration: const BoxDecoration(
//             gradient: AppColors.gradient,
//             borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
//           ),
//           child: Row(
//             children: [
//               const Expanded(
//                 child: Text(
//                   'Delete Procurement',
//                   style: TextStyle(
//                     fontFamily: 'Poppins',
//                     fontWeight: FontWeight.w600,
//                     fontSize: 15,
//                     color: Colors.white,
//                   ),
//                   maxLines: 1,
//                   overflow: TextOverflow.ellipsis,
//                 ),
//               ),
//               GestureDetector(
//                 onTap: () => Navigator.pop(ctx, false),
//                 child: const Icon(Icons.close, color: Colors.white, size: 18),
//               ),
//             ],
//           ),
//         ),
//         content: const Text(
//           'Are you sure you want to delete this procurement?',
//           style: TextStyle(
//             fontFamily: 'Poppins',
//             fontSize: 13,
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
//           GestureDetector(
//             onTap: () => Navigator.pop(ctx, true),
//             child: Container(
//               padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//               decoration: BoxDecoration(
//                 color: const Color(0xFFEF4444),
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               child: const Text(
//                 'Delete',
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   color: Colors.white,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//     if (ok == true) {
//       final res = await ProcurementApiService.deleteProcurement(
//         procurementId: id,
//       );
//       if (res.success) {
//         ToastHelper.showSuccess('Item deleted successfully');
//         _loadProcurements();
//       } else {
//         ToastHelper.showError(res.message ?? 'Failed to delete item');
//       }
//     }
//   }

//   // ── BUILD ─────────────────────────────────────────────────────────────────

//   @override
//   Widget build(BuildContext context) {
//     final r = ResponsiveHelper(context);

//     return Scaffold(
//       backgroundColor: AppColors.bgItem,

//       // ── GRADIENT APPBAR ──────────────────────────────────────────────────
//       appBar: PreferredSize(
//         preferredSize: const Size.fromHeight(70),
//         child: Container(
//           decoration: const BoxDecoration(
//             gradient: LinearGradient(
//               begin: Alignment.topLeft,
//               end: Alignment.bottomRight,
//               colors: [Color(0xFF4B75F0), Color(0xFF6B9BFF), Color(0xFFA8C0FF)],
//             ),
//             borderRadius: BorderRadius.only(
//               bottomLeft: Radius.circular(24),
//               bottomRight: Radius.circular(24),
//             ),
//           ),
//           child: SafeArea(
//             child: Stack(
//               clipBehavior: Clip.hardEdge,
//               children: [
//                 // Decorative rings
//                 Positioned(
//                   right: -30,
//                   top: -30,
//                   child: Container(
//                     width: 120,
//                     height: 120,
//                     decoration: BoxDecoration(
//                       shape: BoxShape.circle,
//                       border: Border.all(
//                         color: Colors.white.withOpacity(0.12),
//                         width: 1,
//                       ),
//                     ),
//                   ),
//                 ),
//                 Positioned(
//                   right: 30,
//                   top: 10,
//                   child: Container(
//                     width: 60,
//                     height: 60,
//                     decoration: BoxDecoration(
//                       shape: BoxShape.circle,
//                       border: Border.all(
//                         color: Colors.white.withOpacity(0.08),
//                         width: 1,
//                       ),
//                     ),
//                   ),
//                 ),
//                 // Content
//                 Padding(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 16,
//                     vertical: 12,
//                   ),
//                   child: Row(
//                     children: [
//                       // Back button
//                       GestureDetector(
//                         onTap: () => Navigator.pop(context),
//                         child: Container(
//                           width: 38,
//                           height: 38,
//                           decoration: BoxDecoration(
//                             color: Colors.white.withOpacity(0.18),
//                             borderRadius: BorderRadius.circular(12),
//                             border: Border.all(
//                               color: Colors.white.withOpacity(0.25),
//                             ),
//                           ),
//                           child: const Icon(
//                             Icons.arrow_back_ios_new_rounded,
//                             color: Colors.white,
//                             size: 16,
//                           ),
//                         ),
//                       ),
//                       const SizedBox(width: 12),
//                       // Cart icon
//                       Container(
//                         width: 36,
//                         height: 36,
//                         decoration: BoxDecoration(
//                           color: Colors.white.withOpacity(0.2),
//                           borderRadius: BorderRadius.circular(10),
//                         ),
//                         child: const Icon(
//                           Icons.shopping_cart_outlined,
//                           color: Colors.white,
//                           size: 18,
//                         ),
//                       ),
//                       const SizedBox(width: 10),
//                       const Expanded(
//                         child: Text(
//                           'Procurement',
//                           style: TextStyle(
//                             fontFamily: 'Poppins',
//                             fontSize: 18,
//                             fontWeight: FontWeight.w700,
//                             color: Colors.white,
//                             letterSpacing: -0.3,
//                           ),
//                           maxLines: 1,
//                           overflow: TextOverflow.ellipsis,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),

//       // ── BODY ─────────────────────────────────────────────────────────────
//       body: RefreshIndicator(
//         color: AppColors.accentBlue,
//         onRefresh: _loadProcurements,
//         child: SingleChildScrollView(
//           physics: const AlwaysScrollableScrollPhysics(),
//           padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // Filter card
//               _buildFiltersCard(r),
//               const SizedBox(height: 16),

//               // Loading / empty / list
//               if (_loading)
//                 const SizedBox(
//                   height: 300,
//                   child: Center(
//                     child: CircularProgressIndicator(
//                       color: AppColors.accentBlue,
//                     ),
//                   ),
//                 )
//               else if (_procurements.isEmpty)
//                 SizedBox(
//                   height: 300,
//                   child: Center(
//                     child: Column(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         Container(
//                           width: 70,
//                           height: 70,
//                           decoration: BoxDecoration(
//                             color: Colors.white,
//                             borderRadius: BorderRadius.circular(20),
//                             border: Border.all(color: const Color(0xFFE0E7FF)),
//                             boxShadow: [
//                               BoxShadow(
//                                 color: AppColors.accentBlue.withOpacity(0.08),
//                                 blurRadius: 12,
//                                 offset: const Offset(0, 4),
//                               ),
//                             ],
//                           ),
//                           child: const Icon(
//                             Icons.inbox_outlined,
//                             size: 34,
//                             color: AppColors.textMuted,
//                           ),
//                         ),
//                         const SizedBox(height: 14),
//                         const Text(
//                           'No procurement records found',
//                           style: TextStyle(
//                             fontFamily: 'Poppins',
//                             fontSize: 14,
//                             fontWeight: FontWeight.w600,
//                             color: AppColors.textSecond,
//                           ),
//                           textAlign: TextAlign.center,
//                         ),
//                       ],
//                     ),
//                   ),
//                 )
//               else
//                 GridView.builder(
//                   shrinkWrap: true,
//                   physics: const NeverScrollableScrollPhysics(),
//                   itemCount: _procurements.length,
//                   gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//                     crossAxisCount: r.getAdaptiveColumns(
//                       mobileColumns: 1,
//                       tabletColumns: 2,
//                       desktopColumns: 3,
//                     ),
//                     crossAxisSpacing: 12,
//                     mainAxisSpacing: 12,
//                     childAspectRatio: r.isMobile ? 2.4 : 2.0,
//                   ),
//                   itemBuilder: (ctx, i) =>
//                       _buildProcurementCard(r, _procurements[i]),
//                 ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   // ── FILTER CARD ───────────────────────────────────────────────────────────

//   Widget _buildFiltersCard(ResponsiveHelper r) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(18),
//         border: Border.all(color: const Color(0xFFE0E7FF), width: 0.5),
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.accentBlue.withOpacity(0.06),
//             blurRadius: 12,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           // Header row
//           GestureDetector(
//             onTap: () => setState(() => _filtersExpanded = !_filtersExpanded),
//             child: Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//               child: Row(
//                 children: [
//                   Container(
//                     width: 32,
//                     height: 32,
//                     decoration: BoxDecoration(
//                       color: AppColors.bgItem,
//                       borderRadius: BorderRadius.circular(9),
//                     ),
//                     child: const Icon(
//                       Icons.filter_alt_outlined,
//                       color: AppColors.accentBlue,
//                       size: 17,
//                     ),
//                   ),
//                   const SizedBox(width: 10),
//                   const Text(
//                     'Filters',
//                     style: TextStyle(
//                       fontFamily: 'Poppins',
//                       fontWeight: FontWeight.w700,
//                       fontSize: 14,
//                       color: AppColors.textPrimary,
//                     ),
//                   ),
//                   const Spacer(),
//                   if (_selectedProjectId != null)
//                     GestureDetector(
//                       onTap: _clearFilters,
//                       child: Container(
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 10,
//                           vertical: 4,
//                         ),
//                         decoration: BoxDecoration(
//                           color: AppColors.bgItem,
//                           borderRadius: BorderRadius.circular(99),
//                           border: Border.all(color: const Color(0xFFE0E7FF)),
//                         ),
//                         child: const Text(
//                           'Clear All',
//                           style: TextStyle(
//                             fontFamily: 'Poppins',
//                             fontSize: 11,
//                             color: AppColors.accentBlue,
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
//                       ),
//                     ),
//                   const SizedBox(width: 8),
//                   AnimatedRotation(
//                     turns: _filtersExpanded ? 0.5 : 0,
//                     duration: const Duration(milliseconds: 200),
//                     child: const Icon(
//                       Icons.keyboard_arrow_down_rounded,
//                       color: AppColors.textMuted,
//                       size: 22,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),

//           // Expandable content
//           AnimatedCrossFade(
//             firstChild: const SizedBox(width: double.infinity, height: 0),
//             secondChild: Column(
//               mainAxisSize: MainAxisSize.min,
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const Divider(height: 1, color: Color(0xFFEEF2FF)),
//                 Padding(
//                   padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       const Text(
//                         'SELECT PROJECT',
//                         style: TextStyle(
//                           fontFamily: 'Poppins',
//                           fontSize: 10,
//                           fontWeight: FontWeight.w700,
//                           color: AppColors.textMuted,
//                           letterSpacing: 0.07,
//                         ),
//                       ),
//                       const SizedBox(height: 8),
//                       IgnorePointer(
//                         ignoring: _loadingProjects,
//                         child: DropdownButtonFormField<String>(
//                           value: _selectedProjectId,
//                           isExpanded: true,
//                           icon: const Icon(
//                             Icons.keyboard_arrow_down_rounded,
//                             color: AppColors.accentBlue,
//                             size: 20,
//                           ),
//                           hint: const Text(
//                             'All Projects',
//                             style: TextStyle(
//                               fontFamily: 'Poppins',
//                               fontSize: 13,
//                               color: AppColors.textMuted,
//                             ),
//                           ),
//                           style: const TextStyle(
//                             fontFamily: 'Poppins',
//                             fontSize: 13,
//                             color: AppColors.textPrimary,
//                           ),
//                           decoration: InputDecoration(
//                             filled: true,
//                             fillColor: AppColors.bgItem,
//                             contentPadding: const EdgeInsets.symmetric(
//                               horizontal: 14,
//                               vertical: 12,
//                             ),
//                             border: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(12),
//                               borderSide: BorderSide.none,
//                             ),
//                             focusedBorder: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(12),
//                               borderSide: const BorderSide(
//                                 color: AppColors.borderColor,
//                                 width: 1.5,
//                               ),
//                             ),
//                           ),
//                           items: [
//                             const DropdownMenuItem(
//                               value: '',
//                               child: Text(
//                                 'All Projects',
//                                 style: TextStyle(fontFamily: 'Poppins'),
//                               ),
//                             ),
//                             ..._projects.map((p) {
//                               final id = p['_id']?.toString();
//                               final name =
//                                   (p['name'] ?? p['projectName'] ?? 'Project')
//                                       .toString();
//                               return DropdownMenuItem<String>(
//                                 value: id,
//                                 child: Text(
//                                   name,
//                                   overflow: TextOverflow.ellipsis,
//                                   maxLines: 1,
//                                   style: const TextStyle(fontFamily: 'Poppins'),
//                                 ),
//                               );
//                             }),
//                           ],
//                           onChanged: (val) {
//                             setState(() => _selectedProjectId = val!);
//                             _loadProcurements();
//                           },
//                         ),
//                       ),
//                       if (_loadingProjects)
//                         const Padding(
//                           padding: EdgeInsets.only(top: 8),
//                           child: LinearProgressIndicator(
//                             minHeight: 2,
//                             color: AppColors.accentBlue,
//                             backgroundColor: AppColors.bgItem,
//                           ),
//                         ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//             crossFadeState: _filtersExpanded
//                 ? CrossFadeState.showSecond
//                 : CrossFadeState.showFirst,
//             duration: const Duration(milliseconds: 220),
//           ),
//         ],
//       ),
//     );
//   }

//   // ── PROCUREMENT CARD ──────────────────────────────────────────────────────

//   Widget _buildProcurementCard(ResponsiveHelper r, Map<String, dynamic> p) {
//     final id = p['_id'] as String;
//     final refId = (p['refPdfId'] ?? '').toString();
//     final refLabel = refId.isEmpty ? '-' : refId.split('-pdf').first;
//     final shopName = (p['shopDetails']?['shopName'] ?? '').toString();
//     final siteName = (p['deliveryLocationDetails']?['siteName'] ?? '')
//         .toString();
//     final totalCost = (p['totalCost'] ?? 0) as num;

//     return GestureDetector(
//       onTap: () async {
//         final refreshed = await Navigator.of(context).push<bool>(
//           MaterialPageRoute(
//             builder: (_) => ProcurementDetailPage(
//               procurementId: id,
//               organization: widget.organization,
//               userRole: widget.userRole,
//             ),
//           ),
//         );
//         if (refreshed == true) _loadProcurements();
//       },
//       child: Container(
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(18),
//           border: Border.all(color: const Color(0xFFE0E7FF), width: 0.5),
//           boxShadow: [
//             BoxShadow(
//               color: AppColors.accentBlue.withOpacity(0.06),
//               blurRadius: 10,
//               offset: const Offset(0, 3),
//             ),
//           ],
//         ),
//         child: IntrinsicHeight(
//           child: Row(
//             crossAxisAlignment: CrossAxisAlignment.stretch,
//             children: [
//               // Left rail
//               Container(
//                 width: 4,
//                 decoration: const BoxDecoration(
//                   gradient: AppColors.gradient,
//                   borderRadius: BorderRadius.only(
//                     topLeft: Radius.circular(18),
//                     bottomLeft: Radius.circular(18),
//                   ),
//                 ),
//               ),
//               // Content
//               Expanded(
//                 child: Padding(
//                   padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       // Ref + Cost
//                       Row(
//                         children: [
//                           Flexible(
//                             child: Container(
//                               padding: const EdgeInsets.symmetric(
//                                 horizontal: 8,
//                                 vertical: 3,
//                               ),
//                               decoration: BoxDecoration(
//                                 color: AppColors.bgItem,
//                                 borderRadius: BorderRadius.circular(6),
//                               ),
//                               child: Text(
//                                 'Ref: $refLabel',
//                                 style: const TextStyle(
//                                   fontFamily: 'Poppins',
//                                   fontSize: 11,
//                                   fontWeight: FontWeight.w700,
//                                   color: AppColors.accentBlue,
//                                 ),
//                                 maxLines: 1,
//                                 overflow: TextOverflow.ellipsis,
//                               ),
//                             ),
//                           ),
//                           const SizedBox(width: 8),
//                           Container(
//                             padding: const EdgeInsets.symmetric(
//                               horizontal: 8,
//                               vertical: 3,
//                             ),
//                             decoration: BoxDecoration(
//                               color: const Color(0xFFECFDF5),
//                               borderRadius: BorderRadius.circular(6),
//                             ),
//                             child: Text(
//                               '₹ $totalCost',
//                               style: const TextStyle(
//                                 fontFamily: 'Poppins',
//                                 fontSize: 11,
//                                 fontWeight: FontWeight.w700,
//                                 color: Color(0xFF10B981),
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),

//                       const SizedBox(height: 8),

//                       // Shop
//                       Row(
//                         children: [
//                           const Icon(
//                             Icons.storefront_outlined,
//                             size: 12,
//                             color: AppColors.textMuted,
//                           ),
//                           const SizedBox(width: 5),
//                           Expanded(
//                             child: Text(
//                               shopName.isEmpty ? '-' : shopName,
//                               maxLines: 1,
//                               overflow: TextOverflow.ellipsis,
//                               style: const TextStyle(
//                                 fontFamily: 'Poppins',
//                                 fontSize: 12,
//                                 fontWeight: FontWeight.w600,
//                                 color: AppColors.textPrimary,
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),

//                       const SizedBox(height: 4),

//                       // Site
//                       Row(
//                         children: [
//                           const Icon(
//                             Icons.location_on_outlined,
//                             size: 12,
//                             color: AppColors.textMuted,
//                           ),
//                           const SizedBox(width: 5),
//                           Expanded(
//                             child: Text(
//                               siteName.isEmpty ? '-' : siteName,
//                               maxLines: 1,
//                               overflow: TextOverflow.ellipsis,
//                               style: const TextStyle(
//                                 fontFamily: 'Poppins',
//                                 fontSize: 11,
//                                 color: AppColors.textSecond,
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),

//                       const Spacer(),

//                       // Actions
//                       Row(
//                         children: [
//                           GestureDetector(
//                             onTap: () async {
//                               final refreshed = await Navigator.of(context)
//                                   .push<bool>(
//                                     MaterialPageRoute(
//                                       builder: (_) => ProcurementDetailPage(
//                                         procurementId: id,
//                                         organization: widget.organization,
//                                         userRole: widget.userRole,
//                                       ),
//                                     ),
//                                   );
//                               if (refreshed == true) _loadProcurements();
//                             },
//                             child: Container(
//                               padding: const EdgeInsets.symmetric(
//                                 horizontal: 12,
//                                 vertical: 6,
//                               ),
//                               decoration: BoxDecoration(
//                                 color: AppColors.bgItem,
//                                 borderRadius: BorderRadius.circular(8),
//                                 border: Border.all(
//                                   color: const Color(0xFFE0E7FF),
//                                 ),
//                               ),
//                               child: const Text(
//                                 'View',
//                                 style: TextStyle(
//                                   fontFamily: 'Poppins',
//                                   fontSize: 11,
//                                   fontWeight: FontWeight.w600,
//                                   color: AppColors.accentBlue,
//                                 ),
//                               ),
//                             ),
//                           ),
//                           const Spacer(),
//                           if (_canManage)
//                             GestureDetector(
//                               onTap: () => _confirmDelete(id),
//                               child: Container(
//                                 padding: const EdgeInsets.symmetric(
//                                   horizontal: 12,
//                                   vertical: 6,
//                                 ),
//                                 decoration: BoxDecoration(
//                                   color: const Color(0xFFFEF2F2),
//                                   borderRadius: BorderRadius.circular(8),
//                                   border: Border.all(
//                                     color: const Color(0xFFFEE2E2),
//                                   ),
//                                 ),
//                                 child: const Row(
//                                   mainAxisSize: MainAxisSize.min,
//                                   children: [
//                                     Icon(
//                                       Icons.delete_outline_rounded,
//                                       size: 13,
//                                       color: Color(0xFFEF4444),
//                                     ),
//                                     SizedBox(width: 4),
//                                     Text(
//                                       'Delete',
//                                       style: TextStyle(
//                                         fontFamily: 'Poppins',
//                                         fontSize: 11,
//                                         fontWeight: FontWeight.w600,
//                                         color: Color(0xFFEF4444),
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:vertical_living/views/ProjectsDrawer/procurement_details_page.dart';

import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/theme/app_colors.dart';

import '../../services/procurement/procurement_apis.dart';

class ProcurementListPage extends StatefulWidget {
  final Organization organization;
  final UserRole userRole;

  const ProcurementListPage({
    Key? key,
    required this.organization,
    required this.userRole,
  }) : super(key: key);

  @override
  State<ProcurementListPage> createState() => _ProcurementListPageState();
}

class _ProcurementListPageState extends State<ProcurementListPage> {
  bool _loading = true;
  bool _filtersExpanded = true;

  List<Map<String, dynamic>> _projects = [];
  String _selectedProjectId = '';
  bool _loadingProjects = true;

  List<Map<String, dynamic>> _procurements = [];

  bool get _canManage =>
      widget.userRole == UserRole.owner ||
      widget.userRole == UserRole.staff ||
      widget.userRole == UserRole.cto;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    await _loadProjects();
    await _loadProcurements();
  }

  Future<void> _loadProjects() async {
    final api = ApiService();
    setState(() => _loadingProjects = true);
    try {
      final res = await api.getProjects(widget.organization.id);
      if (!mounted) return;
      if (res.success && res.data != null) {
        final projects = List<Map<String, dynamic>>.from(res.data!);
        setState(() {
          _projects = projects;
          if (projects.isNotEmpty) {
            _selectedProjectId = projects.first['_id']!.toString();
          }
          _loadingProjects = false;
        });
      } else {
        setState(() {
          _loadingProjects = false;
          _loading = false;
        });
        ToastHelper.showError(res.message ?? 'Failed to load projects');
      }
    } catch (e) {
      setState(() {
        _loadingProjects = false;
        _loading = false;
      });
      debugPrint(e.toString());
    }
  }

  Future<void> _loadProcurements() async {
    setState(() => _loading = true);
    try {
      final res = await ProcurementApiService.getAllProcurements(
        projectId: _selectedProjectId.isEmpty ? null : _selectedProjectId,
        organizationId: widget.organization.id,
      );
      if (!mounted) return;
      if (res.success && res.data != null) {
        setState(() {
          _procurements = List<Map<String, dynamic>>.from(res.data!);
          _loading = false;
        });
      } else {
        setState(() => _loading = false);
        ToastHelper.showError(res.message ?? 'Failed to load procurements');
      }
    } catch (e) {
      if (mounted) setState(() => _loading = false);
      debugPrint(e.toString());
    }
  }

  void _clearFilters() {
    setState(() => _selectedProjectId = '');
    _loadProcurements();
  }

  Future<void> _confirmDelete(String id) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        titlePadding: EdgeInsets.zero,
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(
            gradient: AppColors.gradient,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Delete Procurement',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    color: Colors.white,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.pop(ctx, false),
                child: const Icon(Icons.close, color: Colors.white, size: 18),
              ),
            ],
          ),
        ),
        content: const Text(
          'Are you sure you want to delete this procurement?',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 13,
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
          GestureDetector(
            onTap: () => Navigator.pop(ctx, true),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFEF4444),
                borderRadius: BorderRadius.circular(10),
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
    );
    if (ok == true) {
      final res = await ProcurementApiService.deleteProcurement(
        procurementId: id,
      );
      if (res.success) {
        ToastHelper.showSuccess('Item deleted successfully');
        _loadProcurements();
      } else {
        ToastHelper.showError(res.message ?? 'Failed to delete item');
      }
    }
  }

  // ── BUILD ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgItem,
      appBar: _buildAppBar(),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.accentBlue,
          onRefresh: _loadProcurements,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildFiltersCard(),
                const SizedBox(height: 16),
                if (_loading)
                  const SizedBox(
                    height: 300,
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColors.accentBlue,
                      ),
                    ),
                  )
                else if (_procurements.isEmpty)
                  _buildEmptyState()
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _procurements.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, i) =>
                        _buildProcurementCard(_procurements[i]),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── APP BAR ────────────────────────────────────────────────────────────────

  PreferredSizeWidget _buildAppBar() => AppBar(
    backgroundColor: Colors.white,
    elevation: 0,
    leading: IconButton(
      icon: const Icon(Icons.arrow_back, color: AppColors.textSecond),
      onPressed: () => Navigator.pop(context),
    ),
    titleSpacing: 0,
    title: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Procurement',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        ShaderMask(
          shaderCallback: (b) => AppColors.gradient.createShader(b),
          child: const Text(
            'Purchase orders & material tracking',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 10,
              color: Colors.white,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ],
    ),
    bottom: PreferredSize(
      preferredSize: const Size.fromHeight(1),
      child: Container(
        height: 1,
        color: AppColors.borderColor.withOpacity(0.12),
      ),
    ),
  );

  // ── FILTER CARD ────────────────────────────────────────────────────────────

  Widget _buildFiltersCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE0E7FF), width: 0.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.accentBlue.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: () => setState(() => _filtersExpanded = !_filtersExpanded),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.bgItem,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: const Icon(
                      Icons.filter_alt_outlined,
                      color: AppColors.accentBlue,
                      size: 17,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'Filters',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  if (_selectedProjectId.isNotEmpty)
                    GestureDetector(
                      onTap: _clearFilters,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.bgItem,
                          borderRadius: BorderRadius.circular(99),
                          border: Border.all(color: const Color(0xFFE0E7FF)),
                        ),
                        child: const Text(
                          'Clear All',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 11,
                            color: AppColors.accentBlue,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(width: 8),
                  AnimatedRotation(
                    turns: _filtersExpanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AppColors.textMuted,
                      size: 22,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox(width: double.infinity, height: 0),
            secondChild: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Divider(height: 1, color: Color(0xFFEEF2FF)),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'SELECT PROJECT',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textMuted,
                          letterSpacing: 0.07,
                        ),
                      ),
                      const SizedBox(height: 8),
                      IgnorePointer(
                        ignoring: _loadingProjects,
                        child: DropdownButtonFormField<String>(
                          value: _selectedProjectId.isEmpty
                              ? null
                              : _selectedProjectId,
                          isExpanded: true,
                          icon: const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: AppColors.accentBlue,
                            size: 20,
                          ),
                          hint: const Text(
                            'All Projects',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 13,
                              color: AppColors.textMuted,
                            ),
                          ),
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 13,
                            color: AppColors.textPrimary,
                          ),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: AppColors.bgItem,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: AppColors.borderColor,
                                width: 1.5,
                              ),
                            ),
                          ),
                          items: [
                            const DropdownMenuItem(
                              value: '',
                              child: Text(
                                'All Projects',
                                style: TextStyle(fontFamily: 'Poppins'),
                              ),
                            ),
                            ..._projects.map((p) {
                              final id = p['_id']?.toString();
                              final name =
                                  (p['name'] ?? p['projectName'] ?? 'Project')
                                      .toString();
                              return DropdownMenuItem<String>(
                                value: id,
                                child: Text(
                                  name,
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                  style: const TextStyle(fontFamily: 'Poppins'),
                                ),
                              );
                            }),
                          ],
                          onChanged: (val) {
                            setState(() => _selectedProjectId = val ?? '');
                            _loadProcurements();
                          },
                        ),
                      ),
                      if (_loadingProjects)
                        const Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: LinearProgressIndicator(
                            minHeight: 2,
                            color: AppColors.accentBlue,
                            backgroundColor: AppColors.bgItem,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            crossFadeState: _filtersExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 220),
          ),
        ],
      ),
    );
  }

  // ── EMPTY STATE ────────────────────────────────────────────────────────────

  Widget _buildEmptyState() => Center(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 60),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              gradient: AppColors.gradient,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: AppColors.accentBlue.withOpacity(0.25),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: const Icon(
              Icons.shopping_cart_outlined,
              color: Colors.white,
              size: 34,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'No Procurement Records',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          const Text(
            'No procurement records found for the selected project.',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 12,
              color: AppColors.textMuted,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );

  // ── PROCUREMENT CARD ───────────────────────────────────────────────────────

  Widget _buildProcurementCard(Map<String, dynamic> p) {
    // Safe field extraction — handles projectId as object OR string
    final String id = (p['_id'] ?? '').toString();
    final String procNo = (p['procurementNumber'] ?? '').toString();

    final dynamic rawProject = p['projectId'];
    final String projectName = (rawProject is Map)
        ? (rawProject['projectName'] ?? '').toString()
        : '';

    final dynamic shop = p['shopDetails'];
    final String shopName = (shop is Map)
        ? (shop['shopName'] ?? '').toString()
        : '';
    final String contactPerson = (shop is Map)
        ? (shop['contactPerson'] ?? '').toString()
        : '';

    final String fromDeptName = (p['fromDeptName'] ?? '').toString();
    final String fromDeptNumber = (p['fromDeptNumber'] ?? '').toString();

    final num totalCost = (p['totalCost'] is num) ? p['totalCost'] as num : 0;

    final dynamic rawUnits = p['selectedUnits'];
    final int itemCount = (rawUnits is List) ? rawUnits.length : 0;

    final bool isSynced = p['isSyncWithPaymentsSection'] == true;
    final bool isConfirmedRate = p['isConfirmedRate'] == true;

    String formattedDate = '';
    try {
      final dt = DateTime.parse(p['createdAt'].toString()).toLocal();
      formattedDate = '${dt.day}-${dt.month}-${dt.year}';
    } catch (_) {}

    return GestureDetector(
      onTap: () async {
        final refreshed = await Navigator.of(context).push<bool>(
          MaterialPageRoute(
            builder: (_) => ProcurementDetailPage(
              procurementId: id,
              organization: widget.organization,
              userRole: widget.userRole,
            ),
          ),
        );
        if (refreshed == true) _loadProcurements();
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderColor.withOpacity(0.12)),
          boxShadow: [
            BoxShadow(
              color: AppColors.accentBlue.withOpacity(0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Left accent bar
              Container(
                width: 4,
                decoration: const BoxDecoration(
                  gradient: AppColors.gradient,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(16),
                    bottomLeft: Radius.circular(16),
                  ),
                ),
              ),

              // Card content
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Row 1: Proc number + badges
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'PROCUREMENT NO',
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textMuted,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  procNo.isEmpty ? '-' : procNo,
                                  style: const TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Badges — blue for IN PAYMENT, green for Rates Added
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (isSynced)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE8F4FD),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(
                                      color: const Color(0xFFB3D9F5),
                                    ),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.account_balance_outlined,
                                        size: 10,
                                        color: Color(0xFF1565C0),
                                      ),
                                      SizedBox(width: 4),
                                      Text(
                                        'IN PAYMENT',
                                        style: TextStyle(
                                          fontFamily: 'Poppins',
                                          fontSize: 9,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF1565C0),
                                          letterSpacing: 0.3,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              if (isSynced && isConfirmedRate)
                                const SizedBox(height: 4),
                              if (isConfirmedRate)
                                const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.check_circle_rounded,
                                      size: 12,
                                      color: Color(0xFF10B981),
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      'Rates Added',
                                      style: TextStyle(
                                        fontFamily: 'Poppins',
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF10B981),
                                      ),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),
                      Container(
                        height: 1,
                        color: AppColors.borderColor.withOpacity(0.1),
                      ),
                      const SizedBox(height: 8),

                      // Row 2: Project | From Dept
                      Row(
                        children: [
                          Expanded(
                            child: _metaItem(
                              Icons.folder_outlined,
                              projectName.isEmpty ? '-' : projectName,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _metaItem(
                              Icons.share_outlined,
                              fromDeptName.isEmpty ? '-' : 'From $fromDeptName',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),

                      // Row 3: Contact | Shop name
                      Row(
                        children: [
                          Expanded(
                            child: _metaItem(
                              Icons.person_outline,
                              contactPerson.isEmpty ? '-' : contactPerson,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _metaItem(
                              Icons.storefront_outlined,
                              shopName.isEmpty ? '-' : shopName,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),

                      // Row 4: Date | Dept ref number
                      Row(
                        children: [
                          Expanded(
                            child: _metaItem(
                              Icons.calendar_today_outlined,
                              formattedDate.isEmpty ? '-' : formattedDate,
                            ),
                          ),
                          if (fromDeptNumber.isNotEmpty)
                            Expanded(
                              child: _metaItem(
                                Icons.tag_outlined,
                                fromDeptNumber,
                              ),
                            ),
                        ],
                      ),

                      const SizedBox(height: 10),
                      Container(
                        height: 1,
                        color: AppColors.borderColor.withOpacity(0.1),
                      ),
                      const SizedBox(height: 8),

                      // Bottom row: chips + actions
                      Row(
                        children: [
                          _chip(
                            icon: Icons.inventory_2_outlined,
                            label:
                                '$itemCount Item${itemCount == 1 ? '' : 's'}',
                            bg: AppColors.bgItem,
                            fg: AppColors.textSecond,
                            border: AppColors.borderColor.withOpacity(0.2),
                          ),
                          const SizedBox(width: 6),
                          _chip(
                            icon: Icons.currency_rupee_rounded,
                            label: '₹ $totalCost',
                            bg: const Color(0xFFECFDF5),
                            fg: const Color(0xFF10B981),
                            border: const Color(0xFFCCFBEF),
                          ),
                          const Spacer(),
                          // View button
                          GestureDetector(
                            onTap: () async {
                              final refreshed = await Navigator.of(context)
                                  .push<bool>(
                                    MaterialPageRoute(
                                      builder: (_) => ProcurementDetailPage(
                                        procurementId: id,
                                        organization: widget.organization,
                                        userRole: widget.userRole,
                                      ),
                                    ),
                                  );
                              if (refreshed == true) _loadProcurements();
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.bgItem,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: const Color(0xFFE0E7FF),
                                ),
                              ),
                              child: const Text(
                                'View',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.accentBlue,
                                ),
                              ),
                            ),
                          ),
                          if (_canManage) ...[
                            const SizedBox(width: 6),
                            GestureDetector(
                              onTap: () => _confirmDelete(id),
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: const Color(
                                    0xFFEF4444,
                                  ).withOpacity(0.08),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.delete_outline_rounded,
                                  color: Color(0xFFEF4444),
                                  size: 16,
                                ),
                              ),
                            ),
                          ],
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
    );
  }

  // ── HELPERS ────────────────────────────────────────────────────────────────

  Widget _metaItem(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 12, color: AppColors.textMuted),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 11,
              color: AppColors.textSecond,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _chip({
    required IconData icon,
    required String label,
    required Color bg,
    required Color fg,
    required Color border,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}
