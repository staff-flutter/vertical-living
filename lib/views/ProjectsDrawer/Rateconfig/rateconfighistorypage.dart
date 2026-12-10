import 'package:flutter/material.dart';
import 'package:vertical_living/services/RateConfiguration/materialrateconfig.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utiils/responsive_helper.dart';

/// Category version/change history, backed by 290B:
///   GET /api/quote/rateconfig/version/get-all
///       ?organizationId=&itemId=&categoryId=&page=&limit=
///
/// Shows a paginated, reverse-chronological list of changes made to items
/// within the category. Each entry's exact shape isn't specified beyond
/// "the changes that has made for that particular category", so rendering
/// is defensive: common field names (action/changeType, field, oldValue,
/// newValue, changedBy/userName, createdAt/timestamp) are read if present,
/// falling back to a raw key:value dump per entry so nothing silently
/// disappears if the backend's actual shape differs slightly.
class RateConfigHistoryPage extends StatefulWidget {
  final String organizationId;
  final Map<String, dynamic> category;

  const RateConfigHistoryPage({
    Key? key,
    required this.organizationId,
    required this.category,
  }) : super(key: key);

  @override
  State<RateConfigHistoryPage> createState() => _RateConfigHistoryPageState();
}

class _RateConfigHistoryPageState extends State<RateConfigHistoryPage> {
  final MaterialRateConfigService _service = MaterialRateConfigService();

  List<Map<String, dynamic>> _entries = [];
  bool _isLoading = true;
  bool _isLoadingMore = false;
  String _error = '';
  int _page = 1;
  int _totalPages = 1;
  static const int _limit = 20;

  String get _categoryId => widget.category['_id']?.toString() ?? '';
  String get _categoryName => widget.category['name']?.toString() ?? '';

  @override
  void initState() {
    super.initState();
    _loadHistory(reset: true);
  }

  Future<void> _loadHistory({bool reset = false}) async {
    if (reset) {
      setState(() {
        _isLoading = true;
        _error = '';
        _page = 1;
        _entries = [];
      });
    } else {
      setState(() => _isLoadingMore = true);
    }
    try {
      final data = await _service.getVersionHistory(
        organizationId: widget.organizationId,
        categoryId: _categoryId,
        page: _page,
        limit: _limit,
      );
      final rawList = (data['data'] is List)
          ? data['data'] as List
          : (data['items'] is List)
          ? data['items'] as List
          : (data['versions'] is List)
          ? data['versions'] as List
          : <dynamic>[];
      final newEntries = rawList.whereType<Map<String, dynamic>>().toList();

      final pagination = data['pagination'] as Map?;
      final totalPages =
          pagination?['totalPages'] ??
          data['totalPages'] ??
          (newEntries.isEmpty && _page == 1 ? 1 : _page);

      setState(() {
        if (reset) {
          _entries = newEntries;
        } else {
          _entries.addAll(newEntries);
        }
        _totalPages = totalPages is int
            ? totalPages
            : int.tryParse(totalPages.toString()) ?? _page;
        _isLoading = false;
        _isLoadingMore = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
        _isLoadingMore = false;
      });
    }
  }

