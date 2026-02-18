import 'package:flutter/material.dart';
import 'package:vertical_living/models/room_item.dart';
import 'package:vertical_living/services/project/requirement_form_service.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';

class RoomCardWidget extends StatefulWidget {
  final ProjectRoom room;
  final String projectId;
  final Function(ProjectRoom) onRoomUpdated;
  final VoidCallback onRefresh;
  final VoidCallback? onRoomDeleted;
  final Function(String)? onItemDeleted;
  final bool showActions;
  final bool isExpanded;

  const RoomCardWidget({
    Key? key,
    required this.room,
    required this.projectId,
    required this.onRoomUpdated,
    required this.onRefresh,
    this.onRoomDeleted,
    this.onItemDeleted,
    this.showActions = true,
    this.isExpanded = false,
  }) : super(key: key);

  @override
  State<RoomCardWidget> createState() => _RoomCardWidgetState();
}

class _RoomCardWidgetState extends State<RoomCardWidget> {
  bool _isOperating = false;

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return Container(
      margin: EdgeInsets.only(bottom: responsive.getSpacing(12)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: _isOperating 
        ? _buildLoadingCard(responsive)
        : (widget.isExpanded ? _buildExpandedCard(context, responsive) : _buildCompactCard(context, responsive)),
    );
  }

