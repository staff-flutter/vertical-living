// import 'package:flutter/material.dart';

// /// Top stepper bar shown on steps 1–4 + Quote
// /// Steps: 1, 2, 3, 4, Quote
// class QuoteStepperHeader extends StatelessWidget {
//   final Map<String, dynamic> quote;
//   final int currentStep; // 1-based (1..5, where 5 = Quote preview)
//   final VoidCallback onBack;
//   final VoidCallback? onRename;

//   const QuoteStepperHeader({
//     super.key,
//     required this.quote,
//     required this.currentStep,
//     required this.onBack,
//     this.onRename,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final quoteName = quote['mainQuoteName'] ?? 'QUOTE';
//     final quoteNo = quote['quoteNo'] ?? '';
//     final bhk = quote['bhk'] ?? '';

//     return Container(
//       color: Colors.white,
//       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
//       child: Row(
//         children: [
//           // back arrow
//           IconButton(
//             onPressed: onBack,
//             icon: const Icon(Icons.arrow_back, size: 20),
//             color: const Color(0xFF343D49),
//             padding: EdgeInsets.zero,
//             constraints: const BoxConstraints(),
//           ),
//           const SizedBox(width: 12),
//           // quote title
//           Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Row(
//                 children: [
//                   Text(
//                     quoteName.toUpperCase(),
//                     style: const TextStyle(
//                       fontSize: 15,
//                       fontWeight: FontWeight.w700,
//                       color: Color(0xFF343D49),
//                     ),
//                   ),
//                   if (onRename != null) ...[
//                     const SizedBox(width: 6),
//                     GestureDetector(
//                       onTap: onRename,
//                       child: const Icon(
//                         Icons.edit_outlined,
//                         size: 15,
//                         color: Color(0xFF64748B),
//                       ),
//                     ),
//                   ],
//                 ],
//               ),
//               Text(
//                 [
//                   if (quoteNo.isNotEmpty) quoteNo,
//                   if (bhk.isNotEmpty) bhk,
//                 ].join(' • '),
//                 style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
//               ),
//             ],
//           ),
//           const Spacer(),
//           // step indicators
//           _StepIndicators(currentStep: currentStep),
//         ],
//       ),
//     );
//   }
// }

// class _StepIndicators extends StatelessWidget {
//   final int currentStep;
//   const _StepIndicators({required this.currentStep});

//   static const _labels = ['1', '2', '3', '4', 'Quote'];

//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       children: List.generate(_labels.length * 2 - 1, (i) {
//         if (i.isOdd) {
//           // connector line
//           final leftStep = i ~/ 2 + 1;
//           final completed = currentStep > leftStep;
//           return Container(
//             width: 28,
//             height: 2,
//             color: completed
//                 ? const Color(0xFF5B89FF)
//                 : const Color(0xFFE2E8F0),
//           );
//         }
//         final step = i ~/ 2 + 1;
//         final isActive = step == currentStep;
//         final isDone = step < currentStep;
//         return _StepCircle(
//           label: _labels[i ~/ 2],
//           isActive: isActive,
//           isDone: isDone,
//         );
//       }),
//     );
//   }
// }

// class _StepCircle extends StatelessWidget {
//   final String label;
//   final bool isActive;
//   final bool isDone;
//   const _StepCircle({
//     required this.label,
//     required this.isActive,
//     required this.isDone,
//   });

//   @override
//   Widget build(BuildContext context) {
//     Color bg;
//     Color fg;
//     BoxBorder? border;

//     if (isActive) {
//       bg = const Color(0xFF5B89FF);
//       fg = Colors.white;
//       border = null;
//     } else if (isDone) {
//       bg = const Color(0xFF5B89FF);
//       fg = Colors.white;
//       border = null;
//     } else {
//       bg = Colors.white;
//       fg = const Color(0xFF94A3B8);
//       border = Border.all(color: const Color(0xFFE2E8F0), width: 1.5);
//     }

//     return Container(
//       width: 32,
//       height: 32,
//       decoration: BoxDecoration(
//         color: bg,
//         shape: BoxShape.circle,
//         border: border,
//       ),
//       alignment: Alignment.center,
//       child: Text(
//         label,
//         style: TextStyle(
//           fontSize: label == 'Quote' ? 9 : 13,
//           fontWeight: FontWeight.w700,
//           color: fg,
//         ),
//       ),
//     );
//   }
// }
// import 'package:flutter/material.dart';
// import 'package:vertical_living/theme/app_colors.dart';

