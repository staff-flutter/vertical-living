// import 'dart:io';
// import 'package:dio/dio.dart';

// class OrderMaterialService {
//   final Dio dio;

//   OrderMaterialService(this.dio);

//   // Log all responses centrally
//   T processResponse<T>(Response response, {T Function(dynamic)? transform}) {
//     if (transform != null) return transform(response.data);
//     return response.data;
//   }

//   // Log and handle errors
//   T handleError<T>(Object error, [StackTrace? stackTrace]) {
//     if (error is DioException) {
//       final req = error.requestOptions;

//       if (error.response != null) {
//         throw error.response?.data ?? error.message;
//       } else {
//         throw error.message.toString();
//       }
//     } else {
//       throw error.toString();
//     }
//   }

//   // 1. Get all details about the order material stage for a project
//   Future<Map<String, dynamic>> getAllDetails({
//     required String projectId,
//   }) async {
//     try {
//       final response = await dio.get(
//         '/api/orderingmaterial/getalldetails/$projectId',
//       );
//       return processResponse<Map<String, dynamic>>(
//         response,
//         transform: (data) => data['data'] ?? {},
//       );
//     } catch (e, stack) {
//       handleError(e, stack);
//       return {};
//     }
//   }

//   // 2. Generate PDF without clearing subItems
//   Future<Map<String, dynamic>> generatePdfLink({
//     required String projectId,
//     required String organizationId,
//   }) async {
//     try {
//       // Use a different endpoint or add parameter to preserve subitems
//       final response = await dio.patch(
//         '/api/orderingmaterial/generatelink/$projectId/$organizationId',
//         data: {'preserveSubItems': true}, // Request to preserve subitems
//       );
//       return processResponse<Map<String, dynamic>>(
//         response,
//         transform: (data) => data,
//       );
//     } catch (e, stack) {
//       handleError(e, stack);
//       return {};
//     }
//   }

//   // 3. Delete a PDF
//   Future<bool> deletePdf({
//     required String projectId,
//     required String pdfId,
//   }) async {
//     try {
//       final response = await dio.delete(
//         '/api/orderingmaterial/delete/$projectId/$pdfId',
//       );
//       processResponse(response);
//       return true;
//     } catch (e, stack) {
//       handleError(e, stack);
//       return false;
//     }
//   }

//   // 4. Update PDF status
//   Future<Map<String, dynamic>> updatePdfStatus({
//     required String projectId,
//     required String pdfId,
//     required String status,
//   }) async {
//     try {
//       final response = await dio.patch(
//         '/api/orderingmaterial/upddatepdfstatus/$projectId/$pdfId',
//         data: {'status': status},
//       );
//       return processResponse<Map<String, dynamic>>(
//         response,
//         transform: (data) => data['data'] ?? {},
//       );
//     } catch (e, stack) {
//       handleError(e, stack);
//       return {};
//     }
//   }

//   // 5. Get public details (no authentication)
//   Future<Map<String, dynamic>> getPublicDetails({
//     required String projectId,
//   }) async {
//     try {
//       final response = await dio.get(
//         '/api/orderingmaterial/getpublic/$projectId',
//       );
//       return processResponse<Map<String, dynamic>>(
//         response,
//         transform: (data) => data['data'] ?? {},
//       );
//     } catch (e, stack) {
//       handleError(e, stack);
//       return {};
//     }
//   }

//   // 6. Update delivery location
//   Future<Map<String, dynamic>> updateDeliveryLocation({
//     required String projectId,
//     required String siteName,
//     required String address,
//     required String siteSupervisor,
//     required String phoneNumber,
//   }) async {
//     try {
//       final response = await dio.put(
//         '/api/orderingmaterial/$projectId/delivery-location',
//         data: {
//           'siteName': siteName,
//           'address': address,
//           'siteSupervisor': siteSupervisor,
//           'phoneNumber': phoneNumber,
//         },
//       );
//       return processResponse<Map<String, dynamic>>(
//         response,
//         transform: (data) => data['data'] ?? {},
//       );
//     } catch (e, stack) {
//       handleError(e, stack);
//       return {};
//     }
//   }

