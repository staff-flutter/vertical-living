// // task_report_screen.dart

// import 'package:flutter/material.dart';
// // NOTE: Assuming ResponsiveHelper is accessible
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/models/work_event.dart';

// // --- Color Definitions (must be consistent across all files) ---
// final Color kPrimaryColor = const Color(0xFF4527A0); // Dark Blue/Purple
// final Color kSecondaryColor = const Color(0xFF4CAF50); // Light Green (for Approve)
// final Color kDeleteColor = Colors.red[600]!;
// final Color kLightGreyBackground = const Color(0xFFF9FAFB);

// // Placeholder for a model row in the schedule table
// class DailyScheduleRow {
//   String date;
//   String unit;
//   String description;
//   String start;
//   String end;
//   String materials;
//   String manpower;
//   String status;

//   DailyScheduleRow({
//     required this.date,
//     required this.unit,
//     required this.description,
//     this.start = '--:--',
//     this.end = '--:--',
//     this.materials = 'Plywood',
//     this.manpower = '0',
//     this.status = 'Planned',
//   });
// }

// class TaskReportScreen extends StatefulWidget {
//   final WorkEvent? editingEvent;
//   final bool isNewTask;

//   const TaskReportScreen({Key? key, this.editingEvent, this.isNewTask = false}) : super(key: key);

//   @override
//   State<TaskReportScreen> createState() => _TaskReportScreenState();
// }

// class _TaskReportScreenState extends State<TaskReportScreen> {
//   // Mocking ResponsiveHelper functions
//   late ResponsiveHelper responsive;

//   // Local state for the dynamic daily schedule table
//   List<DailyScheduleRow> schedule = [
//     DailyScheduleRow(date: '09-11-2025', unit: 'Kitchen', description: 'Base unit carcass', start: '16:43', end: '21:43', manpower: '2', status: 'Planned'),
//     DailyScheduleRow(date: 'dd-mm-yyyy', unit: 'Kitchen', description: 'Base unit carcass'),
//   ];

//   // Example of Supervisor State
//   String approvalStatus = 'Pending';
//   String gatekeepingOption = 'BLOCK work to start with Supervisor Watch';

//   @override
//   void initState() {
//     super.initState();
//     // If editing, initialize the schedule list from the event details
//     if (widget.editingEvent != null) {
//       // In a real app, this would fetch the full task detail, including the schedule table.
//     }
//   }

//   void _saveTask() {
//     // Implement save/update logic here
//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(content: Text('Task details saved (mock action)!')),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     responsive = ResponsiveHelper(context);

//     return Scaffold(
//       backgroundColor: kLightGreyBackground,
//       appBar: AppBar(
//         backgroundColor: kPrimaryColor,
//         elevation: 0,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: Colors.white),
//           onPressed: () => Navigator.pop(context),
//         ),
//         title: Text(
//           'Vertical Living - Carpenter Work Schedule & Visual Approval',
//           style: TextStyle(fontSize: responsive.getFontSize(14), color: Colors.white),
//         ),
//         actions: [
//           _buildAppBarAction('Save', _saveTask),
//           _buildAppBarAction('Export JSON', () {}),
//           _buildAppBarAction('Import JSON', () {}),
//           _buildAppBarAction('Print / PDF', () {}),
//         ],
//       ),
//       body: SingleChildScrollView(
//         padding: EdgeInsets.all(responsive.getSpacing(16)),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: <Widget>[
//             // --- RAMS TECH Info Block ---
//             _buildCompanyInfo(responsive),
//             const Divider(height: 30),

//             // --- 1. Project & Assignee ---
//             _buildSectionHeader('Project & Assignee'),
//             _buildProjectAssigneeFields(),
//             const Divider(height: 30),

//             // --- 2. Daily Work Schedule Table ---
//             _buildDailyScheduleSection(),
//             const Divider(height: 30),

