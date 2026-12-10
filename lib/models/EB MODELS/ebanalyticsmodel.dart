import 'package:vertical_living/models/EB%20MODELS/eblogmodel.dart';

/// GET /api/eb/logs/analytics/:organizationId/dashboard
class EBDashboardStats {
  final double totalConsumptionYesterday;
  final int premisesReportedYesterday;
  final int totalPremises;
  final List<EBLogModel> recentLogs;

  const EBDashboardStats({
    required this.totalConsumptionYesterday,
    required this.premisesReportedYesterday,
    required this.totalPremises,
    required this.recentLogs,
  });

  factory EBDashboardStats.fromJson(Map<String, dynamic> json) {
    return EBDashboardStats(
      totalConsumptionYesterday:
          double.tryParse(json['totalConsumptionYesterday'].toString()) ?? 0,
      premisesReportedYesterday:
          int.tryParse(json['premisesReportedYesterday'].toString()) ?? 0,
      totalPremises: int.tryParse(json['totalPremises'].toString()) ?? 0,
      recentLogs: json['recentLogs'] is List
          ? (json['recentLogs'] as List)
                .map((e) => EBLogModel.fromJson(e as Map<String, dynamic>))
                .toList()
          : const [],
    );
  }
}

/// One entry in GET /api/eb/logs/analytics/:organizationId/premises
class PremisesConsumptionAnalytics {
  final String premisesId;
  final String premisesName;
  final double? yesterdayConsumption;
  final double? avg30DayConsumption;
  final double? projectedThisMonthConsumption;
  final double? totalConsumption;

  const PremisesConsumptionAnalytics({
    required this.premisesId,
    required this.premisesName,
    this.yesterdayConsumption,
    this.avg30DayConsumption,
    this.projectedThisMonthConsumption,
    this.totalConsumption,
  });

  factory PremisesConsumptionAnalytics.fromJson(Map<String, dynamic> json) {
    double? parse(dynamic v) =>
        v == null ? null : double.tryParse(v.toString());
    return PremisesConsumptionAnalytics(
      premisesId: (json['premisesId'] ?? '').toString(),
      premisesName: (json['premisesName'] ?? '').toString(),
      yesterdayConsumption: parse(json['yesterdayConsumption']),
      avg30DayConsumption: parse(json['avg30DayConsumption']),
      projectedThisMonthConsumption: parse(
        json['projectedThisMonthConsumption'],
      ),
      totalConsumption: parse(json['totalConsumption']),
    );
  }
}

/// GET /api/eb/logs/analytics/:organizationId/bill/kpi
class EBBillKpi {
  final double monthlyProjectedBill;
  final double projectedUnitsThisMonth;
  final double estimatedDailyEBCost;

  const EBBillKpi({
    required this.monthlyProjectedBill,
    required this.projectedUnitsThisMonth,
    required this.estimatedDailyEBCost,
  });

  factory EBBillKpi.fromJson(Map<String, dynamic> json) {
    return EBBillKpi(
      monthlyProjectedBill:
          double.tryParse(json['monthlyProjectedBill'].toString()) ?? 0,
      projectedUnitsThisMonth:
          double.tryParse(json['projectedUnitsThisMonth'].toString()) ?? 0,
      estimatedDailyEBCost:
          double.tryParse(json['estimatedDailyEBCost'].toString()) ?? 0,
    );
  }
}

/// One point in a chart series (either consumption or cost, depending on caller).
class ChartPoint {
  final String label;
  final double consumption;
  final double estimatedCost;

  const ChartPoint({
    required this.label,
    this.consumption = 0,
    this.estimatedCost = 0,
  });

  factory ChartPoint.fromJson(Map<String, dynamic> json) {
    return ChartPoint(
      label: (json['label'] ?? '').toString(),
      consumption: double.tryParse(json['consumption']?.toString() ?? '0') ?? 0,
      estimatedCost:
          double.tryParse(json['estimatedCost']?.toString() ?? '0') ?? 0,
    );
  }
}

/// A named series of points for one premises, used by the multi-series chart.
class PremisesChartSeries {
  final String premisesId;
  final String premisesName;
  final List<ChartPoint> series;

  const PremisesChartSeries({
    required this.premisesId,
    required this.premisesName,
    required this.series,
  });

  factory PremisesChartSeries.fromJson(Map<String, dynamic> json) {
    return PremisesChartSeries(
      premisesId: (json['premisesId'] ?? '').toString(),
      premisesName: (json['premisesName'] ?? '').toString(),
      series: json['series'] is List
          ? (json['series'] as List)
                .map((e) => ChartPoint.fromJson(e as Map<String, dynamic>))
                .toList()
          : const [],
    );
  }
}

/// GET /api/eb/logs/analytics/:organizationId/line-chart/consumption
class ConsumptionChartResponse {
  final String period;
  final String granularity;
  final DateTime? rangeStart;
  final DateTime? rangeEnd;
  final List<PremisesChartSeries> premises;

  const ConsumptionChartResponse({
    required this.period,
    required this.granularity,
    this.rangeStart,
    this.rangeEnd,
    required this.premises,
  });

  factory ConsumptionChartResponse.fromJson(Map<String, dynamic> json) {
    return ConsumptionChartResponse(
      period: (json['period'] ?? '').toString(),
      granularity: (json['granularity'] ?? '').toString(),
      rangeStart: json['rangeStart'] != null
          ? DateTime.tryParse(json['rangeStart'].toString())
          : null,
      rangeEnd: json['rangeEnd'] != null
          ? DateTime.tryParse(json['rangeEnd'].toString())
          : null,
      premises: json['premises'] is List
          ? (json['premises'] as List)
                .map(
                  (e) =>
                      PremisesChartSeries.fromJson(e as Map<String, dynamic>),
                )
                .toList()
          : const [],
    );
  }
}
