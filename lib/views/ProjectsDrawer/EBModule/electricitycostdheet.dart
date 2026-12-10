// import 'package:flutter/material.dart';
// import 'package:vertical_living/services/Ebservices/premiseservice.dart';
// import '../../../theme/app_colors.dart';

// enum CostChartMode { monthly, yearly }

// /// Renders the "Electricity Cost Summary" bar chart from the web screenshot,
// /// built entirely from plain widgets (Row/Expanded/FractionallySizedBox) so
// /// there's no external chart dependency and no risk of layout overflow —
// /// the chart area has a fixed height and every child is constrained inside it.
// class ElectricityCostChart extends StatelessWidget {
//   final List<MonthlyCost> data; // always 12 entries, month 1-12
//   final int selectedYear;
//   final List<int> availableYears;
//   final CostChartMode mode;
//   final ValueChanged<CostChartMode> onModeChanged;
//   final ValueChanged<int> onYearChanged;

//   const ElectricityCostChart({
//     super.key,
//     required this.data,
//     required this.selectedYear,
//     required this.availableYears,
//     required this.mode,
//     required this.onModeChanged,
//     required this.onYearChanged,
//   });

//   static const _monthLabels = [
//     '01',
//     '02',
//     '03',
//     '04',
//     '05',
//     '06',
//     '07',
//     '08',
//     '09',
//     '10',
//     '11',
//     '12',
//   ];

//   double get _total => data.fold(0, (sum, m) => sum + m.amount);

//   /// Rounds the max value up to a "nice" axis ceiling so gridline labels
//   /// look like the ₹0 / ₹3.5k / ₹7.0k / ₹10.5k / ₹14.0k pattern in the design.
//   double get _axisMax {
//     final rawMax = data.fold<double>(0, (m, e) => e.amount > m ? e.amount : m);
//     if (rawMax <= 0) return 4;
//     final step = rawMax / 4;
//     final niceStep = _niceCeil(step);
//     return niceStep * 4;
//   }

//   double _niceCeil(double v) {
//     if (v <= 0) return 1;
//     final magnitude = _pow10Floor(v);
//     final normalized = v / magnitude;
//     double niceNormalized;
//     if (normalized <= 1) {
//       niceNormalized = 1;
//     } else if (normalized <= 2) {
//       niceNormalized = 2;
//     } else if (normalized <= 5) {
//       niceNormalized = 5;
//     } else {
//       niceNormalized = 10;
//     }
//     return niceNormalized * magnitude;
//   }

//   double _pow10Floor(double v) {
//     double magnitude = 1;
//     while (magnitude * 10 <= v) {
//       magnitude *= 10;
//     }
//     return magnitude;
//   }

//   String _formatCurrency(double v) {
//     if (v >= 1000) {
//       final k = v / 1000;
//       return '₹${k.toStringAsFixed(k.truncateToDouble() == k ? 0 : 1)}k';
//     }
//     return '₹${v.toStringAsFixed(0)}';
//   }

//   @override
//   Widget build(BuildContext context) {
//     final axisMax = _axisMax;
//     const chartHeight = 200.0;

