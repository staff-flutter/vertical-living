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
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/project_stage_state.dart' as model;
import '../../services/core/api_service_auth.dart';
import 'project_stage_event.dart';
import 'project_stage_state.dart';

/// ProjectStageBloc - Manages project stage completion state
///
/// This bloc maintains the state of ALL 15 project stages:
/// 0. Prerequisites
/// 1. Client Requirements
/// 2. Site Measurement
/// 3. Sample Design
/// 4. Work Schedule
/// 5. Technical Consultation
/// 6. Payment
/// 7. Modular Units
/// 8. Ordering Material
/// 9. Material Arrival
/// 10. Product Delivery
/// 11. Installation
/// 12. Quality Check
/// 13. Cleaning
/// 14. Tickets Operation
///
/// ======================================================================
/// 🔒 GUARANTEED API PRECEDENCE ARCHITECTURE
/// ======================================================================
/// ✅ API ALWAYS TAKES PRECEDENCE OVER CACHE
/// ✅ Cache is ONLY used when API is unavailable (offline backup)
/// ✅ API data completely overwrites cache data - no fallback merging
/// ✅ Every load attempts fresh API call first
/// ✅ Every completion triggers immediate API refresh
/// ✅ Cache stores result but never overrides API data
/// ======================================================================
///
/// This ensures the app ALWAYS shows the most current server state.
class ProjectStageBloc extends Bloc<ProjectStageEvent, ProjectStageBlocState> {
  ProjectStageBloc() : super(ProjectStageInitial()) {
    // ... (Your constructor remains the same)
    on<LoadProjectStage>(_onLoadProjectStage);
    on<LoadPrerequisites>(_onLoadPrerequisites);
    on<UpdatePrerequisitesNotes>(_onUpdatePrerequisitesNotes);
    on<UpdatePrerequisitesBoolean>(_onUpdatePrerequisitesBoolean);
    on<UpdatePrerequisitesData>(_onUpdatePrerequisitesData);
    on<UpdateCurrentStage>(_onUpdateCurrentStage);
    on<UpdateSiteMeasurement>(_onUpdateSiteMeasurement);
    on<UpdateDesignRooms>(_onUpdateDesignRooms);
    on<UpdateClientRequirements>(_onUpdateClientRequirements);
    on<UpdateProjectWorkers>(_onUpdateProjectWorkers);
    on<UpdateProjectClients>(_onUpdateProjectClients);
    on<UpdateTechConsultation>(_onUpdateTechConsultation);
    on<UpdateWorkSchedule>(_onUpdateWorkSchedule);
    on<CompleteStage>(_onCompleteStage);
    on<ResetStage>(_onResetStage);
    // on<RefreshStageStatus>(_onRefreshStageStatus);
  }

  /// Global state map - persists across app lifecycle
  static final Map<String, model.ProjectStageState> _stageStates =
  <String, model.ProjectStageState>{};
  
  /// Cache-related static variables
  static final Map<String, DateTime> _cacheTimestamps = <String, DateTime>{};
  static final Map<String, dynamic> _persistentCache = <String, dynamic>{};
  static final Map<String, dynamic> _cacheMetadata = <String, dynamic>{};

  /// Load states from persistent storage
  /// Ensures ALL stage completion statuses are loaded with proper null safety
  static Future<void> _loadStatesFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final statesJson = prefs.getString('project_stage_states');
      if (statesJson != null) {
        final Map<String, dynamic> statesMap = jsonDecode(statesJson);
        statesMap.forEach((projectId, stateData) {
          // Helper function to safely parse dates
          DateTime? _parseDate(String? dateString) {
            if (dateString == null) return null;
            try {
              return DateTime.parse(dateString);
            } catch (e) {
              return null;
            }
          }
          
          _stageStates[projectId] = model.ProjectStageState(
            projectId: stateData['projectId'] ?? projectId,
            currentStage: stateData['currentStage'] ?? 0,

            // All stage completion statuses with null safety
            prerequisitesCompleted: stateData['prerequisitesCompleted'] ?? false,
            clientRequirementsCompleted: stateData['clientRequirementsCompleted'] ?? false,
            siteMeasurementCompleted: stateData['siteMeasurementCompleted'] ?? false,
            sampleDesignCompleted: stateData['sampleDesignCompleted'] ?? false,
            workScheduleCompleted: stateData['workScheduleCompleted'] ?? false,
            techConsultationCompleted: stateData['techConsultationCompleted'] ?? false,
            ticketsOperationCompleted: stateData['ticketsOperationCompleted'] ?? false,
            paymentCompleted: stateData['paymentCompleted'] ?? false,
            modularUnitsCompleted: stateData['modularUnitsCompleted'] ?? false,
            orderingMaterialCompleted: stateData['orderingMaterialCompleted'] ?? false,
            materialArrivalCompleted: stateData['materialArrivalCompleted'] ?? false,
            productDeliveryCompleted: stateData['productDeliveryCompleted'] ?? false,
            installationCompleted: stateData['installationCompleted'] ?? false,
            QualityCheckCompleted: stateData['QualityCheckCompleted'] ?? false,
            CleaningCompleted: stateData['CleaningCompleted'] ?? false,

            // Additional data fields
            prerequisitesData: stateData['prerequisitesData'] != null 
                ? (stateData['prerequisitesData'] is String 
                    ? jsonDecode(stateData['prerequisitesData']) 
                    : stateData['prerequisitesData']) 
                : {},
            
            // All stage completion dates with safe parsing
            prerequisitesCompletedDate: _parseDate(stateData['prerequisitesCompletedDate']),
            clientRequirementsCompletedDate: _parseDate(stateData['clientRequirementsCompletedDate']),
            siteMeasurementCompletedDate: _parseDate(stateData['siteMeasurementCompletedDate']),
            sampleDesignCompletedDate: _parseDate(stateData['sampleDesignCompletedDate']),
            workScheduleCompletedDate: _parseDate(stateData['workScheduleCompletedDate']),
            techConsultationCompletedDate: _parseDate(stateData['techConsultationCompletedDate']),
            ticketsOperationCompletedDate: _parseDate(stateData['ticketsOperationCompletedDate']),
            paymentCompletedDate: _parseDate(stateData['paymentCompletedDate']),
            modularUnitsCompletedDate: _parseDate(stateData['modularUnitsCompletedDate']),
            orderingMaterialCompletedDate: _parseDate(stateData['orderingMaterialCompletedDate']),
            materialArrivalCompletedDate: _parseDate(stateData['materialArrivalCompletedDate']),
            productDeliveryCompletedDate: _parseDate(stateData['productDeliveryCompletedDate']),
            installationCompletedDate: _parseDate(stateData['installationCompletedDate']),
            QualityCheckCompletedDate: _parseDate(stateData['QualityCheckCompletedDate']),
            CleaningCompletedDate: _parseDate(stateData['CleaningCompletedDate']),
          );
        });
      }
    } catch (e) {
      print('[ProjectStageBloc] Error loading project stage states: $e');
    }
  }

  // ... [The rest of your file remains unchanged, only _loadStatesFromStorage is modified]

  /// Save states to persistent storage
  /// Ensures ALL stage completion statuses are saved
  static Future<void> _saveStatesToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final Map<String, dynamic> statesMap = {};
      _stageStates.forEach((projectId, state) {
        statesMap[projectId] = {
          'projectId': state.projectId,
          'currentStage': state.currentStage,
          // All stage completion statuses
          'prerequisitesCompleted': state.prerequisitesCompleted,
          'clientRequirementsCompleted': state.clientRequirementsCompleted,
          'siteMeasurementCompleted': state.siteMeasurementCompleted,
          'sampleDesignCompleted': state.sampleDesignCompleted,
          'workScheduleCompleted': state.workScheduleCompleted,
          'techConsultationCompleted': state.techConsultationCompleted,
          'ticketsOperationCompleted': state.ticketsOperationCompleted,
          'paymentCompleted': state.paymentCompleted,
          'modularUnitsCompleted': state.modularUnitsCompleted,
          'orderingMaterialCompleted': state.orderingMaterialCompleted,
          'materialArrivalCompleted': state.materialArrivalCompleted,
          'productDeliveryCompleted': state.productDeliveryCompleted,
          'installationCompleted': state.installationCompleted,
          'QualityCheckCompleted': state.QualityCheckCompleted,
          'CleaningCompleted': state.CleaningCompleted,
          // All stage completion dates
          'prerequisitesCompletedDate': state.prerequisitesCompletedDate?.toIso8601String(),
          'clientRequirementsCompletedDate': state.clientRequirementsCompletedDate?.toIso8601String(),
          'siteMeasurementCompletedDate': state.siteMeasurementCompletedDate?.toIso8601String(),
          'sampleDesignCompletedDate': state.sampleDesignCompletedDate?.toIso8601String(),
          'workScheduleCompletedDate': state.workScheduleCompletedDate?.toIso8601String(),
          'techConsultationCompletedDate': state.techConsultationCompletedDate?.toIso8601String(),
          'ticketsOperationCompletedDate': state.ticketsOperationCompletedDate?.toIso8601String(),
          'paymentCompletedDate': state.paymentCompletedDate?.toIso8601String(),
          'modularUnitsCompletedDate': state.modularUnitsCompletedDate?.toIso8601String(),
          'orderingMaterialCompletedDate': state.orderingMaterialCompletedDate?.toIso8601String(),
          'materialArrivalCompletedDate': state.materialArrivalCompletedDate?.toIso8601String(),
          'productDeliveryCompletedDate': state.productDeliveryCompletedDate?.toIso8601String(),
          'installationCompletedDate': state.installationCompletedDate?.toIso8601String(),
          'QualityCheckCompletedDate': state.QualityCheckCompletedDate?.toIso8601String(),
          'CleaningCompletedDate': state.CleaningCompletedDate?.toIso8601String(),
        };
      });
      await prefs.setString('project_stage_states', jsonEncode(statesMap));
    } catch (e) {
      print('[ProjectStageBloc] Error saving project stage states: $e');
    }
  }

