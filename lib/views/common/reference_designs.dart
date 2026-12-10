import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:dio/dio.dart';
import 'package:open_filex/open_filex.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/services/design/reference_Design_apis.dart';
import 'package:vertical_living/services/work/work_schedule_apis.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'dart:async';
import 'package:vertical_living/widgets/safe_network_image.dart';

class ReferenceDesignsPage extends StatefulWidget {
  final String organizationId;
  const ReferenceDesignsPage({Key? key, required this.organizationId})
    : super(key: key);

  @override
  _ReferenceDesignsPageState createState() => _ReferenceDesignsPageState();
}

class _ReferenceDesignsPageState extends State<ReferenceDesignsPage> {
  final TextEditingController _categoryController = TextEditingController();
  late final ReferenceDesignService _service;
  List<String> categories = [];
  List<Map<String, dynamic>> images = [];
  List<Map<String, dynamic>> pdfs = [];
  bool _loading = false;
  bool _uploading = false;

  @override
  void initState() {
    super.initState();
    _service = ReferenceDesignService(ApiService.dio);
    _loadImages();
  }

  Future<void> _loadImages() async {
    setState(() => _loading = true);
    try {
      final response = await _service.getReferenceImages(
        organizationId: widget.organizationId,
      );

      if (response.data['ok'] == true) {
        final data = response.data['data'];

        List<Map<String, dynamic>> loadedImages = [];
        List<Map<String, dynamic>> loadedPdfs = [];

        if (data is Map) {
          if (data['referenceImages'] is List) {
            final allFiles = List<Map<String, dynamic>>.from(
              data['referenceImages'],
            );
            loadedImages = allFiles
                .where((file) => _isImageFile(file['url'] ?? ''))
                .toList();
            loadedPdfs = allFiles
                .where((file) => _isPdfFile(file['url'] ?? ''))
                .toList();
          } else if (data['uploads'] is List) {
            final allFiles = List<Map<String, dynamic>>.from(data['uploads']);
            loadedImages = allFiles
                .where((file) => _isImageFile(file['url'] ?? ''))
                .toList();
            loadedPdfs = allFiles
                .where((file) => _isPdfFile(file['url'] ?? ''))
                .toList();
          }
        } else if (data is List) {
          final allFiles = List<Map<String, dynamic>>.from(data);
          loadedImages = allFiles
              .where((file) => _isImageFile(file['url'] ?? ''))
              .toList();
          loadedPdfs = allFiles
              .where((file) => _isPdfFile(file['url'] ?? ''))
              .toList();
        }

        setState(() {
          images = loadedImages;
          pdfs = loadedPdfs;
        });
      } else {}
    } catch (e, stackTrace) {
      ToastHelper.showError('Failed to load images');
    } finally {
      setState(() => _loading = false);
    }
  }

  void _addCategory(String value) {
    if (value.trim().isNotEmpty && !categories.contains(value.trim())) {
      setState(() => categories.add(value.trim()));
      _categoryController.clear();
    }
  }