//             // --- 3. Laminate/Design/Plan Images ---
//             _buildImageUploadSection('Laminate/Design/Plan Images', 'Drag & drop plan/reference images here or', 'Browse', isReference: true),
//             const Divider(height: 30),

//             // --- 4. Site / Actual Images ---
//             _buildImageUploadSection('Site / Actual Images — for Visual Confirmation', 'Drag & drop site/progress images here or', 'Upload daily progress photos', isReference: false),
//             const Divider(height: 30),

//             // --- 5. Supervisor Visual Check & Approval ---
//             _buildSupervisorApprovalSection(),
//             const SizedBox(height: 40),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildAppBarAction(String text, VoidCallback onPressed) {
//     return TextButton(
//       onPressed: onPressed,
//       child: Text(text, style: TextStyle(color: Colors.white, fontSize: responsive.getFontSize(12))),
//     );
//   }

//   // --- Section Builders ---

//   Widget _buildCompanyInfo(ResponsiveHelper responsive) {
//     return Container(
//       padding: EdgeInsets.all(responsive.getSpacing(12)),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(color: Colors.grey[200]!),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text('RAMS TECH CIRCLE OPC Pvt. Ltd.', style: TextStyle(fontWeight: FontWeight.bold)),
//           Text('No. 22, 13th Main Road, Anna Nagar West, Chennai - 600040.', style: TextStyle(fontSize: responsive.getFontSize(12))),
//           SizedBox(height: 8),
//           Text('WhatsApp: +91 93639 93814', style: TextStyle(fontWeight: FontWeight.w600, color: kPrimaryColor)),
//         ],
//       ),
//     );
//   }

//   Widget _buildSectionHeader(String title) {
//     return Padding(
//       padding: EdgeInsets.only(bottom: responsive.getSpacing(12)),
//       child: Text(
//         title,
//         style: TextStyle(fontSize: responsive.getFontSize(16), fontWeight: FontWeight.bold, color: kPrimaryColor),
//       ),
//     );
//   }

//   Widget _buildProjectAssigneeFields() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         _buildTextField('Project Name', initialValue: 'washroom'),
//         _buildTextField('Site Address', hintText: 'Full address'),
//         _buildTextField('Design Reference ID', initialValue: 'wash-work-1'),
//         _buildTextField('Carpenter Name', hintText: 'Assign worker', suffixIcon: Icons.keyboard_arrow_down),
//         _buildTextField('Supervisor Name', initialValue: 'kavya'),
//         _buildTextField('Planned Start Date', initialValue: '10-11-2025', suffixIcon: Icons.calendar_today),
//       ],
//     );
//   }

