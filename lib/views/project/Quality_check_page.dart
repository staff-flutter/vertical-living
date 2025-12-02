import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/views/project/cleaning_sanitation.dart';
import 'package:vertical_living/views/project/installation_page.dart' hide SizedBox;
import 'package:image_picker/image_picker.dart';
import 'package:vertical_living/widgets/project_detail_page_drawer.dart';
import 'dart:io';

import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_event.dart';
import 'package:vertical_living/models/project.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/services/quality/quality_check_apis.dart';
import 'package:vertical_living/services/installation_apis.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/utils/stage_completion_helper.dart';
import 'package:vertical_living/widgets/back_button_widget.dart';
import 'package:vertical_living/widgets/image_gallery_viewer.dart';


// ---- Main Quality Check Page ----
class QualityCheckOverviewPage extends StatefulWidget {
  final Project project;
  final Organization organization;
  final UserRole userRole; // e.g. 'staff', 'cto', 'owner', 'worker'
  const QualityCheckOverviewPage({Key? key, required this.project, required this.userRole, required this.organization}) : super(key: key);

  @override
  State<QualityCheckOverviewPage> createState() => _QualityCheckOverviewPageState();
}

class _QualityCheckOverviewPageState extends State<QualityCheckOverviewPage> {
  Map<String, dynamic>? _qcDetails;
  Map<String, dynamic>? _installationDetails;
  bool loading = true;
  bool _loadingInstallationStatus = true;
  bool updating = false;
  bool _submittingComplete = false;
  String? error;

  // Removed installation dependency - quality check is now always accessible