  Future<void> _browseFiles({bool isPdf = false}) async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: isPdf ? FileType.custom : FileType.image,
      allowedExtensions: isPdf ? ['pdf'] : null,
    );
    if (result != null) await _uploadFiles(result.files, isPdf: isPdf);
  }

  bool _isImageFile(String url) {
    final ext = url.toLowerCase().split('.').last;
    return ['jpg', 'jpeg', 'png', 'gif', 'webp'].contains(ext);
  }

  bool _isPdfFile(String url) {
    return url.toLowerCase().endsWith('.pdf');
  }

  Future<void> _uploadFiles(
    List<PlatformFile> files, {
    bool isPdf = false,
  }) async {
    setState(() => _uploading = true);
    try {
      final multipartFiles = await Future.wait(
        files.map((f) => MultipartFile.fromFile(f.path!, filename: f.name)),
      );

      final response = await _service.uploadReferenceImages(
        organizationId: widget.organizationId,
        files: multipartFiles,
        tags: categories.isEmpty ? ['general'] : categories,
      );

      if (response.data['ok'] == true) {
        ToastHelper.showSuccess(
          '${isPdf ? 'PDFs' : 'Images'} uploaded successfully',
        );
        setState(() => categories.clear());
        // Force immediate refresh
        await Future.delayed(Duration(milliseconds: 500));
        await _loadImages();
      } else {
        ToastHelper.showError(response.data['message'] ?? 'Upload failed');
      }
    } catch (e) {
      ToastHelper.showError('Failed to upload images');
    } finally {
      setState(() => _uploading = false);
    }
  }

  Future<void> _deleteImage(String imageId) async {
    try {
      final response = await _service.deleteReferenceImage(
        organizationId: widget.organizationId,
        imageId: imageId,
      );
      if (response.data['ok'] == true) {
        ToastHelper.showSuccess('File deleted');
        // Force immediate refresh
        await Future.delayed(Duration(milliseconds: 300));
        await _loadImages();
      } else {
        final errorMessage =
            response.data['message'] ?? 'Failed to delete file';
        ToastHelper.showError(errorMessage);
      }
    } catch (e) {
      final errorMessage = e is Exception
          ? e.toString().replaceFirst('Exception: ', '')
          : 'Failed to delete file';
      ToastHelper.showError(errorMessage);
    }
  }

  Future<void> _viewPdf(String url, String fileName) async {
    try {
      ToastHelper.showSuccess('Opening PDF...');
      final uri = Uri.parse(url);

      final canLaunch = await canLaunchUrl(uri);

      if (canLaunch) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        ToastHelper.showError('Cannot open PDF');
      }
    } catch (e) {
      ToastHelper.showError('Failed to open PDF');
    }
  }

  Future<void> _downloadPdf(String url, String fileName) async {
    try {
      ToastHelper.showSuccess('Getting download URL...');

      // Extract key from URL for download API
      final uri = Uri.parse(url);
      final key = uri.pathSegments.last;

      // Get download URL from API
      final downloadResponse = await WorkScheduleService.getDownloadUrl(key);
      if (!downloadResponse.success) {
        ToastHelper.showError('Failed to get download URL');
        return;
      }

      final downloadUrl = downloadResponse.data?['url'] ?? url;

      ToastHelper.showSuccess('Downloading PDF...');
      final dio = ApiService.externalDio;

      // Use Downloads directory for mobile
      Directory? dir;
      if (Platform.isAndroid) {
        dir = Directory('/storage/emulated/0/Download');
        if (!await dir.exists()) {
          // dir = await getExternalStorageDirectory();
          dir = await getApplicationDocumentsDirectory();
        }
      } else {
        dir = await getApplicationDocumentsDirectory();
      }

      final filePath = '${dir!.path}/$fileName';

      await dio.download(downloadUrl, filePath);
      ToastHelper.showSuccess('PDF downloaded successfully');

      // Try to open the downloaded file
      final result = await OpenFilex.open(filePath);
      if (result.type != ResultType.done) {
        ToastHelper.showError('PDF downloaded but cannot open automatically');
      }
    } catch (e) {
      ToastHelper.showError('Failed to download PDF');
    }
  }

  void _openImageGallery(int initialIndex) {
    final imageUrls = images
        .map((img) => img['url']?.toString() ?? '')
        .where((url) => url.isNotEmpty)
        .toList();
    final imageTitles = images
        .map(
          (img) =>
              img['name']?.toString() ??
              'Reference Image ${images.indexOf(img) + 1}',
        )
        .toList();

    if (imageUrls.isNotEmpty) {
      ToastHelper.showSuccess('Opening image gallery');
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.black,
        builder: (context) => Container(
          height: MediaQuery.of(context).size.height,
          child: Stack(
            children: [
              PageView.builder(
                controller: PageController(initialPage: initialIndex),
                itemCount: imageUrls.length,
                itemBuilder: (context, index) {
                  return InteractiveViewer(
                    child: Center(
                      child: Image.network(
                        imageUrls[index],
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) => Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.broken_image,
                                color: Colors.white,
                                size: 60,
                              ),
                              SizedBox(height: 16),
                              Text(
                                'Image not available',
                                style: TextStyle(color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
              Positioned(
                top: 40,
                right: 20,
                child: IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.close, color: Colors.white, size: 30),
                ),
              ),
            ],
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Reference Designs',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        backgroundColor: Colors.white,
        elevation: 1,
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Enter Tags',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _categoryController,
                    onSubmitted: _addCategory,
                    decoration: InputDecoration(
                      hintText: 'Type tag and press Enter',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                  ),
                  if (categories.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: categories
                          .map(
                            (c) => Chip(
                              label: Text(c),
                              onDeleted: () => setState(() => categories.remove(c)),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                  const SizedBox(height: 24),
                  GestureDetector(
                    onTap: _uploading ? null : () => _browseFiles(isPdf: false),
                    child: Container(
                      width: double.infinity,
                      height: 140,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300, width: 1.5),
                        borderRadius: BorderRadius.circular(12),
                        color: Colors.grey.shade50,
                      ),
                      child: _uploading
                          ? const Center(child: CircularProgressIndicator())
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text(
                                  'Drag & drop reference images here or',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                ElevatedButton(
                                  onPressed: () => _browseFiles(isPdf: false),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    side: BorderSide(color: Colors.blue.shade300),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  child: Text(
                                    'Browse Images',
                                    style: TextStyle(color: Colors.blue.shade600),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Accepted: JPG/PNG/WebP',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: _uploading ? null : () => _browseFiles(isPdf: true),
                    child: Container(
                      width: double.infinity,
                      height: 140,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.red.shade300, width: 1.5),
                        borderRadius: BorderRadius.circular(12),
                        color: Colors.red.shade50,
                      ),
                      child: _uploading
                          ? const Center(child: CircularProgressIndicator())
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text(
                                  'Drag & drop PDF files here or',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                ElevatedButton(
                                  onPressed: () => _browseFiles(isPdf: true),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    side: BorderSide(color: Colors.red.shade300),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  child: Text(
                                    'Browse PDFs',
                                    style: TextStyle(color: Colors.red.shade600),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Accepted: PDF files only',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  const Text(
                    'Images',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: _loading
                ? const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator()))
                : images.isEmpty
                    ? SliverToBoxAdapter(
                        child: Center(
                          child: Column(
                            children: [
                              Icon(Icons.image, size: 60, color: Colors.grey.shade400),
                              const SizedBox(height: 12),
                              Text(
                                'No Images Found',
                                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16, color: Colors.blue.shade700),
                              ),
                              const SizedBox(height: 6),
                              Text('Please upload images', style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
                            ],
                          ),
                        ),
                      )
                    : SliverGrid(
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 1,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final image = images[index];
                            final imageId = image['_id']?.toString() ?? '';
                            return Stack(
                              children: [
                                GestureDetector(
                                  onTap: () => _openImageGallery(index),
                                  child: Container(
                                    width: double.infinity,
                                    height: double.infinity,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(10),
                                      color: Colors.grey[200],
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: Image.network(
                                        image['url'] ?? '',
                                        fit: BoxFit.cover,
                                        cacheWidth: 300,
                                        errorBuilder: (context, error, stackTrace) {
                                          return Container(
                                            color: Colors.grey[300],
                                            child: Column(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                Icon(Icons.broken_image, color: Colors.grey[600], size: 30),
                                                const SizedBox(height: 4),
                                                Text(
                                                  'Image not available',
                                                  style: TextStyle(color: Colors.grey[600], fontSize: 10),
                                                  textAlign: TextAlign.center,
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                        loadingBuilder: (context, child, loadingProgress) {
                                          if (loadingProgress == null) return child ?? Container();
                                          return Container(
                                            color: Colors.grey[200],
                                            child: Center(
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                value: loadingProgress.expectedTotalBytes != null
                                                    ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                                                    : null,
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  right: 6,
                                  top: 6,
                                  child: Material(
                                    color: Colors.white.withOpacity(0.9),
                                    shape: const CircleBorder(),
                                    elevation: 4,
                                    child: InkWell(
                                      customBorder: const CircleBorder(),
                                      onTap: imageId.isEmpty ? null : () => _deleteImage(imageId),
                                      child: const Padding(
                                        padding: EdgeInsets.all(6),
                                        child: Icon(Icons.delete, color: Colors.red, size: 22),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                          childCount: images.length,
                        ),
                      ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  const Text(
                    'PDF Documents',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: _loading
                ? const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator()))
                : pdfs.isEmpty
                    ? SliverToBoxAdapter(
                        child: Center(
                          child: Column(
                            children: [
                              Icon(Icons.picture_as_pdf, size: 60, color: Colors.grey.shade400),
                              const SizedBox(height: 12),
                              Text(
                                'No PDFs Found',
                                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16, color: Colors.red.shade700),
                              ),
                              const SizedBox(height: 6),
                              Text('Please upload PDF files', style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
                            ],
                          ),
                        ),
                      )
                    : SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final pdf = pdfs[index];
                            final pdfId = pdf['_id']?.toString() ?? '';
                            final fileName = pdf['name']?.toString() ?? 'Document ${index + 1}.pdf';
                            final url = pdf['url']?.toString() ?? '';
                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey.shade300),
                                borderRadius: BorderRadius.circular(12),
                                color: Colors.white,
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.picture_as_pdf, size: 40, color: Colors.red.shade600),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          fileName,
                                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 4),
                                        Text('PDF Document', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () {
                                      ToastHelper.showSuccess('View button clicked');
                                      _viewPdf(url, fileName);
                                    },
                                    icon: Icon(Icons.visibility, color: Colors.blue.shade600),
                                    tooltip: 'View PDF',
                                  ),
                                  IconButton(
                                    onPressed: () {
                                      ToastHelper.showSuccess('Download button clicked');
                                      _downloadPdf(url, fileName);
                                    },
                                    icon: Icon(Icons.download, color: Colors.green.shade600),
                                    tooltip: 'Download PDF',
                                  ),
                                  IconButton(
                                    onPressed: pdfId.isEmpty ? null : () => _deleteImage(pdfId),
                                    icon: Icon(Icons.delete, color: Colors.red.shade600),
                                    tooltip: 'Delete PDF',
                                  ),
                                ],
                              ),
                            );
                          },
                          childCount: pdfs.length,
                        ),
                      ),
          ),
          const SliverPadding(padding: EdgeInsets.only(bottom: 32)),
        ],
      ),
    );
  }
}
