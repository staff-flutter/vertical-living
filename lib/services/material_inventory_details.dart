// import 'package:flutter/material.dart';
// import 'material_inventory_apis.dart';

// class MaterialInventoryDetailsPage extends StatefulWidget {
//   final String materialId;
//   const MaterialInventoryDetailsPage({super.key, required this.materialId});

//   @override
//   State<MaterialInventoryDetailsPage> createState() => _MaterialInventoryDetailsPageState();
// }

// class _MaterialInventoryDetailsPageState extends State<MaterialInventoryDetailsPage> {
//   bool _isLoading = true;
//   bool _isEditing = false;
//   Map<String, dynamic>? _data;

//   // Edit Controllers
//   final _formKey = GlobalKey<FormState>();
//   final _brandCtrl = TextEditingController();
//   final _categoryCtrl = TextEditingController();
//   final _descCtrl = TextEditingController();
//   final _hsnCtrl = TextEditingController();
//   final _typeCtrl = TextEditingController();

//   List<Map<String, dynamic>> _variants = [];
//   int _selectedVariantIndex = 0;

//   @override
//   void initState() {
//     super.initState();
//     _fetchDetails();
//   }

//   Future<void> _fetchDetails() async {
//     setState(() => _isLoading = true);
//     final res = await MaterialInventoryService.getSingleMaterial(widget.materialId);
//     if (res.success && res.data != null) {
//       _data = res.data;
//       final spec = _data!['specification'] ?? {};

//       // Init Edit Controllers
//       _brandCtrl.text = spec['brand'] ?? '';
//       _categoryCtrl.text = spec['category'] ?? '';
//       _descCtrl.text = spec['description'] ?? '';
//       _hsnCtrl.text = spec['HSN'] ?? '';
//       _typeCtrl.text = spec['type'] ?? '';

//       // Handle variants array from API response
//       final apiVariants = spec['variants'] as List?;
//       if (apiVariants != null && apiVariants.isNotEmpty) {
//         _variants = List<Map<String, dynamic>>.from(apiVariants);
//       } else {
//         // Fallback for flat spec structure
//         _variants = [{
//           'color': spec['cct'] ?? spec['color'] ?? 'Standard',
//           'itemCode': spec['itemCode'] ?? '',
//           'mrp': spec['mrp'] ?? 0,
//           'image': spec['image'] ?? '',
//         }];
//       }
//     }
//     setState(() => _isLoading = false);
//   }

//   Future<void> _saveChanges() async {
//     if (!_formKey.currentState!.validate()) return;
//     setState(() => _isLoading = true);

//     final updatedSpec = {
//       'brand': _brandCtrl.text,
//       'category': _categoryCtrl.text,
//       'description': _descCtrl.text,
//       'HSN': _hsnCtrl.text,
//       'type': _typeCtrl.text,
//       'styleType': _data!['specification']['styleType'], // Keep existing
//       'materialType': _data!['specification']['materialType'], // Keep existing
//       'variants': _variants,
//     };

//     final res = await MaterialInventoryService.updateMaterial(
//       id: widget.materialId,
//       specification: updatedSpec,
//     );

//     setState(() => _isLoading = false);

