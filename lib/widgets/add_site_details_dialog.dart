// import 'package:flutter/material.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';

// import 'package:vertical_living/utils/toast_helper.dart';

// import '../services/core/api_service_auth.dart';

// class AddSiteDetailsDialog extends StatefulWidget {
//   final String projectId;
//   final Function(Map<String, dynamic>) onSaved;
//   final Map<String, dynamic>? initialData;

//   const AddSiteDetailsDialog({
//     Key? key,
//     required this.projectId,
//     required this.onSaved, this.initialData,
//   }) : super(key: key);

//   @override
//   State<AddSiteDetailsDialog> createState() => _AddSiteDetailsDialogState();
// }

// class _AddSiteDetailsDialogState extends State<AddSiteDetailsDialog> {
//   late TextEditingController _totalPlotAreaController;
//   late TextEditingController _builtUpAreaController;
//   late TextEditingController _floorsController;
//   late TextEditingController _notesController;

//   bool _hasSlope = false;
//   bool _roadFacing = false;
//   bool _boundaryWallExists = false;
//   bool _isLoading = false;

//   @override
//   void initState() {
//     super.initState();
//     _totalPlotAreaController = TextEditingController();
//     _builtUpAreaController = TextEditingController();
//     _floorsController = TextEditingController();
//     _notesController = TextEditingController();

//     // Pre-fill with initial data if provided
//     if (widget.initialData != null) {
//       final data = widget.initialData!;
//       _totalPlotAreaController.text = _safeToString(data['totalPlotAreaSqFt']);
//       _builtUpAreaController.text = _safeToString(data['builtUpAreaSqFt']);
//       _floorsController.text = _safeToString(data['numberOfFloors']);
//       _notesController.text = _safeToString(data['additionalNotes']);
//       _hasSlope = data['hasSlope'] is bool ? data['hasSlope'] : false;
//       _boundaryWallExists = data['boundaryWallExists'] is bool ? data['boundaryWallExists'] : false;
//       _roadFacing = data['roadFacing'] == 'North' || data['roadFacing'] == true;
//     }
//   }

//   String _safeToString(dynamic value) {
//     if (value == null) return '';
//     return value.toString();
//   }

//   @override
//   void dispose() {
//     _totalPlotAreaController.dispose();
//     _builtUpAreaController.dispose();
//     _floorsController.dispose();
//     _notesController.dispose();
//     super.dispose();
//   }

//   Future<void> _saveSiteDetails() async {
//     // Validate inputs
//     if (_totalPlotAreaController.text.isEmpty ||
//         _builtUpAreaController.text.isEmpty ||
//         _floorsController.text.isEmpty) {
//       ToastHelper.showError('Please fill all required fields');
//       return;
//     }

//     setState(() => _isLoading = true);

//     final siteDetails = {
//       'totalPlotAreaSqFt': double.tryParse(_totalPlotAreaController.text) ?? 0.0,
//       'builtUpAreaSqFt': double.tryParse(_builtUpAreaController.text) ?? 0.0,
//       'numberOfFloors': int.tryParse(_floorsController.text) ?? 1,
//       'hasSlope': _hasSlope,
//       'roadFacing': _roadFacing,
//       'boundaryWallExists': _boundaryWallExists,
//       'additionalNotes': _notesController.text.trim(),
//     };

//     try {
//       final response = await ApiService.createSiteMeasurement(
//         projectId: widget.projectId,
//         siteDetails: siteDetails,
//       );

//       if (response.success) {
//         final dataToSave = response.data ?? siteDetails;

//         widget.onSaved(dataToSave);
//         if (mounted) Navigator.pop(context);
//       } else {

//         ToastHelper.showError(response.message.isNotEmpty ? response.message : 'Failed to save site details');
//       }
//     } catch (e, stackTrace) {

//       ToastHelper.showError('Error: ${e.toString()}');
//     } finally {
//       if (mounted) setState(() => _isLoading = false);
//     }
//   }
//   @override
//   Widget build(BuildContext context) {
//     final responsive = ResponsiveHelper(context);
//     return Dialog(
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(16),
//       ),
//       child: Container(
//         constraints: BoxConstraints(
//           maxHeight: MediaQuery
//               .of(context)
//               .size
//               .height * 0.85,
//         ),
//         child: SingleChildScrollView(
//           child: Padding(
//             padding: EdgeInsets.all(responsive.getSpacing(20)),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 // Header
//                 Text(
//                   'Site Measurements',
//                   style: TextStyle(
//                     fontSize: responsive.getFontSize(20),
//                     fontWeight: FontWeight.w700,
//                     color: const Color(0xFF1F2937),
//                   ),
//                 ),

