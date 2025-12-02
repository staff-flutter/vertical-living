import 'package:dio/dio.dart';

import '../core/api_service_auth.dart';


class EmployeeService {
  /// Creates a new employee
  static Future<ApiResponse> createEmployee({
    required String organizationId,
    required String empName,
    required String email,
    required String phoneNo,
    required String gender,
    required String maritalStatus,
    required String pincode,
    required String designation,
    required String department,
    required String employmentType,
    required double basicSalary,
    required double hra,
    required double allowances,
    required String workLocation,
    DateTime? dateOfBirth,
    DateTime? joinDate,
  }) async {
    print('🚀 EmployeeService.createEmployee called');
    print('📋 Input Parameters:');
    print('  - organizationId: "$organizationId"');
    print('  - empName: "$empName"');
    print('  - email: "$email"');
    print('  - phoneNo: "$phoneNo"');
    print('  - gender: "$gender"');
    print('  - maritalStatus: "$maritalStatus"');
    print('  - pincode: "$pincode"');
    print('  - designation: "$designation"');
    print('  - department: "$department"');
    print('  - employmentType: "$employmentType"');
    print('  - basicSalary: $basicSalary');
    print('  - hra: $hra');
    print('  - allowances: $allowances');
    print('  - workLocation: "$workLocation"');
    print('  - dateOfBirth: $dateOfBirth');
    print('  - joinDate: $joinDate');
    
    try {
      final requestData = {
        'organizationId': organizationId,
        'empRole': 'organization_staff',
        'personalInfo': {
          'empName': empName,
          'dateOfBirth': dateOfBirth?.toIso8601String() ?? DateTime.now().subtract(const Duration(days: 365 * 25)).toIso8601String(),
          'email': email,
          'phoneNo': phoneNo,
          'gender': gender,
          'maritalStatus': maritalStatus,
          'address': {
            'street': 'Default Street',
            'city': 'Default City',
            'state': 'Default State',
            'pincode': pincode,
            'country': 'India',
          },
          'emergencyContact': {
            'name': 'Emergency Contact',
            'relationship': 'Family',
            'phone': phoneNo,
          }
        },
        'employment': {
          'joinDate': joinDate?.toIso8601String() ?? DateTime.now().toIso8601String(),
          'designation': designation,
          'department': department,
          'employmentType': employmentType,
          'salary': {
            'basic': basicSalary,
            'hra': hra,
            'allowances': allowances,
            'total': basicSalary + hra + allowances,
          },
          'workLocation': workLocation.isEmpty ? 'Default Office' : workLocation,
        },
        'status': 'active',
      };

      print('📦 Request Data: $requestData');
      print('🌐 Making POST request to: /api/department/hr/createemployee');

      final response = await ApiService.dio.post(
        '/api/department/hr/createemployee',
        data: requestData,
        options: Options(
          headers: {'Content-Type': 'application/json'},
          validateStatus: (status) => status! < 500,
        ),
      );

      print('📡 Raw API Response:');
      print('  - Status Code: ${response.statusCode}');
      print('  - Response Data: ${response.data}');
      print('  - Response Headers: ${response.headers}');

      return ApiResponse(
        success: response.statusCode == 200 || response.statusCode == 201,
        message: response.data?['message'] ?? (response.statusCode == 200 || response.statusCode == 201 ? 'Employee created successfully' : 'Failed to create employee'),
        data: response.data?['data'],
        statusCode: response.statusCode ?? 0,
      );
      
      // print('📤 Processed API Response:');
      // print('  - Success: ${apiResponse.success}');
      // print('  - Message: ${apiResponse.message}');
      //
      // return apiResponse;
    } catch (e) {
      print('💥 Exception in EmployeeService.createEmployee: $e');
      
      if (e is DioException) {
        print('📡 DioException Details:');
        print('  - Type: ${e.type}');
        print('  - Status Code: ${e.response?.statusCode}');
        print('  - Response Data: ${e.response?.data}');
        print('  - Error Message: ${e.message}');
        
        return ApiResponse(
          success: false,
          message: e.response?.data?['message'] ?? e.message ?? 'Failed to create employee',
          statusCode: e.response?.statusCode ?? 0,
        );
      }
      
      return ApiResponse(
        success: false,
        message: 'Failed to create employee: $e', 
        statusCode: 0,
      );
    }
  }

  /// Gets all employees for an organization
  static Future<ApiResponse> getAllEmployees({
    required String organizationId,
    int page = 1,
    int limit = 10,
    String? department,
  }) async {
    try {
      final queryParams = {
        'organizationId': organizationId,
        'page': page,
        'limit': limit,
      };
      
      if (department != null && department != 'All Department') {
        queryParams['department'] = department;
      }

      final response = await ApiService.dio.get(
        '/api/department/hr/getallemployee',
        queryParameters: queryParams,
      );

      return ApiResponse(
        success: response.statusCode! >= 200 && response.statusCode! < 300,
        message: 'Employees retrieved successfully',
        data: response.data,
          statusCode:response.statusCode!
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'Failed to get employees: $e', statusCode: 401,
      );
    }
  }
}