//     if (res.success) {
//       setState(() {
//         _isEditing = false;
//         _data!['specification'] = updatedSpec; // Local update
//       });
//       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Updated successfully")));
//     } else {
//       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.message)));
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     if (_isLoading && _data == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

//     final spec = _data?['specification'] ?? {};
//     final currentVariant = _variants.isNotEmpty ? _variants[_selectedVariantIndex] : {};

//     return Scaffold(
//       backgroundColor: const Color(0xFFF5F7FA),
//       appBar: AppBar(
//         title: Text(spec['type']?.toString().toUpperCase() ?? "Details"),
//         actions: [
//           if (!_isEditing)
//             ElevatedButton.icon(
//               onPressed: () => setState(() => _isEditing = true),
//               icon: const Icon(Icons.edit, size: 16),
//               label: const Text("Edit Details"),
//               style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB), foregroundColor: Colors.white),
//             )
//           else
//             ElevatedButton.icon(
//               onPressed: _saveChanges,
//               icon: const Icon(Icons.save, size: 16),
//               label: const Text("Save Changes"),
//               style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
//             ),
//           const SizedBox(width: 16),
//         ],
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Form(
//           key: _formKey,
//           child: Column(
//             children: [
//               // TOP SECTION: Image + Specs
//               LayoutBuilder(
//                 builder: (context, constraints) {
//                   bool isWide = constraints.maxWidth > 900;
//                   return Flex(
//                     direction: isWide ? Axis.horizontal : Axis.vertical,
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       // LEFT: Image Display
//                       Container(
//                         width: isWide ? 400 : double.infinity,
//                         height: 400,
//                         padding: const EdgeInsets.all(20),
//                         decoration: BoxDecoration(
//                           color: Colors.white,
//                           borderRadius: BorderRadius.circular(12),
//                           boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
//                         ),
//                         child: Column(
//                           children: [
//                             Expanded(
//                               child: currentVariant['image'] != null && currentVariant['image'].toString().isNotEmpty
//                                   ? Image.network(
//                                       currentVariant['image'],
//                                       fit: BoxFit.contain,
//                                       errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image, size: 100, color: Colors.grey),
//                                     )
//                                   : const Icon(Icons.image, size: 100, color: Colors.grey),
//                             ),
//                             const SizedBox(height: 20),
//                             // Variant Selector
//                             if (_variants.isNotEmpty)
//                               SizedBox(
//                                 height: 60,
//                                 child: ListView.separated(
//                                   scrollDirection: Axis.horizontal,
//                                   itemCount: _variants.length,
//                                   separatorBuilder: (_, __) => const SizedBox(width: 10),
//                                   itemBuilder: (context, index) {
//                                     final v = _variants[index];
//                                     final isSelected = _selectedVariantIndex == index;
//                                     return GestureDetector(
//                                       onTap: () => setState(() => _selectedVariantIndex = index),
//                                       child: Container(
//                                         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//                                         decoration: BoxDecoration(
//                                           border: Border.all(color: isSelected ? Colors.blue : Colors.grey.shade300, width: isSelected ? 2 : 1),
//                                           borderRadius: BorderRadius.circular(8),
//                                           color: Colors.grey.shade50,
//                                         ),
//                                         child: Column(
//                                           mainAxisAlignment: MainAxisAlignment.center,
//                                           children: [
//                                             Text(v['color'] ?? '-', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
//                                           ],
//                                         ),
//                                       ),
//                                     );
//                                   },
//                                 ),
//                               )
//                           ],
//                         ),
//                       ),

//                       if (isWide) const SizedBox(width: 24) else const SizedBox(height: 24),

//                       // RIGHT: Specifications Form/View
//                       Flexible(
//                         child: Card(
//                           elevation: 0,
//                           color: Colors.transparent,
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               _buildHeader("Specifications"),
//                               const SizedBox(height: 16),
//                               _buildGridField("Brand", _brandCtrl, isEditing: _isEditing),
//                               const SizedBox(height: 12),
//                               _buildGridField("Category", _categoryCtrl, isEditing: _isEditing),
//                               const SizedBox(height: 12),
//                               _buildGridField("HSN Code", _hsnCtrl, isEditing: _isEditing),
//                               const SizedBox(height: 12),
//                               _buildGridField("Type", _typeCtrl, isEditing: _isEditing),
//                               const SizedBox(height: 12),
//                               if (_isEditing)
//                                 TextFormField(
//                                   controller: _descCtrl,
//                                   maxLines: 3,
//                                   decoration: const InputDecoration(labelText: "Description", border: OutlineInputBorder()),
//                                 )
//                               else
//                                 Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     const Text("Description", style: TextStyle(color: Colors.grey, fontSize: 12)),
//                                     const SizedBox(height: 4),
//                                     Text(_descCtrl.text, style: const TextStyle(fontSize: 14)),
//                                   ],
//                                 ),
//                             ],
//                           ),
//                         ),
//                       ),
//                     ],
//                   );
//                 },
//               ),

//               const SizedBox(height: 30),

//               // VARIANTS TABLE
//               Container(
//                 width: double.infinity,
//                 padding: const EdgeInsets.all(20),
//                 decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         _buildHeader("Available Variants"),
//                         if (_isEditing)
//                           ElevatedButton.icon(
//                             onPressed: _addVariant,
//                             icon: const Icon(Icons.add, size: 16),
//                             label: const Text("Add Variant"),
//                           )
//                       ],
//                     ),
//                     const SizedBox(height: 16),
//                     SingleChildScrollView(
//                       scrollDirection: Axis.horizontal,
//                       child: DataTable(
//                         columns: const [
//                           DataColumn(label: Text("Color")),
//                           DataColumn(label: Text("Item Code")),
//                           DataColumn(label: Text("MRP (₹)")),
//                           DataColumn(label: Text("Image URL")),
//                           DataColumn(label: Text("Action")),
//                         ],
//                         rows: List.generate(_variants.length, (index) {
//                           final v = _variants[index];
//                           return DataRow(cells: [
//                             DataCell(
//                                 _isEditing
//                                     ? TextFormField(initialValue: v['color'], onChanged: (val) => v['color'] = val)
//                                     : Text(v['color'] ?? '-')
//                             ),
//                             DataCell(
//                                 _isEditing
//                                     ? TextFormField(initialValue: v['itemCode'], onChanged: (val) => v['itemCode'] = val)
//                                     : Text(v['itemCode'] ?? '-')
//                             ),
//                             DataCell(
//                                 _isEditing
//                                     ? TextFormField(initialValue: v['mrp']?.toString(), onChanged: (val) => v['mrp'] = double.tryParse(val) ?? 0)
//                                     : Text("₹${v['mrp']}")
//                             ),
//                             DataCell(
//                                 SizedBox(width: 150, child: Text(v['image'] ?? '', overflow: TextOverflow.ellipsis))
//                             ),
//                             DataCell(
//                                 _isEditing
//                                     ? IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => setState(() => _variants.removeAt(index)))
//                                     : const SizedBox()
//                             ),
//                           ]);
//                         }),
//                       ),
//                     ),
//                   ],
//                 ),
//               )
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   void _addVariant() {
//     setState(() {
//       _variants.add({
//         'color': 'New Color',
//         'itemCode': 'CODE-${DateTime.now().millisecondsSinceEpoch}',
//         'mrp': 0,
//         'image': '',
//       });
//     });
//   }

//   Widget _buildHeader(String title) {
//     return Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF6B21A8))); // Purple color from image
//   }

//   Widget _buildGridField(String label, TextEditingController ctrl, {required bool isEditing}) {
//     if (isEditing) {
//       return TextFormField(
//         controller: ctrl,
//         decoration: InputDecoration(
//           labelText: label,
//           border: const OutlineInputBorder(),
//           isDense: true,
//           filled: true,
//           fillColor: Colors.white,
//         ),
//       );
//     }
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(color: Colors.blue.shade100),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(label.toUpperCase(), style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.purple.shade300)),
//           const SizedBox(height: 4),
//           Text(ctrl.text, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
//         ],
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'material_inventory_apis.dart';
import 'package:vertical_living/theme/app_colors.dart';

class MaterialInventoryDetailsPage extends StatefulWidget {
  final String materialId;
  const MaterialInventoryDetailsPage({super.key, required this.materialId});

  @override
  State<MaterialInventoryDetailsPage> createState() =>
      _MaterialInventoryDetailsPageState();
}

class _MaterialInventoryDetailsPageState
    extends State<MaterialInventoryDetailsPage> {
  bool _isLoading = true;
  bool _isEditing = false;
  Map<String, dynamic>? _data;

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

  @override
  void dispose() {
    _brandCtrl.dispose();
    _categoryCtrl.dispose();
    _descCtrl.dispose();
    _hsnCtrl.dispose();
    _typeCtrl.dispose();
    super.dispose();
  }

  Future<void> _fetchDetails() async {
    setState(() => _isLoading = true);
    final res = await MaterialInventoryService.getSingleMaterial(
      widget.materialId,
    );
    if (res.success && res.data != null) {
      _data = res.data;
      final spec = _data!['specification'] ?? {};
      _brandCtrl.text = spec['brand'] ?? '';
      _categoryCtrl.text = spec['category'] ?? '';
      _descCtrl.text = spec['description'] ?? '';
      _hsnCtrl.text = spec['HSN'] ?? '';
      _typeCtrl.text = spec['type'] ?? '';

      final apiVariants = spec['variants'] as List?;
      if (apiVariants != null && apiVariants.isNotEmpty) {
        _variants = List<Map<String, dynamic>>.from(apiVariants);
      } else {
        _variants = [
          {
            'color': spec['cct'] ?? spec['color'] ?? 'Standard',
            'itemCode': spec['itemCode'] ?? '',
            'mrp': spec['mrp'] ?? 0,
            'image': spec['image'] ?? '',
          },
        ];
      }
      // Clamp selected index after reload
      if (_selectedVariantIndex >= _variants.length) {
        _selectedVariantIndex = 0;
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
      'styleType': _data!['specification']['styleType'],
      'materialType': _data!['specification']['materialType'],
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
        _data!['specification'] = updatedSpec;
      });
      _showSuccess('Updated successfully');
    } else {
      _showError(res.message);
    }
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

  void _showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          msg,
          style: const TextStyle(fontFamily: 'Poppins', fontSize: 13),
        ),
        backgroundColor: const Color(0xFFEF4444),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _showSuccess(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          msg,
          style: const TextStyle(fontFamily: 'Poppins', fontSize: 13),
        ),
        backgroundColor: const Color(0xFF10B981),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading && _data == null) {
      return Scaffold(
        backgroundColor: AppColors.bgItem,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: AppColors.textSecond,
              size: 20,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            'Loading...',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 15,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        body: const Center(
          child: CircularProgressIndicator(color: AppColors.accentBlue),
        ),
      );
    }

    final spec = _data?['specification'] ?? {};
    final currentVariant = _variants.isNotEmpty
        ? _variants[_selectedVariantIndex]
        : {};

    return Scaffold(
      backgroundColor: AppColors.bgItem,
      appBar: _buildAppBar(spec),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hero image card
              _buildImageCard(currentVariant as Map<String, dynamic>),
              const SizedBox(height: 14),

              // Specifications card
              _buildSpecCard(),
              const SizedBox(height: 14),

              // Variants section
              _buildVariantsSection(),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  AppBar _buildAppBar(Map<String, dynamic> spec) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(
          Icons.arrow_back_ios_new_rounded,
          color: AppColors.textSecond,
          size: 20,
        ),
        onPressed: () => Navigator.pop(context),
      ),
      titleSpacing: 0,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            (spec['type']?.toString().toUpperCase() ?? 'Item Details'),
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 15,
              fontWeight: FontWeight.w700,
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
                  'Material details & variants',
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
        if (!_isEditing)
          GestureDetector(
            onTap: () => setState(() => _isEditing = true),
            child: Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: AppColors.accentBlue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.accentBlue.withOpacity(0.2),
                ),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.edit_outlined,
                    size: 14,
                    color: AppColors.accentBlue,
                  ),
                  SizedBox(width: 5),
                  Text(
                    'Edit',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.accentBlue,
                    ),
                  ),
                ],
              ),
            ),
          )
        else ...[
          GestureDetector(
            onTap: () => setState(() => _isEditing = false),
            child: Container(
              margin: const EdgeInsets.only(right: 6),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: AppColors.bgItem,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.borderColor.withOpacity(0.3),
                ),
              ),
              child: const Text(
                'Cancel',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecond,
                ),
              ),
            ),
          ),
          GestureDetector(
            onTap: _saveChanges,
            child: Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: const Color(0xFF10B981),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check, size: 14, color: Colors.white),
                  SizedBox(width: 5),
                  Text(
                    'Save',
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
        ],
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: const Color(0xFFEEEEEE)),
      ),
    );
  }

  Widget _buildImageCard(Map<String, dynamic> currentVariant) {
    return Container(
      width: double.infinity,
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
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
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
                    Icons.image_outlined,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  'Product Image',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          Container(height: 1, color: const Color(0xFFEEEEEE)),

          // Image
          Container(
            height: 220,
            padding: const EdgeInsets.all(20),
            child:
                currentVariant['image'] != null &&
                    currentVariant['image'].toString().isNotEmpty
                ? Image.network(
                    currentVariant['image'],
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.broken_image_outlined,
                      size: 60,
                      color: AppColors.textMuted,
                    ),
                  )
                : const Icon(
                    Icons.image_outlined,
                    size: 60,
                    color: AppColors.textMuted,
                  ),
          ),

          // Variant color selector
          if (_variants.isNotEmpty) ...[
            Container(height: 1, color: const Color(0xFFEEEEEE)),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Select Variant',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textMuted,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 48,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _variants.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (_, index) {
                        final v = _variants[index];
                        final isSelected = _selectedVariantIndex == index;
                        return GestureDetector(
                          onTap: () =>
                              setState(() => _selectedVariantIndex = index),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              gradient: isSelected ? AppColors.gradient : null,
                              color: isSelected ? null : AppColors.bgItem,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.accentBlue
                                    : AppColors.borderColor.withOpacity(0.2),
                                width: isSelected ? 1.5 : 1,
                              ),
                            ),
                            child: Text(
                              v['color']?.toString() ?? '-',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 12,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                color: isSelected
                                    ? Colors.white
                                    : AppColors.textPrimary,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSpecCard() {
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section header
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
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
                    Icons.info_outline,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  'Specifications',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          Container(height: 1, color: const Color(0xFFEEEEEE)),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(child: _specField('Brand', _brandCtrl)),
                    const SizedBox(width: 10),
                    Expanded(child: _specField('Category', _categoryCtrl)),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: _specField('HSN Code', _hsnCtrl)),
                    const SizedBox(width: 10),
                    Expanded(child: _specField('Type', _typeCtrl)),
                  ],
                ),
                const SizedBox(height: 10),
                _specField('Description', _descCtrl, maxLines: 3),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _specField(
    String label,
    TextEditingController ctrl, {
    int maxLines = 1,
  }) {
    if (_isEditing) {
      return TextFormField(
        controller: ctrl,
        maxLines: maxLines,
        style: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 13,
          color: AppColors.textPrimary,
        ),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 12,
            color: AppColors.textMuted,
          ),
          filled: true,
          fillColor: AppColors.bgItem,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(
              color: AppColors.borderColor.withOpacity(0.2),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(
              color: AppColors.accentBlue.withOpacity(0.4),
            ),
          ),
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            vertical: 12,
            horizontal: 12,
          ),
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.bgItem,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: AppColors.accentBlue.withOpacity(0.7),
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            ctrl.text.isEmpty ? '—' : ctrl.text,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVariantsSection() {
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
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
                    Icons.palette_outlined,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Available Variants',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.accentBlue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${_variants.length}',
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.accentBlue,
                    ),
                  ),
                ),
                if (_isEditing) ...[
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _addVariant,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        gradient: AppColors.gradient,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.add, color: Colors.white, size: 13),
                          SizedBox(width: 3),
                          Text(
                            'Add',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Container(height: 1, color: const Color(0xFFEEEEEE)),

          // Variant cards
          if (_variants.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'No variants added',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  color: AppColors.textMuted,
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _variants.length,
              separatorBuilder: (_, __) =>
                  Container(height: 1, color: const Color(0xFFEEEEEE)),
              itemBuilder: (_, index) => _buildVariantCard(index),
            ),
        ],
      ),
    );
  }

  Widget _buildVariantCard(int index) {
    final v = _variants[index];
    final isSelected = _selectedVariantIndex == index;

    return GestureDetector(
      onTap: () => setState(() => _selectedVariantIndex = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.accentBlue.withOpacity(0.04)
              : Colors.transparent,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Variant image
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: AppColors.bgItem,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isSelected
                      ? AppColors.accentBlue.withOpacity(0.4)
                      : AppColors.borderColor.withOpacity(0.2),
                  width: isSelected ? 1.5 : 1,
                ),
              ),
              child: v['image'] != null && v['image'].toString().isNotEmpty
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.network(
                        v['image'],
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.broken_image_outlined,
                          color: AppColors.textMuted,
                          size: 24,
                        ),
                      ),
                    )
                  : const Icon(
                      Icons.image_outlined,
                      color: AppColors.textMuted,
                      size: 24,
                    ),
            ),
            const SizedBox(width: 12),

            // Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_isEditing) ...[
                    _variantTextField(
                      'Color / CCT',
                      v['color']?.toString() ?? '',
                      (val) => v['color'] = val,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: _variantTextField(
                            'Item Code',
                            v['itemCode']?.toString() ?? '',
                            (val) => v['itemCode'] = val,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _variantTextField(
                            'MRP ₹',
                            v['mrp']?.toString() ?? '0',
                            (val) => v['mrp'] = double.tryParse(val) ?? 0,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    _variantTextField(
                      'Image URL',
                      v['image']?.toString() ?? '',
                      (val) => v['image'] = val,
                    ),
                  ] else ...[
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            v['color']?.toString() ?? '-',
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        Text(
                          '₹${v['mrp'] ?? 0}',
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.accentBlue,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      v['itemCode']?.toString() ?? '-',
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                    ),
                    if (isSelected) ...[
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          gradient: AppColors.gradient,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'Viewing',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),

            // Delete (edit mode only)
            if (_isEditing) ...[
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () {
                  setState(() {
                    _variants.removeAt(index);
                    if (_selectedVariantIndex >= _variants.length) {
                      _selectedVariantIndex = _variants.isEmpty
                          ? 0
                          : _variants.length - 1;
                    }
                  });
                },
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEF4444).withOpacity(0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.delete_outline,
                    color: Color(0xFFEF4444),
                    size: 16,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _variantTextField(
    String label,
    String initialValue,
    ValueChanged<String> onChanged, {
    TextInputType keyboardType = TextInputType.text,
  }) => TextFormField(
    initialValue: initialValue,
    onChanged: onChanged,
    keyboardType: keyboardType,
    style: const TextStyle(
      fontFamily: 'Poppins',
      fontSize: 12,
      color: AppColors.textPrimary,
    ),
    decoration: InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 11,
        color: AppColors.textMuted,
      ),
      filled: true,
      fillColor: AppColors.bgItem,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: AppColors.borderColor.withOpacity(0.2)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: AppColors.accentBlue.withOpacity(0.4)),
      ),
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
    ),
  );
}
