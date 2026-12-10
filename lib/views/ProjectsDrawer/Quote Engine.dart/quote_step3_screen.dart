// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/quote_stepper_header.dart';
// import 'quote_step2_screen.dart' show RoomItem;
// import 'quote_step4_screen.dart';

// // ── Models ───────────────────────────────────────────────────

// class FurnitureUnit {
//   final String name;
//   bool selected;
//   int count;
//   List<UnitInstance> instances;

//   FurnitureUnit({required this.name, this.selected = false, this.count = 1})
//     : instances = [UnitInstance()];
// }

// class UnitInstance {
//   final TextEditingController heightCtrl;
//   final TextEditingController widthCtrl;

//   UnitInstance()
//     : heightCtrl = TextEditingController(),
//       widthCtrl = TextEditingController();

//   void dispose() {
//     heightCtrl.dispose();
//     widthCtrl.dispose();
//   }
// }

// // Furniture catalogue per room type
// const Map<String, List<String>> _roomFurniture = {
//   'LIVING ROOM': [
//     'TV UNIT',
//     'WARDROBE',
//     'CROCKERY UNIT',
//     'BAR UNIT',
//     'BOOK SHELF',
//     'STUDY CABIN',
//     'DRESSING UNIT',
//     'SHOE RACK',
//     'WALL PAPER',
//     'POOJA UNIT',
//     'SOFA BACK WALL PANELLING',
//     'DINING WALL PANELLING',
//     'DIAMOND MIRROR WALL',
//   ],
//   'KITCHEN': [
//     'L-SHAPED MODULAR',
//     'U-SHAPED MODULAR',
//     'STRAIGHT MODULAR',
//     'ISLAND KITCHEN',
//     'LOFT STORAGE',
//     'UTILITY CABINET',
//   ],
//   'MASTER BEDROOM': [
//     'WARDROBE',
//     'DRESSING UNIT',
//     'TV UNIT',
//     'STUDY TABLE',
//     'BOOK SHELF',
//     'WALL PANELLING',
//     'CEILING WORK',
//   ],
//   'WASHROOM': ['VANITY UNIT', 'MIRROR CABINET', 'STORAGE UNIT'],
// };

// List<String> _furnitureFor(String roomName) =>
//     _roomFurniture[roomName] ??
//     ['WARDROBE', 'TV UNIT', 'STUDY TABLE', 'BOOK SHELF'];

// // ─────────────────────────────────────────────────────────────

// class QuoteStep3Screen extends StatefulWidget {
//   final Map<String, dynamic> quote;
//   final String organizationId;
//   final List<RoomItem> selectedRooms;

//   const QuoteStep3Screen({
//     super.key,
//     required this.quote,
//     required this.organizationId,
//     required this.selectedRooms,
//   });

//   @override
//   State<QuoteStep3Screen> createState() => _QuoteStep3ScreenState();
// }

// class _QuoteStep3ScreenState extends State<QuoteStep3Screen> {
//   // dimType: 'standard' | 'customized'
//   String _dimType = 'standard';

//   // roomName → list of furniture units
//   late final Map<String, List<FurnitureUnit>> _roomFurnitureMap;

//   @override
//   void initState() {
//     super.initState();
//     _roomFurnitureMap = {
//       for (final r in widget.selectedRooms)
//         r.name: _furnitureFor(
//           r.name,
//         ).map((f) => FurnitureUnit(name: f)).toList(),
//     };
//     _prefillFromQuote();
//   }

//   void _prefillFromQuote() {
//     final config = widget.quote['config'];
//     if (config is! Map) return;
//     for (final entry in _roomFurnitureMap.entries) {
//       final roomKey = entry.key.toLowerCase().replaceAll(' ', '_');
//       final roomData = config[roomKey];
//       if (roomData is! Map) continue;
//       final items = roomData['items'];
//       if (items is! List) continue;
//       for (final unit in entry.value) {
//         final unitKey = unit.name.toLowerCase().replaceAll(' ', '_');
//         final match = items.firstWhere(
//           (i) =>
//               i['name']?.toString().toLowerCase().replaceAll(' ', '_') ==
//               unitKey,
//           orElse: () => null,
//         );
//         if (match == null) continue;
//         unit.selected = true;
//         unit.count = match['count'] ?? 1;
//         // pre-fill dimensions
//         final dims = match['dimensions'];
//         if (dims is List && dims.isNotEmpty) {
//           unit.instances.clear();
//           for (final d in dims) {
//             final inst = UnitInstance();
//             inst.heightCtrl.text = (d['height'] ?? '').toString();
//             inst.widthCtrl.text = (d['width'] ?? '').toString();
//             unit.instances.add(inst);
//           }
//         }
//       }
//     }
//     setState(() {});
//   }

//   @override
//   void dispose() {
//     for (final units in _roomFurnitureMap.values) {
//       for (final u in units) {
//         for (final i in u.instances) i.dispose();
//       }
//     }
//     super.dispose();
//   }

//   // Build config payload from current selections
//   Map<String, dynamic> _buildConfig() {
//     final config = <String, dynamic>{};
//     for (final entry in _roomFurnitureMap.entries) {
//       final roomKey = entry.key.toLowerCase().replaceAll(' ', '_');
//       final selected = entry.value.where((u) => u.selected).toList();
//       config[roomKey] = {
//         'count': widget.selectedRooms
//             .firstWhere(
//               (r) => r.name == entry.key,
//               orElse: () => RoomItem(name: entry.key),
//             )
//             .count,
//         'items': selected
//             .map(
//               (u) => {
//                 'name': u.name,
//                 'count': u.count,
//                 'dimensions': u.instances
//                     .map(
//                       (i) => {
//                         'height': num.tryParse(i.heightCtrl.text) ?? 0,
//                         'width': num.tryParse(i.widthCtrl.text) ?? 0,
//                       },
//                     )
//                     .toList(),
//               },
//             )
//             .toList(),
//       };
//     }
//     return config;
//   }

//   void _next() {
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (_) => QuoteStep4Screen(
//           quote: widget.quote,
//           organizationId: widget.organizationId,
//           config: _buildConfig(),
//           globalDimType: _dimType,
//         ),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF8FAFC),
//       body: Column(
//         children: [
//           // ── dark dimension model bar ─────────────────────
//           _DimModelBar(
//             dimType: _dimType,
//             onChanged: (v) => setState(() => _dimType = v),
//           ),
//           // ── stepper header just below ────────────────────
//           QuoteStepperHeader(
//             quote: widget.quote,
//             currentStep: 3,
//             onBack: () => Navigator.pop(context),
//           ),
//           // ── room furniture cards ─────────────────────────
//           Expanded(
//             child: ListView(
//               padding: const EdgeInsets.all(16),
//               children: [
//                 for (final room in widget.selectedRooms)
//                   _RoomFurnitureCard(
//                     roomItem: room,
//                     units: _roomFurnitureMap[room.name] ?? [],
//                     dimType: _dimType,
//                     onChanged: () => setState(() {}),
//                   ),
//                 const SizedBox(height: 80),
//               ],
//             ),
//           ),
//           // ── bottom bar ───────────────────────────────────
//           _BottomBar(
//             onBack: () => Navigator.pop(context),
//             onNext: _next,
//             label: 'STEP 4',
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ─────────────────────────────────────────────────────────────
// //  Dimension Model Top Bar
// // ─────────────────────────────────────────────────────────────
// class _DimModelBar extends StatelessWidget {
//   final String dimType;
//   final ValueChanged<String> onChanged;
//   const _DimModelBar({required this.dimType, required this.onChanged});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       color: const Color(0xFF0F172A),
//       padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
//       child: Row(
//         children: [
//           Container(
//             width: 32,
//             height: 32,
//             decoration: BoxDecoration(
//               color: const Color(0xFF5B89FF),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: const Center(
//               child: Text(
//                 'L',
//                 style: TextStyle(
//                   color: Colors.white,
//                   fontWeight: FontWeight.w800,
//                   fontSize: 16,
//                 ),
//               ),
//             ),
//           ),
//           const SizedBox(width: 12),
//           const Text(
//             'DIMENSION MODEL',
//             style: TextStyle(
//               color: Colors.white,
//               fontWeight: FontWeight.w700,
//               fontSize: 14,
//               letterSpacing: 1,
//             ),
//           ),
//           const Spacer(),
//           IconButton(
//             onPressed: () {},
//             icon: const Icon(
//               Icons.info_outline,
//               color: Colors.white54,
//               size: 20,
//             ),
//           ),
//           const SizedBox(width: 8),
//           // Standard / Customized toggle
//           _ToggleButton(
//             label: 'STANDARD',
//             active: dimType == 'standard',
//             onTap: () => onChanged('standard'),
//           ),
//           const SizedBox(width: 4),
//           _ToggleButton(
//             label: 'CUSTOMIZED',
//             active: dimType == 'customized',
//             onTap: () => onChanged('customized'),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _ToggleButton extends StatelessWidget {
//   final String label;
//   final bool active;
//   final VoidCallback onTap;
//   const _ToggleButton({
//     required this.label,
//     required this.active,
//     required this.onTap,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: onTap,
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 150),
//         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//         decoration: BoxDecoration(
//           color: active ? const Color(0xFF5B89FF) : Colors.transparent,
//           borderRadius: BorderRadius.circular(8),
//           border: Border.all(
//             color: active ? const Color(0xFF5B89FF) : Colors.white24,
//           ),
//         ),
//         child: Text(
//           label,
//           style: TextStyle(
//             fontSize: 11,
//             fontWeight: FontWeight.w700,
//             letterSpacing: 0.5,
//             color: active ? Colors.white : Colors.white54,
//           ),
//         ),
//       ),
//     );
//   }
// }

// // ─────────────────────────────────────────────────────────────
// //  Per-room card with furniture grid
// // ─────────────────────────────────────────────────────────────
// class _RoomFurnitureCard extends StatelessWidget {
//   final RoomItem roomItem;
//   final List<FurnitureUnit> units;
//   final String dimType;
//   final VoidCallback onChanged;

//   const _RoomFurnitureCard({
//     required this.roomItem,
//     required this.units,
//     required this.dimType,
//     required this.onChanged,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.04),
//             blurRadius: 10,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // room header
//           Padding(
//             padding: const EdgeInsets.all(16),
//             child: Row(
//               children: [
//                 Container(
//                   width: 28,
//                   height: 28,
//                   decoration: BoxDecoration(
//                     color: const Color(0xFF5B89FF),
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   alignment: Alignment.center,
//                   child: Text(
//                     '${roomItem.count}',
//                     style: const TextStyle(
//                       color: Colors.white,
//                       fontWeight: FontWeight.w700,
//                       fontSize: 13,
//                     ),
//                   ),
//                 ),
//                 const SizedBox(width: 10),
//                 Text(
//                   roomItem.name,
//                   style: const TextStyle(
//                     fontWeight: FontWeight.w700,
//                     fontSize: 15,
//                     color: Color(0xFF343D49),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           const Divider(height: 1, color: Color(0xFFF1F5FF)),
//           // furniture grid
//           Padding(
//             padding: const EdgeInsets.all(16),
//             child: GridView.builder(
//               shrinkWrap: true,
//               physics: const NeverScrollableScrollPhysics(),
//               gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                 crossAxisCount: 4,
//                 crossAxisSpacing: 12,
//                 mainAxisSpacing: 12,
//                 childAspectRatio: 1.4,
//               ),
//               itemCount: units.length,
//               itemBuilder: (_, i) => _FurnitureCard(
//                 unit: units[i],
//                 dimType: dimType,
//                 onChanged: onChanged,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ─────────────────────────────────────────────────────────────
// //  Individual furniture card
// // ─────────────────────────────────────────────────────────────
// class _FurnitureCard extends StatelessWidget {
//   final FurnitureUnit unit;
//   final String dimType;
//   final VoidCallback onChanged;

