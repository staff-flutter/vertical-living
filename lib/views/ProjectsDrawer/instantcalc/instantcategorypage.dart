import 'package:flutter/material.dart';
import 'package:vertical_living/services/instantcostcalculatorservice.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utiils/responsive_helper.dart';
import 'package:vertical_living/views/ProjectsDrawer/instantcalc/instantcalculatordimension.dart';
import 'package:vertical_living/views/ProjectsDrawer/instantcalc/product_category_model.dart';

class InstantCostCalculatorCategoryPage extends StatefulWidget {
  final String organizationId;

  const InstantCostCalculatorCategoryPage({
    super.key,
    required this.organizationId,
  });

  @override
  State<InstantCostCalculatorCategoryPage> createState() =>
      _InstantCostCalculatorCategoryPageState();
}

class _InstantCostCalculatorCategoryPageState
    extends State<InstantCostCalculatorCategoryPage> {
  static const Color boxBg = Color(0xFFEFF3FF);
  static const Color boxBorder = Color(0xFFD6E2FF);

  bool _loading = true;
  String? _error;
  List<ProductCategoryModel> _categories = [];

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
    final res = await InstantCostCalculatorService.getAllCategories(
      widget.organizationId,
    );
    if (!mounted) return;
    setState(() {
      _loading = false;
      if (res.success && res.data != null) {
        _categories = res.data!;
      } else {
        _error = res.message;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveHelper(context).isMobile;
    final crossAxisCount = isMobile ? 2 : 4;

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
              const Text(
                'Select a Product Category',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Choose a product category below to configure its specific '
                'dimension matrices, material requirements, and labour costs.',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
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
        _roundIconButton(
          icon: Icons.arrow_back,
          onTap: () => Navigator.of(context).pop(),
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
            Icons.calculate_outlined,
            color: AppColors.accentBlue,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Instant Cost Calculator',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                'Configure dimensions and pricing models',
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

  Widget _roundIconButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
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
        child: Icon(icon, size: 18, color: AppColors.textPrimary),
      ),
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
    if (_categories.isEmpty) {
      return const Center(
        child: Text(
          'No product categories configured yet.',
          style: TextStyle(fontFamily: 'Poppins', color: AppColors.textMuted),
        ),
      );
    }

    // Mobile: plain list — no aspect-ratio guessing, cards size to content.
    // Desktop: grid, unchanged.
    if (isMobile) {
      return RefreshIndicator(
        onRefresh: _load,
        child: ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: _categories.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, i) => _categoryCard(_categories[i]),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: GridView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1.5,
        ),
        itemCount: _categories.length,
        itemBuilder: (context, i) => _categoryCard(_categories[i]),
      ),
    );
  }

  Widget _categoryCard(ProductCategoryModel category) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => InstantCostCalculatorDimensionPage(
              organizationId: widget.organizationId,
              category: category,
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
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: boxBg,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: const Icon(
                    Icons.category_outlined,
                    size: 18,
                    color: AppColors.accentBlue,
                  ),
                ),
                const Icon(
                  Icons.arrow_forward,
                  size: 16,
                  color: AppColors.textMuted,
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              category.name,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w700,
                fontSize: 14,
                color: AppColors.textPrimary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            if (category.isProductSpecific)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: boxBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: boxBorder),
                ),
                child: const Text(
                  'Product Specific',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppColors.accentBlue,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