  @override
  void initState() {
    super.initState();
    print('[QualityCheck] Initializing and calling _loadDetails');
    _loadDetails();
  }
  
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Refresh when returning to this page
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadDetails();
    });
  }

  bool _hasAccess() {
    if (widget.userRole == null) return false;
    return widget.userRole == UserRole.owner ||
        widget.userRole == UserRole.cto ||
        widget.userRole == UserRole.staff;

  }

  // Removed installation status loading - quality check is now independent

  Future<void> _loadDetails() async {
    setState(() { error = null; loading = true; });
    try {
      print('[QualityCheck] Fetching details for project ID: ${widget.project.id}');
      final response = await QualityCheckApi.fetchDetails(widget.project.id);
      print('[QualityCheck] Raw API response: $response');
      print('[QualityCheck] Response type: ${response.runtimeType}');
      print('[QualityCheck] Response keys: ${response?.keys?.toList()}');
      
      // Debug specific data sections
      if (response != null) {
        print('[QualityCheck] Timer data: ${response['timer']}');
        print('[QualityCheck] Rooms data: ${response['rooms']}');
        print('[QualityCheck] Form ID: ${response['_id']}');
        print('[QualityCheck] Wall sections data: ${response['wallSections']}');
      }
      
      setState(() { _qcDetails = response; });
      print('[QualityCheck] State updated with _qcDetails: $_qcDetails');
    } catch (e) {
      print('[QualityCheck] Error loading details: $e');
      setState(() { error = e.toString(); });
    }
    setState(() { loading = false; });
  }

  // ---- deadline dialog ----
  Future<void> _editDeadline() async {
    if (!_hasAccess()) return;
    final now = DateTime.now();
    final timer = _qcDetails?['timer'] ?? {};
    final deadline = timer['deadLine'] != null ? DateTime.parse(timer['deadLine']) : now.add(Duration(days: 15));
    DateTime selected = deadline;
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Edit Deadline'),
        content: StatefulBuilder(builder: (context, setDialog) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Selected: ${DateFormat('dd MMM yyyy, hh:mm a').format(selected)}'),
            ElevatedButton(
              onPressed: () async {
                final d = await showDatePicker(context: context, initialDate: selected, firstDate: now, lastDate: now.add(Duration(days: 360)));
                if (d != null) {
                  final t = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(selected));
                  if (t != null) {
                    setDialog(() {
                      selected = DateTime(d.year, d.month, d.day, t.hour, t.minute);
                    });
                  }
                }
              },
              child: Text('Pick Date & Time'),
            ),
          ],
        )),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text("Cancel")),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              setState(() => updating = true);
              try {
                await QualityCheckApi.updateDeadline(
                  projectId: widget.project.id,
                  formId: _qcDetails!['_id'],
                  deadLine: selected,
                );
                await _loadDetails();
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Deadline updated successfully')));
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
              }
              setState(() => updating = false);
            },
            child: Text("Update"),
          )
        ],
      ),
    );
  }

  // ---- mark as complete ----
  // Future<void> _handleStageComplete() async {
  //   if (!_hasAccess()) return;
  //   setState(() => updating = true);
  //   try {
  //     await QualityCheckApi.markCompleted(widget.project.id);
  //     await _loadDetails();
  //     Navigator.pushReplacement(
  //       context,
  //       MaterialPageRoute(
  //         builder: (context) => CleaningOverviewPage(
  //           project: widget.project,
  //           organization: widget.organization,
  //           userRole: widget.userRole,
  //         ),
  //       ),
  //     );
  //     ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Stage marked as completed')));
  //   } catch (e) {
  //     ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
  //   }
  //   setState(() => updating = false);
  // }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isWide = width > 640;
    final r = ResponsiveHelper(context);

    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          elevation: 1,
          backgroundColor: Colors.white,
          leading: Padding(
            padding: EdgeInsets.only(left: r.getSpacing(12)),
            child: BackButtonWidget(
              color: const Color(0xFF374151),
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => InstallationPage(
                      project: widget.project,
                      organization: widget.organization,
                      userRole: widget.userRole,
                    ),
                  ),
                );
              },
            ),
          ),
          titleSpacing: 0,
          title: Row(
            children: [
              Icon(Icons.verified, color: const Color(0xFF2563EB), size: 24),
              SizedBox(width: 10),
              Text('Quality Check', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: const Color(0xFF1F2937))),
            ],
          ),
          actions: [
            Builder(
              builder: (context) => IconButton(
                icon: Icon(Icons.menu, color: const Color(0xFF374151), size: r.getIconSize(24)),
                onPressed: () => Scaffold.of(context).openDrawer(),
              ),
            ),
          ],),
        drawer:ProjectDetailPageDrawer(
            project: widget.project, organization: widget.organization, userRole: widget.userRole),
          body: loading
            ? Center(child: CircularProgressIndicator())
            : error != null
            ? Center(child: Text(error!))
            : SingleChildScrollView(
          padding: EdgeInsets.symmetric(vertical: 7, horizontal: isWide ? 24 : 7),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // STAGE ACTIONS AND TIMINGS
              _buildActionButtons(r),
              SizedBox(height: 8),
              _buildStageTimings(r),
              SizedBox(height: r.space(13)),
              // ROOMS
              Text("Rooms", style: TextStyle(fontWeight: FontWeight.bold, fontSize: r.fs(16))),
              Builder(builder: (context) {
                print('[QualityCheck] Building rooms card with data: ${_qcDetails?['rooms']}');
                return _buildRoomsCard(isWide, r);
              }),
              SizedBox(height: r.space(20)),
              Text("Walls SOP Section", style: TextStyle(fontWeight: FontWeight.bold, fontSize: r.fs(16))),

              Builder(builder: (context) {
                print('[QualityCheck] Building wall sections with data: ${_qcDetails?['wallSections']}');
                return Row(
                  children: [
                    Expanded(child: _wallSectionCard("Admin Section", r)),
                    SizedBox(width: 9),
                    Expanded(child: _wallSectionCard("Worker Section", r)),
                  ],
                );
              })
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButtons(ResponsiveHelper r) {
    final completed = _qcDetails?['timer']?['completedAt'] != null;
    print('[QualityCheck] Building action buttons - completed: $completed');
    print('[QualityCheck] Timer data in action buttons: ${_qcDetails?['timer']}');
    
    return Column(
      children: [

        StageCompletionHelper.buildCompletionButton(
          context: context,
          stageIndex: 12,
          canAccess: _hasAccess(),
          isLoading: _submittingComplete,
          onPressed: () async {
            if (_submittingComplete) return;
            if (StageCompletionHelper.checkAndShowIfCompleted(context, 12, onNavigateNext: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => CleaningOverviewPage(project: widget.project, organization: widget.organization, userRole: widget.userRole),
                ),
              );
            })) return;

            setState(() => _submittingComplete = true);

            try {
              print('✅ Completing stage for project: ${widget.project.id}');
              final result = await QualityCheckApi.markCompleted(widget.project.id);
              print('✅ Stage completion result: $result');
              context.read<ProjectStageBloc>().add(CompleteStage(widget.project.id, 12));
              ToastHelper.showSuccess('Quality Check stage completed');

              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => CleaningOverviewPage(project: widget.project, organization: widget.organization, userRole: widget.userRole),
                ),
              );
            } catch (e) {
              ToastHelper.showError('Failed to complete stage');
            } finally {
              setState(() => _submittingComplete = false);
            }
          },
          height: r.getButtonHeight(),
          fontSize: r.getFontSize(16),
          iconSize: r.getIconSize(20),
        ),
        SizedBox(height: r.getSpacing(12)),
        SizedBox(
          width: double.infinity,
          height: r.getButtonHeight(),
          child: ElevatedButton.icon(
            onPressed: _hasAccess() ? () {
              context.read<ProjectStageBloc>().add(ResetStage(widget.project.id, 12));
              ToastHelper.showSuccess('Quality Check stage reset');
            } : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: _hasAccess() ? const Color(0xFFDC2626) : const Color(0xFFD1D5DB),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 0,
            ),
            icon: Icon(Icons.restart_alt, size: r.getIconSize(20)),
            label: Text('Reset Stage', style: TextStyle(fontSize: r.getFontSize(16), fontWeight: FontWeight.w600, color: Colors.white)),
          ),
        ),
        SizedBox(height: r.getSpacing(12)),
        SizedBox(
          width: double.infinity,
          height: r.getButtonHeight(),
          child: ElevatedButton.icon(
            onPressed: _hasAccess() ? () => ToastHelper.showSuccess('Document shared') : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: _hasAccess()? const Color(0xFF10B981) : const Color(0xFFD1D5DB),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 0,
            ),
            icon: Icon(Icons.share, size: r.getIconSize(20)),
            label: Text('Share Doc', style: TextStyle(fontSize: r.getFontSize(16), fontWeight: FontWeight.w600, color: Colors.white)),
          ),
        ),
      ],
    );
  }

  Widget _buildStageTimings(ResponsiveHelper r) {
    final timer = _qcDetails?['timer'] ?? {};
    print('[QualityCheck] Building stage timings with timer: $timer');
    
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Stage Timings', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            SizedBox(height: 8),
            if (timer['startedAt'] != null)
              Text('Started: ${DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.parse(timer['startedAt']))}'),
            if (timer['deadLine'] != null)
              Row(
                children: [
                  Text('Deadline: ${DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.parse(timer['deadLine']))}'),
                  if (_hasAccess()) ...[
                    SizedBox(width: 8),
                    IconButton(
                      icon: Icon(Icons.edit, size: 16),
                      onPressed: _editDeadline,
                    ),
                  ],
                ],
              ),
            if (timer['completedAt'] != null)
              Text('Completed: ${DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.parse(timer['completedAt']))}'),
          ],
        ),
      ),
    );
  }

  Widget _buildRoomsCard(bool isWide, ResponsiveHelper r) {
    final rooms = _qcDetails?['rooms'] as List? ?? [];
    if (rooms.isEmpty) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.all(24),
        margin: EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: Colors.grey[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Center(
          child: Column(
            children: [
              Icon(Icons.meeting_room, size: 48, color: Colors.grey[400]),
              SizedBox(height: 12),
              Text("No Rooms Created Yet", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16, color: Colors.grey[600])),
              Text("Add rooms in client requirement stage", style: TextStyle(fontSize: 14, color: Colors.grey[500])),
            ],
          ),
        ),
      );
    }
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(8),
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        children: rooms.map<Widget>((room) =>
            Container(
              width: isWide ? 150 : 120,
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () async {
                  final roomName = room['roomName'] ?? 'Unknown Room';
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => RoomQualityCheckPage(
                        projectId: widget.project.id,
                        roomName: roomName,
                        userRole: widget.userRole.toString().split('.').last,
                      ),
                    ),
                  );
                  // Refresh data when returning from room page
                  await _loadDetails();
                },
                child: Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.meeting_room_rounded, color: Colors.blue[700], size: 32),
                        SizedBox(height: 8),
                        Text(
                          room['roomName'] ?? 'Room',
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: Colors.black87),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 4),
                        Text(
                          "${room['tasks']?.length ?? 0} tasks",
                          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            )
        ).toList(),
      ),
    );
  }


  Widget _wallSectionCard(String title, ResponsiveHelper r) {
    final wallSections = _qcDetails?['wallSections'] ?? {};
    final sectionKey = title.toLowerCase().contains('admin') ? 'admin' : 'worker';
    final sectionData = wallSections[sectionKey] ?? {};
    
    print('[QualityCheck] Building wall section "$title" with key "$sectionKey"');
    print('[QualityCheck] Section data: $sectionData');
    
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            if (sectionData.isEmpty)
              Text('No data available')
            else
              ...sectionData.entries.map<Widget>((entry) {
                print('[QualityCheck] Processing section entry: ${entry.key} = ${entry.value}');
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: 2),
                  child: Text('${entry.key}: ${entry.value}'),
                );
              }).toList(),
          ],
        ),
      ),
    );
  }

  // Removed installation error box - quality check is now always accessible
}
class RoomQualityCheckPage extends StatefulWidget {
  final String projectId;
  final String roomName;
  final String userRole; // owner, CTO, staff, worker