//   Widget _buildTextField(String label, {String? initialValue, String? hintText, IconData? suffixIcon}) {
//     return Padding(
//       padding: EdgeInsets.symmetric(vertical: responsive.getSpacing(8)),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(label, style: TextStyle(fontWeight: FontWeight.w600, fontSize: responsive.getFontSize(13))),
//           TextFormField(
//             initialValue: initialValue,
//             decoration: InputDecoration(
//               hintText: hintText,
//               suffixIcon: suffixIcon != null ? Icon(suffixIcon, size: responsive.getIconSize(20), color: Colors.grey) : null,
//               border: const OutlineInputBorder(borderSide: BorderSide(color: Colors.grey)),
//               contentPadding: EdgeInsets.symmetric(vertical: responsive.getSpacing(10), horizontal: responsive.getSpacing(10)),
//               filled: true,
//               fillColor: Colors.white,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildDailyScheduleSection() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             Text('Daily Work Schedule', style: TextStyle(fontSize: responsive.getFontSize(16), fontWeight: FontWeight.bold, color: kPrimaryColor)),
//             Row(
//               children: [
//                 TextButton.icon(
//                   icon: Icon(Icons.add, color: kPrimaryColor),
//                   label: Text('Add + Task', style: TextStyle(color: kPrimaryColor)),
//                   onPressed: () {
//                     setState(() {
//                       schedule.add(DailyScheduleRow(date: 'dd-mm-yyyy', unit: '', description: ''));
//                     });
//                   },
//                 ),
//                 TextButton(
//                   onPressed: () { setState(() { schedule = []; }); },
//                   child: Text('Clear', style: TextStyle(color: Colors.red)),
//                 ),
//               ],
//             ),
//           ],
//         ),
//         SizedBox(height: responsive.getSpacing(8)),
//         // Responsive SingleChildScrollView for the table
//         SingleChildScrollView(
//           scrollDirection: Axis.horizontal,
//           child: DataTable(
//             columnSpacing: responsive.getSpacing(12),
//             dataRowMinHeight: responsive.getSpacing(50),
//             columns: const [
//               DataColumn(label: Text('DATE', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
//               DataColumn(label: Text('ROOM / UNIT', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
//               DataColumn(label: Text('WORK DESCRIPTION', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
//               DataColumn(label: Text('START', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
//               DataColumn(label: Text('END', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
//               DataColumn(label: Text('MATERIALS NEEDED', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
//               DataColumn(label: Text('MANPOWER', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
//               DataColumn(label: Text('STATUS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
//               DataColumn(label: Text('ACTIONS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
//             ],
//             rows: schedule.map((row) => DataRow(cells: [
//               DataCell(_buildTableField(row.date, isDate: true)),
//               DataCell(_buildTableField(row.unit)),
//               DataCell(_buildTableField(row.description)),
//               DataCell(_buildTableField(row.start, isTime: true)),
//               DataCell(_buildTableField(row.end, isTime: true)),
//               DataCell(_buildTableField(row.materials)),
//               DataCell(_buildTableField(row.manpower)),
//               DataCell(_buildStatusDropdownInTable(row)),
//               DataCell(
//                 IconButton(
//                   icon: Icon(Icons.delete, color: kDeleteColor, size: 20),
//                   onPressed: () {
//                     setState(() {
//                       schedule.remove(row);
//                     });
//                   },
//                 ),
//               ),
//             ])).toList(),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildTableField(String value, {bool isDate = false, bool isTime = false}) {
//     return Container(
//       width: isDate ? 80 : 70, // Fixed width for scrollability
//       padding: EdgeInsets.symmetric(horizontal: 4),
//       child: TextFormField(
//         initialValue: value,
//         readOnly: isDate || isTime,
//         textAlign: TextAlign.center,
//         style: TextStyle(fontSize: responsive.getFontSize(12)),
//         decoration: InputDecoration(
//           border: const OutlineInputBorder(),
//           contentPadding: EdgeInsets.all(responsive.getSpacing(6)),
//           suffixIcon: isDate ? Icon(Icons.calendar_today, size: 16) : isTime ? Icon(Icons.watch_later_outlined, size: 16) : null,
//         ),
//         onTap: () {
//           if (isDate) { /* Show Date Picker Logic */ }
//           if (isTime) { /* Show Time Picker Logic */ }
//         },
//       ),
//     );
//   }

//   Widget _buildStatusDropdownInTable(DailyScheduleRow row) {
//     return Container(
//       width: 70,
//       padding: EdgeInsets.symmetric(horizontal: 4),
//       child: DropdownButtonFormField<String>(
//         value: row.status,
//         decoration: InputDecoration(
//           border: OutlineInputBorder(),
//           contentPadding: EdgeInsets.symmetric(horizontal: 4, vertical: 8),
//         ),
//         items: ['Planned', 'In Progress', 'Completed'].map((String value) {
//           return DropdownMenuItem<String>(
//             value: value,
//             child: Text(value, style: TextStyle(fontSize: responsive.getFontSize(10))),
//           );
//         }).toList(),
//         onChanged: (String? newValue) {
//           setState(() {
//             row.status = newValue!;
//           });
//         },
//       ),
//     );
//   }