//   const _FurnitureCard({
//     required this.unit,
//     required this.dimType,
//     required this.onChanged,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: () {
//         unit.selected = !unit.selected;
//         onChanged();
//       },
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 150),
//         padding: const EdgeInsets.all(10),
//         decoration: BoxDecoration(
//           color: unit.selected ? const Color(0xFFF1F5FF) : Colors.white,
//           borderRadius: BorderRadius.circular(10),
//           border: Border.all(
//             color: unit.selected
//                 ? const Color(0xFF5B89FF)
//                 : const Color(0xFFE2E8F0),
//             width: unit.selected ? 1.5 : 1,
//           ),
//         ),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // top row: checkbox + name + counter
//             Row(
//               children: [
//                 _Checkbox(selected: unit.selected),
//                 const SizedBox(width: 6),
//                 Expanded(
//                   child: Text(
//                     unit.name,
//                     style: TextStyle(
//                       fontSize: 10,
//                       fontWeight: FontWeight.w600,
//                       color: unit.selected
//                           ? const Color(0xFF343D49)
//                           : const Color(0xFF94A3B8),
//                       letterSpacing: 0.3,
//                     ),
//                     maxLines: 2,
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                 ),
//                 if (unit.selected) ...[
//                   _MiniCountBtn(
//                     icon: Icons.remove,
//                     onTap: () {
//                       if (unit.count > 1) {
//                         unit.count--;
//                         while (unit.instances.length > unit.count) {
//                           unit.instances.last.dispose();
//                           unit.instances.removeLast();
//                         }
//                         onChanged();
//                       }
//                     },
//                   ),
//                   Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 4),
//                     child: Text(
//                       '${unit.count}',
//                       style: const TextStyle(
//                         fontSize: 11,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                   ),
//                   _MiniCountBtn(
//                     icon: Icons.add,
//                     onTap: () {
//                       unit.count++;
//                       unit.instances.add(UnitInstance());
//                       onChanged();
//                     },
//                   ),
//                 ],
//               ],
//             ),
//             // dimension fields (only when selected)
//             if (unit.selected && unit.instances.isNotEmpty) ...[
//               const SizedBox(height: 8),
//               ...List.generate(
//                 unit.instances.length,
//                 (idx) => _DimFields(
//                   instance: unit.instances[idx],
//                   dimType: dimType,
//                   label: unit.count > 1 ? 'U${idx + 1}' : null,
//                 ),
//               ),
//             ],
//           ],
//         ),
//       ),
//     );
//   }
// }

// class _Checkbox extends StatelessWidget {
//   final bool selected;
//   const _Checkbox({required this.selected});

//   @override
//   Widget build(BuildContext context) => Container(
//     width: 16,
//     height: 16,
//     decoration: BoxDecoration(
//       color: selected ? const Color(0xFF5B89FF) : Colors.transparent,
//       borderRadius: BorderRadius.circular(4),
//       border: Border.all(
//         color: selected ? const Color(0xFF5B89FF) : const Color(0xFFCBD5E1),
//         width: 1.5,
//       ),
//     ),
//     child: selected
//         ? const Icon(Icons.check, color: Colors.white, size: 10)
//         : null,
//   );
// }

// class _MiniCountBtn extends StatelessWidget {
//   final IconData icon;
//   final VoidCallback onTap;
//   const _MiniCountBtn({required this.icon, required this.onTap});

//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         width: 18,
//         height: 18,
//         decoration: BoxDecoration(
//           color: const Color(0xFFEEF3FF),
//           borderRadius: BorderRadius.circular(4),
//         ),
//         child: Icon(icon, size: 12, color: const Color(0xFF5B89FF)),
//       ),
//     );
//   }
// }

// // ── Dimension input fields ─────────────────────────────────────
// class _DimFields extends StatelessWidget {
//   final UnitInstance instance;
//   final String dimType;
//   final String? label;

//   const _DimFields({required this.instance, required this.dimType, this.label});

//   @override
//   Widget build(BuildContext context) {
//     final isCustom = dimType == 'customized';

//     return Padding(
//       padding: const EdgeInsets.only(bottom: 6),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.end,
//         children: [
//           if (label != null)
//             Padding(
//               padding: const EdgeInsets.only(right: 4, bottom: 4),
//               child: Text(
//                 label!,
//                 style: const TextStyle(
//                   fontSize: 8,
//                   color: Color(0xFF94A3B8),
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//             ),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   'HEIGHT',
//                   style: const TextStyle(
//                     fontSize: 8,
//                     fontWeight: FontWeight.w700,
//                     color: Color(0xFF22C55E),
//                     letterSpacing: 0.4,
//                   ),
//                 ),
//                 const SizedBox(height: 2),
//                 isCustom
//                     ? _DimTextField(ctrl: instance.heightCtrl)
//                     : _DimDisplay(
//                         value: instance.heightCtrl.text.isEmpty
//                             ? '—'
//                             : instance.heightCtrl.text,
//                       ),
//               ],
//             ),
//           ),
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 4),
//             child: Text(
//               '×',
//               style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
//             ),
//           ),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   'WIDTH',
//                   style: const TextStyle(
//                     fontSize: 8,
//                     fontWeight: FontWeight.w700,
//                     color: Color(0xFFF97316),
//                     letterSpacing: 0.4,
//                   ),
//                 ),
//                 const SizedBox(height: 2),
//                 isCustom
//                     ? _DimTextField(ctrl: instance.widthCtrl)
//                     : _DimDisplay(
//                         value: instance.widthCtrl.text.isEmpty
//                             ? '—'
//                             : instance.widthCtrl.text,
//                       ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _DimTextField extends StatelessWidget {
//   final TextEditingController ctrl;
//   const _DimTextField({required this.ctrl});

//   @override
//   Widget build(BuildContext context) => TextField(
//     controller: ctrl,
//     keyboardType: const TextInputType.numberWithOptions(decimal: true),
//     inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d.]'))],
//     style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
//     decoration: InputDecoration(
//       isDense: true,
//       contentPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
//       border: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(6),
//         borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
//       ),
//       enabledBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(6),
//         borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
//       ),
//       focusedBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(6),
//         borderSide: const BorderSide(color: Color(0xFF5B89FF)),
//       ),
//       filled: true,
//       fillColor: const Color(0xFFF8FAFF),
//     ),
//   );
// }

// class _DimDisplay extends StatelessWidget {
//   final String value;
//   const _DimDisplay({required this.value});

//   @override
//   Widget build(BuildContext context) => Container(
//     width: double.infinity,
//     padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
//     decoration: BoxDecoration(
//       color: const Color(0xFFF8FAFF),
//       borderRadius: BorderRadius.circular(6),
//       border: Border.all(color: const Color(0xFFE2E8F0)),
//     ),
//     child: Text(
//       value,
//       style: const TextStyle(
//         fontSize: 14,
//         fontWeight: FontWeight.w700,
//         color: Color(0xFF343D49),
//       ),
//     ),
//   );
// }

// // ─────────────────────────────────────────────────────────────
// //  Bottom navigation bar (reusable)
// // ─────────────────────────────────────────────────────────────
// class _BottomBar extends StatelessWidget {
//   final VoidCallback onBack;
//   final VoidCallback onNext;
//   final String label;

//   const _BottomBar({
//     required this.onBack,
//     required this.onNext,
//     required this.label,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       color: Colors.white,
//       padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.end,
//         children: [
//           OutlinedButton(
//             onPressed: onBack,
//             style: OutlinedButton.styleFrom(
//               padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//               side: const BorderSide(color: Color(0xFFE2E8F0)),
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(10),
//               ),
//             ),
//             child: const Text(
//               'BACK',
//               style: TextStyle(
//                 color: Color(0xFF64748B),
//                 fontWeight: FontWeight.w600,
//                 letterSpacing: 0.5,
//               ),
//             ),
//           ),
//           const SizedBox(width: 12),
//           ElevatedButton(
//             onPressed: onNext,
//             style: ElevatedButton.styleFrom(
//               backgroundColor: const Color(0xFF5B89FF),
//               foregroundColor: Colors.white,
//               padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(10),
//               ),
//             ),
//             child: Row(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Text(
//                   label,
//                   style: const TextStyle(
//                     fontWeight: FontWeight.w700,
//                     fontSize: 13,
//                     letterSpacing: 0.5,
//                   ),
//                 ),
//                 const SizedBox(width: 6),
//                 const Icon(Icons.chevron_right, size: 18),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/quote_stepper_header.dart';
// import 'quote_step2_screen.dart' show RoomItem;
// import 'quote_step4_screen.dart';

// // ── Models ───────────────────────────────────────────────────

// class FurnitureUnit {
//   final String name;
//   bool selected;
//   int count;
//   List<UnitInstance> instances;

//   FurnitureUnit({required this.name, this.selected = false, this.count = 1})
//     : instances = [UnitInstance()];
// }

// class UnitInstance {
//   final TextEditingController heightCtrl;
//   final TextEditingController widthCtrl;

//   UnitInstance()
//     : heightCtrl = TextEditingController(),
//       widthCtrl = TextEditingController();

//   void dispose() {
//     heightCtrl.dispose();
//     widthCtrl.dispose();
//   }
// }

// // Furniture catalogue per room type
// const Map<String, List<String>> _roomFurniture = {
//   'LIVING ROOM': [
//     'TV UNIT',
//     'WARDROBE',
//     'CROCKERY UNIT',
//     'BAR UNIT',
//     'BOOK SHELF',
//     'STUDY CABIN',
//     'DRESSING UNIT',
//     'SHOE RACK',
//     'WALL PAPER',
//     'POOJA UNIT',
//     'SOFA BACK WALL PANELLING',
//     'DINING WALL PANELLING',
//     'DIAMOND MIRROR WALL',
//   ],
//   'KITCHEN': [
//     'L-SHAPED MODULAR',
//     'U-SHAPED MODULAR',
//     'STRAIGHT MODULAR',
//     'ISLAND KITCHEN',
//     'LOFT STORAGE',
//     'UTILITY CABINET',
//   ],
//   'MASTER BEDROOM': [
//     'WARDROBE',
//     'DRESSING UNIT',
//     'TV UNIT',
//     'STUDY TABLE',
//     'BOOK SHELF',
//     'WALL PANELLING',
//     'CEILING WORK',
//   ],
//   'WASHROOM': ['VANITY UNIT', 'MIRROR CABINET', 'STORAGE UNIT'],
// };

// List<String> _furnitureFor(String roomName) =>
//     _roomFurniture[roomName] ??
//     ['WARDROBE', 'TV UNIT', 'STUDY TABLE', 'BOOK SHELF'];

// // ─────────────────────────────────────────────────────────────

// class QuoteStep3Screen extends StatefulWidget {
//   final Map<String, dynamic> quote;
//   final String organizationId;
//   final List<RoomItem> selectedRooms;

//   const QuoteStep3Screen({
//     super.key,
//     required this.quote,
//     required this.organizationId,
//     required this.selectedRooms,
//   });

//   @override
//   State<QuoteStep3Screen> createState() => _QuoteStep3ScreenState();
// }

// class _QuoteStep3ScreenState extends State<QuoteStep3Screen> {
//   // dimType: 'standard' | 'customized'
//   String _dimType = 'standard';

//   // roomName → list of furniture units
//   late final Map<String, List<FurnitureUnit>> _roomFurnitureMap;

//   @override
//   void initState() {
//     super.initState();
//     _roomFurnitureMap = {
//       for (final r in widget.selectedRooms)
//         r.name: _furnitureFor(
//           r.name,
//         ).map((f) => FurnitureUnit(name: f)).toList(),
//     };
//     _prefillFromQuote();
//   }

//   void _prefillFromQuote() {
//     final config = widget.quote['config'];
//     if (config is! Map) return;
//     for (final entry in _roomFurnitureMap.entries) {
//       final roomKey = entry.key.toLowerCase().replaceAll(' ', '_');
//       final roomData = config[roomKey];
//       if (roomData is! Map) continue;
//       final items = roomData['items'];
//       if (items is! List) continue;
//       for (final unit in entry.value) {
//         final unitKey = unit.name.toLowerCase().replaceAll(' ', '_');
//         final match = items.firstWhere(
//           (i) =>
//               i['name']?.toString().toLowerCase().replaceAll(' ', '_') ==
//               unitKey,
//           orElse: () => null,
//         );
//         if (match == null) continue;
//         unit.selected = true;
//         unit.count = match['count'] ?? 1;
//         // pre-fill dimensions
//         final dims = match['dimensions'];
//         if (dims is List && dims.isNotEmpty) {
//           unit.instances.clear();
//           for (final d in dims) {
//             final inst = UnitInstance();
//             inst.heightCtrl.text = (d['height'] ?? '').toString();
//             inst.widthCtrl.text = (d['width'] ?? '').toString();
//             unit.instances.add(inst);
//           }
//         }
//       }
//     }
//     setState(() {});
//   }

//   @override
//   void dispose() {
//     for (final units in _roomFurnitureMap.values) {
//       for (final u in units) {
//         for (final i in u.instances) i.dispose();
//       }
//     }
//     super.dispose();
//   }

