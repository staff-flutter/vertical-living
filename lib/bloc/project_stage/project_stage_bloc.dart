// import 'package:flutter_bloc/flutter_bloc.dart';
// import '../../models/project_stage_state.dart' as model;
// import 'project_stage_event.dart';
// import 'project_stage_state.dart';
//
// class ProjectStageBloc extends Bloc<ProjectStageEvent, ProjectStageBlocState> {
//   ProjectStageBloc() : super(ProjectStageInitial()) {
//     on<LoadProjectStage>(_onLoadProjectStage);
//     on<UpdatePrerequisites>(_onUpdatePrerequisites);
//     on<UpdateCurrentStage>(_onUpdateCurrentStage);
//     on<UpdateSiteMeasurement>(_onUpdateSiteMeasurement);
//     on<UpdateDesignRooms>(_onUpdateDesignRooms);
//     on<UpdateClientRequirements>(_onUpdateClientRequirements);
//     on<UpdateProjectWorkers>(_onUpdateProjectWorkers);
//     on<UpdateProjectClients>(_onUpdateProjectClients);
//     on<UpdateTechConsultation>(_onUpdateTechConsultation);
//     on<UpdateWorkSchedule>(_onUpdateWorkSchedule);
//     on<CompleteStage>(_onCompleteStage);
//     on<ResetStage>(_onResetStage);
//     on<UpdatePrerequisitesData>(_onUpdatePrerequisitesData);
//   }
//
//   // Make this static and persistent across app lifecycle
//   static final Map<String, model.ProjectStageState> _stageStates = <String, model.ProjectStageState>{};
//
//   void _onLoadProjectStage(LoadProjectStage event, Emitter<ProjectStageBlocState> emit) {
//     // Always ensure we have a state for this project
//     if (!_stageStates.containsKey(event.projectId)) {
//       _stageStates[event.projectId] = model.ProjectStageState(projectId: event.projectId);
//     }
//     final stageState = _stageStates[event.projectId]!;
//     emit(ProjectStageLoaded(stageState));
//   }
//
//   void _onUpdatePrerequisites(UpdatePrerequisites event, Emitter<ProjectStageBlocState> emit) {
//     // Ensure state exists
//     if (!_stageStates.containsKey(event.projectId)) {
//       _stageStates[event.projectId] = model.ProjectStageState(projectId: event.projectId);
//     }
//
//     final currentStageState = _stageStates[event.projectId]!;
//     final updatedStageState = currentStageState.copyWith(
//       selectedPrerequisites: event.prerequisites,
//     );
//     _stageStates[event.projectId] = updatedStageState;
//     emit(ProjectStageLoaded(updatedStageState));
//   }
//
//   void _onUpdateCurrentStage(UpdateCurrentStage event, Emitter<ProjectStageBlocState> emit) {
//     if (!_stageStates.containsKey(event.projectId)) {
//       _stageStates[event.projectId] = model.ProjectStageState(projectId: event.projectId);
//     }
//     final updatedStageState = _stageStates[event.projectId]!.copyWith(
//       currentStage: event.stage,
//     );
//     _stageStates[event.projectId] = updatedStageState;
//     emit(ProjectStageLoaded(updatedStageState));
//   }
//
//   void _onUpdateSiteMeasurement(UpdateSiteMeasurement event, Emitter<ProjectStageBlocState> emit) {
//     if (!_stageStates.containsKey(event.projectId)) {
//       _stageStates[event.projectId] = model.ProjectStageState(projectId: event.projectId);
//     }
//     final updatedStageState = _stageStates[event.projectId]!.copyWith(
//       siteMeasurementFiles: event.files,
//     );
//     _stageStates[event.projectId] = updatedStageState;
//     emit(ProjectStageLoaded(updatedStageState));
//   }
//
//   void _onUpdateDesignRooms(UpdateDesignRooms event, Emitter<ProjectStageBlocState> emit) {
//     if (!_stageStates.containsKey(event.projectId)) {
//       _stageStates[event.projectId] = model.ProjectStageState(projectId: event.projectId);
//     }
//     final updatedStageState = _stageStates[event.projectId]!.copyWith(
//       designRooms: event.rooms,
//     );
//     _stageStates[event.projectId] = updatedStageState;
//     emit(ProjectStageLoaded(updatedStageState));
//   }
//
//   void _onUpdateClientRequirements(UpdateClientRequirements event, Emitter<ProjectStageBlocState> emit) {
//     if (!_stageStates.containsKey(event.projectId)) {
//       _stageStates[event.projectId] = model.ProjectStageState(projectId: event.projectId);
//     }
//     final updatedStageState = _stageStates[event.projectId]!.copyWith(
//       clientRequirements: event.requirements,
//     );
//     _stageStates[event.projectId] = updatedStageState;
//     emit(ProjectStageLoaded(updatedStageState));
//   }
//
//   void _onUpdateProjectWorkers(UpdateProjectWorkers event, Emitter<ProjectStageBlocState> emit) {
//     if (!_stageStates.containsKey(event.projectId)) {
//       _stageStates[event.projectId] = model.ProjectStageState(projectId: event.projectId);
//     }
//     final updatedStageState = _stageStates[event.projectId]!.copyWith(
//       projectWorkers: event.workers,
//     );
//     _stageStates[event.projectId] = updatedStageState;
//     emit(ProjectStageLoaded(updatedStageState));
//   }
//
//   void _onUpdateProjectClients(UpdateProjectClients event, Emitter<ProjectStageBlocState> emit) {
//     if (!_stageStates.containsKey(event.projectId)) {
//       _stageStates[event.projectId] = model.ProjectStageState(projectId: event.projectId);
//     }
//     final updatedStageState = _stageStates[event.projectId]!.copyWith(
//       projectClients: event.clients,
//     );
//     _stageStates[event.projectId] = updatedStageState;
//     emit(ProjectStageLoaded(updatedStageState));
//   }
//
//   void _onUpdateTechConsultation(UpdateTechConsultation event, Emitter<ProjectStageBlocState> emit) {
//     if (!_stageStates.containsKey(event.projectId)) {
//       _stageStates[event.projectId] = model.ProjectStageState(projectId: event.projectId);
//     }
//     final updatedStageState = _stageStates[event.projectId]!.copyWith(
//       techConsultationData: event.data,
//     );
//     _stageStates[event.projectId] = updatedStageState;
//     emit(ProjectStageLoaded(updatedStageState));
//   }
//
//   void _onUpdateWorkSchedule(UpdateWorkSchedule event, Emitter<ProjectStageBlocState> emit) {
//     if (!_stageStates.containsKey(event.projectId)) {
//       _stageStates[event.projectId] = model.ProjectStageState(projectId: event.projectId);
//     }
//     final updatedStageState = _stageStates[event.projectId]!.copyWith(
//       workScheduleData: event.data,
//     );
//     _stageStates[event.projectId] = updatedStageState;
//     emit(ProjectStageLoaded(updatedStageState));
//   }
//
//   void _onCompleteStage(CompleteStage event, Emitter<ProjectStageBlocState> emit) {
//     // Ensure state exists
//     if (!_stageStates.containsKey(event.projectId)) {
//       _stageStates[event.projectId] = model.ProjectStageState(projectId: event.projectId);
//     }
//
//     final currentStageState = _stageStates[event.projectId]!;
//     final updatedStageState = currentStageState.copyWith(
//       prerequisitesCompleted: event.stage == 0 ? true : currentStageState.prerequisitesCompleted,
//       siteMeasurementCompleted: event.stage == 1 ? true : currentStageState.siteMeasurementCompleted,
//       sampleDesignCompleted: event.stage == 2 ? true : currentStageState.sampleDesignCompleted,
//       workScheduleCompleted: event.stage == 3 ? true : currentStageState.workScheduleCompleted,
//       techConsultationCompleted: event.stage == 4 ? true : currentStageState.techConsultationCompleted,
//     );
//     _stageStates[event.projectId] = updatedStageState;
//     emit(ProjectStageLoaded(updatedStageState));
//   }
//
//   void _onResetStage(ResetStage event, Emitter<ProjectStageBlocState> emit) {
//     // Ensure state exists
//     if (!_stageStates.containsKey(event.projectId)) {
//       _stageStates[event.projectId] = model.ProjectStageState(projectId: event.projectId);
//     }
//
//     final currentStageState = _stageStates[event.projectId]!;
//     final updatedStageState = currentStageState.copyWith(
//       prerequisitesCompleted: event.stage == 0 ? false : currentStageState.prerequisitesCompleted,
//       siteMeasurementCompleted: event.stage == 1 ? false : currentStageState.siteMeasurementCompleted,
//       sampleDesignCompleted: event.stage == 2 ? false : currentStageState.sampleDesignCompleted,
//       workScheduleCompleted: event.stage == 3 ? false : currentStageState.workScheduleCompleted,
//       techConsultationCompleted: event.stage == 4 ? false : currentStageState.techConsultationCompleted,
//     );
//     _stageStates[event.projectId] = updatedStageState;
//     emit(ProjectStageLoaded(updatedStageState));
//   }
//
//   void _onUpdatePrerequisitesData(UpdatePrerequisitesData event, Emitter<ProjectStageBlocState> emit) {
//     // Ensure state exists
//     if (!_stageStates.containsKey(event.projectId)) {
//       _stageStates[event.projectId] = model.ProjectStageState(projectId: event.projectId);
//     }
//
//     final currentStageState = _stageStates[event.projectId]!;
//     final updatedStageState = currentStageState.copyWith(
//       prerequisitesData: event.data,
//     );
//     _stageStates[event.projectId] = updatedStageState;
//     emit(ProjectStageLoaded(updatedStageState));
//   }
//
//   // Static method to get current state for any project
//   static model.ProjectStageState? getCurrentState(String projectId) {
//     return _stageStates[projectId];
//   }
//
// }

