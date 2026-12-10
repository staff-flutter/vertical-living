// // import 'dart:math' as math;
// // import 'package:dio/dio.dart';
// // import 'package:flutter/material.dart';
// // import 'package:flutter_bloc/flutter_bloc.dart';
// // import 'package:equatable/equatable.dart';
// // import 'package:url_launcher/url_launcher.dart';

// // import 'package:vertical_living/bloc/orderMaterial/order_material_bloc.dart';
// // import 'package:vertical_living/services/material/public_material_order.dart';
// // import 'package:vertical_living/services/core/shop_library_service.dart';
// // import 'package:vertical_living/services/core/api_service_auth.dart';

// // class OrderMaterialsPage extends StatelessWidget {
// //   final String projectId;
// //   final String organizationId;

// //   const OrderMaterialsPage({
// //     Key? key,
// //     required this.projectId,
// //     required this.organizationId,
// //   }) : super(key: key);

// //   @override
// //   Widget build(BuildContext context) {
// //     return BlocProvider(
// //       create: (_) => OrderMaterialBloc()..add(InitializeOrderMaterial()),
// //       child: BlocBuilder<OrderMaterialBloc, OrderMaterialState>(
// //         builder: (context, state) {
// //           final isWide = MediaQuery.of(context).size.width > 720;
// //           return SafeArea(
// //             child: Scaffold(
// //               backgroundColor: const Color(0xFFF9FAFB),
// //               appBar: AppBar(
// //                 elevation: 0,
// //                 backgroundColor: Colors.white,
// //                 titleSpacing: 0,
// //                 title: Text(
// //                   'Order Materials',
// //                   style: TextStyle(
// //                     fontWeight: FontWeight.bold,
// //                     fontSize: isWide ? 26 : 21,
// //                     color: const Color(0xFF1F2937),
// //                   ),
// //                 ),
// //                 leading: IconButton(
// //                   icon: Icon(
// //                     Icons.arrow_back,
// //                     color: Colors.black,
// //                     size: isWide ? 28 : 22,
// //                   ),
// //                   onPressed: () => Navigator.pop(context),
// //                 ),
// //                 actions: [
// //                   Padding(
// //                     padding: EdgeInsets.symmetric(horizontal: isWide ? 20 : 12),
// //                     child: ElevatedButton.icon(
// //                       icon: Icon(Icons.picture_as_pdf, size: isWide ? 20 : 16),
// //                       label: Text(
// //                         'Generate PDF',
// //                         style: TextStyle(
// //                           fontSize: isWide ? 17 : 14,
// //                           color: Colors.white,
// //                         ),
// //                       ),
// //                       onPressed: () async {
// //                         try {
// //                           final result =
// //                               await PublicOrderMaterialService(
// //                                 ApiService.dio,
// //                               ).generatePdfLink(
// //                                 projectId: projectId,
// //                                 organizationId: organizationId,
// //                               );
// //                           if (result.isNotEmpty && result['pdfUrl'] != null) {
// //                             ScaffoldMessenger.of(context).showSnackBar(
// //                               SnackBar(
// //                                 content: Text('PDF downloaded successfully'),
// //                                 action: SnackBarAction(
// //                                   label: 'Open',
// //                                   onPressed: () async {
// //                                     final url = result['pdfUrl'];
// //                                     try {
// //                                       await launchUrl(
// //                                         Uri.parse(url),
// //                                         mode: LaunchMode.externalApplication,
// //                                       );
// //                                     } catch (e) {
// //                                       await launchUrl(
// //                                         Uri.parse(url),
// //                                         mode: LaunchMode.inAppWebView,
// //                                       );
// //                                     }
// //                                   },
// //                                 ),
// //                               ),
// //                             );
// //                           }
// //                         } catch (e) {
// //                           ScaffoldMessenger.of(context).showSnackBar(
// //                             SnackBar(content: Text('Failed to generate PDF')),
// //                           );
// //                         }
// //                       },
// //                       style: ElevatedButton.styleFrom(
// //                         backgroundColor: const Color(0xFF2563EB),
// //                         elevation: 0,
// //                         shape: RoundedRectangleBorder(
// //                           borderRadius: BorderRadius.circular(8),
// //                         ),
// //                       ),
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //               body: LayoutBuilder(
// //                 builder: (context, constraints) {
// //                   return SingleChildScrollView(
// //                     padding: EdgeInsets.symmetric(
// //                       vertical: isWide ? 18 : 8,
// //                       horizontal: isWide ? constraints.maxWidth * 0.1 : 6,
// //                     ),
// //                     child: Column(
// //                       crossAxisAlignment: CrossAxisAlignment.start,
// //                       children: [
// //                         _shopDetailsCard(context, state, isWide),
// //                         SizedBox(height: isWide ? 30 : 17),
// //                         MaterialOrderTableWidget(projectId: projectId),
// //                       ],
// //                     ),
// //                   );
// //                 },
// //               ),
// //             ),
// //           );
// //         },
// //       ),
// //     );
// //   }

// //   Widget _shopDetailsCard(
// //     BuildContext context,
// //     OrderMaterialState state,
// //     bool isWide,
// //   ) {
// //     final shop = state.shop;
// //     return Card(
// //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
// //       elevation: 1,
// //       child: Padding(
// //         padding: EdgeInsets.all(isWide ? 22 : 11),
// //         child: Column(
// //           children: [
// //             Row(
// //               children: [
// //                 Expanded(
// //                   child: Row(
// //                     children: [
// //                       Icon(
// //                         Icons.store,
// //                         color: Color(0xFF2563EB),
// //                         size: isWide ? 24 : 19,
// //                       ),
// //                       SizedBox(width: 7),
// //                       Text(
// //                         'Shop Details',
// //                         style: TextStyle(
// //                           fontWeight: FontWeight.w700,
// //                           fontSize: isWide ? 17 : 14,
// //                         ),
// //                       ),
// //                     ],
// //                   ),
// //                 ),
// //                 InkWell(
// //                   onTap: () {
// //                     _showShopEditDialog(
// //                       context: context,
// //                       projectId: projectId,
// //                       organizationId: organizationId,
// //                       currentShop: shop,
// //                       onUpdate: (Map<String, dynamic> updatedShop) {
// //                         context.read<OrderMaterialBloc>().add(
// //                           UpdateShopDetails(updatedShop),
// //                         );
// //                       },
// //                     );
// //                   },
// //                   child: Row(
// //                     children: [
// //                       Icon(
// //                         Icons.edit,
// //                         color: Color(0xFF2563EB),
// //                         size: isWide ? 20 : 16,
// //                       ),
// //                       SizedBox(width: 3),
// //                       Text('Edit', style: TextStyle(color: Color(0xFF2563EB))),
// //                     ],
// //                   ),
// //                 ),
// //               ],
// //             ),
// //             Divider(),
// //             Row(
// //               children: [
// //                 Expanded(
// //                   child: Text(
// //                     'Shop Name: ${shop?['shopName'] ?? '-'}',
// //                     style: TextStyle(fontWeight: FontWeight.w600),
// //                   ),
// //                 ),
// //                 Expanded(
// //                   child: Text(
// //                     'Contact Person: ${shop?['contactPerson'] ?? '-'}',
// //                     style: TextStyle(fontWeight: FontWeight.w600),
// //                   ),
// //                 ),
// //               ],
// //             ),
// //             SizedBox(height: 7),
// //             Row(
// //               children: [
// //                 Expanded(
// //                   child: Text(
// //                     'Phone Number: ${shop?['phoneNumber'] ?? '-'}',
// //                     style: TextStyle(fontWeight: FontWeight.w600),
// //                   ),
// //                 ),
// //                 Expanded(
// //                   child: Text(
// //                     'Address: ${shop?['address'] ?? '-'}',
// //                     style: TextStyle(fontWeight: FontWeight.w600),
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// // }

// // class MaterialOrderTableWidget extends StatefulWidget {
// //   final String projectId;
// //   const MaterialOrderTableWidget({super.key, required this.projectId});

// //   @override
// //   State<MaterialOrderTableWidget> createState() =>
// //       _MaterialOrderTableWidgetState();
// // }

// // class _MaterialOrderTableWidgetState extends State<MaterialOrderTableWidget> {
// //   late final api = PublicOrderMaterialService(ApiService.dio);
// //   List<dynamic> rows = [];
// //   bool loading = false;
// //   int? editIndex;

// //   String? addMaterial;
// //   String? addUnit;
// //   final addQtyController = TextEditingController(text: '1');
// //   String? editMaterial;
// //   String? editUnit;
// //   final editQtyController = TextEditingController();

// //   final materialOptions = [
// //     'Cement',
// //     'Steel Rods',
// //     'Bricks',
// //     'Sand',
// //     'Gravel',
// //     'Concrete Mix',
// //     'Paint',
// //     'Wood Planks',
// //     'Tiles',
// //     'Glass',
// //     'Nails',
// //     'Screws',
// //   ];
// //   final unitOptions = [
// //     'nos',
// //     'pieces',
// //     'litre',
// //     'kg',
// //     'mm',
// //     'cm',
// //     'meter',
// //     'feet',
// //     'inch',
// //     'sqft',
// //     'sqmm',
// //     'packet',
// //     'roll',
// //     'sheet',
// //     'set',
// //     'coil',
// //     'pair',
// //   ];

// //   @override
// //   void initState() {
// //     super.initState();
// //     fetchRows();
// //   }

// //   Future<void> fetchRows() async {
// //     setState(() => loading = true);
// //     try {
// //       final result = await api.getPublicSubitems(widget.projectId);
// //       rows = result ?? [];
// //     } catch (e) {
// //       rows = [];
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         SnackBar(content: Text('Failed to load materials: ${e.toString()}')),
// //       );
// //     }
// //     setState(() => loading = false);
// //   }

// //   Future<void> handleAdd() async {
// //     if (addMaterial == null || addUnit == null) return;
// //     setState(() => loading = true);
// //     try {
// //       final result = await api.addSubItem(
// //         projectId: widget.projectId,
// //         subItemName: addMaterial!,
// //         quantity: int.tryParse(addQtyController.text) ?? 1,
// //         unit: addUnit!,
// //       );

// //       addMaterial = null;
// //       addUnit = null;
// //       addQtyController.text = '1';
// //       await fetchRows();
// //       ScaffoldMessenger.of(
// //         context,
// //       ).showSnackBar(SnackBar(content: Text('Material added successfully')));
// //     } catch (e) {
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         SnackBar(content: Text('Failed to add material: ${e.toString()}')),
// //       );
// //       setState(() => loading = false);
// //     }
// //   }

