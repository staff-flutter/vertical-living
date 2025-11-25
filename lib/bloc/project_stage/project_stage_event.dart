abstract class ProjectStageEvent {}
//
class LoadProjectStage extends ProjectStageEvent {
  final String projectId;
  LoadProjectStage(this.projectId);
}
//
// class UpdatePrerequisites extends ProjectStageEvent {
//   final String projectId;
//   final Map<String, bool> prerequisites;
//   UpdatePrerequisites(this.projectId, this.prerequisites);
// }
//
// class UpdateCurrentStage extends ProjectStageEvent {
//   final String projectId;
//   final int stage;
//   UpdateCurrentStage(this.projectId, this.stage);
// }
//
// class UpdateSiteMeasurement extends ProjectStageEvent {
//   final String projectId;
//   final List<String> files;
//   UpdateSiteMeasurement(this.projectId, this.files);
// }
//
// class UpdateDesignRooms extends ProjectStageEvent {
//   final String projectId;
//   final List<Map<String, dynamic>> rooms;
//   UpdateDesignRooms(this.projectId, this.rooms);
// }
//
// class UpdateClientRequirements extends ProjectStageEvent {
//   final String projectId;
//   final Map<String, dynamic> requirements;
//   UpdateClientRequirements(this.projectId, this.requirements);
// }
//
// class UpdateProjectWorkers extends ProjectStageEvent {
//   final String projectId;
//   final List<Map<String, dynamic>> workers;
//   UpdateProjectWorkers(this.projectId, this.workers);
// }
//
// class UpdateProjectClients extends ProjectStageEvent {
//   final String projectId;
//   final List<Map<String, dynamic>> clients;
//   UpdateProjectClients(this.projectId, this.clients);
// }
//
// class UpdateTechConsultation extends ProjectStageEvent {
//   final String projectId;
//   final Map<String, dynamic> data;
//   UpdateTechConsultation(this.projectId, this.data);
// }
//
// class UpdateWorkSchedule extends ProjectStageEvent {
//   final String projectId;
//   final Map<String, dynamic> data;
//   UpdateWorkSchedule(this.projectId, this.data);
// }
//
// class CompleteStage extends ProjectStageEvent {
//   final String projectId;
//   final int stage;
//   CompleteStage(this.projectId, this.stage);
// }
//
// class ResetStage extends ProjectStageEvent {
//   final String projectId;
//   final int stage;
//   ResetStage(this.projectId, this.stage);
// }
//
// class UpdatePrerequisitesData extends ProjectStageEvent {
//   final String projectId;
//   final Map<String, dynamic> data;
//   UpdatePrerequisitesData(this.projectId, this.data);
// }


// ============================================
// PREREQUISITES EVENTS
// ============================================

class LoadPrerequisites extends ProjectStageEvent {
  final String projectId;
  LoadPrerequisites(this.projectId);
}

class UpdatePrerequisitesNotes extends ProjectStageEvent {
  final String projectId;
  final String prerequisitesId;
  final String section;
  final String notes;

  UpdatePrerequisitesNotes({
    required this.projectId,
    required this.prerequisitesId,
    required this.section,
    required this.notes,
  });
}

class UpdatePrerequisitesBoolean extends ProjectStageEvent {
  final String projectId;
  final String prerequisitesId;
  final String section;
  final bool isRequired;

  UpdatePrerequisitesBoolean({
    required this.projectId,
    required this.prerequisitesId,
    required this.section,
    required this.isRequired,
  });
}

class UpdatePrerequisitesData extends ProjectStageEvent {
  final String projectId;
  final Map<String, dynamic> data;
  UpdatePrerequisitesData(this.projectId, this.data);
}

// ============================================
// STAGE NAVIGATION EVENTS
// ============================================

class UpdateCurrentStage extends ProjectStageEvent {
  final String projectId;
  final int stage;
  UpdateCurrentStage(this.projectId, this.stage);
}

// ============================================
// SITE MEASUREMENT EVENTS
// ============================================

class UpdateSiteMeasurement extends ProjectStageEvent {
  final String projectId;
  final List<String> files;
  UpdateSiteMeasurement(this.projectId, this.files);
}

// ============================================
// DESIGN ROOMS EVENTS
// ============================================

class UpdateDesignRooms extends ProjectStageEvent {
  final String projectId;
  final List<Map<String, dynamic>> rooms;
  UpdateDesignRooms(this.projectId, this.rooms);
}

// ============================================
// CLIENT REQUIREMENTS EVENTS
// ============================================

class UpdateClientRequirements extends ProjectStageEvent {
  final String projectId;
  final Map<String, dynamic> requirements;
  UpdateClientRequirements(this.projectId, this.requirements);
}

// ============================================
// WORKER MANAGEMENT EVENTS
// ============================================

class UpdateProjectWorkers extends ProjectStageEvent {
  final String projectId;
  final List<Map<String, dynamic>> workers;
  UpdateProjectWorkers(this.projectId, this.workers);
}

// ============================================
// CLIENT MANAGEMENT EVENTS
// ============================================

class UpdateProjectClients extends ProjectStageEvent {
  final String projectId;
  final List<Map<String, dynamic>> clients;
  UpdateProjectClients(this.projectId, this.clients);
}

// ============================================
// TECHNICAL CONSULTATION EVENTS
// ============================================

class UpdateTechConsultation extends ProjectStageEvent {
  final String projectId;
  final Map<String, dynamic> data;
  UpdateTechConsultation(this.projectId, this.data);
}

// ============================================
// WORK SCHEDULE EVENTS
// ============================================

class UpdateWorkSchedule extends ProjectStageEvent {
  final String projectId;
  final Map<String, dynamic> data;
  UpdateWorkSchedule(this.projectId, this.data);
}

// ============================================
// STAGE COMPLETION EVENTS
// ============================================

class CompleteStage extends ProjectStageEvent {
  final String projectId;
  final int stage;
  CompleteStage(this.projectId, this.stage);
}

class ResetStage extends ProjectStageEvent {
  final String projectId;
  final int stage;
  ResetStage(this.projectId, this.stage);
}
