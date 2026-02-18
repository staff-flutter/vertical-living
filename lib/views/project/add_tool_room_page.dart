import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';

// class AddToolRoomPage extends StatefulWidget {
//   const AddToolRoomPage({super.key});
//
//   @override
//   State<AddToolRoomPage> createState() => _AddToolRoomPageState();
// }
//
// class _AddToolRoomPageState extends State<AddToolRoomPage> {
//   final TextEditingController _toolRoomNameController = TextEditingController();
//   final TextEditingController _locationLandmarkController = TextEditingController();
//   final TextEditingController _allowedFromController = TextEditingController();
//   final TextEditingController _allowedToController = TextEditingController();
//   String? _selectedStaffMember;
//   bool _operatingStatus = true;
//
//   @override
//   void dispose() {
//     _toolRoomNameController.dispose();
//     _locationLandmarkController.dispose();
//     _allowedFromController.dispose();
//     _allowedToController.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:vertical_living/services/tools/tool_master_service.dart';

class AddToolRoomPage extends StatefulWidget {
  const AddToolRoomPage({super.key});

  @override
  State<AddToolRoomPage> createState() => _AddToolRoomPageState();
}

class _AddToolRoomPageState extends State<AddToolRoomPage> {
  final TextEditingController _toolRoomNameController = TextEditingController();
  final TextEditingController _locationLandmarkController = TextEditingController();
  final TextEditingController _allowedFromController = TextEditingController();
  final TextEditingController _allowedToController = TextEditingController();
  String? _selectedStaffMember;
  bool _operatingStatus = true;

  @override
  void dispose() {
    _toolRoomNameController.dispose();
    _locationLandmarkController.dispose();
    _allowedFromController.dispose();
    _allowedToController.dispose();
    super.dispose();
  }

  Future<void> _createRoom() async {
    // TODO: Get actual organizationId and toolCategory
    const String organizationId = 'your_organization_id';
    const String toolCategory = 'General'; // Default or add a field for it

    final Map<String, dynamic> response = await ToolMasterService.createTool(
      organizationId: organizationId,
      toolName: _toolRoomNameController.text,
      toolCategory: toolCategory,
      remarks: 'Location: ${_locationLandmarkController.text}, Allowed From: ${_allowedFromController.text}, Allowed To: ${_allowedToController.text}, Staff In-charge: ${_selectedStaffMember ?? 'N/A'}, Operating Status: ${_operatingStatus ? 'Active' : 'Inactive'}',
    );

    if (response['ok'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tool Room created successfully!')),
      );
      Navigator.pop(context); // Go back to the previous page
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to create Tool Room: ${response['message']}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Tool Room'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              _createRoom();
            },
            child: const Text('Create Room'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('Cancel'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Room Information
            const Text(
              'ROOM INFORMATION',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16.0),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _toolRoomNameController,
                    decoration: const InputDecoration(
                      labelText: 'Tool Room Name',
                      hintText: 'e.g., Central Site Store',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 16.0),
                Expanded(
                  child: TextField(
                    controller: _locationLandmarkController,
                    decoration: const InputDecoration(
                      labelText: 'Location / Landmark',
                      hintText: 'e.g., Block A, Basement',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32.0),

            // Issue & Return Timings
            const Text(
              'ISSUE & RETURN TIMINGS',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16.0),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _allowedFromController,
                    decoration: const InputDecoration(
                      labelText: 'Allowed From',
                      hintText: '09:00',
                      border: OutlineInputBorder(),
                      suffixIcon: Icon(Icons.access_time),
                    ),
                  ),
                ),
                const SizedBox(width: 16.0),
                Expanded(
                  child: TextField(
                    controller: _allowedToController,
                    decoration: const InputDecoration(
                      labelText: 'Allowed To',
                      hintText: '18:00',
                      border: OutlineInputBorder(),
                      suffixIcon: Icon(Icons.access_time),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32.0),

            // Personnel In-Charge
            const Text(
              'PERSONNEL IN-CHARGE',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16.0),
            DropdownButtonFormField<String>(
              value: _selectedStaffMember,
              decoration: const InputDecoration(
                labelText: 'Select Assigned In-Charge',
                border: OutlineInputBorder(),
              ),
              items: <String>['Staff Member 1', 'Staff Member 2', 'Staff Member 3']
                  .map<DropdownMenuItem<String>>((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
              onChanged: (String? newValue) {
                setState(() {
                  _selectedStaffMember = newValue;
                });
              },
              hint: const Text('Choose staff member'),
            ),
            const SizedBox(height: 32.0),

            // Operating Status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'Operating Status',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'Toggle off to temporarily close this room',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
                Checkbox(
                  value: _operatingStatus,
                  onChanged: (bool? newValue) {
                    setState(() {
                      _operatingStatus = newValue ?? false;
                    });
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
