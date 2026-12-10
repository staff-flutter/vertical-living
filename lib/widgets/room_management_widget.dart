// // import 'package:flutter/material.dart';
// // import 'package:vertical_living/models/room_item.dart';
// // // import 'package:vertical_living/services/project/requirement_form_service.dart';
// // // import 'package:vertical_living/utils/responsive_helper.dart';
// // // import 'package:vertical_living/utils/toast_helper.dart';
// // // import 'room_card_widget.dart';

// // // class RoomManagementWidget extends StatefulWidget {
// // //   final String projectId;
// // //   final List<ProjectRoom> rooms;
// // //   final Function(List<ProjectRoom>) onRoomsUpdated;

// // //   const RoomManagementWidget({
// // //     Key? key,
// // //     required this.projectId,
// // //     required this.rooms,
// // //     required this.onRoomsUpdated,
// // //   }) : super(key: key);

// // //   @override
// // //   State<RoomManagementWidget> createState() => _RoomManagementWidgetState();
// // // }

// // // class _RoomManagementWidgetState extends State<RoomManagementWidget> {
// // //   List<ProjectRoom> _rooms = [];
// // //   bool _isLoading = false;
// // //   bool _isCreating = false;

// // //   @override
// // //   void initState() {
// // //     super.initState();
// // //     _rooms = List.from(widget.rooms);
// // //   }

// // //   @override
// // //   void didUpdateWidget(RoomManagementWidget oldWidget) {
// // //     super.didUpdateWidget(oldWidget);
// // //     if (widget.rooms != oldWidget.rooms) {
// // //       setState(() {
// // //         _rooms = List.from(widget.rooms);
// // //       });
// // //     }
// // //   }

// // //   Future<void> _createRoom(String roomName) async {
// // //     setState(() => _isCreating = true);

// // //     final tempRoom = ProjectRoom(
// // //       id: 'temp_${DateTime.now().millisecondsSinceEpoch}',
// // //       roomName: roomName,
// // //       items: [],
// // //       files: [],
// // //       createdAt: DateTime.now(),
// // //     );

// // //     setState(() {
// // //       _rooms.add(tempRoom);
// // //     });
// // //     widget.onRoomsUpdated(_rooms);

// // //     final response = await RequirementFormService.createRoom(
// // //       projectId: widget.projectId,
// // //       roomName: roomName,
// // //     );

// // //     if (response.success && response.data != null) {
// // //       final newRoom = ProjectRoom.fromMap(
// // //         response.data as Map<String, dynamic>,
// // //       );
// // //       setState(() {
// // //         final index = _rooms.indexWhere((r) => r.id == tempRoom.id);
// // //         if (index != -1) {
// // //           _rooms[index] = newRoom;
// // //         } else {
// // //           _rooms.add(newRoom);
// // //         }
// // //       });
// // //       widget.onRoomsUpdated(_rooms);
// // //       ToastHelper.showSuccess('Room created successfully');
// // //     } else {
// // //       setState(() {
// // //         _rooms.removeWhere((room) => room.id == tempRoom.id);
// // //       });
// // //       widget.onRoomsUpdated(_rooms);
// // //       ToastHelper.showError(response.message);
// // //     }

// // //     if (mounted) setState(() => _isCreating = false);
// // //   }

// // //   Future<void> _refreshRoomList() async {
// // //     setState(() => _isLoading = true);

// // //     try {
// // //       final response = await RequirementFormService.getRequirementForm(
// // //         projectId: widget.projectId,
// // //       );

// // //       if (response.success && response.data != null) {
// // //         final formData = response.data!;
// // //         final rooms = (formData['rooms'] as List<dynamic>? ?? [])
// // //             .map((r) => ProjectRoom.fromMap(r))
// // //             .toList();
// // //         if (mounted) {
// // //           setState(() => _rooms = rooms);
// // //           widget.onRoomsUpdated(_rooms);
// // //         }
// // //       }
// // //     } catch (e) {
// // //       // If refresh fails, keep current state
// // //     }

// // //     if (mounted) setState(() => _isLoading = false);
// // //   }

// // //   void _removeRoomOptimistically(String roomId) {
// // //     setState(() {
// // //       _rooms.removeWhere((room) => room.id == roomId);
// // //     });
// // //     widget.onRoomsUpdated(_rooms);
// // //   }

// // //   void _removeItemOptimistically(String roomId, String itemId) {
// // //     setState(() {
// // //       final roomIndex = _rooms.indexWhere((room) => room.id == roomId);
// // //       if (roomIndex != -1) {
// // //         final updatedItems = _rooms[roomIndex].items
// // //             .where((item) => item.id != itemId)
// // //             .toList();
// // //         _rooms[roomIndex] = ProjectRoom(
// // //           id: _rooms[roomIndex].id,
// // //           roomName: _rooms[roomIndex].roomName,
// // //           items: updatedItems,
// // //           files: _rooms[roomIndex].files,
// // //           createdAt: _rooms[roomIndex].createdAt,
// // //         );
// // //       }
// // //     });
// // //     widget.onRoomsUpdated(_rooms);
// // //   }

// // //   void _updateRoomInList(ProjectRoom room) {
// // //     setState(() {
// // //       final index = _rooms.indexWhere((r) => r.id == room.id);
// // //       if (index != -1) {
// // //         _rooms[index] = room;
// // //         widget.onRoomsUpdated(_rooms);
// // //       }
// // //     });
// // //   }