//                 SizedBox(height: responsive.getSpacing(20)),

//                 // Total Plot Area
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       'Total Plot Area (sq.ft)',
//                       style: TextStyle(
//                         fontSize: responsive.getFontSize(14),
//                         fontWeight: FontWeight.w600,
//                         color: const Color(0xFF374151),
//                       ),
//                     ),
//                     SizedBox(height: responsive.getSpacing(8)),
//                     TextField(
//                       controller: _totalPlotAreaController,
//                       keyboardType: TextInputType.number,
//                       decoration: InputDecoration(
//                         hintText: 'Enter total plot area',
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(8),
//                           borderSide: const BorderSide(
//                             color: Color(0xFFD1D5DB),
//                           ),
//                         ),
//                         contentPadding: EdgeInsets.symmetric(
//                           horizontal: responsive.getSpacing(12),
//                           vertical: responsive.getSpacing(12),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),

//                 SizedBox(height: responsive.getSpacing(16)),

//                 // Built-up Area
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       'Built-up Area (sq.ft)',
//                       style: TextStyle(
//                         fontSize: responsive.getFontSize(14),
//                         fontWeight: FontWeight.w600,
//                         color: const Color(0xFF374151),
//                       ),
//                     ),
//                     SizedBox(height: responsive.getSpacing(8)),
//                     TextField(
//                       controller: _builtUpAreaController,
//                       keyboardType: TextInputType.number,
//                       decoration: InputDecoration(
//                         hintText: 'Enter built-up area',
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(8),
//                           borderSide: const BorderSide(
//                             color: Color(0xFFD1D5DB),
//                           ),
//                         ),
//                         contentPadding: EdgeInsets.symmetric(
//                           horizontal: responsive.getSpacing(12),
//                           vertical: responsive.getSpacing(12),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),

//                 SizedBox(height: responsive.getSpacing(16)),

//                 // Number of Floors
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       'Number of Floors',
//                       style: TextStyle(
//                         fontSize: responsive.getFontSize(14),
//                         fontWeight: FontWeight.w600,
//                         color: const Color(0xFF374151),
//                       ),
//                     ),
//                     SizedBox(height: responsive.getSpacing(8)),
//                     TextField(
//                       controller: _floorsController,
//                       keyboardType: TextInputType.number,
//                       decoration: InputDecoration(
//                         hintText: 'Enter number of floors',
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(8),
//                           borderSide: const BorderSide(
//                             color: Color(0xFFD1D5DB),
//                           ),
//                         ),
//                         contentPadding: EdgeInsets.symmetric(
//                           horizontal: responsive.getSpacing(12),
//                           vertical: responsive.getSpacing(12),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),

//                 SizedBox(height: responsive.getSpacing(16)),

//                 // Checkboxes Row 1
//                 Row(
//                   children: [
//                     Expanded(
//                       child: CheckboxListTile(
//                         value: _hasSlope,
//                         onChanged: (value) {
//                           setState(() {
//                             _hasSlope = value ?? false;
//                           });
//                         },
//                         title: Text(
//                           'Has Slope',
//                           style: TextStyle(
//                             fontSize: responsive.getFontSize(13),
//                             color: const Color(0xFF374151),
//                           ),
//                         ),
//                         contentPadding: EdgeInsets.zero,
//                         controlAffinity: ListTileControlAffinity.leading,
//                       ),
//                     ),
//                     Expanded(
//                       child: CheckboxListTile(
//                         value: _roadFacing,
//                         onChanged: (value) {
//                           setState(() {
//                             _roadFacing = value ?? false;
//                           });
//                         },
//                         title: Text(
//                           'Road Facing',
//                           style: TextStyle(
//                             fontSize: responsive.getFontSize(13),
//                             color: const Color(0xFF374151),
//                           ),
//                         ),
//                         contentPadding: EdgeInsets.zero,
//                         controlAffinity: ListTileControlAffinity.leading,
//                       ),
//                     ),
//                   ],
//                 ),

