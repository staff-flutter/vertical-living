// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:file_picker/file_picker.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:vertical_living/models/room_item.dart';
// import 'package:vertical_living/services/core/api_service_auth.dart';
// import 'package:vertical_living/services/project/requirement_form_service.dart';
// import 'package:vertical_living/services/site_measurement_service.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'package:vertical_living/utils/error_helper.dart';
// import 'package:vertical_living/widgets/video_viewer_page.dart';

// class FileUploadWidget extends StatefulWidget {
//   final String projectId;
//   final String? formId; // for common uploads
//   final String? sectionName; // for section-specific uploads
//   final List<UploadedFile> initialFiles;
//   final Function(List<UploadedFile>) onFilesUpdated;
//   final String title;
//   final List<String> allowedExtensions;
//   final Function(String, String)? onPdfTap;

//   const FileUploadWidget({
//     Key? key,
//     required this.projectId,
//     this.formId,
//     this.sectionName,
//     required this.initialFiles,
//     required this.onFilesUpdated,
//     required this.title,
//     this.allowedExtensions = const ['jpg', 'jpeg', 'png', 'pdf', 'mp4', 'mov'],
//     this.onPdfTap,
//   }) : super(key: key);

//   @override
//   State<FileUploadWidget> createState() => _FileUploadWidgetState();
// }

// class _FileUploadWidgetState extends State<FileUploadWidget> {
//   List<UploadedFile> _files = [];
//   bool _uploading = false;

//   @override
//   void initState() {
//     super.initState();
//     _files = List<UploadedFile>.from(widget.initialFiles);
//     // Auto-refresh files on initialization
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _refreshFileList();
//     });
//   }

//   Future<void> _pickAndUploadFiles() async {
//     try {
//       final choice = await _showFileTypeDialog();
//       if (choice == null) return;

//       List<File> selectedFiles = [];

//       if (choice == 'images') {
//         final picker = ImagePicker();
//         final images = await picker.pickMultiImage(
//           imageQuality: 70,
//         ); // Reduced quality to 70%
//         selectedFiles = images.map((x) => File(x.path)).toList();
//       } else if (choice == 'video') {
//         final picker = ImagePicker();
//         final XFile? video = await picker.pickVideo(
//           source: ImageSource.gallery,
//           maxDuration: const Duration(minutes: 10),
//         );
//         if (video != null) selectedFiles = [File(video.path)];
//       } else if (choice == 'documents') {
//         final result = await FilePicker.platform.pickFiles(
//           type: FileType.custom,
//           allowedExtensions: widget.allowedExtensions,
//           allowMultiple: true,
//         );
//         if (result != null) {
//           selectedFiles = result.paths
//               .whereType<String>()
//               .map((p) => File(p))
//               .toList();
//         }
//       }

//       if (selectedFiles.isNotEmpty) {
//         await _uploadFiles(selectedFiles);
//       }
//     } catch (e) {
//       if (!mounted) return;
//       final userFriendlyError = ErrorHelper.getSiteMeasurementError(
//         e.toString(),
//         null,
//       );
//       ToastHelper.showError(userFriendlyError);
//     }
//   }

//   Future<void> _uploadFiles(List<File> files) async {
//     if (!mounted) return;
//     setState(() => _uploading = true);

//     bool hasUploadErrors = false;

//     try {
//       for (final file in files) {
//         if (!mounted) return;

//         ApiResponse<Map<String, dynamic>> response;

//         if (widget.sectionName == 'site_measurement') {
//           if (widget.formId == null) {
//             if (!mounted) return;
//             ToastHelper.showError(
//               'Site measurement form not found. Please refresh the page and try again.',
//             );
//             return;
//           }

//           // Get site measurement ID
//           final checkResponse = await ApiService.getSiteMeasurement(
//             projectId: widget.projectId,
//           );
//           String siteMeasurementId;

//           if (!checkResponse.success ||
//               checkResponse.data == null ||
//               checkResponse.data!.isEmpty) {
//             final createResponse = await ApiService.createSiteMeasurement(
//               projectId: widget.projectId,
//               siteDetails: {},
//             );
//             siteMeasurementId = createResponse.data?['_id'] ?? widget.formId!;
//           } else {
//             siteMeasurementId = checkResponse.data!['_id'];
//           }

//           response = await SiteMeasurementService.uploadFiles(
//             projectId: widget.projectId,
//             formId: siteMeasurementId,
//             files: [file],
//           );
//         } else if (widget.sectionName != null) {
//           response = await RequirementFormService.uploadFilesToSection(
//             projectId: widget.projectId,
//             sectionName: widget.sectionName!,
//             files: [file],
//           );
//         } else if (widget.formId != null) {
//           response = await RequirementFormService.uploadMultipleFiles(
//             projectId: widget.projectId,
//             formId: widget.formId!,
//             files: [file],
//           );
//         } else {
//           if (!mounted) return;
//           ToastHelper.showError(
//             'Upload configuration error. Please contact support.',
//           );
//           return;
//         }

//         if (!response.success) {
//           if (!mounted) return;
//           final userFriendlyError = ErrorHelper.getSiteMeasurementError(
//             response.message,
//             response.statusCode,
//           );
//           ToastHelper.showError(userFriendlyError);
//           hasUploadErrors = true;
//           break;
//         }
//       }

//       // Only show success if no upload errors occurred
//       if (!mounted) return;
//       if (!hasUploadErrors) {
//         ToastHelper.showSuccess('Files uploaded successfully');
//         await _refreshFileList();
//       }
//     } catch (e, stackTrace) {
//       if (!mounted) return;
//       final userFriendlyError = ErrorHelper.getSiteMeasurementError(
//         e.toString(),
//         null,
//       );
//       ToastHelper.showError(userFriendlyError);
//     } finally {
//       if (!mounted) return;
//       setState(() => _uploading = false);
//     }
//   }

//   Future<void> _refreshFileList() async {
//     try {
//       if (widget.sectionName == 'site_measurement') {
//         final response = await ApiService.getSiteMeasurement(
//           projectId: widget.projectId,
//         );
//         if (!mounted) return;

//         if (response.success && response.data != null) {
//           final data = response.data!;
//           List<UploadedFile> uploads = [];

//           if (data['uploads'] != null && data['uploads'] is List) {
//             uploads = (data['uploads'] as List)
//                 .where((item) => item != null && item is Map)
//                 .map((f) {
//                   try {
//                     return UploadedFile.fromMap(
//                       Map<String, dynamic>.from(f as Map),
//                     );
//                   } catch (e) {
//                     return null;
//                   }
//                 })
//                 .whereType<UploadedFile>()
//                 .toList();
//           }

//           if (!mounted) return;
//           setState(() => _files = uploads);
//           widget.onFilesUpdated(uploads);
//         }
//       } else {
//         final response = await RequirementFormService.getRequirementForm(
//           projectId: widget.projectId,
//         );
//         if (!mounted) return;

//         if (response.success && response.data != null) {
//           final formData = response.data!;
//           if (widget.sectionName != null) {
//             final rooms = (formData['rooms'] as List?) ?? [];
//             Map<String, dynamic>? room;
//             for (final r in rooms) {
//               final m = r is Map ? Map<String, dynamic>.from(r as Map) : null;
//               if (m != null && m['roomName'] == widget.sectionName) {
//                 room = m;
//                 break;
//               }
//             }
//             if (room != null) {
//               final roomFiles = ((room['uploads'] as List?) ?? [])
//                   .whereType<Map>()
//                   .map(
//                     (f) => UploadedFile.fromMap(Map<String, dynamic>.from(f)),
//                   )
//                   .toList();
//               if (!mounted) return;
//               setState(() => _files = roomFiles);
//               widget.onFilesUpdated(roomFiles);
//             } else {
//               if (!mounted) return;
//               setState(() => _files = []);
//               widget.onFilesUpdated([]);
//             }
//           } else {
//             final commonFiles = ((formData['uploads'] as List?) ?? [])
//                 .whereType<Map>()
//                 .map((f) => UploadedFile.fromMap(Map<String, dynamic>.from(f)))
//                 .toList();
//             if (!mounted) return;
//             setState(() => _files = commonFiles);
//             widget.onFilesUpdated(commonFiles);
//           }
//         }
//       }
//     } catch (e) {
//       if (!mounted) return;
//       widget.onFilesUpdated(_files);
//     }
//   }

//   // Public method to refresh files from parent
//   void refreshFiles() {
//     _refreshFileList();
//   }

//   Future<void> _deleteFile(UploadedFile file) async {
//     try {
//       ApiResponse<Map<String, dynamic>> response;
//       if (widget.sectionName == 'site_measurement') {
//         // Use direct API call for site measurement files
//         response = await ApiService.deleteSiteMeasurementFile(
//           projectId: widget.projectId,
//           uploadId: file.id,
//         );
//       } else if (widget.sectionName != null) {
//         response = await RequirementFormService.deleteFileFromSection(
//           projectId: widget.projectId,
//           sectionName: widget.sectionName!,
//           fileId: file.id,
//         );
//       } else {
//         response = await RequirementFormService.deleteUploadedFile(
//           projectId: widget.projectId,
//           fileId: file.id,
//         );
//       }

//       if (!mounted) return;
//       if (response.success) {
//         await _refreshFileList();
//         ToastHelper.showSuccess('File deleted successfully');
//       } else {
//         final userFriendlyError = ErrorHelper.getSiteMeasurementError(
//           response.message,
//           response.statusCode,
//         );
//         ToastHelper.showError(userFriendlyError);
//       }
//     } catch (e) {
//       if (!mounted) return;
//       final userFriendlyError = ErrorHelper.getSiteMeasurementError(
//         e.toString(),
//         null,
//       );
//       ToastHelper.showError(userFriendlyError);
//     }
//   }

