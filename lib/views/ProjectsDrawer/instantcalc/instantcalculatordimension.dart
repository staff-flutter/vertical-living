import 'package:flutter/material.dart';
import 'package:vertical_living/services/instantcostcalculatorservice.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utiils/responsive_helper.dart';
import 'package:vertical_living/views/ProjectsDrawer/instantcalc/Instantcalculatorpage.dart';
import 'package:vertical_living/views/ProjectsDrawer/instantcalc/product_category_model.dart';

class InstantCostCalculatorDimensionPage extends StatefulWidget {
  final String organizationId;
  final ProductCategoryModel category;

  const InstantCostCalculatorDimensionPage({
    super.key,
    required this.organizationId,
    required this.category,
  });

  @override
  State<InstantCostCalculatorDimensionPage> createState() =>
      _InstantCostCalculatorDimensionPageState();
}

class _InstantCostCalculatorDimensionPageState
    extends State<InstantCostCalculatorDimensionPage> {
  static const Color boxBg = Color(0xFFEFF3FF);
  static const Color boxBorder = Color(0xFFD6E2FF);

  bool _loading = true;
  String? _error;
  List<CategoryFieldModel> _dimensions = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final res = await InstantCostCalculatorService.getAllDimensions(
      widget.organizationId,
      widget.category.id,
    );
    if (!mounted) return;
    setState(() {
      _loading = false;
      if (res.success && res.data != null) {
        _dimensions = res.data!;
        if (_dimensions.isEmpty) {
          _dimensions = widget.category.fields
              .where((f) => f.isDimensionField)
              .toList();
        }
      } else {
        _error = res.message;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveHelper(context).isMobile;
    final crossAxisCount = isMobile ? 1 : 3;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 20),
              const Divider(height: 1, color: boxBorder),
              const SizedBox(height: 20),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Available Dimensions',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'These sizes were automatically extracted from the '
                          'category fields. Select a dimension below to configure '
                          'its specific core materials, finishes, fittings, and '
                          'labour costs.',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 12,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: boxBg,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: boxBorder),
                    ),
                    child: Text(
                      '# ${_dimensions.length} Sizes',
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.accentBlue,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Expanded(child: _buildBody(crossAxisCount, isMobile)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        InkWell(
          onTap: () => Navigator.of(context).pop(),
          borderRadius: BorderRadius.circular(10),
          child: Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: boxBorder),
            ),
            child: const Icon(
              Icons.arrow_back,
              size: 18,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: boxBg,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            Icons.category_outlined,
            color: AppColors.accentBlue,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.category.name,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  color: AppColors.textPrimary,
                ),
              ),
              const Text(
                'Select a dimension to configure',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBody(int crossAxisCount, bool isMobile) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              color: AppColors.accentBlue,
              size: 32,
            ),
            const SizedBox(height: 8),
            Text(
              _error!,
              style: const TextStyle(fontFamily: 'Poppins', fontSize: 13),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            TextButton(onPressed: _load, child: const Text('Retry')),
          ],
        ),
      );
    }
    if (_dimensions.isEmpty) {
      return const Center(
        child: Text(
          'No dimensions configured for this category yet.',
          style: TextStyle(fontFamily: 'Poppins', color: AppColors.textMuted),
        ),
      );
    }

    // Mobile: plain list — avoids the aspect-ratio overflow entirely.
    if (isMobile) {
      return ListView.separated(
        itemCount: _dimensions.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, i) => _dimensionCard(_dimensions[i]),
      );
    }

    return GridView.builder(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 2.2,
      ),
      itemCount: _dimensions.length,
      itemBuilder: (context, i) => _dimensionCard(_dimensions[i]),
    );
  }

  Widget _dimensionCard(CategoryFieldModel dimension) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => InstantCostCalculatorPage(
              organizationId: widget.organizationId,
              categoryId: widget.category.id,
              categoryName: widget.category.name,
              dimensionKey: dimension.key,
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: boxBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: boxBg,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'Size Matrix',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: AppColors.accentBlue,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(
                  Icons.settings_outlined,
                  size: 16,
                  color: AppColors.textMuted,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              dimension.key,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w700,
                fontSize: 15,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Configure Details',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.accentBlue,
                  ),
                ),
                SizedBox(width: 4),
                Icon(
                  Icons.arrow_forward,
                  size: 14,
                  color: AppColors.accentBlue,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
