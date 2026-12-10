import 'package:flutter/material.dart';
import 'package:vertical_living/models/EB%20MODELS/premisesmodel.dart';
import 'package:vertical_living/models/EB%20MODELS/tarriffmodel.dart';
import 'package:vertical_living/services/Ebservices/premiseservice.dart';
import 'package:vertical_living/services/Ebservices/tariffservice.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/views/ProjectsDrawer/EBModule/electricitycostdheet.dart';
import 'package:vertical_living/views/ProjectsDrawer/EBModule/premisesformsheet.dart';

class PremisesOverviewScreen extends StatefulWidget {
  final PremisesModel premises;
  final String organizationId;

  const PremisesOverviewScreen({
    super.key,
    required this.premises,
    required this.organizationId,
  });

  @override
  State<PremisesOverviewScreen> createState() => _PremisesOverviewScreenState();
}

class _PremisesOverviewScreenState extends State<PremisesOverviewScreen> {
  late PremisesModel _premises;
  CostChartMode _mode = CostChartMode.monthly;
  int _selectedYear = DateTime.now().year;
  List<MonthlyCost> _monthlyData = [];
  bool _chartLoading = true;
  String? _chartError;

  List<int> get _availableYears {
    final now = DateTime.now().year;
    return List.generate(6, (i) => now - i);
  }

  @override
  void initState() {
    super.initState();
    _premises = widget.premises;
    _loadChartData();
  }

  Future<void> _loadChartData() async {
    setState(() {
      _chartLoading = true;
      _chartError = null;
    });
    final res = await PremisesService.getBillingSummary(
      premisesId: _premises.id,
      year: _selectedYear,
    );
    if (res.success) {
      setState(() {
        _monthlyData = res.data ?? [];
        _chartLoading = false;
      });
    } else {
      setState(() {
        _chartError = 'Billing summary unavailable';
        _monthlyData = [];
        _chartLoading = false;
      });
    }
  }

  Future<void> _openEditSheet() async {
    final tariffRes = await TariffService.getAllTariffs(widget.organizationId);
    final tariffOptions = tariffRes.success
        ? (tariffRes.data ?? <TariffModel>[])
        : <TariffModel>[];

    if (!mounted) return;
    final body = await showPremisesFormSheet(
      context,
      existing: _premises,
      tariffOptions: tariffOptions,
    );
    if (body == null) return;
    final res = await PremisesService.updatePremises(
      organizationId: widget.organizationId,
      premisesId: _premises.id,
      body: body,
    );
    if (res.success && res.data != null) {
      setState(() => _premises = res.data!);
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res.message),
          backgroundColor: AppColors.destructiveRed,
        ),
      );
    }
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
              'Premises Overview',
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
          onRefresh: _loadChartData,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Manage configuration and view billing analytics for this location.',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 16),
              _infoCard(),
              const SizedBox(height: 16),
              if (_chartLoading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: AppColors.accentBlue,
                    ),
                  ),
                )
              else if (_chartError != null)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.bgSurface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.bgItem),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _chartError!,
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: _loadChartData,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              else
                ElectricityCostChart(
                  data: _monthlyData,
                  selectedYear: _selectedYear,
                  availableYears: _availableYears,
                  mode: _mode,
                  onModeChanged: (m) => setState(() => _mode = m),
                  onYearChanged: (y) {
                    setState(() => _selectedYear = y);
                    _loadChartData();
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoCard() {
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
          Row(
            children: [
              const Icon(
                Icons.apartment,
                size: 16,
                color: AppColors.accentBlue,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Premises Information',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: AppColors.gradient,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: TextButton(
                  onPressed: _openEditSheet,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                  ),
                  child: const Text(
                    'Edit Details',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 22, color: AppColors.bgItem),
          Wrap(
            spacing: 24,
            runSpacing: 14,
            children: [
              _field('PREMISES NAME *', _premises.premisesName, width: 160),
              _field(
                'CONSUMER NUMBER',
                _premises.consumerNumber,
                width: 160,
                boxed: true,
              ),
              _field(
                'SANCTIONED LOAD (KW)',
                _premises.sanctionedLoad != null
                    ? '${_premises.sanctionedLoad!.toStringAsFixed(0)} kW'
                    : '—',
                width: 140,
              ),
            ],
          ),
          const SizedBox(height: 14),
          _field(
            'PHYSICAL ADDRESS',
            _premises.premisesAddress.isEmpty ? '—' : _premises.premisesAddress,
            fullWidth: true,
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 24,
            runSpacing: 14,
            children: [
              _field(
                'METER LOCATION',
                _premises.meterLocation.isEmpty ? '—' : _premises.meterLocation,
                width: 200,
              ),
              _tariffField(),
              _statusField(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _field(
    String label,
    String value, {
    double? width,
    bool fullWidth = false,
    bool boxed = false,
  }) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 10,
            color: AppColors.textMuted,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 4),
        boxed
            ? Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.bgItem),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  value,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    color: AppColors.textPrimary,
                  ),
                ),
              )
            : Text(
                value,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  color: AppColors.textPrimary,
                ),
              ),
      ],
    );
    if (fullWidth) return SizedBox(width: double.infinity, child: content);
    return SizedBox(width: width, child: content);
  }

  Widget _tariffField() {
    return SizedBox(
      width: 160,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'TARIFF PLAN',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 10,
              color: AppColors.textMuted,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.bgItem,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.bolt, size: 13, color: AppColors.accentBlue),
                const SizedBox(width: 4),
                Text(
                  _premises.tariffName ?? 'N/A',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusField() {
    return SizedBox(
      width: 100,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'STATUS',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 10,
              color: AppColors.textMuted,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: _premises.isActive
                  ? AppColors.statusActiveBg
                  : AppColors.statusInactiveBg,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _premises.isActive ? 'Active' : 'Inactive',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: _premises.isActive
                    ? AppColors.statusActiveText
                    : AppColors.statusInactiveText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
