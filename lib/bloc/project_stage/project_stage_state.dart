// import '../../models/project_stage_state.dart' as model;
//
// abstract class ProjectStageBlocState {}
//
// class ProjectStageInitial extends ProjectStageBlocState {}
//
// class ProjectStageLoaded extends ProjectStageBlocState {
//   final model.ProjectStageState stageState;
//   ProjectStageLoaded(this.stageState);
// }

import '../../models/project_stage_state.dart' as model;

abstract class ProjectStageBlocState {}

class ProjectStageInitial extends ProjectStageBlocState {}

class ProjectStageLoading extends ProjectStageBlocState {}

class ProjectStageLoaded extends ProjectStageBlocState {
  final model.ProjectStageState stageState;

  ProjectStageLoaded(this.stageState);

  @override
  String toString() => 'ProjectStageLoaded(projectId: ${stageState.projectId})';
}

class ProjectStageError extends ProjectStageBlocState {
  final String message;

  ProjectStageError(this.message);

  @override
  String toString() => 'ProjectStageError(message: $message)';
}

class PrerequisitesLoaded extends ProjectStageBlocState {
  final Map<String, dynamic> prerequisitesData;

  PrerequisitesLoaded(this.prerequisitesData);

  @override
  String toString() => 'PrerequisitesLoaded()';
}

class PrerequisitesNotesUpdated extends ProjectStageBlocState {
  final Map<String, dynamic> updatedData;

  PrerequisitesNotesUpdated(this.updatedData);

  @override
  String toString() => 'PrerequisitesNotesUpdated()';
}

class PrerequisitesBooleanUpdated extends ProjectStageBlocState {
  final Map<String, dynamic> updatedData;

  PrerequisitesBooleanUpdated(this.updatedData);

  @override
  String toString() => 'PrerequisitesBooleanUpdated()';
}

class StageCompleted extends ProjectStageBlocState {
  final int stageIndex;

  StageCompleted(this.stageIndex);

  @override
  String toString() => 'StageCompleted(stage: $stageIndex)';
}

class StageReset extends ProjectStageBlocState {
  final int stageIndex;

  StageReset(this.stageIndex);

  @override
  String toString() => 'StageReset(stage: $stageIndex)';
}
