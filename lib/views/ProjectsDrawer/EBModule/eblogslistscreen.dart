import 'package:flutter/material.dart';
import 'package:vertical_living/models/EB%20MODELS/eblogmodel.dart';
import 'package:vertical_living/models/EB%20MODELS/premisesmodel.dart';
import 'package:vertical_living/services/Ebservices/eblogservice.dart';
import 'package:vertical_living/services/Ebservices/premiseservice.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/views/ProjectsDrawer/EBModule/eblogdetailssheet.dart';
import 'package:vertical_living/views/ProjectsDrawer/EBModule/eblogfiltersheet.dart';
import 'package:vertical_living/views/ProjectsDrawer/EBModule/eblogformsheet.dart';

class EBLogsListScreen extends StatefulWidget {
  final String organizationId;

  const EBLogsListScreen({super.key, required this.organizationId});

  @override
  State<EBLogsListScreen> createState() => _EBLogsListScreenState();
}

class _EBLogsListScreenState extends State<EBLogsListScreen> {
  final _searchCtrl = TextEditingController();

  List<EBLogModel> _logs = [];
  List<PremisesModel> _premisesOptions = [];
  bool _loading = true;
  String? _error;

  EBLogFilters _filters = const EBLogFilters();

  @override
  void initState() {
    super.initState();
    _loadPremisesOptions();
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadPremisesOptions() async {
    final res = await PremisesService.getAllPremises(widget.organizationId);
    if (res.success && mounted) {
      setState(() => _premisesOptions = res.data ?? []);
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final res = await EBLogService.getAllLogs(
      widget.organizationId,
      premisesId: _filters.premisesId,
      fromDate: _filters.fromDate,
      toDate: _filters.toDate,
      minReading: _filters.readingRange.start > 0
          ? _filters.readingRange.start
          : null,
      maxReading: _filters.readingRange.end < 1000000
          ? _filters.readingRange.end
          : null,
      search: _searchCtrl.text.trim().isEmpty ? null : _searchCtrl.text.trim(),
    );
    if (!mounted) return;
    if (res.success) {
      setState(() {
        _logs = res.data ?? [];
        _loading = false;
      });
    } else {
      setState(() {
        _error = res.message;
        _loading = false;
      });
    }
  }

  Future<void> _openFilters() async {
    final result = await showEBLogFilterSheet(
      context,
      current: _filters,
      premisesOptions: _premisesOptions,
    );
    if (result != null) {
      setState(() => _filters = result);
      _load();
    }
  }

  Future<void> _openAddSheet() async {
    final body = await showEBLogFormSheet(
      context,
      premisesOptions: _premisesOptions,
    );
    if (body == null) return;
    final res = await EBLogService.createLog(
      organizationId: widget.organizationId,
      body: body,
    );
    if (res.success) {
      if (mounted) _load();
    } else {
      _showError(res.message);
    }
  }

  Future<void> _openEditSheet(EBLogModel log) async {
    final body = await showEBLogFormSheet(
      context,
      existing: log,
      premisesOptions: _premisesOptions,
    );
    if (body == null) return;
    final res = await EBLogService.updateLog(
      organizationId: widget.organizationId,
      logId: log.id,
      body: body,
    );
    if (res.success) {
      if (mounted) _load();
    } else {
      _showError(res.message);
    }
  }

  Future<void> _confirmDelete(EBLogModel log) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: const Text('Delete EB Log'),
        content: Text(
          'Are you sure you want to delete log "${log.ebLogNo ?? log.id}"? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.textSecond),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(
              'Delete',
              style: TextStyle(color: AppColors.destructiveRed),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final res = await EBLogService.deleteLog(
      organizationId: widget.organizationId,
      logId: log.id,
    );
    if (res.success) {
      if (mounted) _load();
    } else {
      _showError(res.message);
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.destructiveRed,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgMain,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: Container(
          decoration: const BoxDecoration(gradient: AppColors.gradient),
          child: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: const Text(
              'Electricity (EB) Logs',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _load,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Track meter readings, power consumption, and logs across campus premises.',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _searchCtrl,
                            onSubmitted: (_) => _load(),
                            decoration: InputDecoration(
                              isDense: true,
                              hintText: 'Log No, Notes...',
                              hintStyle: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 13,
                                color: AppColors.textMuted,
                              ),
                              prefixIcon: const Icon(
                                Icons.search,
                                size: 18,
                                color: AppColors.textMuted,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 10,
                              ),
                              filled: true,
                              fillColor: AppColors.bgSurface,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: AppColors.bgItem,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: AppColors.accentBlue,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        _filterButton(),
                        const SizedBox(width: 10),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: AppColors.gradient,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: IconButton(
                            onPressed: _openAddSheet,
                            icon: const Icon(Icons.add, color: Colors.white),
                            tooltip: 'Log Reading',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(child: _buildBody()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _filterButton() {
    final hasFilters = !_filters.isDefault;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          decoration: BoxDecoration(
            border: Border.all(
              color: hasFilters ? AppColors.accentBlue : AppColors.bgItem,
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: IconButton(
            onPressed: _openFilters,
            icon: Icon(
              Icons.filter_list,
              color: hasFilters ? AppColors.accentBlue : AppColors.textSecond,
            ),
            tooltip: 'Filter Logs',
          ),
        ),
        if (hasFilters)
          Positioned(
            top: 4,
            right: 4,
            child: Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: AppColors.destructiveRed,
                shape: BoxShape.circle,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.accentBlue),
      );
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton(onPressed: _load, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }
    if (_logs.isEmpty) {
      return const Center(
        child: Text(
          'No EB logs found',
          style: TextStyle(fontFamily: 'Poppins', color: AppColors.textMuted),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
      itemCount: _logs.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, i) => _EBLogCard(
        index: i + 1,
        log: _logs[i],
        onView: () => showEBLogDetailsSheet(
          context,
          log: _logs[i],
          onEdit: () => _openEditSheet(_logs[i]),
        ),
        onEdit: () => _openEditSheet(_logs[i]),
        onDelete: () => _confirmDelete(_logs[i]),
      ),
    );
  }
}

class _EBLogCard extends StatelessWidget {
  final int index;
  final EBLogModel log;
  final VoidCallback onView;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _EBLogCard({
    required this.index,
    required this.log,
    required this.onView,
    required this.onEdit,
    required this.onDelete,
  });

  String _monthAbbr(int month) {
    const names = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return names[(month - 1).clamp(0, 11)];
  }

  @override
  Widget build(BuildContext context) {
    final dateStr = log.date != null
        ? '${log.date!.day.toString().padLeft(2, '0')} ${_monthAbbr(log.date!.month)} ${log.date!.year}'
        : '—';

    return Material(
      color: AppColors.bgSurface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onView,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.bgItem),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$index',
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      color: AppColors.textMuted,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: AppColors.bgItem),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            log.ebLogNo ?? '—',
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 11,
                              color: AppColors.accentBlue,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(
                              Icons.calendar_today_outlined,
                              size: 11,
                              color: AppColors.textMuted,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              dateStr,
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 11,
                                color: AppColors.textMuted,
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Icon(
                              Icons.access_time,
                              size: 11,
                              color: AppColors.textMuted,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              log.time ?? '—',
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 11,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${(log.meterReading ?? 0).toStringAsFixed(0)} kWh',
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(
                    Icons.apartment,
                    size: 13,
                    color: AppColors.accentBlue,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    log.premisesName ?? '—',
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Divider(height: 1, color: AppColors.bgItem),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.edit_outlined,
                      size: 18,
                      color: AppColors.textSecond,
                    ),
                    onPressed: onEdit,
                    constraints: const BoxConstraints(
                      minWidth: 36,
                      minHeight: 36,
                    ),
                    padding: EdgeInsets.zero,
                    splashRadius: 20,
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.delete_outline,
                      size: 18,
                      color: AppColors.destructiveRed,
                    ),
                    onPressed: onDelete,
                    constraints: const BoxConstraints(
                      minWidth: 36,
                      minHeight: 36,
                    ),
                    padding: EdgeInsets.zero,
                    splashRadius: 20,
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
