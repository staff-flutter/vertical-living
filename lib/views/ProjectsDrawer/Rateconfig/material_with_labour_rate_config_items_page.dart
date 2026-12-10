import 'package:flutter/material.dart';
import 'package:vertical_living/services/RateConfiguration/materialwithlabourrateconfig.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utiils/responsive_helper.dart';
import 'package:vertical_living/views/ProjectsDrawer/Rateconfig/scope_disclaimer_config_page.dart';

/// Items detail page for a Material With Labour Rate Config category.
/// Mirrors LabourRateConfigItemsPage but hits the materialwithlabour
/// endpoints, and adds a "Scope" button that opens the
/// What's Included / Not Included / Disclaimer config for this category.
class MaterialWithLabourRateConfigItemsPage extends StatefulWidget {
  final String organizationId;
  final Map<String, dynamic> category;

  const MaterialWithLabourRateConfigItemsPage({
    Key? key,
    required this.organizationId,
    required this.category,
  }) : super(key: key);

  @override
  State<MaterialWithLabourRateConfigItemsPage> createState() =>
      _MaterialWithLabourRateConfigItemsPageState();
}

class _MaterialWithLabourRateConfigItemsPageState
    extends State<MaterialWithLabourRateConfigItemsPage> {
  final MaterialWithLabourRateConfigService _service =
      MaterialWithLabourRateConfigService();
  final TextEditingController _searchController = TextEditingController();

  List<Map<String, dynamic>> _fieldDefs = [];
  List<Map<String, dynamic>> _items = [];
  List<Map<String, dynamic>> _filtered = [];

  bool _isLoading = true;
  String _error = '';

  final Map<String, TextEditingController> _newItemControllers = {};
  bool _isSavingNew = false;

  String? _editingItemId;
  final Map<String, TextEditingController> _editControllers = {};
  bool _isSavingEdit = false;

  String get _categoryId => widget.category['_id']?.toString() ?? '';
  String get _categoryName => widget.category['name']?.toString() ?? 'Items';

  bool _isNumericField(Map<String, dynamic> f) {
    final type = (f['type'] ?? '').toString().toLowerCase();
    return type == 'number' || type == 'numeric';
  }

  @override
  void initState() {
    super.initState();
    _fieldDefs =
        (widget.category['fields'] as List?)
            ?.whereType<Map>()
            .map((f) => Map<String, dynamic>.from(f))
            .toList() ??
        [];
    for (final f in _fieldDefs) {
      final key = (f['key'] ?? '').toString();
      if (key.isNotEmpty) {
        _newItemControllers[key] = TextEditingController();
      }
    }
    _loadItems();
    _searchController.addListener(_onSearch);
  }

  @override
  void dispose() {
    _searchController.dispose();
    for (final c in _newItemControllers.values) c.dispose();
    for (final c in _editControllers.values) c.dispose();
    super.dispose();
  }

  void _onSearch() {
    final q = _searchController.text.toLowerCase();
    setState(() {
      _filtered = q.isEmpty
          ? List.from(_items)
          : _items.where((item) {
              final data = (item['data'] as Map?) ?? item;
              return _fieldDefs.any((f) {
                final key = (f['key'] ?? '').toString();
                return (data[key] ?? '').toString().toLowerCase().contains(q);
              });
            }).toList();
    });
  }

  Future<void> _loadItems() async {
    setState(() {
      _isLoading = true;
      _error = '';
    });
    try {
      final data = await _service.getItems(widget.organizationId, _categoryId);
      setState(() {
        _items = data.whereType<Map<String, dynamic>>().toList();
        _filtered = List.from(_items);
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  void _showSnack(String msg, {bool isError = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: isError ? Colors.red : Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        content: Text(
          msg,
          style: const TextStyle(fontFamily: 'Poppins', color: Colors.white),
        ),
      ),
    );
  }

  // ── Add new item ──────────────────────────────────────────────────────
  Future<void> _saveNewItem() async {
    final allEmpty = _fieldDefs.every((f) {
      final key = (f['key'] ?? '').toString();
      return (_newItemControllers[key]?.text.trim() ?? '').isEmpty;
    });
    if (allEmpty) {
      _showSnack('Fill at least one field before adding a row');
      return;
    }

    final fieldData = <String, dynamic>{};
    for (final f in _fieldDefs) {
      final key = (f['key'] ?? '').toString();
      if (key.isEmpty) continue;
      final raw = _newItemControllers[key]?.text.trim() ?? '';
      fieldData[key] = _isNumericField(f) ? (num.tryParse(raw) ?? 0) : raw;
    }

    setState(() => _isSavingNew = true);
    try {
      await _service.createItems(
        organizationId: widget.organizationId,
        categoryId: _categoryId,
        items: [
          {
            ...fieldData,
            'categoryId': _categoryId,
            'categoryName': _categoryName,
          },
        ],
      );
      for (final c in _newItemControllers.values) c.clear();
      _showSnack('Item added', isError: false);
      await _loadItems();
    } catch (e) {
      _showSnack('Failed to add item: $e');
    } finally {
      if (mounted) setState(() => _isSavingNew = false);
    }
  }

  // ── Edit item ─────────────────────────────────────────────────────────
  void _startEdit(Map<String, dynamic> item) {
    for (final c in _editControllers.values) c.dispose();
    _editControllers.clear();
    final data = (item['data'] as Map?) ?? item;
    for (final f in _fieldDefs) {
      final key = (f['key'] ?? '').toString();
      if (key.isEmpty) continue;
      _editControllers[key] = TextEditingController(
        text: (data[key] ?? '').toString(),
      );
    }
    setState(() => _editingItemId = item['_id']?.toString());
  }

  void _cancelEdit() => setState(() => _editingItemId = null);

  Future<void> _saveEdit(String itemId) async {
    final fieldData = <String, dynamic>{};
    for (final f in _fieldDefs) {
      final key = (f['key'] ?? '').toString();
      if (key.isEmpty) continue;
      final raw = _editControllers[key]?.text.trim() ?? '';
      fieldData[key] = _isNumericField(f) ? (num.tryParse(raw) ?? 0) : raw;
    }
    setState(() => _isSavingEdit = true);
    try {
      await _service.updateItem(itemId, fieldData);
      _showSnack('Item updated', isError: false);
      setState(() => _editingItemId = null);
      await _loadItems();
    } catch (e) {
      _showSnack('Failed to update: $e');
    } finally {
      if (mounted) setState(() => _isSavingEdit = false);
    }
  }

  Future<void> _deleteItem(String itemId) async {
    final r = ResponsiveHelper(context);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Delete this item?',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
            fontSize: r.sp(16),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'Cancel',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.textMuted,
                fontSize: r.sp(13),
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              'Delete',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: r.sp(13),
              ),
            ),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    try {
      await _service.deleteItem(itemId);
      _showSnack('Item deleted', isError: false);
      await _loadItems();
    } catch (e) {
      _showSnack('Failed to delete: $e');
    }
  }

  void _openScope() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ScopeDisclaimerConfigPage(
          category: widget.category,
          service: _service,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    return Scaffold(
      backgroundColor: AppColors.bgMain,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(r),
            _buildToolbar(r),
            Divider(height: 1, color: AppColors.borderColor.withOpacity(0.2)),
            Expanded(child: _buildBody(r)),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(ResponsiveHelper r) {
    return Container(
      color: AppColors.bgSurface,
      padding: EdgeInsets.symmetric(horizontal: r.gap(8), vertical: r.gap(10)),
      child: Row(
        children: [
          IconButton(
            icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: AppColors.textPrimary,
              size: r.sp(20),
            ),
            onPressed: () => Navigator.pop(context),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          SizedBox(width: r.gap(8)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _categoryName,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                    fontSize: r.sp(16),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'Manage both labour and material charges here',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    color: AppColors.textMuted,
                    fontSize: r.sp(9),
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToolbar(ResponsiveHelper r) {
    return Container(
      color: AppColors.bgSurface,
      padding: EdgeInsets.fromLTRB(r.gap(12), r.gap(8), r.gap(12), r.gap(10)),
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 38,
              child: TextField(
                controller: _searchController,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.sp(12),
                  color: AppColors.textPrimary,
                ),
                decoration: InputDecoration(
                  hintText: 'Search work type...',
                  hintStyle: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.sp(11),
                    color: AppColors.textMuted,
                  ),
                  prefixIcon: Icon(
                    Icons.search,
                    color: AppColors.textMuted,
                    size: r.sp(16),
                  ),
                  filled: true,
                  fillColor: AppColors.bgItem,
                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(
                      color: AppColors.borderColor.withOpacity(0.3),
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(
                      color: AppColors.borderColor.withOpacity(0.3),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: AppColors.accentBlue),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: r.gap(8)),
          GestureDetector(
            onTap: _isSavingNew ? null : _saveNewItem,
            child: Container(
              height: 38,
              padding: EdgeInsets.symmetric(horizontal: r.gap(12)),
              decoration: BoxDecoration(
                gradient: _isSavingNew ? null : AppColors.gradient,
                color: _isSavingNew ? AppColors.textMuted : null,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _isSavingNew
                      ? SizedBox(
                          width: r.sp(14),
                          height: r.sp(14),
                          child: const CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Icon(
                          Icons.save_outlined,
                          color: Colors.white,
                          size: r.sp(15),
                        ),
                  SizedBox(width: r.gap(4)),
                  Text(
                    'Save Items',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: r.sp(12),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(width: r.gap(8)),
          GestureDetector(
            onTap: _openScope,
            child: Container(
              height: 38,
              padding: EdgeInsets.symmetric(horizontal: r.gap(12)),
              decoration: BoxDecoration(
                color: AppColors.textPrimary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.description_outlined,
                    color: Colors.white,
                    size: r.sp(15),
                  ),
                  SizedBox(width: r.gap(4)),
                  Text(
                    'Scope',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: r.sp(12),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(ResponsiveHelper r) {
    if (_fieldDefs.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(r.gap(24)),
          child: Text(
            'This category has no fields configured.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Poppins',
              color: AppColors.textSecond,
              fontSize: r.sp(13),
            ),
          ),
        ),
      );
    }
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.accentBlue),
      );
    }
    if (_error.isNotEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(r.gap(24)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, color: Colors.red, size: r.sp(48)),
              SizedBox(height: r.gap(12)),
              Text(
                _error,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  color: AppColors.textSecond,
                  fontSize: r.sp(13),
                ),
              ),
              SizedBox(height: r.gap(16)),
              GestureDetector(
                onTap: _loadItems,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: r.gap(24),
                    vertical: r.gap(10),
                  ),
                  decoration: BoxDecoration(
                    gradient: AppColors.gradient,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Retry',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: r.sp(13),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.accentBlue,
      onRefresh: _loadItems,
      child: ListView(
        padding: EdgeInsets.all(r.gap(16)),
        children: [
          if (_filtered.isEmpty && _searchController.text.isEmpty)
            _emptyHint(r)
          else if (_filtered.isEmpty)
            Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: r.gap(24)),
                child: Text(
                  'No items match your search',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    color: AppColors.textMuted,
                    fontSize: r.sp(13),
                  ),
                ),
              ),
            )
          else
            ..._filtered.asMap().entries.map(
              (e) => Padding(
                padding: EdgeInsets.only(bottom: r.gap(10)),
                child: _buildItemCard(e.key + 1, e.value, r),
              ),
            ),
          SizedBox(height: r.gap(4)),
          _buildAddItemCard(r),
        ],
      ),
    );
  }

  Widget _emptyHint(ResponsiveHelper r) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: r.gap(24)),
      child: Column(
        children: [
          Icon(
            Icons.construction_outlined,
            color: AppColors.textMuted,
            size: r.sp(44),
          ),
          SizedBox(height: r.gap(10)),
          Text(
            'No items yet — add the first one below',
            style: TextStyle(
              fontFamily: 'Poppins',
              color: AppColors.textSecond,
              fontSize: r.sp(13),
            ),
          ),
        ],
      ),
    );
  }

  // ── Item card ────────────────────────────────────────────────────────
  Widget _buildItemCard(
    int sNo,
    Map<String, dynamic> item,
    ResponsiveHelper r,
  ) {
    final itemId = item['_id']?.toString() ?? '';
    final isEditing = _editingItemId == itemId;
    final data = (item['data'] as Map?) ?? item;
    final updatedAt = (item['updatedAt'] ?? item['createdAt'] ?? '').toString();

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 3, color: AppColors.accentBlue),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.bgSurface,
                  border: Border(
                    top: BorderSide(
                      color: AppColors.borderColor.withOpacity(0.25),
                    ),
                    right: BorderSide(
                      color: AppColors.borderColor.withOpacity(0.25),
                    ),
                    bottom: BorderSide(
                      color: AppColors.borderColor.withOpacity(0.25),
                    ),
                  ),
                ),
                padding: EdgeInsets.all(r.gap(12)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: r.sp(22),
                          height: r.sp(22),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.accentBlue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '$sNo',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w700,
                              fontSize: r.sp(11),
                              color: AppColors.accentBlue,
                            ),
                          ),
                        ),
                        const Spacer(),
                        if (!isEditing) ...[
                          GestureDetector(
                            onTap: () => _startEdit(item),
                            child: Icon(
                              Icons.edit_outlined,
                              color: AppColors.accentBlue,
                              size: r.sp(17),
                            ),
                          ),
                          SizedBox(width: r.gap(12)),
                          GestureDetector(
                            onTap: () => _deleteItem(itemId),
                            child: Icon(
                              Icons.delete_outline_rounded,
                              color: Colors.red,
                              size: r.sp(18),
                            ),
                          ),
                        ] else ...[
                          GestureDetector(
                            onTap: _isSavingEdit ? null : _cancelEdit,
                            child: Icon(
                              Icons.close,
                              color: AppColors.textMuted,
                              size: r.sp(18),
                            ),
                          ),
                          SizedBox(width: r.gap(12)),
                          GestureDetector(
                            onTap: _isSavingEdit
                                ? null
                                : () => _saveEdit(itemId),
                            child: _isSavingEdit
                                ? SizedBox(
                                    width: r.sp(16),
                                    height: r.sp(16),
                                    child: const CircularProgressIndicator(
                                      color: AppColors.accentBlue,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Icon(
                                    Icons.check_circle_outline,
                                    color: Colors.green.shade600,
                                    size: r.sp(19),
                                  ),
                          ),
                        ],
                      ],
                    ),
                    SizedBox(height: r.gap(10)),
                    ..._fieldDefs.map((f) {
                      final key = (f['key'] ?? '').toString();
                      if (key.isEmpty) return const SizedBox.shrink();
                      return Padding(
                        padding: EdgeInsets.only(bottom: r.gap(6)),
                        child: isEditing
                            ? _editFieldRow(key, r)
                            : _viewFieldRow(key, data[key], r),
                      );
                    }),
                    if (updatedAt.isNotEmpty && !isEditing) ...[
                      SizedBox(height: r.gap(4)),
                      Text(
                        'Updated: $updatedAt',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: r.sp(9),
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _viewFieldRow(String key, dynamic value, ResponsiveHelper r) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: r.gap(90),
          child: Text(
            key.toUpperCase(),
            style: TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w600,
              fontSize: r.sp(9),
              color: AppColors.textMuted,
              letterSpacing: 0.3,
            ),
          ),
        ),
        Expanded(
          child: Text(
            (value ?? '—').toString(),
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: r.sp(12),
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _editFieldRow(String key, ResponsiveHelper r) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: r.gap(90),
          child: Text(
            key.toUpperCase(),
            style: TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w600,
              fontSize: r.sp(9),
              color: AppColors.textMuted,
              letterSpacing: 0.3,
            ),
          ),
        ),
        Expanded(child: _smallInput(_editControllers[key], r)),
      ],
    );
  }

  // ── Add new item card ────────────────────────────────────────────────
  Widget _buildAddItemCard(ResponsiveHelper r) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgItem,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.accentBlue.withOpacity(0.35)),
      ),
      padding: EdgeInsets.all(r.gap(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.add_circle_outline,
                color: AppColors.accentBlue,
                size: r.sp(15),
              ),
              SizedBox(width: r.gap(6)),
              Text(
                'Add New Item',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                  fontSize: r.sp(12),
                  color: AppColors.accentBlue,
                ),
              ),
            ],
          ),
          SizedBox(height: r.gap(10)),
          ..._fieldDefs.map((f) {
            final key = (f['key'] ?? '').toString();
            if (key.isEmpty) return const SizedBox.shrink();
            return Padding(
              padding: EdgeInsets.only(bottom: r.gap(8)),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    width: r.gap(90),
                    child: Text(
                      key.toUpperCase(),
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                        fontSize: r.sp(9),
                        color: AppColors.textMuted,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                  Expanded(
                    child: _smallInput(_newItemControllers[key], r, hint: key),
                  ),
                ],
              ),
            );
          }),
          SizedBox(height: r.gap(4)),
          SizedBox(
            width: double.infinity,
            child: GestureDetector(
              onTap: _isSavingNew ? null : _saveNewItem,
              child: Container(
                padding: EdgeInsets.symmetric(vertical: r.gap(10)),
                decoration: BoxDecoration(
                  gradient: _isSavingNew ? null : AppColors.gradient,
                  color: _isSavingNew ? AppColors.textMuted : null,
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: _isSavingNew
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        '+ Add Row',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w600,
                          fontSize: r.sp(12),
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _smallInput(
    TextEditingController? controller,
    ResponsiveHelper r, {
    String? hint,
  }) {
    return SizedBox(
      height: r.sp(34),
      child: TextField(
        controller: controller,
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: r.sp(11),
          color: AppColors.textPrimary,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
            fontFamily: 'Poppins',
            fontSize: r.sp(10),
            color: AppColors.textMuted,
          ),
          filled: true,
          fillColor: AppColors.bgSurface,
          isDense: true,
          contentPadding: EdgeInsets.symmetric(
            horizontal: r.gap(8),
            vertical: r.gap(6),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(7),
            borderSide: BorderSide(
              color: AppColors.borderColor.withOpacity(0.3),
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(7),
            borderSide: BorderSide(
              color: AppColors.borderColor.withOpacity(0.3),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(7),
            borderSide: BorderSide(color: AppColors.accentBlue, width: 1.5),
          ),
        ),
      ),
    );
  }
}
