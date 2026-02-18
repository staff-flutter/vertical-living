import 'package:flutter/material.dart';
import 'package:vertical_living/services/material/ordering_material.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/utils/toast_helper.dart';

class YourOrderCard extends StatefulWidget {
  final String title;
  final String description;
  final int quantity;
  final double unitPrice;
  final double total;
  final int subItemCount;
  final String projectId;
  final String unitId;
  final List<Map<String, dynamic>> subItems;
  final void Function()? onCreateMaterialItem;
  final void Function()? onRefresh;

  const YourOrderCard({
    Key? key,
    required this.title,
    required this.description,
    required this.quantity,
    required this.unitPrice,
    required this.total,
    required this.subItemCount,
    required this.projectId,
    required this.unitId,
    required this.subItems,
    this.onCreateMaterialItem,
    this.onRefresh,
  }) : super(key: key);

  @override
  State<YourOrderCard> createState() => _YourOrderCardState();
}

class _YourOrderCardState extends State<YourOrderCard> {
  bool showMaterialDialog = false;
  late OrderMaterialService _orderService;
  final TextEditingController _materialNameController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController(text: '1');
  String? _selectedUnit = 'nos';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _orderService = OrderMaterialService(ApiService.dio);
  }

  @override
  void dispose() {
    _materialNameController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  Future<void> _addSubItem() async {
    if (_materialNameController.text.isEmpty || _quantityController.text.isEmpty) {
      ToastHelper.showError('Please fill all fields');
      return;
    }

    setState(() => _isLoading = true);
    try {
      await _orderService.addSubItem(
        projectId: widget.projectId,
        unitId: widget.unitId,
        subItemName: _materialNameController.text,
        quantity: int.parse(_quantityController.text),
        unit: _selectedUnit ?? 'kg',
      );
      _materialNameController.clear();
      _quantityController.text = '1';
      ToastHelper.showSuccess('Sub item added successfully');
      widget.onRefresh?.call();
    } catch (e) {
      ToastHelper.showError('${e.toString()}');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteSubItem(String subItemId) async {
    try {
      await _orderService.deleteSubItem(
        projectId: widget.projectId,
        unitId: widget.unitId,
        subItemId: subItemId,
      );
      ToastHelper.showSuccess('Sub item deleted successfully');
      widget.onRefresh?.call();
    } catch (e) {
      ToastHelper.showError(e.toString());
    }
  }

  Future<void> _updateSubItem(String subItemId, String name, int quantity, String unit) async {
    try {
      await _orderService.updateSubItem(
        projectId: widget.projectId,
        unitId: widget.unitId,
        subItemId: subItemId,
        subItemName: name,
        quantity: quantity,
        unit: unit,
      );
      ToastHelper.showSuccess('Sub item updated successfully');
      widget.onRefresh?.call();
    } catch (e) {
      ToastHelper.showError('Failed to update sub item ${e.toString()}');
    }
  }

  Future<void> _deleteAllSubItems() async {
    try {
      await _orderService.deleteAllSubUnits(projectId: widget.projectId);
      ToastHelper.showSuccess('All sub items deleted successfully');
      widget.onRefresh?.call();
    } catch (e) {
      ToastHelper.showError('Failed to delete all sub items ${e.toString()}');
    }
  }

  void _showSubItemsDialog() {
    showDialog(
      context: context,
      builder: (context) => _SubItemsDialog(
        projectId: widget.projectId,
        unitId: widget.unitId,
        subItems: widget.subItems,
        onRefresh: widget.onRefresh,
      ),
    ).then((_) {
      // Call refresh when dialog is closed
      widget.onRefresh?.call();
    });
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isWide = width > 600;

    return Card(
      margin: EdgeInsets.symmetric(horizontal: isWide ? 16 : 6, vertical: isWide ? 16 : 8),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(isWide ? 18 : 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row: image, title, action buttons
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Placeholder Image + qty badge
                Stack(
                  children: [
                    Container(
                      width: isWide ? 56 : 44,
                      height: isWide ? 56 : 44,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.grey[200],
                      ),
                      child: Icon(Icons.image, size: isWide ? 38 : 28, color: Colors.grey[400]),
                    ),
                    Positioned(
                      top: -2, left: -2,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.blue, borderRadius: BorderRadius.circular(7),
                        ),
                        child: Text('×${widget.quantity}', style: TextStyle(fontSize: isWide ? 13 : 11, color: Colors.white)),
                      ),
                    ),
                  ],
                ),
                SizedBox(width: isWide ? 18 : 10),
                // Title, subtitle, and actions
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.title, style: TextStyle(fontWeight: FontWeight.w700, fontSize: isWide ? 16 : 14, color: Colors.grey[900])),
                      SizedBox(height: 3),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50, borderRadius: BorderRadius.circular(7),
                        ),
                        child: Text(widget.description, style: TextStyle(fontSize: isWide ? 12 : 10, color: Colors.blue[900], fontWeight: FontWeight.w600)),
                      ),
                      SizedBox(height: 6),
                      Row(
                        children: [
                          Text("Unit Price", style: TextStyle(fontSize: isWide ? 13 : 11, color: Colors.grey[700], fontWeight: FontWeight.w600)),
                          SizedBox(width: 14),
                          Text("Quantity", style: TextStyle(fontSize: isWide ? 13 : 11, color: Colors.grey[700], fontWeight: FontWeight.w600)),
                        ],
                      ),
                      Row(
                        children: [
                          Text("₹${widget.unitPrice.toStringAsFixed(2)}", style: TextStyle(fontWeight: FontWeight.w700, fontSize: isWide ? 15 : 13, color: Colors.grey[900])),
                          SizedBox(width: 48),
                          Text(widget.quantity.toString(), style: TextStyle(fontSize: isWide ? 15 : 13, fontWeight: FontWeight.w600, color: Colors.grey[900])),
                        ],
                      ),
                    ],
                  ),
                ),
                // Actions (subitem count, Create Material Items)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () {}, // Show subitems if needed
                      child: Text("Total Sub Items : ${widget.subItemCount}", style: TextStyle(fontSize: isWide ? 13 : 11, color: Colors.blue[800], fontWeight: FontWeight.w600)),
                      style: TextButton.styleFrom(minimumSize: Size(0, 0), padding: EdgeInsets.symmetric(horizontal: 8)),
                    ),
                    SizedBox(height: 2),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ElevatedButton(
                          onPressed: () => _showSubItemsDialog(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue[700],
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
                            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                            minimumSize: Size(0, 28),
                          ),
                          child: Text("Manage Items", style: TextStyle(fontSize: isWide ? 11 : 10, color: Colors.white, fontWeight: FontWeight.w600)),
                        ),
                        SizedBox(width: 4),
                        ElevatedButton(
                          onPressed: _deleteAllSubItems,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red[700],
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
                            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                            minimumSize: Size(0, 28),
                          ),
                          child: Icon(Icons.delete_sweep, color: Colors.white, size: isWide ? 16 : 14),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: isWide ? 12 : 6),
            Divider(),
            Row(
              children: [
                Text("Item Total", style: TextStyle(fontSize: isWide ? 14 : 12, color: Colors.grey[700], fontWeight: FontWeight.w600)),
                Spacer(),
                Text("₹${widget.total.toStringAsFixed(2)}", style: TextStyle(fontWeight: FontWeight.w700, color: Colors.blue[900], fontSize: isWide ? 16 : 14)),
              ],
            ),

          ],
        ),
      ),
    );
  }
}