//   // 7. Update shop data (from library or manual entry)
//   Future<Map<String, dynamic>> updateShop({
//     required String projectId,
//     required String shopName,
//     required String address,
//     required String contactPerson,
//     required String phoneNumber,
//   }) async {
//     try {
//       final response = await dio.put(
//         '/api/orderingmaterial/$projectId/shop',
//         data: {
//           'shopName': shopName,
//           'address': address,
//           'contactPerson': contactPerson,
//           'phoneNumber': phoneNumber,
//         },
//       );
//       return processResponse<Map<String, dynamic>>(
//         response,
//         transform: (data) => data['data'] ?? {},
//       );
//     } catch (e, stack) {
//       handleError(e, stack);
//       return {};
//     }
//   }

//   // 8. Add subitem to unit
//   Future<Map<String, dynamic>> addSubItem({
//     required String projectId,
//     required String unitId,
//     required String subItemName,
//     required int quantity,
//     required String unit,
//   }) async {
//     try {
//       final response = await dio.post(
//         '/api/orderingmaterial/$projectId/unit/$unitId/addsubitem',
//         data: {'subItemName': subItemName, 'quantity': quantity, 'unit': unit},
//       );
//       return processResponse<Map<String, dynamic>>(
//         response,
//         transform: (data) => data ?? {},
//       );
//     } catch (e, stack) {
//       handleError(e, stack);
//       return {};
//     }
//   }

//   // 9. Delete subitem
//   Future<bool> deleteSubItem({
//     required String projectId,
//     required String unitId,
//     required String subItemId,
//   }) async {
//     try {
//       final response = await dio.delete(
//         '/api/orderingmaterial/$projectId/unit/$unitId/deletesubitem/$subItemId',
//       );
//       processResponse(response);
//       return true;
//     } catch (e, stack) {
//       handleError(e, stack);
//       return false;
//     }
//   }

//   // 10. Delete all subunits (subitems)
//   Future<bool> deleteAllSubUnits({required String projectId}) async {
//     try {
//       final response = await dio.delete(
//         '/api/orderingmaterial/deleteallsubunits/$projectId',
//       );
//       processResponse(response);
//       return true;
//     } catch (e, stack) {
//       handleError(e, stack);
//       return false;
//     }
//   }

//   // 11. Update subitem
//   Future<Map<String, dynamic>> updateSubItem({
//     required String projectId,
//     required String unitId,
//     required String subItemId,
//     required String subItemName,
//     required int quantity,
//     required String unit,
//   }) async {
//     try {
//       final response = await dio.put(
//         '/api/orderingmaterial/$projectId/unit/$unitId/updatesubitem/$subItemId',
//         data: {'subItemName': subItemName, 'quantity': quantity, 'unit': unit},
//       );
//       return processResponse<Map<String, dynamic>>(
//         response,
//         transform: (data) => data ?? {},
//       );
//     } catch (e, stack) {
//       handleError(e, stack);
//       return {};
//     }
//   }

//   // 12. Update deadline
//   Future<Map<String, dynamic>> updateDeadline({
//     required String projectId,
//     required String formId,
//     required DateTime deadline,
//   }) async {
//     try {
//       final response = await dio.put(
//         '/api/orderingmaterial/deadline/$projectId/$formId',
//         data: {'deadLine': deadline.toIso8601String()},
//       );
//       return processResponse<Map<String, dynamic>>(
//         response,
//         transform: (data) => data['data'] ?? {},
//       );
//     } catch (e, stack) {
//       handleError(e, stack);
//       return {};
//     }
//   }

//   // 13. Mark order material stage as completed
//   Future<bool> completeStage({required String projectId}) async {
//     try {
//       final response = await dio.put(
//         '/api/orderingmaterial/completionstatus/$projectId',
//       );
//       processResponse(response);
//       return true;
//     } catch (e, stack) {
//       handleError(e, stack);
//       return false;
//     }
//   }

//   // 14. Upload images for ordering material
//   Future<Map<String, dynamic>> uploadImages({
//     required String projectId,
//     required List<String> files,
//   }) async {
//     try {
//       FormData formData = FormData();

//       for (int i = 0; i < files.length; i++) {
//         formData.files.add(
//           MapEntry('files', await MultipartFile.fromFile(files[i])),
//         );
//       }