//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: AppColors.bgSurface,
//         borderRadius: BorderRadius.circular(14),
//         border: Border.all(color: AppColors.bgItem),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           // Header row: title + mode toggle (wraps on narrow screens)
//           Wrap(
//             spacing: 12,
//             runSpacing: 8,
//             alignment: WrapAlignment.spaceBetween,
//             children: [
//               SizedBox(
//                 width: 220,
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Text(
//                       'Electricity Cost Summary',
//                       style: const TextStyle(
//                         fontWeight: FontWeight.w600,
//                         fontSize: 15,
//                         color: AppColors.textPrimary,
//                       ),
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                     ),
//                     const SizedBox(height: 2),
//                     Text(
//                       'Monitor premises billing history',
//                       style: const TextStyle(
//                         fontSize: 12,
//                         color: AppColors.textMuted,
//                       ),
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                     ),
//                   ],
//                 ),
//               ),
//               _ModeToggle(mode: mode, onChanged: onModeChanged),
//             ],
//           ),
//           const SizedBox(height: 8),
//           Row(
//             children: [
//               Expanded(
//                 child: Text(
//                   'Total for $selectedYear: ${_formatCurrency(_total)}',
//                   style: const TextStyle(
//                     fontWeight: FontWeight.w600,
//                     fontSize: 13,
//                     color: AppColors.textPrimary,
//                   ),
//                   maxLines: 1,
//                   overflow: TextOverflow.ellipsis,
//                 ),
//               ),
//               const SizedBox(width: 8),
//               _YearDropdown(
//                 selectedYear: selectedYear,
//                 years: availableYears,
//                 onChanged: onYearChanged,
//               ),
//             ],
//           ),
//           const SizedBox(height: 20),
//           // Chart area — fixed height, so bars + axis can never overflow.
//           SizedBox(
//             height: chartHeight,
//             child: Row(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // Y-axis labels
//                 SizedBox(
//                   width: 44,
//                   height: chartHeight,
//                   child: Column(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     crossAxisAlignment: CrossAxisAlignment.end,
//                     children: List.generate(5, (i) {
//                       final value = axisMax * (4 - i) / 4;
//                       return Text(
//                         _formatCurrency(value),
//                         style: const TextStyle(
//                           fontSize: 10,
//                           color: AppColors.textMuted,
//                         ),
//                       );
//                     }),
//                   ),
//                 ),
//                 const SizedBox(width: 8),
//                 // Bars + gridlines
//                 Expanded(
//                   child: Stack(
//                     children: [
//                       Column(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: List.generate(
//                           5,
//                           (_) => Container(height: 1, color: AppColors.bgItem),
//                         ),
//                       ),
//                       SizedBox(
//                         height: chartHeight,
//                         child: Row(
//                           crossAxisAlignment: CrossAxisAlignment.end,
//                           children: List.generate(12, (i) {
//                             final monthData = data.firstWhere(
//                               (m) => m.month == i + 1,
//                               orElse: () =>
//                                   MonthlyCost(month: i + 1, amount: 0),
//                             );
//                             final barHeightFraction = axisMax == 0
//                                 ? 0.0
//                                 : (monthData.amount / axisMax).clamp(0.0, 1.0);
//                             return Expanded(
//                               child: Padding(
//                                 padding: const EdgeInsets.symmetric(
//                                   horizontal: 4,
//                                 ),
//                                 child: Align(
//                                   alignment: Alignment.bottomCenter,
//                                   child: FractionallySizedBox(
//                                     heightFactor: barHeightFraction,
//                                     child: Container(
//                                       decoration: BoxDecoration(
//                                         color: monthData.amount > 0
//                                             ? AppColors.destructiveRed
//                                             : Colors.transparent,
//                                         borderRadius:
//                                             const BorderRadius.vertical(
//                                               top: Radius.circular(3),
//                                             ),
//                                       ),
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                             );
//                           }),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           const SizedBox(height: 6),
//           // X-axis month labels, offset to align under the bars
//           Padding(
//             padding: const EdgeInsets.only(left: 52),
//             child: Row(
//               children: List.generate(12, (i) {
//                 return Expanded(
//                   child: Text(
//                     '$selectedYear-${_monthLabels[i]}',
//                     textAlign: TextAlign.center,
//                     style: const TextStyle(
//                       fontSize: 8,
//                       color: AppColors.textMuted,
//                     ),
//                     maxLines: 1,
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                 );
//               }),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _ModeToggle extends StatelessWidget {
//   final CostChartMode mode;
//   final ValueChanged<CostChartMode> onChanged;

//   const _ModeToggle({required this.mode, required this.onChanged});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.all(3),
//       decoration: BoxDecoration(
//         color: AppColors.bgItem,
//         borderRadius: BorderRadius.circular(8),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           _segment('Monthly', CostChartMode.monthly),
//           _segment('Yearly', CostChartMode.yearly),
//         ],
//       ),
//     );
//   }

