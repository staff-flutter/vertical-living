import 'package:flutter/material.dart';
import 'package:vertical_living/services/project/requirement_form_service.dart';
import 'package:vertical_living/services/stage/stage_management_service.dart';

import 'package:vertical_living/services/site_measurement_service.dart';
import 'toast_helper.dart';

class ResetHelper {
  /// Reset requirement form with fallback strategies
  static Future<bool> resetRequirementForm(String projectId) async {
    try {
      ToastHelper.showInfo('Resetting Requirement Form...');
      
      var result = await StageManagementService.smartResetStage(
        projectId: projectId,
        stageIndex: 1,
      );
      
      if (result.success) {
        ToastHelper.showSuccess('Requirement Form reset successfully');
        return true;
      }
      
      if (result.statusCode == 500) {
        ToastHelper.showInfo('Trying alternative reset method...');
        result = await RequirementFormService.deleteRequirementForm(
          projectId: projectId,
        );
        
        if (result.success) {
          ToastHelper.showSuccess('Requirement Form cleared successfully');
          return true;
        }
      }
      
      ToastHelper.showError('Failed to reset: ${result.message}');
      return false;
      
    } catch (e) {
      ToastHelper.showError('Reset error: ${e.toString()}');
      return false;
    }
  }
  
  /// Reset site measurement with dependency handling
  static Future<bool> resetSiteMeasurement(String projectId) async {
    try {
      ToastHelper.showInfo('Resetting Site Measurement...');
      
      // First delete site measurement data
      final deleteResult = await SiteMeasurementService.deleteSiteMeasurementData(
        projectId: projectId,
      );
      
      if (!deleteResult.success) {
        print('⚠️ Delete site measurement data failed: ${deleteResult.message}');
      }
      
      // Then call reset stage API
      var result = await StageManagementService.smartResetStage(
        projectId: projectId,
        stageIndex: 2,
      );
      
      if (result.success) {
        ToastHelper.showSuccess('Site Measurement reset successfully');
        return true;
      }
      
      ToastHelper.showError('Failed to reset: ${result.message}');
      return false;
      
    } catch (e) {
      ToastHelper.showError('Reset error: ${e.toString()}');
      return false;
    }
  }
  
  /// Show confirmation dialog before reset
  static Future<bool> showResetConfirmation(
    BuildContext context,
    String stageName,
  ) async {
    return await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Reset $stageName'),
        content: Text(
          'Are you sure you want to reset the $stageName stage? This will clear all data for this stage.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Reset', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    ) ?? false;
  }
  
  /// Reset with confirmation dialog
  static Future<bool> resetWithConfirmation(
    BuildContext context,
    String projectId,
    int stageIndex,
    String stageName,
  ) async {
    final confirmed = await showResetConfirmation(context, stageName);
    if (!confirmed) return false;
    
    switch (stageIndex) {
      case 1:
        return await resetRequirementForm(projectId);
      case 2:
        return await resetSiteMeasurement(projectId);
      case 3:
        return await resetSampleDesign(projectId);
      default:
        ToastHelper.showError('Reset not implemented for stage $stageIndex');
        return false;
    }
  }
  
  /// Reset sample design stage
  static Future<bool> resetSampleDesign(String projectId) async {
    try {
      ToastHelper.showInfo('Resetting Sample Design...');
      
      var result = await StageManagementService.smartResetStage(
        projectId: projectId,
        stageIndex: 3,
      );
      
      if (result.success) {
        ToastHelper.showSuccess('Sample Design reset successfully');
        return true;
      }
      
      ToastHelper.showError('Failed to reset: ${result.message}');
      return false;
      
    } catch (e) {
      ToastHelper.showError('Reset error: ${e.toString()}');
      return false;
    }
  }
}