//   // Build config payload from current selections
//   Map<String, dynamic> _buildConfig() {
//     final config = <String, dynamic>{};
//     for (final entry in _roomFurnitureMap.entries) {
//       final roomKey = entry.key.toLowerCase().replaceAll(' ', '_');
//       final selected = entry.value.where((u) => u.selected).toList();
//       config[roomKey] = {
//         'count': widget.selectedRooms
//             .firstWhere(
//               (r) => r.name == entry.key,
//               orElse: () => RoomItem(name: entry.key),
//             )
//             .count,
//         'items': selected
//             .map(
//               (u) => {
//                 'name': u.name,
//                 'count': u.count,
//                 'dimensions': u.instances
//                     .map(
//                       (i) => {
//                         'height': num.tryParse(i.heightCtrl.text) ?? 0,
//                         'width': num.tryParse(i.widthCtrl.text) ?? 0,
//                       },
//                     )
//                     .toList(),
//               },
//             )
//             .toList(),
//       };
//     }
//     return config;
//   }

//   void _next() {
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (_) => QuoteStep4Screen(
//           quote: widget.quote,
//           organizationId: widget.organizationId,
//           config: _buildConfig(),
//           globalDimType: _dimType,
//         ),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF8FAFC),
//       body: Column(
//         children: [
//           // ── dark dimension model bar ─────────────────────
//           _DimModelBar(
//             dimType: _dimType,
//             onChanged: (v) => setState(() => _dimType = v),
//           ),
//           // ── stepper header just below ────────────────────
//           QuoteStepperHeader(
//             quote: widget.quote,
//             currentStep: 3,
//             onBack: () => Navigator.pop(context),
//           ),
//           // ── room furniture cards ─────────────────────────
//           Expanded(
//             child: ListView(
//               padding: const EdgeInsets.all(16),
//               children: [
//                 for (final room in widget.selectedRooms)
//                   _RoomFurnitureCard(
//                     roomItem: room,
//                     units: _roomFurnitureMap[room.name] ?? [],
//                     dimType: _dimType,
//                     onChanged: () => setState(() {}),
//                   ),
//                 const SizedBox(height: 80),
//               ],
//             ),
//           ),
//           // ── bottom bar ───────────────────────────────────
//           _BottomBar(
//             onBack: () => Navigator.pop(context),
//             onNext: _next,
//             label: 'STEP 4',
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ─────────────────────────────────────────────────────────────
// //  Dimension Model Top Bar
// // ─────────────────────────────────────────────────────────────
// class _DimModelBar extends StatelessWidget {
//   final String dimType;
//   final ValueChanged<String> onChanged;
//   const _DimModelBar({required this.dimType, required this.onChanged});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       color: const Color(0xFF0F172A),
//       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Row(
//             children: [
//               Container(
//                 width: 28,
//                 height: 28,
//                 decoration: BoxDecoration(
//                   color: const Color(0xFF5B89FF),
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 child: const Center(
//                   child: Text(
//                     'L',
//                     style: TextStyle(
//                       color: Colors.white,
//                       fontWeight: FontWeight.w800,
//                       fontSize: 14,
//                     ),
//                   ),
//                 ),
//               ),
//               const SizedBox(width: 10),
//               const Expanded(
//                 child: Text(
//                   'DIMENSION MODEL',
//                   overflow: TextOverflow.ellipsis,
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontWeight: FontWeight.w700,
//                     fontSize: 13,
//                     letterSpacing: 0.8,
//                   ),
//                 ),
//               ),
//               IconButton(
//                 onPressed: () {},
//                 icon: const Icon(
//                   Icons.info_outline,
//                   color: Colors.white54,
//                   size: 18,
//                 ),
//                 padding: EdgeInsets.zero,
//                 constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
//               ),
//             ],
//           ),
//           const SizedBox(height: 10),
//           Row(
//             children: [
//               Expanded(
//                 child: _ToggleButton(
//                   label: 'STANDARD',
//                   active: dimType == 'standard',
//                   onTap: () => onChanged('standard'),
//                 ),
//               ),
//               const SizedBox(width: 8),
//               Expanded(
//                 child: _ToggleButton(
//                   label: 'CUSTOMIZED',
//                   active: dimType == 'customized',
//                   onTap: () => onChanged('customized'),
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _ToggleButton extends StatelessWidget {
//   final String label;
//   final bool active;
//   final VoidCallback onTap;
//   const _ToggleButton({
//     required this.label,
//     required this.active,
//     required this.onTap,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: onTap,
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 150),
//         padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
//         alignment: Alignment.center,
//         decoration: BoxDecoration(
//           color: active ? const Color(0xFF5B89FF) : Colors.transparent,
//           borderRadius: BorderRadius.circular(8),
//           border: Border.all(
//             color: active ? const Color(0xFF5B89FF) : Colors.white24,
//           ),
//         ),
//         child: Text(
//           label,
//           style: TextStyle(
//             fontSize: 11,
//             fontWeight: FontWeight.w700,
//             letterSpacing: 0.5,
//             color: active ? Colors.white : Colors.white54,
//           ),
//         ),
//       ),
//     );
//   }
// }

// // ─────────────────────────────────────────────────────────────
// //  Per-room card with furniture grid
// // ─────────────────────────────────────────────────────────────
// class _RoomFurnitureCard extends StatelessWidget {
//   final RoomItem roomItem;
//   final List<FurnitureUnit> units;
//   final String dimType;
//   final VoidCallback onChanged;

//   const _RoomFurnitureCard({
//     required this.roomItem,
//     required this.units,
//     required this.dimType,
//     required this.onChanged,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.04),
//             blurRadius: 10,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // room header
//           Padding(
//             padding: const EdgeInsets.all(16),
//             child: Row(
//               children: [
//                 Container(
//                   width: 28,
//                   height: 28,
//                   decoration: BoxDecoration(
//                     color: const Color(0xFF5B89FF),
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   alignment: Alignment.center,
//                   child: Text(
//                     '${roomItem.count}',
//                     style: const TextStyle(
//                       color: Colors.white,
//                       fontWeight: FontWeight.w700,
//                       fontSize: 13,
//                     ),
//                   ),
//                 ),
//                 const SizedBox(width: 10),
//                 Text(
//                   roomItem.name,
//                   style: const TextStyle(
//                     fontWeight: FontWeight.w700,
//                     fontSize: 15,
//                     color: Color(0xFF343D49),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           const Divider(height: 1, color: Color(0xFFF1F5FF)),
//           // furniture grid (responsive columns)
//           Padding(
//             padding: const EdgeInsets.all(16),
//             child: LayoutBuilder(
//               builder: (context, constraints) {
//                 final width = constraints.maxWidth;
//                 final crossAxisCount = width < 420
//                     ? 1
//                     : width < 700
//                     ? 2
//                     : width < 1000
//                     ? 3
//                     : 4;
//                 return GridView.builder(
//                   shrinkWrap: true,
//                   physics: const NeverScrollableScrollPhysics(),
//                   gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//                     crossAxisCount: crossAxisCount,
//                     crossAxisSpacing: 12,
//                     mainAxisSpacing: 12,
//                     childAspectRatio: crossAxisCount == 1 ? 2.8 : 1.4,
//                   ),
//                   itemCount: units.length,
//                   itemBuilder: (_, i) => _FurnitureCard(
//                     unit: units[i],
//                     dimType: dimType,
//                     onChanged: onChanged,
//                   ),
//                 );
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ─────────────────────────────────────────────────────────────
// //  Individual furniture card
// // ─────────────────────────────────────────────────────────────
// class _FurnitureCard extends StatelessWidget {
//   final FurnitureUnit unit;
//   final String dimType;
//   final VoidCallback onChanged;

//   const _FurnitureCard({
//     required this.unit,
//     required this.dimType,
//     required this.onChanged,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: () {
//         unit.selected = !unit.selected;
//         onChanged();
//       },
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 150),
//         padding: const EdgeInsets.all(10),
//         decoration: BoxDecoration(
//           color: unit.selected ? const Color(0xFFF1F5FF) : Colors.white,
//           borderRadius: BorderRadius.circular(10),
//           border: Border.all(
//             color: unit.selected
//                 ? const Color(0xFF5B89FF)
//                 : const Color(0xFFE2E8F0),
//             width: unit.selected ? 1.5 : 1,
//           ),
//         ),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // top row: checkbox + name + counter
//             Row(
//               children: [
//                 _Checkbox(selected: unit.selected),
//                 const SizedBox(width: 6),
//                 Expanded(
//                   child: Text(
//                     unit.name,
//                     style: TextStyle(
//                       fontSize: 10,
//                       fontWeight: FontWeight.w600,
//                       color: unit.selected
//                           ? const Color(0xFF343D49)
//                           : const Color(0xFF94A3B8),
//                       letterSpacing: 0.3,
//                     ),
//                     maxLines: 2,
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                 ),
//                 if (unit.selected) ...[
//                   _MiniCountBtn(
//                     icon: Icons.remove,
//                     onTap: () {
//                       if (unit.count > 1) {
//                         unit.count--;
//                         while (unit.instances.length > unit.count) {
//                           unit.instances.last.dispose();
//                           unit.instances.removeLast();
//                         }
//                         onChanged();
//                       }
//                     },
//                   ),
//                   Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 4),
//                     child: Text(
//                       '${unit.count}',
//                       style: const TextStyle(
//                         fontSize: 11,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                   ),
//                   _MiniCountBtn(
//                     icon: Icons.add,
//                     onTap: () {
//                       unit.count++;
//                       unit.instances.add(UnitInstance());
//                       onChanged();
//                     },
//                   ),
//                 ],
//               ],
//             ),
//             // dimension fields (only when selected)
//             if (unit.selected && unit.instances.isNotEmpty) ...[
//               const SizedBox(height: 8),
//               ...List.generate(
//                 unit.instances.length,
//                 (idx) => _DimFields(
//                   instance: unit.instances[idx],
//                   dimType: dimType,
//                   label: unit.count > 1 ? 'U${idx + 1}' : null,
//                 ),
//               ),
//             ],
//           ],
//         ),
//       ),
//     );
//   }
// }

// class _Checkbox extends StatelessWidget {
//   final bool selected;
//   const _Checkbox({required this.selected});

//   @override
//   Widget build(BuildContext context) => Container(
//     width: 16,
//     height: 16,
//     decoration: BoxDecoration(
//       color: selected ? const Color(0xFF5B89FF) : Colors.transparent,
//       borderRadius: BorderRadius.circular(4),
//       border: Border.all(
//         color: selected ? const Color(0xFF5B89FF) : const Color(0xFFCBD5E1),
//         width: 1.5,
//       ),
//     ),
//     child: selected
//         ? const Icon(Icons.check, color: Colors.white, size: 10)
//         : null,
//   );
// }

// class _MiniCountBtn extends StatelessWidget {
//   final IconData icon;
//   final VoidCallback onTap;
//   const _MiniCountBtn({required this.icon, required this.onTap});

//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         width: 18,
//         height: 18,
//         decoration: BoxDecoration(
//           color: const Color(0xFFEEF3FF),
//           borderRadius: BorderRadius.circular(4),
//         ),
//         child: Icon(icon, size: 12, color: const Color(0xFF5B89FF)),
//       ),
//     );
//   }
// }

// // ── Dimension input fields ─────────────────────────────────────
// class _DimFields extends StatelessWidget {
//   final UnitInstance instance;
//   final String dimType;
//   final String? label;

//   const _DimFields({required this.instance, required this.dimType, this.label});

//   @override
//   Widget build(BuildContext context) {
//     final isCustom = dimType == 'customized';

//     return Padding(
//       padding: const EdgeInsets.only(bottom: 6),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.end,
//         children: [
//           if (label != null)
//             Padding(
//               padding: const EdgeInsets.only(right: 4, bottom: 4),
//               child: Text(
//                 label!,
//                 style: const TextStyle(
//                   fontSize: 8,
//                   color: Color(0xFF94A3B8),
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//             ),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   'HEIGHT',
//                   style: const TextStyle(
//                     fontSize: 8,
//                     fontWeight: FontWeight.w700,
//                     color: Color(0xFF22C55E),
//                     letterSpacing: 0.4,
//                   ),
//                 ),
//                 const SizedBox(height: 2),
//                 isCustom
//                     ? _DimTextField(ctrl: instance.heightCtrl)
//                     : _DimDisplay(
//                         value: instance.heightCtrl.text.isEmpty
//                             ? '—'
//                             : instance.heightCtrl.text,
//                       ),
//               ],
//             ),
//           ),
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 4),
//             child: Text(
//               '×',
//               style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
//             ),
//           ),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   'WIDTH',
//                   style: const TextStyle(
//                     fontSize: 8,
//                     fontWeight: FontWeight.w700,
//                     color: Color(0xFFF97316),
//                     letterSpacing: 0.4,
//                   ),
//                 ),
//                 const SizedBox(height: 2),
//                 isCustom
//                     ? _DimTextField(ctrl: instance.widthCtrl)
//                     : _DimDisplay(
//                         value: instance.widthCtrl.text.isEmpty
//                             ? '—'
//                             : instance.widthCtrl.text,
//                       ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _DimTextField extends StatelessWidget {
//   final TextEditingController ctrl;
//   const _DimTextField({required this.ctrl});

