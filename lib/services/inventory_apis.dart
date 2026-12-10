import 'package:dio/dio.dart';
import '../../services/core/api_service_auth.dart';

// ---------------------------------------------------------------------------
// Response wrapper
// ---------------------------------------------------------------------------
class InventoryResponse {
  final bool success;
  final String message;
  final dynamic data;
  final int? statusCode;

  const InventoryResponse({
    required this.success,
    required this.message,
    this.data,
    this.statusCode,
  });
}

// ---------------------------------------------------------------------------
// Models
// ---------------------------------------------------------------------------

class InventorySubItem {
  final String id;
  final String itemName;
  final String unit;
  final num totalQuantity;
  final num remainingQuantity;
  final String? note;
  final String? createdAt;
  final String? updatedAt;

  const InventorySubItem({
    required this.id,
    required this.itemName,
    required this.unit,
    required this.totalQuantity,
    required this.remainingQuantity,
    this.note,
    this.createdAt,
    this.updatedAt,
  });

  factory InventorySubItem.fromMap(Map<String, dynamic> map) {
    return InventorySubItem(
      id: map['_id']?.toString() ?? '',
      itemName: map['itemName']?.toString() ?? map['name']?.toString() ?? '',
      unit: map['unit']?.toString() ?? '',
      totalQuantity:
          (map['totalQuantity'] ?? map['quantity'] ?? map['total'] ?? 0) as num,
      remainingQuantity:
          (map['remainingQuantity'] ?? map['remaining'] ?? 0) as num,
      note: map['note']?.toString(),
      createdAt: map['createdAt']?.toString(),
      updatedAt: map['updatedAt']?.toString(),
    );
  }
}

class RecycleMaterialSubItem {
  final String id;
  final String itemName;
  final String unit;
  final num remainingQuantity;
  final String? performedBy;
  final String? lastUpdatedBy;
  final String? lastUpdatedAt;

  const RecycleMaterialSubItem({
    required this.id,
    required this.itemName,
    required this.unit,
    required this.remainingQuantity,
    this.performedBy,
    this.lastUpdatedBy,
    this.lastUpdatedAt,
  });

  factory RecycleMaterialSubItem.fromMap(Map<String, dynamic> map) {
    final performedByMap = map['performedBy'] as Map<String, dynamic>?;
    final lastUpdatedByMap = map['lastUpdatedBy'] as Map<String, dynamic>?;
    return RecycleMaterialSubItem(
      id: map['_id']?.toString() ?? '',
      itemName: map['itemName']?.toString() ?? '',
      unit: map['unit']?.toString() ?? '',
      remainingQuantity: (map['remainingQuantity'] ?? 0) as num,
      performedBy: performedByMap?['name']?.toString(),
      lastUpdatedBy: lastUpdatedByMap?['name']?.toString(),
      lastUpdatedAt: map['lastUpdatedAt']?.toString(),
    );
  }
}

class GlobalRecycleMaterial {
  final String name;
  final num totalRemaining;
  final String unit;
  final int projectCount;

  const GlobalRecycleMaterial({
    required this.name,
    required this.totalRemaining,
    required this.unit,
    required this.projectCount,
  });

  factory GlobalRecycleMaterial.fromMap(Map<String, dynamic> map) {
    return GlobalRecycleMaterial(
      name: map['name']?.toString() ?? '',
      totalRemaining: (map['totalRemaining'] ?? 0) as num,
      unit: map['unit']?.toString() ?? '',
      projectCount: (map['projectCount'] ?? 0) as int,
    );
  }
}

// ---------------------------------------------------------------------------
// Service
// ---------------------------------------------------------------------------

class InventoryService {
  static Dio get _dio => ApiService.dio;

  // ── Helpers ────────────────────────────────────────────────────────────────

  static InventoryResponse _ok(Response res) {
    final body = res.data;

    // If response is a Map
    if (body is Map<String, dynamic>) {
      return InventoryResponse(
        success: body['ok'] == true,
        message: body['message']?.toString() ?? 'Success',
        data: body['data'] ?? body,
        statusCode: res.statusCode,
      );
    }

    // If response is a List directly
    if (body is List) {
      return InventoryResponse(
        success: true,
        message: 'Success',
        data: body,
        statusCode: res.statusCode,
      );
    }

    return InventoryResponse(
      success: true,
      message: 'Success',
      data: body,
      statusCode: res.statusCode,
    );
  }