// // //   @override
// // //   Widget build(BuildContext context) {
// // //     final responsive = ResponsiveHelper(context);

// // //     return Column(
// // //       crossAxisAlignment: CrossAxisAlignment.start,
// // //       children: [
// // //         Row(
// // //           mainAxisAlignment: MainAxisAlignment.spaceBetween,
// // //           children: [
// // //             Text(
// // //               'Project Rooms',
// // //               style: TextStyle(
// // //                 fontSize: responsive.getFontSize(20),
// // //                 fontWeight: FontWeight.w700,
// // //                 color: const Color(0xFF1F2937),
// // //               ),
// // //             ),
// // //             ElevatedButton.icon(
// // //               onPressed: () => _showCreateRoomDialog(context),
// // //               style: ElevatedButton.styleFrom(
// // //                 backgroundColor: const Color(0xFF2563EB),
// // //                 shape: RoundedRectangleBorder(
// // //                   borderRadius: BorderRadius.circular(8),
// // //                 ),
// // //               ),
// // //               icon: Icon(Icons.add, size: responsive.getIconSize(18)),
// // //               label: Text(
// // //                 'Create Room',
// // //                 style: TextStyle(
// // //                   fontSize: responsive.getFontSize(14),
// // //                   fontWeight: FontWeight.w600,
// // //                   color: Colors.white,
// // //                 ),
// // //               ),
// // //             ),
// // //           ],
// // //         ),
// // //         SizedBox(height: responsive.getSpacing(16)),
// // //         if (_isLoading)
// // //           Container(
// // //             width: double.infinity,
// // //             padding: EdgeInsets.symmetric(vertical: responsive.getSpacing(40)),
// // //             decoration: BoxDecoration(
// // //               color: Colors.white,
// // //               borderRadius: BorderRadius.circular(18),
// // //               //border: Border.all(color: const Color(0xFFE5E7EB)),
// // //             ),
// // //             child: Center(
// // //               child: Column(
// // //                 children: [
// // //                   CircularProgressIndicator(color: Color(0xFF2563EB)),
// // //                   SizedBox(height: responsive.getSpacing(12)),
// // //                   Text(
// // //                     'Loading rooms...',
// // //                     style: TextStyle(
// // //                       fontSize: responsive.getFontSize(14),
// // //                       color: const Color(0xFF6B7280),
// // //                     ),
// // //                   ),
// // //                 ],
// // //               ),
// // //             ),
// // //           )
// // //         else if (_rooms.isEmpty)
// // //           Container(
// // //             width: double.infinity,
// // //             padding: EdgeInsets.symmetric(vertical: responsive.getSpacing(40)),
// // //             decoration: BoxDecoration(
// // //               color: Colors.white,
// // //               borderRadius: BorderRadius.circular(12),
// // //               border: Border.all(color: const Color(0xFFE5E7EB)),
// // //             ),
// // //             child: Center(
// // //               child: Text(
// // //                 'No rooms created yet',
// // //                 style: TextStyle(
// // //                   fontSize: responsive.getFontSize(14),
// // //                   color: const Color(0xFF9CA3AF),
// // //                 ),
// // //               ),
// // //             ),
// // //           )
// // //         else
// // //           ...(_rooms
// // //               .map(
// // //                 (room) => RoomCardWidget(
// // //                   key: ValueKey(room.id),
// // //                   room: room,
// // //                   projectId: widget.projectId,
// // //                   onRoomUpdated: _updateRoomInList,
// // //                   onRefresh: _refreshRoomList,
// // //                   onRoomDeleted: () => _removeRoomOptimistically(room.id),
// // //                   onItemDeleted: (itemId) =>
// // //                       _removeItemOptimistically(room.id, itemId),
// // //                   isExpanded: true,
// // //                 ),
// // //               )
// // //               .toList()),
// // //       ],
// // //     );
// // //   }

// // //   void _showCreateRoomDialog(BuildContext context) {
// // //     final controller = TextEditingController();
// // //     showDialog(
// // //       context: context,
// // //       builder: (context) => AlertDialog(
// // //         title: const Text('Create New Room'),
// // //         content: TextField(
// // //           controller: controller,
// // //           decoration: const InputDecoration(
// // //             hintText: 'Enter room name',
// // //             border: OutlineInputBorder(),
// // //           ),
// // //         ),
// // //         actions: [
// // //           TextButton(
// // //             onPressed: () => Navigator.pop(context),
// // //             child: const Text('Cancel'),
// // //           ),
// // //           ElevatedButton(
// // //             onPressed: _isCreating
// // //                 ? null
// // //                 : () {
// // //                     final roomName = controller.text.trim();
// // //                     if (roomName.isNotEmpty) {
// // //                       _createRoom(roomName);
// // //                       Navigator.pop(context);
// // //                     }
// // //                   },
// // //             child: _isCreating
// // //                 ? SizedBox(
// // //                     width: 16,
// // //                     height: 16,
// // //                     child: CircularProgressIndicator(
// // //                       strokeWidth: 2,
// // //                       valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
// // //                     ),
// // //                   )
// // //                 : const Text('Create'),
// // //           ),
// // //         ],
// // //       ),
// // //     );
// // //   }
// // // }
// // import 'package:flutter/material.dart';
// // import 'package:vertical_living/models/room_item.dart';
// // import 'package:vertical_living/services/project/requirement_form_service.dart';
// // import 'package:vertical_living/utils/responsive_helper.dart';
// // import 'package:vertical_living/utils/toast_helper.dart';
// // import 'room_card_widget.dart';

