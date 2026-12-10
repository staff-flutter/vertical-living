import 'package:flutter/material.dart';
import 'package:vertical_living/services/RateConfiguration/labourrateconfig.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utiils/responsive_helper.dart';
import 'package:vertical_living/views/ProjectsDrawer/Rateconfig/labourratedetails.dart';

class LabourRateConfigPage extends StatefulWidget {
  final String organizationId;

  const LabourRateConfigPage({Key? key, required this.organizationId})
    : super(key: key);

  @override
  State<LabourRateConfigPage> createState() => _LabourRateConfigPageState();
}

class _LabourRateConfigPageState extends State<LabourRateConfigPage> {
  final LabourRateConfigService _service = LabourRateConfigService();
  final TextEditingController _searchController = TextEditingController();

  List<Map<String, dynamic>> _categories = [];
  List<Map<String, dynamic>> _filtered = [];
  bool _isLoading = true;
  bool _isGrid = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _loadCategories();
    _searchController.addListener(_onSearch);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearch() {
    final q = _searchController.text.toLowerCase();
    setState(() {
      _filtered = q.isEmpty
          ? List.from(_categories)
          : _categories
                .where(
                  (c) => (c['name'] ?? '').toString().toLowerCase().contains(q),
                )
                .toList();
    });
  }

  Future<void> _loadCategories() async {
    setState(() {
      _isLoading = true;
      _error = '';
    });
    try {
      final data = await _service.getCategories(widget.organizationId);
      setState(() {
        _categories = data.whereType<Map<String, dynamic>>().toList();
        _filtered = List.from(_categories);
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _deleteCategory(String categoryId, String name) async {
    final r = ResponsiveHelper(context);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Delete "$name"?',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
            fontSize: r.sp(16),
          ),
        ),
        content: Text(
          'This will permanently delete the category and all its items.',
          style: TextStyle(
            fontFamily: 'Poppins',
            color: AppColors.textSecond,
            fontSize: r.sp(13),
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
      await _service.deleteCategory(categoryId);
      _showSnack('Category deleted', isError: false);
      _loadCategories();
    } catch (e) {
      _showSnack('Failed to delete: $e');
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

  void _openCreateDialog() async {
    final created = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _LabourCategoryDialog(
        organizationId: widget.organizationId,
        service: _service,
      ),
    );
    if (created == true) _loadCategories();
  }

  void _openItemsPage(Map<String, dynamic> category) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LabourRateConfigItemsPage(
          organizationId: widget.organizationId,
          category: category,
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
          Container(
            padding: EdgeInsets.all(r.gap(6)),
            decoration: BoxDecoration(
              gradient: AppColors.gradient,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.engineering_outlined,
              color: Colors.white,
              size: r.sp(16),
            ),
          ),
          SizedBox(width: r.gap(8)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Labour Rate Configuration',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                    fontSize: r.sp(14),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  "Manage your labour's charges here",
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    color: AppColors.textMuted,
                    fontSize: r.sp(9),
                  ),
                  overflow: TextOverflow.ellipsis,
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
                  hintText: 'Search categories...',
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
          Container(
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.bgItem,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.borderColor.withOpacity(0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _toggleBtn(Icons.grid_view_rounded, true, r),
                _toggleBtn(Icons.list_rounded, false, r),
              ],
            ),
          ),
          SizedBox(width: r.gap(8)),
          GestureDetector(
            onTap: _openCreateDialog,
            child: Container(
              height: 38,
              padding: EdgeInsets.symmetric(horizontal: r.gap(12)),
              decoration: BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.add, color: Colors.white, size: r.sp(16)),
                  SizedBox(width: r.gap(4)),
                  Text(
                    r.isMobile ? 'New' : 'Create New Category',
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

  Widget _toggleBtn(IconData icon, bool isGridMode, ResponsiveHelper r) {
    final active = _isGrid == isGridMode;
    return GestureDetector(
      onTap: () => setState(() => _isGrid = isGridMode),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: active ? AppColors.accentBlue : Colors.transparent,
          borderRadius: BorderRadius.circular(7),
        ),
        child: Icon(
          icon,
          color: active ? Colors.white : AppColors.textMuted,
          size: r.sp(18),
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
                onTap: _loadCategories,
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
    if (_filtered.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.engineering_outlined,
              color: AppColors.textMuted,
              size: r.sp(52),
            ),
            SizedBox(height: r.gap(12)),
            Text(
              'No categories yet',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.textSecond,
                fontWeight: FontWeight.w600,
                fontSize: r.sp(16),
              ),
            ),
            SizedBox(height: r.gap(6)),
            Text(
              'Tap "New" to create your first labour category',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.textMuted,
                fontSize: r.sp(12),
              ),
            ),
          ],
        ),
      );
    }
    return RefreshIndicator(
      color: AppColors.accentBlue,
      onRefresh: _loadCategories,
      child: _isGrid ? _buildGrid(r) : _buildList(r),
    );
  }

  Widget _buildGrid(ResponsiveHelper r) {
    return GridView.builder(
      padding: EdgeInsets.all(r.gap(16)),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: r.getGridCrossAxisCount(),
        crossAxisSpacing: r.gap(12),
        mainAxisSpacing: r.gap(12),
        childAspectRatio: r.isMobile ? 1.9 : 2.2,
      ),
      itemCount: _filtered.length,
      itemBuilder: (_, i) => _LabourCategoryCard(
        category: _filtered[i],
        r: r,
        onDelete: () => _deleteCategory(
          _filtered[i]['_id']?.toString() ?? '',
          _filtered[i]['name'] ?? '',
        ),
        onView: () => _openItemsPage(_filtered[i]),
      ),
    );
  }