// class QuoteStepperHeader extends StatelessWidget {
//   final Map<String, dynamic> quote;
//   final int currentStep; // 1-based (1..5, where 5 = Quote preview)
//   final VoidCallback onBack;
//   final VoidCallback? onRename;

//   const QuoteStepperHeader({
//     super.key,
//     required this.quote,
//     required this.currentStep,
//     required this.onBack,
//     this.onRename,
//   });

//   static const _labels = ['Details', 'Rooms', 'Items', 'Pricing'];

//   @override
//   Widget build(BuildContext context) {
//     final quoteName = quote['mainQuoteName'] ?? 'Quote';
//     final quoteNo = quote['quoteNo'] ?? '';
//     final bhk = quote['bhk'] ?? '';
//     final subtitle = [
//       if (quoteNo.isNotEmpty) quoteNo,
//       if (bhk.isNotEmpty) bhk,
//     ].join('  •  ');

//     return Container(
//       decoration: BoxDecoration(
//         color: AppColors.bgSurface,
//         border: Border(
//           bottom: BorderSide(
//             color: AppColors.textMuted.withOpacity(0.2),
//             width: 1,
//           ),
//         ),
//       ),
//       child: SafeArea(
//         bottom: false,
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // ── title row ─────────────────────────────────
//             Padding(
//               padding: const EdgeInsets.fromLTRB(6, 8, 16, 8),
//               child: Row(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   IconButton(
//                     onPressed: onBack,
//                     icon: const Icon(Icons.arrow_back, size: 20),
//                     color: AppColors.textPrimary,
//                     padding: EdgeInsets.zero,
//                     constraints: const BoxConstraints(
//                       minWidth: 36,
//                       minHeight: 36,
//                     ),
//                   ),
//                   const SizedBox(width: 6),
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         Row(
//                           crossAxisAlignment: CrossAxisAlignment.center,
//                           children: [
//                             Flexible(
//                               child: Text(
//                                 quoteName,
//                                 overflow: TextOverflow.ellipsis,
//                                 maxLines: 1,
//                                 style: const TextStyle(
//                                   fontSize: 16,
//                                   fontWeight: FontWeight.w600,
//                                   color: AppColors.textPrimary,
//                                   height: 1.1,
//                                 ),
//                               ),
//                             ),
//                             if (onRename != null) ...[
//                               const SizedBox(width: 6),
//                               GestureDetector(
//                                 onTap: onRename,
//                                 child: const Padding(
//                                   padding: EdgeInsets.symmetric(vertical: 2),
//                                   child: Icon(
//                                     Icons.edit_outlined,
//                                     size: 14,
//                                     color: AppColors.textMuted,
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ],
//                         ),
//                         if (subtitle.isNotEmpty) ...[
//                           const SizedBox(height: 2),
//                           Text(
//                             subtitle,
//                             overflow: TextOverflow.ellipsis,
//                             maxLines: 1,
//                             style: const TextStyle(
//                               fontSize: 12,
//                               color: AppColors.textSecond,
//                               height: 1.1,
//                             ),
//                           ),
//                         ],
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),

//             // ── inline step track ─────────────────────────
//             Padding(
//               padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
//               child: _StepTrack(currentStep: currentStep, labels: _labels),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class _StepTrack extends StatelessWidget {
//   final int currentStep;
//   final List<String> labels;
//   const _StepTrack({required this.currentStep, required this.labels});

//   // labels.length normal steps + 1 trailing "Quote" pill step.
//   @override
//   Widget build(BuildContext context) {
//     final totalSteps = labels.length + 1; // + Quote preview
//     return Row(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: List.generate(totalSteps * 2 - 1, (i) {
//         if (i.isOdd) {
//           final leftStep = i ~/ 2 + 1;
//           final connectorDone = currentStep > leftStep;
//           return Expanded(
//             child: Padding(
//               padding: const EdgeInsets.only(bottom: 17),
//               child: Container(
//                 height: 1,
//                 color: connectorDone
//                     ? AppColors.textPrimary
//                     : AppColors.textMuted.withOpacity(0.3),
//               ),
//             ),
//           );
//         }
//         final step = i ~/ 2 + 1;
//         final isQuotePill = step == totalSteps;
//         final isActive = step == currentStep;
//         final isDone = step < currentStep;
//         return _StepNode(
//           label: isQuotePill ? 'Quote' : labels[step - 1],
//           isActive: isActive,
//           isDone: isDone,
//           isPill: isQuotePill,
//         );
//       }),
//     );
//   }
// }