// // class RoomManagementWidget extends StatefulWidget {
// //   final String projectId;
// //   final List<ProjectRoom> rooms;
// //   final Function(List<ProjectRoom>) onRoomsUpdated;

// //   const RoomManagementWidget({
// //     Key? key,
// //     required this.projectId,
// //     required this.rooms,
// //     required this.onRoomsUpdated,
// //   }) : super(key: key);

// //   @override
// //   State<RoomManagementWidget> createState() => _RoomManagementWidgetState();
// // }

// // class _RoomManagementWidgetState extends State<RoomManagementWidget> {
// //   List<ProjectRoom> _rooms = [];
// //   bool _isLoading = false;
// //   bool _isCreating = false;

// //   @override
// //   void initState() {
// //     super.initState();
// //     _rooms = List.from(widget.rooms);
// //   }

// //   @override
// //   void didUpdateWidget(RoomManagementWidget oldWidget) {
// //     super.didUpdateWidget(oldWidget);
// //     if (widget.rooms != oldWidget.rooms) {
// //       setState(() {
// //         _rooms = List.from(widget.rooms);
// //       });
// //     }
// //   }

// //   Future<void> _createRoom(String roomName) async {
// //     setState(() => _isCreating = true);

// //     final tempRoom = ProjectRoom(
// //       id: 'temp_${DateTime.now().millisecondsSinceEpoch}',
// //       roomName: roomName,
// //       items: [],
// //       files: [],
// //       createdAt: DateTime.now(),
// //     );

// //     setState(() => _rooms.add(tempRoom));
// //     widget.onRoomsUpdated(_rooms);

// //     final response = await RequirementFormService.createRoom(
// //       projectId: widget.projectId,
// //       roomName: roomName,
// //     );

// //     if (response.success && response.data != null) {
// //       final newRoom = ProjectRoom.fromMap(response.data);
// //       setState(() {
// //         final index = _rooms.indexWhere((r) => r.id == tempRoom.id);
// //         _rooms[index] = newRoom;
// //       });
// //       ToastHelper.showSuccess('Room created successfully');
// //     } else {
// //       setState(() => _rooms.remove(tempRoom));
// //       ToastHelper.showError(response.message);
// //     }

// //     widget.onRoomsUpdated(_rooms);
// //     setState(() => _isCreating = false);
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     final responsive = ResponsiveHelper(context);

// //     return Column(
// //       crossAxisAlignment: CrossAxisAlignment.start,
// //       children: [
// //         /// HEADER
// //         Row(
// //           mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //           children: [
// //             Text(
// //               'Project Rooms',
// //               style: TextStyle(
// //                 fontSize: responsive.getFontSize(20),
// //                 fontWeight: FontWeight.w700,
// //               ),
// //             ),
// //             ElevatedButton.icon(
// //               onPressed: () => _showCreateRoomDialog(context),
// //               style: ElevatedButton.styleFrom(
// //                 backgroundColor: const Color(0xFF2563EB),
// //                 shape: RoundedRectangleBorder(
// //                   borderRadius: BorderRadius.circular(12),
// //                 ),
// //               ),
// //               icon: const Icon(Icons.add, color: Colors.white),
// //               label: const Text(
// //                 'Create Room',
// //                 style: TextStyle(color: Colors.white),
// //               ),
// //             ),
// //           ],
// //         ),

// //         SizedBox(height: responsive.getSpacing(16)),

// //         /// ROOMS
// //         ..._rooms.map(
// //           (room) => RoomCardWidget(
// //             key: ValueKey(room.id),
// //             room: room,
// //             projectId: widget.projectId,
// //             onRoomUpdated: (_) {},
// //             onRefresh: () {},
// //             onRoomDeleted: () {},
// //             onItemDeleted: (_) {},
// //             isExpanded: true,
// //           ),
// //         ),
// //       ],
// //     );
// //   }

// //   void _showCreateRoomDialog(BuildContext context) {
// //     final controller = TextEditingController();

// //     showDialog(
// //       context: context,
// //       builder: (_) => AlertDialog(
// //         title: const Text("Create Room"),
// //         content: TextField(
// //           controller: controller,
// //           decoration: const InputDecoration(hintText: "Room name"),
// //         ),
// //         actions: [
// //           TextButton(
// //             onPressed: () => Navigator.pop(context),
// //             child: const Text("Cancel"),
// //           ),
// //           ElevatedButton(
// //             onPressed: () {
// //               if (controller.text.trim().isNotEmpty) {
// //                 _createRoom(controller.text.trim());
// //                 Navigator.pop(context);
// //               }
// //             },
// //             child: const Text("Create"),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }
// import 'package:flutter/material.dart';
// import 'package:vertical_living/models/room_item.dart';
// import 'package:vertical_living/services/project/requirement_form_service.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'room_card_widget.dart';

// class RoomManagementWidget extends StatefulWidget {
//   final String projectId;
//   final List<ProjectRoom> rooms;
//   final Function(List<ProjectRoom>) onRoomsUpdated;

//   const RoomManagementWidget({
//     Key? key,
//     required this.projectId,
//     required this.rooms,
//     required this.onRoomsUpdated,
//   }) : super(key: key);

//   @override
//   State<RoomManagementWidget> createState() => _RoomManagementWidgetState();
// }