//   @override
//   Widget build(BuildContext context) => TextField(
//     controller: ctrl,
//     keyboardType: const TextInputType.numberWithOptions(decimal: true),
//     inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d.]'))],
//     style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
//     decoration: InputDecoration(
//       isDense: true,
//       contentPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
//       border: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(6),
//         borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
//       ),
//       enabledBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(6),
//         borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
//       ),
//       focusedBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(6),
//         borderSide: const BorderSide(color: Color(0xFF5B89FF)),
//       ),
//       filled: true,
//       fillColor: const Color(0xFFF8FAFF),
//     ),
//   );
// }

// class _DimDisplay extends StatelessWidget {
//   final String value;
//   const _DimDisplay({required this.value});

//   @override
//   Widget build(BuildContext context) => Container(
//     width: double.infinity,
//     padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
//     decoration: BoxDecoration(
//       color: const Color(0xFFF8FAFF),
//       borderRadius: BorderRadius.circular(6),
//       border: Border.all(color: const Color(0xFFE2E8F0)),
//     ),
//     child: Text(
//       value,
//       style: const TextStyle(
//         fontSize: 14,
//         fontWeight: FontWeight.w700,
//         color: Color(0xFF343D49),
//       ),
//     ),
//   );
// }

// // ─────────────────────────────────────────────────────────────
// //  Bottom navigation bar (reusable)
// // ─────────────────────────────────────────────────────────────
// class _BottomBar extends StatelessWidget {
//   final VoidCallback onBack;
//   final VoidCallback onNext;
//   final String label;

//   const _BottomBar({
//     required this.onBack,
//     required this.onNext,
//     required this.label,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       color: Colors.white,
//       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//       child: Row(
//         children: [
//           Expanded(
//             child: OutlinedButton(
//               onPressed: onBack,
//               style: OutlinedButton.styleFrom(
//                 padding: const EdgeInsets.symmetric(vertical: 12),
//                 side: const BorderSide(color: Color(0xFFE2E8F0)),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//               ),
//               child: const Text(
//                 'BACK',
//                 style: TextStyle(
//                   color: Color(0xFF64748B),
//                   fontWeight: FontWeight.w600,
//                   letterSpacing: 0.5,
//                 ),
//               ),
//             ),
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             flex: 2,
//             child: ElevatedButton(
//               onPressed: onNext,
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: const Color(0xFF5B89FF),
//                 foregroundColor: Colors.white,
//                 padding: const EdgeInsets.symmetric(vertical: 12),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//               ),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Text(
//                     label,
//                     style: const TextStyle(
//                       fontWeight: FontWeight.w700,
//                       fontSize: 13,
//                       letterSpacing: 0.5,
//                     ),
//                   ),
//                   const SizedBox(width: 6),
//                   const Icon(Icons.chevron_right, size: 18),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:vertical_living/theme/app_colors.dart';
// import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/quote_stepper_header.dart';
// import 'quote_step2_screen.dart' show RoomItem;
// import 'quote_step4_screen.dart';

// // ── Models ───────────────────────────────────────────────────

// class FurnitureCatalogItem {
//   final String id;
//   final String name;
//   final double h;
//   final double w;
//   final double d;

//   const FurnitureCatalogItem({
//     required this.id,
//     required this.name,
//     required this.h,
//     required this.w,
//     required this.d,
//   });
// }

// class FurnitureUnit {
//   final String name;
//   final double defaultH;
//   final double defaultW;
//   final double defaultD;
//   bool selected;
//   int count;
//   List<UnitInstance> instances;

//   FurnitureUnit({
//     required this.name,
//     required this.defaultH,
//     required this.defaultW,
//     required this.defaultD,
//     this.selected = false,
//     this.count = 1,
//   }) : instances = [UnitInstance(defaultH: defaultH, defaultW: defaultW)];
// }

// class UnitInstance {
//   final TextEditingController heightCtrl;
//   final TextEditingController widthCtrl;

//   UnitInstance({double defaultH = 0, double defaultW = 0})
//     : heightCtrl = TextEditingController(
//         text: defaultH > 0 ? defaultH.toString() : '',
//       ),
//       widthCtrl = TextEditingController(
//         text: defaultW > 0 ? defaultW.toString() : '',
//       );

//   void dispose() {
//     heightCtrl.dispose();
//     widthCtrl.dispose();
//   }
// }

// // ── Full Product Catalog ─────────────────────────────────────

// const List<FurnitureCatalogItem> _livingRoomCatalog = [
//   FurnitureCatalogItem(id: 'grand_tv', name: 'TV Unit', h: 6, w: 6, d: 1.25),
//   FurnitureCatalogItem(id: 'wardrobe', name: 'Wardrobe', h: 7, w: 6, d: 2.5),
//   FurnitureCatalogItem(
//     id: 'crockery',
//     name: 'Crockery Unit',
//     h: 3,
//     w: 6,
//     d: 1.25,
//   ),
//   FurnitureCatalogItem(id: 'bar_unit', name: 'Bar Unit', h: 7, w: 3, d: 1.5),
//   FurnitureCatalogItem(
//     id: 'book_shelf',
//     name: 'Book Shelf',
//     h: 2.5,
//     w: 3,
//     d: 1,
//   ),
//   FurnitureCatalogItem(
//     id: 'study_cabin',
//     name: 'Study Cabin',
//     h: 2.5,
//     w: 3,
//     d: 2,
//   ),
//   FurnitureCatalogItem(
//     id: 'dressing_unit',
//     name: 'Dressing Unit',
//     h: 7,
//     w: 3,
//     d: 1,
//   ),
//   FurnitureCatalogItem(
//     id: 'shoe_rack',
//     name: 'Shoe Rack',
//     h: 2,
//     w: 2.5,
//     d: 1.5,
//   ),
//   FurnitureCatalogItem(
//     id: 'wallpaper',
//     name: 'Wall Paper',
//     h: 10,
//     w: 10,
//     d: 0.01,
//   ),
//   FurnitureCatalogItem(id: 'temple', name: 'Pooja Unit', h: 4, w: 5, d: 1.5),
//   FurnitureCatalogItem(
//     id: 'sofa_panel',
//     name: 'Sofa Back Wall Panelling',
//     h: 4,
//     w: 10,
//     d: 0.1,
//   ),
//   FurnitureCatalogItem(
//     id: 'dining_panel',
//     name: 'Dining Wall Panelling',
//     h: 8,
//     w: 6,
//     d: 0.1,
//   ),
//   FurnitureCatalogItem(
//     id: 'diamond_mirror',
//     name: 'Diamond Mirror Wall',
//     h: 8,
//     w: 4,
//     d: 0.5,
//   ),
// ];

// const List<FurnitureCatalogItem> _masterBedroomCatalog = [
//   FurnitureCatalogItem(id: 'grand_tv', name: 'TV Unit', h: 6, w: 6, d: 1.25),
//   FurnitureCatalogItem(id: 'wardrobe', name: 'Wardrobe', h: 7, w: 6, d: 2.5),
//   FurnitureCatalogItem(
//     id: 'crockery',
//     name: 'Crockery Unit',
//     h: 3,
//     w: 6,
//     d: 1.25,
//   ),
//   FurnitureCatalogItem(id: 'loft', name: 'Loft', h: 3, w: 7, d: 2),
//   FurnitureCatalogItem(
//     id: 'book_shelf',
//     name: 'Book Shelf',
//     h: 2.5,
//     w: 3,
//     d: 1,
//   ),
//   FurnitureCatalogItem(
//     id: 'study_cabin',
//     name: 'Study Cabin',
//     h: 2.5,
//     w: 3,
//     d: 2,
//   ),
//   FurnitureCatalogItem(
//     id: 'dressing_unit',
//     name: 'Dressing Unit',
//     h: 7,
//     w: 3,
//     d: 1,
//   ),
//   FurnitureCatalogItem(id: 'bed', name: 'Bed', h: 1.5, w: 6, d: 6),
//   FurnitureCatalogItem(
//     id: 'bed_back_fabric',
//     name: 'Bed Back Rest with Fabric',
//     h: 3,
//     w: 6,
//     d: 0.25,
//   ),
//   FurnitureCatalogItem(
//     id: 'wallpaper',
//     name: 'Wall Paper',
//     h: 10,
//     w: 10,
//     d: 0.01,
//   ),
//   FurnitureCatalogItem(
//     id: 'sofa_panel',
//     name: 'Sofa Back Wall Panelling',
//     h: 4,
//     w: 10,
//     d: 0.1,
//   ),
//   FurnitureCatalogItem(
//     id: 'shoe_rack',
//     name: 'Shoe Rack',
//     h: 2,
//     w: 2.5,
//     d: 1.5,
//   ),
//   FurnitureCatalogItem(
//     id: 'dining_panel',
//     name: 'Dining Wall Panelling',
//     h: 8,
//     w: 6,
//     d: 0.1,
//   ),
//   FurnitureCatalogItem(
//     id: 'side_table',
//     name: 'Side Table',
//     h: 1.5,
//     w: 1.5,
//     d: 1.5,
//   ),
//   FurnitureCatalogItem(
//     id: 'work_table',
//     name: 'Working Table',
//     h: 2.5,
//     w: 4,
//     d: 2,
//   ),
//   FurnitureCatalogItem(id: 'temple', name: 'Pooja Unit', h: 4, w: 5, d: 1.5),
//   FurnitureCatalogItem(
//     id: 'diamond_mirror',
//     name: 'Diamond Mirror Wall',
//     h: 8,
//     w: 4,
//     d: 0.5,
//   ),
// ];

// const List<FurnitureCatalogItem> _washroomCatalog = [
//   FurnitureCatalogItem(
//     id: 'vanity',
//     name: 'Vanity Below Handwash Counter',
//     h: 2,
//     w: 3,
//     d: 1.75,
//   ),
//   FurnitureCatalogItem(
//     id: 'mirror_shelf',
//     name: 'Mirror with Shelfs Behind',
//     h: 3,
//     w: 2,
//     d: 0.5,
//   ),
//   FurnitureCatalogItem(
//     id: 'shower_partition',
//     name: 'Shower Glass Partition',
//     h: 7,
//     w: 3,
//     d: 0.03,
//   ),
//   FurnitureCatalogItem(id: 'grand_tv', name: 'TV Unit', h: 6, w: 6, d: 1.25),
//   FurnitureCatalogItem(
//     id: 'dressing_unit',
//     name: 'Dressing Unit',
//     h: 7,
//     w: 3,
//     d: 1,
//   ),
//   FurnitureCatalogItem(
//     id: 'wallpaper',
//     name: 'Wall Paper',
//     h: 10,
//     w: 10,
//     d: 0.01,
//   ),
//   FurnitureCatalogItem(id: 'wardrobe', name: 'Wardrobe', h: 7, w: 6, d: 2.5),
//   FurnitureCatalogItem(
//     id: 'crockery',
//     name: 'Crockery Unit',
//     h: 3,
//     w: 6,
//     d: 1.25,
//   ),
//   FurnitureCatalogItem(
//     id: 'shoe_rack',
//     name: 'Shoe Rack',
//     h: 2,
//     w: 2.5,
//     d: 1.5,
//   ),
//   FurnitureCatalogItem(id: 'loft', name: 'Loft', h: 3, w: 7, d: 2),
//   FurnitureCatalogItem(id: 'dressing', name: 'Dressing', h: 6, w: 2, d: 1),
//   FurnitureCatalogItem(id: 'book_shelf', name: 'Book Shelf', h: 7, w: 3, d: 1),
//   FurnitureCatalogItem(id: 'temple', name: 'Pooja Unit', h: 4, w: 5, d: 1.5),
// ];

