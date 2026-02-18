class Task {
  final String id;
  final String title;
  final String description;
  final String status;
  final String department;
  final String assignedTo;
  final String priority ;
  final String dueDate ;
  final String project ;
  final List<String> dependentTaskIds;

  Task({
    required this.priority,
    required this.dueDate,
    required this.project,
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.department,
    required this.assignedTo,
    this.dependentTaskIds = const [],
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    String assignedToName = '';
    if (json['assigneeId'] is Map) {
      assignedToName = json['assigneeId']['staffName']?.toString() ?? '';
    } else {
      assignedToName = json['assignedTo']?.toString() ?? '';
    }
    
    String projectName = '';
    if (json['projectId'] is Map) {
      projectName = json['projectId']['projectName']?.toString() ?? '';
    } else {
      projectName = json['project']?.toString() ?? '';
    }
    
    // Parse dependentTaskIds
    List<String> dependentIds = [];
    if (json['dependentTaskId'] is List) {
      dependentIds = (json['dependentTaskId'] as List).map((id) => id.toString()).toList();
    }
    
    return Task(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      status: json['status']?.toString() ?? 'queued',
      department: json['department']?.toString() ?? 'site',
      assignedTo: assignedToName,
      priority: json['priority']?.toString() ?? 'medium',
      dueDate: json['due']?.toString() ?? json['dueDate']?.toString() ?? '',
      project: projectName,
      dependentTaskIds: dependentIds,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'status': status,
      'department': department,
      'assignedTo': assignedTo,
      'priority': priority,
      'dueDate': dueDate,
      'project': project,
      'dependentTaskIds': dependentTaskIds,
    };
  }
}