// class _RoomManagementWidgetState extends State<RoomManagementWidget> {
//   List<ProjectRoom> _rooms = [];
//   bool _isLoading = false;
//   bool _isCreating = false;

//   String? _selectedRoomId; // 🔥 selection

//   @override
//   void initState() {
//     super.initState();
//     _rooms = List.from(widget.rooms);
//   }

//   @override
//   void didUpdateWidget(RoomManagementWidget oldWidget) {
//     super.didUpdateWidget(oldWidget);
//     if (widget.rooms != oldWidget.rooms) {
//       setState(() {
//         _rooms = List.from(widget.rooms);
//       });
//     }
//   }

//   Future<void> _createRoom(String roomName) async {
//     setState(() => _isCreating = true);

//     final tempRoom = ProjectRoom(
//       id: 'temp_${DateTime.now().millisecondsSinceEpoch}',
//       roomName: roomName,
//       items: [],
//       files: [],
//       createdAt: DateTime.now(),
//     );

//     setState(() => _rooms.add(tempRoom));
//     widget.onRoomsUpdated(_rooms);

//     final response = await RequirementFormService.createRoom(
//       projectId: widget.projectId,
//       roomName: roomName,
//     );

//     if (response.success && response.data != null) {
//       final newRoom = ProjectRoom.fromMap(response.data);
//       setState(() {
//         final index = _rooms.indexWhere((r) => r.id == tempRoom.id);
//         _rooms[index] = newRoom;
//       });
//       ToastHelper.showSuccess('Room created successfully');
//     } else {
//       setState(() => _rooms.remove(tempRoom));
//       ToastHelper.showError(response.message);
//     }

//     widget.onRoomsUpdated(_rooms);
//     setState(() => _isCreating = false);
//   }

//   Future<void> _refreshRoomList() async {
//     final response = await RequirementFormService.getRequirementForm(
//       projectId: widget.projectId,
//     );

//     if (response.success && response.data != null) {
//       final rooms = (response.data!['rooms'] as List)
//           .map((r) => ProjectRoom.fromMap(r))
//           .toList();

//       setState(() => _rooms = rooms);
//       widget.onRoomsUpdated(_rooms);
//     }
//   }

//   void _removeRoomOptimistically(String roomId) {
//     setState(() => _rooms.removeWhere((r) => r.id == roomId));
//     widget.onRoomsUpdated(_rooms);
//   }

//   void _removeItemOptimistically(String roomId, String itemId) {
//     setState(() {
//       final index = _rooms.indexWhere((r) => r.id == roomId);
//       if (index != -1) {
//         final updatedItems = _rooms[index].items
//             .where((i) => i.id != itemId)
//             .toList();

//         _rooms[index] = ProjectRoom(
//           id: _rooms[index].id,
//           roomName: _rooms[index].roomName,
//           items: updatedItems,
//           files: _rooms[index].files,
//           createdAt: _rooms[index].createdAt,
//         );
//       }
//     });

//     widget.onRoomsUpdated(_rooms);
//   }

//   void _updateRoomInList(ProjectRoom room) {
//     final index = _rooms.indexWhere((r) => r.id == room.id);
//     if (index != -1) {
//       setState(() => _rooms[index] = room);
//       widget.onRoomsUpdated(_rooms);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final responsive = ResponsiveHelper(context);

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         /// HEADER
//         Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             Text(
//               'Project Rooms',
//               style: TextStyle(
//                 fontSize: responsive.getFontSize(20),
//                 fontWeight: FontWeight.w700,
//               ),
//             ),
//             ElevatedButton.icon(
//               onPressed: () => _showCreateRoomDialog(context),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: const Color(0xFF2563EB),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//               ),
//               icon: const Icon(Icons.add, color: Colors.white),
//               label: const Text(
//                 'Create Room',
//                 style: TextStyle(color: Colors.white),
//               ),
//             ),
//           ],
//         ),

//         SizedBox(height: responsive.getSpacing(16)),

//         /// ROOMS
//         ..._rooms.map((room) {
//           final isSelected = _selectedRoomId == room.id;

//           return GestureDetector(
//             onTap: () {
//               setState(() {
//                 _selectedRoomId = room.id;
//               });
//             },
//             child: RoomCardWidget(
//               key: ValueKey(room.id),
//               room: room,
//               projectId: widget.projectId,
//               onRoomUpdated: _updateRoomInList,
//               onRefresh: _refreshRoomList,
//               onRoomDeleted: () => _removeRoomOptimistically(room.id),
//               onItemDeleted: (itemId) =>
//                   _removeItemOptimistically(room.id, itemId),
//               isExpanded: isSelected,
//             ),
//           );
//         }).toList(),
//       ],
//     );
//   }

//   void _showCreateRoomDialog(BuildContext context) {
//     final controller = TextEditingController();

//     showDialog(
//       context: context,
//       builder: (_) => AlertDialog(
//         title: const Text("Create Room"),
//         content: TextField(
//           controller: controller,
//           decoration: const InputDecoration(hintText: "Room name"),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text("Cancel"),
//           ),
//           ElevatedButton(
//             onPressed: () {
//               if (controller.text.trim().isNotEmpty) {
//                 _createRoom(controller.text.trim());
//                 Navigator.pop(context);
//               }
//             },
//             child: const Text("Create"),
//           ),
//         ],
//       ),
//     );
//   }
// }
// FULL FILE — LOGIC SAME, UI IMPROVED
// import 'package:flutter/material.dart';
// import 'package:vertical_living/models/room_item.dart';
// import 'package:vertical_living/services/project/requirement_form_service.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'room_card_widget.dart';

