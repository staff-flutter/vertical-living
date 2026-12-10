// import 'package:dio/dio.dart';
// import 'package:vertical_living/views/ProjectsDrawer/instantcalc/product_category_model.dart';

// import '/viewmodels/instant_cost_calculatormodel.dart';
// import '/services/core/api_service_auth.dart';

// class InstantCostCalculatorService {
//   // ── 353 — org-level "quick check" config (no category/dimension, single slot) ──
//   static Future<ApiResponse<InstantCostCalculatorConfig>> getConfig(
//     String organizationId,
//   ) async {
//     try {
//       final response = await ApiService.dio.get(
//         '/api/quote/instantcostcalculator-main/getsingle/$organizationId',
//       );
//       return _parseConfig(response, organizationId, productMode: false);
//     } on DioException catch (e) {
//       return _dioError(e);
//     } catch (e) {
//       return ApiResponse<InstantCostCalculatorConfig>(
//         success: false,
//         statusCode: 500,
//         message: e.toString(),
//       );
//     }
//   }

//   // ── 354 — upsert the single org-level config ──
//   static Future<ApiResponse<InstantCostCalculatorConfig>> upsertConfig(
//     InstantCostCalculatorConfig config,
//   ) async {
//     try {
//       final response = await ApiService.dio.post(
//         '/api/quote/instantcostcalculator-main/upsert',
//         data: config.toJson(),
//       );
//       return _parseConfig(
//         response,
//         config.organizationId,
//         productMode: false,
//         fallback: config,
//       );
//     } on DioException catch (e) {
//       return _dioError(e);
//     } catch (e) {
//       return ApiResponse<InstantCostCalculatorConfig>(
//         success: false,
//         statusCode: 500,
//         message: e.toString(),
//       );
//     }
//   }

//   // ── 356 — categories for the Products flow ──
//   static Future<ApiResponse<List<ProductCategoryModel>>> getAllCategories(
//     String organizationId, {
//     bool isProductSpecific = true,
//   }) async {
//     try {
//       final response = await ApiService.dio.get(
//         '/api/quote/instantcostcalculator/get-all-category/$organizationId',
//         queryParameters: {'isProductSpecific': isProductSpecific},
//       );
//       final body = response.data;
//       final ok = body is Map && (body['ok'] == true);
//       if (!ok) {
//         return ApiResponse(
//           success: false,
//           statusCode: response.statusCode ?? 500,
//           message:
//               (body is Map ? body['message']?.toString() : null) ??
//               'Failed to load categories',
//         );
//       }
//       final list = (body['data'] as List? ?? [])
//           .map(
//             (e) => ProductCategoryModel.fromJson(
//               Map<String, dynamic>.from(e as Map),
//             ),
//           )
//           .toList();
//       return ApiResponse(
//         success: true,
//         statusCode: 200,
//         message: 'ok',
//         data: list,
//       );
//     } on DioException catch (e) {
//       return ApiResponse(
//         success: false,
//         statusCode: e.response?.statusCode ?? 500,
//         message:
//             e.response?.data?['message']?.toString() ??
//             e.message ??
//             'Network error',
//       );
//     } catch (e) {
//       return ApiResponse(
//         success: false,
//         statusCode: 500,
//         message: e.toString(),
//       );
//     }
//   }

//   // ── 357 — dimension fields for a category ("categoryName + dimension fields") ──
//   static Future<ApiResponse<List<CategoryFieldModel>>> getAllDimensions(
//     String organizationId,
//     String categoryId,
//   ) async {
//     try {
//       final response = await ApiService.dio.get(
//         '/api/quote/instantcostcalculator/get-all-dimentions/$organizationId/$categoryId',
//       );
//       final body = response.data;
//       final ok = body is Map && (body['ok'] == true);
//       if (!ok) {
//         return ApiResponse(
//           success: false,
//           statusCode: response.statusCode ?? 500,
//           message:
//               (body is Map ? body['message']?.toString() : null) ??
//               'Failed to load dimensions',
//         );
//       }
//       // Response shape: { categoryName, fields: [...] } OR a bare fields array —
//       // handle both defensively.
//       final data = body['data'];
//       final rawFields = data is Map
//           ? (data['fields'] as List? ?? [])
//           : (data as List? ?? []);
//       final list = rawFields
//           .map(
//             (e) => CategoryFieldModel.fromJson(
//               Map<String, dynamic>.from(e as Map),
//             ),
//           )
//           .where((f) => f.isDimensionField)
//           .toList();
//       return ApiResponse(
//         success: true,
//         statusCode: 200,
//         message: 'ok',
//         data: list,
//       );
//     } on DioException catch (e) {
//       return ApiResponse(
//         success: false,
//         statusCode: e.response?.statusCode ?? 500,
//         message:
//             e.response?.data?['message']?.toString() ??
//             e.message ??
//             'Network error',
//       );
//     } catch (e) {
//       return ApiResponse(
//         success: false,
//         statusCode: 500,
//         message: e.toString(),
//       );
//     }
//   }

