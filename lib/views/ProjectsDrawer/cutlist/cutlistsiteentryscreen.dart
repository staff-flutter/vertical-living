import 'package:flutter/material.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/services/cutlistapiservice.dart';
import 'package:vertical_living/services/quote/presalesquote.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utiils/responsive_helper.dart';
import 'package:vertical_living/utiils/toast_helper.dart';
import 'package:vertical_living/viewmodels/cutlist_model.dart';
import 'package:vertical_living/views/ProjectsDrawer/cutlist/cutlistproductcard.dart';

class CutlistSiteEntryScreen extends StatefulWidget {
  final String organizationId;
  final String? existingCutlistId;

  const CutlistSiteEntryScreen({
    super.key,
    required this.organizationId,
    this.existingCutlistId,
  });

  @override
  State<CutlistSiteEntryScreen> createState() => _CutlistSiteEntryScreenState();
}

class _CutlistSiteEntryScreenState extends State<CutlistSiteEntryScreen> {
  final CutlistApiService _api = CutlistApiService();

  // ── Soft blue-tinted palette used for the boxed field layout on this screen (matches AppColors.accentBlue, no grey) ──────────
  static const Color boxBg = Color(0xFFEFF3FF);
  static const Color boxBorder = Color(0xFFD6E2FF);

  bool _loading = true;
  bool _saving = false;
  bool _loadingQuotes = false;
  bool _loadingProjects = true;
  late Cutlist _cutlist;

  final TextEditingController _clientNameController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _fabricationRateController =
      TextEditingController();
  final TextEditingController _plywoodHeightController = TextEditingController(
    text: '2440',
  );
  final TextEditingController _plywoodWidthController = TextEditingController(
    text: '1220',
  );
  final TextEditingController _plywoodKerfController = TextEditingController();

  String? _selectedProjectId;
  String? _selectedProjectName;
  String? _selectedQuoteId;
  String? _selectedQuoteNo;
  List<Map<String, String>> _projectOptions = [];
  List<Map<String, String>> _quoteOptions = [];

  bool get _isEditing => widget.existingCutlistId != null;

  @override
  void initState() {
    super.initState();
    _fetchProjectOptions();
    _fetchQuoteOptions();
    if (_isEditing) {
      _loadExisting();
    } else {
      _cutlist = Cutlist(organizationId: widget.organizationId);
      _loading = false;
    }
  }

  @override
  void dispose() {
    _clientNameController.dispose();
    _locationController.dispose();
    _fabricationRateController.dispose();
    _plywoodHeightController.dispose();
    _plywoodWidthController.dispose();
    _plywoodKerfController.dispose();
    super.dispose();
  }

  // ─────────────────────────────────────────────────────────────────────
  // PROJECT FETCH — now surfaces real failures instead of a silent blank
  // dropdown, and tracks its own loading state.
  // ─────────────────────────────────────────────────────────────────────
  Future<void> _fetchProjectOptions() async {
    setState(() => _loadingProjects = true);
    try {
      final response = await ApiService().getProjects(widget.organizationId);
      if (!mounted) return;
      if (response.success) {
        final List<dynamic> data = response.data ?? [];
        setState(() {
          _projectOptions = data.map((e) {
            final map = Map<String, dynamic>.from(e);
            return {
              'id': (map['_id'] ?? map['id'] ?? '').toString(),
              'name': (map['projectName'] ?? map['name'] ?? map['title'] ?? '-')
                  .toString(),
            };
          }).toList();
          _loadingProjects = false;
        });
        if (_projectOptions.isEmpty) {
          ToastHelper.showError('No projects found for this organization');
        }
      } else {
        setState(() => _loadingProjects = false);
        ToastHelper.showError(response.message ?? 'Failed to load projects');
      }
    } catch (e) {
      debugPrint('Failed to load project options: $e');
      if (!mounted) return;
      setState(() => _loadingProjects = false);
      ToastHelper.showError('Could not load projects: $e');
    }
  }