// class _StepNode extends StatelessWidget {
//   final String label;
//   final bool isActive;
//   final bool isDone;
//   final bool isPill;

//   const _StepNode({
//     required this.label,
//     required this.isActive,
//     required this.isDone,
//     required this.isPill,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final filled = isActive || isDone;

//     Widget marker;
//     if (isPill) {
//       marker = Container(
//         height: 22,
//         padding: const EdgeInsets.symmetric(horizontal: 8),
//         decoration: BoxDecoration(
//           color: filled ? AppColors.textPrimary : AppColors.bgSurface,
//           borderRadius: BorderRadius.circular(11),
//           border: filled
//               ? null
//               : Border.all(color: AppColors.textMuted.withOpacity(0.3)),
//         ),
//         alignment: Alignment.center,
//         child: Text(
//           label,
//           style: TextStyle(
//             fontSize: 10,
//             fontWeight: FontWeight.w600,
//             color: filled ? Colors.white : AppColors.textMuted,
//           ),
//         ),
//       );
//     } else {
//       marker = Container(
//         width: 22,
//         height: 22,
//         decoration: BoxDecoration(
//           shape: BoxShape.circle,
//           color: isDone ? AppColors.textPrimary : AppColors.bgSurface,
//           border: isDone
//               ? null
//               : Border.all(
//                   color: isActive
//                       ? AppColors.textPrimary
//                       : AppColors.textMuted.withOpacity(0.3),
//                   width: isActive ? 1.5 : 1,
//                 ),
//         ),
//         alignment: Alignment.center,
//         child: isDone
//             ? const Icon(Icons.check, size: 13, color: Colors.white)
//             : Text(
//                 '${_indexOfStep(label)}',
//                 style: TextStyle(
//                   fontSize: 11,
//                   fontWeight: FontWeight.w600,
//                   color: isActive ? AppColors.textPrimary : AppColors.textMuted,
//                 ),
//               ),
//       );
//     }

//     return Column(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         marker,
//         const SizedBox(height: 4),
//         Text(
//           label,
//           style: TextStyle(
//             fontSize: 11,
//             fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
//             color: isActive || isDone
//                 ? AppColors.textPrimary
//                 : AppColors.textMuted,
//           ),
//         ),
//       ],
//     );
//   }

//   // Cheap lookup so the circle shows the right ordinal without
//   // threading an extra index prop through.
//   static int _indexOfStep(String label) {
//     const order = ['Details', 'Rooms', 'Items', 'Pricing'];
//     final idx = order.indexOf(label);
//     return idx == -1 ? 1 : idx + 1;
//   }
// }
import 'package:flutter/material.dart';
import 'package:vertical_living/theme/app_colors.dart';

class QuoteStepperHeader extends StatelessWidget {
  final Map<String, dynamic> quote;
  final int currentStep; // 1-based (1..5, where 5 = Quote preview)
  final VoidCallback onBack;
  final VoidCallback? onRename;

  /// Called with the 1-based step number that was tapped
  /// (1..labels.length for the named steps, labels.length+1 for
  /// the trailing "Quote" pill). Wire this up to your navigation
  /// logic in the parent — e.g. only allow jumping to steps that
  /// are <= currentStep, or allow any step, depending on your rules.
  final ValueChanged<int>? onStepTap;

  const QuoteStepperHeader({
    super.key,
    required this.quote,
    required this.currentStep,
    required this.onBack,
    this.onRename,
    this.onStepTap,
  });

  static const _labels = ['Details', 'Rooms', 'Items', 'Pricing'];

