import 'package:flutter/material.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utils/responsive_helper.dart';

// ============================================================================
// CENTRALIZED COLOR & THEME SYSTEM
// ============================================================================
abstract final class OnboardingTheme {
  static const Color primaryBlue = Color(0xFF609FF0);
  static const Color lightBlue = Color(0xFFC0D0F0);
  static const Color softBlue = Color(0xFFB0D0F0);
  static const Color paleBlue = Color(0xFFC0E0F0);
  static const Color veryLightBg = Color(0xFFF8FAFF);
  static const Color white = Color(0xFFFFFFFF);
  static const Color darkHeading = Color(0xFF26354D);
  static const Color secondaryText = Color(0xFF8FA1BA);
  static const Color border = Color(0xFFC8DDF5);

  // Button gradient
  static const LinearGradient buttonGradient = AppColors.gradient;

  // Soft blue gradient for the 3D illustration containers
  static const LinearGradient illustrationGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFC0E0FF),
      Color(0xFFB0CCF0),
      Color(0xFFC8D8F0),
    ],
  );
}

// ============================================================================
// ONBOARDING DATA MODEL
// ============================================================================
class OnboardingData {
  final String title;
  final String highlightedTitle;
  final String description;
  final String illustrationAsset;
  final int pageIndex;
  final bool isBrandedFirstScreen;
  final bool isSummaryLastScreen;
  final List<String>? featureChips;

  const OnboardingData({
    required this.title,
    required this.highlightedTitle,
    required this.description,
    required this.illustrationAsset,
    required this.pageIndex,
    this.isBrandedFirstScreen = false,
    this.isSummaryLastScreen = false,
    this.featureChips,
  });
}

const List<OnboardingData> _kOnboardingPages = [
  // SCREEN 1: Your project. Under one roof.
  OnboardingData(
    pageIndex: 0,
    title: 'Your project.',
    highlightedTitle: 'Under one roof.',
    description:
        'From the first concept sketch to the final handover, Vertical Living keeps design, execution, and billing in a single, connected workspace.',
    illustrationAsset: 'assets/icons/onboarding_1.png',
    isBrandedFirstScreen: true,
    isSummaryLastScreen: false,
  ),

  // SCREEN 2: Plan every site, down to the last detail.
  OnboardingData(
    pageIndex: 1,
    title: 'Plan every site,',
    highlightedTitle: 'down to the last detail.',
    description:
        'Coordinate site operations, verify every material delivery, and automate billing — all in one workspace.',
    illustrationAsset: 'assets/icons/onboarding_2.png',
    isBrandedFirstScreen: false,
    isSummaryLastScreen: false,
  ),

  // SCREEN 3: Follow every stage of your project.
  OnboardingData(
    pageIndex: 2,
    title: 'Follow every stage',
    highlightedTitle: 'of your project.',
    description:
        'Track approvals, materials, and daily site updates from requisition to verification — all in real time.',
    illustrationAsset: 'assets/icons/onboarding_3.png',
    isBrandedFirstScreen: false,
    isSummaryLastScreen: false,
  ),

  // SCREEN 4: Designed. Built. Delivered.
  OnboardingData(
    pageIndex: 3,
    title: 'Designed. Built.',
    highlightedTitle: 'Delivered.',
    description:
        'Everything you need to run a project end to end, in one connected workspace:',
    illustrationAsset: 'assets/icons/onboarding_4.png',
    isBrandedFirstScreen: false,
    isSummaryLastScreen: true,
    featureChips: [
      'Project Management',
      'Task Assignment',
      'Material Ordering',
      'Order Verification',
      'Inventory Tracking',
      'Staff Management',
    ],
  ),
];

// ============================================================================
// MAIN ONBOARDING SCREEN
// ============================================================================
class OnboardingScreen extends StatefulWidget {
  final VoidCallback onComplete;