//   // ── 358 — saved config for a specific category + dimensionKey ──
//   static Future<ApiResponse<InstantCostCalculatorConfig>> getConfigForDimension(
//     String organizationId,
//     String categoryId,
//     String dimensionKey,
//   ) async {
//     try {
//       final response = await ApiService.dio.get(
//         '/api/quote/instantcostcalculator/get-single/$organizationId/$categoryId/${Uri.encodeComponent(dimensionKey)}',
//       );
//       return _parseConfig(response, organizationId, productMode: true);
//     } on DioException catch (e) {
//       return _dioError(e);
//     } catch (e) {
//       return ApiResponse<InstantCostCalculatorConfig>(
//         success: false,
//         statusCode: 500,
//         message: e.toString(),
//       );
//     }
//   }

//   // ── 359 — upsert config for a specific category + dimensionKey ──
//   // ── 359 — upsert config for a specific category + dimensionKey ──
//   // categoryId/dimensionKey are already inside config.toJson() (the model's
//   // isProductMode handles this via toJsonProduct()), so this is a plain
//   // post — no need to inject anything here.
//   static Future<ApiResponse<InstantCostCalculatorConfig>> upsertProductConfig(
//     InstantCostCalculatorConfig config,
//   ) async {
//     try {
//       final response = await ApiService.dio.post(
//         '/api/quote/instantcostcalculator/upsert',
//         data: config.toJson(),
//       );
//       return _parseConfig(
//         response,
//         config.organizationId,
//         productMode: true,
//         fallback: config,
//       );
//     } on DioException catch (e) {
//       return _dioError(e);
//     } catch (e) {
//       return ApiResponse<InstantCostCalculatorConfig>(
//         success: false,
//         statusCode: 500,
//         message: e.toString(),
//       );
//     }
//   }

//   // ── TODO: no catalog-search endpoint was provided for Brand/Thickness
//   // dropdowns (image 1). Point this at your existing Rate Configuration /
//   // Material-With-Labour rate config service once confirmed. ──
//   static Future<ApiResponse<List<String>>> searchCatalog(
//     String organizationId, {
//     required String category,
//     String query = '',
//   }) async {
//     // Placeholder — replace with the real rate-config material lookup.
//     await Future.delayed(const Duration(milliseconds: 200));
//     const demo = [
//       'Sharon',
//       'Century Silver',
//       'Century Silver (10mm)',
//       'Crompton',
//     ];
//     final filtered = query.isEmpty
//         ? demo
//         : demo
//               .where((d) => d.toLowerCase().contains(query.toLowerCase()))
//               .toList();
//     return ApiResponse(
//       success: true,
//       statusCode: 200,
//       message: 'placeholder',
//       data: filtered,
//     );
//   }

//   static ApiResponse<InstantCostCalculatorConfig> _parseConfig(
//     Response response,
//     String organizationId, {
//     required bool productMode,
//     InstantCostCalculatorConfig? fallback,
//   }) {
//     final body = response.data;
//     final ok = body is Map && (body['ok'] == true);
//     if (!ok) {
//       return ApiResponse(
//         success: false,
//         statusCode: response.statusCode ?? 500,
//         message:
//             (body is Map ? body['message']?.toString() : null) ??
//             'Failed to load configuration',
//       );
//     }
//     final data = body['data'];
//     if (data == null || (data is Map && data.isEmpty)) {
//       return ApiResponse(
//         success: true,
//         statusCode: 200,
//         message: 'No saved configuration',
//         data: fallback ?? InstantCostCalculatorConfig.empty(organizationId),
//       );
//     }
//     final json = Map<String, dynamic>.from(data as Map);
//     return ApiResponse(
//       success: true,
//       statusCode: 200,
//       message: body['message']?.toString() ?? 'ok',
//       data: productMode
//           ? InstantCostCalculatorConfig.fromJsonProduct(json)
//           : InstantCostCalculatorConfig.fromJsonMain(json),
//     );
//   }

//   static ApiResponse<InstantCostCalculatorConfig> _dioError(DioException e) {
//     return ApiResponse(
//       success: false,
//       statusCode: e.response?.statusCode ?? 500,
//       message:
//           e.response?.data?['message']?.toString() ??
//           e.message ??
//           'Network error',
//     );
//   }
// }
import 'package:dio/dio.dart';
import 'package:vertical_living/views/ProjectsDrawer/instantcalc/product_category_model.dart';

