class StageCompletionHelper {
  static bool canAccessStage(int stageIndex, List<bool> completionStatus) {
    if (stageIndex == 0) return true; // First stage is always accessible
    
    // Check if previous stage is completed
    return stageIndex > 0 && completionStatus[stageIndex - 1];
  }
  
  static String getStageStatusText(bool isCompleted) {
    return isCompleted ? 'Completed' : 'Pending';
  }
  
  static double calculateProgress(List<bool> completionStatus) {
    if (completionStatus.isEmpty) return 0.0;
    
    int completedCount = completionStatus.where((status) => status).length;
    return completedCount / completionStatus.length;
  }
}