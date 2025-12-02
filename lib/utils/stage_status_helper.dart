import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_state.dart';
import '../models/project_stage_state.dart' as model;

class StageStatusHelper {
  /// Check if a specific stage is completed for a project
  static bool isStageCompleted(String projectId, String stageName) {
    final state = ProjectStageBloc.getCurrentState(projectId);
    if (state == null) return false;
    
    switch (stageName.toLowerCase()) {
      case 'prerequisites':
        return state.prerequisitesCompleted;
      case 'clientrequirements':
        return state.clientRequirementsCompleted;
      case 'sitemeasurement':
        return state.siteMeasurementCompleted;
      case 'sampledesign':
        return state.sampleDesignCompleted;
      case 'workschedule':
        return state.workScheduleCompleted;
      case 'techconsultation':
        return state.techConsultationCompleted;
      case 'payment':
        return state.paymentCompleted;
      case 'modularunits':
        return state.modularUnitsCompleted;
      case 'orderingmaterial':
        return state.orderingMaterialCompleted;
      case 'materialarrival':
        return state.materialArrivalCompleted;
      default:
        return false;
    }
  }
  
  /// Get completion status for all stages
  static Map<String, bool> getAllStageStatus(String projectId) {
    final state = ProjectStageBloc.getCurrentState(projectId);
    if (state == null) {
      return {
        'prerequisites': false,
        'clientRequirements': false,
        'siteMeasurement': false,
        'sampleDesign': false,
        'workSchedule': false,
        'techConsultation': false,
        'payment': false,
        'modularUnits': false,
        'orderingMaterial': false,
        'materialArrival': false,
      };
    }
    
    return {
      'prerequisites': state.prerequisitesCompleted,
      'clientRequirements': state.clientRequirementsCompleted,
      'siteMeasurement': state.siteMeasurementCompleted,
      'sampleDesign': state.sampleDesignCompleted,
      'workSchedule': state.workScheduleCompleted,
      'techConsultation': state.techConsultationCompleted,
      'payment': state.paymentCompleted,
      'modularUnits': state.modularUnitsCompleted,
      'orderingMaterial': state.orderingMaterialCompleted,
      'materialArrival': state.materialArrivalCompleted,
    };
  }
}