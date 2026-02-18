// lib/services/mock_api_service.dart
import 'api_service_auth.dart';
class MockApiService {
  Future<ApiResponse<Map<String, dynamic>>> loginOwner({
    required String email,
    required String password,
  }) async {
    await Future.delayed(Duration(seconds: 1)); // Simulate network delay
    return ApiResponse(
      success: true,
      statusCode: 200,
      message: 'Login successful',
      data: {'userId': '123', 'email': email},
    );
  }

  Future<ApiResponse<List<dynamic>>> getOrganizations() async {
    await Future.delayed(Duration(seconds: 1));
    return ApiResponse(
      success: true,
      statusCode: 200,
      message: 'Success',
      data: [
        {
          'id': '1',
          'name': 'Test Organization',
          'type': 'Company',
          'phoneNumber': '1234567890',
          'address': '123 Test Street',
          'logoUrl': null,
        }
      ],
    );
  }
}