// //   Future<void> handleDelete(String id) async {
// //     setState(() => loading = true);
// //     try {
// //       await api.deleteSubItem(projectId: widget.projectId, subItemId: id);
// //       await fetchRows();
// //     } catch (e) {
// //       ScaffoldMessenger.of(
// //         context,
// //       ).showSnackBar(SnackBar(content: Text('Failed to delete material')));
// //       setState(() => loading = false);
// //     }
// //   }

// //   Future<void> handleUpdate(String id) async {
// //     setState(() => loading = true);
// //     try {
// //       await api.updateSubItem(
// //         projectId: widget.projectId,
// //         subItemId: id,
// //         subItemName: editMaterial ?? '',
// //         quantity: int.tryParse(editQtyController.text) ?? 1,
// //         unit: editUnit ?? '',
// //       );
// //       editIndex = null;
// //       editMaterial = null;
// //       editUnit = null;
// //       editQtyController.clear();
// //       await fetchRows();
// //     } catch (e) {
// //       ScaffoldMessenger.of(
// //         context,
// //       ).showSnackBar(SnackBar(content: Text('Failed to update material')));
// //       setState(() => loading = false);
// //     }
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return LayoutBuilder(
// //       builder: (context, constraints) {
// //         final isWide = constraints.maxWidth > 800;
// //         final font = (double s) => TextStyle(fontSize: isWide ? s + 2 : s);

// //         return Card(
// //           margin: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
// //           shape: RoundedRectangleBorder(
// //             borderRadius: BorderRadius.circular(12),
// //           ),
// //           child: Padding(
// //             padding: EdgeInsets.symmetric(
// //               vertical: isWide ? 28 : 14,
// //               horizontal: isWide ? 36 : 9,
// //             ),
// //             child: loading
// //                 ? Center(
// //                     child: Padding(
// //                       padding: EdgeInsets.symmetric(vertical: 38),
// //                       child: CircularProgressIndicator(),
// //                     ),
// //                   )
// //                 : SingleChildScrollView(
// //                     scrollDirection: Axis.horizontal,
// //                     child: SizedBox(
// //                       width: math.max(constraints.maxWidth, 600),
// //                       child: Column(
// //                         mainAxisSize: MainAxisSize.min,
// //                         children: [
// //                           _tableHeader(font),
// //                           const SizedBox(height: 6),
// //                           _addRow(font, isWide),
// //                           Divider(),
// //                           if (rows.isEmpty) _emptyMsg(isWide),
// //                           ...List.generate(rows.length, (i) {
// //                             return editIndex == i
// //                                 ? _editRow(font, isWide, rows[i], i)
// //                                 : _dataRow(font, isWide, rows[i], i);
// //                           }),
// //                         ],
// //                       ),
// //                     ),
// //                   ),
// //           ),
// //         );
// //       },
// //     );
// //   }

// //   Widget _tableHeader(TextStyle Function(double) font) => Container(
// //     color: const Color(0xFFEFF6FF),
// //     padding: const EdgeInsets.symmetric(vertical: 8),
// //     child: Row(
// //       children: [
// //         _colHead('Ref ID', font),
// //         _colHead('Material Name', font),
// //         _colHead('Quantity', font),
// //         _colHead('Unit', font),
// //         _colHead('Action', font),
// //       ],
// //     ),
// //   );

// //   Widget _colHead(String label, TextStyle Function(double) font) => Expanded(
// //     child: Text(
// //       label,
// //       style: font(
// //         14,
// //       ).copyWith(fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
// //     ),
// //   );

// //   Widget _emptyMsg(bool isWide) => Padding(
// //     padding: EdgeInsets.symmetric(vertical: isWide ? 44 : 24),
// //     child: Column(
// //       children: [
// //         Icon(
// //           Icons.inbox_outlined,
// //           size: isWide ? 54 : 38,
// //           color: Color(0xFFCBD5E1),
// //         ),
// //         SizedBox(height: 9),
// //         Text(
// //           'No materials yet. Add from the row above.',
// //           style: TextStyle(
// //             color: Color(0xFF94A3B8),
// //             fontSize: isWide ? 16 : 13,
// //           ),
// //         ),
// //       ],
// //     ),
// //   );

// //   Widget _addRow(TextStyle Function(double) font, bool isWide) => Row(
// //     children: [
// //       Expanded(
// //         child: Text(
// //           'Auto',
// //           style: font(13).copyWith(color: Colors.grey.shade400),
// //         ),
// //       ),
// //       Expanded(
// //         child: DropdownButtonFormField<String>(
// //           value: addMaterial,
// //           isExpanded: true,
// //           items: materialOptions
// //               .map(
// //                 (name) => DropdownMenuItem(
// //                   value: name,
// //                   child: Text(name, style: TextStyle(color: Colors.black)),
// //                 ),
// //               )
// //               .toList(),
// //           onChanged: (v) => setState(() => addMaterial = v),
// //           decoration: InputDecoration(
// //             hintText: "Material name",
// //             border: OutlineInputBorder(),
// //             isDense: true,
// //             contentPadding: const EdgeInsets.symmetric(
// //               vertical: 8,
// //               horizontal: 8,
// //             ),
// //           ),
// //           style: font(13),
// //         ),
// //       ),
// //       Expanded(
// //         child: TextFormField(
// //           controller: addQtyController,
// //           keyboardType: TextInputType.number,
// //           decoration: InputDecoration(
// //             hintText: "Qty",
// //             border: OutlineInputBorder(),
// //             isDense: true,
// //             contentPadding: const EdgeInsets.symmetric(
// //               vertical: 8,
// //               horizontal: 8,
// //             ),
// //           ),
// //           style: font(13),
// //         ),
// //       ),
// //       Expanded(
// //         child: DropdownButtonFormField<String>(
// //           value: addUnit,
// //           isExpanded: true,
// //           items: unitOptions
// //               .map(
// //                 (u) => DropdownMenuItem(
// //                   value: u,
// //                   child: Text(u, style: TextStyle(color: Colors.black)),
// //                 ),
// //               )
// //               .toList(),
// //           onChanged: (v) => setState(() => addUnit = v),
// //           decoration: InputDecoration(
// //             hintText: "Unit",
// //             border: OutlineInputBorder(),
// //             isDense: true,
// //             contentPadding: const EdgeInsets.symmetric(
// //               vertical: 8,
// //               horizontal: 8,
// //             ),
// //           ),
// //           style: font(13),
// //         ),
// //       ),
// //       Expanded(
// //         child: ElevatedButton(
// //           onPressed: handleAdd,
// //           style: ElevatedButton.styleFrom(
// //             backgroundColor: const Color(0xFF2563EB),
// //             minimumSize: Size(isWide ? 54 : 32, isWide ? 38 : 32),
// //             shape: RoundedRectangleBorder(
// //               borderRadius: BorderRadius.circular(8),
// //             ),
// //             padding: EdgeInsets.symmetric(
// //               horizontal: isWide ? 12 : 6,
// //               vertical: isWide ? 8 : 4,
// //             ),
// //           ),
// //           child: Text(
// //             'Add',
// //             style: TextStyle(
// //               fontWeight: FontWeight.bold,
// //               fontSize: isWide ? 14 : 12,
// //               color: Colors.white,
// //             ),
// //           ),
// //         ),
// //       ),
// //     ],
// //   );

// //   Widget _dataRow(
// //     TextStyle Function(double) font,
// //     bool isWide,
// //     dynamic row,
// //     int i,
// //   ) => Row(
// //     children: [
// //       Expanded(
// //         child: Text(
// //           row['refId'] ?? '-',
// //           style: font(13),
// //           maxLines: 1,
// //           overflow: TextOverflow.ellipsis,
// //         ),
// //       ),
// //       Expanded(
// //         child: Text(
// //           row['subItemName'] ?? '-',
// //           style: font(13).copyWith(fontWeight: FontWeight.w600),
// //         ),
// //       ),
// //       Expanded(child: Text(row['quantity'].toString(), style: font(13))),
// //       Expanded(child: Text(row['unit'] ?? '-', style: font(13))),
// //       Expanded(
// //         child: Row(
// //           mainAxisAlignment: MainAxisAlignment.center,
// //           children: [
// //             IconButton(
// //               icon: Icon(
// //                 Icons.edit,
// //                 color: Color(0xFF2563EB),
// //                 size: isWide ? 20 : 16,
// //               ),
// //               onPressed: () {
// //                 setState(() {
// //                   editIndex = i;
// //                   editMaterial = row['subItemName'];
// //                   editUnit = row['unit'];
// //                   editQtyController.text = row['quantity'].toString();
// //                 });
// //               },
// //               padding: EdgeInsets.all(isWide ? 8 : 4),
// //               constraints: BoxConstraints(
// //                 minWidth: isWide ? 40 : 32,
// //                 minHeight: isWide ? 40 : 32,
// //               ),
// //             ),
// //             IconButton(
// //               icon: Icon(
// //                 Icons.delete,
// //                 color: Colors.red,
// //                 size: isWide ? 20 : 16,
// //               ),
// //               onPressed: () => handleDelete(row['_id']),
// //               padding: EdgeInsets.all(isWide ? 8 : 4),
// //               constraints: BoxConstraints(
// //                 minWidth: isWide ? 40 : 32,
// //                 minHeight: isWide ? 40 : 32,
// //               ),
// //             ),
// //           ],
// //         ),
// //       ),
// //     ],
// //   );

// //   Widget _editRow(
// //     TextStyle Function(double) font,
// //     bool isWide,
// //     dynamic row,
// //     int i,
// //   ) => Row(
// //     children: [
// //       Expanded(
// //         child: Text(
// //           row['refId'] ?? '-',
// //           style: font(13),
// //           maxLines: 1,
// //           overflow: TextOverflow.ellipsis,
// //         ),
// //       ),
// //       Expanded(
// //         child: DropdownButtonFormField<String>(
// //           value: editMaterial,
// //           isExpanded: true,
// //           dropdownColor: Colors.white,
// //           items: materialOptions
// //               .map(
// //                 (n) => DropdownMenuItem(
// //                   value: n,
// //                   child: Text(n, style: TextStyle(color: Colors.black)),
// //                 ),
// //               )
// //               .toList(),
// //           onChanged: (v) => setState(() => editMaterial = v),
// //           decoration: InputDecoration(
// //             border: OutlineInputBorder(),
// //             isDense: true,
// //             contentPadding: EdgeInsets.symmetric(vertical: 8, horizontal: 8),
// //           ),
// //           style: TextStyle(color: Colors.black, fontSize: isWide ? 15 : 13),
// //         ),
// //       ),
// //       Expanded(
// //         child: TextFormField(
// //           controller: editQtyController,
// //           keyboardType: TextInputType.number,
// //           decoration: InputDecoration(
// //             border: OutlineInputBorder(),
// //             isDense: true,
// //             contentPadding: EdgeInsets.symmetric(vertical: 8, horizontal: 8),
// //           ),
// //           style: font(13),
// //         ),
// //       ),
// //       Expanded(
// //         child: DropdownButtonFormField<String>(
// //           value: editUnit,
// //           isExpanded: true,
// //           dropdownColor: Colors.white,
// //           items: unitOptions
// //               .map(
// //                 (u) => DropdownMenuItem(
// //                   value: u,
// //                   child: Text(u, style: TextStyle(color: Colors.black)),
// //                 ),
// //               )
// //               .toList(),
// //           onChanged: (v) => setState(() => editUnit = v),
// //           decoration: InputDecoration(
// //             border: OutlineInputBorder(),
// //             isDense: true,
// //             contentPadding: EdgeInsets.symmetric(vertical: 8, horizontal: 8),
// //           ),
// //           style: TextStyle(color: Colors.black, fontSize: isWide ? 15 : 13),
// //         ),
// //       ),
// //       Expanded(
// //         child: Row(
// //           mainAxisAlignment: MainAxisAlignment.center,
// //           children: [
// //             IconButton(
// //               icon: Icon(
// //                 Icons.save,
// //                 color: Colors.green,
// //                 size: isWide ? 20 : 16,
// //               ),
// //               onPressed: () => handleUpdate(row['_id']),
// //               padding: EdgeInsets.all(isWide ? 8 : 4),
// //               constraints: BoxConstraints(
// //                 minWidth: isWide ? 40 : 32,
// //                 minHeight: isWide ? 40 : 32,
// //               ),
// //             ),
// //             IconButton(
// //               icon: Icon(
// //                 Icons.cancel,
// //                 color: Colors.grey,
// //                 size: isWide ? 20 : 16,
// //               ),
// //               onPressed: () => setState(() => editIndex = null),
// //               padding: EdgeInsets.all(isWide ? 8 : 4),
// //               constraints: BoxConstraints(
// //                 minWidth: isWide ? 40 : 32,
// //                 minHeight: isWide ? 40 : 32,
// //               ),
// //             ),
// //           ],
// //         ),
// //       ),
// //     ],
// //   );
// // }

// // // ---- EDIT SHOP DIALOG ----
// // void _showShopEditDialog({
// //   required BuildContext context,
// //   required String projectId,
// //   required String organizationId,
// //   required Map<String, dynamic>? currentShop,
// //   required Function(Map<String, dynamic>) onUpdate,
// // }) async {
// //   List<dynamic> shopList = [];

// //   try {
// //     final response = await ShopLibraryService.getShops(
// //       organizationId: organizationId,
// //     );
// //     if (response.success && response.data != null) {
// //       final data = response.data!['data'];
// //       if (data is List) {
// //         shopList = data;
// //       } else if (data is Map) {
// //         shopList = [data];
// //       }
// //     }
// //   } catch (e) {
// //     ScaffoldMessenger.of(
// //       context,
// //     ).showSnackBar(SnackBar(content: Text('Failed to load shops')));
// //     return;
// //   }

// //   Map<String, dynamic>? selectedShop;

// //   final shopNameController = TextEditingController();
// //   final contactPersonController = TextEditingController();
// //   final phoneNumberController = TextEditingController();
// //   final addressController = TextEditingController();

// //   void setFields(Map<String, dynamic> shop) {
// //     shopNameController.text = shop['shopName'] ?? '';
// //     contactPersonController.text = shop['contactPerson'] ?? '';
// //     phoneNumberController.text = shop['phoneNumber'] ?? '';
// //     addressController.text = shop['address'] ?? '';
// //   }

// //   final formKey = GlobalKey<FormState>();
// //   await showDialog(
// //     context: context,
// //     builder: (context) => StatefulBuilder(
// //       builder: (context, setDialogState) => AlertDialog(
// //         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
// //         content: SingleChildScrollView(
// //           child: Form(
// //             key: formKey,
// //             child: Column(
// //               crossAxisAlignment: CrossAxisAlignment.start,
// //               children: [
// //                 Column(
// //                   crossAxisAlignment: CrossAxisAlignment.start,
// //                   children: [
// //                     Row(
// //                       children: const [
// //                         Icon(Icons.store, color: Color(0xFF2563EB)),
// //                         SizedBox(width: 8),
// //                         Text(
// //                           'Shop Details',
// //                           style: TextStyle(fontWeight: FontWeight.bold),
// //                         ),
// //                       ],
// //                     ),

// //                     const SizedBox(height: 12),

// //                     const Text('Assignee', style: TextStyle(fontSize: 14)),

// //                     const SizedBox(height: 8),

// //                     DropdownButtonFormField<Map<String, dynamic>>(
// //                       value: selectedShop,
// //                       hint: const Text('Select shop'),
// //                       items: shopList
// //                           .map<DropdownMenuItem<Map<String, dynamic>>>((s) {
// //                             return DropdownMenuItem<Map<String, dynamic>>(
// //                               value: s,
// //                               child: Text(s['shopName'] ?? ''),
// //                             );
// //                           })
// //                           .toList(),
// //                       onChanged: (newShop) {
// //                         setDialogState(() {
// //                           selectedShop = newShop;
// //                           if (selectedShop != null) setFields(selectedShop!);
// //                         });
// //                       },
// //                     ),
// //                   ],
// //                 ),

// //                 SizedBox(height: 12),
// //                 TextFormField(
// //                   controller: shopNameController,
// //                   decoration: InputDecoration(
// //                     labelText: 'Shop Name *',
// //                     prefixIcon: Icon(Icons.store),
// //                   ),
// //                   validator: (val) =>
// //                       (val == null || val.trim().isEmpty) ? 'Required' : null,
// //                 ),
// //                 SizedBox(height: 12),
// //                 TextFormField(
// //                   controller: contactPersonController,
// //                   decoration: InputDecoration(
// //                     labelText: 'Contact Person',
// //                     prefixIcon: Icon(Icons.person),
// //                   ),
// //                 ),
// //                 SizedBox(height: 12),
// //                 TextFormField(
// //                   controller: phoneNumberController,
// //                   decoration: InputDecoration(
// //                     labelText: 'Phone Number',
// //                     prefixIcon: Icon(Icons.phone),
// //                   ),
// //                   keyboardType: TextInputType.phone,
// //                 ),
// //                 SizedBox(height: 12),
// //                 TextFormField(
// //                   controller: addressController,
// //                   decoration: InputDecoration(
// //                     labelText: 'Address',
// //                     prefixIcon: Icon(Icons.location_on),
// //                   ),
// //                   maxLines: 2,
// //                 ),
// //                 SizedBox(height: 16),
// //                 Divider(),
// //                 Row(
// //                   children: [
// //                     Expanded(
// //                       child: OutlinedButton.icon(
// //                         icon: Icon(Icons.clear, color: Colors.grey),
// //                         label: Text('Cancel'),
// //                         onPressed: () => Navigator.pop(context),
// //                         style: OutlinedButton.styleFrom(
// //                           shape: RoundedRectangleBorder(
// //                             borderRadius: BorderRadius.circular(8),
// //                           ),
// //                         ),
// //                       ),
// //                     ),
// //                     SizedBox(width: 12),
// //                     Expanded(
// //                       child: ElevatedButton.icon(
// //                         icon: Icon(Icons.save, color: Colors.white),
// //                         label: Text('Save'),
// //                         onPressed: () async {
// //                           if (formKey.currentState!.validate() &&
// //                               selectedShop != null) {
// //                             final updateResponse =
// //                                 await PublicOrderMaterialService(
// //                                   ApiService.dio,
// //                                 ).updatePublicShop(
// //                                   projectId: projectId,
// //                                   shopName: shopNameController.text.trim(),
// //                                   address: addressController.text.trim(),
// //                                   contactPerson: contactPersonController.text
// //                                       .trim(),
// //                                   phoneNumber: phoneNumberController.text
// //                                       .trim(),
// //                                 );
// //                             if (updateResponse.isNotEmpty) {
// //                               Navigator.pop(context);
// //                               onUpdate({
// //                                 ...selectedShop!,
// //                                 'shopName': shopNameController.text.trim(),
// //                                 'contactPerson': contactPersonController.text
// //                                     .trim(),
// //                                 'phoneNumber': phoneNumberController.text
// //                                     .trim(),
// //                                 'address': addressController.text.trim(),
// //                               });
// //                               ScaffoldMessenger.of(context).showSnackBar(
// //                                 SnackBar(
// //                                   content: Text('Shop updated successfully'),
// //                                 ),
// //                               );
// //                             } else {
// //                               ScaffoldMessenger.of(context).showSnackBar(
// //                                 SnackBar(
// //                                   content: Text('Failed to update shop'),
// //                                 ),
// //                               );
// //                             }
// //                           }
// //                         },
// //                         style: ElevatedButton.styleFrom(
// //                           backgroundColor: Color(0xFF2563EB),
// //                           shape: RoundedRectangleBorder(
// //                             borderRadius: BorderRadius.circular(8),
// //                           ),
// //                         ),
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //               ],
// //             ),
// //           ),
// //         ),
// //       ),
// //     ),
// //   );
// // }
// import 'dart:math' as math;
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:url_launcher/url_launcher.dart';

// import 'package:vertical_living/bloc/orderMaterial/order_material_bloc.dart';
// import 'package:vertical_living/services/material/public_material_order.dart';
// import 'package:vertical_living/services/accounting/accounts_service.dart';
// import 'package:vertical_living/services/core/api_service_auth.dart';
// import 'package:vertical_living/theme/app_colors.dart';

// class OrderMaterialsPage extends StatelessWidget {
//   final String projectId;
//   final String organizationId;

//   const OrderMaterialsPage({
//     Key? key,
//     required this.projectId,
//     required this.organizationId,
//   }) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return BlocProvider(
//       create: (_) => OrderMaterialBloc()..add(InitializeOrderMaterial()),
//       child: BlocBuilder<OrderMaterialBloc, OrderMaterialState>(
//         builder: (context, state) {
//           return Scaffold(
//             backgroundColor: AppColors.bgItem,
//             appBar: AppBar(
//               backgroundColor: AppColors.bgItem,
//               elevation: 0,
//               leading: IconButton(
//                 icon: const Icon(Icons.arrow_back, color: AppColors.textSecond),
//                 onPressed: () => Navigator.pop(context),
//               ),
//               titleSpacing: 0,
//               title: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const Text(
//                     'Order Materials',
//                     style: TextStyle(
//                       fontFamily: 'Poppins',
//                       fontSize: 17,
//                       fontWeight: FontWeight.w500,
//                       color: AppColors.textPrimary,
//                     ),
//                   ),
//                   Row(
//                     children: [
//                       Container(
//                         width: 6,
//                         height: 6,
//                         decoration: const BoxDecoration(
//                           gradient: AppColors.gradient,
//                           shape: BoxShape.circle,
//                         ),
//                       ),
//                       const SizedBox(width: 6),
//                       ShaderMask(
//                         shaderCallback: (b) =>
//                             AppColors.gradient.createShader(b),
//                         child: const Text(
//                           'Stage Active',
//                           style: TextStyle(
//                             fontFamily: 'Poppins',
//                             fontSize: 11,
//                             color: Colors.white,
//                             fontWeight: FontWeight.w400,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//               actions: [
//                 Padding(
//                   padding: const EdgeInsets.only(right: 12),
//                   child: GestureDetector(
//                     onTap: () async {
//                       try {
//                         final result =
//                             await PublicOrderMaterialService(
//                               ApiService.dio,
//                             ).generatePdfLink(
//                               projectId: projectId,
//                               organizationId: organizationId,
//                             );
//                         if (result.isNotEmpty && result['pdfUrl'] != null) {
//                           ScaffoldMessenger.of(context).showSnackBar(
//                             SnackBar(
//                               content: const Text('PDF generated successfully'),
//                               action: SnackBarAction(
//                                 label: 'Open',
//                                 onPressed: () async {
//                                   final url = result['pdfUrl'];
//                                   try {
//                                     await launchUrl(
//                                       Uri.parse(url),
//                                       mode: LaunchMode.externalApplication,
//                                     );
//                                   } catch (_) {
//                                     await launchUrl(
//                                       Uri.parse(url),
//                                       mode: LaunchMode.inAppWebView,
//                                     );
//                                   }
//                                 },
//                               ),
//                             ),
//                           );
//                         }
//                       } catch (_) {
//                         ScaffoldMessenger.of(context).showSnackBar(
//                           const SnackBar(
//                             content: Text('Failed to generate PDF'),
//                           ),
//                         );
//                       }
//                     },
//                     child: Container(
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 12,
//                         vertical: 6,
//                       ),
//                       decoration: const BoxDecoration(
//                         gradient: AppColors.gradient,
//                         borderRadius: BorderRadius.all(Radius.circular(20)),
//                       ),
//                       child: const Row(
//                         children: [
//                           Icon(
//                             Icons.picture_as_pdf,
//                             color: Colors.white,
//                             size: 15,
//                           ),
//                           SizedBox(width: 5),
//                           Text(
//                             'Generate PDF',
//                             style: TextStyle(
//                               fontFamily: 'Poppins',
//                               fontSize: 12,
//                               fontWeight: FontWeight.w500,
//                               color: Colors.white,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//             body: SafeArea(
//               child: SingleChildScrollView(
//                 padding: const EdgeInsets.all(16),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     _buildShopDetailsCard(context, state),
//                     const SizedBox(height: 16),
//                     MaterialOrderTableWidget(projectId: projectId),
//                     const SizedBox(height: 40),
//                   ],
//                 ),
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }

//   Widget _buildShopDetailsCard(BuildContext context, OrderMaterialState state) {
//     final shop = state.shop;
//     return Container(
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
//       padding: const EdgeInsets.all(16),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // Header
//           Row(
//             children: [
//               Container(
//                 width: 36,
//                 height: 36,
//                 decoration: BoxDecoration(
//                   gradient: AppColors.gradient,
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 child: const Center(
//                   child: Icon(Icons.store, color: Colors.white, size: 18),
//                 ),
//               ),
//               const SizedBox(width: 10),
//               const Expanded(
//                 child: Text(
//                   'Vendor Details',
//                   style: TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: 14,
//                     fontWeight: FontWeight.w600,
//                     color: AppColors.textPrimary,
//                   ),
//                 ),
//               ),
//               GestureDetector(
//                 onTap: () => _showShopEditDialog(
//                   context: context,
//                   projectId: projectId,
//                   organizationId: organizationId,
//                   currentShop: shop,
//                   onUpdate: (updated) {
//                     context.read<OrderMaterialBloc>().add(
//                       UpdateShopDetails(updated),
//                     );
//                   },
//                 ),
//                 child: ShaderMask(
//                   shaderCallback: (b) => AppColors.gradient.createShader(b),
//                   child: const Icon(Icons.edit, color: Colors.white, size: 18),
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 14),
//           Container(height: 1, color: AppColors.borderColor.withOpacity(0.12)),
//           const SizedBox(height: 14),
//           // KV rows
//           _kvRow('Vendor Name', shop?['shopName'] ?? '-'),
//           _kvRow('Contact', shop?['contactPerson'] ?? '-'),
//           _kvRow('Phone', shop?['phoneNumber'] ?? '-'),
//           _kvRow('Address', shop?['address'] ?? '-'),
//         ],
//       ),
//     );
//   }