//   Widget _buildImageUploadSection(String title, String dragDropText, String buttonText, {required bool isReference}) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         _buildSectionHeader(title),
//         Container(
//           height: responsive.getHeight(150),
//           decoration: BoxDecoration(
//             color: Colors.white,
//             border: Border.all(color: Colors.grey[400]!, style: BorderStyle.solid),
//             borderRadius: BorderRadius.circular(8),
//           ),
//           child: Center(
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Text(dragDropText, style: TextStyle(color: Colors.grey[700])),
//                 SizedBox(height: responsive.getSpacing(8)),
//                 ElevatedButton(
//                   onPressed: () { /* Image Picker Logic */ },
//                   child: Text(buttonText),
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: isReference ? kPrimaryColor : kSecondaryColor,
//                     foregroundColor: Colors.white,
//                   ),
//                 ),
//                 SizedBox(height: responsive.getSpacing(8)),
//                 Text('Accepted: JPG/PNG/WebP.', style: TextStyle(fontSize: responsive.getFontSize(10), color: Colors.grey)),
//               ],
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildSupervisorApprovalSection() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         _buildSectionHeader('Supervisor Visual Check & Approval'),
//         _buildTextField('Reviewer Name', initialValue: 'kavya'),
//         _buildTextField('Review Date & Time', initialValue: '09-11-2025 12:00', suffixIcon: Icons.calendar_today),
//         SizedBox(height: responsive.getSpacing(16)),

//         // Approval Buttons Row
//         Row(
//           mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//           children: <Widget>[
//             ElevatedButton(
//               onPressed: () { setState(() => approvalStatus = 'Pending'); },
//               child: const Text('Pending', style: TextStyle(color: Colors.black)),
//               style: ElevatedButton.styleFrom(backgroundColor: Colors.grey[200]),
//             ),
//             ElevatedButton(
//               onPressed: () { setState(() => approvalStatus = 'Approve'); },
//               child: const Text('Approve', style: TextStyle(color: Colors.white)),
//               style: ElevatedButton.styleFrom(backgroundColor: kSecondaryColor),
//             ),
//             OutlinedButton(
//               onPressed: () { setState(() => approvalStatus = 'Changes Required'); },
//               child: const Text('Changes Required', style: TextStyle(color: Colors.red)),
//               style: OutlinedButton.styleFrom(side: BorderSide(color: Colors.red)),
//             ),
//           ],
//         ),
//         SizedBox(height: responsive.getSpacing(16)),

//         // Remarks
//         Text('Remarks / Observations', style: TextStyle(fontWeight: FontWeight.w600, fontSize: responsive.getFontSize(13))),
//         TextFormField(
//           maxLines: 3,
//           decoration: const InputDecoration(
//             hintText: 'Note deviations, rework needed, or greenlight to proceed',
//             border: OutlineInputBorder(),
//             filled: true,
//             fillColor: Colors.white,
//           ),
//         ),
//         SizedBox(height: responsive.getSpacing(16)),

//         // Gatekeeping
//         Text('Gatekeeping (Workflow Interlock)', style: TextStyle(fontWeight: FontWeight.w600, fontSize: responsive.getFontSize(13))),
//         DropdownButtonFormField<String>(
//           value: gatekeepingOption,
//           items: ['BLOCK work to start with Supervisor Watch', 'ALLOW work to start with Material Arrival Stage']
//               .map((String value) {
//             return DropdownMenuItem<String>(
//               value: value,
//               child: Text(value, style: TextStyle(fontSize: responsive.getFontSize(13))),
//             );
//           }).toList(),
//           onChanged: (String? newValue) {
//             setState(() {
//               gatekeepingOption = newValue!;
//             });
//           },
//           decoration: const InputDecoration(
//             border: OutlineInputBorder(),
//             filled: true,
//             fillColor: Colors.white,
//           ),
//         ),
//       ],
//     );
//   }
// }
