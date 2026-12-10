// import 'package:flutter/material.dart';
// import 'package:vertical_living/models/EB%20MODELS/tarriffmodel.dart';
// import '../../../theme/app_colors.dart';

// /// Shows the Add/Edit Tariff form as a bottom sheet.
// /// Pass [existing] to pre-fill for edit mode; leave null for "Add New Tariff".
// ///
// /// Returns the submitted request body (Map) via the sheet's Future, or null
// /// if the user cancelled. The caller is responsible for calling the create/
// /// update service method and refreshing the list.
// Future<Map<String, dynamic>?> showTariffFormSheet(
//   BuildContext context, {
//   TariffModel? existing,
// }) {
//   return showModalBottomSheet<Map<String, dynamic>>(
//     context: context,
//     isScrollControlled: true,
//     backgroundColor: Colors.transparent,
//     builder: (_) => _TariffFormSheet(existing: existing),
//   );
// }

// class _SlabRow {
//   final TextEditingController uptoCtrl;
//   final TextEditingController rateCtrl;

//   _SlabRow({String? upto, String? rate})
//     : uptoCtrl = TextEditingController(text: upto ?? ''),
//       rateCtrl = TextEditingController(text: rate ?? '');

//   void dispose() {
//     uptoCtrl.dispose();
//     rateCtrl.dispose();
//   }
// }

// class _TariffFormSheet extends StatefulWidget {
//   final TariffModel? existing;

//   const _TariffFormSheet({this.existing});

//   @override
//   State<_TariffFormSheet> createState() => _TariffFormSheetState();
// }

// class _TariffFormSheetState extends State<_TariffFormSheet> {
//   final _formKey = GlobalKey<FormState>();

//   late final TextEditingController _nameCtrl;
//   late final TextEditingController _fixedChargeCtrl;

//   bool _isTelescopic = false;
//   bool _isActive = true;
//   bool _submitting = false;
//   String? _slabError;

//   final List<_SlabRow> _slabRows = [];

//   bool get _isEdit => widget.existing != null;

//   @override
//   void initState() {
//     super.initState();
//     final e = widget.existing;
//     _nameCtrl = TextEditingController(text: e?.tariffName ?? '');
//     _fixedChargeCtrl = TextEditingController(
//       text: e?.fixedChargePerKw != null
//           ? e!.fixedChargePerKw.toStringAsFixed(2)
//           : '',
//     );
//     _isTelescopic = e?.isTelescopic ?? false;
//     _isActive = e?.isActive ?? true;

//     if (e != null && e.slabs.isNotEmpty) {
//       for (final slab in e.slabs) {
//         _slabRows.add(
//           _SlabRow(
//             upto: slab.upto?.toStringAsFixed(0),
//             rate: slab.ratePerUnit.toStringAsFixed(2),
//           ),
//         );
//       }
//     } else {
//       _slabRows.add(_SlabRow());
//     }
//   }

//   @override
//   void dispose() {
//     _nameCtrl.dispose();
//     _fixedChargeCtrl.dispose();
//     for (final row in _slabRows) {
//       row.dispose();
//     }
//     super.dispose();
//   }

//   void _addSlabRow() {
//     setState(() => _slabRows.add(_SlabRow()));
//   }

//   void _removeSlabRow(int index) {
//     if (_slabRows.length <= 1) return;
//     setState(() {
//       _slabRows[index].dispose();
//       _slabRows.removeAt(index);
//     });
//   }

//   /// Validates slabs: every row needs a rate; only the LAST row may leave
//   /// "upto" blank (open-ended slab). Returns null if valid, else an error.
//   String? _validateSlabs() {
//     for (int i = 0; i < _slabRows.length; i++) {
//       final row = _slabRows[i];
//       if (row.rateCtrl.text.trim().isEmpty ||
//           double.tryParse(row.rateCtrl.text.trim()) == null) {
//         return 'Enter a valid rate for slab ${i + 1}';
//       }
//       final isLast = i == _slabRows.length - 1;
//       final uptoText = row.uptoCtrl.text.trim();
//       if (uptoText.isEmpty && !isLast) {
//         return 'Only the last slab can be left open-ended (blank "Upto")';
//       }
//       if (uptoText.isNotEmpty && double.tryParse(uptoText) == null) {
//         return 'Enter a valid "Upto" value for slab ${i + 1}';
//       }
//     }
//     return null;
//   }