//                 SizedBox(height: responsive.getSpacing(8)),

//                 // Checkboxes Row 2
//                 CheckboxListTile(
//                   value: _boundaryWallExists,
//                   onChanged: (value) {
//                     setState(() {
//                       _boundaryWallExists = value ?? false;
//                     });
//                   },
//                   title: Text(
//                     'Boundary Wall Exists',
//                     style: TextStyle(
//                       fontSize: responsive.getFontSize(13),
//                       color: const Color(0xFF374151),
//                     ),
//                   ),
//                   contentPadding: EdgeInsets.zero,
//                   controlAffinity: ListTileControlAffinity.leading,
//                 ),

//                 SizedBox(height: responsive.getSpacing(16)),

//                 // Additional Notes
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       'Additional Notes',
//                       style: TextStyle(
//                         fontSize: responsive.getFontSize(14),
//                         fontWeight: FontWeight.w600,
//                         color: const Color(0xFF374151),
//                       ),
//                     ),
//                     SizedBox(height: responsive.getSpacing(8)),
//                     TextField(
//                       controller: _notesController,
//                       maxLines: 3,
//                       decoration: InputDecoration(
//                         hintText: 'Add any additional notes',
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(8),
//                           borderSide: const BorderSide(
//                             color: Color(0xFFD1D5DB),
//                           ),
//                         ),
//                         contentPadding: EdgeInsets.symmetric(
//                           horizontal: responsive.getSpacing(12),
//                           vertical: responsive.getSpacing(12),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),

//                 SizedBox(height: responsive.getSpacing(24)),

//                 // Buttons Row
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.end,
//                   children: [
//                     Expanded(
//                       child: OutlinedButton(
//                         onPressed: () => Navigator.pop(context),
//                         style: OutlinedButton.styleFrom(
//                           foregroundColor: const Color(0xFF6B7280),
//                           side: const BorderSide(
//                             color: Color(0xFFD1D5DB),
//                           ),
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(6),
//                           ),
//                         ),
//                         child: Text(
//                           'Cancel',
//                           style: TextStyle(
//                             fontSize: responsive.getFontSize(14),
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
//                       ),
//                     ),
//                     SizedBox(width: responsive.getSpacing(12)),
//                     Expanded(
//                       child: ElevatedButton(
//                         onPressed: _isLoading ? null : _saveSiteDetails,
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: _isLoading ? const Color(0xFFD1D5DB) : const Color(0xFF2563EB),
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(6),
//                           ),
//                           elevation: 0,
//                         ),
//                         child: _isLoading
//                             ? Row(
//                                 mainAxisSize: MainAxisSize.min,
//                                 children: [
//                                   SizedBox(
//                                     width: responsive.getIconSize(16),
//                                     height: responsive.getIconSize(16),
//                                     child: CircularProgressIndicator(
//                                       strokeWidth: 2,
//                                       valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
//                                     ),
//                                   ),
//                                   SizedBox(width: responsive.getSpacing(8)),
//                                   Text(
//                                     'Saving...',
//                                     style: TextStyle(
//                                       fontSize: responsive.getFontSize(14),
//                                       fontWeight: FontWeight.w600,
//                                       color: Colors.white,
//                                     ),
//                                   ),
//                                 ],
//                               )
//                             : Text(
//                                 'Save Details',
//                                 style: TextStyle(
//                                   fontSize: responsive.getFontSize(14),
//                                   fontWeight: FontWeight.w600,
//                                   color: Colors.white,
//                                 ),
//                               ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }}
import 'package:flutter/material.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import '../services/core/api_service_auth.dart';

class AddSiteDetailsDialog extends StatefulWidget {
  final String projectId;
  final Function(Map<String, dynamic>) onSaved;
  final Map<String, dynamic>? initialData;

  const AddSiteDetailsDialog({
    Key? key,
    required this.projectId,
    required this.onSaved,
    this.initialData,
  }) : super(key: key);

  @override
  State<AddSiteDetailsDialog> createState() => _AddSiteDetailsDialogState();
}

class _AddSiteDetailsDialogState extends State<AddSiteDetailsDialog> {
  late TextEditingController _totalPlotAreaController;
  late TextEditingController _builtUpAreaController;
  late TextEditingController _floorsController;
  late TextEditingController _notesController;

