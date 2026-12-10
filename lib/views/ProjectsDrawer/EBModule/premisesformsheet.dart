// import 'package:flutter/material.dart';
// import 'package:vertical_living/models/EB%20MODELS/premisesmodel.dart';
// import 'package:vertical_living/models/EB%20MODELS/tarriffmodel.dart';
// import '../../../theme/app_colors.dart';

// /// Shows the Add/Edit Premises form as a bottom sheet.
// /// Pass [existing] to pre-fill for edit mode; leave null for "Add New Premises".
// ///
// /// Returns the submitted request body (Map) via the sheet's Future, or null
// /// if the user cancelled. The caller is responsible for calling the create/
// /// update service method and refreshing the list.
// Future<Map<String, dynamic>?> showPremisesFormSheet(
//   BuildContext context, {
//   PremisesModel? existing,
//   required List<TariffModel> tariffOptions,
// }) {
//   return showModalBottomSheet<Map<String, dynamic>>(
//     context: context,
//     isScrollControlled: true,
//     backgroundColor: Colors.transparent,
//     builder: (_) =>
//         _PremisesFormSheet(existing: existing, tariffOptions: tariffOptions),
//   );
// }

// class _PremisesFormSheet extends StatefulWidget {
//   final PremisesModel? existing;
//   final List<TariffModel> tariffOptions;

//   const _PremisesFormSheet({this.existing, required this.tariffOptions});

//   @override
//   State<_PremisesFormSheet> createState() => _PremisesFormSheetState();
// }

// class _PremisesFormSheetState extends State<_PremisesFormSheet> {
//   final _formKey = GlobalKey<FormState>();

//   late final TextEditingController _nameCtrl;
//   late final TextEditingController _addressCtrl;
//   late final TextEditingController _consumerCtrl;
//   late final TextEditingController _loadCtrl;
//   late final TextEditingController _meterLocationCtrl;

//   TariffModel? _selectedTariff;
//   DateTime? _billingCycleStart;
//   bool _isActive = true;
//   bool _submitting = false;

//   bool get _isEdit => widget.existing != null;

//   @override
//   void initState() {
//     super.initState();
//     final e = widget.existing;
//     _nameCtrl = TextEditingController(text: e?.premisesName ?? '');
//     _addressCtrl = TextEditingController(text: e?.premisesAddress ?? '');
//     _consumerCtrl = TextEditingController(text: e?.consumerNumber ?? '');
//     _loadCtrl = TextEditingController(
//       text: e?.sanctionedLoad != null
//           ? e!.sanctionedLoad!.toStringAsFixed(0)
//           : '',
//     );
//     _meterLocationCtrl = TextEditingController(text: e?.meterLocation ?? '');
//     _billingCycleStart = e?.billingCycleStartDate;
//     _isActive = e?.isActive ?? true;

//     if (e?.tariffId != null) {
//       final match = widget.tariffOptions.where((t) => t.id == e!.tariffId);
//       if (match.isNotEmpty) _selectedTariff = match.first;
//     }
//   }

//   @override
//   void dispose() {
//     _nameCtrl.dispose();
//     _addressCtrl.dispose();
//     _consumerCtrl.dispose();
//     _loadCtrl.dispose();
//     _meterLocationCtrl.dispose();
//     super.dispose();
//   }

//   Future<void> _pickBillingDate() async {
//     final now = DateTime.now();
//     final picked = await showDatePicker(
//       context: context,
//       initialDate: _billingCycleStart ?? now,
//       firstDate: DateTime(now.year - 5),
//       lastDate: DateTime(now.year + 5),
//     );
//     if (picked != null) {
//       setState(() => _billingCycleStart = picked);
//     }
//   }

//   void _submit() {
//     if (!_formKey.currentState!.validate()) return;
//     setState(() => _submitting = true);

