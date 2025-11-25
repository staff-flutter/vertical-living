abstract class ProjectEvent {}

class GetAllProjects extends ProjectEvent {
  final String orgId;
  GetAllProjects(this.orgId);
}

class CreateProject extends ProjectEvent {
  final String organizationId;
  final String name;
  final String? description;
  final List<String>? tags;
  final int durationDays;
  final DateTime startDate;
  final DateTime? endDate;
  final DateTime? dueDate;
  final String priority;
  final String status;

  CreateProject({
    required this.organizationId,
    required this.name,
    this.description,
    this.tags,
    required this.durationDays,
    required this.startDate,
    this.endDate,
    this.dueDate,
    this.priority = 'medium',
    this.status = 'Active',
  });
}

class GetWorkersByProject extends ProjectEvent {
  final String projectId;
  GetWorkersByProject(this.projectId);
}

class InviteWorkerToProject extends ProjectEvent {
  final String organizationId;
  final String projectId;
  InviteWorkerToProject(this.organizationId, this.projectId);
}

class RemoveWorkerFromProject extends ProjectEvent {
  final String orgId;
  final String workerId;
  final String projectId;
  RemoveWorkerFromProject(this.orgId, this.workerId, this.projectId);
}

class GetClientsByProject extends ProjectEvent {
  final String orgId;
  final String projectId;
  GetClientsByProject(this.orgId, this.projectId);
}

class InviteClientToProject extends ProjectEvent {
  final String projectId;
  final String organizationId;
  InviteClientToProject(this.projectId, this.organizationId);
}

class DeleteProject extends ProjectEvent {
  final String projectId;
  DeleteProject(this.projectId);
}

class UpdateProject extends ProjectEvent {
  final String projectId;
  final String name;
  final String? description;
  final List<String>? tags;
  final int durationDays;
  final DateTime startDate;
  final DateTime? endDate;
  final DateTime? dueDate;
  final String priority;
  final String status;

  UpdateProject({
    required this.projectId,
    required this.name,
    this.description,
    this.tags,
    required this.durationDays,
    required this.startDate,
    this.endDate,
    this.dueDate,
    this.priority = 'medium',
    this.status = 'Active',
  });
}

class GetPrerequisitesDetails extends ProjectEvent {
  final String projectId;
  GetPrerequisitesDetails(this.projectId);
}

class UpdatePrerequisitesNotes extends ProjectEvent {
  final String prerequisitesId;
  final String section;
  final String notes;
  UpdatePrerequisitesNotes(this.prerequisitesId, this.section, this.notes);
}

class UpdatePrerequisitesBoolean extends ProjectEvent {
  final String prerequisitesId;
  final String section;
  final bool isRequired;
  UpdatePrerequisitesBoolean(this.prerequisitesId, this.section, this.isRequired);
}