  const RoomQualityCheckPage({
    Key? key,
    required this.projectId,
    required this.roomName,
    required this.userRole,
  }) : super(key: key);

  @override
  State<RoomQualityCheckPage> createState() => _RoomQualityCheckPageState();
}

class _RoomQualityCheckPageState extends State<RoomQualityCheckPage> {
  Map<String, dynamic>? room;
  bool loading = true;
  String? error;
  int? editIndex;
  Map<int, String?> editImagePaths = {}; // Store selected images for each edit row

  @override
  void initState() { super.initState(); fetch(); }

  bool canEdit(){
    if(widget.userRole==null) return false;
    return widget.userRole == 'owner' || widget.userRole == 'CTO' || widget.userRole == 'staff';
  }

  Future<void> fetch() async {
    setState(() {loading = true; error = null;});
    try {
      final response = await QualityCheckApi.fetchDetails(widget.projectId);
      print('Full API response: $response');
      
      if (response != null && response['rooms'] != null) {
        final rooms = response['rooms'] as List;
        room = rooms.firstWhere((r) => r['roomName'] == widget.roomName, orElse: () => {'tasks': []});
      } else {
        // Fallback: use the response directly if it's already room data
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error in loading itmes')));
        room = response;
      }
      
      print('Fetched room data: ${room?['tasks']?.length} tasks');
      print('Updated room tasks: ${room?['tasks']?.map((t) => '${t['workName']}: ${t['upload'] != null ? 'has upload' : 'no upload'}').toList()}');
    } catch (e) {
      error = e.toString();
      print('Fetch error: $e');
    }
    setState(() {loading = false;});
  }