//   Widget _kvRow(String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 8),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           SizedBox(
//             width: 110,
//             child: Text(
//               label,
//               style: const TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: 12,
//                 fontWeight: FontWeight.w600,
//                 color: AppColors.textSecond,
//               ),
//             ),
//           ),
//           Expanded(
//             child: Text(
//               value,
//               style: const TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: 12,
//                 color: AppColors.textPrimary,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ═══════════════════════════════════════════════════════════════════════════════
// //  MATERIAL ORDER TABLE
// // ═══════════════════════════════════════════════════════════════════════════════

// class MaterialOrderTableWidget extends StatefulWidget {
//   final String projectId;
//   const MaterialOrderTableWidget({super.key, required this.projectId});

//   @override
//   State<MaterialOrderTableWidget> createState() =>
//       _MaterialOrderTableWidgetState();
// }

// class _MaterialOrderTableWidgetState extends State<MaterialOrderTableWidget> {
//   late final api = PublicOrderMaterialService(ApiService.dio);
//   List<dynamic> rows = [];
//   bool loading = false;
//   int? editIndex;

//   String? addMaterial;
//   String? addUnit;
//   final addQtyController = TextEditingController(text: '1');
//   String? editMaterial;
//   String? editUnit;
//   final editQtyController = TextEditingController();

//   final materialOptions = [
//     'Cement',
//     'Steel Rods',
//     'Bricks',
//     'Sand',
//     'Gravel',
//     'Concrete Mix',
//     'Paint',
//     'Wood Planks',
//     'Tiles',
//     'Glass',
//     'Nails',
//     'Screws',
//   ];
//   final unitOptions = [
//     'nos',
//     'pieces',
//     'litre',
//     'kg',
//     'mm',
//     'cm',
//     'meter',
//     'feet',
//     'inch',
//     'sqft',
//     'sqmm',
//     'packet',
//     'roll',
//     'sheet',
//     'set',
//     'coil',
//     'pair',
//   ];

//   @override
//   void initState() {
//     super.initState();
//     fetchRows();
//   }

//   Future<void> fetchRows() async {
//     setState(() => loading = true);
//     try {
//       final result = await api.getPublicSubitems(widget.projectId);
//       rows = result ?? [];
//     } catch (e) {
//       rows = [];
//       if (mounted) {
//         ScaffoldMessenger.of(
//           context,
//         ).showSnackBar(SnackBar(content: Text('Failed to load materials: $e')));
//       }
//     }
//     setState(() => loading = false);
//   }

//   Future<void> handleAdd() async {
//     if (addMaterial == null || addUnit == null) return;
//     setState(() => loading = true);
//     try {
//       await api.addSubItem(
//         projectId: widget.projectId,
//         subItemName: addMaterial!,
//         quantity: int.tryParse(addQtyController.text) ?? 1,
//         unit: addUnit!,
//       );
//       addMaterial = null;
//       addUnit = null;
//       addQtyController.text = '1';
//       await fetchRows();
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('Material added successfully')),
//         );
//       }
//     } catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(
//           context,
//         ).showSnackBar(SnackBar(content: Text('Failed to add material: $e')));
//       }
//       setState(() => loading = false);
//     }
//   }

//   Future<void> handleDelete(String id) async {
//     setState(() => loading = true);
//     try {
//       await api.deleteSubItem(projectId: widget.projectId, subItemId: id);
//       await fetchRows();
//     } catch (_) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('Failed to delete material')),
//         );
//       }
//       setState(() => loading = false);
//     }
//   }