// const List<FurnitureCatalogItem> _kitchenCatalog = [
//   FurnitureCatalogItem(
//     id: 'base_cabinets',
//     name: 'Base Cabinets',
//     h: 2.5,
//     w: 5,
//     d: 2,
//   ),
//   FurnitureCatalogItem(
//     id: 'wall_cabinets',
//     name: 'Wall Cabinets',
//     h: 2.5,
//     w: 5,
//     d: 1,
//   ),
//   FurnitureCatalogItem(
//     id: 'tall_cabinets',
//     name: 'Tall Cabinets',
//     h: 7,
//     w: 2,
//     d: 2,
//   ),
//   FurnitureCatalogItem(
//     id: 'breakfast_counter',
//     name: 'Breakfast Counter',
//     h: 3,
//     w: 5,
//     d: 1.75,
//   ),
//   FurnitureCatalogItem(id: 'loft', name: 'Loft', h: 3, w: 7, d: 2),
//   FurnitureCatalogItem(
//     id: 'study_cabin',
//     name: 'Study Cabin',
//     h: 2.5,
//     w: 3,
//     d: 2,
//   ),
//   FurnitureCatalogItem(
//     id: 'dressing_unit',
//     name: 'Dressing Unit',
//     h: 7,
//     w: 3,
//     d: 1,
//   ),
//   FurnitureCatalogItem(
//     id: 'dining_panel',
//     name: 'Dining Wall Panelling',
//     h: 8,
//     w: 6,
//     d: 0.1,
//   ),
//   FurnitureCatalogItem(id: 'temple', name: 'Pooja Unit', h: 4, w: 5, d: 1.5),
//   FurnitureCatalogItem(
//     id: 'shoe_rack',
//     name: 'Shoe Rack',
//     h: 2,
//     w: 2.5,
//     d: 1.25,
//   ),
//   FurnitureCatalogItem(
//     id: 'mirror_shelf',
//     name: 'Mirror with Shelfs Behind',
//     h: 3,
//     w: 2,
//     d: 0.5,
//   ),
//   FurnitureCatalogItem(
//     id: 'shower_partition',
//     name: 'Shower Glass Partition',
//     h: 7,
//     w: 3,
//     d: 1,
//   ),
//   FurnitureCatalogItem(id: 'wardrobe', name: 'Wardrobe', h: 7, w: 6, d: 2.5),
//   FurnitureCatalogItem(
//     id: 'wallpaper',
//     name: 'Wall Paper',
//     h: 10,
//     w: 10,
//     d: 0.01,
//   ),
//   FurnitureCatalogItem(id: 'grand_tv', name: 'TV Unit', h: 6, w: 6, d: 1.25),
//   FurnitureCatalogItem(
//     id: 'crockery',
//     name: 'Crockery Unit',
//     h: 3,
//     w: 6,
//     d: 1.25,
//   ),
//   FurnitureCatalogItem(id: 'dressing', name: 'Dressing', h: 6, w: 2, d: 1),
//   FurnitureCatalogItem(id: 'book_shelf', name: 'Book Shelf', h: 7, w: 3, d: 1),
// ];

// // Fallback catalog
// const List<FurnitureCatalogItem> _defaultCatalog = [
//   FurnitureCatalogItem(id: 'wardrobe', name: 'Wardrobe', h: 7, w: 6, d: 2.5),
//   FurnitureCatalogItem(id: 'grand_tv', name: 'TV Unit', h: 6, w: 6, d: 1.25),
//   FurnitureCatalogItem(
//     id: 'study_cabin',
//     name: 'Study Cabin',
//     h: 2.5,
//     w: 3,
//     d: 2,
//   ),
//   FurnitureCatalogItem(
//     id: 'book_shelf',
//     name: 'Book Shelf',
//     h: 2.5,
//     w: 3,
//     d: 1,
//   ),
// ];

// List<FurnitureCatalogItem> _catalogFor(String roomName) {
//   switch (roomName.toUpperCase().trim()) {
//     case 'LIVING ROOM':
//       return _livingRoomCatalog;
//     case 'MASTER BEDROOM':
//       return _masterBedroomCatalog;
//     case 'WASHROOM':
//       return _washroomCatalog;
//     case 'KITCHEN':
//       return _kitchenCatalog;
//     default:
//       return _defaultCatalog;
//   }
// }

// // ─────────────────────────────────────────────────────────────

// class QuoteStep3Screen extends StatefulWidget {
//   final Map<String, dynamic> quote;
//   final String organizationId;
//   final List<RoomItem> selectedRooms;

//   const QuoteStep3Screen({
//     super.key,
//     required this.quote,
//     required this.organizationId,
//     required this.selectedRooms,
//   });

//   @override
//   State<QuoteStep3Screen> createState() => _QuoteStep3ScreenState();
// }

// class _QuoteStep3ScreenState extends State<QuoteStep3Screen> {
//   String _dimType = 'standard';
//   late final Map<String, List<FurnitureUnit>> _roomFurnitureMap;

//   @override
//   void initState() {
//     super.initState();
//     _roomFurnitureMap = {
//       for (final r in widget.selectedRooms)
//         r.name: _catalogFor(r.name)
//             .map(
//               (item) => FurnitureUnit(
//                 name: item.name,
//                 defaultH: item.h,
//                 defaultW: item.w,
//                 defaultD: item.d,
//               ),
//             )
//             .toList(),
//     };
//     _prefillFromQuote();
//   }

//   void _prefillFromQuote() {
//     final config = widget.quote['config'];
//     if (config is! Map) return;
//     for (final entry in _roomFurnitureMap.entries) {
//       final roomKey = entry.key.toLowerCase().replaceAll(' ', '_');
//       final roomData = config[roomKey];
//       if (roomData is! Map) continue;
//       final items = roomData['items'];
//       if (items is! List) continue;
//       for (final unit in entry.value) {
//         final unitKey = unit.name.toLowerCase().replaceAll(' ', '_');
//         final match = items.firstWhere(
//           (i) =>
//               i['name']?.toString().toLowerCase().replaceAll(' ', '_') ==
//               unitKey,
//           orElse: () => null,
//         );
//         if (match == null) continue;
//         unit.selected = true;
//         unit.count = match['count'] ?? 1;
//         final dims = match['dimensions'];
//         if (dims is List && dims.isNotEmpty) {
//           unit.instances.clear();
//           for (final d in dims) {
//             final inst = UnitInstance(
//               defaultH: (d['height'] as num?)?.toDouble() ?? unit.defaultH,
//               defaultW: (d['width'] as num?)?.toDouble() ?? unit.defaultW,
//             );
//             unit.instances.add(inst);
//           }
//         }
//       }
//     }
//     setState(() {});
//   }

//   @override
//   void dispose() {
//     for (final units in _roomFurnitureMap.values) {
//       for (final u in units) {
//         for (final i in u.instances) i.dispose();
//       }
//     }
//     super.dispose();
//   }

//   Map<String, dynamic> _buildConfig() {
//     final config = <String, dynamic>{};
//     for (final entry in _roomFurnitureMap.entries) {
//       final roomKey = entry.key.toLowerCase().replaceAll(' ', '_');
//       final selected = entry.value.where((u) => u.selected).toList();
//       config[roomKey] = {
//         'count': widget.selectedRooms
//             .firstWhere(
//               (r) => r.name == entry.key,
//               orElse: () => RoomItem(name: entry.key),
//             )
//             .count,
//         'items': selected
//             .map(
//               (u) => {
//                 'name': u.name,
//                 'count': u.count,
//                 'dimensions': u.instances
//                     .map(
//                       (i) => {
//                         'height': num.tryParse(i.heightCtrl.text) ?? 0,
//                         'width': num.tryParse(i.widthCtrl.text) ?? 0,
//                       },
//                     )
//                     .toList(),
//               },
//             )
//             .toList(),
//       };
//     }
//     return config;
//   }

//   void _next() {
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (_) => QuoteStep4Screen(
//           quote: widget.quote,
//           organizationId: widget.organizationId,
//           config: _buildConfig(),
//           globalDimType: _dimType,
//         ),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.bgMain,
//       body: Column(
//         children: [
//           // ── Stepper header (TOP) ─────────────────────────
//           QuoteStepperHeader(
//             quote: widget.quote,
//             currentStep: 3,
//             onBack: () => Navigator.pop(context),
//           ),
//           // ── Dimension model bar (BELOW stepper) ─────────
//           _DimModelBar(
//             dimType: _dimType,
//             onChanged: (v) => setState(() => _dimType = v),
//           ),
//           // ── Room furniture cards ─────────────────────────
//           Expanded(
//             child: ListView(
//               padding: const EdgeInsets.all(16),
//               children: [
//                 for (final room in widget.selectedRooms)
//                   _RoomFurnitureCard(
//                     roomItem: room,
//                     units: _roomFurnitureMap[room.name] ?? [],
//                     dimType: _dimType,
//                     onChanged: () => setState(() {}),
//                   ),
//                 const SizedBox(height: 80),
//               ],
//             ),
//           ),
//           // ── Bottom bar ───────────────────────────────────
//           _BottomBar(
//             onBack: () => Navigator.pop(context),
//             onNext: _next,
//             label: 'STEP 4',
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ─────────────────────────────────────────────────────────────
// //  Dimension Model Bar  (below stepper, uses AppColors)
// // ─────────────────────────────────────────────────────────────
// class _DimModelBar extends StatelessWidget {
//   final String dimType;
//   final ValueChanged<String> onChanged;
//   const _DimModelBar({required this.dimType, required this.onChanged});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       decoration: const BoxDecoration(gradient: AppColors.gradient),
//       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//       child: Row(
//         children: [
//           // Label
//           const Text(
//             'DIMENSION MODEL',
//             style: TextStyle(
//               color: Colors.white,
//               fontWeight: FontWeight.w700,
//               fontSize: 12,
//               letterSpacing: 0.8,
//             ),
//           ),
//           const SizedBox(width: 4),
//           const Tooltip(
//             message:
//                 'Standard uses default dimensions. Customized lets you edit.',
//             child: Icon(Icons.info_outline, color: Colors.white60, size: 15),
//           ),
//           const Spacer(),
//           // Pill toggle
//           Container(
//             height: 34,
//             decoration: BoxDecoration(
//               color: Colors.white.withOpacity(0.15),
//               borderRadius: BorderRadius.circular(20),
//             ),
//             child: Row(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 _PillTab(
//                   label: 'Standard',
//                   active: dimType == 'standard',
//                   onTap: () => onChanged('standard'),
//                 ),
//                 _PillTab(
//                   label: 'Customized',
//                   active: dimType == 'customized',
//                   onTap: () => onChanged('customized'),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _PillTab extends StatelessWidget {
//   final String label;
//   final bool active;
//   final VoidCallback onTap;
//   const _PillTab({
//     required this.label,
//     required this.active,
//     required this.onTap,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: onTap,
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 150),
//         padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
//         decoration: BoxDecoration(
//           color: active ? Colors.white : Colors.transparent,
//           borderRadius: BorderRadius.circular(20),
//         ),
//         child: Text(
//           label,
//           style: TextStyle(
//             fontSize: 11,
//             fontWeight: FontWeight.w700,
//             letterSpacing: 0.3,
//             color: active ? AppColors.accentBlue : Colors.white,
//           ),
//         ),
//       ),
//     );
//   }
// }

// // ─────────────────────────────────────────────────────────────
// //  Per-room card with furniture grid
// // ─────────────────────────────────────────────────────────────
// class _RoomFurnitureCard extends StatelessWidget {
//   final RoomItem roomItem;
//   final List<FurnitureUnit> units;
//   final String dimType;
//   final VoidCallback onChanged;

//   const _RoomFurnitureCard({
//     required this.roomItem,
//     required this.units,
//     required this.dimType,
//     required this.onChanged,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 16),
//       decoration: BoxDecoration(
//         color: AppColors.bgSurface,
//         borderRadius: BorderRadius.circular(12),
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.accentBlue.withOpacity(0.06),
//             blurRadius: 12,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // Room header with gradient accent strip
//           Container(
//             decoration: const BoxDecoration(
//               gradient: AppColors.gradient,
//               borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
//             ),
//             padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
//             child: Row(
//               children: [
//                 Container(
//                   width: 26,
//                   height: 26,
//                   decoration: BoxDecoration(
//                     color: Colors.white.withOpacity(0.25),
//                     borderRadius: BorderRadius.circular(6),
//                   ),
//                   alignment: Alignment.center,
//                   child: Text(
//                     '${roomItem.count}',
//                     style: const TextStyle(
//                       color: Colors.white,
//                       fontWeight: FontWeight.w800,
//                       fontSize: 12,
//                     ),
//                   ),
//                 ),
//                 const SizedBox(width: 10),
//                 Text(
//                   roomItem.name,
//                   style: const TextStyle(
//                     color: Colors.white,
//                     fontWeight: FontWeight.w700,
//                     fontSize: 14,
//                     letterSpacing: 0.3,
//                   ),
//                 ),
//                 const Spacer(),
//                 Text(
//                   '${units.where((u) => u.selected).length}/${units.length} selected',
//                   style: TextStyle(
//                     color: Colors.white.withOpacity(0.75),
//                     fontSize: 11,
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           // Furniture grid — Wrap so each card sizes to its own content
//           Padding(
//             padding: const EdgeInsets.all(14),
//             child: LayoutBuilder(
//               builder: (context, constraints) {
//                 final width = constraints.maxWidth;
//                 // Card width: 1 col on narrow, 2 cols otherwise
//                 final cols = width < 420 ? 1 : 2;
//                 final cardWidth = (width - (cols - 1) * 10) / cols;
//                 return Wrap(
//                   spacing: 10,
//                   runSpacing: 10,
//                   children: [
//                     for (final unit in units)
//                       SizedBox(
//                         width: cardWidth,
//                         child: _FurnitureCard(
//                           unit: unit,
//                           dimType: dimType,
//                           onChanged: onChanged,
//                         ),
//                       ),
//                   ],
//                 );
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ─────────────────────────────────────────────────────────────
// //  Individual furniture card
// // ─────────────────────────────────────────────────────────────
// class _FurnitureCard extends StatelessWidget {
//   final FurnitureUnit unit;
//   final String dimType;
//   final VoidCallback onChanged;