//   // @override
//   // Widget build(BuildContext context) {
//   //   final responsive = ResponsiveHelper(context);

//   //   return Container(
//   //     decoration: BoxDecoration(
//   //       color: Colors.white,
//   //       borderRadius: BorderRadius.circular(12),
//   //       boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2))],
//   //     ),
//   //     padding: EdgeInsets.all(responsive.getSpacing(16)),
//   //     child: Column(
//   //       crossAxisAlignment: CrossAxisAlignment.start,
//   //       children: [
//   //         Row(
//   //           children: [
//   //             Icon(_getIconForTitle(widget.title), color: const Color(0xFF2563EB), size: responsive.getIconSize(24)),
//   //             SizedBox(width: responsive.getSpacing(12)),
//   //             Expanded(
//   //               child: Text(
//   //                 widget.title,
//   //                 style: TextStyle(fontSize: responsive.getFontSize(16), fontWeight: FontWeight.w700, color: const Color(0xFF1F2937)),
//   //               ),
//   //             ),
//   //             ElevatedButton.icon(
//   //               onPressed: _uploading ? null : _pickAndUploadFiles,
//   //               style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
//   //               icon: _uploading
//   //                   ? SizedBox(width: responsive.getIconSize(16), height: responsive.getIconSize(16), child: const CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
//   //                   : Icon(Icons.upload, size: responsive.getIconSize(18)),
//   //               label: Text(_uploading ? 'Uploading...' : 'Upload', style: TextStyle(fontSize: responsive.getFontSize(14), fontWeight: FontWeight.w600, color: Colors.white)),
//   //             ),
//   //           ],
//   //         ),
//   //         SizedBox(height: responsive.getSpacing(16)),

//   //         // Show prominent loading indicator while uploading
//   //         if (_uploading)
//   //           Container(
//   //             width: double.infinity,
//   //             padding: EdgeInsets.symmetric(vertical: responsive.getSpacing(24)),
//   //             decoration: BoxDecoration(
//   //               color: const Color(0xFFF0F9FF),
//   //               borderRadius: BorderRadius.circular(8),
//   //               border: Border.all(color: const Color(0xFF2563EB)),
//   //             ),
//   //             child: Column(
//   //               children: [
//   //                 CircularProgressIndicator(
//   //                   strokeWidth: 3,
//   //                   valueColor: AlwaysStoppedAnimation<Color>(const Color(0xFF2563EB)),
//   //                 ),
//   //                 SizedBox(height: responsive.getSpacing(12)),
//   //                 Text(
//   //                   'Uploading images...',
//   //                   style: TextStyle(
//   //                     fontSize: responsive.getFontSize(14),
//   //                     fontWeight: FontWeight.w600,
//   //                     color: const Color(0xFF2563EB),
//   //                   ),
//   //                 ),
//   //                 SizedBox(height: responsive.getSpacing(4)),
//   //                 Text(
//   //                   'Please wait while your files are being uploaded',
//   //                   style: TextStyle(
//   //                     fontSize: responsive.getFontSize(12),
//   //                     color: const Color(0xFF6B7280),
//   //                   ),
//   //                 ),
//   //               ],
//   //             ),
//   //           )
//   //         else if (_files.isEmpty)
//   //           Container(
//   //             width: double.infinity,
//   //             padding: EdgeInsets.symmetric(vertical: responsive.getSpacing(32)),
//   //             decoration: BoxDecoration(color: const Color(0xFFF9FAFB), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFE5E7EB))),
//   //             child: Center(child: Text('No files uploaded yet', style: TextStyle(fontSize: responsive.getFontSize(14), color: const Color(0xFF9CA3AF)))),
//   //           )
//   //         else
//   //           _buildFilesByType(responsive),
//   //       ],
//   //     ),
//   //   );
//   // }
//   // ONLY UI IMPROVED — LOGIC SAME

//   // ONLY COLORS CLEANED — LOGIC SAME

//   @override
//   Widget build(BuildContext context) {
//     final responsive = ResponsiveHelper(context);

