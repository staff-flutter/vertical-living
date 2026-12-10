import 'package:flutter/material.dart';
import 'package:vertical_living/models/EB%20MODELS/ebanalyticsmodel.dart';
import 'package:vertical_living/models/EB%20MODELS/eblogmodel.dart';
import 'package:vertical_living/services/Ebservices/ebanalyticsservice.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/views/ProjectsDrawer/EBModule/consumptiondonutchart.dart';
import 'package:vertical_living/views/ProjectsDrawer/EBModule/kpicard.dart';
import 'package:vertical_living/views/ProjectsDrawer/EBModule/multiserieslinechart.dart';
import 'package:vertical_living/views/ProjectsDrawer/EBModule/periodtoggle.dart';
import 'package:vertical_living/views/ProjectsDrawer/EBModule/premisesanalytics.dart';

/// A small fixed palette used to color each premises consistently across
/// every chart on this screen (donut segments + line-chart series).
const List<Color> _premisesPalette = [
  AppColors.accentBlue,
  AppColors.statusActiveText, // green
  Color(0xFFF59E0B), // amber
  Color(0xFF8B5CF6), // violet
  Color(0xFF06B6D4), // cyan
  Color(0xFFEC4899), // pink
];

class ElectricityDashboardScreen extends StatefulWidget {
  final String organizationId;

  const ElectricityDashboardScreen({super.key, required this.organizationId});

  @override
  State<ElectricityDashboardScreen> createState() =>
      _ElectricityDashboardScreenState();
}