//   void _submit() {
//     if (!_formKey.currentState!.validate()) return;
//     final slabError = _validateSlabs();
//     setState(() => _slabError = slabError);
//     if (slabError != null) return;

//     setState(() => _submitting = true);

//     final slabs = _slabRows.map((row) {
//       final uptoText = row.uptoCtrl.text.trim();
//       return {
//         'upto': uptoText.isEmpty ? null : double.tryParse(uptoText),
//         'ratePerUnit': double.tryParse(row.rateCtrl.text.trim()) ?? 0,
//       };
//     }).toList();

//     final body = <String, dynamic>{
//       'tariffName': _nameCtrl.text.trim(),
//       'fixedChargePerKw': double.tryParse(_fixedChargeCtrl.text.trim()) ?? 0,
//       'slabs': slabs,
//       'isTelescopic': _isTelescopic,
//       'isActive': _isActive,
//     };

//     Navigator.of(context).pop(body);
//   }

//   @override
//   Widget build(BuildContext context) {
//     final mediaQuery = MediaQuery.of(context);

//     return Padding(
//       padding: EdgeInsets.only(bottom: mediaQuery.viewInsets.bottom),
//       child: DraggableScrollableSheet(
//         initialChildSize: 0.9,
//         minChildSize: 0.5,
//         maxChildSize: 0.95,
//         expand: false,
//         builder: (context, scrollController) {
//           return Container(
//             decoration: const BoxDecoration(
//               color: AppColors.bgSurface,
//               borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//             ),
//             child: Column(
//               children: [
//                 const SizedBox(height: 10),
//                 Container(
//                   width: 40,
//                   height: 4,
//                   decoration: BoxDecoration(
//                     color: AppColors.bgItem,
//                     borderRadius: BorderRadius.circular(4),
//                   ),
//                 ),
//                 Padding(
//                   padding: const EdgeInsets.fromLTRB(20, 14, 12, 0),
//                   child: Row(
//                     children: [
//                       Expanded(
//                         child: Text(
//                           _isEdit ? 'Edit Tariff' : 'Add New Tariff',
//                           style: const TextStyle(
//                             fontSize: 18,
//                             fontWeight: FontWeight.w700,
//                             color: AppColors.textPrimary,
//                           ),
//                         ),
//                       ),
//                       IconButton(
//                         icon: const Icon(
//                           Icons.close,
//                           color: AppColors.textMuted,
//                         ),
//                         onPressed: () => Navigator.of(context).pop(),
//                       ),
//                     ],
//                   ),
//                 ),
//                 const Divider(height: 1, color: AppColors.bgItem),
//                 Expanded(
//                   child: Form(
//                     key: _formKey,
//                     child: ListView(
//                       controller: scrollController,
//                       padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
//                       children: [
//                         _sectionCard(
//                           icon: Icons.info_outline,
//                           title: 'Basic Details',
//                           children: [
//                             _label('Tariff Name *'),
//                             _textField(
//                               _nameCtrl,
//                               hint: 'e.g. Industrial',
//                               required: true,
//                             ),
//                             const SizedBox(height: 14),
//                             _label('Fixed Charge per kW *'),
//                             _textField(
//                               _fixedChargeCtrl,
//                               keyboardType:
//                                   const TextInputType.numberWithOptions(
//                                     decimal: true,
//                                   ),
//                               required: true,
//                             ),
//                             const SizedBox(height: 10),
//                             Row(
//                               children: [
//                                 Switch(
//                                   value: _isTelescopic,
//                                   activeColor: AppColors.accentBlue,
//                                   onChanged: (v) =>
//                                       setState(() => _isTelescopic = v),
//                                 ),
//                                 const Expanded(
//                                   child: Text(
//                                     'Telescopic Slab Calculation',
//                                     style: TextStyle(
//                                       color: AppColors.textPrimary,
//                                       fontSize: 13,
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                             if (_isEdit)
//                               Row(
//                                 children: [
//                                   Switch(
//                                     value: _isActive,
//                                     activeColor: AppColors.accentBlue,
//                                     onChanged: (v) =>
//                                         setState(() => _isActive = v),
//                                   ),
//                                   const Text(
//                                     'Active Status',
//                                     style: TextStyle(
//                                       color: AppColors.textPrimary,
//                                       fontSize: 13,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                           ],
//                         ),
//                         const SizedBox(height: 16),
//                         _sectionCard(
//                           icon: Icons.stacked_line_chart_outlined,
//                           title: 'Slabs',
//                           children: [
//                             Text(
//                               'Only the last slab can be left open-ended '
//                               '(blank "Upto" means "and above").',
//                               style: TextStyle(
//                                 fontSize: 11,
//                                 color: AppColors.textMuted,
//                               ),
//                             ),
//                             const SizedBox(height: 12),
//                             ...List.generate(
//                               _slabRows.length,
//                               (i) => _slabRowWidget(i),
//                             ),
//                             const SizedBox(height: 4),
//                             OutlinedButton.icon(
//                               onPressed: _addSlabRow,
//                               icon: const Icon(
//                                 Icons.add,
//                                 size: 16,
//                                 color: AppColors.accentBlue,
//                               ),
//                               label: const Text(
//                                 'Add Slab',
//                                 style: TextStyle(
//                                   color: AppColors.accentBlue,
//                                   fontSize: 13,
//                                 ),
//                               ),
//                               style: OutlinedButton.styleFrom(
//                                 side: const BorderSide(
//                                   color: AppColors.accentBlue,
//                                 ),
//                                 shape: RoundedRectangleBorder(
//                                   borderRadius: BorderRadius.circular(8),
//                                 ),
//                               ),
//                             ),
//                             if (_slabError != null) ...[
//                               const SizedBox(height: 8),
//                               Text(
//                                 _slabError!,
//                                 style: const TextStyle(
//                                   color: AppColors.destructiveRed,
//                                   fontSize: 12,
//                                 ),
//                               ),
//                             ],
//                           ],
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//                 Container(
//                   padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
//                   decoration: const BoxDecoration(
//                     border: Border(top: BorderSide(color: AppColors.bgItem)),
//                   ),
//                   child: Row(
//                     children: [
//                       Expanded(
//                         child: OutlinedButton(
//                           onPressed: () => Navigator.of(context).pop(),
//                           style: OutlinedButton.styleFrom(
//                             padding: const EdgeInsets.symmetric(vertical: 14),
//                             side: const BorderSide(color: AppColors.bgItem),
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(10),
//                             ),
//                           ),
//                           child: const Text(
//                             'Cancel',
//                             style: TextStyle(color: AppColors.textSecond),
//                           ),
//                         ),
//                       ),
//                       const SizedBox(width: 12),
//                       Expanded(
//                         child: DecoratedBox(
//                           decoration: BoxDecoration(
//                             gradient: AppColors.gradient,
//                             borderRadius: BorderRadius.circular(10),
//                           ),
//                           child: ElevatedButton(
//                             onPressed: _submitting ? null : _submit,
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor: Colors.transparent,
//                               shadowColor: Colors.transparent,
//                               padding: const EdgeInsets.symmetric(vertical: 14),
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(10),
//                               ),
//                             ),
//                             child: const Text(
//                               'Save Changes',
//                               style: TextStyle(
//                                 color: Colors.white,
//                                 fontWeight: FontWeight.w600,
//                               ),
//                             ),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           );
//         },
//       ),
//     );
//   }

