import 'package:flutter/material.dart';
import 'material_inventory_apis.dart';

class MaterialInventoryDetailsPage extends StatefulWidget {
  final String materialId;
  const MaterialInventoryDetailsPage({super.key, required this.materialId});

  @override
  State<MaterialInventoryDetailsPage> createState() => _MaterialInventoryDetailsPageState();
}

class _MaterialInventoryDetailsPageState extends State<MaterialInventoryDetailsPage> {
  bool _isLoading = true;
  bool _isEditing = false;
  Map<String, dynamic>? _data;

  // Edit Controllers
  final _formKey = GlobalKey<FormState>();
  final _brandCtrl = TextEditingController();
  final _categoryCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _hsnCtrl = TextEditingController();
  final _typeCtrl = TextEditingController();

  List<Map<String, dynamic>> _variants = [];
  int _selectedVariantIndex = 0;

  @override
  void initState() {
    super.initState();
    _fetchDetails();
  }

  Future<void> _fetchDetails() async {
    setState(() => _isLoading = true);
    final res = await MaterialInventoryService.getSingleMaterial(widget.materialId);
    if (res.success && res.data != null) {
      _data = res.data;
      final spec = _data!['specification'] ?? {};

      // Init Edit Controllers
      _brandCtrl.text = spec['brand'] ?? '';
      _categoryCtrl.text = spec['category'] ?? '';
      _descCtrl.text = spec['description'] ?? '';
      _hsnCtrl.text = spec['HSN'] ?? '';
      _typeCtrl.text = spec['type'] ?? '';

      // Handle variants array from API response
      final apiVariants = spec['variants'] as List?;
      if (apiVariants != null && apiVariants.isNotEmpty) {
        _variants = List<Map<String, dynamic>>.from(apiVariants);
      } else {
        // Fallback for flat spec structure
        _variants = [{
          'color': spec['cct'] ?? spec['color'] ?? 'Standard',
          'itemCode': spec['itemCode'] ?? '',
          'mrp': spec['mrp'] ?? 0,
          'image': spec['image'] ?? '',
        }];
      }
    }
    setState(() => _isLoading = false);
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final updatedSpec = {
      'brand': _brandCtrl.text,
      'category': _categoryCtrl.text,
      'description': _descCtrl.text,
      'HSN': _hsnCtrl.text,
      'type': _typeCtrl.text,
      'styleType': _data!['specification']['styleType'], // Keep existing
      'materialType': _data!['specification']['materialType'], // Keep existing
      'variants': _variants,
    };

    final res = await MaterialInventoryService.updateMaterial(
      id: widget.materialId,
      specification: updatedSpec,
    );

    setState(() => _isLoading = false);

    if (res.success) {
      setState(() {
        _isEditing = false;
        _data!['specification'] = updatedSpec; // Local update
      });
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Updated successfully")));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading && _data == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    final spec = _data?['specification'] ?? {};
    final currentVariant = _variants.isNotEmpty ? _variants[_selectedVariantIndex] : {};

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text(spec['type']?.toString().toUpperCase() ?? "Details"),
        actions: [
          if (!_isEditing)
            ElevatedButton.icon(
              onPressed: () => setState(() => _isEditing = true),
              icon: const Icon(Icons.edit, size: 16),
              label: const Text("Edit Details"),
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB), foregroundColor: Colors.white),
            )
          else
            ElevatedButton.icon(
              onPressed: _saveChanges,
              icon: const Icon(Icons.save, size: 16),
              label: const Text("Save Changes"),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
            ),
          const SizedBox(width: 16),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // TOP SECTION: Image + Specs
              LayoutBuilder(
                builder: (context, constraints) {
                  bool isWide = constraints.maxWidth > 900;
                  return Flex(
                    direction: isWide ? Axis.horizontal : Axis.vertical,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // LEFT: Image Display
                      Container(
                        width: isWide ? 400 : double.infinity,
                        height: 400,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
                        ),
                        child: Column(
                          children: [
                            Expanded(
                              child: currentVariant['image'] != null && currentVariant['image'].toString().isNotEmpty
                                  ? Image.network(
                                      currentVariant['image'], 
                                      fit: BoxFit.contain,
                                      errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image, size: 100, color: Colors.grey),
                                    )
                                  : const Icon(Icons.image, size: 100, color: Colors.grey),
                            ),
                            const SizedBox(height: 20),
                            // Variant Selector
                            if (_variants.isNotEmpty)
                              SizedBox(
                                height: 60,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: _variants.length,
                                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                                  itemBuilder: (context, index) {
                                    final v = _variants[index];
                                    final isSelected = _selectedVariantIndex == index;
                                    return GestureDetector(
                                      onTap: () => setState(() => _selectedVariantIndex = index),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                        decoration: BoxDecoration(
                                          border: Border.all(color: isSelected ? Colors.blue : Colors.grey.shade300, width: isSelected ? 2 : 1),
                                          borderRadius: BorderRadius.circular(8),
                                          color: Colors.grey.shade50,
                                        ),
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Text(v['color'] ?? '-', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              )
                          ],
                        ),
                      ),

                      if (isWide) const SizedBox(width: 24) else const SizedBox(height: 24),

                      // RIGHT: Specifications Form/View
                      Flexible(
                        child: Card(
                          elevation: 0,
                          color: Colors.transparent,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildHeader("Specifications"),
                              const SizedBox(height: 16),
                              _buildGridField("Brand", _brandCtrl, isEditing: _isEditing),
                              const SizedBox(height: 12),
                              _buildGridField("Category", _categoryCtrl, isEditing: _isEditing),
                              const SizedBox(height: 12),
                              _buildGridField("HSN Code", _hsnCtrl, isEditing: _isEditing),
                              const SizedBox(height: 12),
                              _buildGridField("Type", _typeCtrl, isEditing: _isEditing),
                              const SizedBox(height: 12),
                              if (_isEditing)
                                TextFormField(
                                  controller: _descCtrl,
                                  maxLines: 3,
                                  decoration: const InputDecoration(labelText: "Description", border: OutlineInputBorder()),
                                )
                              else
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text("Description", style: TextStyle(color: Colors.grey, fontSize: 12)),
                                    const SizedBox(height: 4),
                                    Text(_descCtrl.text, style: const TextStyle(fontSize: 14)),
                                  ],
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 30),

              // VARIANTS TABLE
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildHeader("Available Variants"),
                        if (_isEditing)
                          ElevatedButton.icon(
                            onPressed: _addVariant,
                            icon: const Icon(Icons.add, size: 16),
                            label: const Text("Add Variant"),
                          )
                      ],
                    ),
                    const SizedBox(height: 16),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        columns: const [
                          DataColumn(label: Text("Color")),
                          DataColumn(label: Text("Item Code")),
                          DataColumn(label: Text("MRP (₹)")),
                          DataColumn(label: Text("Image URL")),
                          DataColumn(label: Text("Action")),
                        ],
                        rows: List.generate(_variants.length, (index) {
                          final v = _variants[index];
                          return DataRow(cells: [
                            DataCell(
                                _isEditing
                                    ? TextFormField(initialValue: v['color'], onChanged: (val) => v['color'] = val)
                                    : Text(v['color'] ?? '-')
                            ),
                            DataCell(
                                _isEditing
                                    ? TextFormField(initialValue: v['itemCode'], onChanged: (val) => v['itemCode'] = val)
                                    : Text(v['itemCode'] ?? '-')
                            ),
                            DataCell(
                                _isEditing
                                    ? TextFormField(initialValue: v['mrp']?.toString(), onChanged: (val) => v['mrp'] = double.tryParse(val) ?? 0)
                                    : Text("₹${v['mrp']}")
                            ),
                            DataCell(
                                SizedBox(width: 150, child: Text(v['image'] ?? '', overflow: TextOverflow.ellipsis))
                            ),
                            DataCell(
                                _isEditing
                                    ? IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => setState(() => _variants.removeAt(index)))
                                    : const SizedBox()
                            ),
                          ]);
                        }),
                      ),
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  void _addVariant() {
    setState(() {
      _variants.add({
        'color': 'New Color',
        'itemCode': 'CODE-${DateTime.now().millisecondsSinceEpoch}',
        'mrp': 0,
        'image': '',
      });
    });
  }

  Widget _buildHeader(String title) {
    return Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF6B21A8))); // Purple color from image
  }

  Widget _buildGridField(String label, TextEditingController ctrl, {required bool isEditing}) {
    if (isEditing) {
      return TextFormField(
        controller: ctrl,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          isDense: true,
          filled: true,
          fillColor: Colors.white,
        ),
      );
    }
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(), style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.purple.shade300)),
          const SizedBox(height: 4),
          Text(ctrl.text, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}