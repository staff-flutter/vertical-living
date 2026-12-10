// import 'package:flutter/material.dart';
// import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/quote_stepper_header.dart';
// import 'quote_step3_screen.dart';

// // Room model with count
// class RoomItem {
//   final String name;
//   bool selected;
//   int count;

//   RoomItem({required this.name, this.selected = false, this.count = 1});
// }

// class QuoteStep2Screen extends StatefulWidget {
//   final Map<String, dynamic> quote;
//   final String organizationId;

//   const QuoteStep2Screen({
//     super.key,
//     required this.quote,
//     required this.organizationId,
//   });

//   @override
//   State<QuoteStep2Screen> createState() => _QuoteStep2ScreenState();
// }

// class _QuoteStep2ScreenState extends State<QuoteStep2Screen> {
//   late List<RoomItem> _rooms;

//   @override
//   void initState() {
//     super.initState();
//     _rooms = _buildRoomsFromBhk(widget.quote['bhk'] ?? '2 BHK');
//     _prefillFromQuote();
//   }

//   List<RoomItem> _buildRoomsFromBhk(String bhk) {
//     // Base rooms always present
//     final rooms = [
//       RoomItem(name: 'LIVING ROOM'),
//       RoomItem(name: 'KITCHEN'),
//       RoomItem(name: 'MASTER BEDROOM'),
//       RoomItem(name: 'WASHROOM'),
//     ];

//     // Add extra bedrooms based on BHK
//     final extra = <String>[];
//     if (bhk.contains('2')) extra.add('BEDROOM 2');
//     if (bhk.contains('3')) extra.addAll(['BEDROOM 2', 'BEDROOM 3']);
//     if (bhk.contains('4'))
//       extra.addAll(['BEDROOM 2', 'BEDROOM 3', 'BEDROOM 4']);
//     if (bhk == 'Villa')
//       extra.addAll(['BEDROOM 2', 'BEDROOM 3', 'STUDY ROOM', 'POOJA ROOM']);

//     for (final e in extra) {
//       rooms.add(RoomItem(name: e));
//     }
//     return rooms;
//   }

//   void _prefillFromQuote() {
//     final config = widget.quote['config'];
//     if (config is! Map) return;
//     for (final room in _rooms) {
//       final key = room.name.toLowerCase().replaceAll(' ', '_');
//       if (config.containsKey(key)) {
//         room.selected = true;
//         room.count = config[key]['count'] ?? 1;
//       }
//     }
//     setState(() {});
//   }

//   int get _definedCount => _rooms.where((r) => r.selected).length;

