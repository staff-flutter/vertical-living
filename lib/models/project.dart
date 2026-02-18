import 'dart:ui';

class Project {
  final String id;
  final String name;
  final String? description;
  final List<String> tags;
  final int durationDays;
  final DateTime startDate;
  final DateTime? endDate;
  final DateTime? dueDate;
  final String priority; // low, none, medium, high
  final String status; // Active, Delayed, In Progress, In Testing, On Track, On Hold, Approved, Cancelled, Planning, Invoice
  final String organizationId;
  final List<String>? staffList;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int completionPercentage;

  Project({
    required this.id,
    required this.name,
    this.description,
    this.tags = const [],
    required this.durationDays,
    required this.startDate,
    this.endDate,
    this.dueDate,
    required this.priority,
    required this.status,
    required this.organizationId,
    required this.completionPercentage,
    this.staffList,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Project.fromJson(Map<String, dynamic> json) {
    // Handle nested API response structure
    final projectInfo = json['projectInformation'] as Map<String, dynamic>? ?? {};
    
    // Parse tags - handle both List<String> and List<dynamic>
    List<String> parsedTags = [];
    if (json['tags'] != null) {
      if (json['tags'] is List) {
        parsedTags = (json['tags'] as List).map((tag) => tag.toString()).toList();
      }
    } else if (projectInfo['tags'] != null) {
      if (projectInfo['tags'] is List) {
        parsedTags = (projectInfo['tags'] as List).map((tag) => tag.toString()).toList();
      }
    }
    
    return Project(
      id: json['_id'] as String,
      name: json['projectName'] as String,
      description: json['description'] as String?,
      tags: parsedTags,
      durationDays: (projectInfo['durationInDays'] ?? projectInfo['duration'] ?? json['durationInDays']) as int? ?? 0,
      startDate: DateTime.parse((projectInfo['startDate'] ?? json['startDate']) as String),
      endDate: (projectInfo['endDate'] ?? json['endDate']) != null ? DateTime.parse((projectInfo['endDate'] ?? json['endDate']) as String) : null,
      dueDate: (projectInfo['dueDate'] ?? json['dueDate']) != null ? DateTime.parse((projectInfo['dueDate'] ?? json['dueDate']) as String) : null,
      priority: (projectInfo['priority'] ?? json['priority']) as String? ?? 'medium',
      status: (projectInfo['status'] ?? json['status']) as String? ?? 'Active',
      organizationId: json['organizationId'] as String,
      staffList: json['staffList'] != null ? List<String>.from(json['staffList']) : null,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      completionPercentage: json['completionPercentage'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'projectName': name,
      'description': description,
      'tags': tags,
      'durationInDays': durationDays,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate?.toIso8601String(),
      'dueDate': dueDate?.toIso8601String(),
      'priority': priority,
      'status': status,
      'organizationId': organizationId,
      'staffList': staffList,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  // Calculate progress based on completed stages (8 total stages)
  double getProgress({
    bool prerequisitesCompleted = false,
    bool clientRequirementsCompleted = false,
    bool siteMeasurementCompleted = false,
    bool sampleDesignCompleted = false,
    bool workScheduleCompleted = false,
    bool techConsultationCompleted = false,
    bool paymentCompleted = false,
    bool projectCompleted = false,
  }) {
    int completedStages = 0;
    const int totalStages = 8;
    
    if (prerequisitesCompleted) completedStages++;
    if (clientRequirementsCompleted) completedStages++;
    if (siteMeasurementCompleted) completedStages++;
    if (sampleDesignCompleted) completedStages++;
    if (workScheduleCompleted) completedStages++;
    if (techConsultationCompleted) completedStages++;
    if (paymentCompleted) completedStages++;
    if (projectCompleted) completedStages++;
    
    return (completedStages / totalStages * 100);
  }
  
  // Get progress from ProjectStageState
  double getProgressFromStageState(dynamic stageState) {
    if (stageState == null) return 0.0;
    
    return getProgress(
      prerequisitesCompleted: stageState.prerequisitesCompleted ?? false,
      clientRequirementsCompleted: stageState.clientRequirementsCompleted ?? false,
      siteMeasurementCompleted: stageState.siteMeasurementCompleted ?? false,
      sampleDesignCompleted: stageState.sampleDesignCompleted ?? false,
      workScheduleCompleted: stageState.workScheduleCompleted ?? false,
      techConsultationCompleted: stageState.techConsultationCompleted ?? false,
      paymentCompleted: false, // This would come from a different source
      projectCompleted: false, // This would come from a different source
    );
  }
  
  // Fallback progress calculation
  double get progress {
    if (endDate == null) return 0.0;
    final total = endDate!.difference(startDate).inDays;
    final elapsed = DateTime.now().difference(startDate).inDays;
    return (elapsed / total * 100).clamp(0, 100);
  }

  // Get priority color
  Color get priorityColor {
    switch (priority.toLowerCase()) {
      case 'high':
        return const Color(0xFFEF4444);
      case 'medium':
        return const Color(0xFFF59E0B);
      case 'low':
        return const Color(0xFF10B981);
      default:
        return const Color(0xFF6B7280);
    }
  }
}