import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vertical_living/services/api_service_auth.dart';
import '../../models/project_stage_state.dart' as model;
import 'project_stage_event.dart';
import 'project_stage_state.dart';

class ProjectStageBloc extends Bloc<ProjectStageEvent, ProjectStageBlocState> {
  ProjectStageBloc() : super(ProjectStageInitial()) {
    // Project Stage Loading
    on<LoadProjectStage>(_onLoadProjectStage);

    // Prerequisites Events
    on<LoadPrerequisites>(_onLoadPrerequisites);
    on<UpdatePrerequisitesNotes>(_onUpdatePrerequisitesNotes);
    on<UpdatePrerequisitesBoolean>(_onUpdatePrerequisitesBoolean);
    on<UpdatePrerequisitesData>(_onUpdatePrerequisitesData);

    // Stage Navigation
    on<UpdateCurrentStage>(_onUpdateCurrentStage);

    // Stage Updates
    on<UpdateSiteMeasurement>(_onUpdateSiteMeasurement);
    on<UpdateDesignRooms>(_onUpdateDesignRooms);
    on<UpdateClientRequirements>(_onUpdateClientRequirements);
    on<UpdateProjectWorkers>(_onUpdateProjectWorkers);
    on<UpdateProjectClients>(_onUpdateProjectClients);
    on<UpdateTechConsultation>(_onUpdateTechConsultation);
    on<UpdateWorkSchedule>(_onUpdateWorkSchedule);

    // Stage Completion
    on<CompleteStage>(_onCompleteStage);
    on<ResetStage>(_onResetStage);
  }

