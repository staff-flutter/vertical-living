// This file has been replaced by test_reset_functionality.dart
// Please use the new test file for comprehensive reset testing


import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/utils/reset_helper.dart';

void main() async {
  await ApiService.initialize();
  final String testProjectId = "69046b8b0e82f124bc726a0c";
  
  print("🔧 Quick Reset Test...\n");
  
  // Quick test using the new reset helper
  print("Testing Requirement Form Reset...");
  final reqSuccess = await ResetHelper.resetRequirementForm(testProjectId);
  print("Result: ${reqSuccess ? 'SUCCESS ✅' : 'FAILED ❌'}\n");
  
  print("Testing Site Measurement Reset...");
  final siteSuccess = await ResetHelper.resetSiteMeasurement(testProjectId);
  print("Result: ${siteSuccess ? 'SUCCESS ✅' : 'FAILED ❌'}\n");
  
  print("Quick test complete! Use test_reset_functionality.dart for detailed testing.");
}