  Widget _buildLoadingCard(ResponsiveHelper responsive) {
    return Padding(
      padding: EdgeInsets.all(responsive.getSpacing(16)),
      child: Row(
        children: [
          Container(
            width: responsive.getIconContainerSize(40),
            height: responsive.getIconContainerSize(40),
            decoration: BoxDecoration(
              color: const Color(0xFFEEF2FF),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF2563EB)),
                ),
              ),
            ),
          ),
          SizedBox(width: responsive.getSpacing(12)),
          Expanded(
            child: Text(
              'Processing...',
              style: TextStyle(
                fontSize: responsive.getFontSize(16),
                fontWeight: FontWeight.w600,
                color: const Color(0xFF6B7280),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactCard(BuildContext context, ResponsiveHelper responsive) {
    return Padding(
      padding: EdgeInsets.all(responsive.getSpacing(16)),
      child: Row(
        children: [
          Container(
            width: responsive.getIconContainerSize(40),
            height: responsive.getIconContainerSize(40),
            decoration: BoxDecoration(
              color: const Color(0xFFEEF2FF),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.meeting_room,
              color: const Color(0xFF2563EB),
              size: responsive.getIconSize(24),
            ),
          ),
          SizedBox(width: responsive.getSpacing(12)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.room.roomName,
                  style: TextStyle(
                    fontSize: responsive.getFontSize(16),
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1F2937),
                  ),
                ),
                SizedBox(height: responsive.getSpacing(4)),
                Text(
                  '${widget.room.items.length} items',
                  style: TextStyle(
                    fontSize: responsive.getFontSize(12),
                    color: const Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
          if (widget.showActions) ...[
            IconButton(
              onPressed: () => _showAddItemDialog(context, responsive),
              icon: Icon(
                Icons.add_circle_outline,
                color: const Color(0xFF10B981),
                size: responsive.getIconSize(20),
              ),
            ),
            IconButton(
              onPressed: () => _showEditRoomDialog(context, responsive),
              icon: Icon(
                Icons.edit,
                color: const Color(0xFF2563EB),
                size: responsive.getIconSize(20),
              ),
            ),
            IconButton(
              onPressed: () => _confirmDeleteRoom(context, responsive),
              icon: Icon(
                Icons.delete_outline,
                color: Colors.red,
                size: responsive.getIconSize(20),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildExpandedCard(BuildContext context, ResponsiveHelper responsive) {
    return ExpansionTile(
      leading: Container(
        width: responsive.getIconContainerSize(40),
        height: responsive.getIconContainerSize(40),
        decoration: BoxDecoration(
          color: const Color(0xFFEEF2FF),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          Icons.meeting_room,
          color: const Color(0xFF2563EB),
          size: responsive.getIconSize(24),
        ),
      ),
      title: Text(
        widget.room.roomName,
        style: TextStyle(
          fontSize: responsive.getFontSize(16),
          fontWeight: FontWeight.w600,
          color: const Color(0xFF1F2937),
        ),
      ),
      subtitle: Text(
        '${widget.room.items.length} items',
        style: TextStyle(
          fontSize: responsive.getFontSize(12),
          color: const Color(0xFF6B7280),
        ),
      ),
      trailing: widget.showActions ? Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: () => _showAddItemDialog(context, responsive),
            icon: Icon(
              Icons.add_circle_outline,
              color: const Color(0xFF10B981),
              size: responsive.getIconSize(20),
            ),
          ),
          IconButton(
            onPressed: () => _showEditRoomDialog(context, responsive),
            icon: Icon(
              Icons.edit,
              color: const Color(0xFF2563EB),
              size: responsive.getIconSize(20),
            ),
          ),
          IconButton(
            onPressed: () => _confirmDeleteRoom(context, responsive),
            icon: Icon(
              Icons.delete_outline,
              color: Colors.red,
              size: responsive.getIconSize(20),
            ),
          ),
        ],
      ) : null,
      children: [
        if (widget.room.items.isEmpty)
          Padding(
            padding: EdgeInsets.all(responsive.getSpacing(16)),
            child: Text(
              'No items added yet',
              style: TextStyle(
                fontSize: responsive.getFontSize(14),
                color: const Color(0xFF9CA3AF),
              ),
            ),
          )
        else
          ...widget.room.items.map((item) => _buildItemTile(context, item, responsive)),
      ],
    );
  }

  Widget _buildItemTile(BuildContext context, RoomItem item, ResponsiveHelper responsive) {
    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: responsive.getSpacing(16),
        vertical: responsive.getSpacing(4),
      ),
      padding: EdgeInsets.all(responsive.getSpacing(12)),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.itemName,
                  style: TextStyle(
                    fontSize: responsive.getFontSize(14),
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1F2937),
                  ),
                ),
                SizedBox(height: responsive.getSpacing(4)),
                Text(
                  'Quantity: ${item.quantity} ${item.unit}',
                  style: TextStyle(
                    fontSize: responsive.getFontSize(12),
                    color: const Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
          if (widget.showActions) ...[
            IconButton(
              onPressed: () => _showAddItemDialog(context, responsive, existingItem: item),
              icon: Icon(
                Icons.edit,
                color: const Color(0xFF2563EB),
                size: responsive.getIconSize(18),
              ),
            ),
            IconButton(
              onPressed: () => _confirmDeleteItem(context, item, responsive),
              icon: Icon(
                Icons.delete_outline,
                color: Colors.red,
                size: responsive.getIconSize(18),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _editRoom(String newRoomName) async {
    setState(() => _isOperating = true);
    
    final response = await RequirementFormService.editRoom(
      projectId: widget.projectId,
      roomId: widget.room.id,
      roomName: newRoomName,
    );

    if (response.success && response.data != null) {
      final updatedRoom = ProjectRoom.fromMap(response.data as Map<String, dynamic>);
      widget.onRoomUpdated(updatedRoom);
      ToastHelper.showSuccess('Room updated successfully');
    } else {
      ToastHelper.showError(response.message);
    }
    
    if (mounted) setState(() => _isOperating = false);
  }

  Future<void> _deleteRoom() async {
    setState(() => _isOperating = true);

    final response = await RequirementFormService.deleteRoom(
      projectId: widget.projectId,
      roomId: widget.room.id,
    );

    if (response.success) {
      ToastHelper.showSuccess('Room deleted successfully');
      if (widget.onRoomDeleted != null) {
        widget.onRoomDeleted!();
      }
    } else {
      ToastHelper.showError(response.message);
    }
    
    if (mounted) setState(() => _isOperating = false);
  }

  Future<void> _addOrUpdateItem(RoomItem? existingItem, String itemName, int quantity, String unit) async {
    final isCreating = existingItem == null;
    final tempItem = RoomItem(
      id: isCreating ? 'temp_${DateTime.now().millisecondsSinceEpoch}' : existingItem.id,
      itemName: itemName,
      quantity: quantity,
      unit: unit,
      // notes: existingItem?.notes ?? '',
    );

    final originalItems = List<RoomItem>.from(widget.room.items);
    
    setState(() {
      final updatedItems = List<RoomItem>.from(widget.room.items);
      if (isCreating) {
        updatedItems.add(tempItem);
      } else {
        final index = updatedItems.indexWhere((item) => item.id == existingItem.id);
        if (index != -1) {
          updatedItems[index] = tempItem;
        }
      }
      widget.onRoomUpdated(widget.room.copyWith(items: updatedItems));
    });

    final response = await RequirementFormService.updateRoomItem(
      projectId: widget.projectId,
      roomId: widget.room.id,
      itemId: isCreating ? null : existingItem.id,
      itemName: itemName,
      quantity: quantity,
      unit: unit,
    );

    if (response.success && response.data != null) {
      final updatedRoom = ProjectRoom.fromMap(response.data as Map<String, dynamic>);
      widget.onRoomUpdated(updatedRoom);
      ToastHelper.showSuccess(isCreating ? 'Item added successfully' : 'Item updated successfully');
    } else {
      ToastHelper.showError(response.message);
      // Revert if API fails
      widget.onRoomUpdated(widget.room.copyWith(items: originalItems));
    }
  }

  Future<void> _deleteItem(RoomItem item) async {
    if (widget.onItemDeleted != null) {
      widget.onItemDeleted!(item.id);
    }
    ToastHelper.showSuccess('Item deleted successfully');
    
    final response = await RequirementFormService.deleteRoomItem(
      projectId: widget.projectId,
      roomId: widget.room.id,
      itemId: item.id,
    );

    if (!response.success) {
      ToastHelper.showError(response.message);
      widget.onRefresh();
    }
  }

  void _showEditRoomDialog(BuildContext context, ResponsiveHelper responsive) {
    final controller = TextEditingController(text: widget.room.roomName);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Room Name'),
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
            onPressed: () {
              final roomName = controller.text.trim();
              if (roomName.isNotEmpty && roomName != widget.room.roomName) {
                _editRoom(roomName);
                Navigator.pop(context);
              } else if (roomName == widget.room.roomName) {
                Navigator.pop(context);
              }
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  void _showAddItemDialog(BuildContext context, ResponsiveHelper responsive, {RoomItem? existingItem}) {
    final nameController = TextEditingController(text: existingItem?.itemName ?? '');
    final quantityController = TextEditingController(text: existingItem?.quantity.toString() ?? '');
    final unitController = TextEditingController(text: existingItem?.unit ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(existingItem == null ? 'Add Item' : 'Edit Item'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Item Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: quantityController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Quantity',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: unitController,
              decoration: const InputDecoration(
                labelText: 'Unit (e.g., pieces, kg, meters)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final name = nameController.text.trim();
              final quantity = int.tryParse(quantityController.text) ?? 0;
              final unit = unitController.text.trim();

              if (name.isNotEmpty && quantity > 0 && unit.isNotEmpty) {
                _addOrUpdateItem(existingItem, name, quantity, unit);
                Navigator.pop(context);
              }
            },
            child: Text(existingItem == null ? 'Add' : 'Update'),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteRoom(BuildContext context, ResponsiveHelper responsive) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Room'),
        content: Text('Are you sure you want to delete "${widget.room.roomName}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              _deleteRoom();
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteItem(BuildContext context, RoomItem item, ResponsiveHelper responsive) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Item'),
        content: Text('Are you sure you want to delete "${item.itemName}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              _deleteItem(item);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
