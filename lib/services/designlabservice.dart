import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/viewmodels/designmodel.dart';

// NOTE: adjust the import paths above to match where DesignLab lives in
// your viewmodels/models folder and where ApiService is exported from.
// Same pattern used across Vertical Living (Cutlist, Rate Configuration).

class DesignLabListResult {
  final List<DesignLab> items;
  final int total;
  final int page;
  final int limit;

  DesignLabListResult({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
  });
}

/// Pairs a local file with the placeholder token written into the `data`
/// JSON, so the backend's `fileMapping` can stitch it back to the right
/// slot (a reference image or a material image).
class DesignLabPendingFile {
  final String placeholder;
  final File file;

  DesignLabPendingFile({required this.placeholder, required this.file});
}

class DesignLabApiService {
  final Dio _dio = ApiService.dio;

  /// GET /api/designlab/getall
  Future<DesignLabListResult> getAllDesignLabs({
    String? organizationId,
    int page = 1,
    int limit = 10,
    String? search,
    String? spaceType,
    String? difficultyLevel,
    String? status,
    String sortBy = 'createdAt',
    String sortOrder = 'desc',
  }) async {
    final response = await _dio.get(
      '/api/designlab/getall',
      queryParameters: {
        if (organizationId != null) 'organizationId': organizationId,
        'page': page,
        'limit': limit,
        if (search != null && search.isNotEmpty) 'search': search,
        if (spaceType != null && spaceType.isNotEmpty) 'spaceType': spaceType,
        if (difficultyLevel != null && difficultyLevel.isNotEmpty)
          'difficultyLevel': difficultyLevel,
        if (status != null && status.isNotEmpty) 'status': status,
        'sortBy': sortBy,
        'sortOrder': sortOrder,
      },
    );

    final data = response.data['data'] ?? response.data;
    final List rawItems = (data['designLabs'] ?? []) as List;
    final pagination = data['pagination'] ?? {};

    return DesignLabListResult(
      items: rawItems
          .map((e) => DesignLab.fromJson(e as Map<String, dynamic>))
          .toList(),
      total: (pagination['totalCount'] ?? rawItems.length) as int,
      page: (pagination['currentPage'] ?? page) as int,
      limit: (pagination['limit'] ?? limit) as int,
    );
  }

  /// GET /api/designlab/getsingle/:id
  Future<DesignLab> getSingleDesignLab(String id) async {
    final response = await _dio.get('/api/designlab/getsingle/$id');
    final data = response.data['data'] ?? response.data;
    return DesignLab.fromJson(data as Map<String, dynamic>);
  }

  /// DELETE /api/designlab/deletedesign/:id
  Future<void> deleteDesignLab(String id) async {
    await _dio.delete('/api/designlab/deletedesign/$id');
  }

  /// POST /api/designlab/create/:organizationId  (create)
  /// PUT  /api/designlab/updatedesignnew/:id      (update, when [id] is provided)
  Future<DesignLab> saveDesignLab({
    String? id,
    required String organizationId,
    required Map<String, dynamic> data,
    List<DesignLabPendingFile> pendingFiles = const [],
  }) async {
    final formData = await _buildFormData(
      data: data,
      pendingFiles: pendingFiles,
    );

    final response = id == null
        ? await _dio.post(
            '/api/designlab/create/$organizationId',
            data: formData,
          )
        : await _dio.put('/api/designlab/updatedesignnew/$id', data: formData);

    final responseData = response.data['data'] ?? response.data;
    return DesignLab.fromJson(responseData as Map<String, dynamic>);
  }

  /// POST /api/designlab/upload/:id/reference-images
  Future<DesignLab> uploadReferenceImages({
    required String id,
    required List<File> files,
  }) async {
    final formData = FormData();
    for (final file in files) {
      formData.files.add(
        MapEntry(
          'files',
          await MultipartFile.fromFile(
            file.path,
            filename: file.path.split('/').last,
          ),
        ),
      );
    }

    final response = await _dio.post(
      '/api/designlab/upload/$id/reference-images',
      data: formData,
    );

    final data = response.data['data'] ?? response.data;
    return DesignLab.fromJson(data as Map<String, dynamic>);
  }

  /// DELETE /api/designlab/delete/:id/reference-images/:imageId
  Future<DesignLab> deleteReferenceImage({
    required String id,
    required String imageId,
  }) async {
    final response = await _dio.delete(
      '/api/designlab/delete/$id/reference-images/$imageId',
    );
    final data = response.data['data'] ?? response.data;
    return DesignLab.fromJson(data as Map<String, dynamic>);
  }

  /// POST /api/designlab/upload/:id/components/:componentId/materials/:materialId/image
  Future<DesignLab> uploadMaterialImage({
    required String id,
    required String componentId,
    required String materialId,
    required File file,
  }) async {
    final formData = FormData();
    formData.files.add(
      MapEntry(
        'files',
        await MultipartFile.fromFile(
          file.path,
          filename: file.path.split('/').last,
        ),
      ),
    );

    final response = await _dio.post(
      '/api/designlab/upload/$id/components/$componentId/materials/$materialId/image',
      data: formData,
    );

    final data = response.data['data'] ?? response.data;
    return DesignLab.fromJson(data as Map<String, dynamic>);
  }

  /// DELETE /api/designlab/delete/:id/components/:componentId/materials/:materialId/image
  Future<DesignLab> deleteMaterialImage({
    required String id,
    required String componentId,
    required String materialId,
  }) async {
    final response = await _dio.delete(
      '/api/designlab/delete/$id/components/$componentId/materials/$materialId/image',
    );
    final data = response.data['data'] ?? response.data;
    return DesignLab.fromJson(data as Map<String, dynamic>);
  }

  Future<FormData> _buildFormData({
    required Map<String, dynamic> data,
    required List<DesignLabPendingFile> pendingFiles,
  }) async {
    final fileMapping = {
      for (final f in pendingFiles) f.placeholder: f.file.path.split('/').last,
    };

    final formData = FormData.fromMap({
      'data': jsonEncode(data),
      'fileMapping': jsonEncode(fileMapping),
    });

    for (final f in pendingFiles) {
      formData.files.add(
        MapEntry(
          'files',
          await MultipartFile.fromFile(
            f.file.path,
            filename: f.file.path.split('/').last,
          ),
        ),
      );
    }

    return formData;
  }
}