  bool _hasSlope = false;
  bool _roadFacing = false;
  bool _boundaryWallExists = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();

    _totalPlotAreaController = TextEditingController();
    _builtUpAreaController = TextEditingController();
    _floorsController = TextEditingController();
    _notesController = TextEditingController();

    if (widget.initialData != null) {
      final data = widget.initialData!;
      _totalPlotAreaController.text = _safeToString(data['totalPlotAreaSqFt']);
      _builtUpAreaController.text = _safeToString(data['builtUpAreaSqFt']);
      _floorsController.text = _safeToString(data['numberOfFloors']);
      _notesController.text = _safeToString(data['additionalNotes']);

      _hasSlope = data['hasSlope'] ?? false;
      _boundaryWallExists = data['boundaryWallExists'] ?? false;
      _roadFacing = data['roadFacing'] ?? false;
    }
  }

  String _safeToString(dynamic value) {
    if (value == null) return '';
    return value.toString();
  }

  @override
  void dispose() {
    _totalPlotAreaController.dispose();
    _builtUpAreaController.dispose();
    _floorsController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _saveSiteDetails() async {
    if (_totalPlotAreaController.text.isEmpty ||
        _builtUpAreaController.text.isEmpty ||
        _floorsController.text.isEmpty) {
      ToastHelper.showError('Please fill all required fields');
      return;
    }

    setState(() => _isLoading = true);

    final siteDetails = {
      'totalPlotAreaSqFt':
          double.tryParse(_totalPlotAreaController.text) ?? 0.0,
      'builtUpAreaSqFt': double.tryParse(_builtUpAreaController.text) ?? 0.0,
      'numberOfFloors': int.tryParse(_floorsController.text) ?? 1,
      'hasSlope': _hasSlope,
      'roadFacing': _roadFacing,
      'boundaryWallExists': _boundaryWallExists,
      'additionalNotes': _notesController.text.trim(),
    };

    try {
      final response = await ApiService.createSiteMeasurement(
        projectId: widget.projectId,
        siteDetails: siteDetails,
      );

      if (response.success) {
        widget.onSaved(response.data ?? siteDetails);
        if (mounted) Navigator.pop(context);
      } else {
        ToastHelper.showError(response.message);
      }
    } catch (e) {
      ToastHelper.showError('Error: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return Dialog(
      backgroundColor: const Color(0xFFF8FAFF),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: EdgeInsets.all(responsive.getSpacing(20)),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// HEADER
              Text(
                "Site Measurements",
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: responsive.getFontSize(18),
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF343D49),
                ),
              ),

              SizedBox(height: responsive.getSpacing(20)),

              _buildField(
                "Total Plot Area (sq.ft)",
                _totalPlotAreaController,
                responsive,
              ),
              SizedBox(height: responsive.getSpacing(16)),

              _buildField(
                "Built-up Area (sq.ft)",
                _builtUpAreaController,
                responsive,
              ),
              SizedBox(height: responsive.getSpacing(16)),

              _buildField("Number of Floors", _floorsController, responsive),
              SizedBox(height: responsive.getSpacing(16)),

              _buildField(
                "Additional Notes",
                _notesController,
                responsive,
                maxLines: 3,
              ),

              SizedBox(height: responsive.getSpacing(16)),

              /// CHECKBOXES
              CheckboxListTile(
                value: _hasSlope,
                activeColor: const Color(0xFF4A6CF7),
                onChanged: (v) => setState(() => _hasSlope = v ?? false),
                title: const Text(
                  "Has Slope",
                  style: TextStyle(fontFamily: 'Poppins'),
                ),
              ),

              /// BUTTONS
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text("Cancel"),
                    ),
                  ),

                  Expanded(
                    child: GestureDetector(
                      onTap: _isLoading ? null : _saveSiteDetails,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF5B89FF), Color(0xFFA4B9FF)],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: _isLoading
                              ? const CircularProgressIndicator(
                                  color: Colors.white,
                                )
                              : const Text(
                                  "Save Details",
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// ✅ FIXED (outside build)
  Widget _buildField(
    String title,
    TextEditingController controller,
    ResponsiveHelper responsive, {
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: responsive.getFontSize(13),
            color: const Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          maxLines: maxLines,
          decoration: InputDecoration(
            filled: true,
            fillColor: const Color(0xFFF1F5FF),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }
}
