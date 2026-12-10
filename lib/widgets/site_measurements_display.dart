import 'package:flutter/material.dart';
import 'package:vertical_living/utils/responsive_helper.dart';

class SiteMeasurementsDisplay extends StatelessWidget {
  final Map<String, dynamic> siteMeasurements;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback? onTap;
  final bool showActions;

  const SiteMeasurementsDisplay({
    Key? key,
    required this.siteMeasurements,
    required this.onEdit,
    required this.onDelete,
    this.onTap,
    this.showActions = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final data = siteMeasurements['siteDetails'] ?? siteMeasurements;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// 🔹 HEADER
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Site Measurements',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
                if (onTap != null)
                  const Icon(Icons.arrow_forward_ios, size: 14),
              ],
            ),

            const SizedBox(height: 10),

            /// 🔹 ACTION BUTTONS (OPTIONAL)
            if (showActions)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ElevatedButton(onPressed: onEdit, child: const Text('Edit')),
                  ElevatedButton(
                    onPressed: onDelete,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                    ),
                    child: const Text('Delete'),
                  ),
                ],
              ),

            const SizedBox(height: 12),

            /// 🔹 DETAILS GRID
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                  _buildRow(
                    'Total Plot Area',
                    '${data['totalPlotAreaSqFt'] ?? '-'} sq.ft',
                    'Built-up Area',
                    '${data['builtUpAreaSqFt'] ?? '-'} sq.ft',
                  ),
                  _divider(),
                  _buildRow(
                    'Road Facing',
                    data['roadFacing'] == true ? 'Yes' : 'Not mentioned',
                    'Floors',
                    '${data['numberOfFloors'] ?? '-'}',
                  ),
                  _divider(),
                  _buildRow(
                    'Slope',
                    data['hasSlope'] == true ? 'Yes' : 'No',
                    'Boundary Wall',
                    data['boundaryWallExists'] == true ? 'Yes' : 'No',
                  ),
                  _divider(),
                  _buildFullRow(
                    'Additional Notes',
                    data['additionalNotes'] ?? '-',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 🔹 TWO COLUMN ROW
  Widget _buildRow(String title1, String value1, String title2, String value2) {
    return Row(
      children: [
        Expanded(child: _buildItem(title1, value1)),
        const SizedBox(width: 12),
        Expanded(child: _buildItem(title2, value2)),
      ],
    );
  }

  /// 🔹 SINGLE FULL ROW
  Widget _buildFullRow(String title, String value) {
    return Row(children: [Expanded(child: _buildItem(title, value))]);
  }

  /// 🔹 ITEM
  Widget _buildItem(String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF2563EB),
          ),
        ),
      ],
    );
  }

  Widget _divider() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Divider(height: 1),
    );
  }
}