//   Widget _segment(String label, CostChartMode value) {
//     final selected = mode == value;
//     return GestureDetector(
//       onTap: () => onChanged(value),
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 150),
//         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//         decoration: BoxDecoration(
//           color: selected ? AppColors.bgSurface : Colors.transparent,
//           borderRadius: BorderRadius.circular(6),
//           boxShadow: selected
//               ? [
//                   BoxShadow(
//                     color: Colors.black.withOpacity(0.06),
//                     blurRadius: 4,
//                     offset: const Offset(0, 1),
//                   ),
//                 ]
//               : null,
//         ),
//         child: Text(
//           label,
//           style: TextStyle(
//             fontSize: 12,
//             fontWeight: FontWeight.w500,
//             color: selected ? AppColors.accentBlue : AppColors.textMuted,
//           ),
//         ),
//       ),
//     );
//   }
// }

// class _YearDropdown extends StatelessWidget {
//   final int selectedYear;
//   final List<int> years;
//   final ValueChanged<int> onChanged;

//   const _YearDropdown({
//     required this.selectedYear,
//     required this.years,
//     required this.onChanged,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
//       decoration: BoxDecoration(
//         border: Border.all(color: AppColors.bgItem),
//         borderRadius: BorderRadius.circular(8),
//         color: AppColors.bgSurface,
//       ),
//       child: DropdownButtonHideUnderline(
//         child: DropdownButton<int>(
//           value: selectedYear,
//           isDense: true,
//           icon: const Icon(
//             Icons.keyboard_arrow_down,
//             size: 16,
//             color: AppColors.textMuted,
//           ),
//           style: const TextStyle(fontSize: 12, color: AppColors.textPrimary),
//           items: years
//               .map((y) => DropdownMenuItem(value: y, child: Text('$y')))
//               .toList(),
//           onChanged: (v) {
//             if (v != null) onChanged(v);
//           },
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:vertical_living/services/Ebservices/premiseservice.dart';
import '../../../theme/app_colors.dart';

enum CostChartMode { monthly, yearly }

/// Renders the "Electricity Cost Summary" bar chart from the web screenshot,
/// built entirely from plain widgets (Row/Expanded/FractionallySizedBox) so
/// there's no external chart dependency and no risk of layout overflow —
/// the chart area has a fixed height and every child is constrained inside it.
class ElectricityCostChart extends StatelessWidget {
  final List<MonthlyCost> data; // always 12 entries, month 1-12
  final int selectedYear;
  final List<int> availableYears;
  final CostChartMode mode;
  final ValueChanged<CostChartMode> onModeChanged;
  final ValueChanged<int> onYearChanged;

  const ElectricityCostChart({
    super.key,
    required this.data,
    required this.selectedYear,
    required this.availableYears,
    required this.mode,
    required this.onModeChanged,
    required this.onYearChanged,
  });

  static const _monthLabels = [
    '01',
    '02',
    '03',
    '04',
    '05',
    '06',
    '07',
    '08',
    '09',
    '10',
    '11',
    '12',
  ];

  double get _total => data.fold(0, (sum, m) => sum + m.amount);

  /// Rounds the max value up to a "nice" axis ceiling so gridline labels
  /// look like the ₹0 / ₹3.5k / ₹7.0k / ₹10.5k / ₹14.0k pattern in the design.
  double get _axisMax {
    final rawMax = data.fold<double>(0, (m, e) => e.amount > m ? e.amount : m);
    if (rawMax <= 0) return 4;
    final step = rawMax / 4;
    final niceStep = _niceCeil(step);
    return niceStep * 4;
  }

  double _niceCeil(double v) {
    if (v <= 0) return 1;
    final magnitude = _pow10Floor(v);
    final normalized = v / magnitude;
    double niceNormalized;
    if (normalized <= 1) {
      niceNormalized = 1;
    } else if (normalized <= 2) {
      niceNormalized = 2;
    } else if (normalized <= 5) {
      niceNormalized = 5;
    } else {
      niceNormalized = 10;
    }
    return niceNormalized * magnitude;
  }