//     final body = <String, dynamic>{
//       'premisesName': _nameCtrl.text.trim(),
//       'premisesAddress': _addressCtrl.text.trim(),
//       'meterLocation': _meterLocationCtrl.text.trim(),
//       'consumerNumber': _consumerCtrl.text.trim(),
//       if (_selectedTariff != null) 'tariffId': _selectedTariff!.id,
//       if (_loadCtrl.text.trim().isNotEmpty)
//         'sanctionedLoad': double.tryParse(_loadCtrl.text.trim()),
//       if (_billingCycleStart != null)
//         'billingCycleStartDate': _billingCycleStart!.toIso8601String(),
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
//                           _isEdit ? 'Edit Premises' : 'Add New Premises',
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
//                             _label('Premises Name *'),
//                             _textField(
//                               _nameCtrl,
//                               hint: 'e.g. Building 2',
//                               required: true,
//                             ),
//                             const SizedBox(height: 14),
//                             _label('Address'),
//                             _textField(
//                               _addressCtrl,
//                               maxLines: 4,
//                               hint: 'Physical address',
//                             ),
//                             const SizedBox(height: 14),
//                             _label('Tariff Plan'),
//                             _tariffDropdown(),
//                             const SizedBox(height: 10),
//                             Row(
//                               children: [
//                                 Switch(
//                                   value: _isActive,
//                                   activeColor: AppColors.accentBlue,
//                                   onChanged: (v) =>
//                                       setState(() => _isActive = v),
//                                 ),
//                                 const Text(
//                                   'Active Status',
//                                   style: TextStyle(
//                                     color: AppColors.textPrimary,
//                                     fontSize: 13,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ],
//                         ),
//                         const SizedBox(height: 16),
//                         _sectionCard(
//                           icon: Icons.bolt,
//                           title: 'Meter & Billing Details',
//                           children: [
//                             _label('Consumer Number'),
//                             _textField(
//                               _consumerCtrl,
//                               keyboardType: TextInputType.number,
//                             ),
//                             const SizedBox(height: 14),
//                             _label('Sanctioned Load (kW)'),
//                             _textField(
//                               _loadCtrl,
//                               keyboardType: TextInputType.number,
//                             ),
//                             const SizedBox(height: 14),
//                             _label('Meter Location'),
//                             _textField(_meterLocationCtrl),
//                             const SizedBox(height: 14),
//                             _label('Billing Cycle Start'),
//                             _dateField(),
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
//                             'Cancel Edit',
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
//     int maxLines = 1,
//     bool required = false,
//     TextInputType? keyboardType,
//   }) {
//     return TextFormField(
//       controller: controller,
//       maxLines: maxLines,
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

//   Widget _tariffDropdown() {
//     return DropdownButtonFormField<TariffModel>(
//       value: _selectedTariff,
//       isExpanded: true,
//       decoration: InputDecoration(
//         isDense: true,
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
//       ),
//       hint: const Text(
//         'Search and select tariff...',
//         style: TextStyle(color: AppColors.textMuted, fontSize: 13),
//       ),
//       items: widget.tariffOptions
//           .map(
//             (t) => DropdownMenuItem(
//               value: t,
//               child: Text(t.tariffName, overflow: TextOverflow.ellipsis),
//             ),
//           )
//           .toList(),
//       onChanged: (v) => setState(() => _selectedTariff = v),
//     );
//   }

//   Widget _dateField() {
//     final display = _billingCycleStart != null
//         ? '${_billingCycleStart!.day.toString().padLeft(2, '0')}-'
//               '${_billingCycleStart!.month.toString().padLeft(2, '0')}-'
//               '${_billingCycleStart!.year}'
//         : 'dd-mm-yyyy';
//     return InkWell(
//       onTap: _pickBillingDate,
//       borderRadius: BorderRadius.circular(10),
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
//         decoration: BoxDecoration(
//           color: AppColors.bgSurface,
//           borderRadius: BorderRadius.circular(10),
//           border: Border.all(color: AppColors.bgItem),
//         ),
//         child: Row(
//           children: [
//             Expanded(
//               child: Text(
//                 display,
//                 style: TextStyle(
//                   fontSize: 14,
//                   color: _billingCycleStart != null
//                       ? AppColors.textPrimary
//                       : AppColors.textMuted,
//                 ),
//               ),
//             ),
//             const Icon(
//               Icons.calendar_today_outlined,
//               size: 16,
//               color: AppColors.textMuted,
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:vertical_living/models/EB%20MODELS/premisesmodel.dart';
import 'package:vertical_living/models/EB%20MODELS/tarriffmodel.dart';
import '../../../theme/app_colors.dart';

/// Shows the Add/Edit Premises form as a bottom sheet.
/// Pass [existing] to pre-fill for edit mode; leave null for "Add New Premises".
///
/// Returns the submitted request body (Map) via the sheet's Future, or null
/// if the user cancelled. The caller is responsible for calling the create/
/// update service method and refreshing the list.
Future<Map<String, dynamic>?> showPremisesFormSheet(
  BuildContext context, {
  PremisesModel? existing,
  required List<TariffModel> tariffOptions,
}) {
  return showModalBottomSheet<Map<String, dynamic>>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) =>
        _PremisesFormSheet(existing: existing, tariffOptions: tariffOptions),
  );
}

class _PremisesFormSheet extends StatefulWidget {
  final PremisesModel? existing;
  final List<TariffModel> tariffOptions;

  const _PremisesFormSheet({this.existing, required this.tariffOptions});

