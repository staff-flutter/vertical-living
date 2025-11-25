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
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      status: json['status'] ?? 'queued',
      department: json['department'] ?? 'site',
      assignedTo: json['assignedTo'] ?? '',
      priority: json['priority'] ?? 'medium',
      dueDate: json['dueDate'] ?? '',
      project: json['project'] ?? '',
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
    };
  }
}