  Future<void> _deleteItem(String id) async {
    try {
      await QualityCheckApi.deleteItem(projectId: widget.projectId, roomName: widget.roomName, itemId: id);
      await fetch();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> _editItem(int i, Map<String, dynamic> payload) async {
    try {
      final item = items[i];
      print('Editing item ${item['_id']} with payload: ${payload.keys.toList()}');
      final result = await QualityCheckApi.editItem(
        projectId: widget.projectId, roomName: widget.roomName, itemId: item['_id'], payload: payload,
      );
      print('Edit API result: ${result?.keys?.toList()}');
      setState(() {
        editIndex = null;
        editImagePaths.remove(i); // Clear stored image path
      });
      
      // Check if result contains rooms array (full project data)
      if (result != null && result['rooms'] != null) {
        final rooms = result['rooms'] as List;
        final updatedRoom = rooms.firstWhere((r) => r['roomName'] == widget.roomName, orElse: () => null);
        if (updatedRoom != null) {
          print('Using updated room data from edit result');
          setState(() {
            room = updatedRoom;
          });
        } else {
          print('Room not found in edit result, fetching...');
          await fetch();
        }
      } else {
        print('Edit result does not contain rooms, fetching...');
        await fetch();
        print('After fetch - room has ${room?['tasks']?.length} tasks');
      }
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Task updated successfully')));
    } catch (e) {
      print('Edit error: $e');
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> _showAddDialog() async {
    final workNameCtrl = TextEditingController();
    final remarksCtrl = TextEditingController();
    String status = 'pending';
    List<String> selectedImagePaths = [];
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    
    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          return AlertDialog(
            title: Text("Add Task"),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(controller: workNameCtrl, decoration: InputDecoration(labelText: "Work Name")),
                  SizedBox(height: 16),
                  TextField(controller: remarksCtrl, decoration: InputDecoration(labelText: "Remarks")),
                  SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: status,
                    items: ['pending', 'completed'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
                    onChanged: (v) {
                      status = v!;
                      setDialogState(() {});
                    },
                    decoration: InputDecoration(labelText: "Status"),
                  ),
                  SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          selectedImagePaths.isNotEmpty ? '${selectedImagePaths.length} files selected' : 'No files selected', 
                          style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: () async {
                          print('Upload button clicked - starting image picker');
                          try {
                            final ImagePicker picker = ImagePicker();
                            print('ImagePicker initialized');
                            
                            final XFile? image = await picker.pickImage(
                              source: ImageSource.gallery,
                              maxWidth: 1024,
                              maxHeight: 1024,
                              imageQuality: 80,
                            );
                            
                            print('Image picker result: ${image?.path}');
                            
                            if (image != null) {
                              setDialogState(() {
                                selectedImagePaths = [image.path];
                              });
                              print('Image selected: ${image.path}');
                              scaffoldMessenger.showSnackBar(
                                SnackBar(content: Text('Image selected: ${image.name}'))
                              );
                            } else {
                              print('No image selected');
                              scaffoldMessenger.showSnackBar(
                                SnackBar(content: Text('No image selected'))
                              );
                            }
                          } catch (e) {
                            print('Image picker error: $e');
                            scaffoldMessenger.showSnackBar(
                              SnackBar(content: Text('Error selecting image: $e'))
                            );
                          }
                        },
                        icon: Icon(Icons.upload, size: 16),
                        label: Text('Upload', style: TextStyle(fontSize: 12)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: Text("Cancel")),
              ElevatedButton(
                onPressed: () async {
                  final payload = {
                    'workName': workNameCtrl.text,
                    'remarks': remarksCtrl.text,
                    'status': status,
                  };
                  
                  if (selectedImagePaths.isNotEmpty) {
                    payload['file'] = selectedImagePaths.first;
                  }
                  
                  print('Adding task with payload: $payload');
                  print('Selected image paths: $selectedImagePaths');
                  Navigator.pop(ctx);
                  
                  try {
                    Map<String, dynamic> apiPayload = {
                      'workName': workNameCtrl.text,
                      'remarks': remarksCtrl.text,
                      'status': status,
                    };
                    
                    // Convert file path to actual file for upload
                    if (selectedImagePaths.isNotEmpty) {
                      final file = File(selectedImagePaths.first);
                      if (await file.exists()) {
                        apiPayload['file'] = await MultipartFile.fromFile(
                          selectedImagePaths.first,
                          filename: selectedImagePaths.first.split('/').last,
                        );
                        print('File converted to MultipartFile: ${selectedImagePaths.first.split('/').last}');
                      } else {
                        print('File does not exist: ${selectedImagePaths.first}');
                      }
                    }
                    
                    print('Final API payload keys: ${apiPayload.keys.toList()}');
                    print('Has file: ${apiPayload.containsKey('file')}');
                    
                    final result = await QualityCheckApi.addItem(
                      projectId: widget.projectId,
                      roomName: widget.roomName,
                      payload: apiPayload,
                    );
                    print('Add item API result: $result');
                    
                    // Use the result directly since it contains the updated room data
                    if (result != null && result['roomName'] == widget.roomName) {
                      setState(() {
                        room = result;
                      });
                      print('Updated room data from API result: ${result['tasks']?.length} tasks');
                    } else {
                      await fetch();
                      print('Fetched updated room data after adding item');
                    }
                    scaffoldMessenger.showSnackBar(SnackBar(content: Text('Task added successfully')));
                  } catch (e) {
                    print('Error adding task: $e');
                    scaffoldMessenger.showSnackBar(SnackBar(content: Text(e.toString())));
                  }
                },
                child: Text("Save"),
              )
            ],
          );
        },
      ),
    );
  }

