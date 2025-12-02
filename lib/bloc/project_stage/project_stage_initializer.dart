import 'project_stage_bloc.dart';

class ProjectStageInitializer {
  static bool _initialized = false;
  
  /// Initialize project stage states on app startup
  static Future<void> initialize() async {
    if (!_initialized) {
      await ProjectStageBloc.initializeStates();
      _initialized = true;
    }
  }
  
  /// Reset initialization flag (useful for testing)
  static void reset() {
    _initialized = false;
  }
}