  static InventoryResponse _err(dynamic e) {
    if (e is DioException) {
      final rawData = e.response?.data;
      String message = 'Request failed';
      if (rawData is Map<String, dynamic>) {
        message = rawData['message']?.toString() ?? message;
      } else if (rawData is String && rawData.isNotEmpty) {
        message = rawData;
      }
      print('❌ API ERROR ${e.response?.statusCode}: $message');
      print('❌ URL: ${e.requestOptions.uri}');
      return InventoryResponse(
        success: false,
        message: message,
        statusCode: e.response?.statusCode,
      );
    }
    return InventoryResponse(success: false, message: e.toString());
  }

  // ==========================================================================
  // API 1 — CREATE inventory sub-item
  // POST /api/inventory/create/:projectId
  // BODY : itemName, unit, totalQuantity, note (optional)
  // ==========================================================================
  static Future<InventoryResponse> createSubItem({
    required String projectId,
    required String itemName,
    required String unit,
    required num totalQuantity,
    String? note,
  }) async {
    try {
      final res = await _dio.post(
        '/api/inventory/create/$projectId',
        data: {
          'itemName': itemName,
          'unit': unit,
          'totalQuantity': totalQuantity,
          if (note != null && note.isNotEmpty) 'note': note,
        },
      );
      print('✅ createSubItem: ${res.statusCode}');
      return _ok(res);
    } catch (e) {
      return _err(e);
    }
  }

  // ==========================================================================
  // API 2 — UPDATE inventory sub-item
  // PUT /api/inventory/update/:projectId/:subItemId
  // BODY : itemName, unit, totalQuantity, note (optional)
  // ==========================================================================
  static Future<InventoryResponse> updateSubItem({
    required String projectId,
    required String subItemId,
    required String itemName,
    required String unit,
    required num totalQuantity,
    String? note,
  }) async {
    try {
      final res = await _dio.put(
        '/api/inventory/update/$projectId/$subItemId',
        data: {
          'itemName': itemName,
          'unit': unit,
          'totalQuantity': totalQuantity,
          if (note != null && note.isNotEmpty) 'note': note,
        },
      );
      print('✅ updateSubItem: ${res.statusCode}');
      return _ok(res);
    } catch (e) {
      return _err(e);
    }
  }

  // ==========================================================================
  // API 3 — DELETE inventory sub-item
  // DELETE /api/inventory/delete/:projectId/:subItemId
  // ==========================================================================
  static Future<InventoryResponse> deleteSubItem({
    required String projectId,
    required String subItemId,
  }) async {
    try {
      final res = await _dio.delete(
        '/api/inventory/delete/$projectId/$subItemId',
      );
      //print('✅ deleteSubItem: ${res.statusCode}');
      return _ok(res);
    } catch (e) {
      return _err(e);
    }
  }

  // ==========================================================================
  // API 4 — GET all inventory details for a project
  // GET /api/inventory/get/:projectId
  // ==========================================================================
  static Future<InventoryResponse> getInventory({
    required String projectId,
  }) async {
    try {
      //print('🔄 getInventory: projectId=$projectId');
      final res = await _dio.get('/api/inventory/get/$projectId');
      // print('✅ getInventory: ${res.statusCode}');
      // print('📦 RAW: ${res.data}');
      return _ok(res);
    } catch (e) {
      return _err(e);
    }
  }

  // ==========================================================================
  // API 5 — SYNC inventory → RecycleMaterial
  // POST /api/recyclematerial/updaterecyclemanually/:organizationId/:projectId
  // ==========================================================================
  static Future<InventoryResponse> syncRecycleMaterials({
    required String organizationId,
    required String projectId,
  }) async {
    try {
      final res = await _dio.post(
        '/api/recyclematerial/updaterecyclemanually/$organizationId/$projectId',
      );
      print('✅ syncRecycleMaterials: ${res.statusCode}');
      return _ok(res);
    } catch (e) {
      return _err(e);
    }
  }

