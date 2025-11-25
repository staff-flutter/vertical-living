import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

import '../bloc/orderMaterial/order_material_bloc.dart';


class OrderMaterialsPage extends StatelessWidget {
  OrderMaterialsPage({Key? key}) : super(key: key);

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
                      label: Text('Generate PDF', style: TextStyle(fontSize: isWide ? 17 : 14)),
                      onPressed: () {}, // TODO: Implement PDF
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
                      _materialsTable(context, state, isWide),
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
                  onTap: () async {
                    // Simulate dialog update; implement full dialog in production
                    final newShop = await showDialog<Map<String, dynamic>>(
                      context: context,
                      builder: (context) {
                        final nameController = TextEditingController(text: shop?['shopName'] ?? '');
                        final contactController = TextEditingController(text: shop?['contactPerson'] ?? '');
                        final phoneController = TextEditingController(text: shop?['phoneNumber'] ?? '');
                        final addressController = TextEditingController(text: shop?['address'] ?? '');
                        return AlertDialog(
                          title: Text('Edit Shop Details'),
                          content: SingleChildScrollView(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                TextField(controller: nameController, decoration: InputDecoration(labelText: 'Shop Name')),
                                TextField(controller: contactController, decoration: InputDecoration(labelText: 'Contact Person')),
                                TextField(controller: phoneController, decoration: InputDecoration(labelText: 'Phone Number')),
                                TextField(controller: addressController, decoration: InputDecoration(labelText: 'Address')),
                              ],
                            ),
                          ),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel')),
                            ElevatedButton(
                              onPressed: () {
                                Navigator.pop(context, {
                                  'shopName': nameController.text,
                                  'contactPerson': contactController.text,
                                  'phoneNumber': phoneController.text,
                                  'address': addressController.text,
                                });
                              },
                              child: Text('Save'),
                            ),
                          ],
                        );
                      },
                    );
                    if (newShop != null) {
                      context.read<OrderMaterialBloc>().add(UpdateShopDetails(newShop));
                    }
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
                  child: Text('Shop Name: ${shop?['shopName']}', style: TextStyle(fontWeight: FontWeight.w600)),
                ),
                Expanded(
                  child: Text('Contact Person: ${shop?['contactPerson']}', style: TextStyle(fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            SizedBox(height: 7),
            Row(
              children: [
                Expanded(
                  child: Text('Phone Number: ${shop?['phoneNumber']}', style: TextStyle(fontWeight: FontWeight.w600)),
                ),
                Expanded(
                  child: Text('Address: ${shop?['address']}', style: TextStyle(fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _materialsTable(BuildContext context, OrderMaterialState state, bool isWide) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
      elevation: 1,
      child: Padding(
        padding: EdgeInsets.fromLTRB(isWide ? 14 : 5, isWide ? 20 : 12, isWide ? 14 : 5, isWide ? 24 : 17),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _tableHeader(isWide),
            _materialEntryRow(context, state),
            Divider(),
            state.materials.isEmpty
                ? _emptyState(context)
                : _materialList(context, state),
          ],
        ),
      ),
    );
  }

  Widget _tableHeader(bool isWide) => Container(
    padding: EdgeInsets.symmetric(vertical: isWide ? 11 : 7, horizontal: 3),
    decoration: BoxDecoration(color: Color(0xFFEFF6FF)),
    child: Row(
      children: [
        Expanded(child: Text('Ref ID', style: _headerTextStyle(isWide))),
        Expanded(child: Text('Material Name', style: _headerTextStyle(isWide))),
        Expanded(child: Text('Quantity', style: _headerTextStyle(isWide))),
        Expanded(child: Text('Unit', style: _headerTextStyle(isWide))),
        Expanded(child: Text('Action', style: _headerTextStyle(isWide))),
      ],
    ),
  );

  TextStyle _headerTextStyle(bool isWide) =>
      TextStyle(fontWeight: FontWeight.bold, fontSize: isWide ? 15 : 12, color: Color(0xFF1E293B));

  // Local controllers for NEW entry row
  final _entryMaterialKey = GlobalKey<FormFieldState>();
  final _entryUnitKey = GlobalKey<FormFieldState>();
  String? selectedMaterial;
  String? selectedUnit;
  final _entryQtyController = TextEditingController(text: '1');

  Widget _materialEntryRow(BuildContext context, OrderMaterialState state) {
    return Row(
      children: [
        Expanded(child: Text('Auto', style: TextStyle(color: Colors.black54))),
        Expanded(
          child: DropdownButtonFormField<String>(
            key: _entryMaterialKey,
            value: selectedMaterial,
            isExpanded: true,
            items: state.materialOptions.map((name) {
              return DropdownMenuItem<String>(value: name, child: Text(name));
            }).toList(),
            onChanged: (val) => selectedMaterial = val,
            decoration: InputDecoration(
              hintText: "Material name",
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(vertical: 10, horizontal: 10),
              isDense: true,
            ),
          ),
        ),
        Expanded(
          child: TextFormField(
            controller: _entryQtyController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(border: OutlineInputBorder(), isDense: true),
          ),
        ),
        Expanded(
          child: DropdownButtonFormField<String>(
            key: _entryUnitKey,
            value: selectedUnit,
            isExpanded: true,
            items: state.unitOptions.map((unit) {
              return DropdownMenuItem<String>(value: unit, child: Text(unit));
            }).toList(),
            onChanged: (val) => selectedUnit = val,
            decoration: InputDecoration(
              hintText: "Select unit",
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(vertical: 10, horizontal: 10),
              isDense: true,
            ),
          ),
        ),
        Expanded(
          child: ElevatedButton(
            onPressed: () {
              if (selectedMaterial != null && selectedUnit != null && _entryQtyController.text.isNotEmpty) {
                context.read<OrderMaterialBloc>().add(
                    AddMaterial(selectedMaterial!, _entryQtyController.text.trim(), selectedUnit!)
                );
                _entryMaterialKey.currentState?.reset();
                _entryUnitKey.currentState?.reset();
                selectedMaterial = null;
                selectedUnit = null;
                _entryQtyController.text = '1';
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB),
              minimumSize: Size(44, 38),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
            ),
            child: Text('Add', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }

  Widget _emptyState(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 38),
      child: Column(
        children: [
          Icon(Icons.inbox_outlined, size: 42, color: Color(0xFFCBD5E1)),
          SizedBox(height: 9),
          Text('No materials yet. Start typing in the row above to add items.',
              style: TextStyle(color: Color(0xFF94A3B8), fontSize: 14)),
        ],
      ),
    );
  }

  Widget _materialList(BuildContext context, OrderMaterialState state) {
    return Column(
      children: [
        for (int i = 0; i < state.materials.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Row(
              children: [
                Expanded(child: Text('Auto')),
                Expanded(child: Text(state.materials[i]['material'] ?? '-', style: TextStyle(fontWeight: FontWeight.w600))),
                Expanded(child: Text(state.materials[i]['quantity'].toString())),
                Expanded(child: Text(state.materials[i]['unit'] ?? '-')),
                Expanded(
                  child: IconButton(
                    icon: Icon(Icons.delete, color: Colors.red),
                    onPressed: () => context.read<OrderMaterialBloc>().add(DeleteMaterial(i)),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

