import 'package:flutter/material.dart';
import '../../../theme/app_colors.dart';

class ChartSeriesData {
  final String name;
  final Color color;
  final List<double> values; // aligned 1:1 with the chart's labels list

  const ChartSeriesData({
    required this.name,
    required this.color,
    required this.values,
  });
}

/// A multi-series line chart with its own fixed y-axis and a horizontally
/// scrollable plot area (so month/year views with many points stay readable
/// instead of squishing on a phone screen). Built entirely with CustomPainter
/// so there's no extra chart dependency and no risk of overflow — every
/// region has an explicit height.
class MultiSeriesLineChart extends StatelessWidget {
  final List<String> labels;
  final List<ChartSeriesData> seriesList;
  final String Function(double value) valueFormatter;
  final double height;

  const MultiSeriesLineChart({
    super.key,
    required this.labels,
    required this.seriesList,
    required this.valueFormatter,
    this.height = 200,
  });

  double get _axisMax {
    double rawMax = 0;
    for (final s in seriesList) {
      for (final v in s.values) {
        if (v > rawMax) rawMax = v;
      }
    }
    if (rawMax <= 0) return 4;
    final step = rawMax / 4;
    final niceStep = _niceCeil(step);
    return niceStep * 4;
  }

  double _niceCeil(double v) {
    if (v <= 0) return 1;
    double magnitude = 1;
    while (magnitude * 10 <= v) {
      magnitude *= 10;
    }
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

  @override
  Widget build(BuildContext context) {
    if (labels.isEmpty || seriesList.isEmpty) {
      return SizedBox(
        height: height,
        child: const Center(
          child: Text(
            'No data for this period',
            style: TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
        ),
      );
    }

    final axisMax = _axisMax;
    const minPointSpacing = 46.0;
    const labelsHeight = 18.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: height + 8 + labelsHeight,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Fixed y-axis labels (only span the chart height, not the x-labels row)
              SizedBox(
                width: 44,
                height: height,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: List.generate(5, (i) {
                    final value = axisMax * (4 - i) / 4;
                    return Text(
                      valueFormatter(value),
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 9,
                        color: AppColors.textMuted,
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(width: 6),
              // Scrollable plot area — chart + x-axis labels scroll together
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final plotWidth = (labels.length * minPointSpacing)
                        .clamp(constraints.maxWidth, double.infinity)
                        .toDouble();
                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SizedBox(
                        width: plotWidth,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: plotWidth,
                              height: height,
                              child: CustomPaint(
                                painter: _LineChartPainter(
                                  labels: labels,
                                  seriesList: seriesList,
                                  axisMax: axisMax,
                                  gridColor: AppColors.bgItem,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              width: plotWidth,
                              height: labelsHeight,
                              child: Row(
                                children: labels
                                    .map(
                                      (l) => SizedBox(
                                        width: plotWidth / labels.length,
                                        child: Text(
                                          l,
                                          textAlign: TextAlign.center,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontFamily: 'Poppins',
                                            fontSize: 8,
                                            color: AppColors.textMuted,
                                          ),
                                        ),
                                      ),
                                    )
                                    .toList(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        // Legend
        Wrap(
          spacing: 14,
          runSpacing: 6,
          children: seriesList.map((s) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: s.color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  s.name,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 11,
                    color: AppColors.textSecond,
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _LineChartPainter extends CustomPainter {
  final List<String> labels;
  final List<ChartSeriesData> seriesList;
  final double axisMax;
  final Color gridColor;

  _LineChartPainter({
    required this.labels,
    required this.seriesList,
    required this.axisMax,
    required this.gridColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;

    // Horizontal gridlines
    for (int i = 0; i < 5; i++) {
      final y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    if (labels.length < 2) return;
    final stepX = size.width / (labels.length - 1);

    for (final series in seriesList) {
      if (series.values.length != labels.length) continue;

      final linePaint = Paint()
        ..color = series.color
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;

      final path = Path();
      for (int i = 0; i < series.values.length; i++) {
        final x = stepX * i;
        final normalized = axisMax == 0
            ? 0.0
            : (series.values[i] / axisMax).clamp(0.0, 1.0);
        final y = size.height - (normalized * size.height);
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      canvas.drawPath(path, linePaint);

      // Points
      final dotPaint = Paint()..color = series.color;
      for (int i = 0; i < series.values.length; i++) {
        final x = stepX * i;
        final normalized = axisMax == 0
            ? 0.0
            : (series.values[i] / axisMax).clamp(0.0, 1.0);
        final y = size.height - (normalized * size.height);
        canvas.drawCircle(Offset(x, y), 2.5, dotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) {
    return oldDelegate.labels != labels ||
        oldDelegate.seriesList != seriesList ||
        oldDelegate.axisMax != axisMax;
  }
}