// class RoomManagementWidget extends StatefulWidget {
//   final String projectId;
//   final List<ProjectRoom> rooms;
//   final Function(List<ProjectRoom>) onRoomsUpdated;

//   const RoomManagementWidget({
//     Key? key,
//     required this.projectId,
//     required this.rooms,
//     required this.onRoomsUpdated,
//   }) : super(key: key);

//   @override
//   State<RoomManagementWidget> createState() => _RoomManagementWidgetState();
// }

// class _RoomManagementWidgetState extends State<RoomManagementWidget> {
//   List<ProjectRoom> _rooms = [];
//   bool _isCreating = false;
//   String? _selectedRoomId;

//   @override
//   void initState() {
//     super.initState();
//     _rooms = List.from(widget.rooms);
//   }

//   @override
//   void didUpdateWidget(RoomManagementWidget oldWidget) {
//     super.didUpdateWidget(oldWidget);
//     if (widget.rooms != oldWidget.rooms) {
//       setState(() {
//         _rooms = List.from(widget.rooms);
//       });
//     }
//   }

//   Future<void> _createRoom(String roomName) async {
//     setState(() => _isCreating = true);

//     final tempRoom = ProjectRoom(
//       id: 'temp_${DateTime.now().millisecondsSinceEpoch}',
//       roomName: roomName,
//       items: [],
//       files: [],
//       createdAt: DateTime.now(),
//     );

//     setState(() => _rooms.add(tempRoom));
//     widget.onRoomsUpdated(_rooms);

//     final response = await RequirementFormService.createRoom(
//       projectId: widget.projectId,
//       roomName: roomName,
//     );

//     if (response.success && response.data != null) {
//       final newRoom = ProjectRoom.fromMap(response.data);
//       final index = _rooms.indexWhere((r) => r.id == tempRoom.id);
//       setState(() => _rooms[index] = newRoom);
//       ToastHelper.showSuccess('Room created successfully');
//     } else {
//       setState(() => _rooms.remove(tempRoom));
//       ToastHelper.showError(response.message);
//     }

//     widget.onRoomsUpdated(_rooms);
//     setState(() => _isCreating = false);
//   }

//   @override
//   Widget build(BuildContext context) {
//     final responsive = ResponsiveHelper(context);

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         /// HEADER
//         Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             Text(
//               'Project Rooms',
//               style: TextStyle(
//                 fontSize: responsive.getFontSize(20),
//                 fontWeight: FontWeight.w700,
//                 color: const Color(0xFF343D49),
//               ),
//             ),

//             ElevatedButton.icon(
//               onPressed: () => _showCreateRoomDialog(context),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: const Color(0xFF4A6CF7),
//                 foregroundColor: Colors.white,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 elevation: 0,
//               ),
//               icon: const Icon(Icons.add, size: 18),
//               label: const Text('Create Room'),
//             ),
//           ],
//         ),

//         SizedBox(height: responsive.getSpacing(16)),

//         /// ROOMS
//         ..._rooms.map((room) {
//           final isSelected = _selectedRoomId == room.id;

//           return GestureDetector(
//             onTap: () {
//               setState(() => _selectedRoomId = room.id);
//             },
//             child: Container(
//               margin: const EdgeInsets.only(bottom: 12),

//               decoration: BoxDecoration(
//                 color: isSelected
//                     ? const Color(0xFFF8FAFF) // subtle active bg
//                     : Colors.white,
//                 borderRadius: BorderRadius.circular(18),

//                 /// 🔥 SOFT BORDER
//                 border: Border.all(
//                   color: isSelected
//                       ? const Color(0xFF4A6CF7).withOpacity(0.6)
//                       : const Color(0xFFE5E7EB),
//                   width: isSelected ? 1.2 : 1,
//                 ),

//                 /// 🔥 SOFT SHADOW
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withOpacity(0.04),
//                     blurRadius: 10,
//                     offset: const Offset(0, 4),
//                   ),
//                 ],
//               ),

//               child: RoomCardWidget(
//                 key: ValueKey(room.id),
//                 room: room,
//                 projectId: widget.projectId,
//                 onRoomUpdated: (room) {
//                   final index = _rooms.indexWhere((r) => r.id == room.id);
//                   if (index != -1) {
//                     setState(() => _rooms[index] = room);
//                     widget.onRoomsUpdated(_rooms);
//                   }
//                 },
//                 onRefresh: () {},
//                 onRoomDeleted: () {
//                   setState(() => _rooms.removeWhere((r) => r.id == room.id));
//                   widget.onRoomsUpdated(_rooms);
//                 },
//                 onItemDeleted: (_) {},
//                 isExpanded: isSelected,
//               ),
//             ),
//           );
//         }).toList(),
//       ],
//     );
//   }

//   /// DIALOG
//   void _showCreateRoomDialog(BuildContext context) {
//     final controller = TextEditingController();

//     showDialog(
//       context: context,
//       builder: (_) => AlertDialog(
//         backgroundColor: const Color(0xFFF8FAFF),
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),

//         title: const Text(
//           "Create Room",
//           style: TextStyle(color: Color(0xFF343D49)),
//         ),

//         content: TextField(
//           controller: controller,
//           decoration: InputDecoration(
//             hintText: "Room name",
//             hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
//             filled: true,
//             fillColor: const Color(0xFFF1F5FF),
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: BorderSide.none,
//             ),
//           ),
//         ),