//   Widget _slabRowWidget(int index) {
//     final row = _slabRows[index];
//     final isLast = index == _slabRows.length - 1;
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 10),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.center,
//         children: [
//           Expanded(
//             child: TextFormField(
//               controller: row.uptoCtrl,
//               keyboardType: const TextInputType.numberWithOptions(
//                 decimal: true,
//               ),
//               style: const TextStyle(fontSize: 13),
//               decoration: InputDecoration(
//                 isDense: true,
//                 labelText: isLast ? 'Upto (blank = open)' : 'Upto',
//                 labelStyle: const TextStyle(
//                   fontSize: 11,
//                   color: AppColors.textMuted,
//                 ),
//                 contentPadding: const EdgeInsets.symmetric(
//                   horizontal: 10,
//                   vertical: 10,
//                 ),
//                 filled: true,
//                 fillColor: AppColors.bgSurface,
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(8),
//                   borderSide: const BorderSide(color: AppColors.bgItem),
//                 ),
//               ),
//             ),
//           ),
//           const SizedBox(width: 8),
//           Expanded(
//             child: TextFormField(
//               controller: row.rateCtrl,
//               keyboardType: const TextInputType.numberWithOptions(
//                 decimal: true,
//               ),
//               style: const TextStyle(fontSize: 13),
//               decoration: InputDecoration(
//                 isDense: true,
//                 labelText: 'Rate/Unit',
//                 labelStyle: const TextStyle(
//                   fontSize: 11,
//                   color: AppColors.textMuted,
//                 ),
//                 contentPadding: const EdgeInsets.symmetric(
//                   horizontal: 10,
//                   vertical: 10,
//                 ),
//                 filled: true,
//                 fillColor: AppColors.bgSurface,
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(8),
//                   borderSide: const BorderSide(color: AppColors.bgItem),
//                 ),
//               ),
//             ),
//           ),
//           IconButton(
//             icon: const Icon(
//               Icons.remove_circle_outline,
//               size: 20,
//               color: AppColors.destructiveRed,
//             ),
//             onPressed: _slabRows.length > 1
//                 ? () => _removeSlabRow(index)
//                 : null,
//             constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
//             padding: EdgeInsets.zero,
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _sectionCard({
//     required IconData icon,
//     required String title,
//     required List<Widget> children,
//   }) {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: AppColors.bgCard,
//         borderRadius: BorderRadius.circular(14),
//         border: Border.all(color: AppColors.bgItem),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Row(
//             children: [
//               Icon(icon, size: 16, color: AppColors.accentBlue),
//               const SizedBox(width: 8),
//               Text(
//                 title,
//                 style: const TextStyle(
//                   fontWeight: FontWeight.w600,
//                   fontSize: 14,
//                   color: AppColors.textPrimary,
//                 ),
//               ),
//             ],
//           ),
//           const Divider(height: 20, color: AppColors.bgItem),
//           ...children,
//         ],
//       ),
//     );
//   }

//   Widget _label(String text) => Padding(
//     padding: const EdgeInsets.only(bottom: 6),
//     child: Text(
//       text.toUpperCase(),
//       style: const TextStyle(
//         fontSize: 11,
//         fontWeight: FontWeight.w600,
//         color: AppColors.textMuted,
//         letterSpacing: 0.3,
//       ),
//     ),
//   );

//   Widget _textField(
//     TextEditingController controller, {
//     String? hint,
//     bool required = false,
//     TextInputType? keyboardType,
//   }) {
//     return TextFormField(
//       controller: controller,
//       keyboardType: keyboardType,
//       style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
//       decoration: InputDecoration(
//         isDense: true,
//         hintText: hint,
//         hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 13),
//         contentPadding: const EdgeInsets.symmetric(
//           horizontal: 12,
//           vertical: 12,
//         ),
//         filled: true,
//         fillColor: AppColors.bgSurface,
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(10),
//           borderSide: const BorderSide(color: AppColors.bgItem),
//         ),
//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(10),
//           borderSide: const BorderSide(color: AppColors.bgItem),
//         ),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(10),
//           borderSide: const BorderSide(color: AppColors.accentBlue),
//         ),
//       ),
//       validator: required
//           ? (v) => (v == null || v.trim().isEmpty) ? 'Required' : null
//           : null,
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:vertical_living/models/EB%20MODELS/tarriffmodel.dart';
import '../../../theme/app_colors.dart';

Future<Map<String, dynamic>?> showTariffFormSheet(
  BuildContext context, {
  TariffModel? existing,
}) {
  return showModalBottomSheet<Map<String, dynamic>>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _TariffFormSheet(existing: existing),
  );
}

class _SlabRow {
  final TextEditingController uptoCtrl;
  final TextEditingController rateCtrl;

  _SlabRow({String? upto, String? rate})
    : uptoCtrl = TextEditingController(text: upto ?? ''),
      rateCtrl = TextEditingController(text: rate ?? '');

  void dispose() {
    uptoCtrl.dispose();
    rateCtrl.dispose();
  }
}

class _TariffFormSheet extends StatefulWidget {
  final TariffModel? existing;

  const _TariffFormSheet({this.existing});

  @override
  State<_TariffFormSheet> createState() => _TariffFormSheetState();
}

class _TariffFormSheetState extends State<_TariffFormSheet> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _fixedChargeCtrl;

  bool _isTelescopic = false;
  bool _isActive = true;
  bool _submitting = false;
  String? _slabError;

  final List<_SlabRow> _slabRows = [];

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameCtrl = TextEditingController(text: e?.tariffName ?? '');
    _fixedChargeCtrl = TextEditingController(
      text: e?.fixedChargePerKw != null
          ? e!.fixedChargePerKw.toStringAsFixed(2)
          : '',
    );
    _isTelescopic = e?.isTelescopic ?? false;
    _isActive = e?.isActive ?? true;

    if (e != null && e.slabs.isNotEmpty) {
      for (final slab in e.slabs) {
        _slabRows.add(
          _SlabRow(
            upto: slab.upto?.toStringAsFixed(0),
            rate: slab.ratePerUnit.toStringAsFixed(2),
          ),
        );
      }
    } else {
      _slabRows.add(_SlabRow());
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _fixedChargeCtrl.dispose();
    for (final row in _slabRows) {
      row.dispose();
    }
    super.dispose();
  }

  void _addSlabRow() {
    setState(() => _slabRows.add(_SlabRow()));
  }

  void _removeSlabRow(int index) {
    if (_slabRows.length <= 1) return;
    setState(() {
      _slabRows[index].dispose();
      _slabRows.removeAt(index);
    });
  }

  /// Validates slabs: every row needs a rate; only the LAST row may leave
  /// "upto" blank (open-ended slab). Returns null if valid, else an error.
  String? _validateSlabs() {
    for (int i = 0; i < _slabRows.length; i++) {
      final row = _slabRows[i];
      if (row.rateCtrl.text.trim().isEmpty ||
          double.tryParse(row.rateCtrl.text.trim()) == null) {
        return 'Enter a valid rate for slab ${i + 1}';
      }
      final isLast = i == _slabRows.length - 1;
      final uptoText = row.uptoCtrl.text.trim();
      if (uptoText.isEmpty && !isLast) {
        return 'Only the last slab can be left open-ended (blank "Upto")';
      }
      if (uptoText.isNotEmpty && double.tryParse(uptoText) == null) {
        return 'Enter a valid "Upto" value for slab ${i + 1}';
      }
    }
    return null;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final slabError = _validateSlabs();
    setState(() => _slabError = slabError);
    if (slabError != null) return;

    setState(() => _submitting = true);

    final slabs = _slabRows.map((row) {
      final uptoText = row.uptoCtrl.text.trim();
      return {
        'upto': uptoText.isEmpty ? null : double.tryParse(uptoText),
        'ratePerUnit': double.tryParse(row.rateCtrl.text.trim()) ?? 0,
      };
    }).toList();

    final body = <String, dynamic>{
      'tariffName': _nameCtrl.text.trim(),
      'fixedChargePerKw': double.tryParse(_fixedChargeCtrl.text.trim()) ?? 0,
      'slabs': slabs,
      'isTelescopic': _isTelescopic,
      'isActive': _isActive,
    };

    Navigator.of(context).pop(body);
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);

    return Padding(
      padding: EdgeInsets.only(bottom: mediaQuery.viewInsets.bottom),
      child: DraggableScrollableSheet(
        initialChildSize: 0.9,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) {
          return Container(
            decoration: const BoxDecoration(
              color: AppColors.bgSurface,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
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
                      Expanded(
                        child: Text(
                          _isEdit ? 'Edit Tariff' : 'Add New Tariff',
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.close,
                          color: AppColors.textMuted,
                        ),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: AppColors.bgItem),
                Expanded(
                  child: Form(
                    key: _formKey,
                    child: ListView(
                      controller: scrollController,
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                      children: [
                        _sectionCard(
                          icon: Icons.info_outline,
                          title: 'Basic Details',
                          children: [
                            _label('Tariff Name *'),
                            _textField(
                              _nameCtrl,
                              hint: 'e.g. Industrial',
                              required: true,
                            ),
                            const SizedBox(height: 14),
                            _label('Fixed Charge per kW *'),
                            _textField(
                              _fixedChargeCtrl,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              required: true,
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Switch(
                                  value: _isTelescopic,
                                  activeColor: AppColors.accentBlue,
                                  onChanged: (v) =>
                                      setState(() => _isTelescopic = v),
                                ),
                                const Expanded(
                                  child: Text(
                                    'Telescopic Slab Calculation',
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      color: AppColors.textPrimary,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (_isEdit)
                              Row(
                                children: [
                                  Switch(
                                    value: _isActive,
                                    activeColor: AppColors.accentBlue,
                                    onChanged: (v) =>
                                        setState(() => _isActive = v),
                                  ),
                                  const Text(
                                    'Active Status',
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      color: AppColors.textPrimary,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _sectionCard(
                          icon: Icons.stacked_line_chart_outlined,
                          title: 'Slabs',
                          children: [
                            Text(
                              'Only the last slab can be left open-ended '
                              '(blank "Upto" means "and above").',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 11,
                                color: AppColors.textMuted,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ...List.generate(
                              _slabRows.length,
                              (i) => _slabRowWidget(i),
                            ),
                            const SizedBox(height: 4),
                            OutlinedButton.icon(
                              onPressed: _addSlabRow,
                              icon: const Icon(
                                Icons.add,
                                size: 16,
                                color: AppColors.accentBlue,
                              ),
                              label: const Text(
                                'Add Slab',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  color: AppColors.accentBlue,
                                  fontSize: 13,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(
                                  color: AppColors.accentBlue,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                            if (_slabError != null) ...[
                              const SizedBox(height: 8),
                              Text(
                                _slabError!,
                                style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  color: AppColors.destructiveRed,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: AppColors.bgItem)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            side: const BorderSide(color: AppColors.bgItem),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text(
                            'Cancel',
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
                            onPressed: _submitting ? null : _submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: const Text(
                              'Save Changes',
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
          );
        },
      ),
    );
  }

  Widget _slabRowWidget(int index) {
    final row = _slabRows[index];
    final isLast = index == _slabRows.length - 1;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: TextFormField(
              controller: row.uptoCtrl,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              style: const TextStyle(fontFamily: 'Poppins', fontSize: 13),
              decoration: InputDecoration(
                isDense: true,
                labelText: isLast ? 'Upto (blank = open)' : 'Upto',
                labelStyle: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11,
                  color: AppColors.textMuted,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 10,
                ),
                filled: true,
                fillColor: AppColors.bgSurface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: AppColors.bgItem),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextFormField(
              controller: row.rateCtrl,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              style: const TextStyle(fontFamily: 'Poppins', fontSize: 13),
              decoration: InputDecoration(
                isDense: true,
                labelText: 'Rate/Unit',
                labelStyle: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11,
                  color: AppColors.textMuted,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 10,
                ),
                filled: true,
                fillColor: AppColors.bgSurface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: AppColors.bgItem),
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(
              Icons.remove_circle_outline,
              size: 20,
              color: AppColors.destructiveRed,
            ),
            onPressed: _slabRows.length > 1
                ? () => _removeSlabRow(index)
                : null,
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            padding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }

  Widget _sectionCard({
    required IconData icon,
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.bgItem),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: AppColors.accentBlue),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const Divider(height: 20, color: AppColors.bgItem),
          ...children,
        ],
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

  Widget _textField(
    TextEditingController controller, {
    String? hint,
    bool required = false,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 14,
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        isDense: true,
        hintText: hint,
        hintStyle: const TextStyle(
          fontFamily: 'Poppins',
          color: AppColors.textMuted,
          fontSize: 13,
        ),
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
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.bgItem),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.accentBlue),
        ),
      ),
      validator: required
          ? (v) => (v == null || v.trim().isEmpty) ? 'Required' : null
          : null,
    );
  }
}
