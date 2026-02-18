import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vertical_living/services/design/Modular_units_apis.dart';
import 'package:vertical_living/views/project/payment_page.dart';
import 'package:vertical_living/models/project.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/utils/stage_completion_helper.dart';
import 'package:vertical_living/widgets/back_button_widget.dart';

import 'package:vertical_living/widgets/project_detail_page_drawer.dart';
import 'create_modular_page.dart';

class ModularUnitsPage extends StatefulWidget {
  final Project project;
  final Organization organization;
  final UserRole userRole;

  const ModularUnitsPage({
    Key? key,
    required this.project,
    required this.organization,
    required this.userRole,
  }) : super(key: key);

  @override
  State<ModularUnitsPage> createState() => _ModularUnitsPageState();
}

class _ModularUnitsPageState extends State<ModularUnitsPage> {
  /// current list for this page – from either getUnits (unfiltered)
  /// or getAllUnits (filtered)
  late List<Map<String, dynamic>> _units = [];

  bool _isLoading = true;
  String? _error;

  // sort/filter state
  final List<String> _sortByOptions = [
    'Created Date',
    'Amount',
  ];
  String _selectedSortBy = 'Created Date';

  final List<String> _sortOrderOptions = [
    'Descending',
    'Ascending',
  ];
  String _selectedSortOrder = 'Descending';

  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _categoryController = TextEditingController();
  final TextEditingController _minController = TextEditingController();
  final TextEditingController _maxController = TextEditingController();

  bool _filtersExpanded = false;
  bool _filtersApplied = false;

  int? _maxPriceFilter;
  int _page = 1;
  final int _limit = 20;

  @override
  void initState() {
    super.initState();
    _loadUnits(); // default, unfiltered selection
  }

  @override
  void dispose() {
    _searchController.dispose();
    _categoryController.dispose();
    _minController.dispose();
    _maxController.dispose();
    super.dispose();
  }

  // ---------------------- API LOADERS ----------------------

  Future<void> _loadUnits() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    // Use getAllUnits to show all available units, then merge with cart data
    final allUnitsResponse = await ModularUnitsApiService.getAllUnits(
      organizationId: widget.organization.id,
      page: 1,
      limit: 100, // Get more units for default view
      sortBy: 'createdAt',
      sortOrder: 'desc',
    );
    
    final cartResponse = await ModularUnitsApiService.getUnits(widget.project.id);
    
