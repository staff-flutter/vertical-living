abstract class ProjectState {}

class ProjectInitial extends ProjectState {}

class ProjectLoading extends ProjectState {}

class ProjectsLoaded extends ProjectState {
  final List<Map<String, dynamic>> projects;
  ProjectsLoaded(this.projects);
}

class ProjectCreated extends ProjectState {
  final Map<String, dynamic> project;
  ProjectCreated(this.project);
}

class WorkersLoaded extends ProjectState {
  final List<Map<String, dynamic>> workers;
  WorkersLoaded(this.workers);
}

class WorkerInviteLinkGenerated extends ProjectState {
  final String inviteLink;
  WorkerInviteLinkGenerated(this.inviteLink);
}

class WorkerRemoved extends ProjectState {}

class ClientsLoaded extends ProjectState {
  final List<Map<String, dynamic>> clients;
  ClientsLoaded(this.clients);
}

class ClientInviteLinkGenerated extends ProjectState {
  final String inviteLink;
  ClientInviteLinkGenerated(this.inviteLink);
}

class ProjectDeleted extends ProjectState {}

class ProjectUpdated extends ProjectState {}

class ProjectError extends ProjectState {
  final String message;
  ProjectError(this.message);
}

class PrerequisitesLoaded extends ProjectState {
  final Map<String, dynamic> prerequisites;
  PrerequisitesLoaded(this.prerequisites);
}

class PrerequisitesUpdated extends ProjectState {
  final Map<String, dynamic> prerequisites;
  PrerequisitesUpdated(this.prerequisites);
}