//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text(
//               "Cancel",
//               style: TextStyle(color: Color(0xFF64748B)),
//             ),
//           ),

//           ElevatedButton(
//             style: ElevatedButton.styleFrom(
//               backgroundColor: const Color(0xFF4A6CF7),
//               foregroundColor: Colors.white,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(10),
//               ),
//             ),
//             onPressed: () {
//               if (controller.text.trim().isNotEmpty) {
//                 _createRoom(controller.text.trim());
//                 Navigator.pop(context);
//               }
//             },
//             child: const Text("Create"),
//           ),
//         ],
//       ),
//     );
//   }
// }
// import 'package:flutter/material.dart';
// import 'package:vertical_living/models/room_item.dart';
// import 'package:vertical_living/services/project/requirement_form_service.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'room_card_widget.dart';

// class RoomManagementWidget extends StatefulWidget {
//   final String projectId;
//   final List<ProjectRoom> rooms;
//   final Function(List<ProjectRoom>) onRoomsUpdated;

//   const RoomManagementWidget({
//     Key? key,
//     required this.projectId,
//     required this.rooms,
//     required this.onRoomsUpdated,
//   }) : super(key: key);

//   @override
//   State<RoomManagementWidget> createState() => _RoomManagementWidgetState();
// }

// class _RoomManagementWidgetState extends State<RoomManagementWidget> {
//   List<ProjectRoom> _rooms = [];
//   bool _isCreating = false;
//   String? _selectedRoomId;

//   @override
//   void initState() {
//     super.initState();
//     _rooms = List.from(widget.rooms);
//   }

//   @override
//   void didUpdateWidget(RoomManagementWidget oldWidget) {
//     super.didUpdateWidget(oldWidget);
//     if (widget.rooms != oldWidget.rooms) {
//       setState(() {
//         _rooms = List.from(widget.rooms);
//       });
//     }
//   }

//   Future<void> _createRoom(String roomName) async {
//     setState(() => _isCreating = true);

//     final tempRoom = ProjectRoom(
//       id: 'temp_${DateTime.now().millisecondsSinceEpoch}',
//       roomName: roomName,
//       items: [],
//       files: [],
//       createdAt: DateTime.now(),
//     );

//     setState(() => _rooms.add(tempRoom));
//     widget.onRoomsUpdated(_rooms);

//     final response = await RequirementFormService.createRoom(
//       projectId: widget.projectId,
//       roomName: roomName,
//     );

//     if (response.success && response.data != null) {
//       final newRoom = ProjectRoom.fromMap(response.data);
//       final index = _rooms.indexWhere((r) => r.id == tempRoom.id);
//       setState(() => _rooms[index] = newRoom);
//       ToastHelper.showSuccess('Room created successfully');
//     } else {
//       setState(() => _rooms.remove(tempRoom));
//       ToastHelper.showError(response.message);
//     }

//     widget.onRoomsUpdated(_rooms);
//     setState(() => _isCreating = false);
//   }

//   @override
//   Widget build(BuildContext context) {
//     final responsive = ResponsiveHelper(context);

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         /// HEADER
//         Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             Row(
//               children: [
//                 Container(
//                   width: 4,
//                   height: 20,
//                   decoration: BoxDecoration(
//                     gradient: const LinearGradient(
//                       begin: Alignment.topCenter,
//                       end: Alignment.bottomCenter,
//                       colors: [Color(0xFF5B89FF), Color(0xFFA4B9FF)],
//                     ),
//                     borderRadius: BorderRadius.circular(4),
//                   ),
//                 ),
//                 const SizedBox(width: 8),
//                 Text(
//                   'Project Rooms',
//                   style: TextStyle(
//                     fontSize: responsive.getFontSize(17),
//                     fontWeight: FontWeight.w600,
//                     color: const Color(0xFF343D49),
//                   ),
//                 ),
//                 const SizedBox(width: 8),
//                 Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 8,
//                     vertical: 3,
//                   ),
//                   decoration: BoxDecoration(
//                     color: const Color(0xFFEEF3FF),
//                     borderRadius: BorderRadius.circular(20),
//                   ),
//                   child: Text(
//                     '${_rooms.length}',
//                     style: const TextStyle(
//                       fontSize: 12,
//                       fontWeight: FontWeight.w600,
//                       color: Color(0xFF5B89FF),
//                     ),
//                   ),
//                 ),
//               ],
//             ),

//             /// CREATE ROOM BUTTON
//             GestureDetector(
//               onTap: () => _showCreateRoomDialog(context),
//               child: Container(
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 14,
//                   vertical: 8,
//                 ),
//                 decoration: BoxDecoration(
//                   gradient: const LinearGradient(
//                     begin: Alignment.topCenter,
//                     end: Alignment.bottomCenter,
//                     colors: [Color(0xFF5B89FF), Color(0xFFA4B9FF)],
//                   ),
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: Row(
//                   children: [
//                     const Icon(Icons.add, color: Colors.white, size: 16),
//                     const SizedBox(width: 4),
//                     Text(
//                       'Create Room',
//                       style: TextStyle(
//                         color: Colors.white,
//                         fontSize: responsive.getFontSize(13),
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),

//         SizedBox(height: responsive.getSpacing(16)),

