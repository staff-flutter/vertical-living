import 'package:dio/dio.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/viewmodels/cutlist_model.dart';

// NOTE: adjust this import to wherever the app's shared Dio/ApiService lives.
// Expected surface: ApiService.dio (a configured Dio instance with baseUrl +
// auth interceptor already attached) — same pattern used across the rest of
// Vertical Living (Accounting, Rate Configuration, etc).

class CutlistListResult {
  final List<Cutlist> items;
  final int total;
  final int page;
  final int limit;

  CutlistListResult({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
  });
}

class CutlistApiService {
  final Dio _dio = ApiService.dio;

  /// GET /api/cutlist/all
  Future<CutlistListResult> getAllCutlists({
    String? organizationId,
    String? projectId,
    int page = 1,
    int limit = 20,
    String? search,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final response = await _dio.get(
      '/api/cutlist/all',
      queryParameters: {
        if (organizationId != null) 'organizationId': organizationId,
        if (projectId != null) 'projectId': projectId,
        'page': page,
        'limit': limit,
        if (search != null && search.isNotEmpty) 'search': search,
        if (startDate != null) 'startDate': startDate.toIso8601String(),
        if (endDate != null) 'endDate': endDate.toIso8601String(),
      },
    );

    final data = response.data;
    final List rawItems =
        (data['data'] ?? data['cutlists'] ?? data['items'] ?? []) as List;
    return CutlistListResult(
      items: rawItems
          .map((e) => Cutlist.fromJson(e as Map<String, dynamic>))
          .toList(),
      total: (data['total'] ?? rawItems.length) as int,
      page: (data['page'] ?? page) as int,
      limit: (data['limit'] ?? limit) as int,
    );
  }

  /// GET /api/cutlist/single/:id
  Future<Cutlist> getSingleCutlist(String id) async {
    final response = await _dio.get('/api/cutlist/single/$id');
    final data = response.data['data'] ?? response.data;
    return Cutlist.fromJson(data as Map<String, dynamic>);
  }

  /// DELETE /api/cutlist/:id
  Future<void> deleteCutlist(String id) async {
    await _dio.delete('/api/cutlist/$id');
  }

  /// POST /api/cutlist/generatepdf/:id
  /// Returns either a direct download URL (String) if the backend responds
  /// with JSON, or the raw PDF bytes if it streams the file directly.
  Future<dynamic> generatePdf(String id) async {
    final response = await _dio.post(
      '/api/cutlist/generatepdf/$id',
      options: Options(responseType: ResponseType.json),
    );
    final data = response.data;
    if (data is Map && (data['url'] != null || data['pdfUrl'] != null)) {
      return (data['url'] ?? data['pdfUrl']).toString();
    }
    return data; // caller decides how to handle bytes/base64
  }

  /// POST /api/cutlist/save  (create)
  /// PUT  /api/cutlist/save?id=:id  (update, when [id] is provided)
  Future<Cutlist> saveCutlist({
    String? id,
    required String organizationId,
    String? projectId,
    String? clientId,
    String? quoteNo,
    String? quoteId,
    required Cutlist cutlist,
  }) async {
    final formData = await _buildFormData(
      organizationId: organizationId,
      projectId: projectId,
      clientId: clientId,
      quoteNo: quoteNo,
      quoteId: quoteId,
      cutlist: cutlist,
    );

    final response = id == null
        ? await _dio.post('/api/cutlist/save', data: formData)
        : await _dio.put(
            '/api/cutlist/save',
            queryParameters: {'id': id},
            data: formData,
          );

    final data = response.data['data'] ?? response.data;
    return Cutlist.fromJson(data as Map<String, dynamic>);
  }

  Future<FormData> _buildFormData({
    required String organizationId,
    String? projectId,
    String? clientId,
    String? quoteNo,
    String? quoteId,
    required Cutlist cutlist,
  }) async {
    final Map<String, dynamic> fields = {
      'organizationId': organizationId,
      if (projectId != null) 'projectId': projectId,
      if (clientId != null) 'clientId': clientId,
      if (quoteNo != null) 'quoteNo': quoteNo,
      if (quoteId != null) 'quoteId': quoteId,
      'version': cutlist.version,
      if (cutlist.location != null) 'location': cutlist.location,
      if (cutlist.fabricationRate != null)
        'fabricationRate': cutlist.fabricationRate.toString(),
      'fabricationRateUnit': cutlist.fabricationRateUnit,
      if (cutlist.plywoodSheetHeight != null)
        'plywoodSheetHeight': cutlist.plywoodSheetHeight.toString(),
      if (cutlist.plywoodSheetWidth != null)
        'plywoodSheetWidth': cutlist.plywoodSheetWidth.toString(),
      if (cutlist.plywoodKerf != null)
        'plywoodKerf': cutlist.plywoodKerf.toString(),
    };

    // Flatten rooms[i].field and rooms[i].items[j].field to match the
    // multipart schema documented for /api/cutlist/save.
    for (int i = 0; i < cutlist.products.length; i++) {
      final product = cutlist.products[i];
      fields['rooms[$i].productName'] = product.productName;
      for (int j = 0; j < product.items.length; j++) {
        final item = product.items[j];
        final prefix = 'rooms[$i].items[$j]';
        fields['$prefix.height'] = item.height?.toString() ?? '';
        fields['$prefix.width'] = item.width?.toString() ?? '';
        fields['$prefix.areaUnit'] = item.areaUnit;
        fields['$prefix.area'] = item.area.toString();
        fields['$prefix.plywoodThickness'] =
            item.plywoodThickness?.toString() ?? '';
        fields['$prefix.laminateThicknessInner'] =
            item.laminateThicknessInner?.toString() ?? '';
        fields['$prefix.laminateBrandInner'] = item.laminateBrandInner ?? '';
        fields['$prefix.laminateNameCodeInner'] =
            item.laminateNameCodeInner ?? '';
        fields['$prefix.laminateThicknessOuter'] =
            item.laminateThicknessOuter?.toString() ?? '';
        fields['$prefix.laminateBrandOuter'] = item.laminateBrandOuter ?? '';
        fields['$prefix.laminateNameCodeOuter'] =
            item.laminateNameCodeOuter ?? '';
      }
    }

    final formData = FormData.fromMap(fields);

    // Attach any newly-picked laminate images using the field naming
    // convention from the API spec: rooms[i].backSideLaminateImage
    for (int i = 0; i < cutlist.products.length; i++) {
      final product = cutlist.products[i];
      if (product.backSideLaminateImageFile != null) {
        formData.files.add(
          MapEntry(
            'rooms[$i].backSideLaminateImage',
            await MultipartFile.fromFile(
              product.backSideLaminateImageFile!.path,
              filename:
                  'back_${i}_${DateTime.now().millisecondsSinceEpoch}.jpg',
            ),
          ),
        );
      }
      if (product.frontSideLaminateImageFile != null) {
        formData.files.add(
          MapEntry(
            'rooms[$i].frontSideLaminateImage',
            await MultipartFile.fromFile(
              product.frontSideLaminateImageFile!.path,
              filename:
                  'front_${i}_${DateTime.now().millisecondsSinceEpoch}.jpg',
            ),
          ),
        );
      }
    }

    return formData;
  }
}