//   void _proceed() {
//     final selected = _rooms.where((r) => r.selected).toList();
//     if (selected.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('Please select at least one room'),
//           behavior: SnackBarBehavior.floating,
//         ),
//       );
//       return;
//     }
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (_) => QuoteStep3Screen(
//           quote: widget.quote,
//           organizationId: widget.organizationId,
//           selectedRooms: selected,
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
//           QuoteStepperHeader(
//             quote: widget.quote,
//             currentStep: 2,
//             onBack: () => Navigator.pop(context),
//           ),
//           Expanded(
//             child: Column(
//               children: [
//                 const SizedBox(height: 28),
//                 const Text(
//                   'ROOM SELECTION',
//                   style: TextStyle(
//                     fontSize: 16,
//                     fontWeight: FontWeight.w700,
//                     letterSpacing: 1.2,
//                     color: Color(0xFF343D49),
//                   ),
//                 ),
//                 const SizedBox(height: 24),
//                 // room grid
//                 Expanded(
//                   child: Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 24),
//                     child: GridView.builder(
//                       gridDelegate:
//                           const SliverGridDelegateWithFixedCrossAxisCount(
//                             crossAxisCount: 4,
//                             crossAxisSpacing: 16,
//                             mainAxisSpacing: 16,
//                             childAspectRatio: 3.5,
//                           ),
//                       itemCount: _rooms.length,
//                       itemBuilder: (_, i) => _RoomCard(
//                         room: _rooms[i],
//                         onChanged: () => setState(() {}),
//                       ),
//                     ),
//                   ),
//                 ),
//                 // bottom bar
//                 _BottomBar(
//                   definedCount: _definedCount,
//                   onBack: () => Navigator.pop(context),
//                   onNext: _proceed,
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _RoomCard extends StatelessWidget {
//   final RoomItem room;
//   final VoidCallback onChanged;

//   const _RoomCard({required this.room, required this.onChanged});

//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: () {
//         room.selected = !room.selected;
//         if (room.selected && room.count == 0) room.count = 1;
//         onChanged();
//       },
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 150),
//         padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 0),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(10),
//           border: Border.all(
//             color: room.selected
//                 ? const Color(0xFF5B89FF)
//                 : const Color(0xFFE2E8F0),
//             width: room.selected ? 2 : 1,
//           ),
//         ),
//         child: Row(
//           children: [
//             // checkbox
//             Container(
//               width: 20,
//               height: 20,
//               decoration: BoxDecoration(
//                 color: room.selected
//                     ? const Color(0xFF5B89FF)
//                     : Colors.transparent,
//                 shape: BoxShape.circle,
//                 border: Border.all(
//                   color: room.selected
//                       ? const Color(0xFF5B89FF)
//                       : const Color(0xFFCBD5E1),
//                   width: 1.5,
//                 ),
//               ),
//               child: room.selected
//                   ? const Icon(Icons.check, color: Colors.white, size: 12)
//                   : null,
//             ),
//             const SizedBox(width: 10),
//             Expanded(
//               child: Text(
//                 room.name,
//                 style: TextStyle(
//                   fontSize: 12,
//                   fontWeight: FontWeight.w600,
//                   color: room.selected
//                       ? const Color(0xFF343D49)
//                       : const Color(0xFF94A3B8),
//                   letterSpacing: 0.3,
//                 ),
//               ),
//             ),
//             // counter (only if selected)
//             if (room.selected) ...[
//               _CountButton(
//                 icon: Icons.remove,
//                 onTap: () {
//                   if (room.count > 1) {
//                     room.count--;
//                     onChanged();
//                   }
//                 },
//               ),
//               Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 8),
//                 child: Text(
//                   '${room.count}',
//                   style: const TextStyle(
//                     fontWeight: FontWeight.w600,
//                     fontSize: 13,
//                     color: Color(0xFF343D49),
//                   ),
//                 ),
//               ),
//               _CountButton(
//                 icon: Icons.add,
//                 onTap: () {
//                   room.count++;
//                   onChanged();
//                 },
//               ),
//             ],
//           ],
//         ),
//       ),
//     );
//   }
// }

// class _CountButton extends StatelessWidget {
//   final IconData icon;
//   final VoidCallback onTap;
//   const _CountButton({required this.icon, required this.onTap});

//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         width: 24,
//         height: 24,
//         decoration: BoxDecoration(
//           color: const Color(0xFFF1F5FF),
//           borderRadius: BorderRadius.circular(6),
//         ),
//         child: Icon(icon, size: 14, color: const Color(0xFF5B89FF)),
//       ),
//     );
//   }
// }

// class _BottomBar extends StatelessWidget {
//   final int definedCount;
//   final VoidCallback onBack;
//   final VoidCallback onNext;
//   const _BottomBar({
//     required this.definedCount,
//     required this.onBack,
//     required this.onNext,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       color: Colors.white,
//       padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
//       child: Row(
//         children: [
//           Text(
//             '$definedCount AREA${definedCount == 1 ? '' : 'S'} DEFINED',
//             style: const TextStyle(
//               fontSize: 12,
//               fontWeight: FontWeight.w600,
//               color: Color(0xFF64748B),
//             ),
//           ),
//           const Spacer(),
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
//                 fontSize: 13,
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
//             child: const Row(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Text(
//                   'STEP 3',
//                   style: TextStyle(
//                     fontWeight: FontWeight.w700,
//                     fontSize: 13,
//                     letterSpacing: 0.5,
//                   ),
//                 ),
//                 SizedBox(width: 6),
//                 Icon(Icons.chevron_right, size: 18),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:vertical_living/views/ProjectsDrawer/Quote%20Engine.dart/quote_stepper_header.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'quote_step3_screen.dart';

// Room model with count
class RoomItem {
  final String name;
  bool selected;
  int count;

  RoomItem({required this.name, this.selected = false, this.count = 1});
}

class QuoteStep2Screen extends StatefulWidget {
  final Map<String, dynamic> quote;
  final String organizationId;

  const QuoteStep2Screen({
    super.key,
    required this.quote,
    required this.organizationId,
  });

  @override
  State<QuoteStep2Screen> createState() => _QuoteStep2ScreenState();
}

class _QuoteStep2ScreenState extends State<QuoteStep2Screen> {
  late List<RoomItem> _rooms;

  @override
  void initState() {
    super.initState();
    _rooms = _buildRoomsFromBhk(widget.quote['bhk'] ?? '2 BHK');
    _prefillFromQuote();
  }

  List<RoomItem> _buildRoomsFromBhk(String bhk) {
    // Base rooms always present
    final rooms = [
      RoomItem(name: 'Living Room'),
      RoomItem(name: 'Kitchen'),
      RoomItem(name: 'Master Bedroom'),
      RoomItem(name: 'Washroom'),
    ];

    // Add extra bedrooms based on BHK
    final extra = <String>[];
    if (bhk.contains('2')) extra.add('Bedroom 2');
    if (bhk.contains('3')) extra.addAll(['Bedroom 2', 'Bedroom 3']);
    if (bhk.contains('4')) {
      extra.addAll(['Bedroom 2', 'Bedroom 3', 'Bedroom 4']);
    }
    if (bhk == 'Villa') {
      extra.addAll(['Bedroom 2', 'Bedroom 3', 'Study Room', 'Pooja Room']);
    }

    for (final e in extra) {
      rooms.add(RoomItem(name: e));
    }
    return rooms;
  }

  void _prefillFromQuote() {
    final config = widget.quote['config'];
    if (config is! Map) return;
    for (final room in _rooms) {
      final key = room.name.toLowerCase().replaceAll(' ', '_');
      if (config.containsKey(key)) {
        room.selected = true;
        room.count = config[key]['count'] ?? 1;
      }
    }
    setState(() {});
  }

  int get _definedCount => _rooms.where((r) => r.selected).length;

  void _proceed() {
    final selected = _rooms.where((r) => r.selected).toList();
    if (selected.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please select at least one room'),
          backgroundColor: AppColors.accentBlue,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QuoteStep3Screen(
          quote: widget.quote,
          organizationId: widget.organizationId,
          selectedRooms: selected,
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
          QuoteStepperHeader(
            quote: widget.quote,
            currentStep: 2,
            onBack: () => Navigator.pop(context),
          ),
          Expanded(
            child: Column(
              children: [
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Room selection',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Pick the areas this quote should cover',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecond,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // room list
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                    itemCount: _rooms.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) => _RoomCard(
                      room: _rooms[i],
                      onChanged: () => setState(() {}),
                    ),
                  ),
                ),
                // bottom bar
                _BottomBar(
                  definedCount: _definedCount,
                  onBack: () => Navigator.pop(context),
                  onNext: _proceed,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RoomCard extends StatelessWidget {
  final RoomItem room;
  final VoidCallback onChanged;

  const _RoomCard({required this.room, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        room.selected = !room.selected;
        if (room.selected && room.count == 0) room.count = 1;
        onChanged();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.bgSurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: room.selected
                ? AppColors.accentBlue
                : AppColors.textMuted.withOpacity(0.25),
            width: room.selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            // checkbox
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: room.selected
                    ? AppColors.accentBlue
                    : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: room.selected
                      ? AppColors.accentBlue
                      : AppColors.textMuted.withOpacity(0.4),
                  width: 1.5,
                ),
              ),
              child: room.selected
                  ? const Icon(Icons.check, color: Colors.white, size: 12)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                room.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: room.selected
                      ? AppColors.textPrimary
                      : AppColors.textMuted,
                ),
              ),
            ),
            // counter (only if selected) — fixed-width so layout never jumps
            if (room.selected) ...[
              const SizedBox(width: 8),
              _CountButton(
                icon: Icons.remove,
                onTap: () {
                  if (room.count > 1) {
                    room.count--;
                    onChanged();
                  }
                },
              ),
              SizedBox(
                width: 28,
                child: Text(
                  '${room.count}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              _CountButton(
                icon: Icons.add,
                onTap: () {
                  room.count++;
                  onChanged();
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CountButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _CountButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          color: AppColors.bgItem,
          borderRadius: BorderRadius.circular(7),
        ),
        child: Icon(icon, size: 14, color: AppColors.accentBlue),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  final int definedCount;
  final VoidCallback onBack;
  final VoidCallback onNext;
  const _BottomBar({
    required this.definedCount,
    required this.onBack,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        border: Border(
          top: BorderSide(color: AppColors.textMuted.withOpacity(0.15)),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Text(
                '$definedCount area${definedCount == 1 ? '' : 's'} defined',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecond,
                ),
              ),
            ),
            const SizedBox(width: 8),
            OutlinedButton(
              onPressed: onBack,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 12,
                ),
                side: BorderSide(color: AppColors.textMuted.withOpacity(0.3)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                'Back',
                style: TextStyle(
                  color: AppColors.textSecond,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
            const SizedBox(width: 10),
            ElevatedButton(
              onPressed: onNext,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accentBlue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Next',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                  SizedBox(width: 4),
                  Icon(Icons.chevron_right, size: 18),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
