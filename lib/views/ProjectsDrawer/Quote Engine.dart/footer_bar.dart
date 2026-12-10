// import 'package:flutter/material.dart';
// import 'package:vertical_living/theme/app_colors.dart';

// /// Sticky bottom bar: Transport Cost | Global Profit Margin | Save Quote (Image 6)
// class FooterBar extends StatelessWidget {
//   final double globalTransportation;
//   final double globalProfitPercent;
//   final bool saving;
//   final double grandTotal;
//   final ValueChanged<double> onTransportChanged;
//   final ValueChanged<double> onProfitChanged;
//   final VoidCallback onSave;

//   const FooterBar({
//     super.key,
//     required this.globalTransportation,
//     required this.globalProfitPercent,
//     required this.saving,
//     required this.grandTotal,
//     required this.onTransportChanged,
//     required this.onProfitChanged,
//     required this.onSave,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       decoration: const BoxDecoration(
//         color: Colors.white,
//         border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
//         boxShadow: [
//           BoxShadow(
//             color: Color(0x0A000000),
//             blurRadius: 8,
//             offset: Offset(0, -2),
//           ),
//         ],
//       ),
//       padding: EdgeInsets.fromLTRB(
//         16,
//         12,
//         16,
//         MediaQuery.of(context).padding.bottom + 12,
//       ),
//       child: Row(
//         children: [
//           // Transport Cost
//           Expanded(
//             child: _FooterField(
//               label: 'TRANSPORT COST',
//               labelColor: AppColors.accentBlue,
//               prefix: '₹',
//               value: globalTransportation,
//               onChanged: onTransportChanged,
//             ),
//           ),
//           Container(
//             width: 1,
//             height: 36,
//             color: const Color(0xFFE2E8F0),
//             margin: const EdgeInsets.symmetric(horizontal: 12),
//           ),
//           // Global Profit
//           Expanded(
//             child: _FooterField(
//               label: 'GLOBAL PROFIT MARGIN',
//               labelColor: const Color(0xFF16A34A),
//               suffix: '%',
//               value: globalProfitPercent,
//               onChanged: onProfitChanged,
//             ),
//           ),
//           const SizedBox(width: 16),
//           // Save button
//           ElevatedButton(
//             onPressed: saving ? null : onSave,
//             style: ElevatedButton.styleFrom(
//               backgroundColor: AppColors.accentBlue,
//               padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               elevation: 0,
//             ),
//             child: saving
//                 ? const SizedBox(
//                     width: 16,
//                     height: 16,
//                     child: CircularProgressIndicator(
//                       color: Colors.white,
//                       strokeWidth: 2,
//                     ),
//                   )
//                 : const Text(
//                     'Save Quote',
//                     style: TextStyle(
//                       color: Colors.white,
//                       fontWeight: FontWeight.w700,
//                       fontSize: 14,
//                     ),
//                   ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _FooterField extends StatelessWidget {
//   final String label;
//   final Color labelColor;
//   final String? prefix;
//   final String? suffix;
//   final double value;
//   final ValueChanged<double> onChanged;

//   const _FooterField({
//     required this.label,
//     required this.labelColor,
//     this.prefix,
//     this.suffix,
//     required this.value,
//     required this.onChanged,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         Text(
//           label,
//           style: TextStyle(
//             fontSize: 8,
//             fontWeight: FontWeight.w800,
//             color: labelColor,
//             letterSpacing: 0.8,
//           ),
//         ),
//         const SizedBox(height: 3),
//         Row(
//           children: [
//             if (prefix != null)
//               Text(
//                 prefix!,
//                 style: const TextStyle(
//                   color: AppColors.textMuted,
//                   fontSize: 14,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//             Expanded(
//               child: TextFormField(
//                 initialValue: value == 0 ? '' : value.toStringAsFixed(0),
//                 keyboardType: TextInputType.number,
//                 style: const TextStyle(
//                   fontSize: 16,
//                   fontWeight: FontWeight.w700,
//                   color: AppColors.textPrimary,
//                 ),
//                 decoration: const InputDecoration(
//                   isDense: true,
//                   border: InputBorder.none,
//                   contentPadding: EdgeInsets.zero,
//                   hintText: '0',
//                   hintStyle: TextStyle(color: AppColors.textMuted),
//                 ),
//                 onChanged: (v) => onChanged(double.tryParse(v) ?? 0),
//               ),
//             ),
//             if (suffix != null)
//               Text(
//                 suffix!,
//                 style: const TextStyle(
//                   color: AppColors.textMuted,
//                   fontSize: 14,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//           ],
//         ),
//       ],
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:vertical_living/theme/app_colors.dart';

/// Sticky bottom bar: Transport Cost | Global Profit Margin | Save Quote (Image 6)
class FooterBar extends StatelessWidget {
  final double globalTransportation;
  final double globalProfitPercent;
  final bool saving;
  final double grandTotal;
  final ValueChanged<double> onTransportChanged;
  final ValueChanged<double> onProfitChanged;
  final VoidCallback onSave;

  const FooterBar({
    super.key,
    required this.globalTransportation,
    required this.globalProfitPercent,
    required this.saving,
    required this.grandTotal,
    required this.onTransportChanged,
    required this.onProfitChanged,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        border: const Border(top: BorderSide(color: AppColors.bgItem)),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      padding: EdgeInsets.fromLTRB(
        12,
        12,
        12,
        MediaQuery.of(context).padding.bottom + 12,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Stack fields vertically on very narrow screens to avoid overflow.
          final isNarrow = constraints.maxWidth < 320;
          final fields = Row(
            children: [
              Expanded(
                child: _FooterField(
                  label: 'TRANSPORT',
                  prefix: '₹',
                  value: globalTransportation,
                  onChanged: onTransportChanged,
                ),
              ),
              Container(
                width: 1,
                height: 32,
                color: AppColors.bgItem,
                margin: const EdgeInsets.symmetric(horizontal: 10),
              ),
              Expanded(
                child: _FooterField(
                  label: 'PROFIT MARGIN',
                  suffix: '%',
                  value: globalProfitPercent,
                  onChanged: onProfitChanged,
                ),
              ),
            ],
          );

          final saveButton = ElevatedButton(
            onPressed: saving ? null : onSave,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accentBlue,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: saving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Text(
                    'Save Quote',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
          );

          if (isNarrow) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [fields, const SizedBox(height: 10), saveButton],
            );
          }

          return Row(
            children: [
              Expanded(child: fields),
              const SizedBox(width: 12),
              saveButton,
            ],
          );
        },
      ),
    );
  }
}

class _FooterField extends StatelessWidget {
  final String label;
  final String? prefix;
  final String? suffix;
  final double value;
  final ValueChanged<double> onChanged;

  const _FooterField({
    required this.label,
    this.prefix,
    this.suffix,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 9,
            fontWeight: FontWeight.w700,
            color: AppColors.textMuted,
            letterSpacing: 0.4,
          ),
        ),
        const SizedBox(height: 3),
        Row(
          children: [
            if (prefix != null)
              Text(
                prefix!,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  color: AppColors.textMuted,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            Expanded(
              child: TextFormField(
                initialValue: value == 0 ? '' : value.toStringAsFixed(0),
                keyboardType: TextInputType.number,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
                decoration: const InputDecoration(
                  isDense: true,
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                  hintText: '0',
                  hintStyle: TextStyle(
                    fontFamily: 'Poppins',
                    color: AppColors.textMuted,
                  ),
                ),
                onChanged: (v) => onChanged(double.tryParse(v) ?? 0),
              ),
            ),
            if (suffix != null)
              Text(
                suffix!,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  color: AppColors.textMuted,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