//       final response = await dio.post(
//         '/api/orderingmaterial/$projectId/upload',
//         data: formData,
//       );
//       return processResponse<Map<String, dynamic>>(
//         response,
//         transform: (data) => data ?? {},
//       );
//     } catch (e, stack) {
//       handleError(e, stack);
//       print(e);
//       return {};
//     }
//   }

//   // 15. Delete uploaded image
//   Future<Map<String, dynamic>> deleteImage({
//     required String projectId,
//     required String imageId,
//   }) async {
//     try {
//       final response = await dio.delete(
//         '/api/orderingmaterial/$projectId/deleteimage/$imageId',
//       );
//       return processResponse<Map<String, dynamic>>(
//         response,
//         transform: (data) => data ?? {},
//       );
//     } catch (e, stack) {
//       handleError(e, stack);
//       return {};
//     }
//   }

//   // 16. Generate PDF for specific order item
//   Future<Map<String, dynamic>> generateOrderPdf({
//     required String projectId,
//     required String organizationId,
//     required String orderItemId,
//   }) async {
//     try {
//       final response = await dio.patch(
//         '/api/orderingmaterial/generatelink/$projectId/$organizationId/$orderItemId',
//       );
//       return processResponse<Map<String, dynamic>>(
//         response,
//         transform: (data) => data ?? {},
//       );
//     } catch (e, stack) {
//       handleError(e, stack);
//       return {};
//     }
//   }

//   // 17. Submit current order
//   Future<Map<String, dynamic>> submitOrder({required String projectId}) async {
//     try {
//       final response = await dio.put(
//         '/api/orderingmaterial/$projectId/submitorder',
//       );
//       return processResponse<Map<String, dynamic>>(
//         response,
//         transform: (data) => data ?? {},
//       );
//     } catch (e, stack) {
//       handleError(e, stack);
//       return {};
//     }
//   }

//   // 18. Send order to procurement
//   Future<Map<String, dynamic>> sendToProcurement({
//     required String projectId,
//     required String orderItemId,
//     required String organizationId,
//     required String priority,
//     String? vendorId, // ← add this
//   }) async {
//     try {
//       final response = await dio.put(
//         '/api/orderingmaterial/$projectId/$orderItemId/$organizationId/senttoprocurement',
//         data: {'priority': priority}, // ← send in body
//       );
//       return processResponse<Map<String, dynamic>>(
//         response,
//         transform: (data) => data ?? {},
//       );
//     } catch (e, stack) {
//       handleError(e, stack);
//       return {};
//     }
//   }

//   // 19. Get single ordered item
//   Future<Map<String, dynamic>> getSingleOrderedItem({
//     required String projectId,
//     required String orderItemId,
//   }) async {
//     try {
//       final response = await dio.get(
//         '/api/orderingmaterial/$projectId/$orderItemId/getsingleorderedItem',
//       );
//       return processResponse<Map<String, dynamic>>(
//         response,
//         transform: (data) => data ?? {},
//       );
//     } catch (e, stack) {
//       handleError(e, stack);
//       return {};
//     }
//   }

//   // 20. Add subitem to current order
//   Future<Map<String, dynamic>> addSubItemToOrder({
//     required String projectId,
//     required String subItemName,
//     required int quantity,
//     required String unit,
//   }) async {
//     try {
//       final response = await dio.post(
//         '/api/orderingmaterial/$projectId/unit/addsubitem',
//         data: {'subItemName': subItemName, 'quantity': quantity, 'unit': unit},
//       );
//       return processResponse<Map<String, dynamic>>(
//         response,
//         transform: (data) => data ?? {},
//       );
//     } catch (e, stack) {
//       handleError(e, stack);
//       return {};
//     }
//   }
// }
import 'dart:io';
import 'package:dio/dio.dart';

class OrderMaterialService {
  final Dio dio;

  OrderMaterialService(this.dio);

  T processResponse<T>(Response response, {T Function(dynamic)? transform}) {
    if (transform != null) return transform(response.data);
    return response.data;
  }

  T handleError<T>(Object error, [StackTrace? stackTrace]) {
    if (error is DioException) {
      if (error.response != null) {
        throw error.response?.data ?? error.message;
      } else {
        throw error.message.toString();
      }
    } else {
      throw error.toString();
    }
  }