//   const _FurnitureCard({
//     required this.unit,
//     required this.dimType,
//     required this.onChanged,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: () {
//         unit.selected = !unit.selected;
//         onChanged();
//       },
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 150),
//         padding: const EdgeInsets.all(10),
//         decoration: BoxDecoration(
//           color: unit.selected ? AppColors.bgItem : AppColors.bgCard,
//           borderRadius: BorderRadius.circular(10),
//           border: Border.all(
//             color: unit.selected
//                 ? AppColors.accentBlue
//                 : const Color(0xFFE2E8F0),
//             width: unit.selected ? 1.5 : 1,
//           ),
//         ),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Top row: checkbox + name + counter
//             Row(
//               children: [
//                 _Checkbox(selected: unit.selected),
//                 const SizedBox(width: 6),
//                 Expanded(
//                   child: Text(
//                     unit.name,
//                     style: TextStyle(
//                       fontSize: 10,
//                       fontWeight: FontWeight.w600,
//                       color: unit.selected
//                           ? AppColors.textPrimary
//                           : AppColors.textMuted,
//                       letterSpacing: 0.3,
//                     ),
//                     maxLines: 2,
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                 ),
//                 if (unit.selected) ...[
//                   _MiniCountBtn(
//                     icon: Icons.remove,
//                     onTap: () {
//                       if (unit.count > 1) {
//                         unit.count--;
//                         while (unit.instances.length > unit.count) {
//                           unit.instances.last.dispose();
//                           unit.instances.removeLast();
//                         }
//                         onChanged();
//                       }
//                     },
//                   ),
//                   Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 4),
//                     child: Text(
//                       '${unit.count}',
//                       style: const TextStyle(
//                         fontSize: 11,
//                         fontWeight: FontWeight.w700,
//                         color: AppColors.textPrimary,
//                       ),
//                     ),
//                   ),
//                   _MiniCountBtn(
//                     icon: Icons.add,
//                     onTap: () {
//                       unit.count++;
//                       unit.instances.add(
//                         UnitInstance(
//                           defaultH: unit.defaultH,
//                           defaultW: unit.defaultW,
//                         ),
//                       );
//                       onChanged();
//                     },
//                   ),
//                 ],
//               ],
//             ),
//             // Standard: single compact read-only chip — no repeat per instance
//             if (unit.selected && dimType == 'standard') ...[
//               const SizedBox(height: 8),
//               _DimChip(
//                 h: unit.defaultH % 1 == 0
//                     ? unit.defaultH.toInt().toString()
//                     : unit.defaultH.toString(),
//                 w: unit.defaultW % 1 == 0
//                     ? unit.defaultW.toInt().toString()
//                     : unit.defaultW.toString(),
//               ),
//             ],
//             // Customized: editable row per instance
//             if (unit.selected &&
//                 dimType == 'customized' &&
//                 unit.instances.isNotEmpty) ...[
//               const SizedBox(height: 8),
//               ...List.generate(
//                 unit.instances.length,
//                 (idx) => _DimFields(
//                   instance: unit.instances[idx],
//                   label: unit.count > 1 ? 'U${idx + 1}' : null,
//                 ),
//               ),
//             ],
//           ],
//         ),
//       ),
//     );
//   }
// }

// class _Checkbox extends StatelessWidget {
//   final bool selected;
//   const _Checkbox({required this.selected});

//   @override
//   Widget build(BuildContext context) => Container(
//     width: 16,
//     height: 16,
//     decoration: BoxDecoration(
//       color: selected ? AppColors.accentBlue : Colors.transparent,
//       borderRadius: BorderRadius.circular(4),
//       border: Border.all(
//         color: selected ? AppColors.accentBlue : const Color(0xFFCBD5E1),
//         width: 1.5,
//       ),
//     ),
//     child: selected
//         ? const Icon(Icons.check, color: Colors.white, size: 10)
//         : null,
//   );
// }

// class _MiniCountBtn extends StatelessWidget {
//   final IconData icon;
//   final VoidCallback onTap;
//   const _MiniCountBtn({required this.icon, required this.onTap});

//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         width: 18,
//         height: 18,
//         decoration: BoxDecoration(
//           color: AppColors.bgItem,
//           borderRadius: BorderRadius.circular(4),
//         ),
//         child: Icon(icon, size: 12, color: AppColors.accentBlue),
//       ),
//     );
//   }
// }

// // ── Compact read-only chip for standard mode ──────────────────
// class _DimChip extends StatelessWidget {
//   final String h;
//   final String w;
//   const _DimChip({required this.h, required this.w});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
//       decoration: BoxDecoration(
//         color: AppColors.bgSurface,
//         borderRadius: BorderRadius.circular(6),
//         border: Border.all(color: const Color(0xFFE2E8F0)),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           const Text(
//             'H',
//             style: TextStyle(
//               fontSize: 8,
//               fontWeight: FontWeight.w700,
//               color: Color(0xFF22C55E),
//             ),
//           ),
//           const SizedBox(width: 3),
//           Text(
//             h,
//             style: const TextStyle(
//               fontSize: 11,
//               fontWeight: FontWeight.w700,
//               color: AppColors.textPrimary,
//             ),
//           ),
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 6),
//             child: Text(
//               '×',
//               style: TextStyle(fontSize: 11, color: AppColors.textMuted),
//             ),
//           ),
//           const Text(
//             'W',
//             style: TextStyle(
//               fontSize: 8,
//               fontWeight: FontWeight.w700,
//               color: Color(0xFFF97316),
//             ),
//           ),
//           const SizedBox(width: 3),
//           Text(
//             w,
//             style: const TextStyle(
//               fontSize: 11,
//               fontWeight: FontWeight.w700,
//               color: AppColors.textPrimary,
//             ),
//           ),
//           Padding(
//             padding: const EdgeInsets.only(left: 6),
//             child: Text(
//               'ft',
//               style: TextStyle(fontSize: 8, color: AppColors.textMuted),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ── Editable dimension row for customized mode ─────────────────
// class _DimFields extends StatelessWidget {
//   final UnitInstance instance;
//   final String? label;

//   const _DimFields({required this.instance, this.label});

//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 6),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.end,
//         children: [
//           if (label != null)
//             Padding(
//               padding: const EdgeInsets.only(right: 4, bottom: 4),
//               child: Text(
//                 label!,
//                 style: const TextStyle(
//                   fontSize: 8,
//                   color: AppColors.textMuted,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//             ),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const Text(
//                   'H (ft)',
//                   style: TextStyle(
//                     fontSize: 8,
//                     fontWeight: FontWeight.w700,
//                     color: Color(0xFF22C55E),
//                     letterSpacing: 0.4,
//                   ),
//                 ),
//                 const SizedBox(height: 2),
//                 _DimTextField(ctrl: instance.heightCtrl),
//               ],
//             ),
//           ),
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 4),
//             child: Text(
//               '×',
//               style: TextStyle(fontSize: 12, color: AppColors.textMuted),
//             ),
//           ),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const Text(
//                   'W (ft)',
//                   style: TextStyle(
//                     fontSize: 8,
//                     fontWeight: FontWeight.w700,
//                     color: Color(0xFFF97316),
//                     letterSpacing: 0.4,
//                   ),
//                 ),
//                 const SizedBox(height: 2),
//                 _DimTextField(ctrl: instance.widthCtrl),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _DimTextField extends StatelessWidget {
//   final TextEditingController ctrl;
//   const _DimTextField({required this.ctrl});

//   @override
//   Widget build(BuildContext context) => TextField(
//     controller: ctrl,
//     keyboardType: const TextInputType.numberWithOptions(decimal: true),
//     inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d.]'))],
//     style: const TextStyle(
//       fontSize: 12,
//       fontWeight: FontWeight.w600,
//       color: AppColors.textPrimary,
//     ),
//     decoration: InputDecoration(
//       isDense: true,
//       contentPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
//       border: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(6),
//         borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
//       ),
//       enabledBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(6),
//         borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
//       ),
//       focusedBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(6),
//         borderSide: const BorderSide(color: AppColors.accentBlue),
//       ),
//       filled: true,
//       fillColor: AppColors.bgCard,
//     ),
//   );
// }

// class _DimDisplay extends StatelessWidget {
//   final String value;
//   const _DimDisplay({required this.value});

//   @override
//   Widget build(BuildContext context) => Container(
//     width: double.infinity,
//     padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
//     decoration: BoxDecoration(
//       color: AppColors.bgCard,
//       borderRadius: BorderRadius.circular(6),
//       border: Border.all(color: const Color(0xFFE2E8F0)),
//     ),
//     child: Text(
//       value,
//       style: const TextStyle(
//         fontSize: 13,
//         fontWeight: FontWeight.w700,
//         color: AppColors.textPrimary,
//       ),
//     ),
//   );
// }

// // ─────────────────────────────────────────────────────────────
// //  Bottom navigation bar
// // ─────────────────────────────────────────────────────────────
// class _BottomBar extends StatelessWidget {
//   final VoidCallback onBack;
//   final VoidCallback onNext;
//   final String label;