  @override
  Widget build(BuildContext context) {
    final quoteName = quote['mainQuoteName'] ?? 'Quote';
    final quoteNo = quote['quoteNo'] ?? '';
    final bhk = quote['bhk'] ?? '';
    final subtitle = [
      if (quoteNo.isNotEmpty) quoteNo,
      if (bhk.isNotEmpty) bhk,
    ].join('  •  ');

    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        border: Border(
          bottom: BorderSide(
            color: AppColors.textMuted.withOpacity(0.2),
            width: 1,
          ),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── title row ─────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 8, 16, 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton(
                    onPressed: onBack,
                    icon: const Icon(Icons.arrow_back, size: 20),
                    color: AppColors.textPrimary,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 36,
                      minHeight: 36,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: onRename,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Flexible(
                                child: Text(
                                  quoteName,
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                    height: 1.1,
                                  ),
                                ),
                              ),
                              if (onRename != null) ...[
                                const SizedBox(width: 6),
                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 2),
                                  child: Icon(
                                    Icons.edit_outlined,
                                    size: 14,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (subtitle.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecond,
                              height: 1.1,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ── inline step track ─────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
              child: _StepTrack(
                currentStep: currentStep,
                labels: _labels,
                onStepTap: onStepTap,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepTrack extends StatelessWidget {
  final int currentStep;
  final List<String> labels;
  final ValueChanged<int>? onStepTap;

  const _StepTrack({
    required this.currentStep,
    required this.labels,
    this.onStepTap,
  });

  // labels.length normal steps + 1 trailing "Quote" pill step.
  @override
  Widget build(BuildContext context) {
    final totalSteps = labels.length + 1; // + Quote preview
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List.generate(totalSteps * 2 - 1, (i) {
        if (i.isOdd) {
          final leftStep = i ~/ 2 + 1;
          final connectorDone = currentStep > leftStep;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 17),
              child: Container(
                height: 1,
                color: connectorDone
                    ? AppColors.textPrimary
                    : AppColors.textMuted.withOpacity(0.3),
              ),
            ),
          );
        }
        final step = i ~/ 2 + 1;
        final isQuotePill = step == totalSteps;
        final isActive = step == currentStep;
        final isDone = step < currentStep;
        return _StepNode(
          label: isQuotePill ? 'Quote' : labels[step - 1],
          isActive: isActive,
          isDone: isDone,
          isPill: isQuotePill,
          onTap: onStepTap == null ? null : () => onStepTap!(step),
        );
      }),
    );
  }
}

class _StepNode extends StatelessWidget {
  final String label;
  final bool isActive;
  final bool isDone;
  final bool isPill;
  final VoidCallback? onTap;

  const _StepNode({
    required this.label,
    required this.isActive,
    required this.isDone,
    required this.isPill,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final filled = isActive || isDone;

    Widget marker;
    if (isPill) {
      marker = Container(
        height: 22,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: filled ? AppColors.textPrimary : AppColors.bgSurface,
          borderRadius: BorderRadius.circular(11),
          border: filled
              ? null
              : Border.all(color: AppColors.textMuted.withOpacity(0.3)),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: filled ? Colors.white : AppColors.textMuted,
          ),
        ),
      );
    } else {
      marker = Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isDone ? AppColors.textPrimary : AppColors.bgSurface,
          border: isDone
              ? null
              : Border.all(
                  color: isActive
                      ? AppColors.textPrimary
                      : AppColors.textMuted.withOpacity(0.3),
                  width: isActive ? 1.5 : 1,
                ),
        ),
        alignment: Alignment.center,
        child: isDone
            ? const Icon(Icons.check, size: 13, color: Colors.white)
            : Text(
                '${_indexOfStep(label)}',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: isActive ? AppColors.textPrimary : AppColors.textMuted,
                ),
              ),
      );
    }

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        marker,
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
            color: isActive || isDone
                ? AppColors.textPrimary
                : AppColors.textMuted,
          ),
        ),
      ],
    );

    if (onTap == null) return content;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      // Slightly larger than the visible marker so it's easy to tap.
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 4),
        child: content,
      ),
    );
  }

  // Cheap lookup so the circle shows the right ordinal without
  // threading an extra index prop through.
  static int _indexOfStep(String label) {
    const order = ['Details', 'Rooms', 'Items', 'Pricing'];
    final idx = order.indexOf(label);
    return idx == -1 ? 1 : idx + 1;
  }
}