//         /// ROOMS LIST
//         if (_rooms.isEmpty)
//           Container(
//             width: double.infinity,
//             padding: const EdgeInsets.all(24),
//             decoration: BoxDecoration(
//               color: const Color(0xFFF8FAFF),
//               borderRadius: BorderRadius.circular(18),
//               border: Border.all(
//                 color: const Color(0xFF5B89FF).withOpacity(0.15),
//               ),
//             ),
//             child: Column(
//               children: [
//                 Container(
//                   padding: const EdgeInsets.all(14),
//                   decoration: BoxDecoration(
//                     gradient: const LinearGradient(
//                       begin: Alignment.topCenter,
//                       end: Alignment.bottomCenter,
//                       colors: [Color(0xFF5B89FF), Color(0xFFA4B9FF)],
//                     ),
//                     borderRadius: BorderRadius.circular(14),
//                   ),
//                   child: const Icon(
//                     Icons.meeting_room_outlined,
//                     color: Colors.white,
//                     size: 28,
//                   ),
//                 ),
//                 const SizedBox(height: 12),
//                 const Text(
//                   'No rooms added yet',
//                   style: TextStyle(
//                     fontSize: 14,
//                     fontWeight: FontWeight.w600,
//                     color: Color(0xFF343D49),
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 const Text(
//                   'Tap Create Room to get started',
//                   style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
//                 ),
//               ],
//             ),
//           )
//         else
//           ..._rooms.map((room) {
//             final isSelected = _selectedRoomId == room.id;

//             return GestureDetector(
//               onTap: () {
//                 setState(() {
//                   _selectedRoomId = isSelected ? null : room.id;
//                 });
//               },
//               child: Container(
//                 margin: const EdgeInsets.only(bottom: 12),
//                 decoration: BoxDecoration(
//                   color: isSelected
//                       ? const Color(0xFFEEF3FF)
//                       : const Color(0xFFF8FAFF),
//                   borderRadius: BorderRadius.circular(18),
//                   border: Border.all(
//                     color: isSelected
//                         ? const Color(0xFF5B89FF).withOpacity(0.6)
//                         : const Color(0xFF5B89FF).withOpacity(0.15),
//                     width: isSelected ? 1.5 : 1,
//                   ),
//                   boxShadow: [
//                     BoxShadow(
//                       color: const Color(0xFF5B89FF).withOpacity(0.06),
//                       blurRadius: 10,
//                       offset: const Offset(0, 4),
//                     ),
//                   ],
//                 ),
//                 child: RoomCardWidget(
//                   key: ValueKey(room.id),
//                   room: room,
//                   projectId: widget.projectId,
//                   onRoomUpdated: (room) {
//                     final index = _rooms.indexWhere((r) => r.id == room.id);
//                     if (index != -1) {
//                       setState(() => _rooms[index] = room);
//                       widget.onRoomsUpdated(_rooms);
//                     }
//                   },
//                   onRefresh: () {},
//                   onRoomDeleted: () {
//                     setState(() => _rooms.removeWhere((r) => r.id == room.id));
//                     widget.onRoomsUpdated(_rooms);
//                   },
//                   onItemDeleted: (_) {},
//                   isExpanded: isSelected,
//                 ),
//               ),
//             );
//           }).toList(),
//       ],
//     );
//   }

//   void _showCreateRoomDialog(BuildContext context) {
//     final controller = TextEditingController();

//     showDialog(
//       context: context,
//       builder: (_) => AlertDialog(
//         backgroundColor: const Color(0xFFF8FAFF),
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//         title: const Text(
//           "Create Room",
//           style: TextStyle(
//             color: Color(0xFF343D49),
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//         content: TextField(
//           controller: controller,
//           decoration: InputDecoration(
//             hintText: "Room name",
//             hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
//             filled: true,
//             fillColor: const Color(0xFFF1F5FF),
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: BorderSide.none,
//             ),
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text(
//               "Cancel",
//               style: TextStyle(color: Color(0xFF64748B)),
//             ),
//           ),
//           GestureDetector(
//             onTap: () {
//               if (controller.text.trim().isNotEmpty) {
//                 _createRoom(controller.text.trim());
//                 Navigator.pop(context);
//               }
//             },
//             child: Container(
//               padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//               decoration: BoxDecoration(
//                 gradient: const LinearGradient(
//                   begin: Alignment.topCenter,
//                   end: Alignment.bottomCenter,
//                   colors: [Color(0xFF5B89FF), Color(0xFFA4B9FF)],
//                 ),
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               child: const Text(
//                 "Create",
//                 style: TextStyle(
//                   color: Colors.white,
//                   fontWeight: FontWeight.w600,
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
import 'package:vertical_living/models/room_item.dart';
import 'package:vertical_living/services/project/requirement_form_service.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'room_card_widget.dart';

class RoomManagementWidget extends StatefulWidget {
  final String projectId;
  final List<ProjectRoom> rooms;
  final Function(List<ProjectRoom>) onRoomsUpdated;

  const RoomManagementWidget({
    Key? key,
    required this.projectId,
    required this.rooms,
    required this.onRoomsUpdated,
  }) : super(key: key);

  @override
  State<RoomManagementWidget> createState() => _RoomManagementWidgetState();
}

class _RoomManagementWidgetState extends State<RoomManagementWidget> {
  List<ProjectRoom> _rooms = [];
  bool _isCreating = false;
  String? _selectedRoomId;

  // ── Theme constants (matches prerequisites_page.dart) ──────────────────
  static const _gradientColors = [Color(0xFF5B89FF), Color(0xFFA4B9FF)];
  static const _gradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: _gradientColors,
  );

  @override
  void initState() {
    super.initState();
    _rooms = List.from(widget.rooms);
  }

  @override
  void didUpdateWidget(RoomManagementWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.rooms != oldWidget.rooms) {
      setState(() => _rooms = List.from(widget.rooms));
    }
  }

  Future<void> _createRoom(String roomName) async {
    setState(() => _isCreating = true);

    final tempRoom = ProjectRoom(
      id: 'temp_${DateTime.now().millisecondsSinceEpoch}',
      roomName: roomName,
      items: [],
      files: [],
      createdAt: DateTime.now(),
    );

    setState(() => _rooms.add(tempRoom));
    widget.onRoomsUpdated(_rooms);

    final response = await RequirementFormService.createRoom(
      projectId: widget.projectId,
      roomName: roomName,
    );

    if (response.success && response.data != null) {
      final newRoom = ProjectRoom.fromMap(response.data);
      final index = _rooms.indexWhere((r) => r.id == tempRoom.id);
      setState(() => _rooms[index] = newRoom);
      ToastHelper.showSuccess('Room created successfully');
    } else {
      setState(() => _rooms.remove(tempRoom));
      ToastHelper.showError(response.message);
    }

    widget.onRoomsUpdated(_rooms);
    setState(() => _isCreating = false);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── HEADER ──────────────────────────────────────────────────────
        // LayoutBuilder lets us switch the button label based on available
        // width so it never overflows on any screen size.
        LayoutBuilder(
          builder: (context, constraints) {
            // Below 340 logical px show icon-only; above show full label.
            final showLabel = constraints.maxWidth >= 340;

            return Row(
              children: [
                // Left: accent bar + title + count badge
                // Wrapped in Expanded so it takes remaining space after
                // the button is measured, eliminating overflow.
                Expanded(
                  child: Row(
                    children: [
                      // Accent bar
                      Container(
                        width: 4,
                        height: 20,
                        decoration: BoxDecoration(
                          gradient: _gradient,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Title — flex so it can shrink if needed
                      Flexible(
                        child: Text(
                          'Project Rooms',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 14, // uniform: card title scale
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF343D49),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Room count badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEEF3FF),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${_rooms.length}',
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 12, // uniform: badge/chip scale
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF5B89FF),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                // Right: Create Room button — fixed intrinsic size,
                // never stretches into the left content.
                GestureDetector(
                  onTap: () => _showCreateRoomDialog(context),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: showLabel ? 14 : 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      gradient: _gradient,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.add, color: Colors.white, size: 16),
                        if (showLabel) ...[
                          const SizedBox(width: 4),
                          const Text(
                            'Create Room',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              color: Colors.white,
                              fontSize: 13, // uniform: label text
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),

        const SizedBox(height: 16),

        // ── ROOMS LIST ───────────────────────────────────────────────────
        if (_rooms.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFF),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: const Color(0xFF5B89FF).withOpacity(0.15),
              ),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: _gradient,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.meeting_room_outlined,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'No rooms added yet',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14, // uniform: card title scale
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF343D49),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Tap Create Room to get started',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12, // uniform: muted/secondary text
                    color: Color(0xFF94A3B8),
                  ),
                ),
              ],
            ),
          )
        else
          ..._rooms.map((room) {
            final isSelected = _selectedRoomId == room.id;

            return GestureDetector(
              onTap: () {
                setState(() {
                  _selectedRoomId = isSelected ? null : room.id;
                });
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFFEEF3FF)
                      : const Color(0xFFF8FAFF),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFF5B89FF).withOpacity(0.6)
                        : const Color(0xFF5B89FF).withOpacity(0.15),
                    width: isSelected ? 1.5 : 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF5B89FF).withOpacity(0.06),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: RoomCardWidget(
                  key: ValueKey(room.id),
                  room: room,
                  projectId: widget.projectId,
                  onRoomUpdated: (room) {
                    final index = _rooms.indexWhere((r) => r.id == room.id);
                    if (index != -1) {
                      setState(() => _rooms[index] = room);
                      widget.onRoomsUpdated(_rooms);
                    }
                  },
                  onRefresh: () {},
                  onRoomDeleted: () {
                    setState(() => _rooms.removeWhere((r) => r.id == room.id));
                    widget.onRoomsUpdated(_rooms);
                  },
                  onItemDeleted: (_) {},
                  isExpanded: isSelected,
                ),
              ),
            );
          }).toList(),
      ],
    );
  }

  // ── Create Room dialog ─────────────────────────────────────────────────
  void _showCreateRoomDialog(BuildContext context) {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFFF8FAFF),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          "Create Room",
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 15, // uniform: dialog title scale
            color: Color(0xFF343D49),
            fontWeight: FontWeight.w600,
          ),
        ),
        content: TextField(
          controller: controller,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 13, // uniform: input text
            color: Color(0xFF343D49),
          ),
          decoration: InputDecoration(
            hintText: "Room name",
            hintStyle: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13, // uniform: hint text
              color: Color(0xFF94A3B8),
            ),
            filled: true,
            fillColor: const Color(0xFFF1F5FF),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              "Cancel",
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 13, // uniform: label text
                color: Color(0xFF64748B),
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
          GestureDetector(
            onTap: () {
              if (controller.text.trim().isNotEmpty) {
                _createRoom(controller.text.trim());
                Navigator.pop(context);
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                gradient: _gradient,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                "Create",
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13, // uniform: label text
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
