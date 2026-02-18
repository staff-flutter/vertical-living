import 'dart:convert';
import 'dart:io';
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
    File? resumeFile,
    File? aadharFile,
    File? panFile,
    File? passportFile,
    List<File>? educationFiles,
    List<File>? experienceFiles,
  }) async {

    try {
      final requestData = {
        'organizationId': organizationId,
        'empId': null,
        'employeeModel': null,
        'empRole': 'organization_staff',
        'personalInfo': {
          'empName': empName.trim(),
          'dateOfBirth': dateOfBirth?.toIso8601String() ?? DateTime.now().subtract(const Duration(days: 365 * 25)).toIso8601String(),
          'email': email.trim().toLowerCase(),
          'phoneNo': phoneNo.trim(),
          'gender': gender.toLowerCase(),
          'maritalStatus': maritalStatus.toLowerCase(),
          'address': {
            'street': 'Default Street',
            'city': '',
            'state': '',
            'pincode': pincode.trim(),
            'country': 'India',
          },
          'emergencyContact': {
            'name': '',
            'relationship': '',
            'phone': '',
          }
        },
        'employment': {
          'joinDate': joinDate?.toIso8601String() ?? DateTime.now().toIso8601String(),
          'designation': designation.trim(),
          'department': department,
          'employmentType': employmentType.toLowerCase().replaceAll(' ', '_'),
          'salary': {
            'basic': basicSalary,
            'hra': hra,
            'allowances': allowances,
            'total': basicSalary + hra + allowances,
          },
          'workLocation': workLocation.trim(),
        },
        'documents': [],
        'status': 'active',
      };

      // Create FormData as expected by server
      final Map<String, dynamic> formDataMap = {
        'employeeData': jsonEncode(requestData),
      };
      
      // Add document files if provided
      if (resumeFile != null) {
        formDataMap['resume'] = await MultipartFile.fromFile(resumeFile.path);
      }
      if (aadharFile != null) {
        formDataMap['aadhar'] = await MultipartFile.fromFile(aadharFile.path);
      }
      if (panFile != null) {
        formDataMap['pan'] = await MultipartFile.fromFile(panFile.path);
      }
      if (passportFile != null) {
        formDataMap['passport'] = await MultipartFile.fromFile(passportFile.path);
      }
      if (educationFiles != null && educationFiles.isNotEmpty) {
        for (int i = 0; i < educationFiles.length; i++) {
          formDataMap['education[$i]'] = await MultipartFile.fromFile(educationFiles[i].path);
        }
      }
      if (experienceFiles != null && experienceFiles.isNotEmpty) {
        for (int i = 0; i < experienceFiles.length; i++) {
          formDataMap['experience[$i]'] = await MultipartFile.fromFile(experienceFiles[i].path);
        }
      }
      
      final formData = FormData.fromMap(formDataMap);
      
      final response = await ApiService.dio.post(
        '/api/department/hr/createemployee',
        data: formData,
        options: Options(
          validateStatus: (status) => true, // Accept all status codes
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return ApiResponse(
          success: true,
          message: response.data?['message'] ?? 'Employee created successfully',
          data: response.data?['data'],
          statusCode: response.statusCode ?? 0,
        );
      } else {
        return ApiResponse(
          success: false,
          message: response.data?['message'] ?? 'Failed to create employee',
          data: response.data,
          statusCode: response.statusCode ?? 0,
        );
      }
    } catch (e) {
      if (e is DioException) {
        String errorMessage = 'Failed to create employee';
        if (e.response?.data != null) {
          if (e.response!.data is Map) {
            errorMessage = e.response!.data['message'] ?? errorMessage;
          } else if (e.response!.data is String) {
            errorMessage = e.response!.data;
          }
        } else if (e.message != null) {
          errorMessage = e.message!;
        }

        return ApiResponse(
          success: false,
          message: errorMessage,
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

  /// Get a single employee by ID
  static Future<ApiResponse> getSingleEmployee(String empId) async {
    try {
      final response = await ApiService.dio.get(
        '/api/department/hr/getsingle/$empId',
        options: Options(validateStatus: (status) => true),
      );

      return ApiResponse(
        success: response.statusCode == 200 && response.data['ok'] == true,
        message: response.data['message'] ?? 'Employee retrieved successfully',
        data: response.data['data'],
        statusCode: response.statusCode ?? 0,
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'Failed to get employee: $e',
        statusCode: 0,
      );
    }
  }

  /// Update employee data
  static Future<ApiResponse> updateEmployee(String empId, Map<String, dynamic> updateData) async {
    try {
      final response = await ApiService.dio.put(
        '/api/department/hr/update/$empId',
        data: updateData,
        options: Options(
          headers: {'Content-Type': 'application/json'},
          validateStatus: (status) => true,
        ),
      );

      return ApiResponse(
        success: response.statusCode == 200 && response.data['ok'] == true,
        message: response.data['message'] ?? 'Employee updated successfully',
        data: response.data['data'],
        statusCode: response.statusCode ?? 0,
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'Failed to update employee: $e',
        statusCode: 0,
      );
    }
  }

  /// Delete an employee
  static Future<ApiResponse> deleteEmployee(String empId) async {
    try {
      final response = await ApiService.dio.delete(
        '/api/department/hr/deleteemployee/$empId',
        options: Options(validateStatus: (status) => true),
      );

      return ApiResponse(
        success: response.statusCode == 200 && response.data['ok'] == true,
        message: response.data['message'] ?? 'Employee deleted successfully',
        data: response.data,
        statusCode: response.statusCode ?? 0,
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'Failed to delete employee: $e',
        statusCode: 0,
      );
    }
  }

  /// Upload a document for an employee
  static Future<ApiResponse> uploadDocument(String empId, File file, String type) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(file.path),
        'type': type,
      });

      final response = await ApiService.dio.post(
        '/api/department/hr/$empId/uploaddocument',
        data: formData,
        options: Options(validateStatus: (status) => true),
      );

      return ApiResponse(
        success: response.statusCode == 200 && response.data['ok'] == true,
        message: response.data['message'] ?? 'Document uploaded successfully',
        data: response.data['data'],
        statusCode: response.statusCode ?? 0,
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'Failed to upload document: $e',
        statusCode: 0,
      );
    }
  }

  /// Delete a specific employee document
  static Future<ApiResponse> deleteDocument(String empId, String docId) async {
    try {
      final response = await ApiService.dio.delete(
        '/api/department/hr/$empId/deletedocument/$docId',
        options: Options(validateStatus: (status) => true),
      );

      return ApiResponse(
        success: response.statusCode == 200 && response.data['ok'] == true,
        message: response.data['message'] ?? 'Document deleted successfully',
        data: response.data['data'],
        statusCode: response.statusCode ?? 0,
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'Failed to delete document: $e',
        statusCode: 0,
      );
    }
  }
}