  // ── 111: Get all details ───────────────────────────────────────────────────
  Future<Map<String, dynamic>> getAllDetails({
    required String projectId,
  }) async {
    try {
      final response = await dio.get(
        '/api/orderingmaterial/getalldetails/$projectId',
      );
      return processResponse<Map<String, dynamic>>(
        response,
        transform: (data) => data['data'] ?? {},
      );
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  // ── 112: Generate PDF for specific order item ──────────────────────────────
  Future<Map<String, dynamic>> generateOrderPdf({
    required String projectId,
    required String organizationId,
    required String orderItemId,
  }) async {
    try {
      final response = await dio.patch(
        '/api/orderingmaterial/generatelink/$projectId/$organizationId/$orderItemId',
      );
      return processResponse<Map<String, dynamic>>(
        response,
        transform: (data) => data ?? {},
      );
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  // ── 113: Update delivery location ─────────────────────────────────────────
  Future<Map<String, dynamic>> updateDeliveryLocation({
    required String projectId,
    required String siteName,
    required String address,
    required String siteSupervisor,
    required String phoneNumber,
  }) async {
    try {
      final response = await dio.put(
        '/api/orderingmaterial/$projectId/delivery-location',
        data: {
          'siteName': siteName,
          'address': address,
          'siteSupervisor': siteSupervisor,
          'phoneNumber': phoneNumber,
        },
      );
      return processResponse<Map<String, dynamic>>(
        response,
        transform: (data) => data['data'] ?? {},
      );
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  // ── 114: Update shop data ──────────────────────────────────────────────────
  Future<Map<String, dynamic>> updateShop({
    required String projectId,
    required String shopName,
    required String address,
    required String contactPerson,
    required String phoneNumber,
  }) async {
    try {
      final response = await dio.put(
        '/api/orderingmaterial/$projectId/shop',
        data: {
          'shopName': shopName,
          'address': address,
          'contactPerson': contactPerson,
          'phoneNumber': phoneNumber,
        },
      );
      return processResponse<Map<String, dynamic>>(
        response,
        transform: (data) => data['data'] ?? {},
      );
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  // ── 115: Upload images ─────────────────────────────────────────────────────
  Future<Map<String, dynamic>> uploadImages({
    required String projectId,
    required List<String> files,
  }) async {
    try {
      final formData = FormData();
      for (final file in files) {
        formData.files.add(
          MapEntry('files', await MultipartFile.fromFile(file)),
        );
      }
      final response = await dio.post(
        '/api/orderingmaterial/$projectId/upload',
        data: formData,
      );
      return processResponse<Map<String, dynamic>>(
        response,
        transform: (data) => data ?? {},
      );
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  // ── 116: Delete uploaded image ─────────────────────────────────────────────
  Future<Map<String, dynamic>> deleteImage({
    required String projectId,
    required String imageId,
  }) async {
    try {
      final response = await dio.delete(
        '/api/orderingmaterial/$projectId/deleteimage/$imageId',
      );
      return processResponse<Map<String, dynamic>>(
        response,
        transform: (data) => data ?? {},
      );
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  // ── 117: Delete subitem (current order / unit) ─────────────────────────────
  Future<bool> deleteSubItem({
    required String projectId,
    required String unitId, // kept for backward compat but not used in path
    required String subItemId,
  }) async {
    try {
      final response = await dio.delete(
        '/api/orderingmaterial/$projectId/unit/deletesubitem/$subItemId',
      );
      processResponse(response);
      return true;
    } catch (e, stack) {
      handleError(e, stack);
      return false;
    }
  }

  // ── 118: Delete all subunits ───────────────────────────────────────────────
  Future<bool> deleteAllSubUnits({required String projectId}) async {
    try {
      final response = await dio.delete(
        '/api/orderingmaterial/deleteallsubunits/$projectId',
      );
      processResponse(response);
      return true;
    } catch (e, stack) {
      handleError(e, stack);
      return false;
    }
  }

  // ── 119: Update subitem (current order) ───────────────────────────────────
  // FIX: endpoint is /unit/updatesubitem/:subItemId — no unitId in path
  Future<Map<String, dynamic>> updateSubItem({
    required String projectId,
    required String unitId, // kept for backward compat, not used in path
    required String subItemId,
    required String subItemName,
    required int quantity,
    required String unit,
  }) async {
    try {
      final response = await dio.put(
        '/api/orderingmaterial/$projectId/unit/updatesubitem/$subItemId',
        data: {'subItemName': subItemName, 'quantity': quantity, 'unit': unit},
      );
      return processResponse<Map<String, dynamic>>(
        response,
        transform: (data) => data ?? {},
      );
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  // ── 120: Add subitem to current order ─────────────────────────────────────
  Future<Map<String, dynamic>> addSubItemToOrder({
    required String projectId,
    required String subItemName,
    required int quantity,
    required String unit,
  }) async {
    try {
      final response = await dio.post(
        '/api/orderingmaterial/$projectId/unit/addsubitem',
        data: {'subItemName': subItemName, 'quantity': quantity, 'unit': unit},
      );
      return processResponse<Map<String, dynamic>>(
        response,
        transform: (data) => data ?? {},
      );
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  // ── 121: Add subitem to a specific submitted order (history) ───────────────
  Future<Map<String, dynamic>> addSubItemToOrderHistory({
    required String projectId,
    required String orderItemId,
    required String subItemName,
    required int quantity,
    required String unit,
    int? index,
  }) async {
    try {
      final response = await dio.post(
        '/api/orderingmaterial/$projectId/history/addsubitem/$orderItemId',
        data: {
          'subItemName': subItemName,
          'quantity': quantity,
          'unit': unit,
          if (index != null) 'index': index,
        },
      );
      return processResponse<Map<String, dynamic>>(
        response,
        transform: (data) => data ?? {},
      );
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  // ── 122: Update subitem in a specific submitted order (history) ────────────
  Future<Map<String, dynamic>> updateSubItemInOrderHistory({
    required String projectId,
    required String orderItemId,
    required String subItemId,
    required String subItemName,
    required int quantity,
    required String unit,
  }) async {
    try {
      final response = await dio.put(
        '/api/orderingmaterial/$projectId/history/updatesubitem/$orderItemId/$subItemId',
        data: {'subItemName': subItemName, 'quantity': quantity, 'unit': unit},
      );
      return processResponse<Map<String, dynamic>>(
        response,
        transform: (data) => data ?? {},
      );
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  // ── 123: Delete subitem from a specific submitted order (history) ──────────
  Future<Map<String, dynamic>> deleteSubItemFromOrderHistory({
    required String projectId,
    required String orderItemId,
    required String subItemId,
  }) async {
    try {
      final response = await dio.delete(
        '/api/orderingmaterial/$projectId/history/deletesubitem/$orderItemId/$subItemId',
      );
      return processResponse<Map<String, dynamic>>(
        response,
        transform: (data) => data ?? {},
      );
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  // ── 124: Submit current order ──────────────────────────────────────────────
  Future<Map<String, dynamic>> submitOrder({required String projectId}) async {
    try {
      final response = await dio.put(
        '/api/orderingmaterial/$projectId/submitorder',
      );
      return processResponse<Map<String, dynamic>>(
        response,
        transform: (data) => data ?? {},
      );
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  // ── 125: Send to procurement (v2) ─────────────────────────────────────────
  // FIX: endpoint changed to /v2/ and body needs vendorId + priority
  Future<Map<String, dynamic>> sendToProcurement({
    required String projectId,
    required String orderItemId,
    required String organizationId,
    required String priority,
    String? vendorId,
  }) async {
    try {
      final response = await dio.put(
        '/api/orderingmaterial/v2/$projectId/$orderItemId/$organizationId/senttoprocurement',
        data: {
          'priority': priority,
          if (vendorId != null && vendorId.isNotEmpty) 'vendorId': vendorId,
        },
      );
      return processResponse<Map<String, dynamic>>(
        response,
        transform: (data) => data ?? {},
      );
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  // ── 126: Send to bills ────────────────────────────────────────────────────
  // Future<Map<String, dynamic>> sendToBills({
  //   required String projectId,
  //   required String orderItemId,
  //   required String organizationId,
  // }) async {
  //   try {
  //     final response = await dio.put(
  //       '/api/orderingmaterial/v2/$projectId/$orderItemId/$organizationId/sendtobills',
  //     );
  //     return processResponse<Map<String, dynamic>>(
  //       response,
  //       transform: (data) => data ?? {},
  //     );
  //   } catch (e, stack) {
  //     handleError(e, stack);
  //     return {};
  //   }
  // }
  Future<Map<String, dynamic>> sendToBills({
    required String projectId,
    required String orderItemId,
    required String organizationId,
  }) async {
    try {
      final response = await dio.put(
        '/api/orderingmaterial/v2/$projectId/$orderItemId/$organizationId/sendtobills', // ← match procurement pattern
      );
      print('=== sendToBills ===');
      print('projectId: $projectId');
      print('orderItemId: $orderItemId');
      print('organizationId: $organizationId');
      print(
        'URL: /api/orderingmaterial/v2/$projectId/$orderItemId/$organizationId/sendtobills',
      );
      return processResponse<Map<String, dynamic>>(
        response,
        transform: (data) => data ?? {},
      );
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  // ── 127: Get single submitted order ───────────────────────────────────────
  Future<Map<String, dynamic>> getSingleOrderedItem({
    required String projectId,
    required String orderItemId,
  }) async {
    try {
      final response = await dio.get(
        '/api/orderingmaterial/$projectId/$orderItemId/getsingleorderedItem',
      );
      return processResponse<Map<String, dynamic>>(
        response,
        transform: (data) => data ?? {},
      );
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  // ── 128: Update deadline ───────────────────────────────────────────────────
  Future<Map<String, dynamic>> updateDeadline({
    required String projectId,
    required String formId,
    required DateTime deadline,
  }) async {
    try {
      final response = await dio.put(
        '/api/orderingmaterial/deadline/$projectId/$formId',
        data: {'deadLine': deadline.toIso8601String()},
      );
      return processResponse<Map<String, dynamic>>(
        response,
        transform: (data) => data['data'] ?? {},
      );
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  // ── 129: Mark stage as completed ──────────────────────────────────────────
  Future<bool> completeStage({required String projectId}) async {
    try {
      final response = await dio.put(
        '/api/orderingmaterial/completionstatus/$projectId',
      );
      processResponse(response);
      return true;
    } catch (e, stack) {
      handleError(e, stack);
      return false;
    }
  }

  // ── Legacy PDF methods (kept for backward compat) ─────────────────────────
  Future<Map<String, dynamic>> generatePdfLink({
    required String projectId,
    required String organizationId,
  }) async {
    try {
      final response = await dio.patch(
        '/api/orderingmaterial/generatelink/$projectId/$organizationId',
        data: {'preserveSubItems': true},
      );
      return processResponse<Map<String, dynamic>>(
        response,
        transform: (data) => data,
      );
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  Future<bool> deletePdf({
    required String projectId,
    required String pdfId,
  }) async {
    try {
      final response = await dio.delete(
        '/api/orderingmaterial/delete/$projectId/$pdfId',
      );
      processResponse(response);
      return true;
    } catch (e, stack) {
      handleError(e, stack);
      return false;
    }
  }

  Future<Map<String, dynamic>> updatePdfStatus({
    required String projectId,
    required String pdfId,
    required String status,
  }) async {
    try {
      final response = await dio.patch(
        '/api/orderingmaterial/upddatepdfstatus/$projectId/$pdfId',
        data: {'status': status},
      );
      return processResponse<Map<String, dynamic>>(
        response,
        transform: (data) => data['data'] ?? {},
      );
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  Future<Map<String, dynamic>> getPublicDetails({
    required String projectId,
  }) async {
    try {
      final response = await dio.get(
        '/api/orderingmaterial/getpublic/$projectId',
      );
      return processResponse<Map<String, dynamic>>(
        response,
        transform: (data) => data['data'] ?? {},
      );
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  // ── Legacy addSubItem with unitId (kept for backward compat) ──────────────
  Future<Map<String, dynamic>> addSubItem({
    required String projectId,
    required String unitId,
    required String subItemName,
    required int quantity,
    required String unit,
  }) async {
    try {
      final response = await dio.post(
        '/api/orderingmaterial/$projectId/unit/$unitId/addsubitem',
        data: {'subItemName': subItemName, 'quantity': quantity, 'unit': unit},
      );
      return processResponse<Map<String, dynamic>>(
        response,
        transform: (data) => data ?? {},
      );
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }
}