  const OnboardingScreen({super.key, required this.onComplete});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  bool get _isLastPage => _currentPage == _kOnboardingPages.length - 1;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onNextPressed() {
    if (_isLastPage) {
      widget.onComplete();
    } else {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  void _onBackPressed() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    final size = MediaQuery.of(context).size;
    final isCompact = size.height < 720;

    return Scaffold(
      backgroundColor: OnboardingTheme.white,
      body: SafeArea(
        child: Column(
          children: [
            // Reusable PageView carousel
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _kOnboardingPages.length,
                onPageChanged: (idx) => setState(() => _currentPage = idx),
                itemBuilder: (context, index) {
                  return OnboardingPage(
                    data: _kOnboardingPages[index],
                    r: r,
                    isCompact: isCompact,
                    onSkip: widget.onComplete,
                  );
                },
              ),
            ),

            // Pagination Dots: ● — ● ●
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_kOnboardingPages.length, (index) {
                  final isActive = _currentPage == index;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeInOut,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: isActive ? 26 : 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: isActive
                          ? OnboardingTheme.primaryBlue
                          : OnboardingTheme.paleBlue,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),
            ),

            // Bottom Navigation: [ Back ]   [ Next → / Start Your Journey → ]
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20).copyWith(
                bottom: isCompact ? 14 : 18,
              ),
              child: Row(
                children: [
                  // Back Button: disabled on screen 1, enabled on screens 2-4
                  InkWell(
                    onTap: _currentPage == 0 ? null : _onBackPressed,
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: _currentPage == 0
                            ? const Color(0xFFF8FAFC)
                            : OnboardingTheme.veryLightBg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: _currentPage == 0
                              ? const Color(0xFFE2E8F0)
                              : OnboardingTheme.border,
                          width: 1.2,
                        ),
                      ),
                      child: Icon(
                        Icons.arrow_back_rounded,
                        color: _currentPage == 0
                            ? const Color(0xFFCBD5E1)
                            : OnboardingTheme.darkHeading,
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),

                  // Primary Action Button (Next or Start Your Journey)
                  Expanded(
                    child: InkWell(
                      onTap: _onNextPressed,
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        height: 52,
                        decoration: BoxDecoration(
                          gradient: OnboardingTheme.buttonGradient,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: OnboardingTheme.primaryBlue.withValues(
                                alpha: 0.35,
                              ),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _isLastPage ? 'Start Your Journey' : 'Next',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: r.getFontSize(16),
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.arrow_forward_rounded,
                              size: 19,
                              color: Colors.white,
                            ),
                          ],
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
    );
  }
}

// ============================================================================
// REUSABLE ONBOARDING PAGE WIDGET
// ============================================================================
class OnboardingPage extends StatelessWidget {
  final OnboardingData data;
  final ResponsiveHelper r;
  final bool isCompact;
  final VoidCallback onSkip;

  const OnboardingPage({
    super.key,
    required this.data,
    required this.r,
    required this.isCompact,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Navigation / Brand Area
          _buildTopRow(),

          // Screen-specific structural layouts
          if (data.isSummaryLastScreen) ...[
            // SCREEN 4: Large Illustration top (size matches Screen 1), copy + compact chips below
            Expanded(child: _buildIllustrationCard()),
            SizedBox(height: isCompact ? 8 : 12),
            _buildHeading(),
            const SizedBox(height: 3),
            _buildDescription(),
            SizedBox(height: isCompact ? 6 : 10),
            _buildFeatureChipsCompact(),
            const SizedBox(height: 4),
          ] else if (data.isBrandedFirstScreen) ...[
            // SCREEN 1: Brand on top, large illustration middle, copy below
            Expanded(child: _buildIllustrationCard()),
            SizedBox(height: isCompact ? 10 : 14),
            _buildHeading(),
            const SizedBox(height: 6),
            _buildDescription(),
            const SizedBox(height: 6),
          ] else ...[
            // SCREENS 2 & 3: Copy top, large illustration below
            _buildHeading(),
            const SizedBox(height: 6),
            _buildDescription(),
            SizedBox(height: isCompact ? 10 : 14),
            Expanded(child: _buildIllustrationCard()),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }

  Widget _buildTopRow() {
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (data.isBrandedFirstScreen)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: OnboardingTheme.buttonGradient,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: OnboardingTheme.primaryBlue.withValues(
                          alpha: 0.35,
                        ),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.architecture_rounded,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(height: 7),
                const Text(
                  'VERTICAL LIVING',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: OnboardingTheme.darkHeading,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 1.5),
                const Text(
                  'DESIGN. BUILD. DELIVER.',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: OnboardingTheme.primaryBlue,
                    letterSpacing: 0.8,
                  ),
                ),
              ],
            )
          else
            const SizedBox.shrink(),
          TextButton(
            onPressed: onSkip,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text(
              'Skip',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: OnboardingTheme.secondaryText,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeading() {
    return RichText(
      text: TextSpan(
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: r.getFontSize(isCompact ? 24 : 28),
          fontWeight: FontWeight.w800,
          color: OnboardingTheme.darkHeading,
          height: 1.2,
          letterSpacing: -0.5,
        ),
        children: [
          TextSpan(text: '${data.title}\n'),
          TextSpan(
            text: data.highlightedTitle,
            style: const TextStyle(color: OnboardingTheme.primaryBlue),
          ),
        ],
      ),
    );
  }

  Widget _buildDescription() {
    return Text(
      data.description,
      style: TextStyle(
        fontFamily: 'Poppins',
        fontSize: r.getFontSize(13),
        fontWeight: FontWeight.w400,
        color: OnboardingTheme.secondaryText,
        height: 1.45,
      ),
    );
  }

  Widget _buildIllustrationCard({double? height}) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: OnboardingTheme.illustrationGradient,
        boxShadow: [
          BoxShadow(
            color: OnboardingTheme.softBlue.withValues(alpha: 0.28),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        data.illustrationAsset,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => Center(
          child: Icon(
            Icons.architecture_rounded,
            size: 64,
            color: OnboardingTheme.primaryBlue.withValues(alpha: 0.4),
          ),
        ),
      ),
    );
  }

  // Compact 2-column feature chips for Screen 4 (no large empty gap)
  Widget _buildFeatureChipsCompact() {
    final chips = data.featureChips ?? [];
    return Column(
      children: [
        for (int i = 0; i < chips.length; i += 2) ...[
          if (i > 0) const SizedBox(height: 7),
          Row(
            children: [
              Expanded(
                child: _buildChip(chips[i], _getChipIcon(chips[i])),
              ),
              const SizedBox(width: 9),
              if (i + 1 < chips.length)
                Expanded(
                  child: _buildChip(
                    chips[i + 1],
                    _getChipIcon(chips[i + 1]),
                  ),
                )
              else
                const Spacer(),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildChip(String label, IconData icon) {
    return Container(
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: OnboardingTheme.veryLightBg,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(
          color: OnboardingTheme.border,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: OnboardingTheme.primaryBlue),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: r.getFontSize(11),
                fontWeight: FontWeight.w600,
                color: OnboardingTheme.darkHeading,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getChipIcon(String label) {
    switch (label) {
      case 'Project Management':
        return Icons.business_rounded;
      case 'Task Assignment':
        return Icons.checklist_rounded;
      case 'Material Ordering':
        return Icons.local_shipping_rounded;
      case 'Order Verification':
        return Icons.verified_rounded;
      case 'Inventory Tracking':
        return Icons.inventory_2_rounded;
      case 'Staff Management':
        return Icons.groups_rounded;
      default:
        return Icons.check_circle_outline_rounded;
    }
  }
}