  List get items => (room?['tasks'] ?? []);

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    final width = MediaQuery.of(context).size.width;
    final isWide = width > 540;

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(),
        title: Text("${widget.roomName}", style: TextStyle(fontWeight: FontWeight.bold, fontSize: r.getFontSize(20))),
        actions: [SizedBox(width: 17)],
      ),
      body: loading
          ? Center(child: CircularProgressIndicator())
          :SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: isWide ? 20 : 5, vertical: 13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Container(
                width: 800,
                decoration: BoxDecoration(color: Color(0xFFF5F7FA), borderRadius: BorderRadius.circular(10)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Table header
                    Container(
                        decoration: BoxDecoration(color: Colors.blue[50]),
                        padding: EdgeInsets.symmetric(vertical: isWide ? 13 : 8),
                        child: Row(
                            children: [
                              _tblCell("Work Name", r, flex: 3, isHeader:true),
                              _tblCell("Status", r, flex: 2, isHeader:true),
                              _tblCell("Remarks", r, flex: 3, isHeader:true),
                              _tblCell("Upload", r, flex: 2, isHeader:true),
                              _tblCell("Actions", r, flex: 3, isHeader:true),
                            ]
                        )
                    ),
                    Divider(height: 1, thickness: 1),
                    // Table rows
                    if (items.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 33),
                        child: Center(child: Text("No tasks yet.", style: TextStyle(fontSize: r.getFontSize(12)))),
                      ),
                    ...List.generate(items.length, (i) =>
                    editIndex == i
                        ? _editRow(items[i], i, r, isWide)
                        : _displayRow(items[i], i, r, isWide)
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: isWide ? 30 : 16),
            if (canEdit())
              Center(
                child: ElevatedButton.icon(
                  onPressed: _showAddDialog,
                  icon: Icon(Icons.add),
                  label: Text("Add Task", style: TextStyle(fontSize: r.getFontSize(14), color: Colors.white, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    padding: EdgeInsets.symmetric(horizontal: 17, vertical: 11),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _tblCell(String text, ResponsiveHelper r, {int flex=1, bool isHeader=false}) {
    return Expanded(
        flex: flex,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3.5),
          child: Text(text, style: TextStyle(fontSize: r.getFontSize(isHeader ? 16 : 13), fontWeight: isHeader ? FontWeight.bold : FontWeight.w600)),
        )
    );
  }

  Widget _displayRow(dynamic item, int i, ResponsiveHelper r, bool isWide) {
    return Row(
      children: [
        _tblCell(item['workName'] ?? '-', r, flex: 3),
        _tblCell(item['status'] ?? '-', r, flex: 2),
        _tblCell(item['remarks'] ?? '-', r, flex:3),
        Expanded(flex: 2, child: item['upload'] != null
            ? (item['upload'] is Map && item['upload']['url'] != null
                ? GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ImageGalleryViewer(
                            imageUrls: [item['upload']['url']],
                            initialIndex: 0,
                          ),
                        ),
                      );
                    },
                    child: Image.network(item['upload']['url'], width: isWide ? 38 : 32, height: isWide ? 38 : 32, fit: BoxFit.cover)
                  )
                : Icon(Icons.image, color: Colors.green, size: isWide ? 28 : 21))
            : Icon(Icons.insert_drive_file_outlined, color: Colors.grey, size: isWide ? 28 : 21)),
        Expanded(
          flex: 3,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              if (canEdit())
                ...[
                  ElevatedButton(
                    onPressed: () => setState(() => editIndex = i),
                    child: Text("Edit", style: TextStyle(fontSize: r.getFontSize(12), color: Colors.white)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
                      padding: EdgeInsets.symmetric(horizontal: 8),
                    ),
                  ),
                  SizedBox(width: 4),
                  ElevatedButton(
                    onPressed: () async => await _deleteItem(item['_id']),
                    child: Text("Delete", style: TextStyle(fontSize: r.getFontSize(12), color: Colors.white)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
                      padding: EdgeInsets.symmetric(horizontal: 8),
                    ),
                  ),
                ]
            ],
          ),
        ),
      ],
    );
  }

  Widget _editRow(dynamic item, int i, ResponsiveHelper r, bool isWide) {
    final workNameCtrl = TextEditingController(text: item['workName']);
    final remarksCtrl = TextEditingController(text: item['remarks']);
    String status = item['status'] ?? 'pending';
    // Use stored image path or existing upload URL
    String? selectedImagePath = editImagePaths[i] ?? (item['upload'] is Map ? item['upload']['url'] : null);
    
    return StatefulBuilder(
      builder: (context, setRowState) {
        
        return Column(
          children: [
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextField(controller: workNameCtrl, decoration: InputDecoration(border: OutlineInputBorder(), isDense:true, contentPadding:EdgeInsets.all(7))),
                ),
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField<String>(
                    value: status,
                    items: ['pending', 'completed'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
                    onChanged: (v) => status = v!,
                    style: TextStyle(fontSize: r.getFontSize(12)),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: TextField(controller: remarksCtrl, decoration: InputDecoration(border: OutlineInputBorder(), isDense:true, contentPadding:EdgeInsets.all(7))),
                ),
                Expanded(
                  flex: 2,
                  child: Column(
                    children: [
                      if (selectedImagePath != null)
                        GestureDetector(
                          onTap: selectedImagePath.startsWith('http') ? () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ImageGalleryViewer(
                                  imageUrls: [selectedImagePath],
                                  initialIndex: 0,
                                ),
                              ),
                            );
                          } : null,
                          child: Container(
                            width: isWide ? 28 : 22,
                            height: isWide ? 28 : 22,
                            child: selectedImagePath.startsWith('http')
                                ? Image.network(selectedImagePath, fit: BoxFit.cover)
                                : Icon(Icons.image, color: Colors.green),
                          ),
                        )
                      else
                        Icon(Icons.insert_drive_file_outlined, color: Colors.grey),
                      SizedBox(height: 4),
                      ElevatedButton(
                        onPressed: () async {
                          try {
                            final ImagePicker picker = ImagePicker();
                            final XFile? image = await picker.pickImage(
                              source: ImageSource.gallery,
                              maxWidth: 1024,
                              maxHeight: 1024,
                              imageQuality: 80,
                            );
                            if (image != null) {
                              setState(() {
                                editImagePaths[i] = image.path;
                              });
                              print('Edit row - Image selected: ${image.path}');
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Image selected: ${image.name}'))
                              );
                            } else {
                              print('Edit row - No image selected');
                            }
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Error: $e'))
                            );
                          }
                        },
                        child: Text('Upload', style: TextStyle(fontSize: r.getFontSize(10))),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      ElevatedButton(
                        onPressed: () async {
                          Map<String, dynamic> payload = {
                            'workName': workNameCtrl.text,
                            'remarks': remarksCtrl.text,
                            'status': status,
                          };
                          
                          // Get the current selected image path
                          final currentImagePath = editImagePaths[i];
                          
                          // Convert file path to MultipartFile if new image selected
                          if (currentImagePath != null && !currentImagePath.startsWith('http')) {
                            final file = File(currentImagePath);
                            if (await file.exists()) {
                              payload['file'] = await MultipartFile.fromFile(
                                currentImagePath,
                                filename: currentImagePath.split('/').last,
                              );
                              print('Added MultipartFile to edit payload: ${currentImagePath.split('/').last}');
                            } else {
                              print('File does not exist: $currentImagePath');
                            }
                          } else {
                            print('No new image selected for edit (currentImagePath: $currentImagePath)');
                          }
                          
                          print('Edit payload has file: ${payload.containsKey('file')}');
                          await _editItem(i, payload);
                        },
                        child: Text("Save", style: TextStyle(fontSize: r.getFontSize(11), color: Colors.white)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
                          padding: EdgeInsets.symmetric(horizontal: 8),
                        ),
                      ),
                      SizedBox(width: 4),
                      ElevatedButton(
                        onPressed: () => setState(() => editIndex = null),
                        child: Text("Cancel", style: TextStyle(fontSize: r.getFontSize(11), color: Colors.white)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
                          padding: EdgeInsets.symmetric(horizontal: 8),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
