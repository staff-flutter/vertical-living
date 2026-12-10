import 'package:dio/dio.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';

class ToolRoomService {
  static final Dio _dio = ApiService.dio;

  static Map<String, dynamic> _handleError(Object e) {
    if (e is DioException) {
      return e.response?.data ??
          {'ok': false, 'message': 'An unknown error occurred'};
    }
    return {'ok': false, 'message': e.toString()};
  }

  // 87: Create a new Tool Room
  static Future<Map<String, dynamic>> createToolRoom({
    required String toolRoomName,
    required String location,
    required String allowedIssueFrom,
    required String allowedIssueTo,
    required String inchargeUser,
    required String inchargeModel,
    required String organizationId,
    required String inchargeRole,
  }) async {
    try {
      final response = await _dio.post(
        '/api/toolroom/create',
        data: {
          'toolRoomName': toolRoomName,
          'location': location,
          'allowedIssueFrom': allowedIssueFrom,
          'allowedIssueTo': allowedIssueTo,
          'inchargeUser': inchargeUser,
          'inchargeModel': inchargeModel,
          'organizationId': organizationId,
        },
      );
      print('✅ ToolRoomService.createToolRoom - SUCCESS: ${response.data}');
      return response.data;
    } catch (e) {
      print('❌ ToolRoomService.createToolRoom - ERROR: $e');
      return _handleError(e);
    }
  }

  // 88: Update Tool Room details
  static Future<Map<String, dynamic>> updateToolRoom({
    required String id,
    String? toolRoomName,
    String? location,
    String? allowedIssueFrom,
    String? allowedIssueTo,
    String? inchargeUser,
    String? inchargeModel,
    String? inchargeRole,
    bool? isActive,
  }) async {
    print('🔧 ToolRoomService.updateToolRoom - START');
    print(
      '📝 Parameters: id=$id, toolRoomName=$toolRoomName, location=$location',
    );
    try {
      final data = <String, dynamic>{};
      if (toolRoomName != null) data['toolRoomName'] = toolRoomName;
      if (location != null) data['location'] = location;
      if (allowedIssueFrom != null) data['allowedIssueFrom'] = allowedIssueFrom;
      if (allowedIssueTo != null) data['allowedIssueTo'] = allowedIssueTo;
      if (inchargeUser != null) data['inchargeUser'] = inchargeUser;
      if (inchargeModel != null) data['inchargeModel'] = inchargeModel;
      if (inchargeRole != null) data['inchargeRole'] = inchargeRole;
      if (isActive != null) data['isActive'] = isActive;

      print('📝 Update data: $data');
      final response = await _dio.patch('/api/toolroom/update/$id', data: data);
      print('✅ ToolRoomService.updateToolRoom - SUCCESS: ${response.data}');
      return response.data;
    } catch (e) {
      print('❌ ToolRoomService.updateToolRoom - ERROR: $e');
      return _handleError(e);
    }
  }

  // 89: Get all Tool Rooms with pagination and filters
  static Future<Map<String, dynamic>> getAllToolRooms({
    int? page,
    int? limit,
    String? toolRoomName,
    String? location,
    bool? isActive,
    required String organizationId,
  }) async {
    print('🔧 ToolRoomService.getAllToolRooms - START');
    print(
      '📝 Parameters: organizationId=$organizationId, page=$page, limit=$limit',
    );
    try {
      final queryParams = <String, dynamic>{'organizationId': organizationId};
      if (page != null) queryParams['page'] = page;
      if (limit != null) queryParams['limit'] = limit;
      if (toolRoomName != null) queryParams['toolRoomName'] = toolRoomName;
      if (location != null) queryParams['location'] = location;
      if (isActive != null) queryParams['isActive'] = isActive;

      print('📝 Query params: $queryParams');
      final response = await _dio.get(
        '/api/toolroom/getall',
        queryParameters: queryParams,
      );
      print(
        '✅ ToolRoomService.getAllToolRooms - SUCCESS: Found ${response.data['data']?.length ?? 0} tool rooms',
      );
      return response.data;
    } catch (e) {
      print('❌ ToolRoomService.getAllToolRooms - ERROR: $e');
      return _handleError(e);
    }
  }

  // 90: Get single Tool Room details by ID
  static Future<Map<String, dynamic>> getToolRoom(String id) async {
    print('🔧 ToolRoomService.getToolRoom - START');
    print('📝 Parameters: id=$id');
    try {
      final response = await _dio.get('/api/toolroom/get/$id');
      print('✅ ToolRoomService.getToolRoom - SUCCESS: ${response.data}');
      return response.data;
    } catch (e) {
      print('❌ ToolRoomService.getToolRoom - ERROR: $e');
      return _handleError(e);
    }
  }

  // 91: Delete a Tool Room
  static Future<Map<String, dynamic>> deleteToolRoom(String id) async {
    print('🔧 ToolRoomService.deleteToolRoom - START');
    print('📝 Parameters: id=$id');
    try {
      final response = await _dio.delete('/api/toolroom/delete/$id');
      print('✅ ToolRoomService.deleteToolRoom - SUCCESS: ${response.data}');
      return response.data;
    } catch (e) {
      print('❌ ToolRoomService.deleteToolRoom - ERROR: $e');
      return _handleError(e);
    }
  }
}
