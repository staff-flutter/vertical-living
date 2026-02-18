import 'dart:math' as math;
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:vertical_living/bloc/orderMaterial/order_material_bloc.dart';
import 'package:vertical_living/services/material/public_material_order.dart';
import 'package:vertical_living/services/core/shop_library_service.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';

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
          final isWide = MediaQuery.of(context).size.width > 720;
          return SafeArea(
            child: Scaffold(
              backgroundColor: const Color(0xFFF9FAFB),
              appBar: AppBar(
                elevation: 0,
                backgroundColor: Colors.white,
                titleSpacing: 0,
                title: Text(
                  'Order Materials',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: isWide ? 26 : 21,
                    color: const Color(0xFF1F2937),
                  ),
                ),
                leading: IconButton(
                  icon: Icon(Icons.arrow_back, color: Colors.black, size: isWide ? 28 : 22),
                  onPressed: () => Navigator.pop(context),
                ),
                actions: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: isWide ? 20 : 12),
                    child: ElevatedButton.icon(
                      icon: Icon(Icons.picture_as_pdf, size: isWide ? 20 : 16),
                      label: Text('Generate PDF', style: TextStyle(fontSize: isWide ? 17 : 14,color:Colors.white)),
                      onPressed: () async {
                        try {
                          final result = await PublicOrderMaterialService(ApiService.dio).generatePdfLink(
                            projectId: projectId,
                            organizationId: organizationId,
                          );
                          if (result.isNotEmpty && result['pdfUrl'] != null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('PDF downloaded successfully'),
                                action: SnackBarAction(
                                  label: 'Open',
                                  onPressed: () async {
                                    final url = result['pdfUrl'];
                                    try {
                                      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
                                    } catch (e) {
                                      await launchUrl(Uri.parse(url), mode: LaunchMode.inAppWebView);
                                    }
                                  },
                                ),
                              ),
                            );
                          }
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Failed to generate PDF')),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2563EB),
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                    ),
                  ),
                ],
              ),
              body: LayoutBuilder(builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    vertical: isWide ? 18 : 8,
                    horizontal: isWide ? constraints.maxWidth * 0.1 : 6,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _shopDetailsCard(context, state, isWide),
                      SizedBox(height: isWide ? 30 : 17),
                      MaterialOrderTableWidget(projectId: projectId),
                    ],
                  ),
                );
              }),
            ),
          );
        },
      ),
    );
  }

  Widget _shopDetailsCard(BuildContext context, OrderMaterialState state, bool isWide) {
    final shop = state.shop;
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
      elevation: 1,
      child: Padding(
        padding: EdgeInsets.all(isWide ? 22 : 11),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Icon(Icons.store, color: Color(0xFF2563EB), size: isWide ? 24 : 19),
                      SizedBox(width: 7),
                      Text('Shop Details',
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: isWide ? 17 : 14)),
                    ],
                  ),
                ),
                InkWell(
                  onTap: () {
                    
                    _showShopEditDialog(
                      context: context,
                      projectId: projectId,
                      organizationId: organizationId,
                      currentShop: shop,
                      onUpdate: (Map<String, dynamic> updatedShop) {
                        context.read<OrderMaterialBloc>().add(UpdateShopDetails(updatedShop));
                      },
                    );
                  },
                  child: Row(
                    children: [
                      Icon(Icons.edit, color: Color(0xFF2563EB), size: isWide ? 20 : 16),
                      SizedBox(width: 3),
                      Text('Edit', style: TextStyle(color: Color(0xFF2563EB))),
                    ],
                  ),
                ),
              ],
            ),
            Divider(),
            Row(
              children: [
                Expanded(
                  child: Text('Shop Name: ${shop?['shopName'] ?? '-'}', style: TextStyle(fontWeight: FontWeight.w600)),
                ),
                Expanded(
                  child: Text('Contact Person: ${shop?['contactPerson'] ?? '-'}', style: TextStyle(fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            SizedBox(height: 7),
            Row(
              children: [
                Expanded(
                  child: Text('Phone Number: ${shop?['phoneNumber'] ?? '-'}', style: TextStyle(fontWeight: FontWeight.w600)),
                ),
                Expanded(
                  child: Text('Address: ${shop?['address'] ?? '-'}', style: TextStyle(fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

}

class MaterialOrderTableWidget extends StatefulWidget {
  final String projectId;
  const MaterialOrderTableWidget({super.key, required this.projectId});

  @override
  State<MaterialOrderTableWidget> createState() => _MaterialOrderTableWidgetState();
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

  final materialOptions = ['Cement', 'Steel Rods', 'Bricks', 'Sand', 'Gravel',
    'Concrete Mix', 'Paint', 'Wood Planks', 'Tiles', 'Glass', 'Nails', 'Screws'
  ];
  final unitOptions = ['nos','pieces','litre','kg','mm','cm','meter','feet','inch','sqft','sqmm','packet','roll','sheet','set','coil','pair'
  ];

  @override
  void initState() {
    super.initState();
    fetchRows();
  }

  Future<void> fetchRows() async {
    setState(() => loading = true);
    try {
      final result = await api.getPublicSubitems(widget.projectId);
      rows = result ?? [];
    } catch (e) {
      
      rows = [];
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load materials: ${e.toString()}')),
      );
    }
    setState(() => loading = false);
  }

  Future<void> handleAdd() async {
    if (addMaterial == null || addUnit == null) return;
    setState(() => loading = true);
    try {
      final result = await api.addSubItem(
        projectId: widget.projectId,
        subItemName: addMaterial!,
        quantity: int.tryParse(addQtyController.text) ?? 1,
        unit: addUnit!,
      );
      
      addMaterial = null;
      addUnit = null;
      addQtyController.text = '1';
      await fetchRows();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Material added successfully')),
      );
    } catch (e) {
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to add material: ${e.toString()}')),
      );
      setState(() => loading = false);
    }
  }

  Future<void> handleDelete(String id) async {
    setState(() => loading = true);
    try {
      await api.deleteSubItem(
        projectId: widget.projectId,
        subItemId: id,
      );
      await fetchRows();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to delete material')),
      );
      setState(() => loading = false);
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
      editIndex = null;
      editMaterial = null;
      editUnit = null;
      editQtyController.clear();
      await fetchRows();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update material')),
      );
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 800;
        final font = (double s) => TextStyle(fontSize: isWide ? s+2 : s);

        return Card(
          margin: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: EdgeInsets.symmetric(
              vertical: isWide ? 28 : 14,
              horizontal: isWide ? 36 : 9,
            ),
            child: loading
                ? Center(child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 38),
                    child: CircularProgressIndicator()))
                : SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SizedBox(
                      width: math.max(constraints.maxWidth, 600),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _tableHeader(font),
                          const SizedBox(height: 6),
                          _addRow(font, isWide),
                          Divider(),
                          if (rows.isEmpty) _emptyMsg(isWide),
                          ...List.generate(rows.length, (i) {
                            return editIndex == i
                                ? _editRow(font, isWide, rows[i], i)
                                : _dataRow(font, isWide, rows[i], i);
                          }),
                        ],
                      ),
                    ),
                  ),
          ),
        );
      },
    );
  }

  Widget _tableHeader(TextStyle Function(double) font) => Container(
    color: const Color(0xFFEFF6FF),
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      children: [
        _colHead('Ref ID', font),
        _colHead('Material Name', font),
        _colHead('Quantity', font),
        _colHead('Unit', font),
        _colHead('Action', font),
      ],
    ),
  );

  Widget _colHead(String label, TextStyle Function(double) font) =>
      Expanded(child: Text(label, style: font(14).copyWith(fontWeight: FontWeight.bold, color: Color(0xFF1E293B))));

  Widget _emptyMsg(bool isWide) => Padding(
    padding: EdgeInsets.symmetric(vertical: isWide ? 44 : 24),
    child: Column(
      children: [
        Icon(Icons.inbox_outlined, size: isWide ? 54 : 38, color: Color(0xFFCBD5E1)),
        SizedBox(height: 9),
        Text('No materials yet. Add from the row above.', style: TextStyle(color: Color(0xFF94A3B8), fontSize: isWide ? 16 : 13)),
      ],
    ),
  );

  Widget _addRow(TextStyle Function(double) font, bool isWide) => Row(
    children: [
      Expanded(child: Text('Auto', style: font(13).copyWith(color: Colors.grey.shade400))),
      Expanded(
        child: DropdownButtonFormField<String>(
          value: addMaterial,
          isExpanded: true,
          items: materialOptions.map((name) => DropdownMenuItem(value: name, child: Text(name,style: TextStyle(color:Colors.black),))).toList(),
          onChanged: (v) => setState(() => addMaterial = v),
          decoration: InputDecoration(
            hintText: "Material name", border: OutlineInputBorder(),
            isDense: true, contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
          ),
          style: font(13),
        ),
      ),
      Expanded(
        child: TextFormField(
          controller: addQtyController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: "Qty", border: OutlineInputBorder(), isDense: true,
            contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
          ),
          style: font(13),
        ),
      ),
      Expanded(
        child: DropdownButtonFormField<String>(
          value: addUnit,
          isExpanded: true,
          items: unitOptions.map((u) => DropdownMenuItem(value: u, child: Text(u,style: TextStyle(color:Colors.black)))).toList(),
          onChanged: (v) => setState(() => addUnit = v),
          decoration: InputDecoration(
            hintText: "Unit", border: OutlineInputBorder(),
            isDense: true, contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
          ),
          style: font(13),
        ),
      ),
      Expanded(
        child: ElevatedButton(
          onPressed: handleAdd,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2563EB),
            minimumSize: Size(isWide ? 54 : 32, isWide ? 38 : 32),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            padding: EdgeInsets.symmetric(horizontal: isWide ? 12 : 6, vertical: isWide ? 8 : 4),
          ),
          child: Text('Add', style: TextStyle(fontWeight: FontWeight.bold, fontSize: isWide ? 14 : 12,color:Colors.white)),
        ),
      ),
    ],
  );

  Widget _dataRow(TextStyle Function(double) font, bool isWide, dynamic row, int i) => Row(
    children: [
      Expanded(child: Text(row['refId'] ?? '-', style: font(13), maxLines: 1, overflow: TextOverflow.ellipsis)),
      Expanded(child: Text(row['subItemName'] ?? '-', style: font(13).copyWith(fontWeight: FontWeight.w600))),
      Expanded(child: Text(row['quantity'].toString(), style: font(13))),
      Expanded(child: Text(row['unit'] ?? '-', style: font(13))),
      Expanded(
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          IconButton(
            icon: Icon(Icons.edit, color: Color(0xFF2563EB), size: isWide ? 20 : 16),
            onPressed: () {
              setState(() {
                editIndex = i;
                editMaterial = row['subItemName'];
                editUnit = row['unit'];
                editQtyController.text = row['quantity'].toString();
              });
            },
            padding: EdgeInsets.all(isWide ? 8 : 4),
            constraints: BoxConstraints(minWidth: isWide ? 40 : 32, minHeight: isWide ? 40 : 32),
          ),
          IconButton(
            icon: Icon(Icons.delete, color: Colors.red, size: isWide ? 20 : 16),
            onPressed: () => handleDelete(row['_id']),
            padding: EdgeInsets.all(isWide ? 8 : 4),
            constraints: BoxConstraints(minWidth: isWide ? 40 : 32, minHeight: isWide ? 40 : 32),
          ),
        ]),
      )
    ],
  );

  Widget _editRow(TextStyle Function(double) font, bool isWide, dynamic row, int i) => Row(
    children: [
      Expanded(child: Text(row['refId'] ?? '-', style: font(13), maxLines: 1, overflow: TextOverflow.ellipsis)),
      Expanded(
        child: DropdownButtonFormField<String>(
          value: editMaterial,
          isExpanded: true,
          dropdownColor: Colors.white,
          items: materialOptions.map((n) => DropdownMenuItem(value: n, child: Text(n,style:TextStyle(color:Colors.black)))).toList(),
          onChanged: (v) => setState(() => editMaterial = v),
          decoration: InputDecoration(border: OutlineInputBorder(), isDense: true, contentPadding: EdgeInsets.symmetric(vertical: 8, horizontal: 8)),
          style: TextStyle(color: Colors.black, fontSize: isWide ? 15 : 13),
        ),
      ),
      Expanded(
        child: TextFormField(
          controller: editQtyController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(border: OutlineInputBorder(), isDense: true, contentPadding: EdgeInsets.symmetric(vertical: 8, horizontal: 8)),
          style: font(13),
        ),
      ),
      Expanded(
        child: DropdownButtonFormField<String>(
          value: editUnit,
          isExpanded: true,
          dropdownColor: Colors.white,
          items: unitOptions.map((u) => DropdownMenuItem(value: u, child: Text(u,style:TextStyle(color:Colors.black)))).toList(),
          onChanged: (v) => setState(() => editUnit = v),
          decoration: InputDecoration(border: OutlineInputBorder(), isDense: true, contentPadding: EdgeInsets.symmetric(vertical: 8, horizontal: 8)),
          style: TextStyle(color: Colors.black, fontSize: isWide ? 15 : 13),
        ),
      ),
      Expanded(
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          IconButton(
            icon: Icon(Icons.save, color: Colors.green, size: isWide ? 20 : 16),
            onPressed: () => handleUpdate(row['_id']),
            padding: EdgeInsets.all(isWide ? 8 : 4),
            constraints: BoxConstraints(minWidth: isWide ? 40 : 32, minHeight: isWide ? 40 : 32),
          ),
          IconButton(
            icon: Icon(Icons.cancel, color: Colors.grey, size: isWide ? 20 : 16),
            onPressed: () => setState(() => editIndex = null),
            padding: EdgeInsets.all(isWide ? 8 : 4),
            constraints: BoxConstraints(minWidth: isWide ? 40 : 32, minHeight: isWide ? 40 : 32),
          ),
        ]),
      ),
    ],
  );
}

  // ---- EDIT SHOP DIALOG ----
  void _showShopEditDialog({
    required BuildContext context,
    required String projectId,
    required String organizationId,
    required Map<String, dynamic>? currentShop,
    required Function(Map<String, dynamic>) onUpdate,
  }) async {
    List<dynamic> shopList = [];
    
    try {
      final response = await ShopLibraryService.getShops(organizationId: organizationId);
      if (response.success && response.data != null) {
        final data = response.data!['data'];
        if (data is List) {
          shopList = data;
        } else if (data is Map) {
          shopList = [data];
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load shops')),
      );
      return;
    }

    Map<String, dynamic>? selectedShop;

    final shopNameController = TextEditingController();
    final contactPersonController = TextEditingController();
    final phoneNumberController = TextEditingController();
    final addressController = TextEditingController();

    void setFields(Map<String, dynamic> shop) {
      shopNameController.text = shop['shopName'] ?? '';
      contactPersonController.text = shop['contactPerson'] ?? '';
      phoneNumberController.text = shop['phoneNumber'] ?? '';
      addressController.text = shop['address'] ?? '';
    }

    final formKey = GlobalKey<FormState>();
    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.store, color: Color(0xFF2563EB)),
                      SizedBox(width: 8),
                      Text(
                        'Shop Details',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'Assignee',
                    style: TextStyle(fontSize: 14),
                  ),

                  const SizedBox(height: 8),

                  DropdownButtonFormField<Map<String, dynamic>>(
                    value: selectedShop,
                    hint: const Text('Select shop'),
                    items: shopList
                        .map<DropdownMenuItem<Map<String, dynamic>>>((s) {
                      return DropdownMenuItem<Map<String, dynamic>>(
                        value: s,
                        child: Text(s['shopName'] ?? ''),
                      );
                    }).toList(),
                    onChanged: (newShop) {
                      setDialogState(() {
                        selectedShop = newShop;
                        if (selectedShop != null) setFields(selectedShop!);
                      });
                    },
                  ),
                ],
              ),

                SizedBox(height: 12),
                  TextFormField(
                    controller: shopNameController,
                    decoration: InputDecoration(labelText: 'Shop Name *', prefixIcon: Icon(Icons.store)),
                    validator: (val) => (val == null || val.trim().isEmpty) ? 'Required' : null,
                  ),
                  SizedBox(height: 12),
                  TextFormField(
                    controller: contactPersonController,
                    decoration: InputDecoration(labelText: 'Contact Person', prefixIcon: Icon(Icons.person)),
                  ),
                  SizedBox(height: 12),
                  TextFormField(
                    controller: phoneNumberController,
                    decoration: InputDecoration(labelText: 'Phone Number', prefixIcon: Icon(Icons.phone)),
                    keyboardType: TextInputType.phone,
                  ),
                  SizedBox(height: 12),
                  TextFormField(
                    controller: addressController,
                    decoration: InputDecoration(labelText: 'Address', prefixIcon: Icon(Icons.location_on)),
                    maxLines: 2,
                  ),
                  SizedBox(height: 16),
                  Divider(),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: Icon(Icons.clear, color: Colors.grey),
                          label: Text('Cancel'),
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          icon: Icon(Icons.save, color: Colors.white),
                          label: Text('Save'),
                          onPressed: () async {
                            if (formKey.currentState!.validate() && selectedShop != null) {
                              
                              final updateResponse = await PublicOrderMaterialService(ApiService.dio).updatePublicShop(
                                projectId: projectId,
                                shopName: shopNameController.text.trim(),
                                address: addressController.text.trim(),
                                contactPerson: contactPersonController.text.trim(),
                                phoneNumber: phoneNumberController.text.trim(),
                              );
                              if (updateResponse.isNotEmpty) {
                                Navigator.pop(context);
                                onUpdate({
                                  ...selectedShop!,
                                  'shopName': shopNameController.text.trim(),
                                  'contactPerson': contactPersonController.text.trim(),
                                  'phoneNumber': phoneNumberController.text.trim(),
                                  'address': addressController.text.trim(),
                                });
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Shop updated successfully')),
                                );
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Failed to update shop')),
                                );
                              }
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color(0xFF2563EB),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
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
      ),
    );
  }