  // Pre-sales quotes are org-scoped (not project-scoped in the API), so this
  // loads once up front rather than being gated behind project selection.
  Future<void> _fetchQuoteOptions() async {
    setState(() => _loadingQuotes = true);
    try {
      final result = await PreSalesQuoteAPIs.getAllQuotes(
        organizationId: widget.organizationId,
        limit: 100,
      );
      if (!mounted) return;
      final List<dynamic> quotes = result['quotes'] ?? [];
      setState(() {
        _quoteOptions = quotes.map<Map<String, String>>((e) {
          final map = Map<String, dynamic>.from(e);
          return {
            'id': (map['_id'] ?? '').toString(),
            'name': (map['quoteNo'] ?? '-').toString(),
          };
        }).toList();
        _loadingQuotes = false;
      });
    } catch (e) {
      debugPrint('Failed to load quote options: $e');
      if (!mounted) return;
      setState(() {
        _quoteOptions = [];
        _loadingQuotes = false;
      });
      ToastHelper.showError('Could not load quotes: $e');
    }
  }

  void _onProjectChanged(String? id, String? name) {
    setState(() {
      _selectedProjectId = id;
      _selectedProjectName = name;
    });
  }

  Future<void> _loadExisting() async {
    try {
      final cutlist = await _api.getSingleCutlist(widget.existingCutlistId!);
      if (!mounted) return;
      setState(() {
        _cutlist = cutlist;
        _clientNameController.text = cutlist.clientName ?? '';
        _locationController.text = cutlist.location ?? '';
        _fabricationRateController.text =
            cutlist.fabricationRate?.toString() ?? '';
        _plywoodHeightController.text =
            cutlist.plywoodSheetHeight?.toString() ?? '2440';
        _plywoodWidthController.text =
            cutlist.plywoodSheetWidth?.toString() ?? '1220';
        _plywoodKerfController.text = cutlist.plywoodKerf?.toString() ?? '';
        // getSingleCutlist can return projectId as a raw (unpopulated) id
        // string, so projectName often comes back null here. Take these as
        // a starting point — they get overwritten below with the reliable
        // populated values from getAllCutlists if a match is found.
        _selectedProjectId = cutlist.projectId;
        _selectedProjectName = cutlist.projectName;
        _selectedQuoteId = cutlist.quoteId;
        _selectedQuoteNo = cutlist.quoteNo;
        _loading = false;
      });
      // getAllCutlists returns projectId populated as {_id, projectName}, so
      // use it purely to resolve the *display* name for the project this
      // cutlist already belongs to. The dropdown's selectable OPTIONS still
      // come only from getProjects (_fetchProjectOptions) — this just fixes
      // what shows as "currently selected" when opening an existing cutlist.
      await _resolveProjectDisplayFromAllCutlists();
    } catch (e) {
      if (!mounted) return;
      ToastHelper.showError('Failed to load cutlist: $e');
      setState(() => _loading = false);
    }
  }

  Future<void> _resolveProjectDisplayFromAllCutlists() async {
    try {
      final result = await _api.getAllCutlists(
        organizationId: widget.organizationId,
      );
      if (!mounted) return;
      final match = result.items.firstWhere(
        (c) => c.id == widget.existingCutlistId,
        orElse: () => _cutlist,
      );
      if (match.projectId != null && match.projectName != null) {
        setState(() {
          _selectedProjectId = match.projectId;
          _selectedProjectName = match.projectName;
        });
      }
    } catch (e) {
      // Non-fatal — the screen still works with whatever getSingleCutlist
      // gave us; this is just a best-effort display fix.
      debugPrint('Could not resolve project name from getAllCutlists: $e');
    }
  }

  double get _totalArea => _cutlist.products.fold<double>(
    0,
    (sum, p) => sum + p.items.fold<double>(0, (s, i) => s + i.area),
  );

  // Derived from the actual selected fabrication rate unit instead of a
  // hardcoded label, so the Total Area box always matches what the unit
  // dropdown shows (was previously always printing "SQMM" regardless).
  String get _totalAreaUnitLabel =>
      _cutlist.fabricationRateUnit.toLowerCase().contains('sqft')
      ? 'SQFT'
      : 'SQMM';

  double get _totalCost {
    final rate = double.tryParse(_fabricationRateController.text) ?? 0;
    return _totalArea * rate;
  }

  void _addProduct() {
    setState(() => _cutlist.products.add(CutlistProduct()));
  }

  void _removeProduct(int index) {
    if (_cutlist.products.length <= 1) return;
    setState(() => _cutlist.products.removeAt(index));
  }