class _ElectricityDashboardScreenState
    extends State<ElectricityDashboardScreen> {
  bool _loading = true;
  String? _error;

  EBDashboardStats? _stats;
  EBBillKpi? _billKpi;
  List<PremisesConsumptionAnalytics> _premisesAnalytics = [];

  ChartPeriod _consumptionPeriod = ChartPeriod.month;
  ConsumptionChartResponse? _consumptionChart;
  bool _consumptionLoading = true;
  DateTime? _consumptionFrom;
  DateTime? _consumptionTo;

  ChartPeriod _billingPeriod = ChartPeriod.month;
  ConsumptionChartResponse? _billingChart;
  bool _billingLoading = true;
  DateTime? _billingFrom;
  DateTime? _billingTo;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    // Default custom range: last 7 days, matching the web reference.
    _consumptionFrom = now.subtract(const Duration(days: 7));
    _consumptionTo = now;
    _billingFrom = now.subtract(const Duration(days: 7));
    _billingTo = now;
    _loadAll();
  }

  Future<void> _loadAll() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    final results = await Future.wait<dynamic>([
      EBAnalyticsService.getDashboardStats(widget.organizationId),
      EBAnalyticsService.getBillKpi(widget.organizationId),
      EBAnalyticsService.getPremisesAnalytics(widget.organizationId),
    ]);

    final statsRes = results[0] as ApiResponse<EBDashboardStats>;
    final kpiRes = results[1] as ApiResponse<EBBillKpi>;
    final analyticsRes =
        results[2] as ApiResponse<List<PremisesConsumptionAnalytics>>;

    if (!mounted) return;

    if (!statsRes.success) {
      setState(() {
        _error = statsRes.message;
        _loading = false;
      });
      return;
    }

    setState(() {
      _stats = statsRes.data;
      _billKpi = kpiRes.data;
      _premisesAnalytics = analyticsRes.data ?? [];
      _loading = false;
    });

    _loadConsumptionChart();
    _loadBillingChart();
  }

  Future<void> _loadConsumptionChart() async {
    setState(() => _consumptionLoading = true);
    final isCustom = _consumptionPeriod == ChartPeriod.custom;
    final res = await EBAnalyticsService.getConsumptionChart(
      organizationId: widget.organizationId,
      period: _consumptionPeriod.apiValue,
      fromDate: isCustom ? _consumptionFrom : null,
      toDate: isCustom ? _consumptionTo : null,
    );
    if (!mounted) return;
    setState(() {
      _consumptionChart = res.success ? res.data : null;
      _consumptionLoading = false;
    });
  }

  Future<void> _loadBillingChart() async {
    setState(() => _billingLoading = true);
    final isCustom = _billingPeriod == ChartPeriod.custom;
    final res = await EBAnalyticsService.getConsumptionChart(
      organizationId: widget.organizationId,
      period: _billingPeriod.apiValue,
      fromDate: isCustom ? _billingFrom : null,
      toDate: isCustom ? _billingTo : null,
    );
    if (!mounted) return;
    setState(() {
      _billingChart = res.success ? res.data : null;
      _billingLoading = false;
    });
  }

  String _formatWithCommas(double value, {int decimals = 0}) {
    final isNegative = value < 0;
    final fixed = value.abs().toStringAsFixed(decimals);
    final parts = fixed.split('.');
    final intPart = parts[0];
    final buffer = StringBuffer();
    for (int i = 0; i < intPart.length; i++) {
      if (i != 0 && (intPart.length - i) % 3 == 0) buffer.write(',');
      buffer.write(intPart[i]);
    }
    var result = buffer.toString();
    if (parts.length > 1) result += '.${parts[1]}';
    return isNegative ? '-$result' : result;
  }

  String _kWhFmt(double v) => _formatWithCommas(v);

  String _rupeeFmt(double v) => '₹${_formatWithCommas(v)}';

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
              'Electricity Dashboard',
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
        child: _loading
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.accentBlue),
              )
            : _error != null
            ? _errorView()
            : RefreshIndicator(
                onRefresh: _loadAll,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    const Text(
                      'Monitor campus-wide power consumption and trends.',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _kpiRow(),
                    const SizedBox(height: 16),
                    _consumptionChartCard(),
                    const SizedBox(height: 16),
                    _donutCard(),
                    const SizedBox(height: 16),
                    _billingChartCard(),
                    const SizedBox(height: 16),
                    _recentLogsCard(),
                    const SizedBox(height: 16),
                    _premisesAnalyticsSection(),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _errorView() {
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
            ElevatedButton(onPressed: _loadAll, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }

  Widget _kpiRow() {
    final stats = _stats;
    final kpi = _billKpi;
    return SizedBox(
      height: 108,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          KpiCard(
            label: 'Yday Usage',
            value: '${_kWhFmt(stats?.totalConsumptionYesterday ?? 0)} kWh',
            subtitle: 'All reported premises',
            icon: Icons.bolt,
          ),
          const SizedBox(width: 10),
          KpiCard(
            label: 'Reported',
            value:
                '${stats?.premisesReportedYesterday ?? 0} / ${stats?.totalPremises ?? 0}',
            subtitle: 'Premises logged yday',
            icon: Icons.inventory_2_outlined,
            valueColor: AppColors.statusActiveText,
          ),
          const SizedBox(width: 10),
          KpiCard(
            label: 'Recent Logs',
            value: '${stats?.recentLogs.length ?? 0} logs',
            subtitle: 'Latest recorded entries',
            icon: Icons.fact_check_outlined,
          ),
          const SizedBox(width: 10),
          KpiCard(
            label: 'Proj. Bill (Mo)',
            value: _rupeeFmt(kpi?.monthlyProjectedBill ?? 0),
            subtitle: 'Est. total this month',
            icon: Icons.receipt_long_outlined,
          ),
          const SizedBox(width: 10),
          KpiCard(
            label: 'Daily Cost (Est)',
            value: _rupeeFmt(kpi?.estimatedDailyEBCost ?? 0),
            subtitle: 'MTD average cost',
            icon: Icons.today_outlined,
          ),
          const SizedBox(width: 10),
          KpiCard(
            label: 'Proj. Units (Mo)',
            value: '${_kWhFmt(kpi?.projectedUnitsThisMonth ?? 0)} kWh',
            subtitle: 'Est. month-end usage',
            icon: Icons.query_stats_outlined,
          ),
        ],
      ),
    );
  }

  Widget _consumptionChartCard() {
    return _card(
      icon: Icons.stacked_line_chart_outlined,
      title: 'Consumption Over Time',
      trailing: PeriodToggle(
        selected: _consumptionPeriod,
        onChanged: (p) {
          setState(() => _consumptionPeriod = p);
          _loadConsumptionChart();
        },
        customFrom: _consumptionFrom,
        customTo: _consumptionTo,
        onCustomFromChanged: (d) {
          setState(() => _consumptionFrom = d);
          _loadConsumptionChart();
        },
        onCustomToChanged: (d) {
          setState(() => _consumptionTo = d);
          _loadConsumptionChart();
        },
      ),
      child: _consumptionLoading
          ? const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: CircularProgressIndicator(color: AppColors.accentBlue),
              ),
            )
          : _buildLineChart(_consumptionChart, isCost: false),
    );
  }

  Widget _billingChartCard() {
    return _card(
      icon: Icons.receipt_long_outlined,
      title: 'Estimated Billing Cost Over Time',
      trailing: PeriodToggle(
        selected: _billingPeriod,
        onChanged: (p) {
          setState(() => _billingPeriod = p);
          _loadBillingChart();
        },
        customFrom: _billingFrom,
        customTo: _billingTo,
        onCustomFromChanged: (d) {
          setState(() => _billingFrom = d);
          _loadBillingChart();
        },
        onCustomToChanged: (d) {
          setState(() => _billingTo = d);
          _loadBillingChart();
        },
      ),
      child: _billingLoading
          ? const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: CircularProgressIndicator(color: AppColors.accentBlue),
              ),
            )
          : _buildLineChart(_billingChart, isCost: true),
    );
  }

  Widget _buildLineChart(
    ConsumptionChartResponse? chart, {
    required bool isCost,
  }) {
    if (chart == null || chart.premises.isEmpty) {
      return const SizedBox(
        height: 200,
        child: Center(
          child: Text(
            'No data for this period',
            style: TextStyle(
              fontFamily: 'Poppins',
              color: AppColors.textMuted,
              fontSize: 12,
            ),
          ),
        ),
      );
    }

    final labels = chart.premises.first.series.map((p) => p.label).toList();
    final seriesList = <ChartSeriesData>[];
    for (int i = 0; i < chart.premises.length; i++) {
      final p = chart.premises[i];
      seriesList.add(
        ChartSeriesData(
          name: p.premisesName,
          color: _premisesPalette[i % _premisesPalette.length],
          values: p.series
              .map((pt) => isCost ? pt.estimatedCost : pt.consumption)
              .toList(),
        ),
      );
    }

    return MultiSeriesLineChart(
      labels: labels,
      seriesList: seriesList,
      valueFormatter: isCost ? _rupeeFmt : _kWhFmt,
    );
  }

  Widget _donutCard() {
    final segments = _premisesAnalytics.asMap().entries.map((entry) {
      final i = entry.key;
      final a = entry.value;
      return DonutSegment(
        label: a.premisesName,
        value: a.totalConsumption ?? 0,
        color: _premisesPalette[i % _premisesPalette.length],
      );
    }).toList();
    final total = segments.fold<double>(0, (sum, s) => sum + s.value);

    return _card(
      icon: Icons.pie_chart_outline,
      title: 'Total Consumption Share',
      child: ConsumptionDonutChart(
        segments: segments,
        centerLabel: 'Total Usage',
        centerValue: _kWhFmt(total),
        centerUnit: 'kWh',
      ),
    );
  }

  Widget _recentLogsCard() {
    final logs = _stats?.recentLogs ?? [];
    return _card(
      icon: Icons.history,
      title: 'Recent Log Entries',
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.bgItem),
          borderRadius: BorderRadius.circular(6),
        ),
        child: const Text(
          'Latest 10 Records',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 10,
            color: AppColors.textMuted,
          ),
        ),
      ),
      child: logs.isEmpty
          ? const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text(
                  'No recent logs',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    color: AppColors.textMuted,
                    fontSize: 12,
                  ),
                ),
              ),
            )
          : Column(children: logs.map((log) => _recentLogRow(log)).toList()),
    );
  }

  Widget _recentLogRow(EBLogModel log) {
    final dateStr = log.date != null
        ? '${log.date!.day.toString().padLeft(2, '0')} ${_monthAbbr(log.date!.month)} ${log.date!.year}'
        : '—';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.bgItem),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  log.ebLogNo ?? '—',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 10,
                    color: AppColors.accentBlue,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                '${(log.meterReading ?? 0).toStringAsFixed(0)} kWh',
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.apartment, size: 12, color: AppColors.textMuted),
              const SizedBox(width: 4),
              Text(
                log.premisesName ?? '—',
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11,
                  color: AppColors.textSecond,
                ),
              ),
              const SizedBox(width: 10),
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
          const Divider(height: 14, color: AppColors.bgItem),
        ],
      ),
    );
  }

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

  Widget _premisesAnalyticsSection() {
    if (_premisesAnalytics.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            const Icon(Icons.bar_chart, size: 16, color: AppColors.accentBlue),
            const SizedBox(width: 8),
            const Text(
              'Premises Consumption Analytics',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ...List.generate(_premisesAnalytics.length, (i) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: PremisesAnalyticsCard(analytics: _premisesAnalytics[i]),
          );
        }),
      ],
    );
  }

  Widget _card({
    required IconData icon,
    required String title,
    Widget? trailing,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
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
          Wrap(
            spacing: 10,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 16, color: AppColors.accentBlue),
                  const SizedBox(width: 8),
                  Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              if (trailing != null) trailing,
            ],
          ),
          const Divider(height: 20, color: AppColors.bgItem),
          child,
        ],
      ),
    );
  }
}
