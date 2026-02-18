import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_state.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_event.dart';
import 'toast_helper.dart';

class StageCompletionHelper {
  /// Check if a stage is already completed and show toast if it is
  static bool checkAndShowIfCompleted(BuildContext context, int stageIndex, {VoidCallback? onNavigateNext}) {
    // Always allow stage completion and navigation since each stage manages its own APIs
    return false;
  }

  /// Build a completion button with proper state management
  static Widget buildCompletionButton({
    required BuildContext context,
    required int stageIndex,
    required bool canAccess,
    required VoidCallback onPressed,
    required double height,
    required double fontSize,
    required double iconSize,
    String? customText,
    bool isLoading = false,
  }) {
    return BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
      builder: (context, state) {
        bool isCompleted = false;
        if (state is ProjectStageLoaded) {
          isCompleted = _isStageCompleted(state.stageState, stageIndex);
        }
        
        return SizedBox(
          width: double.infinity,
          height: height,
          child: ElevatedButton.icon(
            onPressed: isLoading ? null : (canAccess ? onPressed : null),
            style: ElevatedButton.styleFrom(
              backgroundColor: isCompleted
                  ? const Color(0xFF059669)
                  : isLoading
                      ? const Color(0xFFD1D5DB)
                      : canAccess
                          ? const Color(0xFF10B981)
                          : const Color(0xFFD1D5DB),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 0,
            ),
            icon: isLoading
                ? SizedBox(
                    width: iconSize * 0.9,
                    height: iconSize * 0.9,
                    child: const CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Icon(
                    isCompleted ? Icons.check_circle : Icons.check_circle_outline,
                    size: iconSize,
                  ),
            label: Text(
              isLoading
                  ? 'Marking…'
                  : isCompleted
                      ? 'Completed ✓'
                      : customText ?? 'Mark as Complete',
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        );
      },
    );
  }

  static bool _isStageCompleted(dynamic stageState, int stageIndex) {
    switch (stageIndex) {
      case 0: return stageState.prerequisitesCompleted ?? false;
      case 1: return stageState.clientRequirementsCompleted ?? false;
      case 2: return stageState.siteMeasurementCompleted ?? false;
      case 3: return stageState.sampleDesignCompleted ?? false;
      case 4: return stageState.workScheduleCompleted ?? false;
      case 5: return stageState.techConsultationCompleted ?? false;
      case 6: return stageState.paymentCompleted ?? false;
      case 7: return stageState.modularUnitsCompleted ?? false;
      case 8: return stageState.orderingMaterialCompleted ?? false;
      case 9: return stageState.materialArrivalCompleted ?? false;
      default: return false;
    }
  }

  static String _getStageName(int stageIndex) {
    switch (stageIndex) {
      case 0: return 'Prerequisites';
      case 1: return 'Client Requirements';
      case 2: return 'Site Measurement';
      case 3: return 'Sample Design';
      case 4: return 'Work Schedule';
      case 5: return 'Technical Consultation';
      case 6: return 'Payment';
      case 7: return 'Modular Units';
      case 8: return 'Ordering Material';
      case 9: return 'Material Arrival';
      default: return 'Stage';
    }
  }
}