  /// Global state map - persists across app lifecycle
  /// Key: projectId, Value: ProjectStageState
  static final Map<String, model.ProjectStageState> _stageStates =
  <String, model.ProjectStageState>{};

  /// Load states from persistent storage
  static Future<void> _loadStatesFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final statesJson = prefs.getString('project_stage_states');
      if (statesJson != null) {
        final Map<String, dynamic> statesMap = jsonDecode(statesJson);
        statesMap.forEach((projectId, stateData) {
          _stageStates[projectId] = model.ProjectStageState(
            projectId: stateData['projectId'] ?? projectId,
            currentStage: stateData['currentStage'] ?? 0,
            prerequisitesCompleted: stateData['prerequisitesCompleted'] ?? false,
            clientRequirementsCompleted: stateData['clientRequirementsCompleted'] ?? false,
            siteMeasurementCompleted: stateData['siteMeasurementCompleted'] ?? false,
            sampleDesignCompleted: stateData['sampleDesignCompleted'] ?? false,
            workScheduleCompleted: stateData['workScheduleCompleted'] ?? false,
            techConsultationCompleted: stateData['techConsultationCompleted'] ?? false,
            paymentCompleted: stateData['paymentCompleted'] ?? false,
            modularUnitsCompleted: stateData['modularUnitsCompleted'] ?? false,
            orderingMaterialCompleted: stateData['orderingMaterialCompleted'] ?? false,
            materialArrivalCompleted: stateData['materialArrivalCompleted'] ?? false,
            prerequisitesCompletedDate: stateData['prerequisitesCompletedDate'] != null ? DateTime.parse(stateData['prerequisitesCompletedDate']) : null,
            clientRequirementsCompletedDate: stateData['clientRequirementsCompletedDate'] != null ? DateTime.parse(stateData['clientRequirementsCompletedDate']) : null,
            siteMeasurementCompletedDate: stateData['siteMeasurementCompletedDate'] != null ? DateTime.parse(stateData['siteMeasurementCompletedDate']) : null,
            sampleDesignCompletedDate: stateData['sampleDesignCompletedDate'] != null ? DateTime.parse(stateData['sampleDesignCompletedDate']) : null,
            workScheduleCompletedDate: stateData['workScheduleCompletedDate'] != null ? DateTime.parse(stateData['workScheduleCompletedDate']) : null,
            techConsultationCompletedDate: stateData['techConsultationCompletedDate'] != null ? DateTime.parse(stateData['techConsultationCompletedDate']) : null,
            paymentCompletedDate: stateData['paymentCompletedDate'] != null ? DateTime.parse(stateData['paymentCompletedDate']) : null,
            modularUnitsCompletedDate: stateData['modularUnitsCompletedDate'] != null ? DateTime.parse(stateData['modularUnitsCompletedDate']) : null,
            orderingMaterialCompletedDate: stateData['orderingMaterialCompletedDate'] != null ? DateTime.parse(stateData['orderingMaterialCompletedDate']) : null,
            materialArrivalCompletedDate: stateData['materialArrivalCompletedDate'] != null ? DateTime.parse(stateData['materialArrivalCompletedDate']) : null,
          );
        });
      }
    } catch (e) {
      print('Error loading project stage states: $e');
    }
  }

  /// Save states to persistent storage
  static Future<void> _saveStatesToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final Map<String, dynamic> statesMap = {};
      _stageStates.forEach((projectId, state) {
        statesMap[projectId] = {
          'projectId': state.projectId,
          'currentStage': state.currentStage,
          'prerequisitesCompleted': state.prerequisitesCompleted,
          'clientRequirementsCompleted': state.clientRequirementsCompleted,
          'siteMeasurementCompleted': state.siteMeasurementCompleted,
          'sampleDesignCompleted': state.sampleDesignCompleted,
          'workScheduleCompleted': state.workScheduleCompleted,
          'techConsultationCompleted': state.techConsultationCompleted,
          'paymentCompleted': state.paymentCompleted,
          'modularUnitsCompleted': state.modularUnitsCompleted,
          'orderingMaterialCompleted': state.orderingMaterialCompleted,
          'materialArrivalCompleted': state.materialArrivalCompleted,
          'prerequisitesCompletedDate': state.prerequisitesCompletedDate?.toIso8601String(),
          'clientRequirementsCompletedDate': state.clientRequirementsCompletedDate?.toIso8601String(),
          'siteMeasurementCompletedDate': state.siteMeasurementCompletedDate?.toIso8601String(),
          'sampleDesignCompletedDate': state.sampleDesignCompletedDate?.toIso8601String(),
          'workScheduleCompletedDate': state.workScheduleCompletedDate?.toIso8601String(),
          'techConsultationCompletedDate': state.techConsultationCompletedDate?.toIso8601String(),
          'paymentCompletedDate': state.paymentCompletedDate?.toIso8601String(),
          'modularUnitsCompletedDate': state.modularUnitsCompletedDate?.toIso8601String(),
          'orderingMaterialCompletedDate': state.orderingMaterialCompletedDate?.toIso8601String(),
          'materialArrivalCompletedDate': state.materialArrivalCompletedDate?.toIso8601String(),
        };
      });
      await prefs.setString('project_stage_states', jsonEncode(statesMap));
    } catch (e) {
      print('Error saving project stage states: $e');
    }
  }

  // ============================================
  // PROJECT STAGE LOADING
  // ============================================

  Future<void> _onLoadProjectStage(
      LoadProjectStage event,
      Emitter<ProjectStageBlocState> emit,
      ) async {
    // Always load from storage to ensure we have the latest data
    await _loadStatesFromStorage();
    
    // Ensure we have a state for this project
    if (!_stageStates.containsKey(event.projectId)) {
      _stageStates[event.projectId] = model.ProjectStageState(
        projectId: event.projectId,
      );
      await _saveStatesToStorage();
    }
    
    // Migration: Set completion dates for already completed stages that don't have dates
    final stageState = _stageStates[event.projectId]!;
    bool needsUpdate = false;
    final now = DateTime.now();
    
    final updatedState = stageState.copyWith(
      prerequisitesCompletedDate: stageState.prerequisitesCompleted && stageState.prerequisitesCompletedDate == null ? now : stageState.prerequisitesCompletedDate,
      clientRequirementsCompletedDate: stageState.clientRequirementsCompleted && stageState.clientRequirementsCompletedDate == null ? now : stageState.clientRequirementsCompletedDate,
      siteMeasurementCompletedDate: stageState.siteMeasurementCompleted && stageState.siteMeasurementCompletedDate == null ? now : stageState.siteMeasurementCompletedDate,
      sampleDesignCompletedDate: stageState.sampleDesignCompleted && stageState.sampleDesignCompletedDate == null ? now : stageState.sampleDesignCompletedDate,
      workScheduleCompletedDate: stageState.workScheduleCompleted && stageState.workScheduleCompletedDate == null ? now : stageState.workScheduleCompletedDate,
      techConsultationCompletedDate: stageState.techConsultationCompleted && stageState.techConsultationCompletedDate == null ? now : stageState.techConsultationCompletedDate,
      paymentCompletedDate: stageState.paymentCompleted && stageState.paymentCompletedDate == null ? now : stageState.paymentCompletedDate,
      modularUnitsCompletedDate: stageState.modularUnitsCompleted && stageState.modularUnitsCompletedDate == null ? now : stageState.modularUnitsCompletedDate,
      orderingMaterialCompletedDate: stageState.orderingMaterialCompleted && stageState.orderingMaterialCompletedDate == null ? now : stageState.orderingMaterialCompletedDate,
      materialArrivalCompletedDate: stageState.materialArrivalCompleted && stageState.materialArrivalCompletedDate == null ? now : stageState.materialArrivalCompletedDate,
    );
    
    // Check if any dates were added
    if (updatedState.prerequisitesCompletedDate != stageState.prerequisitesCompletedDate ||
        updatedState.clientRequirementsCompletedDate != stageState.clientRequirementsCompletedDate ||
        updatedState.siteMeasurementCompletedDate != stageState.siteMeasurementCompletedDate ||
        updatedState.sampleDesignCompletedDate != stageState.sampleDesignCompletedDate ||
        updatedState.workScheduleCompletedDate != stageState.workScheduleCompletedDate ||
        updatedState.techConsultationCompletedDate != stageState.techConsultationCompletedDate ||
        updatedState.paymentCompletedDate != stageState.paymentCompletedDate ||
        updatedState.modularUnitsCompletedDate != stageState.modularUnitsCompletedDate ||
        updatedState.orderingMaterialCompletedDate != stageState.orderingMaterialCompletedDate ||
        updatedState.materialArrivalCompletedDate != stageState.materialArrivalCompletedDate) {
      _stageStates[event.projectId] = updatedState;
      await _saveStatesToStorage();
    }
    
    emit(ProjectStageLoaded(_stageStates[event.projectId]!));
  }

  // ============================================
  // PREREQUISITES HANDLERS
  // ============================================

  /// Load prerequisites data from API
  Future<void> _onLoadPrerequisites(
      LoadPrerequisites event,
      Emitter<ProjectStageBlocState> emit,
      ) async {
    emit(ProjectStageLoading());

    try {
      // Ensure state exists
      if (!_stageStates.containsKey(event.projectId)) {
        _stageStates[event.projectId] = model.ProjectStageState(
          projectId: event.projectId,
        );
      }

      // Fetch prerequisites from API
      final response = await ApiService.getPrerequisites(
        projectId: event.projectId,
      );

      if (response.success && response.data != null) {
        final currentStageState = _stageStates[event.projectId]!;
        final updatedStageState = currentStageState.copyWith(
          prerequisitesData: response.data!,
        );
        _stageStates[event.projectId] = updatedStageState;
        emit(ProjectStageLoaded(updatedStageState));
      } else {
        emit(ProjectStageError(response.message));
      }
    } catch (e) {
      emit(ProjectStageError('Error loading prerequisites: ${e.toString()}'));
    }
  }

  /// Update notes for a prerequisites section
  Future<void> _onUpdatePrerequisitesNotes(
      UpdatePrerequisitesNotes event,
      Emitter<ProjectStageBlocState> emit,
      ) async {
    emit(ProjectStageLoading());

    try {
      final response = await ApiService.updatePrerequisitesNotes(
        id: event.prerequisitesId,
        section: event.section,
        notes: event.notes,
      );

      if (response.success && response.data != null) {
        // Update global state
        if (!_stageStates.containsKey(event.projectId)) {
          _stageStates[event.projectId] = model.ProjectStageState(
            projectId: event.projectId,
          );
        }

        final currentStageState = _stageStates[event.projectId]!;
        final updatedStageState = currentStageState.copyWith(
          prerequisitesData: response.data!,
        );
        _stageStates[event.projectId] = updatedStageState;
        emit(ProjectStageLoaded(updatedStageState));
      } else {
        emit(ProjectStageError(response.message));
      }
    } catch (e) {
      emit(ProjectStageError(
        'Error updating prerequisites notes: ${e.toString()}',
      ));
    }
  }

  /// Update isRequired boolean for a prerequisites section
  Future<void> _onUpdatePrerequisitesBoolean(
      UpdatePrerequisitesBoolean event,
      Emitter<ProjectStageBlocState> emit,
      ) async {
    emit(ProjectStageLoading());

    try {
      final response = await ApiService.updatePrerequisitesBoolean(
        id: event.prerequisitesId,
        section: event.section,
        isRequired: event.isRequired,
      );

      if (response.success && response.data != null) {
        // Update global state
        if (!_stageStates.containsKey(event.projectId)) {
          _stageStates[event.projectId] = model.ProjectStageState(
            projectId: event.projectId,
          );
        }

        final currentStageState = _stageStates[event.projectId]!;
        final updatedStageState = currentStageState.copyWith(
          prerequisitesData: response.data!,
        );
        _stageStates[event.projectId] = updatedStageState;
        emit(ProjectStageLoaded(updatedStageState));
      } else {
        emit(ProjectStageError(response.message));
      }
    } catch (e) {
      emit(ProjectStageError(
        'Error updating prerequisites status: ${e.toString()}',
      ));
    }
  }

  /// Update entire prerequisites data
  void _onUpdatePrerequisitesData(
      UpdatePrerequisitesData event,
      Emitter<ProjectStageBlocState> emit,
      ) {
    // Ensure state exists
    if (!_stageStates.containsKey(event.projectId)) {
      _stageStates[event.projectId] = model.ProjectStageState(
        projectId: event.projectId,
      );
    }

    final currentStageState = _stageStates[event.projectId]!;
    final updatedStageState = currentStageState.copyWith(
      prerequisitesData: event.data,
    );
    _stageStates[event.projectId] = updatedStageState;
    emit(ProjectStageLoaded(updatedStageState));
  }

  // ============================================
  // STAGE NAVIGATION
  // ============================================

  void _onUpdateCurrentStage(
      UpdateCurrentStage event,
      Emitter<ProjectStageBlocState> emit,
      ) {
    if (!_stageStates.containsKey(event.projectId)) {
      _stageStates[event.projectId] = model.ProjectStageState(
        projectId: event.projectId,
      );
    }
    final updatedStageState = _stageStates[event.projectId]!.copyWith(
      currentStage: event.stage,
    );
    _stageStates[event.projectId] = updatedStageState;
    emit(ProjectStageLoaded(updatedStageState));
  }

  // ============================================
  // SITE MEASUREMENT
  // ============================================

  void _onUpdateSiteMeasurement(
      UpdateSiteMeasurement event,
      Emitter<ProjectStageBlocState> emit,
      ) {
    if (!_stageStates.containsKey(event.projectId)) {
      _stageStates[event.projectId] = model.ProjectStageState(
        projectId: event.projectId,
      );
    }
    final updatedStageState = _stageStates[event.projectId]!.copyWith(
      siteMeasurementFiles: event.files,
    );
    _stageStates[event.projectId] = updatedStageState;
    emit(ProjectStageLoaded(updatedStageState));
  }

  // ============================================
  // DESIGN ROOMS
  // ============================================

  void _onUpdateDesignRooms(
      UpdateDesignRooms event,
      Emitter<ProjectStageBlocState> emit,
      ) {
    if (!_stageStates.containsKey(event.projectId)) {
      _stageStates[event.projectId] = model.ProjectStageState(
        projectId: event.projectId,
      );
    }
    final updatedStageState = _stageStates[event.projectId]!.copyWith(
      designRooms: event.rooms,
    );
    _stageStates[event.projectId] = updatedStageState;
    emit(ProjectStageLoaded(updatedStageState));
  }

  // ============================================
  // CLIENT REQUIREMENTS
  // ============================================

  void _onUpdateClientRequirements(
      UpdateClientRequirements event,
      Emitter<ProjectStageBlocState> emit,
      ) {
    if (!_stageStates.containsKey(event.projectId)) {
      _stageStates[event.projectId] = model.ProjectStageState(
        projectId: event.projectId,
      );
    }
    final updatedStageState = _stageStates[event.projectId]!.copyWith(
      clientRequirements: event.requirements,
    );
    _stageStates[event.projectId] = updatedStageState;
    emit(ProjectStageLoaded(updatedStageState));
  }

  // ============================================
  // PROJECT WORKERS
  // ============================================

  void _onUpdateProjectWorkers(
      UpdateProjectWorkers event,
      Emitter<ProjectStageBlocState> emit,
      ) {
    if (!_stageStates.containsKey(event.projectId)) {
      _stageStates[event.projectId] = model.ProjectStageState(
        projectId: event.projectId,
      );
    }
    final updatedStageState = _stageStates[event.projectId]!.copyWith(
      projectWorkers: event.workers,
    );
    _stageStates[event.projectId] = updatedStageState;
    emit(ProjectStageLoaded(updatedStageState));
  }

  // ============================================
  // PROJECT CLIENTS
  // ============================================

  void _onUpdateProjectClients(
      UpdateProjectClients event,
      Emitter<ProjectStageBlocState> emit,
      ) {
    if (!_stageStates.containsKey(event.projectId)) {
      _stageStates[event.projectId] = model.ProjectStageState(
        projectId: event.projectId,
      );
    }
    final updatedStageState = _stageStates[event.projectId]!.copyWith(
      projectClients: event.clients,
    );
    _stageStates[event.projectId] = updatedStageState;
    emit(ProjectStageLoaded(updatedStageState));
  }

  // ============================================
  // TECHNICAL CONSULTATION
  // ============================================

  void _onUpdateTechConsultation(
      UpdateTechConsultation event,
      Emitter<ProjectStageBlocState> emit,
      ) {
    if (!_stageStates.containsKey(event.projectId)) {
      _stageStates[event.projectId] = model.ProjectStageState(
        projectId: event.projectId,
      );
    }
    final updatedStageState = _stageStates[event.projectId]!.copyWith(
      techConsultationData: event.data,
    );
    _stageStates[event.projectId] = updatedStageState;
    emit(ProjectStageLoaded(updatedStageState));
  }

  // ============================================
  // WORK SCHEDULE
  // ============================================

  void _onUpdateWorkSchedule(
      UpdateWorkSchedule event,
      Emitter<ProjectStageBlocState> emit,
      ) {
    if (!_stageStates.containsKey(event.projectId)) {
      _stageStates[event.projectId] = model.ProjectStageState(
        projectId: event.projectId,
      );
    }
    final updatedStageState = _stageStates[event.projectId]!.copyWith(
      workScheduleData: event.data,
    );
    _stageStates[event.projectId] = updatedStageState;
    emit(ProjectStageLoaded(updatedStageState));
  }

  // ============================================
  // STAGE COMPLETION
  // ============================================

  /// Mark a specific stage as complete
  /// Stage indices:
  /// 0 = Prerequisites
  /// 1 = Client Requirements  
  /// 2 = Site Measurement
  /// 3 = Sample Design
  /// 4 = Work Schedule
  /// 5 = Technical Consultation
  /// 6 = Payment
  /// 7 = Modular Units
  /// 8 = Ordering Material
  /// 9 = Material Arrival
  Future<void> _onCompleteStage(
      CompleteStage event,
      Emitter<ProjectStageBlocState> emit,
      ) async {
    emit(ProjectStageLoading());

    try {
      // Call stage-specific API if available
      ApiResponse? apiResponse;
      switch (event.stage) {
        case 2: // Site Measurement
          apiResponse = await ApiService.completeSiteMeasurement(projectId: event.projectId);
          break;
        case 3: // Sample Design
          apiResponse = await ApiService.completeSampleDesign(projectId: event.projectId);
          break;
        // Add more stage-specific APIs as needed
      }

      // If API call failed, show error but continue with local state update
      if (apiResponse != null && !apiResponse.success) {
        // Log the API error but don't stop execution
        print('API Error for stage ${event.stage}: ${apiResponse.message}');
        // Still update local state to maintain app functionality
      }

      // Ensure state exists
      if (!_stageStates.containsKey(event.projectId)) {
        _stageStates[event.projectId] = model.ProjectStageState(
          projectId: event.projectId,
        );
      }

      final currentStageState = _stageStates[event.projectId]!;
      final now = DateTime.now();
      final updatedStageState = currentStageState.copyWith(
        prerequisitesCompleted:
        event.stage == 0 ? true : currentStageState.prerequisitesCompleted,
        clientRequirementsCompleted: event.stage == 1
            ? true
            : currentStageState.clientRequirementsCompleted,
        siteMeasurementCompleted: event.stage == 2
            ? true
            : currentStageState.siteMeasurementCompleted,
        sampleDesignCompleted: event.stage == 3
            ? true
            : currentStageState.sampleDesignCompleted,
        workScheduleCompleted: event.stage == 4
            ? true
            : currentStageState.workScheduleCompleted,
        techConsultationCompleted: event.stage == 5
            ? true
            : currentStageState.techConsultationCompleted,
        paymentCompleted: event.stage == 6
            ? true
            : currentStageState.paymentCompleted,
        modularUnitsCompleted: event.stage == 7
            ? true
            : currentStageState.modularUnitsCompleted,
        orderingMaterialCompleted: event.stage == 8
            ? true
            : currentStageState.orderingMaterialCompleted,
        materialArrivalCompleted: event.stage == 9
            ? true
            : currentStageState.materialArrivalCompleted,
        prerequisitesCompletedDate: event.stage == 0 ? now : currentStageState.prerequisitesCompletedDate,
        clientRequirementsCompletedDate: event.stage == 1 ? now : currentStageState.clientRequirementsCompletedDate,
        siteMeasurementCompletedDate: event.stage == 2 ? now : currentStageState.siteMeasurementCompletedDate,
        sampleDesignCompletedDate: event.stage == 3 ? now : currentStageState.sampleDesignCompletedDate,
        workScheduleCompletedDate: event.stage == 4 ? now : currentStageState.workScheduleCompletedDate,
        techConsultationCompletedDate: event.stage == 5 ? now : currentStageState.techConsultationCompletedDate,
        paymentCompletedDate: event.stage == 6 ? now : currentStageState.paymentCompletedDate,
        modularUnitsCompletedDate: event.stage == 7 ? now : currentStageState.modularUnitsCompletedDate,
        orderingMaterialCompletedDate: event.stage == 8 ? now : currentStageState.orderingMaterialCompletedDate,
        materialArrivalCompletedDate: event.stage == 9 ? now : currentStageState.materialArrivalCompletedDate,
        currentStage: event.stage + 1, // Auto-advance to next stage
      );
      _stageStates[event.projectId] = updatedStageState;
      await _saveStatesToStorage(); // Persist changes
      emit(ProjectStageLoaded(updatedStageState));
    } catch (e) {
      emit(ProjectStageError('Failed to complete stage: ${e.toString()}'));
    }
  }

  /// Mark a specific stage as incomplete (reset)
  Future<void> _onResetStage(
      ResetStage event,
      Emitter<ProjectStageBlocState> emit,
      ) async {
    try {
      // Ensure state exists
      if (!_stageStates.containsKey(event.projectId)) {
        _stageStates[event.projectId] = model.ProjectStageState(
          projectId: event.projectId,
        );
      }

      final currentStageState = _stageStates[event.projectId]!;
      final updatedStageState = currentStageState.copyWith(
        prerequisitesCompleted: event.stage == 0 ? false : currentStageState.prerequisitesCompleted,
        clientRequirementsCompleted: event.stage == 1 ? false : currentStageState.clientRequirementsCompleted,
        siteMeasurementCompleted: event.stage == 2 ? false : currentStageState.siteMeasurementCompleted,
        sampleDesignCompleted: event.stage == 3 ? false : currentStageState.sampleDesignCompleted,
        workScheduleCompleted: event.stage == 4 ? false : currentStageState.workScheduleCompleted,
        techConsultationCompleted: event.stage == 5 ? false : currentStageState.techConsultationCompleted,
        paymentCompleted: event.stage == 6 ? false : currentStageState.paymentCompleted,
        modularUnitsCompleted: event.stage == 7 ? false : currentStageState.modularUnitsCompleted,
        orderingMaterialCompleted: event.stage == 8 ? false : currentStageState.orderingMaterialCompleted,
        materialArrivalCompleted: event.stage == 9 ? false : currentStageState.materialArrivalCompleted,
        prerequisitesCompletedDate: event.stage == 0 ? null : currentStageState.prerequisitesCompletedDate,
        clientRequirementsCompletedDate: event.stage == 1 ? null : currentStageState.clientRequirementsCompletedDate,
        siteMeasurementCompletedDate: event.stage == 2 ? null : currentStageState.siteMeasurementCompletedDate,
        sampleDesignCompletedDate: event.stage == 3 ? null : currentStageState.sampleDesignCompletedDate,
        workScheduleCompletedDate: event.stage == 4 ? null : currentStageState.workScheduleCompletedDate,
        techConsultationCompletedDate: event.stage == 5 ? null : currentStageState.techConsultationCompletedDate,
        paymentCompletedDate: event.stage == 6 ? null : currentStageState.paymentCompletedDate,
        modularUnitsCompletedDate: event.stage == 7 ? null : currentStageState.modularUnitsCompletedDate,
        orderingMaterialCompletedDate: event.stage == 8 ? null : currentStageState.orderingMaterialCompletedDate,
        materialArrivalCompletedDate: event.stage == 9 ? null : currentStageState.materialArrivalCompletedDate,
      );
      _stageStates[event.projectId] = updatedStageState;
      await _saveStatesToStorage();
      emit(ProjectStageLoaded(updatedStageState));
    } catch (e) {
      emit(ProjectStageError('Failed to reset stage: ${e.toString()}'));
    }
  }

  // ============================================
  // UTILITY METHODS
  // ============================================

  /// Get current state for any project (Static method)
  static model.ProjectStageState? getCurrentState(String projectId) {
    return _stageStates[projectId];
  }

  /// Clear state for a project (useful for cleanup)
  static void clearProjectState(String projectId) {
    _stageStates.remove(projectId);
  }

  /// Clear all states (useful on logout)
  static void clearAllStates() {
    _stageStates.clear();
  }
}
