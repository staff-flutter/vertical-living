import 'package:flutter/material.dart';
import 'package:vertical_living/utils/responsive_helper.dart';

class SiteMeasurementsDisplay extends StatelessWidget {
  final Map<String, dynamic> siteMeasurements;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const SiteMeasurementsDisplay({
    Key? key,
    required this.siteMeasurements,
    required this.onEdit,
    required this.onDelete,
  }) : super(key: key);

  String _safeGetValue(Map<String, dynamic> data, String key, String defaultValue) {
    try {
      final value = data[key];
      return value?.toString() ?? defaultValue;
    } catch (e) {
      return defaultValue;
    }
  }

  bool _safeGetBool(Map<String, dynamic> data, String key, bool defaultValue) {
    try {
      final value = data[key];
      return value is bool ? value : defaultValue;
    } catch (e) {
      return defaultValue;
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    // Debug: Log the received data structure
    print('=== SiteMeasurementsDisplay Debug ===');
    print('siteMeasurements type: ${siteMeasurements.runtimeType}');
    print('siteMeasurements keys: ${siteMeasurements.keys}');
    print('siteMeasurements: $siteMeasurements');

    // Extract siteDetails from the nested structure with safety checks
    Map<String, dynamic> siteDetails;
    if (siteMeasurements is Map<String, dynamic>) {
      final nestedSiteDetails = siteMeasurements['siteDetails'];
      if (nestedSiteDetails is Map<String, dynamic>) {
        siteDetails = nestedSiteDetails;
      } else {
        // If no nested siteDetails, use the root level data
        siteDetails = siteMeasurements;
      }
    } else {
      // Fallback for unexpected data types
      siteDetails = {};
    }

    print('siteDetails type: ${siteDetails.runtimeType}');
    print('siteDetails keys: ${siteDetails.keys}');
    print('siteDetails: $siteDetails');
    print('======================================');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Site Measurements',
              style: TextStyle(
                fontSize: responsive.getFontSize(18),
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1F2937),
              ),
            ),
            Row(
              children: [
                ElevatedButton(
                  onPressed: onEdit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: responsive.getSpacing(16),
                      vertical: responsive.getSpacing(8),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Edit',
                    style: TextStyle(
                      fontSize: responsive.getFontSize(13),
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
                SizedBox(width: responsive.getSpacing(8)),
                ElevatedButton(
                  onPressed: onDelete,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: responsive.getSpacing(16),
                      vertical: responsive.getSpacing(8),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Delete',
                    style: TextStyle(
                      fontSize: responsive.getFontSize(13),
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),

        SizedBox(height: responsive.getSpacing(16)),

        // Details Grid
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: const Color(0xFFE5E7EB),
            ),
          ),
          padding: EdgeInsets.all(responsive.getSpacing(16)),
          child: Column(
            children: [
              // Row 1: Total Plot Area, Built-up Area, Road Facing
              Row(
                children: [
                  Expanded(
                    child: _buildDetailColumn(
                      responsive,
                      'Total Plot Area',
                      '${_safeGetValue(siteDetails, 'totalPlotAreaSqFt', 'N/A')} sq.ft',
                    ),
                  ),
                  Expanded(
                    child: _buildDetailColumn(
                      responsive,
                      'Built-up Area',
                      '${_safeGetValue(siteDetails, 'builtUpAreaSqFt', 'N/A')} sq.ft',
                    ),
                  ),
                  Expanded(
                    child: _buildDetailColumn(
                      responsive,
                      'Road Facing',
                      _safeGetBool(siteDetails, 'roadFacing', false)
                          ? 'Yes'
                          : 'Not mentioned',
                    ),
                  ),
                  Expanded(
                    child: _buildDetailColumn(
                      responsive,
                      'Number of Floors',
                      '${_safeGetValue(siteDetails, 'numberOfFloors', 'N/A')}',
                    ),
                  ),
                ],
              ),

              SizedBox(height: responsive.getSpacing(16)),

              // Divider
              Container(
                height: 1,
                color: const Color(0xFFE5E7EB),
              ),

              SizedBox(height: responsive.getSpacing(16)),

              // Row 2: Has Slope, Boundary Wall, Notes
              Row(
                children: [
                  Expanded(
                    child: _buildDetailColumn(
                      responsive,
                      'Is having Slope',
                      _safeGetBool(siteDetails, 'hasSlope', false) ? 'YES' : 'NO',
                    ),
                  ),
                  Expanded(
                    child: _buildDetailColumn(
                      responsive,
                      'Is Boundary Wall exists',
                      _safeGetBool(siteDetails, 'boundaryWallExists', false)
                          ? 'YES'
                          : 'NO',
                    ),
                  ),
                  Expanded(
                    child: _buildDetailColumn(
                      responsive,
                      'Additional Notes',
                      '${_safeGetValue(siteDetails, 'additionalNotes', 'Not mentioned')}',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
  Widget _buildDetailColumn(
      ResponsiveHelper responsive,
      String label,
      String value,
      ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: responsive.getFontSize(12),
            color: const Color(0xFF6B7280),
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: responsive.getSpacing(6)),
        Text(
          value,
          style: TextStyle(
            fontSize: responsive.getFontSize(14),
            fontWeight: FontWeight.w700,
            color: const Color(0xFF2563EB),
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}