  // ─────────────────────────────────────────────────────────────────────
  // SAVE — now shows the real error from the API/Dio instead of a generic
  // "Failed to save cutlist" message that hides the actual cause.
  // ─────────────────────────────────────────────────────────────────────
  Future<void> _save() async {
    if (_selectedProjectId == null) {
      ToastHelper.showError('Please select a project');
      return;
    }
    setState(() => _saving = true);
    try {
      _cutlist.clientName = _clientNameController.text.trim();
      _cutlist.location = _locationController.text.trim();
      _cutlist.fabricationRate = double.tryParse(
        _fabricationRateController.text,
      );
      _cutlist.plywoodSheetHeight =
          double.tryParse(_plywoodHeightController.text) ?? 2440;
      _cutlist.plywoodSheetWidth =
          double.tryParse(_plywoodWidthController.text) ?? 1220;
      _cutlist.plywoodKerf = double.tryParse(_plywoodKerfController.text);
      _cutlist.totalArea = _totalArea;
      _cutlist.totalCost = _totalCost;

      await _api.saveCutlist(
        id: _cutlist.id,
        organizationId: widget.organizationId,
        projectId: _selectedProjectId,
        quoteId: _selectedQuoteId,
        quoteNo: _selectedQuoteNo,
        cutlist: _cutlist,
      );

      if (!mounted) return;
      ToastHelper.showSuccess('Cutlist saved');
      Navigator.pop(context, true);
    } catch (e) {
      debugPrint('Save cutlist failed: $e');
      if (!mounted) return;
      ToastHelper.showError('Failed to save cutlist: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _generatePdf() async {
    if (_cutlist.id == null) {
      ToastHelper.showError('Save the cutlist before generating a PDF');
      return;
    }
    try {
      final result = await _api.generatePdf(_cutlist.id!);
      if (!mounted) return;
      ToastHelper.showSuccess(result is String ? 'PDF ready' : 'PDF generated');
    } catch (e) {
      if (!mounted) return;
      ToastHelper.showError('Failed to generate PDF: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsiveHelper = ResponsiveHelper(context);
    final isMobile = responsiveHelper.isMobile;
    if (_loading) {
      return const Scaffold(
        backgroundColor: AppColors.bgMain,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.accentBlue),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.bgMain,
      appBar: PreferredSize(
        // Simple flat gradient bar — matches CutlistManagementScreen's
        // appbar pattern exactly (Container + gradient, transparent AppBar,
        // elevation 0, no rounded corners, no drop shadow).
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: Container(
          decoration: const BoxDecoration(gradient: AppColors.gradient),
          child: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            iconTheme: const IconThemeData(color: Colors.white),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            titleSpacing: 0,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Cutlist – Site Entry',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
                if (_cutlist.cutlistNo != null)
                  Text(
                    'Cutlist No: ${_cutlist.cutlistNo}',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      color: Colors.white.withOpacity(0.8),
                    ),
                  ),
              ],
            ),
            actions: [
              if (_isEditing && !isMobile)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: OutlinedButton.icon(
                    onPressed: _generatePdf,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: BorderSide(color: Colors.white.withOpacity(0.6)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.picture_as_pdf_outlined, size: 16),
                    label: const Text(
                      'Generate Pdf',
                      style: TextStyle(fontFamily: 'Poppins', fontSize: 12),
                    ),
                  ),
                ),
              // ── SAVE CUTLIST — white pill with accentBlue text/icon so
              // it stands out against the gradient without any black.
              Padding(
                padding: const EdgeInsets.only(right: 16, left: 8),
                child: ElevatedButton(
                  onPressed: _saving ? null : _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.accentBlue,
                    disabledBackgroundColor: Colors.white.withOpacity(0.85),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: _saving
                      ? SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.accentBlue,
                          ),
                        )
                      : const Text(
                          'SAVE CUTLIST',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(isMobile ? 12 : 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionCard(
                icon: Icons.link_rounded,
                title: 'Project & Client Details',
                child: _buildHeaderFields(isMobile),
              ),
              const SizedBox(height: 14),
              ...List.generate(_cutlist.products.length, (i) {
                return CutlistProductCard(
                  key: ValueKey(_cutlist.products[i]),
                  index: i + 1,
                  product: _cutlist.products[i],
                  onChanged: () => setState(() {}),
                  onRemoveProduct: () => _removeProduct(i),
                );
              }),
              const SizedBox(height: 8),
              Center(
                child: OutlinedButton.icon(
                  onPressed: _addProduct,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.accentBlue,
                    side: const BorderSide(
                      color: AppColors.accentBlue,
                      style: BorderStyle.solid,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text(
                    'ADD NEW PRODUCT',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              _sectionCard(
                icon: Icons.pie_chart_outline,
                title: 'Fabrication & Material Summary',
                child: _buildFabricationSummary(isMobile),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Outer section card — white card, accent left strip, tinted icon
  // chip. Holds a group of the blue-tinted boxed fields inside it. ──────────────
  Widget _sectionCard({
    required IconData icon,
    required String title,
    required Widget child,
    Color accentColor = AppColors.accentBlue,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border(left: BorderSide(color: accentColor, width: 4)),
        boxShadow: [
          BoxShadow(
            color: AppColors.accentBlue.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: accentColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: accentColor, size: 16),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title.toUpperCase(),
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderFields(bool isMobile) {
    final fields = [
      _fieldWrapper(
        'PROJECT',
        _dropdown(
          hint: _loadingProjects ? 'Loading projects...' : 'Select Project',
          value: _selectedProjectId,
          currentLabel: _selectedProjectName,
          options: _projectOptions,
          enabled: !_loadingProjects,
          onChanged: _onProjectChanged,
        ),
      ),
      _fieldWrapper(
        'CONFIRMED QUOTE',
        _dropdown(
          hint: _loadingQuotes ? 'Loading quotes...' : 'Select Quote',
          value: _selectedQuoteId,
          currentLabel: _selectedQuoteNo,
          options: _quoteOptions,
          enabled: !_loadingQuotes,
          onChanged: (id, name) {
            setState(() {
              _selectedQuoteId = id;
              _selectedQuoteNo = name;
            });
          },
        ),
      ),
      _fieldWrapper(
        'VERSION',
        _plainField(
          controller: TextEditingController(text: _cutlist.version),
          hint: '1.0',
          enabled: false,
        ),
      ),
      _fieldWrapper(
        'CLIENT NAME',
        _plainField(controller: _clientNameController, hint: 'Client Name'),
      ),
      _fieldWrapper(
        'LOCATION',
        _plainField(controller: _locationController, hint: 'Location'),
      ),
    ];

    // Mobile: one boxed field per row, evenly spaced (see _fieldWrapper's
    // own bottom margin). Desktop: same boxes, laid out side by side.
    if (isMobile) {
      return Column(children: fields);
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: fields
          .map(
            (f) => Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: f,
              ),
            ),
          )
          .toList(),
    );
  }

  // ── Boxed field wrapper: every field on this screen sits inside its own
  // clearly separated card (blue-tinted background + hairline border), with
  // the label inside the box — consistent accentBlue tint, no grey/ash. ──
  Widget _fieldWrapper(String label, Widget child) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: boxBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: boxBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: AppColors.textMuted,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 6),
          child,
        ],
      ),
    );
  }

  // Inputs render as a clean white slot inside the blue-tinted box — avoids a
  // box-inside-a-box look now that _fieldWrapper carries the blue tint.
  Widget _plainField({
    required TextEditingController controller,
    required String hint,
    bool enabled = true,
  }) {
    return TextField(
      controller: controller,
      enabled: enabled,
      style: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 13,
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 13,
          color: AppColors.textMuted,
        ),
        filled: true,
        fillColor: enabled ? Colors.white : boxBg,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: boxBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: boxBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.accentBlue),
        ),
      ),
    );
  }

  Widget _dropdown({
    required String hint,
    required String? value,
    String? currentLabel,
    required List<Map<String, String>> options,
    required void Function(String? id, String? name) onChanged,
    bool enabled = true,
  }) {
    final ids = options.map((o) => o['id']).toSet();
    final safeValue = (value != null && ids.contains(value)) ? value : null;
    final displayHint = (safeValue == null && currentLabel != null)
        ? currentLabel
        : hint;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: enabled ? Colors.white : boxBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: boxBorder),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isExpanded: true,
          value: safeValue,
          hint: Text(
            displayHint,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13,
              color: AppColors.textMuted,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: AppColors.accentBlue,
          ),
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 13,
            color: AppColors.textPrimary,
          ),
          items: options
              .map(
                (o) => DropdownMenuItem(
                  value: o['id'],
                  child: Text(o['name'] ?? '', overflow: TextOverflow.ellipsis),
                ),
              )
              .toList(),
          onChanged: !enabled
              ? null
              : (id) {
                  final match = options.firstWhere(
                    (o) => o['id'] == id,
                    orElse: () => <String, String>{},
                  );
                  onChanged(id, match['name']);
                },
        ),
      ),
    );
  }

  Widget _buildFabricationSummary(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        isMobile
            ? _fabricationRateAndTotalsMobile()
            : _fabricationRateAndTotalsWide(),
        const SizedBox(height: 20),
        const Text(
          '1. PLYWOOD SHEET CONFIGURATION',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        _plywoodSheetConfig(),
        const SizedBox(height: 20),
        const Text(
          '2. MATERIAL REQUIREMENT SUMMARY',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        _materialRequirementSummary(),
      ],
    );
  }

  Widget _fabricationRateAndTotalsWide() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _fieldWrapper(
            'FABRICATION RATE',
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _fabricationRateController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      color: AppColors.textPrimary,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Rate',
                      hintStyle: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13,
                        color: AppColors.textMuted,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: boxBorder),
                      ),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: boxBorder),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _cutlist.fabricationRateUnit,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13,
                        color: AppColors.textPrimary,
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'per Sqmm',
                          child: Text('₹ per Sqmm'),
                        ),
                        DropdownMenuItem(
                          value: 'per Sqft',
                          child: Text('₹ per Sqft'),
                        ),
                      ],
                      onChanged: (v) => setState(
                        () => _cutlist.fabricationRateUnit = v ?? 'per Sqmm',
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _totalBox(
            'TOTAL AREA:',
            '${_totalArea.toStringAsFixed(2)} $_totalAreaUnitLabel',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _totalBox('TOTAL COST:', '₹ ${_totalCost.toStringAsFixed(2)}'),
        ),
      ],
    );
  }

  Widget _fabricationRateAndTotalsMobile() {
    return Column(
      children: [
        _fieldWrapper(
          'FABRICATION RATE',
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _fabricationRateController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    color: AppColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Rate',
                    hintStyle: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      color: AppColors.textMuted,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: boxBorder),
                    ),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: boxBorder),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _cutlist.fabricationRateUnit,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      color: AppColors.textPrimary,
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'per Sqmm',
                        child: Text('₹/Sqmm'),
                      ),
                      DropdownMenuItem(
                        value: 'per Sqft',
                        child: Text('₹/Sqft'),
                      ),
                    ],
                    onChanged: (v) => setState(
                      () => _cutlist.fabricationRateUnit = v ?? 'per Sqmm',
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Row(
          children: [
            Expanded(
              child: _totalBox(
                'TOTAL AREA:',
                '${_totalArea.toStringAsFixed(2)} $_totalAreaUnitLabel',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _totalBox(
                'TOTAL COST:',
                '₹ ${_totalCost.toStringAsFixed(2)}',
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _totalBox(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: boxBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: boxBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 10,
              color: AppColors.textSecond,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _plywoodSheetConfig() {
    return Row(
      children: [
        Expanded(
          child: _fieldWrapper(
            'HEIGHT (MM)',
            _plainField(controller: _plywoodHeightController, hint: '2440'),
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 22),
          child: Text(
            'x',
            style: TextStyle(fontFamily: 'Poppins', color: AppColors.textMuted),
          ),
        ),
        Expanded(
          child: _fieldWrapper(
            'WIDTH (MM)',
            _plainField(controller: _plywoodWidthController, hint: '1220'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _fieldWrapper(
            'KERF (MM)',
            _plainField(controller: _plywoodKerfController, hint: 'Kerf'),
          ),
        ),
      ],
    );
  }

  Widget _materialRequirementSummary() {
    if (_cutlist.materialSummary.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: boxBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: boxBorder),
        ),
        child: const Text(
          'Sheet requirements will appear here once saved / calculated by the server.',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 12,
            color: AppColors.textMuted,
          ),
        ),
      );
    }
    return Container(
      decoration: BoxDecoration(
        color: boxBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: boxBorder),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: boxBorder)),
            ),
            child: const Row(
              children: [
                Expanded(
                  child: Text(
                    'PLYWOOD THICKNESS',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecond,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    'SHEETS REQUIRED',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecond,
                    ),
                  ),
                ),
              ],
            ),
          ),
          ..._cutlist.materialSummary.map(
            (row) => Container(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: boxBorder)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${row.plywoodThickness} mm',
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      row.sheetsRequired.toStringAsFixed(1),
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