class _SubItemsDialog extends StatefulWidget {
  final String projectId;
  final String unitId;
  final List<Map<String, dynamic>> subItems;
  final VoidCallback? onRefresh;

  const _SubItemsDialog({
    Key? key,
    required this.projectId,
    required this.unitId,
    required this.subItems,
    this.onRefresh,
  }) : super(key: key);

  @override
  State<_SubItemsDialog> createState() => _SubItemsDialogState();
}

class _SubItemsDialogState extends State<_SubItemsDialog> {
  late OrderMaterialService _orderService;
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _qtyController = TextEditingController(text: '1');
  String _selectedUnit = 'nos';
  bool _isLoading = false;
  List<Map<String, dynamic>> _currentSubItems = [];
  
  final unitOptions = ['nos','pieces','litre','kg','mm','cm','meter','feet','inch','sqft','sqmm','packet','roll','sheet','set','coil','pair'];

  @override
  void initState() {
    super.initState();
    _orderService = OrderMaterialService(ApiService.dio);
    _currentSubItems = List.from(widget.subItems);
  }

  Future<void> _refreshSubItems() async {
    try {
      final data = await _orderService.getAllDetails(projectId: widget.projectId);
      final selectedUnits = data['selectedUnits'] as List? ?? [];
      final currentUnit = selectedUnits.firstWhere(
        (unit) => unit['_id'] == widget.unitId,
        orElse: () => null,
      );
      if (currentUnit != null && mounted) {
        setState(() {
          _currentSubItems = List<Map<String, dynamic>>.from(currentUnit['subItems'] ?? []);
        });
      }
    } catch (e) {
      
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        widget.onRefresh?.call();
        return true;
      },
      child: Dialog(
        child: Container(
          width: MediaQuery.of(context).size.width * 0.9,
          height: MediaQuery.of(context).size.height * 0.8,
          padding: EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  Icon(Icons.list, color: Colors.blue[800]),
                  SizedBox(width: 8),
                  Text('Sub Items Management', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  Spacer(),
                  IconButton(
                    onPressed: () {
                      widget.onRefresh?.call();
                      Navigator.pop(context);
                    },
                    icon: Icon(Icons.close),
                  ),
                ],
              ),
            Divider(),
            ElevatedButton(
              onPressed: () => _showAddDialog(),
              child: Text('Add New Sub Item'),
            ),
            SizedBox(height: 16),
              Expanded(
                child: _currentSubItems.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.inbox_outlined, size: 64, color: Colors.grey[400]),
                            SizedBox(height: 16),
                            Text('No sub-items yet', style: TextStyle(fontSize: 16, color: Colors.grey[600])),
                          ],
                        ),
                      )
                    : SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: SingleChildScrollView(
                          child: DataTable(
                            columns: [
                              DataColumn(label: Text('Ref ID', style: TextStyle(fontWeight: FontWeight.w700))),
                              DataColumn(label: Text('Material Name', style: TextStyle(fontWeight: FontWeight.w700))),
                              DataColumn(label: Text('Quantity', style: TextStyle(fontWeight: FontWeight.w700))),
                              DataColumn(label: Text('Unit', style: TextStyle(fontWeight: FontWeight.w700))),
                              DataColumn(label: Text('Actions', style: TextStyle(fontWeight: FontWeight.w700))),
                            ],
                            rows: _currentSubItems.map((item) => _buildDataRow(item)).toList(),
                          ),
                        ),
                      ),
              ),
          ],
        ),
      ),
    ));
  }

  DataRow _buildDataRow(Map<String, dynamic> item) {
    return DataRow(
      cells: [
        DataCell(Text(item['refId'] ?? 'N/A')),
        DataCell(Text(item['subItemName'] ?? '')),
        DataCell(Text((item['quantity'] ?? 1).toString())),
        DataCell(Text(item['unit'] ?? 'kg')),
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: () => _showEditDialog(item),
                icon: Icon(Icons.edit, color: Colors.blue[700], size: 16),
              ),
              IconButton(
                onPressed: () => _deleteSubItem(item['_id'] ?? ''),
                icon: Icon(Icons.delete, color: Colors.red[700], size: 16),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showAddDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add Sub Item'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              decoration: InputDecoration(labelText: 'Material Name'),
            ),
            TextField(
              controller: _qtyController,
              decoration: InputDecoration(labelText: 'Quantity'),
              keyboardType: TextInputType.number,
            ),
            DropdownButtonFormField<String>(
              value: _selectedUnit,
              decoration: InputDecoration(labelText: 'Unit'),
              items: unitOptions.map((unit) => DropdownMenuItem(value: unit, child: Text(unit))).toList(),
              onChanged: (value) => setState(() => _selectedUnit = value ?? 'nos'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: _isLoading ? null : () => _addSubItem(),
            child: _isLoading ? CircularProgressIndicator() : Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(Map<String, dynamic> item) {
    final nameController = TextEditingController(text: item['subItemName'] ?? '');
    final qtyController = TextEditingController(text: (item['quantity'] ?? 1).toString());
    String selectedUnit = item['unit'] ?? 'nos';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text('Edit Sub Item'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: InputDecoration(labelText: 'Material Name'),
              ),
              TextField(
                controller: qtyController,
                decoration: InputDecoration(labelText: 'Quantity'),
                keyboardType: TextInputType.number,
              ),
              DropdownButtonFormField<String>(
                value: selectedUnit,
                decoration: InputDecoration(labelText: 'Unit'),
                items: unitOptions.map((unit) => DropdownMenuItem(value: unit, child: Text(unit))).toList(),
                onChanged: (value) => setState(() => selectedUnit = value ?? 'nos'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                widget.onRefresh?.call();
                Navigator.pop(context);
              },
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                await _updateSubItem(
                  item['_id'] ?? '',
                  nameController.text,
                  int.tryParse(qtyController.text) ?? 1,
                  selectedUnit,
                );
              },
              child: Text('Update'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addSubItem() async {
    if (_nameController.text.isEmpty) {
      ToastHelper.showError('Please enter material name');
      return;
    }

    if (mounted) setState(() => _isLoading = true);
    try {
      final result = await _orderService.addSubItem(
        projectId: widget.projectId,
        unitId: widget.unitId,
        subItemName: _nameController.text,
        quantity: int.tryParse(_qtyController.text) ?? 1,
        unit: _selectedUnit,
      );
      
      // Add to local list immediately
      if (mounted) {
        setState(() {
          _currentSubItems.add({
            '_id': DateTime.now().millisecondsSinceEpoch.toString(), // Temporary ID
            'subItemName': _nameController.text,
            'quantity': int.tryParse(_qtyController.text) ?? 1,
            'unit': _selectedUnit,
            'refId': 'NEW-${_currentSubItems.length + 1}',
          });
        });
      }
      
      _nameController.clear();
      _qtyController.text = '1';
      if (mounted) Navigator.pop(context);
      ToastHelper.showSuccess('Sub item added successfully');
      widget.onRefresh?.call();
      await _refreshSubItems();
    } catch (e) {
      ToastHelper.showError('Failed to add sub item ${e.toString()}');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _updateSubItem(String itemId, String name, int quantity, String unit) async {
    try {
      await _orderService.updateSubItem(
        projectId: widget.projectId,
        unitId: widget.unitId,
        subItemId: itemId,
        subItemName: name,
        quantity: quantity,
        unit: unit,
      );
      
      // Update local list immediately
      final index = _currentSubItems.indexWhere((item) => item['_id'] == itemId);
      if (index != -1 && mounted) {
        setState(() {
          _currentSubItems[index] = {
            ..._currentSubItems[index],
            'subItemName': name,
            'quantity': quantity,
            'unit': unit,
          };
        });
      }
      
      Navigator.pop(context);
      ToastHelper.showSuccess('Sub item updated successfully');
      widget.onRefresh?.call();
      await _refreshSubItems();
    } catch (e) {
      ToastHelper.showError('Failed to update sub item ${e.toString()}');
    }
  }

  Future<void> _deleteSubItem(String itemId) async {
    try {
      await _orderService.deleteSubItem(
        projectId: widget.projectId,
        unitId: widget.unitId,
        subItemId: itemId,
      );
      
      ToastHelper.showSuccess('Sub item deleted successfully');
      widget.onRefresh?.call();
      await _refreshSubItems();
    } catch (e) {
      ToastHelper.showError('Failed to delete sub item ${e.toString()}');
    }
  }
}