  @override
  State<_PremisesFormSheet> createState() => _PremisesFormSheetState();
}

class _PremisesFormSheetState extends State<_PremisesFormSheet> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _consumerCtrl;
  late final TextEditingController _loadCtrl;
  late final TextEditingController _meterLocationCtrl;

  TariffModel? _selectedTariff;
  DateTime? _billingCycleStart;
  bool _isActive = true;
  bool _submitting = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameCtrl = TextEditingController(text: e?.premisesName ?? '');
    _addressCtrl = TextEditingController(text: e?.premisesAddress ?? '');
    _consumerCtrl = TextEditingController(text: e?.consumerNumber ?? '');
    _loadCtrl = TextEditingController(
      text: e?.sanctionedLoad != null
          ? e!.sanctionedLoad!.toStringAsFixed(0)
          : '',
    );
    _meterLocationCtrl = TextEditingController(text: e?.meterLocation ?? '');
    _billingCycleStart = e?.billingCycleStartDate;
    _isActive = e?.isActive ?? true;

    if (e?.tariffId != null) {
      final match = widget.tariffOptions.where((t) => t.id == e!.tariffId);
      if (match.isNotEmpty) _selectedTariff = match.first;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _addressCtrl.dispose();
    _consumerCtrl.dispose();
    _loadCtrl.dispose();
    _meterLocationCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickBillingDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _billingCycleStart ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) {
      setState(() => _billingCycleStart = picked);
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);

    final body = <String, dynamic>{
      'premisesName': _nameCtrl.text.trim(),
      'premisesAddress': _addressCtrl.text.trim(),
      'meterLocation': _meterLocationCtrl.text.trim(),
      'consumerNumber': _consumerCtrl.text.trim(),
      if (_selectedTariff != null) 'tariffId': _selectedTariff!.id,
      if (_loadCtrl.text.trim().isNotEmpty)
        'sanctionedLoad': double.tryParse(_loadCtrl.text.trim()),
      if (_billingCycleStart != null)
        'billingCycleStartDate': _billingCycleStart!.toIso8601String(),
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
                          _isEdit ? 'Edit Premises' : 'Add New Premises',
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
                            _label('Premises Name *'),
                            _textField(
                              _nameCtrl,
                              hint: 'e.g. Building 2',
                              required: true,
                            ),
                            const SizedBox(height: 14),
                            _label('Address'),
                            _textField(
                              _addressCtrl,
                              maxLines: 4,
                              hint: 'Physical address',
                            ),
                            const SizedBox(height: 14),
                            _label('Tariff Plan'),
                            _tariffDropdown(),
                            const SizedBox(height: 10),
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
                          icon: Icons.bolt,
                          title: 'Meter & Billing Details',
                          children: [
                            _label('Consumer Number'),
                            _textField(
                              _consumerCtrl,
                              keyboardType: TextInputType.number,
                            ),
                            const SizedBox(height: 14),
                            _label('Sanctioned Load (kW)'),
                            _textField(
                              _loadCtrl,
                              keyboardType: TextInputType.number,
                            ),
                            const SizedBox(height: 14),
                            _label('Meter Location'),
                            _textField(_meterLocationCtrl),
                            const SizedBox(height: 14),
                            _label('Billing Cycle Start'),
                            _dateField(),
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
                            'Cancel Edit',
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
    int maxLines = 1,
    bool required = false,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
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

  Widget _tariffDropdown() {
    return DropdownButtonFormField<TariffModel>(
      value: _selectedTariff,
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
      hint: const Text(
        'Search and select tariff...',
        style: TextStyle(
          fontFamily: 'Poppins',
          color: AppColors.textMuted,
          fontSize: 13,
        ),
      ),
      items: widget.tariffOptions
          .map(
            (t) => DropdownMenuItem(
              value: t,
              child: Text(t.tariffName, overflow: TextOverflow.ellipsis),
            ),
          )
          .toList(),
      onChanged: (v) => setState(() => _selectedTariff = v),
    );
  }

  Widget _dateField() {
    final display = _billingCycleStart != null
        ? '${_billingCycleStart!.day.toString().padLeft(2, '0')}-'
              '${_billingCycleStart!.month.toString().padLeft(2, '0')}-'
              '${_billingCycleStart!.year}'
        : 'dd-mm-yyyy';
    return InkWell(
      onTap: _pickBillingDate,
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
                  fontSize: 14,
                  color: _billingCycleStart != null
                      ? AppColors.textPrimary
                      : AppColors.textMuted,
                ),
              ),
            ),
            const Icon(
              Icons.calendar_today_outlined,
              size: 16,
              color: AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