  Future<void> _loadMore() async {
    if (_isLoadingMore || _page >= _totalPages) return;
    _page += 1;
    await _loadHistory();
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
          Icon(
            Icons.history_rounded,
            color: AppColors.accentBlue,
            size: r.sp(18),
          ),
          SizedBox(width: r.gap(8)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Category History',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                    fontSize: r.sp(15),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'Track all changes made to items within ${_categoryName.isNotEmpty ? '"$_categoryName"' : 'this category'}',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    color: AppColors.textMuted,
                    fontSize: r.sp(10),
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
              Icon(Icons.error_outline, color: Colors.red, size: r.sp(44)),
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
                onTap: () => _loadHistory(reset: true),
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
    if (_entries.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(r.gap(24)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.folder_open_outlined,
                color: AppColors.textMuted,
                size: r.sp(56),
              ),
              SizedBox(height: r.gap(12)),
              Text(
                'No version history found for this category.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  color: AppColors.textSecond,
                  fontSize: r.sp(13),
                ),
              ),
            ],
          ),
        ),
      );
    }
    return RefreshIndicator(
      color: AppColors.accentBlue,
      onRefresh: () => _loadHistory(reset: true),
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification.metrics.pixels >=
              notification.metrics.maxScrollExtent - 200) {
            _loadMore();
          }
          return false;
        },
        child: ListView.separated(
          padding: EdgeInsets.all(r.gap(16)),
          itemCount: _entries.length + (_isLoadingMore ? 1 : 0),
          separatorBuilder: (_, __) => SizedBox(height: r.gap(8)),
          itemBuilder: (_, i) {
            if (i >= _entries.length) {
              return Padding(
                padding: EdgeInsets.symmetric(vertical: r.gap(12)),
                child: const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.accentBlue,
                    strokeWidth: 2,
                  ),
                ),
              );
            }
            return _buildHistoryCard(_entries[i], r);
          },
        ),
      ),
    );
  }

  Widget _buildHistoryCard(Map<String, dynamic> entry, ResponsiveHelper r) {
    final action =
        (entry['action'] ?? entry['changeType'] ?? entry['type'] ?? 'Change')
            .toString();
    final field = (entry['field'] ?? entry['fieldKey'] ?? '').toString();
    final oldValue = entry['oldValue'] ?? entry['previousValue'];
    final newValue = entry['newValue'] ?? entry['updatedValue'];
    final changedBy =
        (entry['changedBy'] ??
                entry['userName'] ??
                entry['user'] ??
                entry['updatedBy'] ??
                '')
            .toString();
    final timestamp =
        (entry['createdAt'] ?? entry['timestamp'] ?? entry['updatedAt'] ?? '')
            .toString();

    final hasStructuredData =
        field.isNotEmpty || oldValue != null || newValue != null;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.25)),
      ),
      padding: EdgeInsets.all(r.gap(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: r.gap(8),
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: AppColors.accentBlue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  action.toUpperCase(),
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                    fontSize: r.sp(9),
                    color: AppColors.accentBlue,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
              const Spacer(),
              if (timestamp.isNotEmpty)
                Text(
                  timestamp,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.sp(9),
                    color: AppColors.textMuted,
                  ),
                ),
            ],
          ),
          if (hasStructuredData) ...[
            SizedBox(height: r.gap(8)),
            if (field.isNotEmpty)
              Text(
                'Field: $field',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                  fontSize: r.sp(11),
                  color: AppColors.textPrimary,
                ),
              ),
            if (oldValue != null || newValue != null) ...[
              SizedBox(height: r.gap(4)),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      '${oldValue ?? '—'}',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: r.sp(11),
                        color: Colors.red.shade400,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: r.gap(6)),
                    child: Icon(
                      Icons.arrow_forward,
                      color: AppColors.textMuted,
                      size: r.sp(12),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      '${newValue ?? '—'}',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: r.sp(11),
                        fontWeight: FontWeight.w600,
                        color: Colors.green.shade700,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ] else ...[
            SizedBox(height: r.gap(8)),
            // Fallback: dump remaining keys so nothing is silently lost if
            // the backend's actual entry shape differs from the assumed
            // field/oldValue/newValue pattern.
            ...entry.entries
                .where(
                  (e) => ![
                    'action',
                    'changeType',
                    'type',
                    'createdAt',
                    'timestamp',
                    'updatedAt',
                    '_id',
                    '__v',
                  ].contains(e.key),
                )
                .map(
                  (e) => Padding(
                    padding: EdgeInsets.only(bottom: r.gap(2)),
                    child: Text(
                      '${e.key}: ${e.value}',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: r.sp(10),
                        color: AppColors.textSecond,
                      ),
                    ),
                  ),
                ),
          ],
          if (changedBy.isNotEmpty) ...[
            SizedBox(height: r.gap(6)),
            Row(
              children: [
                Icon(
                  Icons.person_outline,
                  color: AppColors.textMuted,
                  size: r.sp(11),
                ),
                SizedBox(width: r.gap(4)),
                Text(
                  changedBy,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.sp(10),
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