//   const _BottomBar({
//     required this.onBack,
//     required this.onNext,
//     required this.label,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       color: AppColors.bgSurface,
//       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//       child: Row(
//         children: [
//           Expanded(
//             child: OutlinedButton(
//               onPressed: onBack,
//               style: OutlinedButton.styleFrom(
//                 padding: const EdgeInsets.symmetric(vertical: 12),
//                 side: const BorderSide(color: Color(0xFFE2E8F0)),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//               ),
//               child: const Text(
//                 'BACK',
//                 style: TextStyle(
//                   color: AppColors.textSecond,
//                   fontWeight: FontWeight.w600,
//                   fontSize: 13,
//                   letterSpacing: 0.5,
//                 ),
//               ),
//             ),
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             flex: 2,
//             child: DecoratedBox(
//               decoration: BoxDecoration(
//                 gradient: AppColors.gradient,
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               child: ElevatedButton(
//                 onPressed: onNext,
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.transparent,
//                   shadowColor: Colors.transparent,
//                   foregroundColor: Colors.white,
//                   padding: const EdgeInsets.symmetric(vertical: 12),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                 ),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Text(
//                       label,
//                       style: const TextStyle(
//                         fontWeight: FontWeight.w700,
//                         fontSize: 13,
//                         letterSpacing: 0.5,
//                       ),
//                     ),
//                     const SizedBox(width: 6),
//                     const Icon(Icons.chevron_right, size: 18),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/quote_stepper_header.dart';
import 'quote_step2_screen.dart' show RoomItem;
import 'quote_step4_screen.dart';

// ── Models ───────────────────────────────────────────────────

class FurnitureCatalogItem {
  final String id;
  final String name;
  final double h;
  final double w;
  final double d;

  const FurnitureCatalogItem({
    required this.id,
    required this.name,
    required this.h,
    required this.w,
    required this.d,
  });
}

class FurnitureUnit {
  // CHANGE: carry the real catalog id alongside the display name.
  // Step 4 / the backend's PRODUCT_CATALOG lookup key off this id
  // (e.g. "grand_tv" for "TV Unit", "temple" for "Pooja Unit") — it is
  // NOT always a slug of `name`, so it must be threaded through
  // explicitly rather than derived later from the display string.
  final String id;
  final String name;
  final double defaultH;
  final double defaultW;
  final double defaultD;
  bool selected;
  int count;
  List<UnitInstance> instances;

  FurnitureUnit({
    required this.id,
    required this.name,
    required this.defaultH,
    required this.defaultW,
    required this.defaultD,
    this.selected = false,
    this.count = 1,
  }) : instances = [UnitInstance(defaultH: defaultH, defaultW: defaultW)];
}

class UnitInstance {
  final TextEditingController heightCtrl;
  final TextEditingController widthCtrl;

  UnitInstance({double defaultH = 0, double defaultW = 0})
    : heightCtrl = TextEditingController(
        text: defaultH > 0 ? defaultH.toString() : '',
      ),
      widthCtrl = TextEditingController(
        text: defaultW > 0 ? defaultW.toString() : '',
      );

  void dispose() {
    heightCtrl.dispose();
    widthCtrl.dispose();
  }
}

// ── Full Product Catalog ─────────────────────────────────────

const List<FurnitureCatalogItem> _livingRoomCatalog = [
  FurnitureCatalogItem(id: 'grand_tv', name: 'TV Unit', h: 6, w: 6, d: 1.25),
  FurnitureCatalogItem(id: 'wardrobe', name: 'Wardrobe', h: 7, w: 6, d: 2.5),
  FurnitureCatalogItem(
    id: 'crockery',
    name: 'Crockery Unit',
    h: 3,
    w: 6,
    d: 1.25,
  ),
  FurnitureCatalogItem(id: 'bar_unit', name: 'Bar Unit', h: 7, w: 3, d: 1.5),
  FurnitureCatalogItem(
    id: 'book_shelf',
    name: 'Book Shelf',
    h: 2.5,
    w: 3,
    d: 1,
  ),
  FurnitureCatalogItem(
    id: 'study_cabin',
    name: 'Study Cabin',
    h: 2.5,
    w: 3,
    d: 2,
  ),
  FurnitureCatalogItem(
    id: 'dressing_unit',
    name: 'Dressing Unit',
    h: 7,
    w: 3,
    d: 1,
  ),
  FurnitureCatalogItem(
    id: 'shoe_rack',
    name: 'Shoe Rack',
    h: 2,
    w: 2.5,
    d: 1.5,
  ),
  FurnitureCatalogItem(
    id: 'wallpaper',
    name: 'Wall Paper',
    h: 10,
    w: 10,
    d: 0.01,
  ),
  FurnitureCatalogItem(id: 'temple', name: 'Pooja Unit', h: 4, w: 5, d: 1.5),
  FurnitureCatalogItem(
    id: 'sofa_panel',
    name: 'Sofa Back Wall Panelling',
    h: 4,
    w: 10,
    d: 0.1,
  ),
  FurnitureCatalogItem(
    id: 'dining_panel',
    name: 'Dining Wall Panelling',
    h: 8,
    w: 6,
    d: 0.1,
  ),
  FurnitureCatalogItem(
    id: 'diamond_mirror',
    name: 'Diamond Mirror Wall',
    h: 8,
    w: 4,
    d: 0.5,
  ),
];

const List<FurnitureCatalogItem> _masterBedroomCatalog = [
  FurnitureCatalogItem(id: 'grand_tv', name: 'TV Unit', h: 6, w: 6, d: 1.25),
  FurnitureCatalogItem(id: 'wardrobe', name: 'Wardrobe', h: 7, w: 6, d: 2.5),
  FurnitureCatalogItem(
    id: 'crockery',
    name: 'Crockery Unit',
    h: 3,
    w: 6,
    d: 1.25,
  ),
  FurnitureCatalogItem(id: 'loft', name: 'Loft', h: 3, w: 7, d: 2),
  FurnitureCatalogItem(
    id: 'book_shelf',
    name: 'Book Shelf',
    h: 2.5,
    w: 3,
    d: 1,
  ),
  FurnitureCatalogItem(
    id: 'study_cabin',
    name: 'Study Cabin',
    h: 2.5,
    w: 3,
    d: 2,
  ),
  FurnitureCatalogItem(
    id: 'dressing_unit',
    name: 'Dressing Unit',
    h: 7,
    w: 3,
    d: 1,
  ),
  FurnitureCatalogItem(id: 'bed', name: 'Bed', h: 1.5, w: 6, d: 6),
  FurnitureCatalogItem(
    id: 'bed_back_fabric',
    name: 'Bed Back Rest with Fabric',
    h: 3,
    w: 6,
    d: 0.25,
  ),
  FurnitureCatalogItem(
    id: 'wallpaper',
    name: 'Wall Paper',
    h: 10,
    w: 10,
    d: 0.01,
  ),
  FurnitureCatalogItem(
    id: 'sofa_panel',
    name: 'Sofa Back Wall Panelling',
    h: 4,
    w: 10,
    d: 0.1,
  ),
  FurnitureCatalogItem(
    id: 'shoe_rack',
    name: 'Shoe Rack',
    h: 2,
    w: 2.5,
    d: 1.5,
  ),
  FurnitureCatalogItem(
    id: 'dining_panel',
    name: 'Dining Wall Panelling',
    h: 8,
    w: 6,
    d: 0.1,
  ),
  FurnitureCatalogItem(
    id: 'side_table',
    name: 'Side Table',
    h: 1.5,
    w: 1.5,
    d: 1.5,
  ),
  FurnitureCatalogItem(
    id: 'work_table',
    name: 'Working Table',
    h: 2.5,
    w: 4,
    d: 2,
  ),
  FurnitureCatalogItem(id: 'temple', name: 'Pooja Unit', h: 4, w: 5, d: 1.5),
  FurnitureCatalogItem(
    id: 'diamond_mirror',
    name: 'Diamond Mirror Wall',
    h: 8,
    w: 4,
    d: 0.5,
  ),
];

const List<FurnitureCatalogItem> _washroomCatalog = [
  FurnitureCatalogItem(
    id: 'vanity',
    name: 'Vanity Below Handwash Counter',
    h: 2,
    w: 3,
    d: 1.75,
  ),
  FurnitureCatalogItem(
    id: 'mirror_shelf',
    name: 'Mirror with Shelfs Behind',
    h: 3,
    w: 2,
    d: 0.5,
  ),
  FurnitureCatalogItem(
    id: 'shower_partition',
    name: 'Shower Glass Partition',
    h: 7,
    w: 3,
    d: 0.03,
  ),
  FurnitureCatalogItem(id: 'grand_tv', name: 'TV Unit', h: 6, w: 6, d: 1.25),
  FurnitureCatalogItem(
    id: 'dressing_unit',
    name: 'Dressing Unit',
    h: 7,
    w: 3,
    d: 1,
  ),
  FurnitureCatalogItem(
    id: 'wallpaper',
    name: 'Wall Paper',
    h: 10,
    w: 10,
    d: 0.01,
  ),
  FurnitureCatalogItem(id: 'wardrobe', name: 'Wardrobe', h: 7, w: 6, d: 2.5),
  FurnitureCatalogItem(
    id: 'crockery',
    name: 'Crockery Unit',
    h: 3,
    w: 6,
    d: 1.25,
  ),
  FurnitureCatalogItem(
    id: 'shoe_rack',
    name: 'Shoe Rack',
    h: 2,
    w: 2.5,
    d: 1.5,
  ),
  FurnitureCatalogItem(id: 'loft', name: 'Loft', h: 3, w: 7, d: 2),
  FurnitureCatalogItem(id: 'dressing', name: 'Dressing', h: 6, w: 2, d: 1),
  FurnitureCatalogItem(id: 'book_shelf', name: 'Book Shelf', h: 7, w: 3, d: 1),
  FurnitureCatalogItem(id: 'temple', name: 'Pooja Unit', h: 4, w: 5, d: 1.5),
];

const List<FurnitureCatalogItem> _kitchenCatalog = [
  FurnitureCatalogItem(
    id: 'base_cabinets',
    name: 'Base Cabinets',
    h: 2.5,
    w: 5,
    d: 2,
  ),
  FurnitureCatalogItem(
    id: 'wall_cabinets',
    name: 'Wall Cabinets',
    h: 2.5,
    w: 5,
    d: 1,
  ),
  FurnitureCatalogItem(
    id: 'tall_cabinets',
    name: 'Tall Cabinets',
    h: 7,
    w: 2,
    d: 2,
  ),
  FurnitureCatalogItem(
    id: 'breakfast_counter',
    name: 'Breakfast Counter',
    h: 3,
    w: 5,
    d: 1.75,
  ),
  FurnitureCatalogItem(id: 'loft', name: 'Loft', h: 3, w: 7, d: 2),
  FurnitureCatalogItem(
    id: 'study_cabin',
    name: 'Study Cabin',
    h: 2.5,
    w: 3,
    d: 2,
  ),
  FurnitureCatalogItem(
    id: 'dressing_unit',
    name: 'Dressing Unit',
    h: 7,
    w: 3,
    d: 1,
  ),
  FurnitureCatalogItem(
    id: 'dining_panel',
    name: 'Dining Wall Panelling',
    h: 8,
    w: 6,
    d: 0.1,
  ),
  FurnitureCatalogItem(id: 'temple', name: 'Pooja Unit', h: 4, w: 5, d: 1.5),
  FurnitureCatalogItem(
    id: 'shoe_rack',
    name: 'Shoe Rack',
    h: 2,
    w: 2.5,
    d: 1.25,
  ),
  FurnitureCatalogItem(
    id: 'mirror_shelf',
    name: 'Mirror with Shelfs Behind',
    h: 3,
    w: 2,
    d: 0.5,
  ),
  FurnitureCatalogItem(
    id: 'shower_partition',
    name: 'Shower Glass Partition',
    h: 7,
    w: 3,
    d: 1,
  ),
  FurnitureCatalogItem(id: 'wardrobe', name: 'Wardrobe', h: 7, w: 6, d: 2.5),
  FurnitureCatalogItem(
    id: 'wallpaper',
    name: 'Wall Paper',
    h: 10,
    w: 10,
    d: 0.01,
  ),
  FurnitureCatalogItem(id: 'grand_tv', name: 'TV Unit', h: 6, w: 6, d: 1.25),
  FurnitureCatalogItem(
    id: 'crockery',
    name: 'Crockery Unit',
    h: 3,
    w: 6,
    d: 1.25,
  ),
  FurnitureCatalogItem(id: 'dressing', name: 'Dressing', h: 6, w: 2, d: 1),
  FurnitureCatalogItem(id: 'book_shelf', name: 'Book Shelf', h: 7, w: 3, d: 1),
];

// Fallback catalog
const List<FurnitureCatalogItem> _defaultCatalog = [
  FurnitureCatalogItem(id: 'wardrobe', name: 'Wardrobe', h: 7, w: 6, d: 2.5),
  FurnitureCatalogItem(id: 'grand_tv', name: 'TV Unit', h: 6, w: 6, d: 1.25),
  FurnitureCatalogItem(
    id: 'study_cabin',
    name: 'Study Cabin',
    h: 2.5,
    w: 3,
    d: 2,
  ),
  FurnitureCatalogItem(
    id: 'book_shelf',
    name: 'Book Shelf',
    h: 2.5,
    w: 3,
    d: 1,
  ),
];

List<FurnitureCatalogItem> _catalogFor(String roomName) {
  switch (roomName.toUpperCase().trim()) {
    case 'LIVING ROOM':
      return _livingRoomCatalog;
    case 'MASTER BEDROOM':
      return _masterBedroomCatalog;
    case 'WASHROOM':
      return _washroomCatalog;
    case 'KITCHEN':
      return _kitchenCatalog;
    default:
      return _defaultCatalog;
  }
}

// ─────────────────────────────────────────────────────────────

class QuoteStep3Screen extends StatefulWidget {
  final Map<String, dynamic> quote;
  final String organizationId;
  final List<RoomItem> selectedRooms;

  const QuoteStep3Screen({
    super.key,
    required this.quote,
    required this.organizationId,
    required this.selectedRooms,
  });

  @override
  State<QuoteStep3Screen> createState() => _QuoteStep3ScreenState();
}

class _QuoteStep3ScreenState extends State<QuoteStep3Screen> {
  String _dimType = 'standard';
  late final Map<String, List<FurnitureUnit>> _roomFurnitureMap;

  @override
  void initState() {
    super.initState();
    _roomFurnitureMap = {
      for (final r in widget.selectedRooms)
        r.name: _catalogFor(r.name)
            .map(
              (item) => FurnitureUnit(
                // CHANGE: thread the catalog id through — previously
                // dropped here, which was the root cause of Step 4
                // having no reliable prodId to send back to the backend.
                id: item.id,
                name: item.name,
                defaultH: item.h,
                defaultW: item.w,
                defaultD: item.d,
              ),
            )
            .toList(),
    };
    _prefillFromQuote();
  }

  void _prefillFromQuote() {
    final config = widget.quote['config'];
    if (config is! Map) return;
    for (final entry in _roomFurnitureMap.entries) {
      final roomKey = entry.key.toLowerCase().replaceAll(' ', '_');
      final roomData = config[roomKey];
      if (roomData is! Map) continue;
      final items = roomData['items'];
      if (items is! List) continue;
      for (final unit in entry.value) {
        // CHANGE: prefer matching a previously-saved item by its
        // catalog id (if present) so re-opening a draft quote is
        // robust even if `name` formatting ever drifts. Falls back
        // to matching by name for older drafts that predate id-tagging.
        final match = items.firstWhere((i) {
          final savedId = i['id']?.toString();
          if (savedId != null && savedId.isNotEmpty) {
            return savedId == unit.id;
          }
          final unitKey = unit.name.toLowerCase().replaceAll(' ', '_');
          return i['name']?.toString().toLowerCase().replaceAll(' ', '_') ==
              unitKey;
        }, orElse: () => null);
        if (match == null) continue;
        unit.selected = true;
        unit.count = match['count'] ?? 1;
        final dims = match['dimensions'];
        if (dims is List && dims.isNotEmpty) {
          unit.instances.clear();
          for (final d in dims) {
            final inst = UnitInstance(
              defaultH: (d['height'] as num?)?.toDouble() ?? unit.defaultH,
              defaultW: (d['width'] as num?)?.toDouble() ?? unit.defaultW,
            );
            unit.instances.add(inst);
          }
        }
      }
    }
    setState(() {});
  }

  @override
  void dispose() {
    for (final units in _roomFurnitureMap.values) {
      for (final u in units) {
        for (final i in u.instances) i.dispose();
      }
    }
    super.dispose();
  }

  Map<String, dynamic> _buildConfig() {
    final config = <String, dynamic>{};
    for (final entry in _roomFurnitureMap.entries) {
      final roomKey = entry.key.toLowerCase().replaceAll(' ', '_');
      final selected = entry.value.where((u) => u.selected).toList();
      config[roomKey] = {
        'count': widget.selectedRooms
            .firstWhere(
              (r) => r.name == entry.key,
              orElse: () => RoomItem(name: entry.key),
            )
            .count,
        'items': selected
            .map(
              (u) => {
                // CHANGE: include the real catalog id alongside name.
                // Step 4 (_buildGroupsFromConfig) reads item['id'] first
                // and only falls back to slugifying `name` if absent —
                // sending it here means Step 4 always gets the exact
                // id your backend's PRODUCT_CATALOG lookup expects
                // (e.g. "grand_tv", "temple", "bed_back_fabric"),
                // instead of a guessed slug that can silently mismatch.
                'id': u.id,
                'name': u.name,
                'count': u.count,
                'dimensions': u.instances
                    .map(
                      (i) => {
                        'height': num.tryParse(i.heightCtrl.text) ?? 0,
                        'width': num.tryParse(i.widthCtrl.text) ?? 0,
                      },
                    )
                    .toList(),
              },
            )
            .toList(),
      };
    }
    return config;
  }

  void _next() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QuoteStep4Screen(
          quote: widget.quote,
          organizationId: widget.organizationId,
          config: _buildConfig(),
          globalDimType: _dimType,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgMain,
      body: Column(
        children: [
          // ── Stepper header (TOP) ─────────────────────────
          QuoteStepperHeader(
            quote: widget.quote,
            currentStep: 3,
            onBack: () => Navigator.pop(context),
          ),
          // ── Dimension model bar (BELOW stepper) ─────────
          _DimModelBar(
            dimType: _dimType,
            onChanged: (v) => setState(() => _dimType = v),
          ),
          // ── Room furniture cards ─────────────────────────
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final room in widget.selectedRooms)
                  _RoomFurnitureCard(
                    roomItem: room,
                    units: _roomFurnitureMap[room.name] ?? [],
                    dimType: _dimType,
                    onChanged: () => setState(() {}),
                  ),
                const SizedBox(height: 80),
              ],
            ),
          ),
          // ── Bottom bar ───────────────────────────────────
          _BottomBar(
            onBack: () => Navigator.pop(context),
            onNext: _next,
            label: 'STEP 4',
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  Dimension Model Bar  (below stepper, uses AppColors)
// ─────────────────────────────────────────────────────────────
class _DimModelBar extends StatelessWidget {
  final String dimType;
  final ValueChanged<String> onChanged;
  const _DimModelBar({required this.dimType, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.gradient),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          // Label — wrapped in Flexible so a narrow screen can't
          // force the pill toggle off the right edge.
          const Flexible(
            child: Text(
              'DIMENSION MODEL',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 12,
                letterSpacing: 0.8,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
          const SizedBox(width: 4),
          const Tooltip(
            message:
                'Standard uses default dimensions. Customized lets you edit.',
            child: Icon(Icons.info_outline, color: Colors.white60, size: 15),
          ),
          const Spacer(),
          // Pill toggle
          Container(
            height: 34,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _PillTab(
                  label: 'Standard',
                  active: dimType == 'standard',
                  onTap: () => onChanged('standard'),
                ),
                _PillTab(
                  label: 'Customized',
                  active: dimType == 'customized',
                  onTap: () => onChanged('customized'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PillTab extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _PillTab({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: active ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.3,
            color: active ? AppColors.accentBlue : Colors.white,
          ),
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  Per-room card with furniture grid
// ─────────────────────────────────────────────────────────────
class _RoomFurnitureCard extends StatelessWidget {
  final RoomItem roomItem;
  final List<FurnitureUnit> units;
  final String dimType;
  final VoidCallback onChanged;

  const _RoomFurnitureCard({
    required this.roomItem,
    required this.units,
    required this.dimType,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.accentBlue.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Room header with gradient accent strip
          Container(
            decoration: const BoxDecoration(
              gradient: AppColors.gradient,
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            child: Row(
              children: [
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.25),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '${roomItem.count}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                // Room name — Flexible + ellipsis so a long room name
                // can't collide with the "selected" count on the right.
                Flexible(
                  child: Text(
                    roomItem.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      letterSpacing: 0.3,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
                const Spacer(),
                Text(
                  '${units.where((u) => u.selected).length}/${units.length} selected',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.75),
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ],
            ),
          ),
          // Furniture grid — Wrap so each card sizes to its own content
          Padding(
            padding: const EdgeInsets.all(14),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                // Card width: 1 col on narrow, 2 cols otherwise
                final cols = width < 420 ? 1 : 2;
                final cardWidth = (width - (cols - 1) * 10) / cols;
                return Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final unit in units)
                      SizedBox(
                        width: cardWidth,
                        child: _FurnitureCard(
                          unit: unit,
                          dimType: dimType,
                          onChanged: onChanged,
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
//  Individual furniture card
// ─────────────────────────────────────────────────────────────
class _FurnitureCard extends StatelessWidget {
  final FurnitureUnit unit;
  final String dimType;
  final VoidCallback onChanged;

  const _FurnitureCard({
    required this.unit,
    required this.dimType,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        unit.selected = !unit.selected;
        onChanged();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: unit.selected ? AppColors.bgItem : AppColors.bgCard,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: unit.selected
                ? AppColors.accentBlue
                : const Color(0xFFE2E8F0),
            width: unit.selected ? 1.5 : 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top row: checkbox + name + counter
            // Wrapped count controls in a Flexible-friendly layout:
            // name takes remaining space and ellipsizes; the counter
            // group never gets pushed past the card's right edge
            // because Expanded already owns all the slack.
            Row(
              children: [
                _Checkbox(selected: unit.selected),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    unit.name,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: unit.selected
                          ? AppColors.textPrimary
                          : AppColors.textMuted,
                      letterSpacing: 0.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (unit.selected) ...[
                  _MiniCountBtn(
                    icon: Icons.remove,
                    onTap: () {
                      if (unit.count > 1) {
                        unit.count--;
                        while (unit.instances.length > unit.count) {
                          unit.instances.last.dispose();
                          unit.instances.removeLast();
                        }
                        onChanged();
                      }
                    },
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      '${unit.count}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  _MiniCountBtn(
                    icon: Icons.add,
                    onTap: () {
                      unit.count++;
                      unit.instances.add(
                        UnitInstance(
                          defaultH: unit.defaultH,
                          defaultW: unit.defaultW,
                        ),
                      );
                      onChanged();
                    },
                  ),
                ],
              ],
            ),
            // Standard: single compact read-only chip — no repeat per instance
            if (unit.selected && dimType == 'standard') ...[
              const SizedBox(height: 8),
              _DimChip(
                h: unit.defaultH % 1 == 0
                    ? unit.defaultH.toInt().toString()
                    : unit.defaultH.toString(),
                w: unit.defaultW % 1 == 0
                    ? unit.defaultW.toInt().toString()
                    : unit.defaultW.toString(),
              ),
            ],
            // Customized: editable row per instance
            if (unit.selected &&
                dimType == 'customized' &&
                unit.instances.isNotEmpty) ...[
              const SizedBox(height: 8),
              ...List.generate(
                unit.instances.length,
                (idx) => _DimFields(
                  instance: unit.instances[idx],
                  label: unit.count > 1 ? 'U${idx + 1}' : null,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Checkbox extends StatelessWidget {
  final bool selected;
  const _Checkbox({required this.selected});

  @override
  Widget build(BuildContext context) => Container(
    width: 16,
    height: 16,
    decoration: BoxDecoration(
      color: selected ? AppColors.accentBlue : Colors.transparent,
      borderRadius: BorderRadius.circular(4),
      border: Border.all(
        color: selected ? AppColors.accentBlue : const Color(0xFFCBD5E1),
        width: 1.5,
      ),
    ),
    child: selected
        ? const Icon(Icons.check, color: Colors.white, size: 10)
        : null,
  );
}

class _MiniCountBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _MiniCountBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 18,
        height: 18,
        decoration: BoxDecoration(
          color: AppColors.bgItem,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Icon(icon, size: 12, color: AppColors.accentBlue),
      ),
    );
  }
}

// ── Compact read-only chip for standard mode ──────────────────
class _DimChip extends StatelessWidget {
  final String h;
  final String w;
  const _DimChip({required this.h, required this.w});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'H',
            style: TextStyle(
              fontSize: 8,
              fontWeight: FontWeight.w700,
              color: Color(0xFF22C55E),
            ),
          ),
          const SizedBox(width: 3),
          Text(
            h,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              '×',
              style: TextStyle(fontSize: 11, color: AppColors.textMuted),
            ),
          ),
          const Text(
            'W',
            style: TextStyle(
              fontSize: 8,
              fontWeight: FontWeight.w700,
              color: Color(0xFFF97316),
            ),
          ),
          const SizedBox(width: 3),
          Text(
            w,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 6),
            child: Text(
              'ft',
              style: TextStyle(fontSize: 8, color: AppColors.textMuted),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Editable dimension row for customized mode ─────────────────
class _DimFields extends StatelessWidget {
  final UnitInstance instance;
  final String? label;

  const _DimFields({required this.instance, this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (label != null)
            Padding(
              padding: const EdgeInsets.only(right: 4, bottom: 4),
              child: Text(
                label!,
                style: const TextStyle(
                  fontSize: 8,
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'H (ft)',
                  style: TextStyle(
                    fontSize: 8,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF22C55E),
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 2),
                _DimTextField(ctrl: instance.heightCtrl),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              '×',
              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'W (ft)',
                  style: TextStyle(
                    fontSize: 8,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFF97316),
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 2),
                _DimTextField(ctrl: instance.widthCtrl),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DimTextField extends StatelessWidget {
  final TextEditingController ctrl;
  const _DimTextField({required this.ctrl});

  @override
  Widget build(BuildContext context) => TextField(
    controller: ctrl,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d.]'))],
    style: const TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: AppColors.textPrimary,
    ),
    decoration: InputDecoration(
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(6),
        borderSide: const BorderSide(color: AppColors.accentBlue),
      ),
      filled: true,
      fillColor: AppColors.bgCard,
    ),
  );
}

class _DimDisplay extends StatelessWidget {
  final String value;
  const _DimDisplay({required this.value});

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
    decoration: BoxDecoration(
      color: AppColors.bgCard,
      borderRadius: BorderRadius.circular(6),
      border: Border.all(color: const Color(0xFFE2E8F0)),
    ),
    child: Text(
      value,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
    ),
  );
}

// ─────────────────────────────────────────────────────────────
//  Bottom navigation bar
// ─────────────────────────────────────────────────────────────
class _BottomBar extends StatelessWidget {
  final VoidCallback onBack;
  final VoidCallback onNext;
  final String label;

  const _BottomBar({
    required this.onBack,
    required this.onNext,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.bgSurface,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: onBack,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
                side: const BorderSide(color: Color(0xFFE2E8F0)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'BACK',
                style: TextStyle(
                  color: AppColors.textSecond,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.circular(10),
              ),
              child: ElevatedButton(
                onPressed: onNext,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(Icons.chevron_right, size: 18),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
