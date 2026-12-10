import 'package:flutter/material.dart';
import 'package:vertical_living/models/EB%20MODELS/premisesmodel.dart';
import '../../../theme/app_colors.dart';

class EBLogFilters {
  final String? premisesId;
  final DateTime? fromDate;
  final DateTime? toDate;
  final RangeValues readingRange;

  const EBLogFilters({
    this.premisesId,
    this.fromDate,
    this.toDate,
    this.readingRange = const RangeValues(0, 1000000),
  });

  bool get isDefault =>
      premisesId == null &&
      fromDate == null &&
      toDate == null &&
      readingRange.start == 0 &&
      readingRange.end == 1000000;

  EBLogFilters copyWith({
    String? premisesId,
    bool clearPremises = false,
    DateTime? fromDate,
    bool clearFromDate = false,
    DateTime? toDate,
    bool clearToDate = false,
    RangeValues? readingRange,
  }) {
    return EBLogFilters(
      premisesId: clearPremises ? null : (premisesId ?? this.premisesId),
      fromDate: clearFromDate ? null : (fromDate ?? this.fromDate),
      toDate: clearToDate ? null : (toDate ?? this.toDate),
      readingRange: readingRange ?? this.readingRange,
    );
  }
}

Future<EBLogFilters?> showEBLogFilterSheet(
  BuildContext context, {
  required EBLogFilters current,
  required List<PremisesModel> premisesOptions,
}) {
  return showModalBottomSheet<EBLogFilters>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) =>
        _EBLogFilterSheet(current: current, premisesOptions: premisesOptions),
  );
}

class _EBLogFilterSheet extends StatefulWidget {
  final EBLogFilters current;
  final List<PremisesModel> premisesOptions;

  const _EBLogFilterSheet({
    required this.current,
    required this.premisesOptions,
  });

  @override
  State<_EBLogFilterSheet> createState() => _EBLogFilterSheetState();
}

class _EBLogFilterSheetState extends State<_EBLogFilterSheet> {
  String? _premisesId;
  DateTime? _fromDate;
  DateTime? _toDate;
  late RangeValues _readingRange;

  @override
  void initState() {
    super.initState();
    _premisesId = widget.current.premisesId;
    _fromDate = widget.current.fromDate;
    _toDate = widget.current.toDate;
    _readingRange = widget.current.readingRange;
  }

  Future<void> _pickDate({required bool isFrom}) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: (isFrom ? _fromDate : _toDate) ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
    );
    if (picked != null) {
      setState(() {
        if (isFrom) {
          _fromDate = picked;
        } else {
          _toDate = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.bgSurface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.bgItem,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 12, 0),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Filter Logs',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: AppColors.textMuted),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: AppColors.bgItem),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _label('Premises'),
                    _premisesDropdown(),
                    const SizedBox(height: 16),
                    _label('Date Range'),
                    Row(
                      children: [
                        Expanded(
                          child: _dateBox(
                            label: 'From',
                            date: _fromDate,
                            onTap: () => _pickDate(isFrom: true),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _dateBox(
                            label: 'To',
                            date: _toDate,
                            onTap: () => _pickDate(isFrom: false),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        _label('Meter Reading'),
                        const Spacer(),
                        Text(
                          '${_readingRange.start.toStringAsFixed(0)} - ${_readingRange.end.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 11,
                            color: AppColors.textSecond,
                          ),
                        ),
                      ],
                    ),
                    RangeSlider(
                      values: _readingRange,
                      min: 0,
                      max: 1000000,
                      divisions: 100,
                      activeColor: AppColors.accentBlue,
                      inactiveColor: AppColors.bgItem,
                      onChanged: (v) => setState(() => _readingRange = v),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: AppColors.bgItem)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.of(context).pop(const EBLogFilters());
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: const BorderSide(color: AppColors.bgItem),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          'Clear Filters',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            color: AppColors.textSecond,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: AppColors.gradient,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.of(context).pop(
                              EBLogFilters(
                                premisesId: _premisesId,
                                fromDate: _fromDate,
                                toDate: _toDate,
                                readingRange: _readingRange,
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text(
                            'Apply Filters',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _premisesDropdown() {
    return DropdownButtonFormField<String?>(
      value: _premisesId,
      isExpanded: true,
      decoration: InputDecoration(
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        filled: true,
        fillColor: AppColors.bgSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.bgItem),
        ),
      ),
      items: [
        const DropdownMenuItem(
          value: null,
          child: Text(
            'All Premises',
            style: TextStyle(fontFamily: 'Poppins', fontSize: 13),
          ),
        ),
        ...widget.premisesOptions.map(
          (p) => DropdownMenuItem(
            value: p.id,
            child: Text(p.premisesName, overflow: TextOverflow.ellipsis),
          ),
        ),
      ],
      onChanged: (v) => setState(() => _premisesId = v),
    );
  }

  Widget _dateBox({
    required String label,
    required DateTime? date,
    required VoidCallback onTap,
  }) {
    final display = date != null
        ? '${date.day.toString().padLeft(2, '0')}-${date.month.toString().padLeft(2, '0')}-${date.year}'
        : 'dd-mm-yyyy';
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.bgSurface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.bgItem),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                display,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  color: date != null
                      ? AppColors.textPrimary
                      : AppColors.textMuted,
                ),
              ),
            ),
            const Icon(
              Icons.calendar_today_outlined,
              size: 13,
              color: AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      text.toUpperCase(),
      style: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: AppColors.textMuted,
        letterSpacing: 0.3,
      ),
    ),
  );
}
