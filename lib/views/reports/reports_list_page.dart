import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:vertical_living/widgets/image_gallery_viewer.dart';
import 'package:vertical_living/services/work/work_report_service.dart';
import 'package:vertical_living/services/work/work_schedule_apis.dart';
import 'package:vertical_living/utils/toast_helper.dart';

import '../../services/work/work_reports_api.dart';
// import '../widgets/image_view_dialog.dart';

class ReportsListPage extends StatefulWidget {
  final String projectId;

  const ReportsListPage({super.key, required this.projectId});

  @override
  State<ReportsListPage> createState() => _ReportsListPageState();
}

class _ReportsListPageState extends State<ReportsListPage> {
  List<Map<String, dynamic>> _reports = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchReports();
  }

  Future<void> _fetchReports() async {
    setState(() => _isLoading = true);
    
    final response = await WorkReportService.getWorkReports(projectId: widget.projectId);
    
    if (response.success) {
      setState(() {
        _reports = response.data ?? [];
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
      ToastHelper.showError(response.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Work Reports'),
        backgroundColor: const Color(0xFF4527A0),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _reports.isEmpty
              ? const Center(child: Text('No reports found'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _reports.length,
                  itemBuilder: (context, index) {
                    final report = _reports[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: InkWell(
                        onTap: () => _showReportDetails(report),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.assignment, color: Color(0xFF4527A0)),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    report['workerName']?.isNotEmpty == true 
                                        ? 'Worker: ${report['workerName']}'
                                        : 'Work Report ${index + 1}',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                  ),
                                ),
                                if (report['imageLink'] != null) ...[
                                  IconButton(
                                    icon: const Icon(Icons.open_in_new),
                                    onPressed: () => _openReport(report['imageLink']['url']),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.download),
                                    onPressed: () => _downloadImage(report['imageLink']['url']),
                                  ),
                                  IconButton(onPressed: (){
                                    WorkReportsService.deleteWorkReport(report['_id']).then((response) {
                                      if (response.success) {
                                        ToastHelper.showSuccess(response.message);
                                        _fetchReports();
                                      } else {
                                        ToastHelper.showError(response.message);
                                      }
                                    });
                                  },
                                      icon: Icon(Icons.delete))
                                ],


                              ],
                            ),
                            const SizedBox(height: 8),
                            if (report['date'] != null)
                              Text('Date: ${_formatDate(report['date'])}'),
                            if (report['placeOfWork']?.isNotEmpty == true)
                              Text('Place: ${report['placeOfWork']}'),
                            if (report['workDone']?.isNotEmpty == true)
                              Text('Work Done: ${report['workDone']}'),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Icon(Icons.image, size: 16, color: Colors.grey[600]),
                                const SizedBox(width: 4),
                                Text('${report['images']?.length ?? 0} images'),
                                const Spacer(),
                                Text(
                                  'Created: ${_formatDate(report['createdAt'])}',
                                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                                ),
                              ],
                            ),
                          ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null) return 'Unknown';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd/MM/yyyy').format(date);
    } catch (e) {
      return 'Unknown';
    }
  }

  void _openReport(String url) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ImageGalleryViewer(
          imageUrls: [url],
          initialIndex: 0,
        ),
      ),
    );
  }

  void _showReportDetails(Map<String, dynamic> report) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Report Details'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Worker Name', report['workerName']),
              _buildDetailRow('Date', _formatDate(report['date'])),
              _buildDetailRow('Place of Work', report['placeOfWork']),
              _buildDetailRow('Reporting Time', report['reportingTime']),
              _buildDetailRow('Work Start Time', report['workStartTime']),
              _buildDetailRow('Traveling Time', report['travelingTime']),
              _buildDetailRow('Finishing Time', report['finishingTime']),
              _buildDetailRow('Shift Done', report['shiftDone']),
              _buildDetailRow('Place of Stay', report['placeOfStay']),
              _buildDetailRow('Work Done', report['workDone']),
              const SizedBox(height: 8),

              Text('Images (${report['images']?.length ?? 0}):',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              if (report['images']?.isNotEmpty == true)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: report['images'].map<Widget>((img) =>
                      InkWell(
                        onTap: () => _openImageDialog(img['url']),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            img['url'],
                            width: 80,
                            height: 80,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                width: 80,
                                height: 80,
                                color: Colors.grey[300],
                                child: Center(child: Icon(Icons.broken_image)),
                              );
                            },
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Container(
                                width: 80,
                                height: 80,
                                child: Center(child: CircularProgressIndicator()),
                              );
                            },
                          ),
                        ),
                      ),
                  ).toList(),
                ),

            ],

          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _openImageDialog(String imageUrl) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ImageGalleryViewer(
          imageUrls: [imageUrl],
          initialIndex: 0,
        ),
      ),
    );
  }

  Future<void> _downloadImage(String imageUrl) async {
    try {
      print('🔽 Download image URL: $imageUrl');
      final uri = Uri.parse(imageUrl);
      final key = uri.path.startsWith('/') ? uri.path.substring(1) : uri.path;
      print('🔑 Extracted key: $key');
      
      final response = await WorkScheduleService.getDownloadUrl(key);
      print('📥 Download API response: success=${response.success}');
      print('📥 Response data type: ${response.data.runtimeType}');
      print('📥 Response data: ${response.data}');
      
      if (response.success && response.data != null) {
        String? downloadUrl;
        
        if (response.data is Map<String, dynamic>) {
          downloadUrl = response.data?['url'] as String?;
          print('📥 URL from map: $downloadUrl');
        } else if (response.data is String) {
          downloadUrl = response.data as String;
          print('📥 URL as string: $downloadUrl');
        }
        
        if (downloadUrl != null && downloadUrl.isNotEmpty) {
          await _performDownload(downloadUrl, key);
        } else {
          ToastHelper.showError('No download URL found in response');
        }
      } else {
        ToastHelper.showError('Failed to get download URL: ${response.message}');
      }
    } catch (e) {
      print('❌ Download error: $e');
      ToastHelper.showError('Download failed: $e');
    }
  }

  Future<void> _performDownload(String downloadUrl, String key) async {
    try {
      final http.Response response = await http.get(Uri.parse(downloadUrl));
      
      if (response.statusCode == 200) {
        final fileName = key.split('/').last;
        final directory = await getExternalStorageDirectory();
        final filePath = '${directory!.path}/$fileName';
        
        final file = File(filePath);
        await file.writeAsBytes(response.bodyBytes);
        
        ToastHelper.showSuccess('Downloaded: $fileName');
        print('📁 File saved to: $filePath');
      } else {
        ToastHelper.showError('Download failed: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Download error: $e');
      ToastHelper.showError('Download failed: $e');
    }
  }

  Widget _buildDetailRow(String label, dynamic value) {
    final displayValue = value?.toString().isNotEmpty == true ? value.toString() : 'Not specified';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(color: Colors.black87),
          children: [
            TextSpan(text: '$label: ', style: const TextStyle(fontWeight: FontWeight.w600)),
            TextSpan(text: displayValue),
          ],
        ),
      ),
    );
  }
}