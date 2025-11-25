import 'room_item.dart';

class RequirementForm {
  final String id;
  final String projectId;
  final String status;
  final bool isEditable;
  final String? shareToken;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final DateTime? deadLine;
  final List<ProjectRoom> rooms;
  final List<UploadedFile> commonFiles;
  final ClientData? clientData;

  RequirementForm({
    required this.id,
    required this.projectId,
    required this.status,
    required this.isEditable,
    this.shareToken,
    this.startedAt,
    this.completedAt,
    this.deadLine,
    this.rooms = const [],
    this.commonFiles = const [],
    this.clientData,
  });

  factory RequirementForm.fromMap(Map<String, dynamic> m) =>
      RequirementForm(
        id: m['_id']?.toString() ?? '',
        projectId: m['projectId']?.toString() ?? '',
        status: m['status']?.toString() ?? '',
        isEditable: m['isEditable'] == true,
        shareToken: m['shareToken']?.toString(),
        startedAt: m['timer']?['startedAt'] != null ? DateTime.tryParse(
            m['timer']['startedAt']) : null,
        completedAt: m['timer']?['completedAt'] != null ? DateTime.tryParse(
            m['timer']['completedAt']) : null,
        deadLine: m['timer']?['deadLine'] != null ? DateTime.tryParse(
            m['timer']['deadLine']) : null,
        rooms: (m['rooms'] as List<dynamic>?)
            ?.map((room) => ProjectRoom.fromMap(room as Map<String, dynamic>))
            .toList() ?? [],
        commonFiles: (m['uploads'] as List<dynamic>?)
            ?.map((file) => UploadedFile.fromMap(file as Map<String, dynamic>))
            .toList() ?? [],
        clientData: m['clientData'] != null ? ClientData.fromMap(
            m['clientData']) : null,
      );

  Map<String, dynamic> toMap() =>
      {
        '_id': id,
        'projectId': projectId,
        'status': status,
        'isEditable': isEditable,
        'shareToken': shareToken,
        'timer': {
          'startedAt': startedAt?.toIso8601String(),
          'completedAt': completedAt?.toIso8601String(),
          'deadLine': deadLine?.toIso8601String(),
        },
        'rooms': rooms.map((room) => room.toMap()).toList(),
        'uploads': commonFiles.map((file) => file.toMap()).toList(),
        'clientData': clientData?.toMap(),
      };
}