//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(20),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.06),
//             blurRadius: 12,
//             offset: const Offset(0, 6),
//           ),
//         ],
//       ),
//       padding: EdgeInsets.all(responsive.getSpacing(16)),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           /// HEADER
//           Row(
//             children: [
//               Container(
//                 padding: const EdgeInsets.all(10),
//                 decoration: BoxDecoration(
//                   color: const Color(0xFFF1F5FF),
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: Icon(
//                   _getIconForTitle(widget.title),
//                   color: const Color(0xFF4A6CF7),
//                   size: responsive.getIconSize(22),
//                 ),
//               ),

//               SizedBox(width: responsive.getSpacing(12)),

//               Expanded(
//                 child: Text(
//                   widget.title,
//                   style: TextStyle(
//                     fontSize: responsive.getFontSize(17),
//                     fontWeight: FontWeight.w700,
//                     color: const Color(0xFF343D49),
//                   ),
//                 ),
//               ),

//               ElevatedButton(
//                 onPressed: _uploading ? null : _pickAndUploadFiles,
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: const Color(0xFF4A6CF7),
//                   foregroundColor: Colors.white,
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   elevation: 0,
//                 ),
//                 child: _uploading
//                     ? const SizedBox(
//                         width: 18,
//                         height: 18,
//                         child: CircularProgressIndicator(
//                           strokeWidth: 2,
//                           color: Colors.white,
//                         ),
//                       )
//                     : Row(
//                         mainAxisSize: MainAxisSize.min,
//                         children: const [
//                           Icon(Icons.upload, size: 18),
//                           SizedBox(width: 6),
//                           Text(
//                             "Upload",
//                             style: TextStyle(fontWeight: FontWeight.w600),
//                           ),
//                         ],
//                       ),
//               ),
//             ],
//           ),

//           SizedBox(height: responsive.getSpacing(16)),

//           /// EMPTY
//           if (!_uploading && _files.isEmpty)
//             Container(
//               width: double.infinity,
//               padding: EdgeInsets.symmetric(
//                 vertical: responsive.getSpacing(40),
//               ),
//               decoration: BoxDecoration(
//                 color: const Color(0xFFF5F5F5),
//                 borderRadius: BorderRadius.circular(16),
//               ),
//               child: Column(
//                 children: [
//                   Icon(
//                     Icons.cloud_upload_outlined,
//                     size: 40,
//                     color: const Color(0xFFF8FAFF),
//                   ),
//                   SizedBox(height: 10),
//                   Text(
//                     'No files uploaded',
//                     style: TextStyle(
//                       fontSize: responsive.getFontSize(14),
//                       color: const Color(0xFF64748B),
//                     ),
//                   ),
//                 ],
//               ),
//             )
//           /// LOADING
//           else if (_uploading)
//             Center(
//               child: Column(
//                 children: [
//                   const CircularProgressIndicator(),
//                   SizedBox(height: responsive.getSpacing(10)),
//                   const Text(
//                     "Uploading files...",
//                     style: TextStyle(color: Color(0xFF64748B)),
//                   ),
//                 ],
//               ),
//             )
//           /// FILES
//           else
//             _buildFilesByType(responsive),
//         ],
//       ),
//     );
//   }

//   Widget _buildFilesByType(ResponsiveHelper responsive) {
//     final images = _files.where((f) => _isImageFile(f.fileType)).toList();
//     final videos = _files.where((f) => _isVideoFile(f.fileType)).toList();
//     final pdfs = _files.where((f) => _isPdfFile(f.fileType)).toList();

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         if (images.isNotEmpty) ...[
//           _buildFileTypeSection(
//             responsive,
//             'Images',
//             images,
//             Icons.image,
//             const Color(0xFF10B981),
//           ),
//           SizedBox(height: responsive.getSpacing(16)),
//         ],
//         if (videos.isNotEmpty) ...[
//           _buildFileTypeSection(
//             responsive,
//             'Videos',
//             videos,
//             Icons.videocam,
//             const Color(0xFF8B5CF6),
//           ),
//           SizedBox(height: responsive.getSpacing(16)),
//         ],
//         if (pdfs.isNotEmpty) ...[
//           _buildFileTypeSection(
//             responsive,
//             'PDFs',
//             pdfs,
//             Icons.picture_as_pdf,
//             const Color(0xFFEF4444),
//           ),
//         ],
//       ],
//     );
//   }

//   Widget _buildFileTypeSection(
//     ResponsiveHelper responsive,
//     String title,
//     List<UploadedFile> files,
//     IconData icon,
//     Color color,
//   ) {
//     final isImage = title == 'Images';
//     final isVideo = title == 'Videos';

//     return Container(
//       decoration: BoxDecoration(
//         color: const Color(0xFFF9FAFB),
//         borderRadius: BorderRadius.circular(14),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.03),
//             blurRadius: 6,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       padding: EdgeInsets.all(responsive.getSpacing(12)),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Icon(icon, color: color, size: responsive.getIconSize(20)),
//               SizedBox(width: responsive.getSpacing(8)),
//               Text(
//                 '$title (${files.length})',
//                 style: TextStyle(
//                   fontSize: responsive.getFontSize(14),
//                   fontWeight: FontWeight.w600,
//                   color: const Color(0xFF1F2937),
//                 ),
//               ),
//             ],
//           ),
//           SizedBox(height: responsive.getSpacing(8)),
//           if (isImage || isVideo)
//             GridView.builder(
//               shrinkWrap: true,
//               physics: const NeverScrollableScrollPhysics(),
//               gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//                 crossAxisCount: 3,
//                 crossAxisSpacing: responsive.getSpacing(8),
//                 mainAxisSpacing: responsive.getSpacing(8),
//                 childAspectRatio: 1,
//               ),
//               itemCount: files.length,
//               itemBuilder: (context, index) =>
//                   _buildGalleryItem(files[index], responsive, isVideo),
//             )
//           else
//             ...files.map((file) => _buildFileItem(file, responsive)),
//         ],
//       ),
//     );
//   }

//   bool _isImageFile(String fileType) {
//     final type = fileType.toLowerCase();
//     return type.contains('image') ||
//         ['jpg', 'jpeg', 'png', 'gif'].contains(type);
//   }

//   bool _isVideoFile(String fileType) {
//     final type = fileType.toLowerCase();
//     return type.contains('video') || ['mp4', 'mov', 'avi'].contains(type);
//   }

//   bool _isPdfFile(String fileType) {
//     final type = fileType.toLowerCase();
//     return type.contains('pdf') || type == 'pdf';
//   }

//   Widget _buildGalleryItem(
//     UploadedFile file,
//     ResponsiveHelper responsive,
//     bool isVideo,
//   ) {
//     return GestureDetector(
//       onTap: () => _showFullImage(file),
//       child: Stack(
//         fit: StackFit.expand,
//         children: [
//           Container(
//             decoration: BoxDecoration(
//               borderRadius: BorderRadius.circular(12),
//               border: Border.all(color: const Color(0xFFE5E7EB)),
//             ),
//             child: ClipRRect(
//               borderRadius: BorderRadius.circular(8),
//               child: isVideo
//                   ? Container(
//                       color: const Color(0xFFF3F4F6),
//                       child: Icon(
//                         Icons.videocam,
//                         color: const Color(0xFF8B5CF6),
//                         size: responsive.getIconSize(32),
//                       ),
//                     )
//                   : Image.network(
//                       file.fileUrl,
//                       fit: BoxFit.cover,
//                       errorBuilder: (context, error, stackTrace) => Container(
//                         color: const Color(0xFFF3F4F6),
//                         child: Icon(
//                           _getFileIcon(file.fileType),
//                           color: _getFileColor(file.fileType),
//                           size: responsive.getIconSize(32),
//                         ),
//                       ),
//                     ),
//             ),
//           ),
//           if (isVideo)
//             Center(
//               child: Container(
//                 padding: EdgeInsets.all(responsive.getSpacing(8)),
//                 decoration: BoxDecoration(
//                   color: Colors.black.withOpacity(0.6),
//                   shape: BoxShape.circle,
//                 ),
//                 child: Icon(
//                   Icons.play_arrow,
//                   color: Colors.white,
//                   size: responsive.getIconSize(24),
//                 ),
//               ),
//             ),
//           Positioned(
//             top: 4,
//             right: 4,
//             child: GestureDetector(
//               onTap: () => _confirmDeleteFile(file),
//               child: Container(
//                 padding: EdgeInsets.all(responsive.getSpacing(4)),
//                 decoration: BoxDecoration(
//                   color: const Color(0xFFEF4444),
//                   shape: BoxShape.circle,
//                 ),
//                 child: Icon(
//                   Icons.close,
//                   color: Colors.white,
//                   size: responsive.getIconSize(16),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   void _showFullImage(UploadedFile file) {
//     final isVideo = _isVideoFile(file.fileType);

//     if (isVideo) {
//       Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (context) =>
//               VideoViewerPage(videoUrl: file.fileUrl, title: file.fileName),
//         ),
//       );
//     } else {
//       showDialog(
//         context: context,
//         builder: (context) => Dialog(
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               AppBar(
//                 title: Text(
//                   file.fileName,
//                   style: const TextStyle(fontSize: 14),
//                 ),
//                 leading: IconButton(
//                   icon: const Icon(Icons.close),
//                   onPressed: () => Navigator.pop(context),
//                 ),
//               ),
//               Flexible(
//                 child: InteractiveViewer(
//                   child: Image.network(file.fileUrl, fit: BoxFit.contain),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       );
//     }
//   }

//   Widget _buildFileItem(UploadedFile file, ResponsiveHelper responsive) {
//     final size = file.fileSize is int
//         ? file.fileSize as int
//         : (file.fileSize is num ? (file.fileSize as num).toInt() : 0);
//     final isPdf = _isPdfFile(file.fileType);

//     return GestureDetector(
//       onTap: isPdf && widget.onPdfTap != null
//           ? () => widget.onPdfTap!(file.fileUrl, file.fileName)
//           : null,
//       child: Container(
//         margin: EdgeInsets.only(bottom: responsive.getSpacing(8)),
//         padding: EdgeInsets.all(responsive.getSpacing(8)),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(10),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.04),
//               blurRadius: 6,
//               offset: const Offset(0, 2),
//             ),
//           ],
//         ),
//         child: Row(
//           children: [
//             Icon(
//               _getFileIcon(file.fileType),
//               color: _getFileColor(file.fileType),
//               size: responsive.getIconSize(24),
//             ),
//             SizedBox(width: responsive.getSpacing(12)),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     file.fileName,
//                     overflow: TextOverflow.ellipsis,
//                     style: TextStyle(
//                       fontSize: responsive.getFontSize(14),
//                       fontWeight: FontWeight.w500,
//                       color: isPdf && widget.onPdfTap != null
//                           ? const Color(0xFF2563EB)
//                           : const Color(0xFF1F2937),
//                       decoration: isPdf && widget.onPdfTap != null
//                           ? TextDecoration.underline
//                           : null,
//                     ),
//                   ),
//                   SizedBox(height: responsive.getSpacing(2)),
//                   Text(
//                     _formatFileSize(size),
//                     style: TextStyle(
//                       fontSize: responsive.getFontSize(12),
//                       color: const Color(0xFF6B7280),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             IconButton(
//               onPressed: () => _confirmDeleteFile(file),
//               icon: Icon(
//                 Icons.delete_outline,
//                 color: Colors.red,
//                 size: responsive.getIconSize(20),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Future<String?> _showFileTypeDialog() async {
//     return showDialog<String>(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Select File Type'),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             ListTile(
//               leading: const Icon(Icons.image, color: Color(0xFF10B981)),
//               title: const Text('Images'),
//               subtitle: const Text('JPG, PNG files'),
//               onTap: () => Navigator.pop(context, 'images'),
//             ),
//             ListTile(
//               leading: const Icon(Icons.videocam, color: Color(0xFF8B5CF6)),
//               title: const Text('Videos'),
//               subtitle: const Text('MP4, MOV files'),
//               onTap: () => Navigator.pop(context, 'video'),
//             ),
//             ListTile(
//               leading: const Icon(Icons.description, color: Color(0xFFEF4444)),
//               title: const Text('Documents'),
//               subtitle: const Text('PDF, DOC files'),
//               onTap: () => Navigator.pop(context, 'documents'),
//             ),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('Cancel'),
//           ),
//         ],
//       ),
//     );
//   }

//   void _confirmDeleteFile(UploadedFile file) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Delete File'),
//         content: Text('Are you sure you want to delete "${file.fileName}"?'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('Cancel'),
//           ),
//           ElevatedButton(
//             onPressed: () {
//               Navigator.pop(context);
//               _deleteFile(file);
//             },
//             style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
//             child: const Text('Delete'),
//           ),
//         ],
//       ),
//     );
//   }

//   IconData _getIconForTitle(String title) {
//     final t = title.toLowerCase();
//     if (t.contains('image')) return Icons.image;
//     if (t.contains('video')) return Icons.videocam;
//     if (t.contains('document') || t.contains('pdf')) return Icons.description;
//     return Icons.attach_file;
//   }

//   IconData _getFileIcon(String fileType) {
//     final type = fileType.toLowerCase();
//     if (type.contains('image') || ['jpg', 'jpeg', 'png', 'gif'].contains(type))
//       return Icons.image;
//     if (type.contains('video') || ['mp4', 'mov', 'avi'].contains(type))
//       return Icons.videocam;
//     if (type.contains('pdf') || type == 'pdf') return Icons.picture_as_pdf;
//     return Icons.description;
//   }

//   Color _getFileColor(String fileType) {
//     final type = fileType.toLowerCase();
//     if (type.contains('image') || ['jpg', 'jpeg', 'png', 'gif'].contains(type))
//       return const Color(0xFF10B981);
//     if (type.contains('video') || ['mp4', 'mov', 'avi'].contains(type))
//       return const Color(0xFF8B5CF6);
//     if (type.contains('pdf') || type == 'pdf') return const Color(0xFFEF4444);
//     return const Color(0xFF6B7280);
//   }

//   String _formatFileSize(int bytes) {
//     if (bytes < 1024) return '$bytes B';
//     if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
//     return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
//   }
// }
// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:file_picker/file_picker.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:vertical_living/models/room_item.dart';
// import 'package:vertical_living/services/core/api_service_auth.dart';
// import 'package:vertical_living/services/project/requirement_form_service.dart';
// import 'package:vertical_living/services/site_measurement_service.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'package:vertical_living/utils/error_helper.dart';
// import 'package:vertical_living/widgets/video_viewer_page.dart';

// class FileUploadWidget extends StatefulWidget {
//   final String projectId;
//   final String? formId;
//   final String? sectionName;
//   final List<UploadedFile> initialFiles;
//   final Function(List<UploadedFile>) onFilesUpdated;
//   final String title;
//   final List<String> allowedExtensions;
//   final Function(String, String)? onPdfTap;

//   const FileUploadWidget({
//     Key? key,
//     required this.projectId,
//     this.formId,
//     this.sectionName,
//     required this.initialFiles,
//     required this.onFilesUpdated,
//     required this.title,
//     this.allowedExtensions = const ['jpg', 'jpeg', 'png', 'pdf', 'mp4', 'mov'],
//     this.onPdfTap,
//   }) : super(key: key);

//   @override
//   State<FileUploadWidget> createState() => _FileUploadWidgetState();
// }

// class _FileUploadWidgetState extends State<FileUploadWidget> {
//   List<UploadedFile> _files = [];
//   bool _uploading = false;

//   // ── Theme constants ───────────────────────────────────────────────────────
//   static const _gradient = LinearGradient(
//     begin: Alignment.topCenter,
//     end: Alignment.bottomCenter,
//     colors: [Color(0xFF5B89FF), Color(0xFFA4B9FF)],
//   );
//   static const _accentBlue = Color(0xFF5B89FF);
//   static const _textPrimary = Color(0xFF343D49);
//   static const _textSecond = Color(0xFF64748B);
//   static const _textMuted = Color(0xFF94A3B8);
//   static const _bgCard = Color(0xFFF8FAFF);
//   static const _bgItem = Color(0xFFF1F5FF);
//   static const _borderColor = Color(0xFF5B89FF);

//   @override
//   void initState() {
//     super.initState();
//     _files = List<UploadedFile>.from(widget.initialFiles);
//     WidgetsBinding.instance.addPostFrameCallback((_) => _refreshFileList());
//   }

//   // ── Build ─────────────────────────────────────────────────────────────────
//   @override
//   Widget build(BuildContext context) {
//     final responsive = ResponsiveHelper(context);

//     return Container(
//       decoration: BoxDecoration(
//         color: _bgCard,
//         borderRadius: BorderRadius.circular(18),
//         border: Border.all(color: _borderColor.withOpacity(0.15)),
//         boxShadow: [
//           BoxShadow(
//             color: _accentBlue.withOpacity(0.06),
//             blurRadius: 10,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       padding: EdgeInsets.all(responsive.getSpacing(16)),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // ── Header ────────────────────────────────────────────────────
//           Row(
//             children: [
//               // Gradient icon box
//               Container(
//                 width: 40,
//                 height: 40,
//                 decoration: BoxDecoration(
//                   gradient: _gradient,
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 child: Center(
//                   child: Icon(
//                     _getIconForTitle(widget.title),
//                     color: Colors.white,
//                     size: responsive.getIconSize(20),
//                   ),
//                 ),
//               ),

//               SizedBox(width: responsive.getSpacing(12)),

//               Expanded(
//                 child: Text(
//                   widget.title,
//                   style: TextStyle(
//                     fontSize: responsive.getFontSize(15),
//                     fontWeight: FontWeight.w500, // ✅ normal
//                     color: Color(0xFF343D49), // same as "Client Info"
//                   ),
//                 ),
//               ),

//               // Gradient upload button
//               GestureDetector(
//                 onTap: _uploading ? null : _pickAndUploadFiles,
//                 child: Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 14,
//                     vertical: 8,
//                   ),
//                   decoration: BoxDecoration(
//                     gradient: _uploading ? null : _gradient,
//                     color: _uploading ? _borderColor.withOpacity(0.12) : null,
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   child: _uploading
//                       ? SizedBox(
//                           width: 18,
//                           height: 18,
//                           child: CircularProgressIndicator(
//                             strokeWidth: 2,
//                             valueColor: AlwaysStoppedAnimation<Color>(
//                               _accentBlue,
//                             ),
//                           ),
//                         )
//                       : Row(
//                           mainAxisSize: MainAxisSize.min,
//                           children: [
//                             const Icon(
//                               Icons.upload_rounded,
//                               color: Colors.white,
//                               size: 16,
//                             ),
//                             const SizedBox(width: 6),
//                             Text(
//                               'Upload',
//                               style: TextStyle(
//                                 color: Colors.white,
//                                 fontSize: responsive.getFontSize(13),
//                                 fontWeight: FontWeight.w600,
//                               ),
//                             ),
//                           ],
//                         ),
//                 ),
//               ),
//             ],
//           ),

//           SizedBox(height: responsive.getSpacing(16)),

//           // ── States ────────────────────────────────────────────────────
//           if (_uploading)
//             _buildUploadingState(responsive)
//           else if (_files.isEmpty)
//             _buildEmptyState(responsive)
//           else
//             _buildFilesByType(responsive),
//         ],
//       ),
//     );
//   }

//   // ── Uploading state ───────────────────────────────────────────────────────
//   Widget _buildUploadingState(ResponsiveHelper responsive) {
//     return Container(
//       width: double.infinity,
//       padding: EdgeInsets.symmetric(vertical: responsive.getSpacing(32)),
//       decoration: BoxDecoration(
//         color: _bgItem,
//         borderRadius: BorderRadius.circular(14),
//         border: Border.all(color: _borderColor.withOpacity(0.2)),
//       ),
//       child: Column(
//         children: [
//           SizedBox(
//             width: 32,
//             height: 32,
//             child: CircularProgressIndicator(
//               strokeWidth: 3,
//               valueColor: const AlwaysStoppedAnimation<Color>(_accentBlue),
//             ),
//           ),
//           SizedBox(height: responsive.getSpacing(12)),
//           Text(
//             'Uploading files...',
//             style: TextStyle(
//               fontSize: responsive.getFontSize(14),
//               fontWeight: FontWeight.w600,
//               color: _accentBlue,
//             ),
//           ),
//           SizedBox(height: responsive.getSpacing(4)),
//           Text(
//             'Please wait while your files are being uploaded',
//             style: TextStyle(
//               fontSize: responsive.getFontSize(12),
//               color: _textMuted,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ── Empty state ───────────────────────────────────────────────────────────
//   Widget _buildEmptyState(ResponsiveHelper responsive) {
//     return GestureDetector(
//       // ✅ wrap with tap
//       onTap: _uploading ? null : _pickAndUploadFiles,
//       child: Container(
//         width: double.infinity,
//         padding: EdgeInsets.symmetric(vertical: responsive.getSpacing(32)),
//         decoration: BoxDecoration(
//           color: _bgItem,
//           borderRadius: BorderRadius.circular(14),
//           border: Border.all(color: _borderColor.withOpacity(0.15)),
//         ),
//         child: Column(
//           children: [
//             Container(
//               padding: const EdgeInsets.all(14),
//               decoration: BoxDecoration(
//                 gradient: _gradient,
//                 borderRadius: BorderRadius.circular(14),
//               ),
//               child: const Icon(
//                 Icons.cloud_upload_outlined,
//                 color: Colors.white,
//                 size: 28,
//               ),
//             ),
//             SizedBox(height: responsive.getSpacing(12)),
//             Text(
//               'No files uploaded yet',
//               style: TextStyle(
//                 fontSize: responsive.getFontSize(14),
//                 fontWeight: FontWeight.w600,
//                 color: _textPrimary,
//               ),
//             ),
//             SizedBox(height: responsive.getSpacing(4)),
//             Text(
//               'Tap here to upload', // ✅ updated hint text
//               style: TextStyle(
//                 fontSize: responsive.getFontSize(12),
//                 color: _textMuted,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // ── Files by type ─────────────────────────────────────────────────────────
//   Widget _buildFilesByType(ResponsiveHelper responsive) {
//     final images = _files.where((f) => _isImageFile(f.fileType)).toList();
//     final videos = _files.where((f) => _isVideoFile(f.fileType)).toList();
//     final pdfs = _files.where((f) => _isPdfFile(f.fileType)).toList();

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         if (images.isNotEmpty) ...[
//           _buildFileTypeSection(
//             responsive,
//             'Images',
//             images,
//             Icons.image_outlined,
//             const Color(0xFF10B981),
//           ),
//           SizedBox(height: responsive.getSpacing(12)),
//         ],
//         if (videos.isNotEmpty) ...[
//           _buildFileTypeSection(
//             responsive,
//             'Videos',
//             videos,
//             Icons.videocam_outlined,
//             const Color(0xFF8B5CF6),
//           ),
//           SizedBox(height: responsive.getSpacing(12)),
//         ],
//         if (pdfs.isNotEmpty)
//           _buildFileTypeSection(
//             responsive,
//             'PDFs',
//             pdfs,
//             Icons.picture_as_pdf_outlined,
//             const Color(0xFFEF4444),
//           ),
//       ],
//     );
//   }

//   Widget _buildFileTypeSection(
//     ResponsiveHelper responsive,
//     String title,
//     List<UploadedFile> files,
//     IconData icon,
//     Color color,
//   ) {
//     final isImage = title == 'Images';
//     final isVideo = title == 'Videos';

//     return Container(
//       decoration: BoxDecoration(
//         color: _bgItem,
//         borderRadius: BorderRadius.circular(14),
//         border: Border.all(color: _borderColor.withOpacity(0.12)),
//       ),
//       padding: EdgeInsets.all(responsive.getSpacing(12)),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // Section label
//           Row(
//             children: [
//               Container(
//                 padding: const EdgeInsets.all(6),
//                 decoration: BoxDecoration(
//                   color: color.withOpacity(0.12),
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 child: Icon(
//                   icon,
//                   color: color,
//                   size: responsive.getIconSize(16),
//                 ),
//               ),
//               SizedBox(width: responsive.getSpacing(8)),
//               Text(
//                 '$title (${files.length})',
//                 style: TextStyle(
//                   fontSize: responsive.getFontSize(13),
//                   fontWeight: FontWeight.w600,
//                   color: _textPrimary,
//                 ),
//               ),
//             ],
//           ),
//           SizedBox(height: responsive.getSpacing(10)),

//           if (isImage || isVideo)
//             GridView.builder(
//               shrinkWrap: true,
//               physics: const NeverScrollableScrollPhysics(),
//               gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//                 crossAxisCount: 3,
//                 crossAxisSpacing: responsive.getSpacing(8),
//                 mainAxisSpacing: responsive.getSpacing(8),
//                 childAspectRatio: 1,
//               ),
//               itemCount: files.length,
//               itemBuilder: (context, index) =>
//                   _buildGalleryItem(files[index], responsive, isVideo),
//             )
//           else
//             ...files.map((file) => _buildFileItem(file, responsive)),
//         ],
//       ),
//     );
//   }

//   // ── Gallery item ──────────────────────────────────────────────────────────
//   Widget _buildGalleryItem(
//     UploadedFile file,
//     ResponsiveHelper responsive,
//     bool isVideo,
//   ) {
//     return GestureDetector(
//       onTap: () => _showFullImage(file),
//       child: Stack(
//         fit: StackFit.expand,
//         children: [
//           Container(
//             decoration: BoxDecoration(
//               borderRadius: BorderRadius.circular(12),
//               border: Border.all(color: _borderColor.withOpacity(0.15)),
//             ),
//             child: ClipRRect(
//               borderRadius: BorderRadius.circular(11),
//               child: isVideo
//                   ? Container(
//                       color: const Color(0xFFEEF3FF),
//                       child: Icon(
//                         Icons.videocam_outlined,
//                         color: const Color(0xFF8B5CF6),
//                         size: responsive.getIconSize(32),
//                       ),
//                     )
//                   : Image.network(
//                       file.fileUrl,
//                       fit: BoxFit.cover,
//                       errorBuilder: (_, __, ___) => Container(
//                         color: _bgItem,
//                         child: Icon(
//                           _getFileIcon(file.fileType),
//                           color: _getFileColor(file.fileType),
//                           size: responsive.getIconSize(32),
//                         ),
//                       ),
//                     ),
//             ),
//           ),
//           if (isVideo)
//             Center(
//               child: Container(
//                 padding: EdgeInsets.all(responsive.getSpacing(8)),
//                 decoration: BoxDecoration(
//                   color: Colors.black.withOpacity(0.5),
//                   shape: BoxShape.circle,
//                 ),
//                 child: Icon(
//                   Icons.play_arrow_rounded,
//                   color: Colors.white,
//                   size: responsive.getIconSize(22),
//                 ),
//               ),
//             ),
//           // Delete badge
//           Positioned(
//             top: 4,
//             right: 4,
//             child: GestureDetector(
//               onTap: () => _confirmDeleteFile(file),
//               child: Container(
//                 padding: const EdgeInsets.all(3),
//                 decoration: const BoxDecoration(
//                   color: Color(0xFFEF4444),
//                   shape: BoxShape.circle,
//                 ),
//                 child: Icon(
//                   Icons.close,
//                   color: Colors.white,
//                   size: responsive.getIconSize(14),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ── PDF / doc file row ────────────────────────────────────────────────────
//   Widget _buildFileItem(UploadedFile file, ResponsiveHelper responsive) {
//     final size = file.fileSize is int
//         ? file.fileSize as int
//         : (file.fileSize is num ? (file.fileSize as num).toInt() : 0);
//     final isPdf = _isPdfFile(file.fileType);

//     return GestureDetector(
//       onTap: isPdf && widget.onPdfTap != null
//           ? () => widget.onPdfTap!(file.fileUrl, file.fileName)
//           : null,
//       child: Container(
//         margin: EdgeInsets.only(bottom: responsive.getSpacing(8)),
//         padding: EdgeInsets.symmetric(
//           horizontal: responsive.getSpacing(12),
//           vertical: responsive.getSpacing(10),
//         ),
//         decoration: BoxDecoration(
//           color: _bgCard,
//           borderRadius: BorderRadius.circular(12),
//           border: Border.all(color: _borderColor.withOpacity(0.15)),
//         ),
//         child: Row(
//           children: [
//             // File type icon pill
//             Container(
//               padding: const EdgeInsets.all(7),
//               decoration: BoxDecoration(
//                 color: _getFileColor(file.fileType).withOpacity(0.12),
//                 borderRadius: BorderRadius.circular(8),
//               ),
//               child: Icon(
//                 _getFileIcon(file.fileType),
//                 color: _getFileColor(file.fileType),
//                 size: responsive.getIconSize(18),
//               ),
//             ),
//             SizedBox(width: responsive.getSpacing(12)),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     file.fileName,
//                     overflow: TextOverflow.ellipsis,
//                     style: TextStyle(
//                       fontSize: responsive.getFontSize(13),
//                       fontWeight: FontWeight.w600,
//                       color: isPdf && widget.onPdfTap != null
//                           ? _accentBlue
//                           : _textPrimary,
//                       decoration: isPdf && widget.onPdfTap != null
//                           ? TextDecoration.underline
//                           : null,
//                     ),
//                   ),
//                   SizedBox(height: responsive.getSpacing(2)),
//                   Text(
//                     _formatFileSize(size),
//                     style: TextStyle(
//                       fontSize: responsive.getFontSize(11),
//                       color: _textMuted,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             GestureDetector(
//               onTap: () => _confirmDeleteFile(file),
//               child: Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
//                 child: Icon(
//                   Icons.delete_outline,
//                   color: const Color(0xFFEF4444),
//                   size: responsive.getIconSize(19),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // ── Dialogs ───────────────────────────────────────────────────────────────

//   Future<String?> _showFileTypeDialog() async {
//     return showDialog<String>(
//       context: context,
//       builder: (_) => AlertDialog(
//         backgroundColor: _bgCard,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//         title: const Text(
//           'Select File Type',
//           style: TextStyle(
//             color: _textPrimary,
//             fontWeight: FontWeight.w600,
//             fontSize: 16,
//           ),
//         ),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             _fileTypeOption(
//               icon: Icons.image_outlined,
//               color: const Color(0xFF10B981),
//               label: 'Images',
//               subtitle: 'JPG, PNG files',
//               value: 'images',
//             ),
//             _fileTypeOption(
//               icon: Icons.videocam_outlined,
//               color: const Color(0xFF8B5CF6),
//               label: 'Videos',
//               subtitle: 'MP4, MOV files',
//               value: 'video',
//             ),
//             _fileTypeOption(
//               icon: Icons.picture_as_pdf_outlined,
//               color: const Color(0xFFEF4444),
//               label: 'Documents',
//               subtitle: 'PDF, DOC files',
//               value: 'documents',
//             ),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('Cancel', style: TextStyle(color: _textSecond)),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _fileTypeOption({
//     required IconData icon,
//     required Color color,
//     required String label,
//     required String subtitle,
//     required String value,
//   }) {
//     return GestureDetector(
//       onTap: () => Navigator.pop(context, value),
//       child: Container(
//         margin: const EdgeInsets.only(bottom: 8),
//         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//         decoration: BoxDecoration(
//           color: _bgItem,
//           borderRadius: BorderRadius.circular(12),
//           border: Border.all(color: _borderColor.withOpacity(0.12)),
//         ),
//         child: Row(
//           children: [
//             Container(
//               padding: const EdgeInsets.all(7),
//               decoration: BoxDecoration(
//                 color: color.withOpacity(0.12),
//                 borderRadius: BorderRadius.circular(8),
//               ),
//               child: Icon(icon, color: color, size: 18),
//             ),
//             const SizedBox(width: 12),
//             Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   label,
//                   style: const TextStyle(
//                     fontSize: 14,
//                     fontWeight: FontWeight.w600,
//                     color: _textPrimary,
//                   ),
//                 ),
//                 Text(
//                   subtitle,
//                   style: const TextStyle(fontSize: 11, color: _textMuted),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   void _confirmDeleteFile(UploadedFile file) {
//     showDialog(
//       context: context,
//       builder: (_) => AlertDialog(
//         backgroundColor: _bgCard,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//         title: const Text(
//           'Delete File',
//           style: TextStyle(
//             color: _textPrimary,
//             fontWeight: FontWeight.w600,
//             fontSize: 16,
//           ),
//         ),
//         content: Text(
//           'Are you sure you want to delete "${file.fileName}"?',
//           style: const TextStyle(fontSize: 14, color: _textSecond),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('Cancel', style: TextStyle(color: _textSecond)),
//           ),
//           GestureDetector(
//             onTap: () {
//               Navigator.pop(context);
//               _deleteFile(file);
//             },
//             child: Container(
//               padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//               decoration: BoxDecoration(
//                 gradient: const LinearGradient(
//                   begin: Alignment.topCenter,
//                   end: Alignment.bottomCenter,
//                   colors: [Color(0xFFEF4444), Color(0xFFFCA5A5)],
//                 ),
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               child: const Text(
//                 'Delete',
//                 style: TextStyle(
//                   color: Colors.white,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ── Business logic (unchanged) ────────────────────────────────────────────

//   Future<void> _pickAndUploadFiles() async {
//     try {
//       final choice = await _showFileTypeDialog();
//       if (choice == null) return;

//       List<File> selectedFiles = [];

//       if (choice == 'images') {
//         final picker = ImagePicker();
//         final images = await picker.pickMultiImage(imageQuality: 70);
//         selectedFiles = images.map((x) => File(x.path)).toList();
//       } else if (choice == 'video') {
//         final picker = ImagePicker();
//         final XFile? video = await picker.pickVideo(
//           source: ImageSource.gallery,
//           maxDuration: const Duration(minutes: 10),
//         );
//         if (video != null) selectedFiles = [File(video.path)];
//       } else if (choice == 'documents') {
//         final result = await FilePicker.platform.pickFiles(
//           type: FileType.custom,
//           allowedExtensions: widget.allowedExtensions,
//           allowMultiple: true,
//         );
//         if (result != null) {
//           selectedFiles = result.paths
//               .whereType<String>()
//               .map((p) => File(p))
//               .toList();
//         }
//       }

//       if (selectedFiles.isNotEmpty) await _uploadFiles(selectedFiles);
//     } catch (e) {
//       if (!mounted) return;
//       ToastHelper.showError(
//         ErrorHelper.getSiteMeasurementError(e.toString(), null),
//       );
//     }
//   }

//   Future<void> _uploadFiles(List<File> files) async {
//     if (!mounted) return;
//     setState(() => _uploading = true);
//     bool hasUploadErrors = false;

//     try {
//       for (final file in files) {
//         if (!mounted) return;
//         ApiResponse<Map<String, dynamic>> response;

//         if (widget.sectionName == 'site_measurement') {
//           if (widget.formId == null) {
//             ToastHelper.showError(
//               'Site measurement form not found. Please refresh and try again.',
//             );
//             return;
//           }
//           final checkResponse = await ApiService.getSiteMeasurement(
//             projectId: widget.projectId,
//           );
//           String siteMeasurementId;
//           if (!checkResponse.success ||
//               checkResponse.data == null ||
//               checkResponse.data!.isEmpty) {
//             final createResponse = await ApiService.createSiteMeasurement(
//               projectId: widget.projectId,
//               siteDetails: {},
//             );
//             siteMeasurementId = createResponse.data?['_id'] ?? widget.formId!;
//           } else {
//             siteMeasurementId = checkResponse.data!['_id'];
//           }
//           response = await SiteMeasurementService.uploadFiles(
//             projectId: widget.projectId,
//             formId: siteMeasurementId,
//             files: [file],
//           );
//         } else if (widget.sectionName != null) {
//           response = await RequirementFormService.uploadFilesToSection(
//             projectId: widget.projectId,
//             sectionName: widget.sectionName!,
//             files: [file],
//           );
//         } else if (widget.formId != null) {
//           response = await RequirementFormService.uploadMultipleFiles(
//             projectId: widget.projectId,
//             formId: widget.formId!,
//             files: [file],
//           );
//         } else {
//           ToastHelper.showError('Upload configuration error.');
//           return;
//         }

//         if (!response.success) {
//           if (!mounted) return;
//           ToastHelper.showError(
//             ErrorHelper.getSiteMeasurementError(
//               response.message,
//               response.statusCode,
//             ),
//           );
//           hasUploadErrors = true;
//           break;
//         }
//       }

//       if (!mounted) return;
//       if (!hasUploadErrors) {
//         ToastHelper.showSuccess('Files uploaded successfully');
//         await _refreshFileList();
//       }
//     } catch (e) {
//       if (!mounted) return;
//       ToastHelper.showError(
//         ErrorHelper.getSiteMeasurementError(e.toString(), null),
//       );
//     } finally {
//       if (!mounted) return;
//       setState(() => _uploading = false);
//     }
//   }

//   Future<void> _refreshFileList() async {
//     try {
//       if (widget.sectionName == 'site_measurement') {
//         final response = await ApiService.getSiteMeasurement(
//           projectId: widget.projectId,
//         );
//         if (!mounted) return;
//         if (response.success && response.data != null) {
//           final data = response.data!;
//           List<UploadedFile> uploads = [];
//           if (data['uploads'] != null && data['uploads'] is List) {
//             uploads = (data['uploads'] as List)
//                 .where((item) => item != null && item is Map)
//                 .map((f) {
//                   try {
//                     return UploadedFile.fromMap(
//                       Map<String, dynamic>.from(f as Map),
//                     );
//                   } catch (_) {
//                     return null;
//                   }
//                 })
//                 .whereType<UploadedFile>()
//                 .toList();
//           }
//           if (!mounted) return;
//           setState(() => _files = uploads);
//           widget.onFilesUpdated(uploads);
//         }
//       } else {
//         final response = await RequirementFormService.getRequirementForm(
//           projectId: widget.projectId,
//         );
//         if (!mounted) return;
//         if (response.success && response.data != null) {
//           final formData = response.data!;
//           if (widget.sectionName != null) {
//             final rooms = (formData['rooms'] as List?) ?? [];
//             Map<String, dynamic>? room;
//             for (final r in rooms) {
//               final m = r is Map ? Map<String, dynamic>.from(r as Map) : null;
//               if (m != null && m['roomName'] == widget.sectionName) {
//                 room = m;
//                 break;
//               }
//             }
//             if (room != null) {
//               final roomFiles = ((room['uploads'] as List?) ?? [])
//                   .whereType<Map>()
//                   .map(
//                     (f) => UploadedFile.fromMap(Map<String, dynamic>.from(f)),
//                   )
//                   .toList();
//               if (!mounted) return;
//               setState(() => _files = roomFiles);
//               widget.onFilesUpdated(roomFiles);
//             } else {
//               if (!mounted) return;
//               setState(() => _files = []);
//               widget.onFilesUpdated([]);
//             }
//           } else {
//             final commonFiles = ((formData['uploads'] as List?) ?? [])
//                 .whereType<Map>()
//                 .map((f) => UploadedFile.fromMap(Map<String, dynamic>.from(f)))
//                 .toList();
//             if (!mounted) return;
//             setState(() => _files = commonFiles);
//             widget.onFilesUpdated(commonFiles);
//           }
//         }
//       }
//     } catch (_) {
//       if (!mounted) return;
//       widget.onFilesUpdated(_files);
//     }
//   }

//   void refreshFiles() => _refreshFileList();

//   Future<void> _deleteFile(UploadedFile file) async {
//     try {
//       ApiResponse<Map<String, dynamic>> response;
//       if (widget.sectionName == 'site_measurement') {
//         response = await ApiService.deleteSiteMeasurementFile(
//           projectId: widget.projectId,
//           uploadId: file.id,
//         );
//       } else if (widget.sectionName != null) {
//         response = await RequirementFormService.deleteFileFromSection(
//           projectId: widget.projectId,
//           sectionName: widget.sectionName!,
//           fileId: file.id,
//         );
//       } else {
//         response = await RequirementFormService.deleteUploadedFile(
//           projectId: widget.projectId,
//           fileId: file.id,
//         );
//       }

//       if (!mounted) return;
//       if (response.success) {
//         await _refreshFileList();
//         ToastHelper.showSuccess('File deleted successfully');
//       } else {
//         ToastHelper.showError(
//           ErrorHelper.getSiteMeasurementError(
//             response.message,
//             response.statusCode,
//           ),
//         );
//       }
//     } catch (e) {
//       if (!mounted) return;
//       ToastHelper.showError(
//         ErrorHelper.getSiteMeasurementError(e.toString(), null),
//       );
//     }
//   }

//   void _showFullImage(UploadedFile file) {
//     if (_isVideoFile(file.fileType)) {
//       Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (_) =>
//               VideoViewerPage(videoUrl: file.fileUrl, title: file.fileName),
//         ),
//       );
//     } else {
//       showDialog(
//         context: context,
//         builder: (_) => Dialog(
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               AppBar(
//                 title: Text(
//                   file.fileName,
//                   style: const TextStyle(fontSize: 14),
//                 ),
//                 leading: IconButton(
//                   icon: const Icon(Icons.close),
//                   onPressed: () => Navigator.pop(context),
//                 ),
//               ),
//               Flexible(
//                 child: InteractiveViewer(
//                   child: Image.network(file.fileUrl, fit: BoxFit.contain),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       );
//     }
//   }

//   // ── Helpers ───────────────────────────────────────────────────────────────

//   bool _isImageFile(String t) {
//     final s = t.toLowerCase();
//     return s.contains('image') || ['jpg', 'jpeg', 'png', 'gif'].contains(s);
//   }

//   bool _isVideoFile(String t) {
//     final s = t.toLowerCase();
//     return s.contains('video') || ['mp4', 'mov', 'avi'].contains(s);
//   }

//   bool _isPdfFile(String t) {
//     final s = t.toLowerCase();
//     return s.contains('pdf') || s == 'pdf';
//   }

//   IconData _getIconForTitle(String title) {
//     final t = title.toLowerCase();
//     if (t.contains('image')) return Icons.image_outlined;
//     if (t.contains('video')) return Icons.videocam_outlined;
//     if (t.contains('document') || t.contains('pdf'))
//       return Icons.description_outlined;
//     return Icons.attach_file_rounded;
//   }

//   IconData _getFileIcon(String fileType) {
//     final t = fileType.toLowerCase();
//     if (t.contains('image') || ['jpg', 'jpeg', 'png', 'gif'].contains(t))
//       return Icons.image_outlined;
//     if (t.contains('video') || ['mp4', 'mov', 'avi'].contains(t))
//       return Icons.videocam_outlined;
//     if (t.contains('pdf') || t == 'pdf') return Icons.picture_as_pdf_outlined;
//     return Icons.description_outlined;
//   }

//   Color _getFileColor(String fileType) {
//     return _accentBlue; // ✅ all use theme blue
//   }

//   String _formatFileSize(int bytes) {
//     if (bytes < 1024) return '$bytes B';
//     if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
//     return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
//   }
// }
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vertical_living/models/room_item.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/services/project/requirement_form_service.dart';
import 'package:vertical_living/services/site_measurement_service.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/utils/error_helper.dart';
import 'package:vertical_living/widgets/video_viewer_page.dart';
import 'package:vertical_living/theme/app_colors.dart'; // ✅ import global theme

class FileUploadWidget extends StatefulWidget {
  final String projectId;
  final String? formId;
  final String? sectionName;
  final List<UploadedFile> initialFiles;
  final Function(List<UploadedFile>) onFilesUpdated;
  final String title;
  final List<String> allowedExtensions;
  final Function(String, String)? onPdfTap;

  const FileUploadWidget({
    Key? key,
    required this.projectId,
    this.formId,
    this.sectionName,
    required this.initialFiles,
    required this.onFilesUpdated,
    required this.title,
    this.allowedExtensions = const ['jpg', 'jpeg', 'png', 'pdf', 'mp4', 'mov'],
    this.onPdfTap,
  }) : super(key: key);

  @override
  State<FileUploadWidget> createState() => _FileUploadWidgetState();
}

class _FileUploadWidgetState extends State<FileUploadWidget> {
  List<UploadedFile> _files = [];
  bool _uploading = false;

  @override
  void initState() {
    super.initState();
    _files = List<UploadedFile>.from(widget.initialFiles);
    WidgetsBinding.instance.addPostFrameCallback((_) => _refreshFileList());
  }

  // ── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.15)),
        boxShadow: [
          BoxShadow(
            color: AppColors.accentBlue.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: EdgeInsets.all(responsive.getSpacing(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header ────────────────────────────────────────────────────
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: AppColors.gradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Icon(
                    _getIconForTitle(widget.title),
                    color: Colors.white,
                    size: responsive.getIconSize(20),
                  ),
                ),
              ),

              SizedBox(width: responsive.getSpacing(12)),

              Expanded(
                child: Text(
                  widget.title,
                  style: TextStyle(
                    fontSize: responsive.getFontSize(15),
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),

              // Upload button
              GestureDetector(
                onTap: _uploading ? null : _pickAndUploadFiles,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    gradient: _uploading ? null : AppColors.gradient,
                    color: _uploading
                        ? AppColors.accentBlue.withOpacity(0.12)
                        : null,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: _uploading
                      ? SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.accentBlue,
                            ),
                          ),
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.upload_rounded,
                              color: Colors.white,
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Upload',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: responsive.getFontSize(13),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ],
          ),

          SizedBox(height: responsive.getSpacing(16)),

          // ── States ────────────────────────────────────────────────────
          if (_uploading)
            _buildUploadingState(responsive)
          else if (_files.isEmpty)
            _buildEmptyState(responsive)
          else
            _buildFilesByType(responsive),
        ],
      ),
    );
  }

  // ── Uploading state ───────────────────────────────────────────────────────
  Widget _buildUploadingState(ResponsiveHelper responsive) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: responsive.getSpacing(32)),
      decoration: BoxDecoration(
        color: AppColors.bgItem,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          SizedBox(
            width: 32,
            height: 32,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.accentBlue,
              ),
            ),
          ),
          SizedBox(height: responsive.getSpacing(12)),
          Text(
            'Uploading files...',
            style: TextStyle(
              fontSize: responsive.getFontSize(14),
              fontWeight: FontWeight.w600,
              color: AppColors.accentBlue,
            ),
          ),
          SizedBox(height: responsive.getSpacing(4)),
          Text(
            'Please wait while your files are being uploaded',
            style: TextStyle(
              fontSize: responsive.getFontSize(12),
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  // ── Empty state ───────────────────────────────────────────────────────────
  Widget _buildEmptyState(ResponsiveHelper responsive) {
    return GestureDetector(
      onTap: _uploading ? null : _pickAndUploadFiles,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: responsive.getSpacing(32)),
        decoration: BoxDecoration(
          color: AppColors.bgItem,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.borderColor.withOpacity(0.15)),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.cloud_upload_outlined,
                color: Colors.white,
                size: 28,
              ),
            ),
            SizedBox(height: responsive.getSpacing(12)),
            Text(
              'No files uploaded yet',
              style: TextStyle(
                fontSize: responsive.getFontSize(14),
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: responsive.getSpacing(4)),
            Text(
              'Tap here to upload',
              style: TextStyle(
                fontSize: responsive.getFontSize(12),
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Files by type ─────────────────────────────────────────────────────────
  Widget _buildFilesByType(ResponsiveHelper responsive) {
    final images = _files.where((f) => _isImageFile(f.fileType)).toList();
    final videos = _files.where((f) => _isVideoFile(f.fileType)).toList();
    final pdfs = _files.where((f) => _isPdfFile(f.fileType)).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (images.isNotEmpty) ...[
          _buildFileTypeSection(
            responsive,
            'Images',
            images,
            Icons.image_outlined,
          ),
          SizedBox(height: responsive.getSpacing(12)),
        ],
        if (videos.isNotEmpty) ...[
          _buildFileTypeSection(
            responsive,
            'Videos',
            videos,
            Icons.videocam_outlined,
          ),
          SizedBox(height: responsive.getSpacing(12)),
        ],
        if (pdfs.isNotEmpty)
          _buildFileTypeSection(
            responsive,
            'PDFs',
            pdfs,
            Icons.picture_as_pdf_outlined,
          ),
      ],
    );
  }

  // ── color param removed — always uses AppColors.accentBlue ───────────────
  Widget _buildFileTypeSection(
    ResponsiveHelper responsive,
    String title,
    List<UploadedFile> files,
    IconData icon,
  ) {
    final isImage = title == 'Images';
    final isVideo = title == 'Videos';

    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgItem,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.12)),
      ),
      padding: EdgeInsets.all(responsive.getSpacing(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.accentBlue.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  color: AppColors.accentBlue,
                  size: responsive.getIconSize(16),
                ),
              ),
              SizedBox(width: responsive.getSpacing(8)),
              Text(
                '$title (${files.length})',
                style: TextStyle(
                  fontSize: responsive.getFontSize(13),
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          SizedBox(height: responsive.getSpacing(10)),

          if (isImage || isVideo)
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: responsive.getSpacing(8),
                mainAxisSpacing: responsive.getSpacing(8),
                childAspectRatio: 1,
              ),
              itemCount: files.length,
              itemBuilder: (context, index) =>
                  _buildGalleryItem(files[index], responsive, isVideo),
            )
          else
            ...files.map((file) => _buildFileItem(file, responsive)),
        ],
      ),
    );
  }

  // ── Gallery item ──────────────────────────────────────────────────────────
  Widget _buildGalleryItem(
    UploadedFile file,
    ResponsiveHelper responsive,
    bool isVideo,
  ) {
    return GestureDetector(
      onTap: () => _showFullImage(file),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.borderColor.withOpacity(0.15),
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(11),
              child: isVideo
                  ? Container(
                      color: AppColors.bgItem,
                      child: Icon(
                        Icons.videocam_outlined,
                        color: AppColors.accentBlue,
                        size: responsive.getIconSize(32),
                      ),
                    )
                  : Image.network(
                      file.fileUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: AppColors.bgItem,
                        child: Icon(
                          _getFileIcon(file.fileType),
                          color: AppColors.accentBlue,
                          size: responsive.getIconSize(32),
                        ),
                      ),
                    ),
            ),
          ),
          if (isVideo)
            Center(
              child: Container(
                padding: EdgeInsets.all(responsive.getSpacing(8)),
                decoration: BoxDecoration(
                  gradient: AppColors.gradient,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: responsive.getIconSize(22),
                ),
              ),
            ),
          // Delete badge
          Positioned(
            top: 4,
            right: 4,
            child: GestureDetector(
              onTap: () => _confirmDeleteFile(file),
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  gradient: AppColors.gradient,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.close,
                  color: Colors.white,
                  size: responsive.getIconSize(14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── PDF / doc file row ────────────────────────────────────────────────────
  Widget _buildFileItem(UploadedFile file, ResponsiveHelper responsive) {
    final size = file.fileSize is int
        ? file.fileSize as int
        : (file.fileSize is num ? (file.fileSize as num).toInt() : 0);
    final isPdf = _isPdfFile(file.fileType);

    return GestureDetector(
      onTap: isPdf && widget.onPdfTap != null
          ? () => widget.onPdfTap!(file.fileUrl, file.fileName)
          : null,
      child: Container(
        margin: EdgeInsets.only(bottom: responsive.getSpacing(8)),
        padding: EdgeInsets.symmetric(
          horizontal: responsive.getSpacing(12),
          vertical: responsive.getSpacing(10),
        ),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.borderColor.withOpacity(0.15)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: AppColors.accentBlue.withOpacity(0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                _getFileIcon(file.fileType),
                color: AppColors.accentBlue,
                size: responsive.getIconSize(18),
              ),
            ),
            SizedBox(width: responsive.getSpacing(12)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    file.fileName,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: responsive.getFontSize(13),
                      fontWeight: FontWeight.w600,
                      color: isPdf && widget.onPdfTap != null
                          ? AppColors.accentBlue
                          : AppColors.textPrimary,
                      decoration: isPdf && widget.onPdfTap != null
                          ? TextDecoration.underline
                          : null,
                    ),
                  ),
                  SizedBox(height: responsive.getSpacing(2)),
                  Text(
                    _formatFileSize(size),
                    style: TextStyle(
                      fontSize: responsive.getFontSize(11),
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: () => _confirmDeleteFile(file),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                child: Icon(
                  Icons.delete_outline,
                  color: AppColors.accentBlue,
                  size: responsive.getIconSize(19),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Dialogs ───────────────────────────────────────────────────────────────
  Future<String?> _showFileTypeDialog() async {
    return showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Select File Type',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _fileTypeOption(
              icon: Icons.image_outlined,
              label: 'Images',
              subtitle: 'JPG, PNG files',
              value: 'images',
            ),
            _fileTypeOption(
              icon: Icons.videocam_outlined,
              label: 'Videos',
              subtitle: 'MP4, MOV files',
              value: 'video',
            ),
            _fileTypeOption(
              icon: Icons.picture_as_pdf_outlined,
              label: 'Documents',
              subtitle: 'PDF, DOC files',
              value: 'documents',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.textSecond),
            ),
          ),
        ],
      ),
    );
  }

  // ── color param removed ───────────────────────────────────────────────────
  Widget _fileTypeOption({
    required IconData icon,
    required String label,
    required String subtitle,
    required String value,
  }) {
    return GestureDetector(
      onTap: () => Navigator.pop(context, value),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.bgItem,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.borderColor.withOpacity(0.12)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: AppColors.accentBlue.withOpacity(0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: AppColors.accentBlue, size: 18),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDeleteFile(UploadedFile file) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Delete File',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        content: Text(
          'Are you sure you want to delete "${file.fileName}"?',
          style: const TextStyle(fontSize: 14, color: AppColors.textSecond),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.textSecond),
            ),
          ),
          GestureDetector(
            onTap: () {
              Navigator.pop(context);
              _deleteFile(file);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'Delete',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Business logic (unchanged) ────────────────────────────────────────────
  Future<void> _pickAndUploadFiles() async {
    try {
      final choice = await _showFileTypeDialog();
      if (choice == null) return;

      List<File> selectedFiles = [];

      if (choice == 'images') {
        final picker = ImagePicker();
        final images = await picker.pickMultiImage(imageQuality: 70);
        selectedFiles = images.map((x) => File(x.path)).toList();
      } else if (choice == 'video') {
        final picker = ImagePicker();
        final XFile? video = await picker.pickVideo(
          source: ImageSource.gallery,
          maxDuration: const Duration(minutes: 10),
        );
        if (video != null) selectedFiles = [File(video.path)];
      } else if (choice == 'documents') {
        final result = await FilePicker.platform.pickFiles(
          type: FileType.custom,
          allowedExtensions: widget.allowedExtensions,
          allowMultiple: true,
        );
        if (result != null) {
          selectedFiles = result.paths
              .whereType<String>()
              .map((p) => File(p))
              .toList();
        }
      }

      if (selectedFiles.isNotEmpty) await _uploadFiles(selectedFiles);
    } catch (e) {
      if (!mounted) return;
      ToastHelper.showError(
        ErrorHelper.getSiteMeasurementError(e.toString(), null),
      );
    }
  }

  Future<void> _uploadFiles(List<File> files) async {
    if (!mounted) return;
    setState(() => _uploading = true);
    bool hasUploadErrors = false;

    try {
      for (final file in files) {
        if (!mounted) return;
        ApiResponse<Map<String, dynamic>> response;

        if (widget.sectionName == 'site_measurement') {
          if (widget.formId == null) {
            ToastHelper.showError(
              'Site measurement form not found. Please refresh and try again.',
            );
            return;
          }
          final checkResponse = await ApiService.getSiteMeasurement(
            projectId: widget.projectId,
          );
          String siteMeasurementId;
          if (!checkResponse.success ||
              checkResponse.data == null ||
              checkResponse.data!.isEmpty) {
            final createResponse = await ApiService.createSiteMeasurement(
              projectId: widget.projectId,
              siteDetails: {},
            );
            siteMeasurementId = createResponse.data?['_id'] ?? widget.formId!;
          } else {
            siteMeasurementId = checkResponse.data!['_id'];
          }
          response = await SiteMeasurementService.uploadFiles(
            projectId: widget.projectId,
            formId: siteMeasurementId,
            files: [file],
          );
        } else if (widget.sectionName != null) {
          response = await RequirementFormService.uploadFilesToSection(
            projectId: widget.projectId,
            sectionName: widget.sectionName!,
            files: [file],
          );
        } else if (widget.formId != null) {
          response = await RequirementFormService.uploadMultipleFiles(
            projectId: widget.projectId,
            formId: widget.formId!,
            files: [file],
          );
        } else {
          ToastHelper.showError('Upload configuration error.');
          return;
        }

        if (!response.success) {
          if (!mounted) return;
          ToastHelper.showError(
            ErrorHelper.getSiteMeasurementError(
              response.message,
              response.statusCode,
            ),
          );
          hasUploadErrors = true;
          break;
        }
      }

      if (!mounted) return;
      if (!hasUploadErrors) {
        ToastHelper.showSuccess('Files uploaded successfully');
        await _refreshFileList();
      }
    } catch (e) {
      if (!mounted) return;
      ToastHelper.showError(
        ErrorHelper.getSiteMeasurementError(e.toString(), null),
      );
    } finally {
      if (!mounted) return;
      setState(() => _uploading = false);
    }
  }

  Future<void> _refreshFileList() async {
    try {
      if (widget.sectionName == 'site_measurement') {
        final response = await ApiService.getSiteMeasurement(
          projectId: widget.projectId,
        );
        if (!mounted) return;
        if (response.success && response.data != null) {
          final data = response.data!;
          List<UploadedFile> uploads = [];
          if (data['uploads'] != null && data['uploads'] is List) {
            uploads = (data['uploads'] as List)
                .where((item) => item != null && item is Map)
                .map((f) {
                  try {
                    return UploadedFile.fromMap(
                      Map<String, dynamic>.from(f as Map),
                    );
                  } catch (_) {
                    return null;
                  }
                })
                .whereType<UploadedFile>()
                .toList();
          }
          if (!mounted) return;
          setState(() => _files = uploads);
          widget.onFilesUpdated(uploads);
        }
      } else {
        final response = await RequirementFormService.getRequirementForm(
          projectId: widget.projectId,
        );
        if (!mounted) return;
        if (response.success && response.data != null) {
          final formData = response.data!;
          if (widget.sectionName != null) {
            final rooms = (formData['rooms'] as List?) ?? [];
            Map<String, dynamic>? room;
            for (final r in rooms) {
              final m = r is Map ? Map<String, dynamic>.from(r as Map) : null;
              if (m != null && m['roomName'] == widget.sectionName) {
                room = m;
                break;
              }
            }
            if (room != null) {
              final roomFiles = ((room['uploads'] as List?) ?? [])
                  .whereType<Map>()
                  .map(
                    (f) => UploadedFile.fromMap(Map<String, dynamic>.from(f)),
                  )
                  .toList();
              if (!mounted) return;
              setState(() => _files = roomFiles);
              widget.onFilesUpdated(roomFiles);
            } else {
              if (!mounted) return;
              setState(() => _files = []);
              widget.onFilesUpdated([]);
            }
          } else {
            final commonFiles = ((formData['uploads'] as List?) ?? [])
                .whereType<Map>()
                .map((f) => UploadedFile.fromMap(Map<String, dynamic>.from(f)))
                .toList();
            if (!mounted) return;
            setState(() => _files = commonFiles);
            widget.onFilesUpdated(commonFiles);
          }
        }
      }
    } catch (_) {
      if (!mounted) return;
      widget.onFilesUpdated(_files);
    }
  }

  void refreshFiles() => _refreshFileList();

  Future<void> _deleteFile(UploadedFile file) async {
    try {
      ApiResponse<Map<String, dynamic>> response;
      if (widget.sectionName == 'site_measurement') {
        response = await ApiService.deleteSiteMeasurementFile(
          projectId: widget.projectId,
          uploadId: file.id,
        );
      } else if (widget.sectionName != null) {
        response = await RequirementFormService.deleteFileFromSection(
          projectId: widget.projectId,
          sectionName: widget.sectionName!,
          fileId: file.id,
        );
      } else {
        response = await RequirementFormService.deleteUploadedFile(
          projectId: widget.projectId,
          fileId: file.id,
        );
      }

      if (!mounted) return;
      if (response.success) {
        await _refreshFileList();
        ToastHelper.showSuccess('File deleted successfully');
      } else {
        ToastHelper.showError(
          ErrorHelper.getSiteMeasurementError(
            response.message,
            response.statusCode,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ToastHelper.showError(
        ErrorHelper.getSiteMeasurementError(e.toString(), null),
      );
    }
  }

  void _showFullImage(UploadedFile file) {
    if (_isVideoFile(file.fileType)) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              VideoViewerPage(videoUrl: file.fileUrl, title: file.fileName),
        ),
      );
    } else {
      showDialog(
        context: context,
        builder: (_) => Dialog(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppBar(
                title: Text(
                  file.fileName,
                  style: const TextStyle(fontSize: 14),
                ),
                leading: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              Flexible(
                child: InteractiveViewer(
                  child: Image.network(file.fileUrl, fit: BoxFit.contain),
                ),
              ),
            ],
          ),
        ),
      );
    }
  }

  // ── Helpers ───────────────────────────────────────────────────────────────
  bool _isImageFile(String t) {
    final s = t.toLowerCase();
    return s.contains('image') || ['jpg', 'jpeg', 'png', 'gif'].contains(s);
  }

  bool _isVideoFile(String t) {
    final s = t.toLowerCase();
    return s.contains('video') || ['mp4', 'mov', 'avi'].contains(s);
  }

  bool _isPdfFile(String t) {
    final s = t.toLowerCase();
    return s.contains('pdf') || s == 'pdf';
  }

  IconData _getIconForTitle(String title) {
    final t = title.toLowerCase();
    if (t.contains('image')) return Icons.image_outlined;
    if (t.contains('video')) return Icons.videocam_outlined;
    if (t.contains('document') || t.contains('pdf'))
      return Icons.description_outlined;
    return Icons.attach_file_rounded;
  }

  IconData _getFileIcon(String fileType) {
    final t = fileType.toLowerCase();
    if (t.contains('image') || ['jpg', 'jpeg', 'png', 'gif'].contains(t))
      return Icons.image_outlined;
    if (t.contains('video') || ['mp4', 'mov', 'avi'].contains(t))
      return Icons.videocam_outlined;
    if (t.contains('pdf') || t == 'pdf') return Icons.picture_as_pdf_outlined;
    return Icons.description_outlined;
  }

  // ── All colors now from AppColors ─────────────────────────────────────────
  Color _getFileColor(String fileType) => AppColors.accentBlue;

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