import '/viewmodels/instant_cost_calculatormodel.dart';
import '/services/core/api_service_auth.dart';

class InstantCostCalculatorService {
  // ── 353 — org-level "quick check" config ──
  static Future<ApiResponse<InstantCostCalculatorConfig>> getConfig(
    String organizationId,
  ) async {
    try {
      final response = await ApiService.dio.get(
        '/api/quote/instantcostcalculator-main/getsingle/$organizationId',
      );
      return _parseConfig(response, organizationId);
    } on DioException catch (e) {
      return _dioError(e);
    } catch (e) {
      return ApiResponse<InstantCostCalculatorConfig>(
        success: false,
        statusCode: 500,
        message: e.toString(),
      );
    }
  }

  // ── 354 — upsert org-level config ──
  static Future<ApiResponse<InstantCostCalculatorConfig>> upsertConfig(
    InstantCostCalculatorConfig config,
  ) async {
    try {
      final response = await ApiService.dio.post(
        '/api/quote/instantcostcalculator-main/upsert',
        data: config.toJson(),
      );
      return _parseConfig(response, config.organizationId, fallback: config);
    } on DioException catch (e) {
      return _dioError(e);
    } catch (e) {
      return ApiResponse<InstantCostCalculatorConfig>(
        success: false,
        statusCode: 500,
        message: e.toString(),
      );
    }
  }