//   Future<void> handleUpdate(String id) async {
//     setState(() => loading = true);
//     try {
//       await api.updateSubItem(
//         projectId: widget.projectId,
//         subItemId: id,
//         subItemName: editMaterial ?? '',
//         quantity: int.tryParse(editQtyController.text) ?? 1,
//         unit: editUnit ?? '',
//       );
//       editIndex = null;
//       editMaterial = null;
//       editUnit = null;
//       editQtyController.clear();
//       await fetchRows();
//     } catch (_) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('Failed to update material')),
//         );
//       }
//       setState(() => loading = false);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Container(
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
//       padding: const EdgeInsets.all(16),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // Section header
//           Row(
//             children: [
//               Container(
//                 width: 36,
//                 height: 36,
//                 decoration: BoxDecoration(
//                   gradient: AppColors.gradient,
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 child: const Center(
//                   child: Icon(Icons.inventory_2, color: Colors.white, size: 18),
//                 ),
//               ),
//               const SizedBox(width: 10),
//               const Expanded(
//                 child: Text(
//                   'Materials List',
//                   style: TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: 14,
//                     fontWeight: FontWeight.w600,
//                     color: AppColors.textPrimary,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 14),

//           if (loading)
//             const Center(
//               child: Padding(
//                 padding: EdgeInsets.symmetric(vertical: 38),
//                 child: CircularProgressIndicator(color: AppColors.accentBlue),
//               ),
//             )
//           else
//             LayoutBuilder(
//               builder: (context, constraints) {
//                 return SingleChildScrollView(
//                   scrollDirection: Axis.horizontal,
//                   child: SizedBox(
//                     width: math.max(constraints.maxWidth, 560),
//                     child: Column(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         _tableHeader(),
//                         const SizedBox(height: 8),
//                         _addRow(),
//                         Container(
//                           height: 1,
//                           margin: const EdgeInsets.symmetric(vertical: 10),
//                           color: AppColors.borderColor.withOpacity(0.15),
//                         ),
//                         if (rows.isEmpty) _emptyMsg(),
//                         ...List.generate(rows.length, (i) {
//                           return editIndex == i
//                               ? _editRow(rows[i], i)
//                               : _dataRow(rows[i], i);
//                         }),
//                       ],
//                     ),
//                   ),
//                 );
//               },
//             ),
//         ],
//       ),
//     );
//   }

//   Widget _tableHeader() => Container(
//     padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
//     decoration: BoxDecoration(
//       gradient: AppColors.gradient,
//       borderRadius: BorderRadius.circular(10),
//     ),
//     child: Row(
//       children: ['Ref ID', 'Material Name', 'Qty', 'Unit', 'Action']
//           .map(
//             (label) => Expanded(
//               child: Text(
//                 label,
//                 style: const TextStyle(
//                   fontFamily: 'Poppins',
//                   fontWeight: FontWeight.w600,
//                   color: Colors.white,
//                   fontSize: 12,
//                 ),
//               ),
//             ),
//           )
//           .toList(),
//     ),
//   );

//   Widget _emptyMsg() => Container(
//     width: double.infinity,
//     padding: const EdgeInsets.symmetric(vertical: 40),
//     decoration: BoxDecoration(
//       color: AppColors.bgItem,
//       borderRadius: BorderRadius.circular(10),
//     ),
//     child: Center(
//       child: Column(
//         children: [
//           ShaderMask(
//             shaderCallback: (b) => AppColors.gradient.createShader(b),
//             child: const Icon(
//               Icons.inbox_outlined,
//               size: 40,
//               color: Colors.white,
//             ),
//           ),
//           const SizedBox(height: 10),
//           const Text(
//             'No materials yet. Add from the row above.',
//             style: TextStyle(
//               fontFamily: 'Poppins',
//               color: AppColors.textMuted,
//               fontSize: 13,
//             ),
//           ),
//         ],
//       ),
//     ),
//   );

//   InputDecoration _fieldDecor(String hint) => InputDecoration(
//     hintText: hint,
//     hintStyle: const TextStyle(
//       fontFamily: 'Poppins',
//       color: AppColors.textMuted,
//       fontSize: 12,
//     ),
//     filled: true,
//     fillColor: AppColors.bgItem,
//     border: OutlineInputBorder(
//       borderRadius: BorderRadius.circular(8),
//       borderSide: BorderSide.none,
//     ),
//     focusedBorder: OutlineInputBorder(
//       borderRadius: BorderRadius.circular(8),
//       borderSide: BorderSide(color: AppColors.accentBlue.withOpacity(0.4)),
//     ),
//     isDense: true,
//     contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
//   );

//   Widget _addRow() => Row(
//     children: [
//       Expanded(
//         child: Text(
//           'Auto',
//           style: TextStyle(
//             fontFamily: 'Poppins',
//             fontSize: 12,
//             color: AppColors.textMuted.withOpacity(0.6),
//           ),
//         ),
//       ),
//       Expanded(
//         child: DropdownButtonFormField<String>(
//           value: addMaterial,
//           isExpanded: true,
//           dropdownColor: Colors.white,
//           style: const TextStyle(
//             fontFamily: 'Poppins',
//             color: AppColors.textPrimary,
//             fontSize: 12,
//           ),
//           decoration: _fieldDecor('Material'),
//           items: materialOptions
//               .map(
//                 (n) => DropdownMenuItem(
//                   value: n,
//                   child: Text(
//                     n,
//                     style: const TextStyle(fontFamily: 'Poppins', fontSize: 12),
//                   ),
//                 ),
//               )
//               .toList(),
//           onChanged: (v) => setState(() => addMaterial = v),
//         ),
//       ),
//       const SizedBox(width: 6),
//       Expanded(
//         child: TextFormField(
//           controller: addQtyController,
//           keyboardType: TextInputType.number,
//           style: const TextStyle(
//             fontFamily: 'Poppins',
//             color: AppColors.textPrimary,
//             fontSize: 12,
//           ),
//           decoration: _fieldDecor('Qty'),
//         ),
//       ),
//       const SizedBox(width: 6),
//       Expanded(
//         child: DropdownButtonFormField<String>(
//           value: addUnit,
//           isExpanded: true,
//           dropdownColor: Colors.white,
//           style: const TextStyle(
//             fontFamily: 'Poppins',
//             color: AppColors.textPrimary,
//             fontSize: 12,
//           ),
//           decoration: _fieldDecor('Unit'),
//           items: unitOptions
//               .map(
//                 (u) => DropdownMenuItem(
//                   value: u,
//                   child: Text(
//                     u,
//                     style: const TextStyle(fontFamily: 'Poppins', fontSize: 12),
//                   ),
//                 ),
//               )
//               .toList(),
//           onChanged: (v) => setState(() => addUnit = v),
//         ),
//       ),
//       const SizedBox(width: 6),
//       Expanded(
//         child: GestureDetector(
//           onTap: handleAdd,
//           child: Container(
//             padding: const EdgeInsets.symmetric(vertical: 9),
//             decoration: BoxDecoration(
//               gradient: AppColors.gradient,
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: const Center(
//               child: Text(
//                 'Add',
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   fontWeight: FontWeight.w600,
//                   fontSize: 12,
//                   color: Colors.white,
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     ],
//   );

//   Widget _dataRow(dynamic row, int i) => Container(
//     margin: const EdgeInsets.only(bottom: 8),
//     padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
//     decoration: BoxDecoration(
//       color: AppColors.bgItem,
//       borderRadius: BorderRadius.circular(10),
//       border: Border.all(color: AppColors.borderColor.withOpacity(0.12)),
//     ),
//     child: Row(
//       children: [
//         Expanded(
//           child: Text(
//             row['refId'] ?? '-',
//             style: const TextStyle(
//               fontFamily: 'Poppins',
//               fontSize: 12,
//               color: AppColors.textMuted,
//             ),
//             maxLines: 1,
//             overflow: TextOverflow.ellipsis,
//           ),
//         ),
//         Expanded(
//           child: Text(
//             row['subItemName'] ?? '-',
//             style: const TextStyle(
//               fontFamily: 'Poppins',
//               fontSize: 12,
//               fontWeight: FontWeight.w600,
//               color: AppColors.textPrimary,
//             ),
//           ),
//         ),
//         Expanded(
//           child: Container(
//             padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
//             decoration: BoxDecoration(
//               color: AppColors.accentBlue.withOpacity(0.1),
//               borderRadius: BorderRadius.circular(6),
//             ),
//             child: Text(
//               row['quantity'].toString(),
//               style: const TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: 12,
//                 fontWeight: FontWeight.w700,
//                 color: AppColors.accentBlue,
//               ),
//             ),
//           ),
//         ),
//         Expanded(
//           child: Text(
//             row['unit'] ?? '-',
//             style: const TextStyle(
//               fontFamily: 'Poppins',
//               fontSize: 12,
//               color: AppColors.textSecond,
//             ),
//           ),
//         ),
//         Expanded(
//           child: Row(
//             children: [
//               GestureDetector(
//                 onTap: () => setState(() {
//                   editIndex = i;
//                   editMaterial = row['subItemName'];
//                   editUnit = row['unit'];
//                   editQtyController.text = row['quantity'].toString();
//                 }),
//                 child: Container(
//                   padding: const EdgeInsets.all(6),
//                   decoration: BoxDecoration(
//                     color: AppColors.accentBlue.withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(6),
//                   ),
//                   child: const Icon(
//                     Icons.edit,
//                     color: AppColors.accentBlue,
//                     size: 14,
//                   ),
//                 ),
//               ),
//               const SizedBox(width: 6),
//               GestureDetector(
//                 onTap: () => _confirmDelete(row['_id']),
//                 child: Container(
//                   padding: const EdgeInsets.all(6),
//                   decoration: BoxDecoration(
//                     color: const Color(0xFFEF4444).withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(6),
//                   ),
//                   child: const Icon(
//                     Icons.delete,
//                     color: Color(0xFFEF4444),
//                     size: 14,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ],
//     ),
//   );

//   void _confirmDelete(String id) {
//     showDialog(
//       context: context,
//       builder: (_) => AlertDialog(
//         backgroundColor: AppColors.bgCard,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//         title: const Text(
//           'Delete Material',
//           style: TextStyle(fontFamily: 'Poppins', color: AppColors.textPrimary),
//         ),
//         content: const Text(
//           'Are you sure you want to delete this material?',
//           style: TextStyle(fontFamily: 'Poppins', color: AppColors.textSecond),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text(
//               'Cancel',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 color: AppColors.textSecond,
//               ),
//             ),
//           ),
//           ElevatedButton(
//             onPressed: () {
//               Navigator.pop(context);
//               handleDelete(id);
//             },
//             style: ElevatedButton.styleFrom(
//               backgroundColor: const Color(0xFFEF4444),
//             ),
//             child: const Text(
//               'Delete',
//               style: TextStyle(color: Colors.white, fontFamily: 'Poppins'),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _editRow(dynamic row, int i) => Container(
//     margin: const EdgeInsets.only(bottom: 8),
//     padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
//     decoration: BoxDecoration(
//       color: AppColors.bgItem,
//       borderRadius: BorderRadius.circular(10),
//       border: Border.all(
//         color: AppColors.borderColor.withOpacity(0.3),
//         width: 1.5,
//       ),
//     ),
//     child: Row(
//       children: [
//         Expanded(
//           child: Text(
//             row['refId'] ?? '-',
//             style: const TextStyle(
//               fontFamily: 'Poppins',
//               fontSize: 12,
//               color: AppColors.textMuted,
//             ),
//             maxLines: 1,
//             overflow: TextOverflow.ellipsis,
//           ),
//         ),
//         Expanded(
//           child: DropdownButtonFormField<String>(
//             value: editMaterial,
//             isExpanded: true,
//             dropdownColor: Colors.white,
//             style: const TextStyle(
//               fontFamily: 'Poppins',
//               color: AppColors.textPrimary,
//               fontSize: 12,
//             ),
//             decoration: _fieldDecor('Material'),
//             items: materialOptions
//                 .map(
//                   (n) => DropdownMenuItem(
//                     value: n,
//                     child: Text(
//                       n,
//                       style: const TextStyle(
//                         fontFamily: 'Poppins',
//                         fontSize: 12,
//                       ),
//                     ),
//                   ),
//                 )
//                 .toList(),
//             onChanged: (v) => setState(() => editMaterial = v),
//           ),
//         ),
//         const SizedBox(width: 6),
//         Expanded(
//           child: TextFormField(
//             controller: editQtyController,
//             keyboardType: TextInputType.number,
//             style: const TextStyle(
//               fontFamily: 'Poppins',
//               color: AppColors.textPrimary,
//               fontSize: 12,
//             ),
//             decoration: _fieldDecor('Qty'),
//           ),
//         ),
//         const SizedBox(width: 6),
//         Expanded(
//           child: DropdownButtonFormField<String>(
//             value: editUnit,
//             isExpanded: true,
//             dropdownColor: Colors.white,
//             style: const TextStyle(
//               fontFamily: 'Poppins',
//               color: AppColors.textPrimary,
//               fontSize: 12,
//             ),
//             decoration: _fieldDecor('Unit'),
//             items: unitOptions
//                 .map(
//                   (u) => DropdownMenuItem(
//                     value: u,
//                     child: Text(
//                       u,
//                       style: const TextStyle(
//                         fontFamily: 'Poppins',
//                         fontSize: 12,
//                       ),
//                     ),
//                   ),
//                 )
//                 .toList(),
//             onChanged: (v) => setState(() => editUnit = v),
//           ),
//         ),
//         const SizedBox(width: 6),
//         Expanded(
//           child: Row(
//             children: [
//               GestureDetector(
//                 onTap: () => handleUpdate(row['_id']),
//                 child: Container(
//                   padding: const EdgeInsets.all(6),
//                   decoration: BoxDecoration(
//                     color: const Color(0xFF10B981).withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(6),
//                   ),
//                   child: const Icon(
//                     Icons.save,
//                     color: Color(0xFF10B981),
//                     size: 14,
//                   ),
//                 ),
//               ),
//               const SizedBox(width: 6),
//               GestureDetector(
//                 onTap: () => setState(() => editIndex = null),
//                 child: Container(
//                   padding: const EdgeInsets.all(6),
//                   decoration: BoxDecoration(
//                     color: AppColors.textMuted.withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(6),
//                   ),
//                   child: const Icon(
//                     Icons.cancel,
//                     color: AppColors.textMuted,
//                     size: 14,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ],
//     ),
//   );
// }

// // ═══════════════════════════════════════════════════════════════════════════════
// //  SHOP EDIT DIALOG — uses same AccountsService as OrderMaterialPage
// // ═══════════════════════════════════════════════════════════════════════════════

// void _showShopEditDialog({
//   required BuildContext context,
//   required String projectId,
//   required String organizationId,
//   required Map<String, dynamic>? currentShop,
//   required Function(Map<String, dynamic>) onUpdate,
// }) async {
//   // Fetch vendors using the same API as the parent OrderMaterialPage
//   List<Map<String, dynamic>> vendorList = [];
//   try {
//     final response = await AccountsService.getAllVendors(
//       organizationId: organizationId,
//     );
//     if (response.success && response.data != null) {
//       final raw = response.data?['vendors'];
//       if (raw is List) {
//         vendorList = raw
//             .map<Map<String, dynamic>>(
//               (s) => Map<String, dynamic>.from(s as Map),
//             )
//             .toList();
//       }
//     }
//   } catch (_) {
//     ScaffoldMessenger.of(
//       context,
//     ).showSnackBar(const SnackBar(content: Text('Failed to load vendors')));
//     return;
//   }

//   Map<String, dynamic>? selectedVendor = vendorList.isNotEmpty
//       ? vendorList[0]
//       : null;

//   final shopNameController = TextEditingController(
//     text: currentShop?['shopName'] ?? '',
//   );
//   final contactController = TextEditingController(
//     text: currentShop?['contactPerson'] ?? '',
//   );
//   final phoneController = TextEditingController(
//     text: currentShop?['phoneNumber'] ?? '',
//   );
//   final addressController = TextEditingController(
//     text: currentShop?['address'] ?? '',
//   );

//   void fillFromVendor(Map<String, dynamic> v) {
//     final name =
//         (v['shopDisplayName'] != null &&
//             v['shopDisplayName'].toString().isNotEmpty)
//         ? v['shopDisplayName']
//         : v['firstName'] ?? '';
//     shopNameController.text = name;
//     contactController.text = v['firstName'] ?? '';
//     phoneController.text = v['phone']?['mobile'] ?? '';
//     addressController.text = v['shopFullAddress'] ?? '';
//   }

//   final formKey = GlobalKey<FormState>();

//   await showDialog(
//     context: context,
//     builder: (ctx) => StatefulBuilder(
//       builder: (ctx, setDialogState) => AlertDialog(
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
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               const Text(
//                 'Edit Vendor Details',
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   fontWeight: FontWeight.w600,
//                   color: Colors.white,
//                 ),
//               ),
//               GestureDetector(
//                 onTap: () => Navigator.pop(ctx),
//                 child: const Icon(Icons.close, color: Colors.white, size: 18),
//               ),
//             ],
//           ),
//         ),
//         content: SingleChildScrollView(
//           child: Form(
//             key: formKey,
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 // Vendor picker dropdown
//                 if (vendorList.isNotEmpty) ...[
//                   const Text(
//                     'Select Vendor',
//                     style: TextStyle(
//                       fontFamily: 'Poppins',
//                       fontSize: 12,
//                       fontWeight: FontWeight.w600,
//                       color: AppColors.textSecond,
//                     ),
//                   ),
//                   const SizedBox(height: 6),
//                   Container(
//                     padding: const EdgeInsets.symmetric(horizontal: 12),
//                     decoration: BoxDecoration(
//                       color: AppColors.bgItem,
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                     child: DropdownButton<Map<String, dynamic>>(
//                       isExpanded: true,
//                       value: selectedVendor,
//                       underline: const SizedBox(),
//                       style: const TextStyle(
//                         fontFamily: 'Poppins',
//                         color: AppColors.textPrimary,
//                         fontSize: 13,
//                       ),
//                       items: vendorList
//                           .map<DropdownMenuItem<Map<String, dynamic>>>((v) {
//                             final label =
//                                 (v['shopDisplayName'] != null &&
//                                     v['shopDisplayName'].toString().isNotEmpty)
//                                 ? v['shopDisplayName']
//                                 : v['firstName'] ?? '';
//                             return DropdownMenuItem<Map<String, dynamic>>(
//                               value: v,
//                               child: Text(
//                                 label,
//                                 overflow: TextOverflow.ellipsis,
//                                 style: const TextStyle(
//                                   fontFamily: 'Poppins',
//                                   fontSize: 13,
//                                 ),
//                               ),
//                             );
//                           })
//                           .toList(),
//                       onChanged: (v) {
//                         setDialogState(() {
//                           selectedVendor = v;
//                           if (v != null) fillFromVendor(v);
//                         });
//                       },
//                     ),
//                   ),
//                   const SizedBox(height: 14),
//                 ],

//                 // Fields
//                 _dialogField(
//                   shopNameController,
//                   'Vendor Name *',
//                   Icons.store,
//                   validator: (v) =>
//                       (v == null || v.trim().isEmpty) ? 'Required' : null,
//                 ),
//                 const SizedBox(height: 10),
//                 _dialogField(contactController, 'Contact Person', Icons.person),
//                 const SizedBox(height: 10),
//                 _dialogField(
//                   phoneController,
//                   'Phone Number',
//                   Icons.phone,
//                   type: TextInputType.phone,
//                 ),
//                 const SizedBox(height: 10),
//                 _dialogField(
//                   addressController,
//                   'Address',
//                   Icons.location_on,
//                   maxLines: 2,
//                 ),
//                 const SizedBox(height: 16),

//                 // Buttons
//                 Row(
//                   children: [
//                     Expanded(
//                       child: GestureDetector(
//                         onTap: () => Navigator.pop(ctx),
//                         child: Container(
//                           padding: const EdgeInsets.symmetric(vertical: 12),
//                           decoration: BoxDecoration(
//                             color: AppColors.bgItem,
//                             borderRadius: BorderRadius.circular(10),
//                             border: Border.all(
//                               color: AppColors.borderColor.withOpacity(0.25),
//                             ),
//                           ),
//                           child: const Center(
//                             child: Text(
//                               'Cancel',
//                               style: TextStyle(
//                                 fontFamily: 'Poppins',
//                                 color: AppColors.textSecond,
//                               ),
//                             ),
//                           ),
//                         ),
//                       ),
//                     ),
//                     const SizedBox(width: 10),
//                     Expanded(
//                       child: GestureDetector(
//                         onTap: () async {
//                           if (!formKey.currentState!.validate()) return;
//                           try {
//                             // Same API call as OrderMaterialPage
//                             final res = await AccountsService.updateShopData(
//                               projectId: projectId,
//                               shopName: shopNameController.text.trim(),
//                               address: addressController.text.trim(),
//                               contactPerson: contactController.text.trim(),
//                               phoneNumber: phoneController.text.trim(),
//                             );
//                             if (res.success) {
//                               Navigator.pop(ctx);
//                               onUpdate({
//                                 'shopName': shopNameController.text.trim(),
//                                 'contactPerson': contactController.text.trim(),
//                                 'phoneNumber': phoneController.text.trim(),
//                                 'address': addressController.text.trim(),
//                               });
//                               ScaffoldMessenger.of(context).showSnackBar(
//                                 const SnackBar(
//                                   content: Text('Vendor updated successfully'),
//                                 ),
//                               );
//                             } else {
//                               ScaffoldMessenger.of(context).showSnackBar(
//                                 SnackBar(
//                                   content: Text(res.message ?? 'Failed'),
//                                 ),
//                               );
//                             }
//                           } catch (e) {
//                             ScaffoldMessenger.of(context).showSnackBar(
//                               const SnackBar(
//                                 content: Text('Something went wrong'),
//                               ),
//                             );
//                           }
//                         },
//                         child: Container(
//                           padding: const EdgeInsets.symmetric(vertical: 12),
//                           decoration: const BoxDecoration(
//                             gradient: AppColors.gradient,
//                             borderRadius: BorderRadius.all(Radius.circular(10)),
//                           ),
//                           child: const Center(
//                             child: Text(
//                               'Save',
//                               style: TextStyle(
//                                 fontFamily: 'Poppins',
//                                 color: Colors.white,
//                                 fontWeight: FontWeight.w600,
//                               ),
//                             ),
//                           ),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     ),
//   );
// }

// Widget _dialogField(
//   TextEditingController controller,
//   String label,
//   IconData icon, {
//   TextInputType? type,
//   int maxLines = 1,
//   String? Function(String?)? validator,
// }) {
//   return TextFormField(
//     controller: controller,
//     keyboardType: type,
//     maxLines: maxLines,
//     validator: validator,
//     style: const TextStyle(fontFamily: 'Poppins', color: AppColors.textPrimary),
//     decoration: InputDecoration(
//       labelText: label,
//       labelStyle: const TextStyle(
//         fontFamily: 'Poppins',
//         color: AppColors.textSecond,
//         fontSize: 13,
//       ),
//       prefixIcon: Icon(icon, color: AppColors.accentBlue, size: 18),
//       filled: true,
//       fillColor: AppColors.bgItem,
//       border: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(10),
//         borderSide: BorderSide.none,
//       ),
//       focusedBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(10),
//         borderSide: BorderSide(color: AppColors.accentBlue.withOpacity(0.4)),
//       ),
//     ),
//   );
// }
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:vertical_living/bloc/orderMaterial/order_material_bloc.dart';
import 'package:vertical_living/services/material/public_material_order.dart';
import 'package:vertical_living/services/accounting/accounts_service.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/theme/app_colors.dart';

class OrderMaterialsPage extends StatelessWidget {
  final String projectId;
  final String organizationId;

  const OrderMaterialsPage({
    Key? key,
    required this.projectId,
    required this.organizationId,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OrderMaterialBloc()..add(InitializeOrderMaterial()),
      child: BlocBuilder<OrderMaterialBloc, OrderMaterialState>(
        builder: (context, state) {
          return Scaffold(
            backgroundColor: AppColors.bgItem,
            appBar: AppBar(
              backgroundColor: AppColors.bgItem,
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
                    'Order Materials',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 17,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          gradient: AppColors.gradient,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      ShaderMask(
                        shaderCallback: (b) =>
                            AppColors.gradient.createShader(b),
                        child: const Text(
                          'Stage Active',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 11,
                            color: Colors.white,
                            fontWeight: FontWeight.w400,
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
                  child: _GeneratePdfButton(
                    projectId: projectId,
                    organizationId: organizationId,
                  ),
                ),
              ],
            ),
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildShopDetailsCard(context, state),
                    const SizedBox(height: 16),
                    MaterialOrderTableWidget(projectId: projectId),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildShopDetailsCard(BuildContext context, OrderMaterialState state) {
    final shop = state.shop;
    return Container(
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
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  gradient: AppColors.gradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Center(
                  child: Icon(Icons.store, color: Colors.white, size: 18),
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Vendor Details',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => _showShopEditDialog(
                  context: context,
                  projectId: projectId,
                  organizationId: organizationId,
                  currentShop: shop,
                  onUpdate: (updated) {
                    context.read<OrderMaterialBloc>().add(
                      UpdateShopDetails(updated),
                    );
                  },
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.bgItem,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColors.borderColor.withOpacity(0.25),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ShaderMask(
                        shaderCallback: (b) =>
                            AppColors.gradient.createShader(b),
                        child: const Icon(
                          Icons.edit,
                          color: Colors.white,
                          size: 14,
                        ),
                      ),
                      const SizedBox(width: 4),
                      ShaderMask(
                        shaderCallback: (b) =>
                            AppColors.gradient.createShader(b),
                        child: const Text(
                          'Edit',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(height: 1, color: AppColors.borderColor.withOpacity(0.12)),
          const SizedBox(height: 14),
          _kvRow('Vendor Name', shop?['shopName'] ?? '-'),
          _kvRow('Contact', shop?['contactPerson'] ?? '-'),
          _kvRow('Phone', shop?['phoneNumber'] ?? '-'),
          _kvRow('Address', shop?['address'] ?? '-'),
        ],
      ),
    );
  }

  Widget _kvRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecond,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Generate PDF Button ──────────────────────────────────────────────────────

class _GeneratePdfButton extends StatefulWidget {
  final String projectId;
  final String organizationId;

  const _GeneratePdfButton({
    required this.projectId,
    required this.organizationId,
  });

  @override
  State<_GeneratePdfButton> createState() => _GeneratePdfButtonState();
}

class _GeneratePdfButtonState extends State<_GeneratePdfButton> {
  bool _loading = false;

  Future<void> _generate() async {
    if (_loading) return;
    setState(() => _loading = true);
    try {
      final result = await PublicOrderMaterialService(ApiService.dio)
          .generatePdfLink(
            projectId: widget.projectId,
            organizationId: widget.organizationId,
          );

      final url =
          result['pdfUrl'] ??
          result['pdfLink'] ??
          result['url'] ??
          result['link'];

      if (!mounted) return;

      if (url != null && url.toString().isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('PDF generated successfully'),
            action: SnackBarAction(
              label: 'Open',
              onPressed: () async {
                final uri = Uri.parse(url.toString());
                try {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                } catch (_) {
                  await launchUrl(uri, mode: LaunchMode.inAppWebView);
                }
              },
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('PDF generated. Check your downloads or email.'),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to generate PDF: $e')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _generate,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: const BoxDecoration(
          gradient: AppColors.gradient,
          borderRadius: BorderRadius.all(Radius.circular(20)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_loading)
              const SizedBox(
                width: 12,
                height: 12,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            else
              const Icon(Icons.picture_as_pdf, color: Colors.white, size: 13),
            const SizedBox(width: 4),
            Text(
              _loading ? 'Generating...' : 'PDF',
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
//  MATERIAL ORDER TABLE  — card-per-row layout, zero horizontal overflow
// ═══════════════════════════════════════════════════════════════════════════════

class MaterialOrderTableWidget extends StatefulWidget {
  final String projectId;
  const MaterialOrderTableWidget({super.key, required this.projectId});

  @override
  State<MaterialOrderTableWidget> createState() =>
      _MaterialOrderTableWidgetState();
}

class _MaterialOrderTableWidgetState extends State<MaterialOrderTableWidget> {
  late final api = PublicOrderMaterialService(ApiService.dio);
  List<dynamic> rows = [];
  bool loading = false;
  int? editIndex;

  String? addMaterial;
  String? addUnit;
  final addQtyController = TextEditingController(text: '1');
  String? editMaterial;
  String? editUnit;
  final editQtyController = TextEditingController();

  final List<String> materialOptions = const [
    'Cement',
    'Steel Rods',
    'Bricks',
    'Sand',
    'Gravel',
    'Concrete Mix',
    'Paint',
    'Wood Planks',
    'Tiles',
    'Glass',
    'Nails',
    'Screws',
  ];

  final List<String> unitOptions = const [
    'nos',
    'pieces',
    'litre',
    'kg',
    'mm',
    'cm',
    'meter',
    'feet',
    'inch',
    'sqft',
    'sqmm',
    'packet',
    'roll',
    'sheet',
    'set',
    'coil',
    'pair',
  ];

  @override
  void initState() {
    super.initState();
    fetchRows();
  }

  @override
  void dispose() {
    addQtyController.dispose();
    editQtyController.dispose();
    super.dispose();
  }

  Future<void> fetchRows() async {
    setState(() => loading = true);
    try {
      rows = await api.getPublicSubitems(widget.projectId) ?? [];
    } catch (e) {
      rows = [];
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to load materials: $e')));
      }
    }
    setState(() => loading = false);
  }

  Future<void> handleAdd() async {
    if (addMaterial == null || addUnit == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select material and unit')),
      );
      return;
    }
    setState(() => loading = true);
    try {
      await api.addSubItem(
        projectId: widget.projectId,
        subItemName: addMaterial!,
        quantity: int.tryParse(addQtyController.text) ?? 1,
        unit: addUnit!,
      );
      setState(() {
        addMaterial = null;
        addUnit = null;
        addQtyController.text = '1';
      });
      await fetchRows();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Material added successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to add material: $e')));
        setState(() => loading = false);
      }
    }
  }

  Future<void> handleDelete(String id) async {
    setState(() => loading = true);
    try {
      await api.deleteSubItem(projectId: widget.projectId, subItemId: id);
      await fetchRows();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete material')),
        );
        setState(() => loading = false);
      }
    }
  }

  Future<void> handleUpdate(String id) async {
    setState(() => loading = true);
    try {
      await api.updateSubItem(
        projectId: widget.projectId,
        subItemId: id,
        subItemName: editMaterial ?? '',
        quantity: int.tryParse(editQtyController.text) ?? 1,
        unit: editUnit ?? '',
      );
      setState(() {
        editIndex = null;
        editMaterial = null;
        editUnit = null;
        editQtyController.clear();
      });
      await fetchRows();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to update material')),
        );
        setState(() => loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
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
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Section header ──────────────────────────────────────────
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  gradient: AppColors.gradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Center(
                  child: Icon(Icons.inventory_2, color: Colors.white, size: 18),
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Materials List',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              if (!loading)
                Text(
                  '${rows.length} item${rows.length == 1 ? '' : 's'}',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    color: AppColors.textMuted,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),

          if (loading)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 38),
                child: CircularProgressIndicator(color: AppColors.accentBlue),
              ),
            )
          else ...[
            _buildAddSection(),
            const SizedBox(height: 14),
            Container(
              height: 1,
              color: AppColors.borderColor.withOpacity(0.15),
            ),
            const SizedBox(height: 12),
            if (rows.isEmpty)
              _emptyMsg()
            else
              ...List.generate(
                rows.length,
                (i) => editIndex == i
                    ? _editCard(rows[i], i)
                    : _dataCard(rows[i], i),
              ),
          ],
        ],
      ),
    );
  }

  // ── Add section ───────────────────────────────────────────────────────────
  // Uses Column layout — no horizontal overflow possible

  Widget _buildAddSection() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.bgItem,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Add Material',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),

          // Material full-width
          _dropdown<String>(
            value: addMaterial,
            hint: 'Select Material',
            items: materialOptions,
            labelOf: (v) => v,
            onChanged: (v) => setState(() => addMaterial = v),
          ),
          const SizedBox(height: 8),

          // Qty + Unit side by side — only 2 items, safe
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: addQtyController,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    color: AppColors.textPrimary,
                    fontSize: 13,
                  ),
                  decoration: _inputDecor('Quantity'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _dropdown<String>(
                  value: addUnit,
                  hint: 'Select Unit',
                  items: unitOptions,
                  labelOf: (v) => v,
                  onChanged: (v) => setState(() => addUnit = v),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Add button full-width
          GestureDetector(
            onTap: handleAdd,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add, color: Colors.white, size: 16),
                    SizedBox(width: 6),
                    Text(
                      'Add Material',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Empty state ───────────────────────────────────────────────────────────

  Widget _emptyMsg() => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(vertical: 40),
    decoration: BoxDecoration(
      color: AppColors.bgItem,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Column(
      children: [
        ShaderMask(
          shaderCallback: (b) => AppColors.gradient.createShader(b),
          child: const Icon(
            Icons.inbox_outlined,
            size: 40,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'No materials yet.',
          style: TextStyle(
            fontFamily: 'Poppins',
            color: AppColors.textMuted,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Use the form above to add materials.',
          style: TextStyle(
            fontFamily: 'Poppins',
            color: AppColors.textMuted,
            fontSize: 11,
          ),
        ),
      ],
    ),
  );

  // ── Data card — vertical layout, no row columns, zero overflow ────────────

  Widget _dataCard(dynamic row, int i) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.bgItem,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1: Material name + action buttons
          Row(
            children: [
              // Left: icon + name
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.accentBlue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Center(
                  child: Icon(
                    Icons.inventory_2_outlined,
                    color: AppColors.accentBlue,
                    size: 16,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      row['subItemName'] ?? '-',
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'Ref: ${row['refId'] ?? '-'}',
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 10,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              // Action buttons — icon only, fixed small size, no overflow
              _iconBtn(
                icon: Icons.edit_outlined,
                color: AppColors.accentBlue,
                bgColor: AppColors.accentBlue.withOpacity(0.1),
                onTap: () => setState(() {
                  editIndex = i;
                  editMaterial = row['subItemName'];
                  editUnit = row['unit'];
                  editQtyController.text = row['quantity'].toString();
                }),
              ),
              const SizedBox(width: 6),
              _iconBtn(
                icon: Icons.delete_outline,
                color: const Color(0xFFEF4444),
                bgColor: const Color(0xFFEF4444).withOpacity(0.1),
                onTap: () => _confirmDelete(row['_id']),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Row 2: Qty badge + Unit badge side by side
          Row(
            children: [
              _infoBadge(
                label: 'Qty',
                value: '${row['quantity'] ?? 0}',
                valueColor: AppColors.accentBlue,
                bgColor: AppColors.accentBlue.withOpacity(0.08),
              ),
              const SizedBox(width: 8),
              _infoBadge(
                label: 'Unit',
                value: row['unit'] ?? '-',
                valueColor: AppColors.textSecond,
                bgColor: AppColors.borderColor.withOpacity(0.06),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Edit card — same vertical layout ─────────────────────────────────────

  Widget _editCard(dynamic row, int i) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.bgItem,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.accentBlue.withOpacity(0.35),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Ref chip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.accentBlue.withOpacity(0.08),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              'Editing · Ref: ${row['refId'] ?? '-'}',
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 10,
                color: AppColors.accentBlue,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Material full-width
          _dropdown<String>(
            value: editMaterial,
            hint: 'Select Material',
            items: materialOptions,
            labelOf: (v) => v,
            onChanged: (v) => setState(() => editMaterial = v),
          ),
          const SizedBox(height: 8),

          // Qty + Unit
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: editQtyController,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    color: AppColors.textPrimary,
                    fontSize: 13,
                  ),
                  decoration: _inputDecor('Quantity'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _dropdown<String>(
                  value: editUnit,
                  hint: 'Unit',
                  items: unitOptions,
                  labelOf: (v) => v,
                  onChanged: (v) => setState(() => editUnit = v),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Save + Cancel full-width row
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => handleUpdate(row['_id']),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: const Color(0xFF10B981).withOpacity(0.3),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.save_outlined,
                          color: Color(0xFF10B981),
                          size: 15,
                        ),
                        SizedBox(width: 5),
                        Text(
                          'Save',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF10B981),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => editIndex = null),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.textMuted.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppColors.textMuted.withOpacity(0.2),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.close, color: AppColors.textMuted, size: 15),
                        SizedBox(width: 5),
                        Text(
                          'Cancel',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Shared helpers ────────────────────────────────────────────────────────

  Widget _infoBadge({
    required String label,
    required String value,
    required Color valueColor,
    required Color bgColor,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$label: ',
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 11,
                color: AppColors.textMuted,
              ),
            ),
            Flexible(
              child: Text(
                value,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: valueColor,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _iconBtn({
    required IconData icon,
    required Color color,
    required Color bgColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: color, size: 15),
      ),
    );
  }

  Widget _dropdown<T>({
    required T? value,
    required String hint,
    required List<T> items,
    required String Function(T) labelOf,
    required ValueChanged<T?> onChanged,
  }) {
    return DropdownButtonFormField<T>(
      value: value,
      isExpanded: true,
      dropdownColor: Colors.white,
      style: const TextStyle(
        fontFamily: 'Poppins',
        color: AppColors.textPrimary,
        fontSize: 13,
      ),
      decoration: _inputDecor(hint),
      items: items
          .map(
            (item) => DropdownMenuItem<T>(
              value: item,
              child: Text(
                labelOf(item),
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  color: AppColors.textPrimary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          )
          .toList(),
      onChanged: onChanged,
    );
  }

  InputDecoration _inputDecor(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(
      fontFamily: 'Poppins',
      color: AppColors.textMuted,
      fontSize: 12,
    ),
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: AppColors.accentBlue.withOpacity(0.4)),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: AppColors.borderColor.withOpacity(0.2)),
    ),
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
  );

  void _confirmDelete(String id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Delete Material',
          style: TextStyle(fontFamily: 'Poppins', color: AppColors.textPrimary),
        ),
        content: const Text(
          'Are you sure you want to delete this material?',
          style: TextStyle(fontFamily: 'Poppins', color: AppColors.textSecond),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.textSecond,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              handleDelete(id);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
            ),
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.white, fontFamily: 'Poppins'),
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
//  SHOP EDIT DIALOG
// ═══════════════════════════════════════════════════════════════════════════════

void _showShopEditDialog({
  required BuildContext context,
  required String projectId,
  required String organizationId,
  required Map<String, dynamic>? currentShop,
  required Function(Map<String, dynamic>) onUpdate,
}) async {
  List<Map<String, dynamic>> vendorList = [];
  try {
    final response = await AccountsService.getAllVendors(
      organizationId: organizationId,
    );
    if (response.success && response.data != null) {
      final raw = response.data?['vendors'];
      if (raw is List) {
        vendorList = raw
            .map<Map<String, dynamic>>(
              (s) => Map<String, dynamic>.from(s as Map),
            )
            .toList();
      }
    }
  } catch (_) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Failed to load vendors')));
    return;
  }

  Map<String, dynamic>? selectedVendor = vendorList.isNotEmpty
      ? vendorList[0]
      : null;

  String nameFromVendor(Map<String, dynamic> v) =>
      (v['shopDisplayName'] != null &&
          v['shopDisplayName'].toString().isNotEmpty)
      ? v['shopDisplayName']
      : v['firstName'] ?? '';

  final shopNameController = TextEditingController(
    text: selectedVendor != null
        ? nameFromVendor(selectedVendor)
        : (currentShop?['shopName'] ?? ''),
  );
  final contactController = TextEditingController(
    text: selectedVendor?['firstName'] ?? currentShop?['contactPerson'] ?? '',
  );
  final phoneController = TextEditingController(
    text:
        selectedVendor?['phone']?['mobile'] ??
        currentShop?['phoneNumber'] ??
        '',
  );
  final addressController = TextEditingController(
    text: selectedVendor?['shopFullAddress'] ?? currentShop?['address'] ?? '',
  );

  void fillFromVendor(Map<String, dynamic> v) {
    shopNameController.text = nameFromVendor(v);
    contactController.text = v['firstName'] ?? '';
    phoneController.text = v['phone']?['mobile'] ?? '';
    addressController.text = v['shopFullAddress'] ?? '';
  }

  final formKey = GlobalKey<FormState>();

  await showDialog(
    context: context,
    barrierDismissible: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialogState) {
        // Constrain to 92% of screen width — prevents overflow on any device
        final maxW = MediaQuery.of(ctx).size.width * 0.92;
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.symmetric(
            horizontal: MediaQuery.of(ctx).size.width * 0.04,
            vertical: 24,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxW),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Title
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: const BoxDecoration(
                      gradient: AppColors.gradient,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(16),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Edit Vendor Details',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.pop(ctx),
                          child: const Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Content
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Form(
                        key: formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (vendorList.isNotEmpty) ...[
                              const Text(
                                'Select Vendor',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSecond,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.bgItem,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: DropdownButton<Map<String, dynamic>>(
                                  isExpanded: true,
                                  value: selectedVendor,
                                  underline: const SizedBox(),
                                  style: const TextStyle(
                                    fontFamily: 'Poppins',
                                    color: AppColors.textPrimary,
                                    fontSize: 13,
                                  ),
                                  items: vendorList
                                      .map<
                                        DropdownMenuItem<Map<String, dynamic>>
                                      >((v) {
                                        return DropdownMenuItem<
                                          Map<String, dynamic>
                                        >(
                                          value: v,
                                          child: Text(
                                            nameFromVendor(v),
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontFamily: 'Poppins',
                                              fontSize: 13,
                                            ),
                                          ),
                                        );
                                      })
                                      .toList(),
                                  onChanged: (v) => setDialogState(() {
                                    selectedVendor = v;
                                    if (v != null) fillFromVendor(v);
                                  }),
                                ),
                              ),
                              const SizedBox(height: 14),
                            ],
                            _dialogField(
                              shopNameController,
                              'Vendor Name *',
                              Icons.store,
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Required'
                                  : null,
                            ),
                            const SizedBox(height: 10),
                            _dialogField(
                              contactController,
                              'Contact Person',
                              Icons.person,
                            ),
                            const SizedBox(height: 10),
                            _dialogField(
                              phoneController,
                              'Phone Number',
                              Icons.phone,
                              type: TextInputType.phone,
                            ),
                            const SizedBox(height: 10),
                            _dialogField(
                              addressController,
                              'Address',
                              Icons.location_on,
                              maxLines: 2,
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () => Navigator.pop(ctx),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.bgItem,
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: AppColors.borderColor
                                              .withOpacity(0.25),
                                        ),
                                      ),
                                      child: const Center(
                                        child: Text(
                                          'Cancel',
                                          style: TextStyle(
                                            fontFamily: 'Poppins',
                                            color: AppColors.textSecond,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () async {
                                      if (!formKey.currentState!.validate())
                                        return;
                                      try {
                                        final res =
                                            await AccountsService.updateShopData(
                                              projectId: projectId,
                                              shopName: shopNameController.text
                                                  .trim(),
                                              address: addressController.text
                                                  .trim(),
                                              contactPerson: contactController
                                                  .text
                                                  .trim(),
                                              phoneNumber: phoneController.text
                                                  .trim(),
                                            );
                                        if (res.success) {
                                          Navigator.pop(ctx);
                                          onUpdate({
                                            'shopName': shopNameController.text
                                                .trim(),
                                            'contactPerson': contactController
                                                .text
                                                .trim(),
                                            'phoneNumber': phoneController.text
                                                .trim(),
                                            'address': addressController.text
                                                .trim(),
                                          });
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'Vendor updated successfully',
                                              ),
                                            ),
                                          );
                                        } else {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                res.message ?? 'Failed',
                                              ),
                                            ),
                                          );
                                        }
                                      } catch (_) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              'Something went wrong',
                                            ),
                                          ),
                                        );
                                      }
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                      decoration: const BoxDecoration(
                                        gradient: AppColors.gradient,
                                        borderRadius: BorderRadius.all(
                                          Radius.circular(10),
                                        ),
                                      ),
                                      child: const Center(
                                        child: Text(
                                          'Save',
                                          style: TextStyle(
                                            fontFamily: 'Poppins',
                                            color: Colors.white,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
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
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}

Widget _dialogField(
  TextEditingController controller,
  String label,
  IconData icon, {
  TextInputType? type,
  int maxLines = 1,
  String? Function(String?)? validator,
}) {
  return TextFormField(
    controller: controller,
    keyboardType: type,
    maxLines: maxLines,
    validator: validator,
    style: const TextStyle(
      fontFamily: 'Poppins',
      color: AppColors.textPrimary,
      fontSize: 13,
    ),
    decoration: InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(
        fontFamily: 'Poppins',
        color: AppColors.textSecond,
        fontSize: 13,
      ),
      prefixIcon: Icon(icon, color: AppColors.accentBlue, size: 18),
      filled: true,
      fillColor: AppColors.bgItem,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: AppColors.accentBlue.withOpacity(0.4)),
      ),
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
    ),
  );
}
