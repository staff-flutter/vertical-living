import 'package:flutter/material.dart';
import '../../../theme/app_colors.dart';

enum ChartPeriod { today, week, month, year, custom }

extension ChartPeriodLabel on ChartPeriod {
  String get label {
    switch (this) {
      case ChartPeriod.today:
        return 'Today';
      case ChartPeriod.week:
        return 'Week';
      case ChartPeriod.month:
        return 'Month';
      case ChartPeriod.year:
        return 'Year';
      case ChartPeriod.custom:
        return 'Custom';
    }
  }

  String get apiValue => name;
}

/// Segmented period toggle. When [selected] is [ChartPeriod.custom], also
/// renders a from/to date-range picker — the API requires fromDate/toDate
/// for period=custom, so the caller must supply [customFrom]/[customTo] and
/// the two onChanged callbacks to collect them.
class PeriodToggle extends StatelessWidget {
  final ChartPeriod selected;
  final ValueChanged<ChartPeriod> onChanged;
  final DateTime? customFrom;
  final DateTime? customTo;
  final ValueChanged<DateTime>? onCustomFromChanged;
  final ValueChanged<DateTime>? onCustomToChanged;

  const PeriodToggle({
    super.key,
    required this.selected,
    required this.onChanged,
    this.customFrom,
    this.customTo,
    this.onCustomFromChanged,
    this.onCustomToChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: AppColors.bgItem,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: ChartPeriod.values.map((p) => _segment(p)).toList(),
            ),
          ),
        ),
        if (selected == ChartPeriod.custom) ...[
          const SizedBox(height: 8),
          _customRangeRow(context),
        ],
      ],
    );
  }

  Widget _customRangeRow(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _dateBox(
          context,
          date: customFrom,
          onTap: () => _pick(context, isFrom: true),
        ),
        const Text(
          'to',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 11,
            color: AppColors.textMuted,
          ),
        ),
        _dateBox(
          context,
          date: customTo,
          onTap: () => _pick(context, isFrom: false),
        ),
      ],
    );
  }

  Future<void> _pick(BuildContext context, {required bool isFrom}) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: (isFrom ? customFrom : customTo) ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
    );
    if (picked == null) return;
    if (isFrom) {
      onCustomFromChanged?.call(picked);
    } else {
      onCustomToChanged?.call(picked);
    }
  }

  Widget _dateBox(
    BuildContext context, {
    required DateTime? date,
    required VoidCallback onTap,
  }) {
    final display = date != null
        ? '${date.day.toString().padLeft(2, '0')}-${date.month.toString().padLeft(2, '0')}-${date.year}'
        : 'dd-mm-yyyy';
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.bgItem),
          borderRadius: BorderRadius.circular(8),
          color: AppColors.bgSurface,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              display,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 11,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(
              Icons.calendar_today_outlined,
              size: 11,
              color: AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }

  Widget _segment(ChartPeriod value) {
    final isSelected = selected == value;
    return GestureDetector(
      onTap: () => onChanged(value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.textPrimary : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          value.label,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: isSelected ? Colors.white : AppColors.textMuted,
          ),
        ),
      ),
    );
  }
}
