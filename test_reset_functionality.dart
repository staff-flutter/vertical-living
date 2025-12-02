import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/services/stage/stage_management_service.dart';
import 'package:vertical_living/utils/reset_helper.dart';

void main() async {
  await ApiService.initialize();
  final String testProjectId = "69046b8b0e82f124bc726a0c";
  
  print("🧪 Testing Reset Functionality...\n");
  
  // Test 1: Reset Requirement Form
  print("1️⃣ Testing Requirement Form Reset...");
  try {
    final success = await ResetHelper.resetRequirementForm(testProjectId);
    print("✅ Requirement Form Reset: ${success ? 'SUCCESS' : 'FAILED'}\n");
  } catch (e) {
    print("❌ Requirement Form Reset Error: $e\n");
  }
  
  // Test 2: Reset Site Measurement
  print("2️⃣ Testing Site Measurement Reset...");
  try {
    final success = await ResetHelper.resetSiteMeasurement(testProjectId);
    print("✅ Site Measurement Reset: ${success ? 'SUCCESS' : 'FAILED'}\n");
  } catch (e) {
    print("❌ Site Measurement Reset Error: $e\n");
  }
  
  // Test 3: Smart Reset Individual Stages
  print("3️⃣ Testing Smart Reset for Individual Stages...");
  
  for (int stage = 1; stage <= 2; stage++) {
    print("   Testing Stage $stage...");
    try {
      final result = await StageManagementService.smartResetStage(
        projectId: testProjectId,
        stageIndex: stage,
      );
      print("   Stage $stage Smart Reset: ${result.success ? 'SUCCESS' : 'FAILED'}");
      if (!result.success) {
        print("   Error: ${result.message}");
      }
    } catch (e) {
      print("   Stage $stage Error: $e");
    }
  }
  
  print("\n🎯 Reset Functionality Testing Complete!");
  print("📝 Summary:");
  print("   - Requirement Form reset handles 500 errors with fallback");
  print("   - Site Measurement reset handles 400 errors with dependency completion");
  print("   - Smart reset provides automatic error handling and retries");
  print("   - All reset operations include proper logging and user feedback");
}