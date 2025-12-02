import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_state.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_event.dart';
import 'package:vertical_living/utils/responsive_helper.dart';

class ProjectProgressBar extends StatelessWidget {
  final String projectId;
  final bool showLabels;
  final bool showPercentage;

  const ProjectProgressBar({
    Key? key,
    required this.projectId,
    this.showLabels = true,
    this.showPercentage = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    
    return BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
      builder: (context, state) {
        if (state is! ProjectStageLoaded) {
          return Container(
            height: responsive.getSpacing(60),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final stageState = state.stageState;
        final completedStages = _getCompletedStages(stageState);
        final totalStages = 10;
        final progress = completedStages / totalStages;
        final percentage = (progress * 100).round();

        return Container(
          padding: EdgeInsets.all(responsive.getSpacing(16)),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE5E7EB)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (showLabels) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Project Progress',
                      style: TextStyle(
                        fontSize: responsive.getFontSize(16),
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1F2937),
                      ),
                    ),
                    if (showPercentage)
                      Text(
                        '$percentage%',
                        style: TextStyle(
                          fontSize: responsive.getFontSize(16),
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF2563EB),
                        ),
                      ),
                  ],
                ),
                SizedBox(height: responsive.getSpacing(12)),
              ],
              
              // Progress Bar
              Container(
                height: responsive.getSpacing(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFE5E7EB),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: progress,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFF10B981),
                          const Color(0xFF059669),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
              

            ],
          ),
        );
      },
    );
  }

  int _getCompletedStages(dynamic stageState) {
    int completed = 0;
    
    if (stageState.prerequisitesCompleted == true) completed++;
    if (stageState.clientRequirementsCompleted == true) completed++;
    if (stageState.siteMeasurementCompleted == true) completed++;
    if (stageState.sampleDesignCompleted == true) completed++;
    if (stageState.workScheduleCompleted == true) completed++;
    if (stageState.techConsultationCompleted == true) completed++;
    if (stageState.paymentCompleted == true) completed++;
    if (stageState.modularUnitsCompleted == true) completed++;
    if (stageState.orderingMaterialCompleted == true) completed++;
    if (stageState.materialArrivalCompleted == true) completed++;
    
    return completed;
  }
}

class CompactProgressBar extends StatelessWidget {
  final int completionPercentage; // 0–100 from API

  const CompactProgressBar({
    Key? key,
    required this.completionPercentage, required String project,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    final p = completionPercentage.clamp(0, 100);
    final progress = p / 100.0;

    return Row(
      children: [
        Expanded(
          child: Container(
            height: responsive.getSpacing(8),
            decoration: BoxDecoration(
              color: const Color(0xFFE5E7EB),
              borderRadius: BorderRadius.circular(4),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: progress,
              child: Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF10B981), Color(0xFF059669)],
                  ),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
        ),
        SizedBox(width: responsive.getSpacing(8)),
        Text(
          '$p%',
          style: TextStyle(
            fontSize: responsive.getFontSize(12),
            fontWeight: FontWeight.w600,
            color: const Color(0xFF2563EB),
          ),
        ),
      ],
    );
  }

}