import 'package:flutter/material.dart';
import 'package:vertical_living/models/room_item.dart';
import 'package:vertical_living/services/project/requirement_form_service.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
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
  bool _isLoading = false;
  bool _isCreating = false;

  @override
  void initState() {
    super.initState();
    _rooms = List.from(widget.rooms);
  }

  @override
  void didUpdateWidget(RoomManagementWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.rooms != oldWidget.rooms) {
      setState(() {
        _rooms = List.from(widget.rooms);
      });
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

    setState(() {
      _rooms.add(tempRoom);
    });
    widget.onRoomsUpdated(_rooms);

    final response = await RequirementFormService.createRoom(
      projectId: widget.projectId,
      roomName: roomName,
    );

    if (response.success && response.data != null) {
      final newRoom = ProjectRoom.fromMap(response.data as Map<String, dynamic>);
      setState(() {
        final index = _rooms.indexWhere((r) => r.id == tempRoom.id);
        if (index != -1) {
          _rooms[index] = newRoom;
        } else {
          _rooms.add(newRoom); 
        }
      });
      widget.onRoomsUpdated(_rooms);
      ToastHelper.showSuccess('Room created successfully');
    } else {
      setState(() {
        _rooms.removeWhere((room) => room.id == tempRoom.id);
      });
      widget.onRoomsUpdated(_rooms);
      ToastHelper.showError(response.message);
    }

    if (mounted) setState(() => _isCreating = false);
  }

  Future<void> _refreshRoomList() async {
    setState(() => _isLoading = true);

    try {
      final response = await RequirementFormService.getRequirementForm(
        projectId: widget.projectId,
      );

      if (response.success && response.data != null) {
        final formData = response.data!;
        final rooms = (formData['rooms'] as List<dynamic>? ?? [])
            .map((r) => ProjectRoom.fromMap(r))
            .toList();
        if (mounted) {
          setState(() => _rooms = rooms);
          widget.onRoomsUpdated(_rooms);
        }
      }
    } catch (e) {
      // If refresh fails, keep current state
    }

    if (mounted) setState(() => _isLoading = false);
  }

  void _removeRoomOptimistically(String roomId) {
    setState(() {
      _rooms.removeWhere((room) => room.id == roomId);
    });
    widget.onRoomsUpdated(_rooms);
  }

  void _removeItemOptimistically(String roomId, String itemId) {
    setState(() {
      final roomIndex = _rooms.indexWhere((room) => room.id == roomId);
      if (roomIndex != -1) {
        final updatedItems = _rooms[roomIndex].items.where((item) => item.id != itemId).toList();
        _rooms[roomIndex] = ProjectRoom(
          id: _rooms[roomIndex].id,
          roomName: _rooms[roomIndex].roomName,
          items: updatedItems,
          files: _rooms[roomIndex].files,
          createdAt: _rooms[roomIndex].createdAt,
        );
      }
    });
    widget.onRoomsUpdated(_rooms);
  }
  
  void _updateRoomInList(ProjectRoom room) {
    setState(() {
      final index = _rooms.indexWhere((r) => r.id == room.id);
      if (index != -1) {
        _rooms[index] = room;
        widget.onRoomsUpdated(_rooms);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Project Rooms',
              style: TextStyle(
                fontSize: responsive.getFontSize(20),
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1F2937),
              ),
            ),
            ElevatedButton.icon(
              onPressed: () => _showCreateRoomDialog(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              icon: Icon(Icons.add, size: responsive.getIconSize(18)),
              label: Text(
                'Create Room',
                style: TextStyle(
                  fontSize: responsive.getFontSize(14),
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: responsive.getSpacing(16)),
        if (_isLoading)
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: responsive.getSpacing(40)),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: Center(
              child: Column(
                children: [
                  CircularProgressIndicator(color: Color(0xFF2563EB)),
                  SizedBox(height: responsive.getSpacing(12)),
                  Text(
                    'Loading rooms...',
                    style: TextStyle(
                      fontSize: responsive.getFontSize(14),
                      color: const Color(0xFF6B7280),
                    ),
                  ),
                ],
              ),
            ),
          )
        else if (_rooms.isEmpty)
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: responsive.getSpacing(40)),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: Center(
              child: Text(
                'No rooms created yet',
                style: TextStyle(
                  fontSize: responsive.getFontSize(14),
                  color: const Color(0xFF9CA3AF),
                ),
              ),
            ),
          )
        else
          ...(_rooms.map((room) => RoomCardWidget(
            key: ValueKey(room.id),
            room: room,
            projectId: widget.projectId,
            onRoomUpdated: _updateRoomInList,
            onRefresh: _refreshRoomList,
            onRoomDeleted: () => _removeRoomOptimistically(room.id),
            onItemDeleted: (itemId) => _removeItemOptimistically(room.id, itemId),
            isExpanded: true,
          )).toList()),
      ],
    );
  }

  void _showCreateRoomDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create New Room'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Enter room name',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: _isCreating ? null : () {
              final roomName = controller.text.trim();
              if (roomName.isNotEmpty) {
                _createRoom(roomName);
                Navigator.pop(context);
              }
            },
            child: _isCreating
                ? SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
                : const Text('Create'),
          ),
        ],
      ),
    );
  }
}
