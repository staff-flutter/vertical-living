import 'package:flutter/material.dart';
import 'package:vertical_living/utils/image_helper.dart';
import 'package:vertical_living/utils/responsive_helper.dart';

class WorkReportCard extends StatelessWidget {
  final Map<String, dynamic> report;
  final VoidCallback? onTap;

  const WorkReportCard({
    Key? key,
    required this.report,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    final images = _extractImages(report);
    
    return Card(
      margin: EdgeInsets.symmetric(
        horizontal: responsive.getSpacing(16),
        vertical: responsive.getSpacing(8),
      ),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.all(responsive.getSpacing(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with worker name and date
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      report['workerName'] ?? 'Unknown Worker',
                      style: TextStyle(
                        fontSize: responsive.getFontSize(16),
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1F2937),
                      ),
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: responsive.getSpacing(8),
                      vertical: responsive.getSpacing(4),
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2563EB).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _formatDate(report['date']),
                      style: TextStyle(
                        fontSize: responsive.getFontSize(12),
                        color: const Color(0xFF2563EB),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: responsive.getSpacing(12)),
              
              // Work details
              _buildDetailRow(
                'Place of Work',
                report['placeOfWork'] ?? 'Not specified',
                responsive,
              ),
              _buildDetailRow(
                'Work Done',
                report['workDone'] ?? 'Not specified',
                responsive,
              ),
              _buildDetailRow(
                'Shift',
                report['shiftDone'] ?? 'Not specified',
                responsive,
              ),
              
              SizedBox(height: responsive.getSpacing(12)),
              
              // Images section
              if (images.isNotEmpty) ...[
                Text(
                  'Images (${images.length})',
                  style: TextStyle(
                    fontSize: responsive.getFontSize(14),
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF374151),
                  ),
                ),
                SizedBox(height: responsive.getSpacing(8)),
                ImageHelper.buildImageGallery(
                  imageUrls: images,
                  itemWidth: 60,
                  itemHeight: 60,
                  maxImages: 4,
                ),
              ] else ...[
                Container(
                  padding: EdgeInsets.all(responsive.getSpacing(12)),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.image_not_supported,
                        color: Colors.grey[600],
                        size: responsive.getIconSize(20),
                      ),
                      SizedBox(width: responsive.getSpacing(8)),
                      Text(
                        'No images available',
                        style: TextStyle(
                          fontSize: responsive.getFontSize(12),
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, ResponsiveHelper responsive) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: responsive.getSpacing(2)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: TextStyle(
                fontSize: responsive.getFontSize(12),
                color: const Color(0xFF6B7280),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: responsive.getFontSize(12),
                color: const Color(0xFF1F2937),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<String> _extractImages(Map<String, dynamic> report) {
    final images = report['images'];
    if (images == null) return [];
    
    if (images is List) {
      return images
          .map((img) {
            if (img is Map && img.containsKey('url')) {
              return img['url'].toString();
            } else if (img is String) {
              return img;
            }
            return null;
          })
          .where((url) => url != null)
          .cast<String>()
          .toList();
    }
    
    return [];
  }

  String _formatDate(dynamic date) {
    if (date == null) return 'Unknown Date';
    
    try {
      DateTime dateTime;
      if (date is String) {
        dateTime = DateTime.parse(date);
      } else if (date is DateTime) {
        dateTime = date;
      } else {
        return 'Invalid Date';
      }
      
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    } catch (e) {
      return 'Invalid Date';
    }
  }
}