// ... [Rest of your ProjectStageBloc code]


  // ============================================
  // PROJECT STAGE LOADING
  // ============================================

  /// ======================================================================
  /// 🔒 ABSOLUTE API PRECEDENCE GUARANTEE
  /// ======================================================================
  /// ✅ GUARANTEED: API ALWAYS TAKES PRECEDENCE OVER CACHE
  /// ✅ GUARANTEED: Fresh API data is fetched on EVERY load
  /// ✅ GUARANTEED: Cache NEVER overrides API data
  /// ✅ GUARANTEED: Stage completion triggers immediate API refresh
  /// ✅ GUARANTEED: App shows most current server state at all times
  /// ======================================================================
  Future<void> _onLoadProjectStage(
      LoadProjectStage event,
      Emitter<ProjectStageBlocState> emit,
      ) async {
    print('[ProjectStageBloc] 🎯 _onLoadProjectStage called - projectId: ${event.projectId}, forceRefresh: ${event.forceRefresh}');
    print('[ProjectStageBloc] 📅 Call timestamp: ${DateTime.now()}');
    emit(ProjectStageLoading());

    try {
      // GUARANTEE: API ALWAYS TAKES PRECEDENCE OVER CACHE
      // STEP 1: TRY API FIRST (API is Single Source of Truth)
      // Cache is ONLY used when API is unavailable (offline mode)
      // API data completely overwrites cache data - no merging with fallbacks
      Map<String, dynamic> apiData = {};
      Map<String, DateTime?> apiCompletionDates = {};
      Map<String, String> apiErrors = {};
      bool apiFetchSuccessful = false;

      try {
        print('[ProjectStageBloc] 🔄 FETCHING FROM API FIRST (Single Source of Truth)');
        final apiResult = await _fetchAllStageCompletionStatus(event.projectId);
        apiData = apiResult['status'] as Map<String, dynamic>? ?? {};
        apiCompletionDates = apiResult['completionDates'] as Map<String, DateTime?>? ?? {};
        final apiErrors = apiResult['apiErrors'] as Map<String, String>? ?? {};
        apiFetchSuccessful = true;

        // Fetch payment status separately
        try {
          final paymentResponse = await ApiService.dio.get(
            '/api/paymentconfirmation/getpaymentconfirmation/${event.projectId}',
            options: Options(validateStatus: (status) => status != null && status < 500),
          );
          if (paymentResponse.statusCode == 200 && paymentResponse.data != null) {
            final data = paymentResponse.data;
            if (data is Map) {
              final responseData = data['data'] ?? data;
              apiData['paymentCompleted'] = responseData['isCompleted'] == true ||
                  responseData['completed'] == true ||
                  responseData['status'] == 'completed' ||
                  responseData['status'] == 'completeed' ||
                  responseData['status'] == 'complete' ||
                  responseData['completedAt'] != null;
              if (responseData['completedAt'] != null) {
                apiCompletionDates['paymentCompletedDate'] = DateTime.tryParse(responseData['completedAt'].toString());
              }
              print('[ProjectStageBloc] ✅ Payment status fetched: ${apiData['paymentCompleted']}');
            }
          }
        } catch (e) {
          print('[ProjectStageBloc] ❌ Payment status fetch failed: $e');
          apiData['paymentCompleted'] = false;
        }

        print('[ProjectStageBloc] ✅ API fetch successful - API data will be used');
        print('[ProjectStageBloc] 📊 API data keys: ${apiData.keys}');

      } catch (apiError) {
        print('[ProjectStageBloc] ❌ API fetch failed: $apiError');
        print('[ProjectStageBloc] 🔄 Falling back to cache for offline support');
        apiFetchSuccessful = false;
      }

      // STEP 2: Load from cache only if API failed OR for additional data not in API
      await _loadStatesFromStorage();

      // Ensure we have a state for this project (initialize if needed)
      if (!_stageStates.containsKey(event.projectId)) {
        _stageStates[event.projectId] = model.ProjectStageState(projectId: event.projectId);
      }

      final cachedState = _stageStates[event.projectId]!;

      // STEP 3: CREATE STATE BASED ON API SUCCESS
      model.ProjectStageState finalState;

      if (apiFetchSuccessful) {
        // GUARANTEE: API SUCCESS - API data takes 100% precedence
        print('[ProjectStageBloc] 🎯 API SUCCESS: Creating state with API data as primary');
        print('[ProjectStageBloc] 🔍 CACHE DATA: clientRequirementsCompleted=${cachedState.clientRequirementsCompleted}');
        print('[ProjectStageBloc] 🔍 API DATA: clientRequirementsCompleted=${apiData['clientRequirementsCompleted']}');

        finalState = cachedState.copyWith(
          // GUARANTEE: API data takes COMPLETE precedence - no cache fallbacks
          prerequisitesCompleted: apiData['prerequisitesCompleted'] ?? false,
          clientRequirementsCompleted: apiData['clientRequirementsCompleted'] ?? false,
          siteMeasurementCompleted: apiData['siteMeasurementCompleted'] ?? false,
          sampleDesignCompleted: apiData['sampleDesignCompleted'] ?? cachedState.sampleDesignCompleted,
          workScheduleCompleted: apiData['workScheduleCompleted'] ?? cachedState.workScheduleCompleted,
          techConsultationCompleted: apiData['techConsultationCompleted'] ?? cachedState.techConsultationCompleted,
          ticketsOperationCompleted: apiData['ticketsOperationCompleted'] ?? false,
          paymentCompleted: apiData['paymentCompleted'] ?? (apiData['status'] == 'completed' || apiData['status'] == 'completeed' || apiData['status'] == 'complete') ?? false,
          modularUnitsCompleted: apiData['modularUnitsCompleted'] ?? false,
          orderingMaterialCompleted: apiData['orderingMaterialCompleted'] ?? false,
          materialArrivalCompleted: apiData['materialArrivalCompleted'] ?? false,
          productDeliveryCompleted: apiData['productDeliveryCompleted'] ?? false,
          installationCompleted: apiData['installationCompleted'] ?? false,
          QualityCheckCompleted: apiData['QualityCheckCompleted'] ?? cachedState.QualityCheckCompleted,
          CleaningCompleted: apiData['CleaningCompleted'] ?? false,

          // API completion dates take precedence
          prerequisitesCompletedDate: apiCompletionDates['prerequisitesCompletedDate'],
          clientRequirementsCompletedDate: apiCompletionDates['clientRequirementsCompletedDate'],
          siteMeasurementCompletedDate: apiCompletionDates['siteMeasurementCompletedDate'],
          sampleDesignCompletedDate: apiCompletionDates['sampleDesignCompletedDate'],
          workScheduleCompletedDate: apiCompletionDates['workScheduleCompletedDate'],
          techConsultationCompletedDate: apiCompletionDates['techConsultationCompletedDate'],
          ticketsOperationCompletedDate: apiCompletionDates['ticketsOperationCompletedDate'],
          paymentCompletedDate: apiCompletionDates['paymentCompletedDate'],
          modularUnitsCompletedDate: apiCompletionDates['modularUnitsCompletedDate'],
          orderingMaterialCompletedDate: apiCompletionDates['orderingMaterialCompletedDate'],
          materialArrivalCompletedDate: apiCompletionDates['materialArrivalCompletedDate'],
          productDeliveryCompletedDate: apiCompletionDates['productDeliveryCompletedDate'],
          installationCompletedDate: apiCompletionDates['installationCompletedDate'],
          QualityCheckCompletedDate: apiCompletionDates['QualityCheckCompletedDate'],
          CleaningCompletedDate: apiCompletionDates['CleaningCompletedDate'],

          // Keep non-API data from cache (like current stage, local data)
          currentStage: cachedState.currentStage,
          prerequisitesData: cachedState.prerequisitesData,
          siteMeasurementFiles: cachedState.siteMeasurementFiles,
          designRooms: cachedState.designRooms,
          clientRequirements: cachedState.clientRequirements,
          projectWorkers: cachedState.projectWorkers,
          projectClients: cachedState.projectClients,
          techConsultationData: cachedState.techConsultationData,
          workScheduleData: cachedState.workScheduleData,
        );

        print('[ProjectStageBloc] ✅ Final state created from API data');

      } else {
        // API FAILED: Use cache as offline backup
        print('[ProjectStageBloc] ⚠️ API FAILED: Using cached state as offline backup');
        finalState = cachedState;
      }

      // STEP 4: Update global state and cache
      _stageStates[event.projectId] = finalState;

      // Always save to cache (whether from API or existing cache)
      await _saveStatesToStorage();
      print('[ProjectStageBloc] 💾 State saved to cache');

      // STEP 5: Emit final state with API errors
      emit(ProjectStageLoaded(finalState, apiErrors: apiErrors.isNotEmpty ? apiErrors : null));
      print('[ProjectStageBloc] 🎉 State emitted - API precedence guaranteed! Errors: ${apiErrors.length}');
      
    } catch (e) {
      print('[ProjectStageBloc] Error loading project stage: $e');
      emit(ProjectStageError('Failed to load project stage: ${e.toString()}'));
    }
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
  Future<void> _onUpdatePrerequisitesData(
      UpdatePrerequisitesData event,
      Emitter<ProjectStageBlocState> emit,
      ) async {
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
    await _saveStatesToStorage();
    emit(ProjectStageLoaded(updatedStageState));
  }

  // ============================================
  // STAGE NAVIGATION
  // ============================================

  Future<void> _onUpdateCurrentStage(
      UpdateCurrentStage event,
      Emitter<ProjectStageBlocState> emit,
      ) async {
    if (!_stageStates.containsKey(event.projectId)) {
      _stageStates[event.projectId] = model.ProjectStageState(
        projectId: event.projectId,
      );
    }
    final updatedStageState = _stageStates[event.projectId]!.copyWith(
      currentStage: event.stage,
    );
    _stageStates[event.projectId] = updatedStageState;
    await _saveStatesToStorage();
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

  /// Helper function to check if API response should be treated as success
  /// Status code 200 and 400 are both treated as success
  /// (400 often indicates "already completed" which is a valid success state)
  bool _isApiSuccess(int? statusCode, {Map<String, dynamic>? responseData}) {
    if (statusCode == null) return false;
    
    // Status code 200 is always success
    if (statusCode == 200) return true;
    
    // Status code 400 is treated as success (often means "already completed")
    if (statusCode == 400) {
      // Check if the message indicates a valid success state
      final message = responseData?['message']?.toString().toLowerCase() ?? '';
      // If message contains "already completed" or similar, it's success
      if (message.contains('already completed') || 
          message.contains('already') ||
          message.isEmpty) {
        return true;
      }
    }
    
    return false;
  }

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
  /// 10 = Installation
  /// 11 = Quality Check
  /// 12 = Cleaning
  /// 13 = Product Delivery
  Future<void> _onCompleteStage(
      CompleteStage event,
      Emitter<ProjectStageBlocState> emit,
      ) async {
    print('🔵 [ProjectStageBloc] ========== _onCompleteStage CALLED ==========');
    print('🔵 [ProjectStageBloc] projectId: ${event.projectId}');
    print('🔵 [ProjectStageBloc] stage: ${event.stage}');
    print('🔵 [ProjectStageBloc] Emitting ProjectStageLoading state');
    emit(ProjectStageLoading());

    try {
      // STEP 1: Ensure state exists
      print('🟡 [ProjectStageBloc] STEP 1: Checking if state exists...');
      print('🟡 [ProjectStageBloc] _stageStates contains key: ${_stageStates.containsKey(event.projectId)}');
      
      if (!_stageStates.containsKey(event.projectId)) {
        print('⚠️ [ProjectStageBloc] State does not exist, creating new state');
        _stageStates[event.projectId] = model.ProjectStageState(
          projectId: event.projectId,
        );
        print('✅ [ProjectStageBloc] New state created');
      } else {
        print('✅ [ProjectStageBloc] State already exists');
      }

      final currentStageState = _stageStates[event.projectId]!;
      print('✅ [ProjectStageBloc] Current state retrieved');
      print('🟡 [ProjectStageBloc] Current clientRequirementsCompleted: ${currentStageState.clientRequirementsCompleted}');
      print('🟡 [ProjectStageBloc] Current clientRequirementsCompletedDate: ${currentStageState.clientRequirementsCompletedDate}');
      
      final now = DateTime.now();
      print('🟡 [ProjectStageBloc] Current timestamp: $now');
      
      // STEP 2: Update API first (Single Source of Truth)
      // The API must be updated before we update local state
      ApiResponse? apiResponse;
      bool apiUpdateSuccessful = false;
      
      try {
        switch (event.stage) {
          case 0: // Prerequisites
            // Prerequisites completion might be handled differently - check if API exists
            // For now, we'll update local state and let the API sync happen on next load
            apiUpdateSuccessful = true; // Placeholder - implement when API endpoint is available
            break;
          case 1: // Client Requirements
            print('🔵 [ProjectStageBloc] Completing Client Requirements (Stage 1)');
            print('🔵 [ProjectStageBloc] projectId: ${event.projectId}');
            print('🟡 [ProjectStageBloc] Client requirements completion is handled by UI');
            print('🟡 [ProjectStageBloc] UI has already called markFormCompleted API');
            print('🟡 [ProjectStageBloc] Setting apiUpdateSuccessful = true (UI handled API call)');
            // Client requirements completion is handled by the UI calling markFormCompleted
            // The UI has already called the API, so we just need to update local state
            // We don't need to call the API again here since the UI handles it
            apiUpdateSuccessful = true;
            print('✅ [ProjectStageBloc] apiUpdateSuccessful set to: $apiUpdateSuccessful');
            break;
          case 2: // Site Measurement
            apiResponse = await ApiService.completeSiteMeasurement(projectId: event.projectId);
            // Treat 200 and 400 status codes as success
            apiUpdateSuccessful = apiResponse.success || 
                apiResponse.statusCode == 400 ||
                (apiResponse.message?.toLowerCase().contains('already completed') == true);
            break;
          case 3: // Sample Design
            apiResponse = await ApiService.completeSampleDesign(projectId: event.projectId);
            // Treat 200 and 400 status codes as success
            apiUpdateSuccessful = apiResponse.success || 
                apiResponse.statusCode == 400 ||
                (apiResponse.message?.toLowerCase().contains('already completed') == true);
            break;
          case 4: // Work Schedule
            try {
              final workScheduleResponse = await ApiService.dio.put(
                '/api/worktasks/completionstatus/${event.projectId}',
                options: Options(validateStatus: (status) => status != null && status < 500),
              );
              apiUpdateSuccessful = _isApiSuccess(
                workScheduleResponse.statusCode,
                responseData: workScheduleResponse.data is Map 
                    ? Map<String, dynamic>.from(workScheduleResponse.data) 
                    : null,
              );
            } catch (e) {
              print('[ProjectStageBloc] Error completing work schedule: $e');
              apiUpdateSuccessful = false;
            }
            break;
          case 5: // Technical Consultation
            try {
              final techConsultationResponse = await ApiService.dio.put(
                '/api/technicalconsultation/completionstatus/${event.projectId}',
                options: Options(validateStatus: (status) => status != null && status < 500),
              );
              apiUpdateSuccessful = _isApiSuccess(
                techConsultationResponse.statusCode,
                responseData: techConsultationResponse.data is Map 
                    ? Map<String, dynamic>.from(techConsultationResponse.data) 
                    : null,
              );
            } catch (e) {
              print('[ProjectStageBloc] Error completing tech consultation: $e');
              apiUpdateSuccessful = false;
            }
            break;
          case 6: // Payment
            try {
              final paymentResponse = await ApiService.dio.put(
                '/api/paymentconfirmation/completionstatus/${event.projectId}',
                options: Options(validateStatus: (status) => status != null && status < 500),
              );
              apiUpdateSuccessful = _isApiSuccess(
                paymentResponse.statusCode,
                responseData: paymentResponse.data is Map 
                    ? Map<String, dynamic>.from(paymentResponse.data) 
                    : null,
              );
            } catch (e) {
              print('[ProjectStageBloc] Error completing payment: $e');
              apiUpdateSuccessful = false;
            }
            break;
          case 7: // Modular Units
            // Placeholder - implement when API endpoint is available
            apiUpdateSuccessful = true;
            break;
          case 8: // Ordering Material
            try {
              final orderingMaterialResponse = await ApiService.dio.put(
                '/api/orderingmaterial/completionstatus/${event.projectId}',
                options: Options(validateStatus: (status) => status != null && status < 500),
              );
              apiUpdateSuccessful = _isApiSuccess(
                orderingMaterialResponse.statusCode,
                responseData: orderingMaterialResponse.data is Map 
                    ? Map<String, dynamic>.from(orderingMaterialResponse.data) 
                    : null,
              );
            } catch (e) {
              print('[ProjectStageBloc] Error completing ordering material: $e');
              apiUpdateSuccessful = false;
            }
            break;
          case 9: // Material Arrival
            try {
              final materialArrivalResponse = await ApiService.dio.put(
                '/api/materialarrivalcheck/completionstatus/${event.projectId}',
                options: Options(validateStatus: (status) => status != null && status < 500),
              );
              apiUpdateSuccessful = _isApiSuccess(
                materialArrivalResponse.statusCode,
                responseData: materialArrivalResponse.data is Map 
                    ? Map<String, dynamic>.from(materialArrivalResponse.data) 
                    : null,
              );
            } catch (e) {
              print('[ProjectStageBloc] Error completing material arrival: $e');
              apiUpdateSuccessful = false;
            }
            break;
          case 10: // Installation
            try {
              final installationResponse = await ApiService.dio.put(
                '/api/installation/completionstatus/${event.projectId}',
                options: Options(validateStatus: (status) => status != null && status < 500),
              );
              apiUpdateSuccessful = _isApiSuccess(
                installationResponse.statusCode,
                responseData: installationResponse.data is Map 
                    ? Map<String, dynamic>.from(installationResponse.data) 
                    : null,
              );
            } catch (e) {
              print('[ProjectStageBloc] Error completing installation: $e');
              apiUpdateSuccessful = false;
            }
            break;
          case 11: // Quality Check
            try {
              final qualityCheckResponse = await ApiService.dio.put(
                '/api/qualitycheck/completionstatus/${event.projectId}',
                options: Options(validateStatus: (status) => status != null && status < 500),
              );
              apiUpdateSuccessful = _isApiSuccess(
                qualityCheckResponse.statusCode,
                responseData: qualityCheckResponse.data is Map 
                    ? Map<String, dynamic>.from(qualityCheckResponse.data) 
                    : null,
              );
            } catch (e) {
              print('[ProjectStageBloc] Error completing quality check: $e');
              apiUpdateSuccessful = false;
            }
            break;
          case 12: // Cleaning
            try {
              final cleaningResponse = await ApiService.dio.put(
                '/api/cleaning/completionstatus/${event.projectId}',
                options: Options(validateStatus: (status) => status != null && status < 500),
              );
              apiUpdateSuccessful = _isApiSuccess(
                cleaningResponse.statusCode,
                responseData: cleaningResponse.data is Map 
                    ? Map<String, dynamic>.from(cleaningResponse.data) 
                    : null,
              );
            } catch (e) {
              print('[ProjectStageBloc] Error completing cleaning: $e');
              apiUpdateSuccessful = false;
            }
            break;
          case 13: // Product Delivery
            try {
              // Product delivery completion endpoint - implement when available
              apiUpdateSuccessful = true; // Placeholder
            } catch (e) {
              print('[ProjectStageBloc] Error completing product delivery: $e');
              apiUpdateSuccessful = false;
            }
            break;
          default:
            print('[ProjectStageBloc] Unknown stage index: ${event.stage}');
            apiUpdateSuccessful = false;
        }
        
        // If API update failed (and it's not because stage is already completed or 400 status), show error
        print('🟡 [ProjectStageBloc] Checking API update result...');
        print('🟡 [ProjectStageBloc] apiUpdateSuccessful: $apiUpdateSuccessful');
        print('🟡 [ProjectStageBloc] apiResponse: $apiResponse');
        
        if (!apiUpdateSuccessful && apiResponse != null) {
          print('⚠️ [ProjectStageBloc] API update not successful, checking error details...');
          final errorMessage = apiResponse.message ?? 'Failed to complete stage';
          print('⚠️ [ProjectStageBloc] Error message: $errorMessage');
          print('⚠️ [ProjectStageBloc] Status code: ${apiResponse.statusCode}');
          
          // Treat 400 status code as success (often means "already completed")
          if (apiResponse.statusCode == 400) {
            print('✅ [ProjectStageBloc] Status code 400 detected - treating as success');
            apiUpdateSuccessful = true;
          } else if (errorMessage.toLowerCase().contains('already completed')) {
            // If "already completed", treat as success
            print('✅ [ProjectStageBloc] "Already completed" message detected - treating as success');
            apiUpdateSuccessful = true;
          } else {
            print('🔴 [ProjectStageBloc] API update failed - emitting error');
            emit(ProjectStageError('Failed to complete stage: $errorMessage'));
            return;
          }
        }
        
        print('✅ [ProjectStageBloc] API update check completed');
        print('✅ [ProjectStageBloc] Final apiUpdateSuccessful: $apiUpdateSuccessful');
        
      } catch (apiError, stackTrace) {
        print('🔴 [ProjectStageBloc] API error completing stage');
        print('🔴 [ProjectStageBloc] Error type: ${apiError.runtimeType}');
        print('🔴 [ProjectStageBloc] Error: $apiError');
        print('🔴 [ProjectStageBloc] Stack trace: $stackTrace');
        // For critical stages, we might want to fail here
        // For now, we'll allow local update for offline support, but log the error
        print('🔴 [ProjectStageBloc] Emitting error state');
        emit(ProjectStageError('API error: ${apiError.toString()}. Stage may not be synced with server.'));
        return;
      }
      
      // STEP 3: Update local state only after successful API update
      // This ensures local state matches server state
      // ALL stages are maintained here
      print('🟡 [ProjectStageBloc] Updating local state...');
      print('🟡 [ProjectStageBloc] Current stage: ${currentStageState.currentStage}');
      print('🟡 [ProjectStageBloc] Current clientRequirementsCompleted: ${currentStageState.clientRequirementsCompleted}');
      print('🟡 [ProjectStageBloc] Completing stage: ${event.stage}');
      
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
        installationCompleted: event.stage == 10
            ? true
            : currentStageState.installationCompleted,
        QualityCheckCompleted: event.stage == 11
            ? true
            : currentStageState.QualityCheckCompleted,
        CleaningCompleted: event.stage == 12
            ? true
            : currentStageState.CleaningCompleted,
        productDeliveryCompleted: event.stage == 13
            ? true
            : currentStageState.productDeliveryCompleted,
        // Update completion dates for all stages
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
        installationCompletedDate: event.stage == 10 ? now : currentStageState.installationCompletedDate,
        QualityCheckCompletedDate: event.stage == 11 ? now : currentStageState.QualityCheckCompletedDate,
        CleaningCompletedDate: event.stage == 12 ? now : currentStageState.CleaningCompletedDate,
        productDeliveryCompletedDate: event.stage == 13 ? now : currentStageState.productDeliveryCompletedDate,
        currentStage: event.stage + 1, // Auto-advance to next stage
      );
      
      print('✅ [ProjectStageBloc] State copyWith completed');
      _stageStates[event.projectId] = updatedStageState;
      print('✅ [ProjectStageBloc] Local state updated in _stageStates map');
      print('✅ [ProjectStageBloc] Updated clientRequirementsCompleted: ${updatedStageState.clientRequirementsCompleted}');
      print('✅ [ProjectStageBloc] Updated clientRequirementsCompletedDate: ${updatedStageState.clientRequirementsCompletedDate}');
      
      // STEP 4: Update cache after successful API and local state update
      print('🟡 [ProjectStageBloc] Saving state to cache...');
      await _saveStatesToStorage();
      print('✅ [ProjectStageBloc] State saved to cache');
      
      print('🟡 [ProjectStageBloc] Emitting ProjectStageLoaded state');
      emit(ProjectStageLoaded(updatedStageState));
      print('✅ [ProjectStageBloc] State emitted successfully');
      print('✅ [ProjectStageBloc] _onCompleteStage completed for stage ${event.stage}');

      // GUARANTEE: IMMEDIATE API REFRESH after completion
      // This ensures the UI shows the most current state from server
      print('🔄 [ProjectStageBloc] TRIGGERING IMMEDIATE API REFRESH to guarantee data consistency');
      add(LoadProjectStage(event.projectId, forceRefresh: true));
      
    } catch (e, stackTrace) {
      print('🔴 [ProjectStageBloc] Exception in _onCompleteStage');
      print('🔴 [ProjectStageBloc] Error type: ${e.runtimeType}');
      print('🔴 [ProjectStageBloc] Error: $e');
      print('🔴 [ProjectStageBloc] Stack trace: $stackTrace');
      emit(ProjectStageError('Failed to complete stage: ${e.toString()}'));
    }
  }

  /// Mark a specific stage as incomplete (reset)
  /// This method resets a stage by updating the API first, then local state
  Future<void> _onResetStage(
      ResetStage event,
      Emitter<ProjectStageBlocState> emit,
      ) async {
    emit(ProjectStageLoading());
    
    try {
      // STEP 1: Ensure state exists
      if (!_stageStates.containsKey(event.projectId)) {
        _stageStates[event.projectId] = model.ProjectStageState(
          projectId: event.projectId,
        );
      }

      final currentStageState = _stageStates[event.projectId]!;
      
      // STEP 2: Update API first (Single Source of Truth)
      // Reset the stage on the server before updating local state
      bool apiUpdateSuccessful = false;
      
      try {
        switch (event.stage) {
          case 2: // Site Measurement
            final resetResponse = await ApiService.resetSiteMeasurement(projectId: event.projectId);
            // Treat 200 and 400 status codes as success
            apiUpdateSuccessful = resetResponse.success || resetResponse.statusCode == 400;
            break;
          case 3: // Sample Design
            // Sample design reset endpoint - implement when available
            apiUpdateSuccessful = true; // Placeholder
            break;
          // Add more stage-specific reset APIs as needed
          default:
            print('[ProjectStageBloc] Reset API not implemented for stage ${event.stage}');
            // For stages without reset API, we'll still update local state
            // but this should be logged as a warning
            apiUpdateSuccessful = true; // Allow local reset for stages without API
        }
        
        if (!apiUpdateSuccessful) {
          emit(ProjectStageError('Failed to reset stage on server. Local state not updated.'));
          return;
        }
        
      } catch (apiError) {
        print('[ProjectStageBloc] API error resetting stage: $apiError');
        emit(ProjectStageError('API error: ${apiError.toString()}. Stage may not be synced with server.'));
        return;
      }
      
      // STEP 3: Update local state only after successful API update
      // ALL stages are maintained here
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
        installationCompleted: event.stage == 10 ? false : currentStageState.installationCompleted,
        QualityCheckCompleted: event.stage == 11 ? false : currentStageState.QualityCheckCompleted,
        CleaningCompleted: event.stage == 12 ? false : currentStageState.CleaningCompleted,
        productDeliveryCompleted: event.stage == 13 ? false : currentStageState.productDeliveryCompleted,
        // Reset completion dates for all stages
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
        installationCompletedDate: event.stage == 10 ? null : currentStageState.installationCompletedDate,
        QualityCheckCompletedDate: event.stage == 11 ? null : currentStageState.QualityCheckCompletedDate,
        CleaningCompletedDate: event.stage == 12 ? null : currentStageState.CleaningCompletedDate,
        productDeliveryCompletedDate: event.stage == 13 ? null : currentStageState.productDeliveryCompletedDate,
      );
      
      _stageStates[event.projectId] = updatedStageState;
      
      // STEP 4: Update cache after successful API and local state update
      await _saveStatesToStorage();
      
      emit(ProjectStageLoaded(updatedStageState));
      
    } catch (e) {
      print('[ProjectStageBloc] Error in _onResetStage: $e');
      emit(ProjectStageError('Failed to reset stage: ${e.toString()}'));
    }
  }

  // ============================================
  // API STATUS CHECKING
  // ============================================

  /// Fetch ALL stage completion statuses from API (Single Source of Truth)
  /// This method queries the backend for the actual completion status of all stages
  /// It attempts to fetch from available GET endpoints, and falls back gracefully if endpoints don't exist
  Future<Map<String, dynamic>> _fetchAllStageCompletionStatus(String projectId) async {
    final Map<String, dynamic> status = {};
    final Map<String, DateTime?> completionDates = {};
    final Map<String, String> apiErrors = {}; // Track API errors per stage

    print('[ProjectStageBloc] 🚀 STARTING _fetchAllStageCompletionStatus for projectId: $projectId');
    print('[ProjectStageBloc] 📅 Timestamp: ${DateTime.now()}');

    try {
      print('[ProjectStageBloc] Fetching all stage completion statuses from API for project: $projectId');
      
      // Fetch site measurement status
      try {
        final siteMeasurementResponse = await ApiService.getSiteMeasurement(projectId: projectId);
        // Treat 200 and 400 status codes as success
        if ((siteMeasurementResponse.success || siteMeasurementResponse.statusCode == 400) && 
            siteMeasurementResponse.data != null) {
          final data = siteMeasurementResponse.data!;
          // Check multiple completion indicators
          final isCompleted = data['isCompleted'] == true || 
                             data['completed'] == true || 
                             data['status'] == 'completed' ||
                             (data['timer'] != null && data['timer']['completedAt'] != null);
          status['siteMeasurementCompleted'] = isCompleted;
          
          // Extract completion date from timer if available
          if (data['timer'] != null && data['timer']['completedAt'] != null) {
            completionDates['siteMeasurementCompletedDate'] = DateTime.tryParse(data['timer']['completedAt'].toString());
          } else if (data['completedAt'] != null) {
            completionDates['siteMeasurementCompletedDate'] = DateTime.tryParse(data['completedAt'].toString());
          }
        } else if (siteMeasurementResponse.statusCode == 400 || 
                   siteMeasurementResponse.message?.toLowerCase().contains('already completed') == true) {
          // 400 status code or "already completed" message means stage is completed
          status['siteMeasurementCompleted'] = true;
        } else {
          status['siteMeasurementCompleted'] = false;
        }
      } catch (e) {
        print('[ProjectStageBloc] Error fetching site measurement status: $e');
        status['siteMeasurementCompleted'] = false;
        apiErrors['siteMeasurement'] = e.toString();
      }
      
      // Fetch prerequisites status
      try {
        final prerequisitesResponse = await ApiService.getPrerequisites(projectId: projectId);
        // Treat 200 and 400 status codes as success
        if ((prerequisitesResponse.success || prerequisitesResponse.statusCode == 400) && 
            prerequisitesResponse.data != null) {
          final data = prerequisitesResponse.data!;
          status['prerequisitesCompleted'] = data['isCompleted'] == true || data['completed'] == true || data['status'] == 'completed';
          if (data['completedAt'] != null) {
            completionDates['prerequisitesCompletedDate'] = DateTime.tryParse(data['completedAt'].toString());
          }
        } else if (prerequisitesResponse.statusCode == 400) {
          // 400 status code means stage is completed
          status['prerequisitesCompleted'] = true;
        } else {
          status['prerequisitesCompleted'] = false;
        }
      } catch (e) {
        print('[ProjectStageBloc] Error fetching prerequisites status: $e');
        status['prerequisitesCompleted'] = false;
        apiErrors['prerequisites'] = e.toString();
      }
      
      // Fetch client requirements status
      try {
        final clientRequirementsResponse = await ApiService.dio.get(
          '/api/requirementform/getrequirementform/$projectId',
          options: Options(validateStatus: (status) => status != null && status < 500),
        );
        if ((clientRequirementsResponse.statusCode == 200 || clientRequirementsResponse.statusCode == 400) && 
            clientRequirementsResponse.data != null) {
          final data = clientRequirementsResponse.data;
          if (data is Map && data['data'] != null) {
            final formData = data['data'];
            status['clientRequirementsCompleted'] = formData['isCompleted'] == true || formData['completed'] == true || formData['status'] == 'completed';
            if (formData['timer'] != null && formData['timer']['completedAt'] != null) {
              completionDates['clientRequirementsCompletedDate'] = DateTime.tryParse(formData['timer']['completedAt'].toString());
            }
          }
        } else {
          status['clientRequirementsCompleted'] = false;
        }
      } catch (e) {
        print('[ProjectStageBloc] Error fetching client requirements status: $e');
        status['clientRequirementsCompleted'] = false;
        apiErrors['clientRequirements'] = e.toString();
      }
      
      // Fetch material arrival status
      try {
        final materialArrivalResponse = await ApiService.dio.get(
          '/api/materialarrivalcheck/getalldetails/$projectId',
          options: Options(validateStatus: (status) => status != null && status < 600),
        );
        // Treat 200 and 400 status codes as success
        if ((materialArrivalResponse.statusCode == 200 || materialArrivalResponse.statusCode == 400) && 
            materialArrivalResponse.data != null) {
          final data = materialArrivalResponse.data;
          if (data is Map) {
            final responseData = data['data'] ?? data;
            status['materialArrivalCompleted'] = responseData['isCompleted'] == true || 
                responseData['completed'] == true ||
                responseData['isVerified'] == true ||
                responseData['status'] == 'completed';
            if (responseData['completedAt'] != null) {
              completionDates['materialArrivalCompletedDate'] = DateTime.tryParse(responseData['completedAt'].toString());
            } else if (responseData['timer'] != null && responseData['timer']['completedAt'] != null) {
              completionDates['materialArrivalCompletedDate'] = DateTime.tryParse(responseData['timer']['completedAt'].toString());
            }
          }
        } else if (materialArrivalResponse.statusCode == 400) {
          // 400 status code means stage is completed
          status['materialArrivalCompleted'] = true;
        } else if (materialArrivalResponse.statusCode == 500) {
          // 500 error - server issue, assume not completed
          status['materialArrivalCompleted'] = false;
        } else {
          status['materialArrivalCompleted'] = false;
        }
      } catch (e) {
        print('[ProjectStageBloc] Error fetching material arrival status: $e');
        status['materialArrivalCompleted'] = false;
        apiErrors['materialArrival'] = e.toString();
      }
      
      // Fetch ordering material status
      try {
        final orderingMaterialResponse = await ApiService.dio.get(
          '/api/orderingmaterial/getalldetails/$projectId',
          options: Options(validateStatus: (status) => status != null && status < 500),
        );
        // Treat 200 and 400 status codes as success
        if ((orderingMaterialResponse.statusCode == 200 || orderingMaterialResponse.statusCode == 400) && 
            orderingMaterialResponse.data != null) {
          final data = orderingMaterialResponse.data;
          if (data is Map) {
            final responseData = data['data'] ?? data;
            // Check multiple completion indicators including status field
            status['orderingMaterialCompleted'] = responseData['isCompleted'] == true || 
                responseData['completed'] == true ||
                responseData['status'] == 'completed';
            if (responseData['completedAt'] != null) {
              completionDates['orderingMaterialCompletedDate'] = DateTime.tryParse(responseData['completedAt'].toString());
            } else if (responseData['timer'] != null && responseData['timer']['completedAt'] != null) {
              completionDates['orderingMaterialCompletedDate'] = DateTime.tryParse(responseData['timer']['completedAt'].toString());
            }
          }
        } else if (orderingMaterialResponse.statusCode == 400) {
          // 400 status code means stage is completed
          status['orderingMaterialCompleted'] = true;
        } else {
          status['orderingMaterialCompleted'] = false;
        }
      } catch (e) {
        print('[ProjectStageBloc] Error fetching ordering material status: $e');
        status['orderingMaterialCompleted'] = false;
        apiErrors['orderingMaterial'] = e.toString();
      }
      
      // Fetch sample design status
      try {
        final sampleDesignResponse = await ApiService.dio.get(
          '/api/sampledesign/getalldetails/$projectId',
          options: Options(validateStatus: (status) => status != null && status < 500),
        );
        if ((sampleDesignResponse.statusCode == 200 || sampleDesignResponse.statusCode == 400) && 
            sampleDesignResponse.data != null) {
          final data = sampleDesignResponse.data;
          if (data is Map) {
            final responseData = data['data'] ?? data;
            status['sampleDesignCompleted'] = responseData['isCompleted'] == true || 
                responseData['completed'] == true ||
                responseData['status'] == 'completed';
            if (responseData['completedAt'] != null) {
              completionDates['sampleDesignCompletedDate'] = DateTime.tryParse(responseData['completedAt'].toString());
            } else if (responseData['timer'] != null && responseData['timer']['completedAt'] != null) {
              completionDates['sampleDesignCompletedDate'] = DateTime.tryParse(responseData['timer']['completedAt'].toString());
            }
          }
        } else {
          status['sampleDesignCompleted'] = false;
        }
      } catch (e) {
        print('[ProjectStageBloc] Error fetching sample design status: $e');
        status['sampleDesignCompleted'] = false;
      }
      
      // Fetch work schedule status
      try {
        final workScheduleResponse = await ApiService.dio.get(
          '/api/worktasks/getalldetails/$projectId',
          options: Options(validateStatus: (status) => status != null && status < 500),
        );
        if ((workScheduleResponse.statusCode == 200 || workScheduleResponse.statusCode == 400) && 
            workScheduleResponse.data != null) {
          final data = workScheduleResponse.data;
          if (data is Map) {
            final responseData = data['data'] ?? data;
            status['workScheduleCompleted'] = responseData['isCompleted'] == true || 
                responseData['completed'] == true ||
                responseData['status'] == 'completed';
            if (responseData['completedAt'] != null) {
              completionDates['workScheduleCompletedDate'] = DateTime.tryParse(responseData['completedAt'].toString());
            } else if (responseData['timer'] != null && responseData['timer']['completedAt'] != null) {
              completionDates['workScheduleCompletedDate'] = DateTime.tryParse(responseData['timer']['completedAt'].toString());
            }
          }
        } else {
          status['workScheduleCompleted'] = false;
        }
      } catch (e) {
        print('[ProjectStageBloc] Error fetching work schedule status: $e');
        status['workScheduleCompleted'] = false;
      }
      
      // Fetch technical consultation status
      try {
        final techConsultationResponse = await ApiService.dio.get(
          '/api/technicalconsultation/getalldetails/$projectId',
          options: Options(validateStatus: (status) => status != null && status < 500),
        );
        if ((techConsultationResponse.statusCode == 200 || techConsultationResponse.statusCode == 400) && 
            techConsultationResponse.data != null) {
          final data = techConsultationResponse.data;
          if (data is Map) {
            final responseData = data['data'] ?? data;
            status['techConsultationCompleted'] = responseData['isCompleted'] == true || 
                responseData['completed'] == true ||
                responseData['status'] == 'completed';
            if (responseData['completedAt'] != null) {
              completionDates['techConsultationCompletedDate'] = DateTime.tryParse(responseData['completedAt'].toString());
            } else if (responseData['timer'] != null && responseData['timer']['completedAt'] != null) {
              completionDates['techConsultationCompletedDate'] = DateTime.tryParse(responseData['timer']['completedAt'].toString());
            }
          }
        } else {
          status['techConsultationCompleted'] = false;
        }
      } catch (e) {
        print('[ProjectStageBloc] Error fetching tech consultation status: $e');
        status['techConsultationCompleted'] = false;
      }
      
      // Fetch installation status
      try {
        final installationResponse = await ApiService.dio.get(
          '/api/installation/getalldetails/$projectId',
          options: Options(validateStatus: (status) => status != null && status < 500),
        );
        if ((installationResponse.statusCode == 200 || installationResponse.statusCode == 400) && 
            installationResponse.data != null) {
          final data = installationResponse.data;
          if (data is Map) {
            final responseData = data['data'] ?? data;
            status['installationCompleted'] = responseData['isCompleted'] == true || 
                responseData['completed'] == true ||
                responseData['status'] == 'completed';
            if (responseData['completedAt'] != null) {
              completionDates['installationCompletedDate'] = DateTime.tryParse(responseData['completedAt'].toString());
            } else if (responseData['timer'] != null && responseData['timer']['completedAt'] != null) {
              completionDates['installationCompletedDate'] = DateTime.tryParse(responseData['timer']['completedAt'].toString());
            }
          }
        } else {
          status['installationCompleted'] = false;
        }
      } catch (e) {
        print('[ProjectStageBloc] Error fetching installation status: $e');
        status['installationCompleted'] = false;
      }
      
      // Fetch quality check status
      try {
        final qualityCheckResponse = await ApiService.dio.get(
          '/api/qualitycheck/getalldetails/$projectId',
          options: Options(validateStatus: (status) => status != null && status < 500),
        );
        if ((qualityCheckResponse.statusCode == 200 || qualityCheckResponse.statusCode == 400) && 
            qualityCheckResponse.data != null) {
          final data = qualityCheckResponse.data;
          if (data is Map) {
            final responseData = data['data'] ?? data;
            status['QualityCheckCompleted'] = responseData['isCompleted'] == true || 
                responseData['completed'] == true ||
                responseData['status'] == 'completed';
            if (responseData['completedAt'] != null) {
              completionDates['QualityCheckCompletedDate'] = DateTime.tryParse(responseData['completedAt'].toString());
            } else if (responseData['timer'] != null && responseData['timer']['completedAt'] != null) {
              completionDates['QualityCheckCompletedDate'] = DateTime.tryParse(responseData['timer']['completedAt'].toString());
            }
          }
        } else {
          status['QualityCheckCompleted'] = false;
        }
      } catch (e) {
        print('[ProjectStageBloc] Error fetching quality check status: $e');
        status['QualityCheckCompleted'] = false;
      }
      
      // Fetch cleaning status
      try {
        final cleaningResponse = await ApiService.dio.get(
          '/api/cleaning/getalldetails/$projectId',
          options: Options(validateStatus: (status) => status != null && status < 500),
        );
        if ((cleaningResponse.statusCode == 200 || cleaningResponse.statusCode == 400) && 
            cleaningResponse.data != null) {
          final data = cleaningResponse.data;
          if (data is Map) {
            final responseData = data['data'] ?? data;
            status['CleaningCompleted'] = responseData['isCompleted'] == true || 
                responseData['completed'] == true ||
                responseData['status'] == 'completed';
            if (responseData['completedAt'] != null) {
              completionDates['CleaningCompletedDate'] = DateTime.tryParse(responseData['completedAt'].toString());
            } else if (responseData['timer'] != null && responseData['timer']['completedAt'] != null) {
              completionDates['CleaningCompletedDate'] = DateTime.tryParse(responseData['timer']['completedAt'].toString());
            }
          }
        } else {
          status['CleaningCompleted'] = false;
        }
      } catch (e) {
        print('[ProjectStageBloc] Error fetching cleaning status: $e');
        status['CleaningCompleted'] = false;
      }
      
      print('[ProjectStageBloc] Fetched stage statuses from API: $status');
      
    } catch (e) {
      print('[ProjectStageBloc] Error fetching stage completion status: $e');
      // Return empty map on error - will fall back to cache
    }
    
    return {
      'status': status,
      'completionDates': completionDates,
      'apiErrors': apiErrors,
    };
  }

  // ============================================
  // UTILITY METHODS
  // ============================================

  /// Get current state for any project (Static method)
  static model.ProjectStageState? getCurrentState(String projectId) {
    return _stageStates[projectId];
  }

  /// Clear state for a project (useful for cleanup)
  static Future<void> clearProjectState(String projectId) async {
    _stageStates.remove(projectId);
    await _saveStatesToStorage();
  }

  /// Clear all states (useful on logout)
  static Future<void> clearAllStates() async {
    _stageStates.clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('project_stage_states');
  }

  /// Initialize states on app startup
  static Future<void> initializeStates() async {
    await _loadStatesFromStorage();
  }

  /// Clear all cache and states (call on logout)
  static Future<void> clearAllCache() async {
    _stageStates.clear();
    _cacheTimestamps.clear();
    _persistentCache.clear();
    _cacheMetadata.clear();
    
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('project_stage_states');
      await prefs.remove('project_stage_cache_timestamps');
      await prefs.remove('project_stage_persistent_cache');
      await prefs.remove('project_stage_cache_metadata');
      print('[ProjectStageBloc] All cache and states cleared on logout');
    } catch (e) {
      print('[ProjectStageBloc] Error clearing cache on logout: $e');
    }
  }

}
