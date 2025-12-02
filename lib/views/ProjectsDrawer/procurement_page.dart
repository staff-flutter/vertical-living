import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/views/ProjectsDrawer/procurement_details_page.dart';

import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';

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
  String? _selectedProjectId;
  bool _loadingProjects = true;

  List<Map<String, dynamic>> _procurements = [];

  bool get _canManage =>
      widget.userRole == UserRole.owner ||
          widget.userRole == UserRole.staff ||
          widget.userRole == UserRole.cto;

  @override
  void initState() {
    super.initState();
    _loadProjects().then((_) => _loadProcurements());
  }

  Future<void> _loadProjects() async {
    final api = ApiService();
    setState(() => _loadingProjects = true);
    final res = await api.getProjects(widget.organization.id);
    if (!mounted) return;

    if (res.success && res.data != null) {
      setState(() {
        _projects = List<Map<String, dynamic>>.from(res.data!);
        if (_projects.isNotEmpty) {
          _selectedProjectId = _projects.first['_id']?.toString();
        }
        _loadingProjects = false;
      });
    } else {
      setState(() => _loadingProjects = false);
      ToastHelper.showError(res.message ?? 'Failed to load projects');
    }
  }

  Future<void> _loadProcurements() async {
    setState(() => _loading = true);
    final res = await ProcurementApiService.getAllProcurements(
      projectId: _selectedProjectId,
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
  }

  void _clearFilters() {
    setState(() {
      _selectedProjectId = null;
    });
    _loadProcurements();
  }

  Future<void> _confirmDelete(String id) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) =>
          AlertDialog(
            title: const Text('Delete Procurement'),
            content:
            const Text('Are you sure you want to delete this procurement?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text(
                    'Delete', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
    );
    if (ok == true) {
      final res =
      await ProcurementApiService.deleteProcurement(procurementId: id);
      if (res.success) {
        ToastHelper.showSuccess('Item deleted successfully');
        _loadProcurements();
      } else {
        ToastHelper.showError(res.message ?? 'Failed to delete item');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);

    return SafeArea(
      child: Scaffold(
        backgroundColor: const Color(0xFFF3F4F6),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0.5,
          toolbarHeight: r.getAppBarHeight(),
          titleSpacing: 0,
          title: Row(
            children: [
              Icon(Icons.shopping_cart_outlined,
                  color: const Color(0xFF2563EB), size: r.getIconSize(22)),
              SizedBox(width: r.getSpacing(8)),
              Text(
                'Procurement Department',
                style: TextStyle(
                  fontSize: r.getFontSize(18),
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF111827),
                ),
              ),
            ],
          ),
        ),
        body: RefreshIndicator(
          onRefresh: _loadProcurements,
          child: SingleChildScrollView(
            padding: r.getPagePadding(),
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildFiltersCard(r),
                SizedBox(height: r.getSpacing(12)),
                if (_loading)
                  SizedBox(
                    height: r.safeHeight * 0.4,
                    child: const Center(child: CircularProgressIndicator()),
                  )
                else
                  if (_procurements.isEmpty)
                    SizedBox(
                      height: r.safeHeight * 0.4,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(Icons.inbox_outlined,
                              size: 40, color: Colors.grey),
                          SizedBox(height: 8),
                          Text('No procurement records found'),
                        ],
                      ),
                    )
                  else
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _procurements.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount:
                        r.getAdaptiveColumns(mobileColumns: 1,
                            tabletColumns: 2,
                            desktopColumns: 3),
                        crossAxisSpacing: r.getSpacing(12),
                        mainAxisSpacing: r.getSpacing(12),
                        childAspectRatio: r.isMobile ? 2.3 : 2.0,
                      ),
                      itemBuilder: (ctx, i) =>
                          _buildProcurementCard(r, _procurements[i]),
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFiltersCard(ResponsiveHelper r) {
    final labelStyle = TextStyle(
      fontSize: r.getFontSize(12),
      fontWeight: FontWeight.w600,
      color: const Color(0xFF6B7280),
    );

    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 1.5,
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () =>
                setState(() => _filtersExpanded = !_filtersExpanded),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: r.getSpacing(12),
                vertical: r.getSpacing(10),
              ),
              child: Row(
                children: [
                  Icon(Icons.filter_alt,
                      color: const Color(0xFF2563EB),
                      size: r.getIconSize(18)),
                  SizedBox(width: r.getSpacing(6)),
                  Text(
                    'Filters',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: r.getFontSize(14),
                    ),
                  ),
                  const Spacer(),
                  if (_selectedProjectId != null)
                    TextButton(
                      onPressed: _clearFilters,
                      child: Text(
                        'Clear All',
                        style: TextStyle(
                          fontSize: r.getFontSize(11),
                          color: const Color(0xFF2563EB),
                        ),
                      ),
                    ),
                  Icon(
                    _filtersExpanded
                        ? Icons.expand_less
                        : Icons.expand_more,
                    color: Colors.grey.shade600,
                    size: r.getIconSize(20),
                  ),
                ],
              ),
            ),
          ),
          if (_filtersExpanded) const Divider(height: 1),
          if (_filtersExpanded)
            Padding(
              padding: EdgeInsets.fromLTRB(
                r.getSpacing(12),
                r.getSpacing(8),
                r.getSpacing(12),
                r.getSpacing(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Select Project', style: labelStyle),
                  SizedBox(height: r.getSpacing(4)),
                  IgnorePointer(
                    ignoring: _loadingProjects,
                    child: DropdownButtonFormField<String>(
                      value: _selectedProjectId,
                      decoration: InputDecoration(
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: r.getSpacing(10),
                          vertical: r.getSpacing(8),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        isDense: true,
                      ),
                      isExpanded: true,
                      icon: Icon(Icons.keyboard_arrow_down_rounded,
                          size: r.getIconSize(20)),
                      hint: Text(
                        'All Projects',
                        style: TextStyle(fontSize: r.getFontSize(12)),
                      ),
                      items: [
                        const DropdownMenuItem<String>(
                          value: null,
                          child: Text('All Projects'),
                        ),
                        ..._projects.map((p) {
                          final id = p['_id']?.toString();
                          final name = (p['name'] ??
                              p['projectName'] ??
                              'Project')
                              .toString();
                          return DropdownMenuItem<String>(
                            value: id,
                            child: Text(
                              name,
                              overflow: TextOverflow.ellipsis,
                              style:
                              TextStyle(fontSize: r.getFontSize(12)),
                            ),
                          );
                        }),
                      ],
                      onChanged: (val) {
                        setState(() => _selectedProjectId = val);
                        _loadProcurements();
                      },
                    ),
                  ),
                  if (_loadingProjects)
                    Padding(
                      padding: EdgeInsets.only(top: r.getSpacing(6)),
                      child: const LinearProgressIndicator(minHeight: 2),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildProcurementCard(ResponsiveHelper r, Map<String, dynamic> p) {
    final id = p['_id'] as String;
    final refId = (p['refPdfId'] ?? '').toString();
    final refLabel =
    refId.isEmpty ? '-' : refId.split('-pdf').first; // e.g. hall-9

    final shopName = (p['shopDetails']?['shopName'] ?? '').toString();
    final siteName =
    (p['deliveryLocationDetails']?['siteName'] ?? '').toString();
    final totalCost = (p['totalCost'] ?? 0) as num;

    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      elevation: 2,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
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
        child: Padding(
          padding: EdgeInsets.all(r.getSpacing(10)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Row: Ref No + Total
              Row(
                children: [
                  Expanded(
                    child: RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: 'Ref No: ',
                            style: TextStyle(
                              fontSize: r.getFontSize(12),
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF1D4ED8),
                            ),
                          ),
                          TextSpan(
                            text: refLabel,
                            style: TextStyle(
                              fontSize: r.getFontSize(12),
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF1D4ED8),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Text(
                    '₹ $totalCost',
                    style: TextStyle(
                      fontSize: r.getFontSize(13),
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF111827),
                    ),
                  ),
                ],
              ),

              SizedBox(height: r.getSpacing(6)),

              // Shop line
              Text(
                'Shop: ${shopName.isEmpty ? '-' : shopName}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: r.getFontSize(11),
                  color: const Color(0xFF111827),
                ),
              ),

              SizedBox(height: r.getSpacing(2)),

              // Delivery site line
              Text(
                'Delivery Site: ${siteName.isEmpty ? '-' : siteName}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: r.getFontSize(11),
                  color: const Color(0xFF4B5563),
                ),
              ),

              SizedBox(height: r.getSpacing(8)),

              // Bottom row: View + Delete
              Row(
                children: [
                  TextButton(
                    onPressed: () async {
                      final refreshed =
                      await Navigator.of(context).push<bool>(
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
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.symmetric(
                        horizontal: r.getSpacing(6),
                        vertical: r.getSpacing(4),
                      ),
                    ),
                    child: Text(
                      'View',
                      style: TextStyle(
                        fontSize: r.getFontSize(12),
                        color: const Color(0xFF2563EB),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (_canManage)
                    SizedBox(
                      height: r.getButtonHeight(compact: true) * 0.55,
                      child: ElevatedButton.icon(
                        onPressed: () => _confirmDelete(id),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFDC2626),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: EdgeInsets.symmetric(
                            horizontal: r.getSpacing(10),
                            vertical: r.getSpacing(4),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                        icon: Icon(Icons.delete,
                            size: r.getIconSize(14)),
                        label: Text(
                          'Delete',
                          style: TextStyle(
                            fontSize: r.getFontSize(11),
                            fontWeight: FontWeight.w600,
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
    );
  }
}