  Widget _buildList(ResponsiveHelper r) {
    return ListView.separated(
      padding: EdgeInsets.all(r.gap(16)),
      itemCount: _filtered.length,
      separatorBuilder: (_, __) => SizedBox(height: r.gap(10)),
      itemBuilder: (_, i) => _LabourCategoryCard(
        category: _filtered[i],
        r: r,
        onDelete: () => _deleteCategory(
          _filtered[i]['_id']?.toString() ?? '',
          _filtered[i]['name'] ?? '',
        ),
        onView: () => _openItemsPage(_filtered[i]),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Labour Category Card
// ─────────────────────────────────────────────────────────────────────────────

class _LabourCategoryCard extends StatelessWidget {
  final Map<String, dynamic> category;
  final ResponsiveHelper r;
  final VoidCallback onDelete;
  final VoidCallback onView;

  const _LabourCategoryCard({
    required this.category,
    required this.r,
    required this.onDelete,
    required this.onView,
  });

  @override
  Widget build(BuildContext context) {
    final name = category['name']?.toString() ?? 'Unnamed';
    final rawFields = category['fields'] as List?;
    final fields =
        rawFields
            ?.map((f) => (f['key'] ?? '').toString())
            .where((k) => k.isNotEmpty)
            .join(', ') ??
        '';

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
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            name,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w600,
                              color: AppColors.accentBlue,
                              fontSize: r.sp(13),
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                        SizedBox(width: r.gap(4)),
                        GestureDetector(
                          onTap: onDelete,
                          child: Icon(
                            Icons.delete_outline_rounded,
                            color: Colors.red,
                            size: r.sp(18),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: r.gap(6)),
                    if (fields.isNotEmpty)
                      RichText(
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: 'FIELDS:  ',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w700,
                                fontSize: r.sp(9),
                                color: AppColors.textMuted,
                                letterSpacing: 0.4,
                              ),
                            ),
                            TextSpan(
                              text: fields,
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: r.sp(10),
                                color: AppColors.textSecond,
                              ),
                            ),
                          ],
                        ),
                      ),
                    SizedBox(height: r.gap(10)),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        GestureDetector(
                          onTap: onView,
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: r.gap(12),
                              vertical: r.gap(5),
                            ),
                            decoration: BoxDecoration(
                              gradient: AppColors.gradient,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.remove_red_eye_outlined,
                                  color: Colors.white,
                                  size: r.sp(12),
                                ),
                                SizedBox(width: r.gap(4)),
                                Text(
                                  'View',
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: r.sp(11),
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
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
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Create Labour Category Dialog
// ─────────────────────────────────────────────────────────────────────────────

const List<String> _kLabourFieldTypes = ['string', 'number'];

class _LabourCategoryDialog extends StatefulWidget {
  final String organizationId;
  final LabourRateConfigService service;

  const _LabourCategoryDialog({
    required this.organizationId,
    required this.service,
  });

  @override
  State<_LabourCategoryDialog> createState() => _LabourCategoryDialogState();
}

class _LabourCategoryDialogState extends State<_LabourCategoryDialog> {
  final TextEditingController _nameController = TextEditingController();
  bool _isLoading = false;
  List<Map<String, dynamic>> _fields = [];

  @override
  void initState() {
    super.initState();
    _fields = [_emptyField()];
  }

  Map<String, dynamic> _emptyField() => {'key': '', 'type': 'string'};

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      _showSnack('Category name is required');
      return;
    }
    final emptyKey = _fields.any(
      (f) => (f['key'] ?? '').toString().trim().isEmpty,
    );
    if (emptyKey) {
      _showSnack('All field keys must be filled');
      return;
    }
    setState(() => _isLoading = true);
    try {
      await widget.service.createCategory(
        organizationId: widget.organizationId,
        name: name,
        fields: _fields
            .map((f) => {'key': f['key'].toString().trim(), 'type': f['type']})
            .toList(),
      );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      setState(() => _isLoading = false);
      _showSnack('Error: $e');
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        content: Text(
          msg,
          style: const TextStyle(fontFamily: 'Poppins', color: Colors.white),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(
        horizontal: r.gap(16),
        vertical: r.gap(24),
      ),
      child: Container(
        width: r.getDialogWidth(),
        constraints: r.getDialogConstraints(),
        decoration: BoxDecoration(
          color: AppColors.bgSurface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.12),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: r.gap(16),
                vertical: r.gap(14),
              ),
              decoration: BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.engineering_outlined,
                    color: Colors.white,
                    size: r.sp(18),
                  ),
                  SizedBox(width: r.gap(10)),
                  Expanded(
                    child: Text(
                      'Create New Labour Category',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        fontSize: r.sp(14),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Icon(
                      Icons.close,
                      color: Colors.white70,
                      size: r.sp(20),
                    ),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  r.gap(16),
                  r.gap(16),
                  r.gap(16),
                  r.gap(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Category name input
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.bgItem,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppColors.borderColor.withOpacity(0.3),
                        ),
                      ),
                      child: TextField(
                        controller: _nameController,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: r.sp(13),
                          color: AppColors.textPrimary,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Enter the Category Name',
                          hintStyle: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: r.sp(12),
                            color: AppColors.textMuted,
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: r.gap(14),
                            vertical: r.gap(12),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: r.gap(16)),
                    Text(
                      'Define Fields',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                        fontSize: r.sp(13),
                      ),
                    ),
                    SizedBox(height: r.gap(10)),
                    // Column headers
                    Row(
                      children: [
                        Expanded(
                          flex: 5,
                          child: Text(
                            'FIELD KEY',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: r.sp(9),
                              fontWeight: FontWeight.w700,
                              color: AppColors.textMuted,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                        SizedBox(width: r.gap(8)),
                        Expanded(
                          flex: 3,
                          child: Text(
                            'TYPE',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: r.sp(9),
                              fontWeight: FontWeight.w700,
                              color: AppColors.textMuted,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                        SizedBox(width: r.gap(8)),
                        SizedBox(width: r.sp(34)),
                      ],
                    ),
                    SizedBox(height: r.gap(8)),
                    ..._fields.asMap().entries.map(
                      (e) => _buildFieldRow(e.key, r),
                    ),
                    SizedBox(height: r.gap(12)),
                    // Add field button
                    GestureDetector(
                      onTap: () => setState(() => _fields.add(_emptyField())),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: r.gap(12),
                          vertical: r.gap(10),
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.bgItem,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.accentBlue.withOpacity(0.4),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.add_circle_outline,
                              color: AppColors.accentBlue,
                              size: r.sp(15),
                            ),
                            SizedBox(width: r.gap(6)),
                            Text(
                              '+ Add Field',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: r.sp(12),
                                color: AppColors.accentBlue,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: r.gap(20)),
                    // Submit button
                    SizedBox(
                      width: double.infinity,
                      child: GestureDetector(
                        onTap: _isLoading ? null : _submit,
                        child: Container(
                          padding: EdgeInsets.symmetric(vertical: r.gap(14)),
                          decoration: BoxDecoration(
                            gradient: _isLoading ? null : AppColors.gradient,
                            color: _isLoading ? AppColors.textMuted : null,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          alignment: Alignment.center,
                          child: _isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(
                                  'Create Category',
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontWeight: FontWeight.w600,
                                    fontSize: r.sp(14),
                                    color: Colors.white,
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFieldRow(int index, ResponsiveHelper r) {
    return Padding(
      padding: EdgeInsets.only(bottom: r.gap(8)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 5,
            child: TextFormField(
              initialValue: _fields[index]['key']?.toString() ?? '',
              onChanged: (v) => setState(() => _fields[index]['key'] = v),
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: r.sp(11),
                color: AppColors.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: 'e.g: Category, Rs, notes',
                hintStyle: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.sp(10),
                  color: AppColors.textMuted,
                ),
                filled: true,
                fillColor: AppColors.bgItem,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: r.gap(8),
                  vertical: r.gap(10),
                ),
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
                  borderSide: BorderSide(
                    color: AppColors.accentBlue,
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: r.gap(8)),
          Expanded(
            flex: 3,
            child: Container(
              height: r.sp(36),
              padding: EdgeInsets.symmetric(horizontal: r.gap(6)),
              decoration: BoxDecoration(
                color: AppColors.bgItem,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.borderColor.withOpacity(0.3),
                ),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _fields[index]['type'] ?? 'string',
                  isExpanded: true,
                  dropdownColor: AppColors.bgSurface,
                  icon: Icon(
                    Icons.keyboard_arrow_down,
                    color: AppColors.textMuted,
                    size: r.sp(14),
                  ),
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.sp(11),
                    color: AppColors.textPrimary,
                  ),
                  onChanged: (v) =>
                      setState(() => _fields[index]['type'] = v ?? 'string'),
                  items: _kLabourFieldTypes
                      .map(
                        (t) => DropdownMenuItem(
                          value: t,
                          child: Text(
                            t,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: r.sp(11),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
          ),
          SizedBox(width: r.gap(8)),
          GestureDetector(
            onTap: () {
              if (_fields.length > 1) {
                setState(() => _fields.removeAt(index));
              }
            },
            child: Container(
              width: r.sp(34),
              height: r.sp(36),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(7),
                border: Border.all(color: Colors.red.withOpacity(0.4)),
              ),
              child: Icon(
                Icons.delete_outline_rounded,
                color: Colors.red,
                size: r.sp(15),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