  // ==========================================================================
  // API 6 — UPDATE recycle material quantity manually
  // PUT /api/recyclematerial/updatequantity/:organizationId/:projectId/:itemId
  // BODY : quantity, number
  // ==========================================================================
  static Future<InventoryResponse> updateRecycleQuantity({
    required String organizationId,
    required String projectId,
    required String itemId,
    required num quantity,
    required num number,
  }) async {
    try {
      final res = await _dio.put(
        '/api/recyclematerial/updatequantity/$organizationId/$projectId/$itemId',
        data: {'quantity': quantity, 'number': number},
      );
      print('✅ updateRecycleQuantity: ${res.statusCode}');
      return _ok(res);
    } catch (e) {
      return _err(e);
    }
  }

  // ==========================================================================
  // API 7 — GET global recycle totals across all projects in org
  // GET /api/recyclematerial/getglobalmaterials/:organizationId
  // ==========================================================================
  static Future<InventoryResponse> getGlobalRecycleMaterials({
    required String organizationId,
  }) async {
    try {
      final res = await _dio.get(
        '/api/recyclematerial/getglobalmaterials/$organizationId',
      );
      print('✅ getGlobalRecycleMaterials: ${res.statusCode}');
      return _ok(res);
    } catch (e) {
      return _err(e);
    }
  }

  // ==========================================================================
  // API 8 — GET single project recycle items
  // GET /api/recyclematerial/getsingleprojectmaterial/:organizationId/:projectId
  // ==========================================================================
  static Future<InventoryResponse> getProjectRecycleMaterials({
    required String organizationId,
    required String projectId,
  }) async {
    try {
      final res = await _dio.get(
        '/api/recyclematerial/getsingleprojectmaterial/$organizationId/$projectId',
      );
      print('✅ getProjectRecycleMaterials: ${res.statusCode}');
      print('📦 RAW: ${res.data}');
      return _ok(res);
    } catch (e) {
      return _err(e);
    }
  }

  // ==========================================================================
  // Parsers
  // ==========================================================================

  static List<InventorySubItem> parseSubItems(dynamic data) {
    if (data == null) return [];
    print('🔍 parseSubItems input type: ${data.runtimeType}');
    print('🔍 parseSubItems input: $data');

    // Direct list
    if (data is List) {
      return data
          .map(
            (e) =>
                InventorySubItem.fromMap(Map<String, dynamic>.from(e as Map)),
          )
          .toList();
    }

    if (data is Map<String, dynamic>) {
      // Try all known keys
      final list =
          data['subItems'] ??
          data['items'] ??
          data['inventoryDocument'] ??
          data['inventory'] ??
          data['data'];

      if (list is List) {
        return list
            .map(
              (e) =>
                  InventorySubItem.fromMap(Map<String, dynamic>.from(e as Map)),
            )
            .toList();
      }

      // Maybe the map itself is a single item
      if (data.containsKey('itemName') || data.containsKey('_id')) {
        return [InventorySubItem.fromMap(data)];
      }
    }

    return [];
  }

  static List<RecycleMaterialSubItem> parseRecycleSubItems(dynamic data) {
    if (data == null) return [];
    print('🔍 parseRecycleSubItems input: $data');

    if (data is List) {
      return data
          .map(
            (e) => RecycleMaterialSubItem.fromMap(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList();
    }

    if (data is Map<String, dynamic>) {
      final list =
          data['subItems'] ??
          data['items'] ??
          data['materials'] ??
          data['data'];

      if (list is List) {
        return list
            .map(
              (e) => RecycleMaterialSubItem.fromMap(
                Map<String, dynamic>.from(e as Map),
              ),
            )
            .toList();
      }
    }

    return [];
  }

  static List<GlobalRecycleMaterial> parseGlobalMaterials(dynamic data) {
    if (data == null) return [];

    if (data is List) {
      return data
          .map(
            (e) => GlobalRecycleMaterial.fromMap(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList();
    }

    if (data is Map<String, dynamic>) {
      final list = data['materials'] ?? data['items'] ?? data['data'];
      if (list is List) {
        return list
            .map(
              (e) => GlobalRecycleMaterial.fromMap(
                Map<String, dynamic>.from(e as Map),
              ),
            )
            .toList();
      }
    }

    return [];
  }
}
