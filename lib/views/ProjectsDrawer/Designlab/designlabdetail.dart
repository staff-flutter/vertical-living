import 'package:flutter/material.dart';
import 'package:vertical_living/services/designlabservice.dart';

import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utils/responsive_helper.dart';

import 'package:vertical_living/viewmodels/designmodel.dart';
import 'package:vertical_living/views/ProjectsDrawer/Designlab/designlabformscreen.dart';

/// Read-only view of a Design Lab spec. Tapping any image opens a
/// full-screen zoomable viewer. Editing only happens if the user taps
/// the explicit Edit action — this screen never navigates straight
/// into the form on its own.
class DesignLabDetailScreen extends StatefulWidget {
  final String organizationId;
  final DesignLab designLab;

  const DesignLabDetailScreen({
    super.key,
    required this.organizationId,
    required this.designLab,
  });

  @override
  State<DesignLabDetailScreen> createState() => _DesignLabDetailScreenState();
}

class _DesignLabDetailScreenState extends State<DesignLabDetailScreen> {
  final DesignLabApiService _service = DesignLabApiService();
  late DesignLab _designLab;
  bool _hasChanges = false;
  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();
    _designLab = widget.designLab;
  }

  Future<void> _openEdit() async {
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => DesignLabFormScreen(
          organizationId: widget.organizationId,
          existingDesignLab: _designLab,
        ),
      ),
    );

    if (updated == true) {
      _hasChanges = true;
      await _refresh();
    }
  }

  Future<void> _refresh() async {
    if (_designLab.id == null) return;
    setState(() => _isRefreshing = true);
    try {
      final refreshed = await _service.getSingleDesignLab(_designLab.id!);
      if (!mounted) return;
      setState(() {
        _designLab = refreshed;
        _isRefreshing = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isRefreshing = false);
    }
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Delete Design',
          style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600),
        ),
        content: Text(
          'Remove ${_designLab.productName.isEmpty ? 'this design' : _designLab.productName} from Design Lab? This cannot be undone.',
          style: const TextStyle(
            fontFamily: 'Poppins',
            color: AppColors.textSecond,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Cancel',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.textSecond,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Delete',
              style: TextStyle(fontFamily: 'Poppins', color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || _designLab.id == null) return;

    try {
      await _service.deleteDesignLab(_designLab.id!);
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Delete failed',
            style: TextStyle(fontFamily: 'Poppins'),
          ),
        ),
      );
    }
  }

  void _openImageViewer(List<String> urls, int initialIndex) {
    if (urls.isEmpty) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            _ImageGalleryViewer(imageUrls: urls, initialIndex: initialIndex),
        fullscreenDialog: true,
      ),
    );
  }

  String _formatDate(DateTime d) {
    const months = [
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
    return '${d.day.toString().padLeft(2, '0')} ${months[d.month - 1]} ${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);

    return WillPopScope(
      onWillPop: () async {
        Navigator.pop(context, _hasChanges);
        return false;
      },
      child: Scaffold(
        backgroundColor: AppColors.bgMain,
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(kToolbarHeight),
          child: Container(
            decoration: const BoxDecoration(gradient: AppColors.gradient),
            child: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              centerTitle: false,
              iconTheme: const IconThemeData(color: Colors.white),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.pop(context, _hasChanges),
              ),
              title: Text(
                _designLab.productName.isEmpty
                    ? 'Design Details'
                    : _designLab.productName,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.fs(17),
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: 'Delete',
                  onPressed: _confirmDelete,
                ),
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  tooltip: 'Edit',
                  onPressed: _openEdit,
                ),
              ],
            ),
          ),
        ),
        body: _isRefreshing
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.accentBlue),
              )
            : SafeArea(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    r.space(16),
                    r.space(16),
                    r.space(16),
                    r.space(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _sectionCard(
                        r: r,
                        title: 'Basic Details',
                        child: _buildBasicDetails(r),
                      ),
                      SizedBox(height: r.space(14)),
                      if (_designLab.referenceImages.isNotEmpty)
                        _sectionCard(
                          r: r,
                          title: 'Reference Media',
                          child: _buildReferenceMedia(r),
                        ),
                      if (_designLab.referenceImages.isNotEmpty)
                        SizedBox(height: r.space(14)),
                      _sectionCard(
                        r: r,
                        title: 'Design Components',
                        child: _buildComponents(r),
                      ),
                      SizedBox(height: r.space(14)),
                      if (_hasAnyLogicText())
                        _sectionCard(
                          r: r,
                          title: 'Logic, Pros & Cons',
                          child: _buildLogicProsCons(r),
                        ),
                      if (_hasAnyLogicText()) SizedBox(height: r.space(14)),
                      if (_designLab.sequenceOfOperations.isNotEmpty)
                        _sectionCard(
                          r: r,
                          title: 'Sequence of Operations',
                          child: _buildSequence(r),
                        ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  bool _hasAnyLogicText() =>
      _designLab.pros.isNotEmpty ||
      _designLab.cons.isNotEmpty ||
      _designLab.mistakes.isNotEmpty ||
      _designLab.visualLogic.isNotEmpty ||
      _designLab.variations.isNotEmpty;

  // ── Shared card shell ──────────────────────────────────────────────────

  Widget _sectionCard({
    required ResponsiveHelper r,
    required String title,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              r.space(16),
              r.space(14),
              r.space(16),
              r.space(10),
            ),
            child: Text(
              title,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w700,
                fontSize: r.fs(13.5),
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              r.space(16),
              0,
              r.space(16),
              r.space(16),
            ),
            child: child,
          ),
        ],
      ),
    );
  }

  Widget _labelValue(ResponsiveHelper r, String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: r.space(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: r.fs(9.5),
              fontWeight: FontWeight.w700,
              color: AppColors.textMuted,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value.isEmpty ? '-' : value,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: r.fs(13.5),
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  // ── Section: Basic Details ────────────────────────────────────────────

  Widget _buildBasicDetails(ResponsiveHelper r) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _labelValue(
                r,
                'Design Code',
                '#${_designLab.designCode ?? '-'}',
              ),
            ),
            Expanded(child: _labelValue(r, 'Status', _designLab.status)),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: _labelValue(r, 'Designer', _designLab.designerName),
            ),
            Expanded(
              child: _labelValue(
                r,
                'Design Date',
                _formatDate(_designLab.designDate),
              ),
            ),
          ],
        ),
        Row(
          children: [
            Expanded(child: _labelValue(r, 'Space Type', _designLab.spaceType)),
            Expanded(
              child: _labelValue(r, 'Difficulty', _designLab.difficultyLevel),
            ),
          ],
        ),
      ],
    );
  }

  // ── Section: Reference Media ──────────────────────────────────────────

  Widget _buildReferenceMedia(ResponsiveHelper r) {
    final urls = _designLab.referenceImages.map((e) => e.url).toList();

    return Wrap(
      spacing: r.space(10),
      runSpacing: r.space(10),
      children: [
        for (var i = 0; i < urls.length; i++)
          InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => _openImageViewer(urls, i),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: r.space(90),
                height: r.space(90),
                child: Image.network(
                  urls[i],
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      Container(color: AppColors.bgItem),
                ),
              ),
            ),
          ),
      ],
    );
  }

  // ── Section: Design Components ────────────────────────────────────────

  Widget _buildComponents(ResponsiveHelper r) {
    if (_designLab.components.isEmpty) {
      return Text(
        'No components added yet',
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: r.fs(13),
          color: AppColors.textMuted,
        ),
      );
    }

    return Column(
      children: [
        for (var ci = 0; ci < _designLab.components.length; ci++)
          _buildComponentBlock(r, _designLab.components[ci], ci),
      ],
    );
  }

  Widget _buildComponentBlock(
    ResponsiveHelper r,
    DesignComponent component,
    int ci,
  ) {
    return Container(
      margin: EdgeInsets.only(bottom: r.space(12)),
      decoration: BoxDecoration(
        color: AppColors.bgItem,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(r.space(10)),
            child: Row(
              children: [
                Container(
                  width: r.space(22),
                  height: r.space(22),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.accentBlue,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '${ci + 1}',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.fs(11),
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
                SizedBox(width: r.space(10)),
                Expanded(
                  child: Text(
                    component.componentName,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.fs(13.5),
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          for (final material in component.materials)
            _buildMaterialRow(r, material),
          SizedBox(height: r.space(6)),
        ],
      ),
    );
  }

  Widget _buildMaterialRow(ResponsiveHelper r, DesignMaterial material) {
    final hasImage = material.image != null;

    return Container(
      margin: EdgeInsets.fromLTRB(r.space(10), 0, r.space(10), r.space(10)),
      padding: EdgeInsets.all(r.space(10)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: hasImage
                ? () => _openImageViewer([material.image!.url], 0)
                : null,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Container(
                width: r.space(54),
                height: r.space(54),
                color: AppColors.bgItem,
                child: hasImage
                    ? Image.network(material.image!.url, fit: BoxFit.cover)
                    : Icon(
                        Icons.image_not_supported_outlined,
                        color: AppColors.textMuted,
                        size: r.space(20),
                      ),
              ),
            ),
          ),
          SizedBox(width: r.space(10)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  material.materialName.isEmpty
                      ? 'Unnamed material'
                      : material.materialName,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.fs(13),
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: r.space(4)),
                Wrap(
                  spacing: 10,
                  runSpacing: 4,
                  children: [
                    if (material.vendorName.isNotEmpty)
                      _smallMeta(
                        r,
                        Icons.storefront_outlined,
                        material.vendorName,
                      ),
                    if (material.rate != null)
                      _smallMeta(
                        r,
                        Icons.currency_rupee,
                        '${material.rate} / ${material.unit}',
                      ),
                    if (material.labourCost != null)
                      _smallMeta(
                        r,
                        Icons.engineering_outlined,
                        'Labour ${material.labourCost}',
                      ),
                  ],
                ),
                if (material.specsNotes.isNotEmpty) ...[
                  SizedBox(height: r.space(6)),
                  Text(
                    material.specsNotes,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.fs(11.5),
                      color: AppColors.textSecond,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _smallMeta(ResponsiveHelper r, IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: AppColors.textMuted),
        const SizedBox(width: 3),
        Text(
          text,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: r.fs(11),
            color: AppColors.textSecond,
          ),
        ),
      ],
    );
  }

  // ── Section: Logic, Pros & Cons ───────────────────────────────────────

  Widget _buildLogicProsCons(ResponsiveHelper r) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_designLab.pros.isNotEmpty) _labelValue(r, 'Pros', _designLab.pros),
        if (_designLab.mistakes.isNotEmpty)
          _labelValue(r, 'Mistakes to Avoid', _designLab.mistakes),
        if (_designLab.cons.isNotEmpty) _labelValue(r, 'Cons', _designLab.cons),
        if (_designLab.visualLogic.isNotEmpty)
          _labelValue(r, 'Visual Logic', _designLab.visualLogic),
        if (_designLab.variations.isNotEmpty)
          _labelValue(r, 'Variations', _designLab.variations),
      ],
    );
  }

  // ── Section: Sequence of Operations ───────────────────────────────────

  Widget _buildSequence(ResponsiveHelper r) {
    return Column(
      children: [
        for (final step in _designLab.sequenceOfOperations)
          Padding(
            padding: EdgeInsets.only(bottom: r.space(10)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: r.space(24),
                  height: r.space(24),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.bgItem,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.borderColor.withOpacity(0.25),
                    ),
                  ),
                  child: Text(
                    '${step.stepNumber}',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.fs(11),
                      fontWeight: FontWeight.w700,
                      color: AppColors.accentBlue,
                    ),
                  ),
                ),
                SizedBox(width: r.space(10)),
                Expanded(
                  child: Text(
                    step.description.isEmpty ? '-' : step.description,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.fs(13),
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

// ── Full-screen, swipeable, pinch-to-zoom image viewer ────────────────────

class _ImageGalleryViewer extends StatefulWidget {
  final List<String> imageUrls;
  final int initialIndex;

  const _ImageGalleryViewer({
    required this.imageUrls,
    required this.initialIndex,
  });

  @override
  State<_ImageGalleryViewer> createState() => _ImageGalleryViewerState();
}

class _ImageGalleryViewerState extends State<_ImageGalleryViewer> {
  late final PageController _controller;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _controller = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: widget.imageUrls.length,
            onPageChanged: (i) => setState(() => _currentIndex = i),
            itemBuilder: (ctx, i) {
              return InteractiveViewer(
                minScale: 1,
                maxScale: 4,
                child: Center(
                  child: Image.network(
                    widget.imageUrls[i],
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.broken_image_outlined,
                      color: Colors.white54,
                      size: 48,
                    ),
                  ),
                ),
              );
            },
          ),
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            left: 8,
            child: IconButton(
              icon: const Icon(Icons.close, color: Colors.white, size: 28),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          if (widget.imageUrls.length > 1)
            Positioned(
              top: MediaQuery.of(context).padding.top + 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${_currentIndex + 1} / ${widget.imageUrls.length}',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    color: Colors.white,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