  double _pow10Floor(double v) {
    double magnitude = 1;
    while (magnitude * 10 <= v) {
      magnitude *= 10;
    }
    return magnitude;
  }

  String _formatCurrency(double v) {
    if (v >= 1000) {
      final k = v / 1000;
      return '₹${k.toStringAsFixed(k.truncateToDouble() == k ? 0 : 1)}k';
    }
    return '₹${v.toStringAsFixed(0)}';
  }

  @override
  Widget build(BuildContext context) {
    final axisMax = _axisMax;
    const chartHeight = 200.0;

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
          // Header row: title + mode toggle (wraps on narrow screens)
          Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            children: [
              SizedBox(
                width: 220,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Electricity Cost Summary',
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Monitor premises billing history',
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              _ModeToggle(mode: mode, onChanged: onModeChanged),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Total for $selectedYear: ${_formatCurrency(_total)}',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              _YearDropdown(
                selectedYear: selectedYear,
                years: availableYears,
                onChanged: onYearChanged,
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Chart area — fixed height, so bars + axis can never overflow.
          SizedBox(
            height: chartHeight,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Y-axis labels
                SizedBox(
                  width: 44,
                  height: chartHeight,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: List.generate(5, (i) {
                      final value = axisMax * (4 - i) / 4;
                      return Text(
                        _formatCurrency(value),
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 10,
                          color: AppColors.textMuted,
                        ),
                      );
                    }),
                  ),
                ),
                const SizedBox(width: 8),
                // Bars + gridlines
                Expanded(
                  child: Stack(
                    children: [
                      Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: List.generate(
                          5,
                          (_) => Container(height: 1, color: AppColors.bgItem),
                        ),
                      ),
                      SizedBox(
                        height: chartHeight,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: List.generate(12, (i) {
                            final monthData = data.firstWhere(
                              (m) => m.month == i + 1,
                              orElse: () =>
                                  MonthlyCost(month: i + 1, amount: 0),
                            );
                            final barHeightFraction = axisMax == 0
                                ? 0.0
                                : (monthData.amount / axisMax).clamp(0.0, 1.0);
                            return Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                child: Align(
                                  alignment: Alignment.bottomCenter,
                                  child: FractionallySizedBox(
                                    heightFactor: barHeightFraction,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: monthData.amount > 0
                                            ? AppColors.destructiveRed
                                            : Colors.transparent,
                                        borderRadius:
                                            const BorderRadius.vertical(
                                              top: Radius.circular(3),
                                            ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          // X-axis month labels, offset to align under the bars
          Padding(
            padding: const EdgeInsets.only(left: 52),
            child: Row(
              children: List.generate(12, (i) {
                return Expanded(
                  child: Text(
                    '$selectedYear-${_monthLabels[i]}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 8,
                      color: AppColors.textMuted,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeToggle extends StatelessWidget {
  final CostChartMode mode;
  final ValueChanged<CostChartMode> onChanged;

  const _ModeToggle({required this.mode, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.bgItem,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _segment('Monthly', CostChartMode.monthly),
          _segment('Yearly', CostChartMode.yearly),
        ],
      ),
    );
  }

  Widget _segment(String label, CostChartMode value) {
    final selected = mode == value;
    return GestureDetector(
      onTap: () => onChanged(value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.bgSurface : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: selected ? AppColors.accentBlue : AppColors.textMuted,
          ),
        ),
      ),
    );
  }
}

class _YearDropdown extends StatelessWidget {
  final int selectedYear;
  final List<int> years;
  final ValueChanged<int> onChanged;

  const _YearDropdown({
    required this.selectedYear,
    required this.years,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.bgItem),
        borderRadius: BorderRadius.circular(8),
        color: AppColors.bgSurface,
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: selectedYear,
          isDense: true,
          icon: const Icon(
            Icons.keyboard_arrow_down,
            size: 16,
            color: AppColors.textMuted,
          ),
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 12,
            color: AppColors.textPrimary,
          ),
          items: years
              .map((y) => DropdownMenuItem(value: y, child: Text('$y')))
              .toList(),
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }
}