  // ── 356 — categories for the Products flow ──
  static Future<ApiResponse<List<ProductCategoryModel>>> getAllCategories(
    String organizationId, {
    bool isProductSpecific = true,
  }) async {
    try {
      final response = await ApiService.dio.get(
        '/api/quote/instantcostcalculator/get-all-category/$organizationId',
        queryParameters: {'isProductSpecific': isProductSpecific},
      );
      final body = response.data;
      final ok = body is Map && (body['ok'] == true);
      if (!ok) {
        return ApiResponse(
          success: false,
          statusCode: response.statusCode ?? 500,
          message:
              (body is Map ? body['message']?.toString() : null) ??
              'Failed to load categories',
        );
      }
      final list = (body['data'] as List? ?? [])
          .map(
            (e) => ProductCategoryModel.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList();
      return ApiResponse(
        success: true,
        statusCode: 200,
        message: 'ok',
        data: list,
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 500,
        message:
            e.response?.data?['message']?.toString() ??
            e.message ??
            'Network error',
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        statusCode: 500,
        message: e.toString(),
      );
    }
  }

  // ── 357 — dimension fields for a category ──
  static Future<ApiResponse<List<CategoryFieldModel>>> getAllDimensions(
    String organizationId,
    String categoryId,
  ) async {
    try {
      final response = await ApiService.dio.get(
        '/api/quote/instantcostcalculator/get-all-dimentions/$organizationId/$categoryId',
      );
      final body = response.data;
      final ok = body is Map && (body['ok'] == true);
      if (!ok) {
        return ApiResponse(
          success: false,
          statusCode: response.statusCode ?? 500,
          message:
              (body is Map ? body['message']?.toString() : null) ??
              'Failed to load dimensions',
        );
      }
      final data = body['data'];
      final rawFields = data is Map
          ? (data['fields'] as List? ?? [])
          : (data as List? ?? []);
      final list = rawFields
          .map(
            (e) => CategoryFieldModel.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .where((f) => f.isDimensionField)
          .toList();
      return ApiResponse(
        success: true,
        statusCode: 200,
        message: 'ok',
        data: list,
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 500,
        message:
            e.response?.data?['message']?.toString() ??
            e.message ??
            'Network error',
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        statusCode: 500,
        message: e.toString(),
      );
    }
  }

  // ── 358 — saved config for a specific category + dimensionKey ──
  static Future<ApiResponse<InstantCostCalculatorConfig>> getConfigForDimension(
    String organizationId,
    String categoryId,
    String dimensionKey,
  ) async {
    try {
      final response = await ApiService.dio.get(
        '/api/quote/instantcostcalculator/get-single/$organizationId/$categoryId/${Uri.encodeComponent(dimensionKey)}',
      );
      return _parseConfig(response, organizationId);
    } on DioException catch (e) {
      return _dioError(e);
    } catch (e) {
      return ApiResponse<InstantCostCalculatorConfig>(
        success: false,
        statusCode: 500,
        message: e.toString(),
      );
    }
  }

  // ── 359 — upsert config for a specific category + dimensionKey ──
  // categoryId/dimensionKey are already inside config.toJson() (model
  // handles this via isProductMode), so this is a plain post.
  static Future<ApiResponse<InstantCostCalculatorConfig>> upsertProductConfig(
    InstantCostCalculatorConfig config,
  ) async {
    try {
      final response = await ApiService.dio.post(
        '/api/quote/instantcostcalculator/upsert',
        data: config.toJson(),
      );
      return _parseConfig(response, config.organizationId, fallback: config);
    } on DioException catch (e) {
      return _dioError(e);
    } catch (e) {
      return ApiResponse<InstantCostCalculatorConfig>(
        success: false,
        statusCode: 500,
        message: e.toString(),
      );
    }
  }

  // ── Labour categories list ──
  // TODO: confirm exact path — assumed same base as the salary lookup below,
  // just without the /singlesalary/:categoryId segment.
  static Future<ApiResponse<List<Map<String, String>>>> getLabourCategories(
    String organizationId,
  ) async {
    try {
      final response = await ApiService.dio.get(
        '/api/quote/labour/rateconfig/categories/$organizationId',
      );
      final body = response.data;
      final ok = body is Map && (body['ok'] == true);
      if (!ok) {
        return ApiResponse(
          success: false,
          statusCode: response.statusCode ?? 500,
          message: 'Failed to load labour categories',
        );
      }
      final list = (body['data'] as List? ?? [])
          .whereType<Map>()
          .map(
            (e) => {
              'id': e['_id']?.toString() ?? '',
              'name': e['name']?.toString() ?? '',
            },
          )
          .toList();
      return ApiResponse(
        success: true,
        statusCode: 200,
        message: 'ok',
        data: list,
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 500,
        message:
            e.response?.data?['message']?.toString() ??
            e.message ??
            'Network error',
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        statusCode: 500,
        message: e.toString(),
      );
    }
  }

  // ── Labour salary for a selected category ──
  // GET /api/quote/labour/rateconfig/categories/:organizationId/singlesalary/:categoryId
  static Future<ApiResponse<double>> getLabourSalary(
    String organizationId,
    String categoryId,
  ) async {
    try {
      final response = await ApiService.dio.get(
        '/api/quote/labour/rateconfig/categories/$organizationId/singlesalary/$categoryId',
      );
      final body = response.data;
      final ok = body is Map && (body['ok'] == true);
      if (!ok) {
        return ApiResponse(
          success: false,
          statusCode: response.statusCode ?? 500,
          message: 'Failed to fetch labour salary',
        );
      }
      final salary = double.tryParse(body['data']?.toString() ?? '') ?? 0;
      return ApiResponse(
        success: true,
        statusCode: 200,
        message: 'ok',
        data: salary,
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 500,
        message:
            e.response?.data?['message']?.toString() ??
            e.message ??
            'Network error',
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        statusCode: 500,
        message: e.toString(),
      );
    }
  }

  // ── TODO: no catalog-search endpoint was provided for material Brand
  // dropdowns. Point this at your Rate Configuration / material lookup
  // service (getMaterialBrand in the web app) once confirmed. ──
  static Future<ApiResponse<List<String>>> searchCatalog(
    String organizationId, {
    required String category,
    String query = '',
  }) async {
    await Future.delayed(const Duration(milliseconds: 200));
    const demo = [
      'Sharon',
      'Century Silver',
      'Century Silver (10mm)',
      'Crompton',
    ];
    final filtered = query.isEmpty
        ? demo
        : demo
              .where((d) => d.toLowerCase().contains(query.toLowerCase()))
              .toList();
    return ApiResponse(
      success: true,
      statusCode: 200,
      message: 'placeholder',
      data: filtered,
    );
  }

  static ApiResponse<InstantCostCalculatorConfig> _parseConfig(
    Response response,
    String organizationId, {
    InstantCostCalculatorConfig? fallback,
  }) {
    final body = response.data;
    final ok = body is Map && (body['ok'] == true);
    if (!ok) {
      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 500,
        message:
            (body is Map ? body['message']?.toString() : null) ??
            'Failed to load configuration',
      );
    }
    final data = body['data'];
    if (data == null || (data is Map && data.isEmpty)) {
      return ApiResponse(
        success: true,
        statusCode: 200,
        message: 'No saved configuration',
        data: fallback ?? InstantCostCalculatorConfig.empty(organizationId),
      );
    }
    final json = Map<String, dynamic>.from(data as Map);
    return ApiResponse(
      success: true,
      statusCode: 200,
      message: body['message']?.toString() ?? 'ok',
      data: InstantCostCalculatorConfig.fromJson(json),
    );
  }

  static ApiResponse<InstantCostCalculatorConfig> _dioError(DioException e) {
    return ApiResponse(
      success: false,
      statusCode: e.response?.statusCode ?? 500,
      message:
          e.response?.data?['message']?.toString() ??
          e.message ??
          'Network error',
    );
  }
}