    if (allUnitsResponse.success && allUnitsResponse.data != null) {
      final allUnits = List<Map<String, dynamic>>.from(allUnitsResponse.data!['units'] ?? []);
      
      // Merge cart quantities with all units
      if (cartResponse.success && cartResponse.data != null) {
        final cartUnits = List<Map<String, dynamic>>.from(cartResponse.data!['selectedUnits'] ?? []);
        final cartMap = {for (var unit in cartUnits) unit['_id']: unit};
        
        for (var unit in allUnits) {
          final cartUnit = cartMap[unit['_id']];
          unit['quantity'] = cartUnit?['quantity'] ?? 0;
          unit['singleUnitCost'] = cartUnit?['singleUnitCost'] ?? 0;
        }
      } else {
        // Set default quantities to 0
        for (var unit in allUnits) {
          unit['quantity'] = 0;
          unit['singleUnitCost'] = 0;
        }
      }
      
      setState(() {
        _units = allUnits;
        _isLoading = false;
      });
    } else {
      setState(() {
        _error = allUnitsResponse.message ?? 'Failed to load units';
        _isLoading = false;
      });
    }
  }

  Future<void> _loadFilteredUnits() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final sortByField = _selectedSortBy == 'Amount'
        ? 'fabricationCost'
        : 'createdAt'; // map labels to field names
    final sortOrderValue = _selectedSortOrder == 'Descending' ? 'desc' : 'asc';

    final allUnitsResponse = await ModularUnitsApiService.getAllUnits(
      organizationId: widget.organization.id,
      page: _page,
      limit: _limit,
      maxPrice: _maxPriceFilter,
      sortBy: sortByField,
      sortOrder: sortOrderValue,
    );
    
    final cartResponse = await ModularUnitsApiService.getUnits(widget.project.id);

    if (allUnitsResponse.success && allUnitsResponse.data != null) {
      final allUnits = List<Map<String, dynamic>>.from(allUnitsResponse.data!['units'] ?? []);
      
      // Merge cart quantities with filtered units
      if (cartResponse.success && cartResponse.data != null) {
        final cartUnits = List<Map<String, dynamic>>.from(cartResponse.data!['selectedUnits'] ?? []);
        final cartMap = {for (var unit in cartUnits) unit['_id']: unit};
        
        for (var unit in allUnits) {
          final cartUnit = cartMap[unit['_id']];
          unit['quantity'] = cartUnit?['quantity'] ?? 0;
          unit['singleUnitCost'] = cartUnit?['singleUnitCost'] ?? 0;
        }
      } else {
        // Set default quantities to 0
        for (var unit in allUnits) {
          unit['quantity'] = 0;
          unit['singleUnitCost'] = 0;
        }
      }
      
      setState(() {
        _units = allUnits;
        _isLoading = false;
      });
    } else {
      setState(() {
        _error = allUnitsResponse.message ?? 'Failed to load units';
        _isLoading = false;
      });
    }
  }

  // ---------------------- FILTER ACTIONS ----------------------

  void _applyFilter() {
    setState(() {
      _filtersApplied = true;
      _page = 1;
      _maxPriceFilter = _maxController.text.isNotEmpty
          ? int.tryParse(_maxController.text)
          : null;
    });
    _loadFilteredUnits();
  }

  void _resetFilters() {
    setState(() {
      _filtersApplied = false;
      _page = 1;
      _selectedSortBy = 'Created Date';
      _selectedSortOrder = 'Descending';
      _searchController.clear();
      _categoryController.clear();
      _minController.clear();
      _maxController.clear();
      _maxPriceFilter = null;
    });
    _loadUnits();
  }

  // ---------------------- OTHER ACTIONS ----------------------

  Future<void> _deleteUnit(String unitId) async {
    final res = await ModularUnitsApiService.deleteUnit(
      projectId: widget.project.id,
      unitId: unitId,
    );
    if (!res.success) {
      ToastHelper.showError(res.message ?? 'Failed to delete unit');
      return;
    }
    ToastHelper.showSuccess('Unit deleted');
    _filtersApplied ? _loadFilteredUnits() : _loadUnits();
  }

  Future<void> _openCart() async {
    final res = await ModularUnitsApiService.getUnits(widget.project.id);
    if (!res.success || res.data == null) {
      ToastHelper.showError(res.message ?? 'Failed to fetch selected units');
      return;
    }
    final data = res.data!['data'] ?? res.data!; // handle both wrapping styles

    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SelectedUnitsPage(
          project: widget.project,
          organization: widget.organization,
          userRole: widget.userRole,
          orderData: data as Map<String, dynamic>,
          onCartUpdated: () {
            _filtersApplied ? _loadFilteredUnits() : _loadUnits();
          },
        ),
      ),
    );
  }

  Future<void> _openCreateProductPage() async {
    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => CreateModularProductPage(
          organizationId: widget.organization.id,
        ),
      ),
    );
    if (created == true) {
      _filtersApplied ? _loadFilteredUnits() : _loadUnits();
    }
  }

  // ---------------------- UI ----------------------

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: Padding(
          padding: EdgeInsets.only(left: responsive.getSpacing(12)),
          child: BackButtonWidget(
            color: const Color(0xFF374151),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PaymentPage(
                    project: widget.project,
                    organization: widget.organization,
                    userRole: widget.userRole,
                  ),
                ),
              );
            },
          ),
        ),
        title: Text(
          'Modular Units',
          style: TextStyle(
            fontSize: responsive.getFontSize(18),
            fontWeight: FontWeight.w700,
            color: const Color(0xFF1F2937),
          ),
        ),
        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart_outlined),
                onPressed: _openCart,
              ),
              if (_units.where((u) => (u['quantity'] ?? 0) > 0).isNotEmpty)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    child: Text(
                      '${_units.where((u) => (u['quantity'] ?? 0) > 0).length}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
          Builder(
            builder: (context) => IconButton(
              icon: Icon(
                Icons.menu,
                color: const Color(0xFF374151),
                size: responsive.getIconSize(24),
              ),
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
          ),
        ],
      ),
      drawer: ProjectDetailPageDrawer(
        project: widget.project,
        organization: widget.organization,
        userRole: widget.userRole,
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(responsive.getSpacing(16)),
          child: Column(
            children: [
              // FILTERS CARD
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: ExpansionTile(
                  initiallyExpanded: _filtersExpanded,
                  onExpansionChanged: (v) =>
                      setState(() => _filtersExpanded = v),
                  tilePadding: EdgeInsets.symmetric(
                    horizontal: responsive.getSpacing(20),
                    vertical: responsive.getSpacing(8),
                  ),
                  title: const Text(
                    'Filters',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF111827),
                    ),
                  ),
                  children: [
                    Padding(
                      padding: EdgeInsets.all(responsive.getSpacing(20)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Search'),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _searchController,
                            decoration: const InputDecoration(
                              hintText: 'Name, Serial no...',
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text('Category'),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _categoryController,
                            decoration: const InputDecoration(
                              hintText: 'Wardrobe, Cabinet...',
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text('Amount Range'),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _minController,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    prefixText: '₹',
                                    hintText: 'Min',
                                    border: OutlineInputBorder(),
                                    isDense: true,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextFormField(
                                  controller: _maxController,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    prefixText: '₹',
                                    hintText: 'Max',
                                    border: OutlineInputBorder(),
                                    isDense: true,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          const Text('Sort By'),
                          const SizedBox(height: 6),
                          DropdownButtonFormField<String>(
                            value: _selectedSortBy,
                            items: _sortByOptions
                                .map(
                                  (s) => DropdownMenuItem(
                                value: s,
                                child: Text(s),
                              ),
                            )
                                .toList(),
                            onChanged: (v) {
                              setState(() {
                                _selectedSortBy = v ?? _sortByOptions.first;
                              });
                            },
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text('Sort Order'),
                          const SizedBox(height: 6),
                          DropdownButtonFormField<String>(
                            value: _selectedSortOrder,
                            items: _sortOrderOptions
                                .map(
                                  (o) => DropdownMenuItem(
                                value: o,
                                child: Text(o),
                              ),
                            )
                                .toList(),
                            onChanged: (v) {
                              setState(() {
                                _selectedSortOrder =
                                    v ?? _sortOrderOptions.first;
                              });
                            },
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: _resetFilters,
                                  child: const Text('Reset'),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: _applyFilter,
                                  child: const Text('Apply'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: responsive.getSpacing(16)),

              // Optional "Add Product" button row when filters applied
              if (_filtersApplied && _units.isNotEmpty)
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton.icon(
                    onPressed: _openCreateProductPage,
                    icon: const Icon(Icons.add),
                    label: const Text('Add Product'),
                  ),
                ),

              if (_filtersApplied && _units.isNotEmpty)
                SizedBox(height: responsive.getSpacing(12)),

              // UNITS LIST
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : _error != null
                    ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline,
                          size: 48, color: Colors.red),
                      const SizedBox(height: 16),
                      Text('Error: $_error'),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _filtersApplied
                            ? _loadFilteredUnits
                            : _loadUnits,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
                    : _units.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                  itemCount: _units.length,
                  itemBuilder: (context, index) {
                    final unit = _units[index];
                    final dimension =
                        unit['dimention'] ?? {};
                    final images =
                    (unit['productImages'] ?? []) as List;
                    final imageUrl = images.isNotEmpty
                        ? images[0]['url'] as String?
                        : null;
                    final attrs =
                    (unit['attributes'] ?? []) as List;
                    final int quantity =
                    (unit['quantity'] ?? 0) as int;
                    final num fabricCost =
                        unit['fabricationCost'] ?? 0;
                    final num total =
                        unit['singleUnitCost'] ?? fabricCost;

                    return Card(
                      margin: EdgeInsets.only(
                        bottom: responsive.getSpacing(12),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Stack(
                        children: [
                          Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Stack(
                                children: [
                                  imageUrl != null && imageUrl.isNotEmpty
                                      ? Image.network(
                                          imageUrl,
                                          height: 150,
                                          width: double.infinity,
                                          fit: BoxFit.cover,
                                          errorBuilder: (context, error, stackTrace) {
                                            return Container(
                                              height: 150,
                                              width: double.infinity,
                                              color: Colors.grey[200],
                                              child: const Icon(
                                                Icons.image_not_supported,
                                                size: 50,
                                                color: Colors.grey,
                                              ),
                                            );
                                          },
                                        )
                                      : Container(
                                          height: 150,
                                          width: double.infinity,
                                          color: Colors.grey[200],
                                          child: const Icon(
                                            Icons.image,
                                            size: 50,
                                            color: Colors.grey,
                                          ),
                                        ),
                                  Positioned(
                                    top: 8,
                                    right: 8,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.9),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        unit['category'] ?? 'Category',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Padding(
                                padding:
                                const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      unit['productName'] ??
                                          'Unknown Unit',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight:
                                        FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '# ${unit['serialNo'] ?? 'N/A'}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      'H: ${dimension['height'] ?? '-'}   '
                                          'W: ${dimension['width'] ?? '-'}   '
                                          'D: ${dimension['depth'] ?? '-'} mm',
                                      style: const TextStyle(
                                        fontSize: 12,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: -4,
                                      children: attrs
                                          .map(
                                            (a) => Chip(
                                          label: Text(
                                            a.toString(),
                                            style:
                                            const TextStyle(
                                              fontSize: 11,
                                            ),
                                          ),
                                          padding:
                                          const EdgeInsets
                                              .symmetric(
                                            horizontal: 4,
                                          ),
                                          visualDensity:
                                          VisualDensity
                                              .compact,
                                        ),
                                      )
                                          .toList(),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      '₹$fabricCost',
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight:
                                        FontWeight.w700,
                                        color: Colors.green,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      mainAxisAlignment:
                                      MainAxisAlignment
                                          .spaceBetween,
                                      children: [
                                        Row(
                                          children: [
                                            IconButton(
                                              icon: const Icon(Icons
                                                  .remove_circle_outline),
                                              onPressed:
                                              quantity > 0
                                                  ? () async {
                                                final newQuantity = quantity - 1;
                                                final res = await ModularUnitsApiService.addUnit(
                                                  projectId: widget.project.id,
                                                  product: unit,
                                                  quantity: newQuantity,
                                                  singleUnitCost: (unit['fabricationCost'] ?? 0) * newQuantity,
                                                );
                                                if (res.success) {
                                                  ToastHelper.showSuccess(newQuantity > 0 ? 'Updated cart' : 'Removed from cart');
                                                  // Reload units to update cart count
                                                  _filtersApplied ? _loadFilteredUnits() : _loadUnits();
                                                } else {
                                                  ToastHelper.showError(res.message ?? 'Failed to update cart');
                                                }
                                              }
                                                  : null,
                                            ),
                                            Text(
                                              quantity
                                                  .toString(),
                                            ),
                                            IconButton(
                                              icon: const Icon(Icons
                                                  .add_circle_outline),
                                              onPressed: () async {
                                                final newQuantity = quantity + 1;
                                                final res = await ModularUnitsApiService.addUnit(
                                                  projectId: widget.project.id,
                                                  product: unit,
                                                  quantity: newQuantity,
                                                  singleUnitCost: (unit['fabricationCost'] ?? 0) * newQuantity,
                                                );
                                                if (res.success) {
                                                  ToastHelper.showSuccess('Added to cart');
                                                  // Reload units to update cart count
                                                  _filtersApplied ? _loadFilteredUnits() : _loadUnits();
                                                } else {
                                                  ToastHelper.showError(res.message ?? 'Failed to add to cart');
                                                }
                                              },
                                            ),
                                          ],
                                        ),
                                        Column(
                                          crossAxisAlignment:
                                          CrossAxisAlignment
                                              .end,
                                          children: [
                                            Text(
                                              'Total: ₹$total',
                                              style:
                                              const TextStyle(
                                                fontWeight:
                                                FontWeight
                                                    .w600,
                                              ),
                                            ),
                                            const SizedBox(
                                                height: 4),
                                            ElevatedButton.icon(
                                              onPressed: _openCart,
                                              icon: const Icon(Icons.shopping_cart_outlined),
                                              label: quantity > 0 
                                                  ? Text('Cart ($quantity)')
                                                  : const Text('Cart'),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: quantity > 0 ? Colors.green : null,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          // if (_filtersApplied)
                          //   Positioned(
                          //     top: 8,
                          //     right: 8,
                          //     child: IconButton(
                          //       icon: const Icon(
                          //         Icons.delete_outline,
                          //         color: Colors.red,
                          //       ),
                          //       tooltip: 'Delete unit',
                          //       onPressed: () => _deleteUnit(
                          //         unit['_id'] as String,
                          //       ),
                          //     ),
                          //   ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    if (_filtersApplied) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.inventory_2_outlined,
                size: 48, color: Colors.grey),
            const SizedBox(height: 16),
            const Text('No products match current filters'),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _openCreateProductPage,
              icon: const Icon(Icons.add),
              label: const Text('Add Product'),
            ),
          ],
        ),
      );
    }

    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inventory_2_outlined, size: 48, color: Colors.grey),
          SizedBox(height: 16),
          Text('No modular units found'),
        ],
      ),
    );
  }
}

class SelectedUnitsPage extends StatefulWidget {
  final Project project;
  final Organization organization;
  final UserRole userRole;
  final Map<String, dynamic> orderData; // this is response.data from API
  final VoidCallback? onCartUpdated;

  const SelectedUnitsPage({
    super.key,
    required this.project,
    required this.organization,
    required this.userRole,
    required this.orderData,
    this.onCartUpdated,
  });

  @override
  State<SelectedUnitsPage> createState() => _SelectedUnitsPageState();
}

class _SelectedUnitsPageState extends State<SelectedUnitsPage> {
  late List<Map<String, dynamic>> _selectedUnits;
  late List<Map<String, dynamic>> _pdfList;
  late num _totalCost;

  int get totalUnits => _selectedUnits.length;
  int get totalQuantity => _selectedUnits.fold<int>(
    0,
        (sum, u) => sum + (u['quantity'] ?? 0) as int,
  );

  @override
  void initState() {
    super.initState();
    final data = widget.orderData;
    _selectedUnits =
    List<Map<String, dynamic>>.from(data['selectedUnits'] ?? []);
    _pdfList = List<Map<String, dynamic>>.from(data['pdfList'] ?? []);
    _totalCost = data['totalCost'] ?? 0;
  }

  Future<void> _generatePdf() async {
    final res = await ModularUnitsApiService.generatePdf(widget.project.id);
    if (!res.success) {
      ToastHelper.showError(res.message ?? 'Failed to generate PDF');
      return;
    }
    ToastHelper.showSuccess('PDF generated successfully');
    // Refresh data to get new PDF
    final updatedRes = await ModularUnitsApiService.getUnits(widget.project.id);
    if (updatedRes.success && updatedRes.data != null) {
      setState(() {
        _pdfList = List<Map<String, dynamic>>.from(updatedRes.data!['pdfList'] ?? []);
      });
    }
  }

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      ToastHelper.showError('Unable to open PDF');
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return SafeArea(
        child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 900;

              return Scaffold(
                  backgroundColor: const Color(0xFFF5F7FA),
                  appBar: AppBar(
                    backgroundColor: Colors.white,
                    elevation: 1,
                    leading: IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () => Navigator.pop(context),
                    ),
                    title: const Text('Selected Units'),
                    actions: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Center(
                          child: Text(
                            '₹${_totalCost.toStringAsFixed(2)}',
                            style: const TextStyle(
                              color: Colors.green,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(right: 16),
                        child: ElevatedButton(
                          onPressed: _generatePdf,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF16A34A),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                          ),
                          child: const Text('Generate PDF'),
                        ),
                      ),
                    ],
                  ),
                  body: SingleChildScrollView(
                    padding: EdgeInsets.all(responsive.getSpacing(16)),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                        if (isWide)
                    Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 3,
                        child: _buildUnitsColumn(responsive),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 2,
                        child: _buildOrderSummaryCard(),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 2,
                        child: _buildExportPdfSection(),
                      ),
                    ],
                  )
                  else ...[
                  _buildUnitsColumn(responsive),
              const SizedBox(height: 16),
              _buildOrderSummaryCard(),
              const SizedBox(height: 16),
              _buildExportPdfSection(),]
                    ]),
                  ),
              );
            },
        ),
    );
  }

  // Left column – selected unit cards
  Widget _buildUnitsColumn(ResponsiveHelper responsive) {
    if (_selectedUnits.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Center(
            child: Text('No units in cart'),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: _selectedUnits.map((unit) {
        final dimension = unit['dimention'] ?? {};
        final images = (unit['productImages'] ?? []) as List;
        final imageUrl =
        images.isNotEmpty ? images[0]['url'] as String? : null;
        final attrs = (unit['attributes'] ?? []) as List;
        final int quantity = (unit['quantity'] ?? 0) as int;
        final num unitCost = unit['fabricationCost'] ?? 0;
        final num total = unit['singleUnitCost'] ?? (unitCost * quantity);

        return Card(
          margin: EdgeInsets.only(bottom: responsive.getSpacing(16)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  imageUrl != null && imageUrl.isNotEmpty
                      ? Image.network(
                          imageUrl,
                          height: 180,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              height: 180,
                              width: double.infinity,
                              color: Colors.grey[200],
                              child: const Icon(
                                Icons.image_not_supported,
                                size: 60,
                                color: Colors.grey,
                              ),
                            );
                          },
                        )
                      : Container(
                          height: 180,
                          width: double.infinity,
                          color: Colors.grey[200],
                          child: const Icon(
                            Icons.image,
                            size: 60,
                            color: Colors.grey,
                          ),
                        ),
                  Positioned(
                    bottom: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        unit['category'] ?? 'Category',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                unit['productName'] ?? 'Unknown Unit',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '# ${unit['serialNo'] ?? 'N/A'}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.red),
                          onPressed: () async {
                            final res = await ModularUnitsApiService.addUnit(
                              projectId: widget.project.id,
                              product: unit,
                              quantity: 0,
                              singleUnitCost: 0,
                            );
                            if (res.success) {
                              setState(() {
                                _selectedUnits.removeWhere((u) => u['_id'] == unit['_id']);
                                _totalCost = _selectedUnits.fold<num>(0, (sum, u) => sum + ((u['singleUnitCost'] ?? 0) as num));
                              });
                              widget.onCartUpdated?.call();
                              ToastHelper.showSuccess('Removed from cart');
                            } else {
                              ToastHelper.showError(res.message ?? 'Failed to remove from cart');
                            }
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      children: attrs
                          .map(
                            (a) => Chip(
                          label: Text(
                            a.toString(),
                            style: const TextStyle(fontSize: 11),
                          ),
                          padding:
                          const EdgeInsets.symmetric(horizontal: 4),
                          visualDensity: VisualDensity.compact,
                        ),
                      )
                          .toList(),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Dimensions:',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(

                          ' (${dimension['height'] ?? '-'}H × '
                          '${dimension['width'] ?? '-'}W × '
                          '${dimension['depth'] ?? '-'}D mm)',
                      style: const TextStyle(fontSize: 12),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // quantity controls
                        Row(
                          children: [
                            const Text('Quantity:  '),
                            Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: const Color(0xFFE5E7EB),
                                ),
                              ),
                              child: Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(
                                      Icons.remove_circle_outline,
                                      size: 18,
                                    ),
                                    onPressed: quantity > 0 ? () {
                                      setState(() {
                                        unit['quantity'] = quantity - 1;
                                        unit['singleUnitCost'] = (unit['fabricationCost'] ?? 0) * unit['quantity'];
                                        _totalCost = _selectedUnits.fold<num>(0, (sum, u) => sum + ((u['singleUnitCost'] ?? 0) as num));
                                      });
                                    } : null,
                                  ),
                                  Text(quantity.toString()),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.add_circle_outline,
                                      size: 18,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        unit['quantity'] = quantity + 1;
                                        unit['singleUnitCost'] = (unit['fabricationCost'] ?? 0) * unit['quantity'];
                                        _totalCost = _selectedUnits.fold<num>(0, (sum, u) => sum + ((u['singleUnitCost'] ?? 0) as num));
                                      });
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'Unit Cost: ₹${unitCost.toStringAsFixed(2)}',
                              style: const TextStyle(fontSize: 12),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Total: ₹${total.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  // Middle / right card – Order Summary
  Widget _buildOrderSummaryCard() {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.list_alt_outlined, color: Colors.blue),
                SizedBox(width: 8),
                Text(
                  'Order Summary',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _summaryTile(
                    title: 'Total Units',
                    value: totalUnits.toString(),
                    color: const Color(0xFFE0ECFF),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _summaryTile(
                    title: 'Total Quantity',
                    value: totalQuantity.toString(),
                    color: const Color(0xFFFBE7FF),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _summaryTile(
                    title: 'Total Cost',
                    value: '₹${_totalCost.toStringAsFixed(2)}',
                    color: const Color(0xFFE5FFED),
                    valueColor: Colors.green,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryTile({
    required String title,
    required String value,
    required Color color,
    Color valueColor = const Color(0xFF111827),
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF6B7280),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }

  // Bottom section – Export Order Material
  Widget _buildExportPdfSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Export Order Material',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Generate a PDF document of your order materials',
          style: TextStyle(
            fontSize: 12,
            color: Color(0xFF6B7280),
          ),
        ),
        const SizedBox(height: 12),
        if (_pdfList.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Icon(Icons.picture_as_pdf_outlined, size: 48, color: Colors.grey[400]),
                  const SizedBox(height: 8),
                  const Text('No PDFs generated yet'),
                ],
              ),
            ),
          )
        else
          ..._pdfList.map((pdf) {
            return Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.red[50],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(Icons.picture_as_pdf, color: Colors.red[600], size: 24),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                pdf['originalName'] ?? 'Modular Units Order Summary',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Generated PDF ready for download',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _openUrl(pdf['url'] ?? ''),
                            icon: const Icon(Icons.visibility, size: 16),
                            label: const Text('View'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => _openUrl(pdf['url'] ?? ''),
                            icon: const Icon(Icons.download, size: 16),
                            label: const Text('Download'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
      ],
    );
  }
}
