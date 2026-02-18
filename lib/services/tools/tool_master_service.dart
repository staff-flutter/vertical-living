import 'package:dio/dio.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';

class ToolMasterService {
  static final Dio _dio = ApiService.dio;

  static Map<String, dynamic> _handleError(Object e) {
    if (e is DioException) {
      return e.response?.data ?? {'ok': false, 'message': 'An unknown error occurred'};
    }
    return {'ok': false, 'message': e.toString()};
  }

  // 92: Create a new Tool with images
  static Future<Map<String, dynamic>> createTool({
    required String organizationId,
    required String toolName,
    required String toolCategory,
    String? brand,
    String? modelNumber,
    String? purchaseDate,
    double? purchaseValue,
    String? toolRoomId,
    String? remarks,
    List<String>? filePaths,
  }) async {
    print('🔨 ToolMasterService.createTool - START');
    print('📝 Parameters: organizationId=$organizationId, toolName=$toolName, toolCategory=$toolCategory');
    try {
      FormData formData = FormData.fromMap({
        'organizationId': organizationId,
        'toolName': toolName,
        'toolCategory': toolCategory,
        if (brand != null) 'brand': brand,
        if (modelNumber != null) 'modelNumber': modelNumber,
        if (purchaseDate != null) 'purchaseDate': purchaseDate,
        if (purchaseValue != null) 'purchaseValue': purchaseValue,
        if (toolRoomId != null) 'toolRoomId': toolRoomId,
        if (remarks != null) 'remarks': remarks,
      });

      if (filePaths != null && filePaths.isNotEmpty) {
        print('📝 Adding ${filePaths.length} files to form data');
        for (int i = 0; i < filePaths.length; i++) {
          formData.files.add(MapEntry(
            'files',
            await MultipartFile.fromFile(filePaths[i]),
          ));
        }
      }

      final response = await _dio.post('/api/toolmaster/create', data: formData);
      print('✅ ToolMasterService.createTool - SUCCESS: ${response.data}');
      return response.data;
    } catch (e) {
      print('❌ ToolMasterService.createTool - ERROR: $e');
      return _handleError(e);
    }
  }

  // 93: Update Tool details (content only)
  static Future<Map<String, dynamic>> updateToolContent({
    required String id,
    String? toolName,
    String? toolCategory,
    String? brand,
    String? modelNumber,
    String? purchaseDate,
    double? purchaseValue,
    String? toolRoomId,
    String? remarks,
    String? conditionStatus,
  }) async {
    try {
      final data = <String, dynamic>{};
      if (toolName != null) data['toolName'] = toolName;
      if (toolCategory != null) data['toolCategory'] = toolCategory;
      if (brand != null) data['brand'] = brand;
      if (modelNumber != null) data['modelNumber'] = modelNumber;
      if (purchaseDate != null) data['purchaseDate'] = purchaseDate;
      if (purchaseValue != null) data['purchaseValue'] = purchaseValue;
      if (toolRoomId != null) data['toolRoomId'] = toolRoomId;
      if (remarks != null) data['remarks'] = remarks;
      if (conditionStatus != null) data['conditionStatus'] = conditionStatus;

      final response = await _dio.patch('/api/toolmaster/updatecontent/$id', data: data);
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // 94: Add / update Tool images
  static Future<Map<String, dynamic>> updateToolImages({
    required String id,
    required List<String> filePaths,
  }) async {
    try {
      FormData formData = FormData();
      
      for (int i = 0; i < filePaths.length; i++) {
        formData.files.add(MapEntry(
          'files',
          await MultipartFile.fromFile(filePaths[i]),
        ));
      }

      final response = await _dio.patch('/api/toolmaster/updateimages/$id', data: formData);
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // 95: Get all Tools with pagination & filters
  static Future<Map<String, dynamic>> getAllTools({
    required String organizationId,
    int? page,
    int? limit,
    String? toolName,
    String? toolCategory,
    double? minPrice,
    double? maxPrice,
  }) async {
    print('🔨 ToolMasterService.getAllTools - START');
    print('📝 Parameters: organizationId=$organizationId, page=$page, limit=$limit');
    try {
      final queryParams = <String, dynamic>{'organizationId': organizationId};
      if (page != null) queryParams['page'] = page;
      if (limit != null) queryParams['limit'] = limit;
      if (toolName != null) queryParams['toolName'] = toolName;
      if (toolCategory != null) queryParams['toolCategory'] = toolCategory;
      if (minPrice != null) queryParams['minPrice'] = minPrice;
      if (maxPrice != null) queryParams['maxPrice'] = maxPrice;

      print('📝 Query params: $queryParams');
      final response = await _dio.get('/api/toolmaster/getall', queryParameters: queryParams);
      print('✅ ToolMasterService.getAllTools - SUCCESS: Found ${response.data['data']?.length ?? 0} tools');
      return response.data;
    } catch (e) {
      print('❌ ToolMasterService.getAllTools - ERROR: $e');
      return _handleError(e);
    }
  }

  // 96: Get single Tool details by ID
  static Future<Map<String, dynamic>> getTool(String id) async {
    try {
      final response = await _dio.get('/api/toolmaster/get/$id');
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // 97: Delete a Tool
  static Future<Map<String, dynamic>> deleteTool(String id) async {
    try {
      final response = await _dio.delete('/api/toolmaster/delete/$id');
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // Get Tool History
  static Future<Map<String, dynamic>> getToolHistory({
    required String toolId,
    required String organizationId,
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final queryParams = {
        'organizationId': organizationId,
        'page': page,
        'limit': limit,
      };
      
      final response = await _dio.get(
        '/api/tool/history/$toolId',
        queryParameters: queryParams,
      );
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // Get All Tool Rooms
  static Future<Map<String, dynamic>> getAllToolRooms({
    required String organizationId,
  }) async {
    try {
      final response = await _dio.get(
        '/api/toolroom/getall',
        queryParameters: {'organizationId': organizationId},
      );
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }
}