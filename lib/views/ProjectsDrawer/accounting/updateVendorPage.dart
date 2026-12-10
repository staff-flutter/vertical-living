// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:form_field_validator/form_field_validator.dart';
// import 'package:equatable/equatable.dart';
// import 'dart:convert';
// import 'dart:io';
// import 'package:file_picker/file_picker.dart';
// import '../../../services/accounting/accounts_service.dart';
// import '../../../utiils/responsive_helper.dart';
// import '../../../utiils/toast_helper.dart';
//
// // Events
// abstract class VendorUpdateEvent extends Equatable {
//   const VendorUpdateEvent();
//   @override
//   List<Object?> get props => [];
// }
//
// class UpdateFormData extends VendorUpdateEvent {
//   final Map<String, String> data;
//   const UpdateFormData(this.data);
//   @override
//   List<Object?> get props => [data];
// }
//
// class UpdateVendor extends VendorUpdateEvent {}
//
// // States
// abstract class VendorUpdateState extends Equatable {
//   const VendorUpdateState();
//   @override
//   List<Object?> get props => [];
// }
//
// class UpdateInitial extends VendorUpdateState {}
// class UpdateLoading extends VendorUpdateState {}
// class VendorUpdated extends VendorUpdateState {}
// class UpdateError extends VendorUpdateState {
//   final String message;
//   const UpdateError(this.message);
//   @override
//   List<Object?> get props => [message];
// }
//
// // BLoC
// class VendorUpdateBloc extends Bloc<VendorUpdateEvent, VendorUpdateState> {
//   final Map<String, String> _formData = {};
//   final String vendorId;
//   final Map<String, dynamic> vendorData;
//
//   VendorUpdateBloc(this.vendorId, this.vendorData) : super(UpdateInitial()) {
//     on<UpdateFormData>(_onUpdateFormData);
//     on<UpdateVendor>(_onUpdateVendor);
//   }
//
//   void _onUpdateFormData(UpdateFormData event, Emitter<VendorUpdateState> emit) {
//     _formData.addAll(event.data);
//   }
//
//   void _onUpdateVendor(UpdateVendor event, Emitter<VendorUpdateState> emit) async {
//     emit(UpdateLoading());
//
//     try {
//       final firstName = _formData['firstName']?.trim() ?? '';
//       final lastName = _formData['lastName']?.trim() ?? '';
//       final email = _formData['email']?.trim() ?? '';
//       final phone = _formData['phone']?.trim() ?? '';
//       final mobile = _formData['mobile']?.trim() ?? phone;
//
//       // Create the phone as JSON string (like in create vendor)
//       final phoneJson = '{"work":"$phone","mobile":"$mobile"}';
//
//       final vendorName = '$firstName $lastName'.trim();
//       final companyName = _formData['companyName']?.trim();
//       final finalCompanyName = companyName?.isNotEmpty == true ? companyName! : vendorName;
//
//       // Clean currency value (remove description)
//       final currencyValue = _formData['currency']?.trim() ?? 'INR';
//       final cleanCurrency = currencyValue.split(' ').first; // Get just 'INR' from 'INR - Indian Rupee'
//
//       final response = await AccountsService.updateVendor(
//         id: vendorId,
//         name: vendorName,
//         companyName: finalCompanyName,
//         contactNo: phoneJson,
//         email: email,
//         additionalData: {
//           'organizationId': vendorData['organizationId'] ?? '',
//           'vendorLanguage': _formData['language']?.trim() ?? 'English',
//           'currency': cleanCurrency,
//         },
//       );
//
//       if (response.success || response.statusCode == 201) {
//
//         emit(VendorUpdated());
//       } else {
//
//         emit(UpdateError(response.message));
//       }
//     } catch (e) {
//       emit(UpdateError(e.toString()));
//     }
//   }
// }
//
// class UpdateVendorPage extends StatelessWidget {
//   final String vendorId;
//   final Map<String, dynamic> vendorData;
//
//   const UpdateVendorPage({
//     Key? key,
//     required this.vendorId,
//     required this.vendorData,
//   }) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return BlocProvider(
//       create: (context) => VendorUpdateBloc(vendorId, vendorData),
//       child: UpdateVendorView(vendorData: vendorData),
//     );
//   }
// }
//
// class UpdateVendorView extends StatefulWidget {
//   final Map<String, dynamic> vendorData;
//
//   const UpdateVendorView({Key? key, required this.vendorData}) : super(key: key);
//
//   @override
//   State<UpdateVendorView> createState() => _UpdateVendorViewState();
// }
//
// class _UpdateVendorViewState extends State<UpdateVendorView> {
//   late Map<String, TextEditingController> _controllers;
//   List<File> _selectedFiles = [];
//
//   int _currentStep = 0;
//   final List<String> _steps = ['Main Information', 'Details', 'Documents'];
//
//   @override
//   void initState() {
//     super.initState();
//     _initializeControllers();
//   }
//
//   void _initializeControllers() {
//     Map<String, String> phoneData = {'work': '', 'mobile': ''};
//
//     if (widget.vendorData['phone'] != null) {
//       try {
//         final phoneObj = widget.vendorData['phone'];
//         if (phoneObj is Map) {
//           phoneData['work'] = phoneObj['work']?.toString() ?? '';
//           phoneData['mobile'] = phoneObj['mobile']?.toString() ?? '';
//         }
//       } catch (e) {
//
//       }
//     }
//
//     if (phoneData['work']!.isEmpty && phoneData['mobile']!.isEmpty) {
//       try {
//         if (widget.vendorData['contactNo'] != null) {
//           final contactData = widget.vendorData['contactNo'];
//           if (contactData is String && contactData.startsWith('{')) {
//             final phoneJson = jsonDecode(contactData);
//             phoneData['work'] = phoneJson['work']?.toString() ?? '';
//             phoneData['mobile'] = phoneJson['mobile']?.toString() ?? '';
//           } else {
//             phoneData['work'] = contactData.toString();
//           }
//         }
//       } catch (e) {
//         phoneData['work'] = widget.vendorData['contactNo']?.toString() ?? '';
//       }
//     }
//
//     _controllers = {
//       'firstName': TextEditingController(text: _extractFirstName()),
//       'lastName': TextEditingController(text: _extractLastName()),
//       'companyName': TextEditingController(text: widget.vendorData['companyName'] ?? ''),
//       'email': TextEditingController(text: widget.vendorData['email'] ?? ''),
//       'phone': TextEditingController(text: phoneData['work'] ?? ''),
//       'mobile': TextEditingController(text: phoneData['mobile'] ?? ''),
//       'language': TextEditingController(text: widget.vendorData['vendorLanguage'] ?? 'English'),
//       'panNumber': TextEditingController(text: widget.vendorData['panNumber'] ?? ''),
//       'currency': TextEditingController(text: widget.vendorData['currency'] ?? 'INR'),
//       'accountsPayable': TextEditingController(text: widget.vendorData['accountsPayable'] ?? ''),
//       'openingBalance': TextEditingController(text: widget.vendorData['openingBalance']?.toString() ?? '0'),
//       'paymentTerms': TextEditingController(text: widget.vendorData['paymentTerms'] ?? 'Due on Receipt'),
//     };
//   }
//
//   String _extractFirstName() {
//     if (widget.vendorData['firstName'] != null && widget.vendorData['firstName'].toString().isNotEmpty) {
//       return widget.vendorData['firstName'].toString();
//     }
//
//     final name = widget.vendorData['name']?.toString() ?? '';
//     if (name.isEmpty) return '';
//
//     final parts = name.split(' ');
//     return parts.isNotEmpty ? parts.first : '';
//   }
//
//   String _extractLastName() {
//     if (widget.vendorData['lastName'] != null && widget.vendorData['lastName'].toString().isNotEmpty) {
//       return widget.vendorData['lastName'].toString();
//     }
//
//     final name = widget.vendorData['name']?.toString() ?? '';
//     if (name.isEmpty) return '';
//
//     final parts = name.split(' ');
//     return parts.length > 1 ? parts.sublist(1).join(' ') : '';
//   }
//
//   @override
//   void dispose() {
//     _controllers.values.forEach((c) => c.dispose());
//     super.dispose();
//   }
//
//   void _nextStep() {
//     if (_currentStep < _steps.length - 1) {
//       setState(() => _currentStep++);
//     }
//   }
//
//   void _previousStep() {
//     if (_currentStep > 0) {
//       setState(() => _currentStep--);
//     }
//   }
//
//   void _updateVendor() {
//     final formData = <String, String>{};
//     _controllers.forEach((key, controller) {
//       formData[key] = controller.text;
//     });
//
//     context.read<VendorUpdateBloc>().add(UpdateFormData(formData));
//     context.read<VendorUpdateBloc>().add(UpdateVendor());
//   }
//
//   void _updateDocuments() async {
//     if (_selectedFiles.isEmpty) {
//       ToastHelper.showError('Please select documents to upload');
//       return;
//     }
//
//     try {
//       final response = await AccountsService.updateVendorDocuments(
//         id: widget.vendorData['_id'] ?? '',
//         files: _selectedFiles,
//         organizationId: widget.vendorData['organizationId'],
//       );
//
//       if (response.success) {
//         ToastHelper.showSuccess('Documents updated successfully');
//         // Return updated vendor data to refresh the list
//         Navigator.pop(context, response.data);
//       } else {
//         ToastHelper.showError(response.message);
//       }
//     } catch (e) {
//       ToastHelper.showError(e.toString());
//     }
//   }
//
//   void _pickFiles() async {
//     try {
//       FilePickerResult? result = await FilePicker.platform.pickFiles(
//         allowMultiple: true,
//         type: FileType.custom,
//         allowedExtensions: ['pdf', 'doc', 'docx', 'jpg', 'jpeg', 'png'],
//       );
//
//       if (result != null) {
//         setState(() {
//           _selectedFiles = result.paths.map((path) => File(path!)).toList();
//         });
//       }
//     } catch (e) {
//       ToastHelper.showError('Error picking files: $e');
//     }
//   }
//
//   IconData _getDocumentIcon(String type) {
//     switch (type.toLowerCase()) {
//       case 'pdf':
//         return Icons.picture_as_pdf;
//       case 'doc':
//       case 'docx':
//         return Icons.description;
//       case 'jpg':
//       case 'jpeg':
//       case 'png':
//         return Icons.image;
//       default:
//         return Icons.insert_drive_file;
//     }
//   }
//
//   String _formatDate(String? dateStr) {
//     if (dateStr == null) return 'Unknown';
//     try {
//       final date = DateTime.parse(dateStr);
//       return '${date.day}/${date.month}/${date.year}';
//     } catch (e) {
//       return 'Unknown';
//     }
//   }
//
//   void _openDocument(String? url) {
//     if (url == null || url.isEmpty) {
//       ToastHelper.showError('Document URL not available');
//       return;
//     }
//     // TODO: Implement document opening with url_launcher
//     ToastHelper.showInfo('Opening: $url');
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final responsive = ResponsiveHelper(context);
//
//     return BlocListener<VendorUpdateBloc, VendorUpdateState>(
//       listener: (context, state) {
//         if (state is VendorUpdated) {
//           ToastHelper.showSuccess('Vendor updated successfully');
//           Navigator.pop(context);
//         } else if (state is UpdateError) {
//           ToastHelper.showError(state.message);
//         }
//       },
//       child: Scaffold(
//         backgroundColor: const Color(0xFFF5F7FA),
//         appBar: AppBar(
//           backgroundColor: Colors.white,
//           elevation: 1,
//           title: const Text(
//             'Update Vendor',
//             style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF1F2937)),
//           ),
//           leading: IconButton(
//             icon: const Icon(Icons.close, color: Color(0xFF2563EB)),
//             onPressed: () => Navigator.pop(context),
//           ),
//         ),
//         body: SafeArea(
//           child: Column(
//             children: [
//               Container(
//                 padding: EdgeInsets.all(responsive.getSpacing(16)),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                   children: List.generate(_steps.length, (index) => _buildStepIndicator(index, responsive)),
//                 ),
//               ),
//               Expanded(
//                 child: SingleChildScrollView(
//                   padding: EdgeInsets.all(responsive.getSpacing(16)),
//                   child: _buildStepContent(responsive),
//                 ),
//               ),
//             ],
//           ),
//         ),
//         bottomNavigationBar: BlocBuilder<VendorUpdateBloc, VendorUpdateState>(
//           builder: (context, state) {
//             final isLoading = state is UpdateLoading;
//             return Container(
//               padding: const EdgeInsets.all(16),
//               decoration: const BoxDecoration(
//                 color: Colors.white,
//                 boxShadow: [BoxShadow(offset: Offset(0, -2), blurRadius: 4, color: Colors.black12)],
//               ),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   TextButton(
//                     onPressed: _currentStep > 0 ? _previousStep : () => Navigator.pop(context),
//                     child: Text(
//                       _currentStep > 0 ? 'Previous' : 'Cancel',
//                       style: const TextStyle(color: Color(0xFF2563EB)),
//                     ),
//                   ),
//                   Row(
//                     children: [
//                       ElevatedButton(
//                         onPressed: !isLoading ? (_currentStep == 2 ? _updateDocuments : _updateVendor) : null,
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.green,
//                           padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//                           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//                         ),
//                         child: Text(
//                           _currentStep == 2 ? 'Update Documents' : 'Update Vendor',
//                           style: const TextStyle(color: Colors.white),
//                         ),
//                       ),
//                       if (_currentStep < _steps.length - 1) ...[
//                         const SizedBox(width: 8),
//                         ElevatedButton(
//                           onPressed: !isLoading ? _nextStep : null,
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: const Color(0xFF2563EB),
//                             padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//                             shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//                           ),
//                           child: const Text('Next', style: TextStyle(color: Colors.white)),
//                         ),
//                       ],
//                     ],
//                   ),
//                 ],
//               ),
//             );
//           },
//         ),
//       ),
//     );
//   }
//
//   Widget _buildStepContent(ResponsiveHelper responsive) {
//     switch (_currentStep) {
//       case 0:
//         return Column(
//           children: [
//             _buildTextField('firstName', 'First Name', Icons.person, responsive),
//             _buildTextField('lastName', 'Last Name', Icons.person_outline, responsive),
//             _buildTextField('companyName', 'Company Name', Icons.business, responsive),
//             _buildTextField('email', 'Email', Icons.email, responsive),
//             _buildTextField('phone', 'Work Number', Icons.phone, responsive),
//             _buildTextField('mobile', 'Mobile Number', Icons.phone_android, responsive),
//             _buildDropdown('language', 'Language', ['English', 'Spanish', 'French'], responsive),
//           ],
//         );
//       case 1:
//         return Column(
//           children: [
//             _buildTextField('panNumber', 'PAN Number', Icons.credit_card, responsive,
//                 textCapitalization: TextCapitalization.characters),
//             _buildDropdown('currency', 'Currency', ['INR', 'USD', 'EUR'], responsive),
//             _buildTextField('accountsPayable', 'Accounts Payable', Icons.account_balance_wallet, responsive),
//             _buildTextField('openingBalance', 'Opening Balance', Icons.attach_money, responsive,
//                 keyboardType: const TextInputType.numberWithOptions(decimal: true)),
//             _buildDropdown('paymentTerms', 'Payment Terms', ['Due on Receipt', 'Net 30', 'Net 60', 'Net 90'], responsive),
//           ],
//         );
//       case 2:
//         return Column(
//           children: [
//             Text('Documents', style: TextStyle(fontSize: responsive.getFontSize(18), fontWeight: FontWeight.bold)),
//             const SizedBox(height: 16),
//
//             // Existing Documents
//             if (widget.vendorData['documents'] != null && (widget.vendorData['documents'] as List).isNotEmpty) ...[
//               Text('Existing Documents:', style: TextStyle(fontSize: responsive.getFontSize(16), fontWeight: FontWeight.w600)),
//               const SizedBox(height: 8),
//               ...(widget.vendorData['documents'] as List).map((doc) => Card(
//                 child: ListTile(
//                   leading: Icon(_getDocumentIcon(doc['type'] ?? 'file')),
//                   title: Text(doc['originalName'] ?? 'Document'),
//                   subtitle: Text('Uploaded: ${_formatDate(doc['uploadedAt'])}'),
//                   trailing: IconButton(
//                     icon: const Icon(Icons.visibility, color: Color(0xFF2563EB)),
//                     onPressed: () => _openDocument(doc['url']),
//                   ),
//                 ),
//               )).toList(),
//               const SizedBox(height: 16),
//             ],
//
//             // Upload New Documents
//             Text('Upload New Documents:', style: TextStyle(fontSize: responsive.getFontSize(16), fontWeight: FontWeight.w600)),
//             const SizedBox(height: 8),
//             ElevatedButton.icon(
//               onPressed: _pickFiles,
//               icon: const Icon(Icons.attach_file),
//               label: const Text('Select Documents'),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: const Color(0xFF2563EB),
//                 foregroundColor: Colors.white,
//               ),
//             ),
//             const SizedBox(height: 16),
//             if (_selectedFiles.isNotEmpty) ...[
//               Text('Selected Files:', style: TextStyle(fontSize: responsive.getFontSize(14), fontWeight: FontWeight.w500)),
//               const SizedBox(height: 8),
//               ..._selectedFiles.map((file) => Card(
//                 child: ListTile(
//                   leading: const Icon(Icons.insert_drive_file),
//                   title: Text(file.path.split('/').last),
//                   trailing: IconButton(
//                     icon: const Icon(Icons.remove_circle, color: Colors.red),
//                     onPressed: () {
//                       setState(() {
//                         _selectedFiles.remove(file);
//                       });
//                     },
//                   ),
//                 ),
//               )).toList(),
//             ],
//           ],
//         );
//       default:
//         return const SizedBox.shrink();
//     }
//   }
//
//   Widget _buildTextField(String key, String label, IconData icon, ResponsiveHelper responsive,
//       {TextInputType? keyboardType, TextCapitalization textCapitalization = TextCapitalization.none}) {
//     final controller = _controllers[key];
//     if (controller == null) return const SizedBox();
//
//     return Padding(
//       padding: EdgeInsets.only(bottom: responsive.getSpacing(16)),
//       child: TextFormField(
//         controller: controller,
//         decoration: InputDecoration(
//           labelText: label,
//           prefixIcon: Icon(icon, color: const Color(0xFF2563EB)),
//           border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//         ),
//         keyboardType: keyboardType ?? TextInputType.text,
//         textCapitalization: textCapitalization,
//       ),
//     );
//   }
//
//   Widget _buildDropdown(String key, String label, List<String> options, ResponsiveHelper responsive) {
//     final controller = _controllers[key];
//     if (controller == null) return const SizedBox();
//
//     final currentValue = controller.text.isNotEmpty ? controller.text : options.first;
//
//     return Padding(
//       padding: EdgeInsets.only(bottom: responsive.getSpacing(16)),
//       child: DropdownButtonFormField<String>(
//         value: options.contains(currentValue) ? currentValue : options.first,
//         decoration: InputDecoration(
//           labelText: label,
//           prefixIcon: const Icon(Icons.arrow_drop_down, color: Color(0xFF2563EB)),
//           border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//         ),
//         items: options.map((o) => DropdownMenuItem(value: o, child: Text(o))).toList(),
//         onChanged: (value) {
//           if (value != null) {
//             controller.text = value;
//           }
//         },
//       ),
//     );
//   }
//
//   Widget _buildStepIndicator(int index, ResponsiveHelper responsive) {
//     final isActive = index == _currentStep;
//     final isCompleted = index < _currentStep;
//     return Column(
//       children: [
//         Container(
//           width: 32,
//           height: 32,
//           decoration: BoxDecoration(
//             color: isActive
//                 ? const Color(0xFF2563EB)
//                 : isCompleted
//                 ? Colors.green
//                 : Colors.grey,
//             shape: BoxShape.circle,
//           ),
//           child: isActive
//               ? const Icon(Icons.radio_button_unchecked, color: Colors.white, size: 20)
//               : isCompleted
//               ? const Icon(Icons.check, color: Colors.white, size: 20)
//               : null,
//         ),
//         const SizedBox(height: 4),
//         Text(
//           _steps[index],
//           style: TextStyle(
//             fontSize: responsive.getFontSize(12),
//             fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
//             color: isActive ? const Color(0xFF2563EB) : const Color(0xFF9CA3AF),
//           ),
//         ),
//       ],
//     );
//   }
// }

// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:form_field_validator/form_field_validator.dart';
// import 'package:equatable/equatable.dart';
// import 'dart:convert';
// import 'dart:io';
// import 'package:file_picker/file_picker.dart';
// import 'package:intl/intl.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import '../../../services/accounting/accounts_service.dart';
// import '../../../utiils/responsive_helper.dart';
// import '../../../utiils/toast_helper.dart';
// import '../../../widgets/image_gallery_viewer.dart';

// // Events
// abstract class VendorUpdateEvent extends Equatable {
//   const VendorUpdateEvent();
//   @override
//   List<Object?> get props => [];
// }

// class UpdateFormData extends VendorUpdateEvent {
//   final Map<String, String> data;
//   const UpdateFormData(this.data);
//   @override
//   List<Object?> get props => [data];
// }

// class UpdateVendor extends VendorUpdateEvent {}

// // States
// abstract class VendorUpdateState extends Equatable {
//   const VendorUpdateState();
//   @override
//   List<Object?> get props => [];
// }

// class UpdateInitial extends VendorUpdateState {}

// class UpdateLoading extends VendorUpdateState {}

// class VendorUpdated extends VendorUpdateState {}

// class UpdateError extends VendorUpdateState {
//   final String message;
//   const UpdateError(this.message);
//   @override
//   List<Object?> get props => [message];
// }

// // BLoC
// class VendorUpdateBloc extends Bloc<VendorUpdateEvent, VendorUpdateState> {
//   final Map<String, String> _formData = {};
//   final String vendorId;
//   final Map<String, dynamic> vendorData;

//   VendorUpdateBloc(this.vendorId, this.vendorData) : super(UpdateInitial()) {
//     on<UpdateFormData>(_onUpdateFormData);
//     on<UpdateVendor>(_onUpdateVendor);
//   }

//   void _onUpdateFormData(
//     UpdateFormData event,
//     Emitter<VendorUpdateState> emit,
//   ) {
//     _formData.addAll(event.data);
//   }

//   void _onUpdateVendor(
//     UpdateVendor event,
//     Emitter<VendorUpdateState> emit,
//   ) async {
//     emit(UpdateLoading());

//     try {
//       // 1. Prepare Phone JSON
//       final mobile = _formData['mobile']?.trim() ?? '';
//       final work = _formData['work']?.trim() ?? '';
//       final phoneJson = '{"work":"$work","mobile":"$mobile"}';

//       // 2. Prepare Payload
//       final additionalData = {
//         'organizationId': vendorData['organizationId'] ?? '',
//         'clientId': null,
//         'firstName': _formData['firstName']?.trim() ?? '',
//         'companyName': _formData['companyName']?.trim() ?? '',
//         'shopDisplayName': _formData['shopDisplayName']?.trim() ?? '',
//         'vendorCategory': _formData['vendorCategory']?.trim() ?? 'consumables',
//         'email': _formData['email']?.trim() ?? '',
//         'language': 'English',
//         'shopFullAddress': _formData['shopFullAddress']?.trim() ?? '',
//         'mapUrl': _formData['mapUrl']?.trim() ?? '',
//         'pan': _formData['pan']?.trim() ?? '',
//         'tan': _formData['tan']?.trim() ?? '',
//         'gstin': _formData['gstin']?.trim() ?? '',
//         'msmeNo': _formData['msmeNo']?.trim() ?? '',
//         'cin': _formData['cin']?.trim() ?? '',
//         'businessStructure':
//             _formData['businessStructure']?.trim() ?? 'proprietorship',
//         'bankAccNo': _formData['bankAccNo']?.trim() ?? '',
//         'accHolderName': _formData['accHolderName']?.trim() ?? '',
//         'bankName': _formData['bankName']?.trim() ?? '',
//         'upiId': _formData['upiId']?.trim() ?? '',
//         'bankBranch': _formData['bankBranch']?.trim() ?? '',
//         'ifscCode': _formData['ifscCode']?.trim() ?? '',
//         'currency': 'INR - Indian Rupee',
//         'openingBalance':
//             double.tryParse(_formData['openingBalance'] ?? '0') ?? 0,
//         'paymentTerms': _formData['paymentTerms']?.trim() ?? 'Net 7 days',
//         'phone': phoneJson,
//         'mobile': mobile,
//         'work': work,
//       };

//       // 3. Call Service
//       final response = await AccountsService.updateVendor(
//         id: vendorId,
//         name: _formData['firstName']?.trim(),
//         companyName: _formData['companyName']?.trim(),
//         email: _formData['email']?.trim(),
//         contactNo: phoneJson,
//         address: _formData['shopFullAddress']?.trim(),
//         additionalData: additionalData,
//         shopName: '',
//         contactPerson: '',
//         phoneNumber: '',
//       );

//       if (response.success ||
//           response.statusCode == 200 ||
//           response.statusCode == 201) {
//         emit(VendorUpdated());
//       } else {
//         emit(UpdateError(response.message));
//       }
//     } catch (e) {
//       emit(UpdateError(e.toString()));
//     }
//   }
// }

// class UpdateVendorPage extends StatelessWidget {
//   final String vendorId;
//   final Map<String, dynamic> vendorData;

//   const UpdateVendorPage({
//     Key? key,
//     required this.vendorId,
//     required this.vendorData,
//   }) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return BlocProvider(
//       create: (context) => VendorUpdateBloc(vendorId, vendorData),
//       child: UpdateVendorView(vendorData: vendorData),
//     );
//   }
// }

// class UpdateVendorView extends StatefulWidget {
//   final Map<String, dynamic> vendorData;

//   const UpdateVendorView({Key? key, required this.vendorData})
//     : super(key: key);

//   @override
//   State<UpdateVendorView> createState() => _UpdateVendorViewState();
// }

// class _UpdateVendorViewState extends State<UpdateVendorView> {
//   final _formKey = GlobalKey<FormState>();
//   late Map<String, TextEditingController> _controllers;

//   // Image Management
//   List<Map<String, dynamic>> _existingShopImages = [];
//   List<File> _newShopImages = [];
//   List<File> _newFiles = [];
//   // Dropdown values
//   String _vendorCategory = 'consumables';
//   String _businessStructure = 'proprietorship';
//   String _paymentTerms = 'Net 7 days';

//   @override
//   void initState() {
//     super.initState();
//     _initializeData();
//   }

//   void _initializeData() {
//     final v = widget.vendorData;

//     // 1. Phone extraction
//     String mobile = '';
//     String work = '';
//     if (v['phone'] != null && v['phone'] is Map) {
//       mobile = v['phone']['mobile']?.toString() ?? '';
//       work = v['phone']['work']?.toString() ?? '';
//     } else if (v['contactNo'] != null) {
//       try {
//         final json = jsonDecode(v['contactNo']);
//         mobile = json['mobile'] ?? '';
//         work = json['work'] ?? '';
//       } catch (e) {
//         mobile = v['contactNo'].toString();
//       }
//     }

//     // 2. Images extraction
//     if (v['shopImages'] != null && v['shopImages'] is List) {
//       _existingShopImages = List<Map<String, dynamic>>.from(v['shopImages']);
//     }

//     // 3. Dropdown init
//     if (v['vendorCategory'] != null &&
//         v['vendorCategory'].toString().isNotEmpty) {
//       _vendorCategory = v['vendorCategory'];
//     }
//     if (v['businessStructure'] != null &&
//         v['businessStructure'].toString().isNotEmpty) {
//       _businessStructure = v['businessStructure'];
//     }
//     if (v['paymentTerms'] != null && v['paymentTerms'].toString().isNotEmpty) {
//       _paymentTerms = v['paymentTerms'];
//     }

//     // 4. Controllers init
//     _controllers = {
//       'firstName': TextEditingController(
//         text: v['firstName'] ?? v['name'] ?? '',
//       ),
//       'companyName': TextEditingController(text: v['companyName'] ?? ''),
//       'shopDisplayName': TextEditingController(
//         text: v['shopDisplayName'] ?? '',
//       ),
//       'shopFullAddress': TextEditingController(
//         text: v['shopFullAddress'] ?? v['address'] ?? '',
//       ),
//       'email': TextEditingController(text: v['email'] ?? ''),
//       'mapUrl': TextEditingController(text: v['mapUrl'] ?? ''),
//       'mobile': TextEditingController(text: mobile),
//       'work': TextEditingController(text: work),
//       'gstin': TextEditingController(text: v['gstin'] ?? ''),
//       'pan': TextEditingController(text: v['pan'] ?? ''),
//       'tan': TextEditingController(text: v['tan'] ?? ''),
//       'msmeNo': TextEditingController(text: v['msmeNo'] ?? ''),
//       'cin': TextEditingController(text: v['cin'] ?? ''),
//       'bankName': TextEditingController(text: v['bankName'] ?? ''),
//       'accHolderName': TextEditingController(text: v['accHolderName'] ?? ''),
//       'bankAccNo': TextEditingController(text: v['bankAccNo'] ?? ''),
//       'ifscCode': TextEditingController(text: v['ifscCode'] ?? ''),
//       'bankBranch': TextEditingController(text: v['bankBranch'] ?? ''),
//       'upiId': TextEditingController(text: v['upiId'] ?? ''),
//       'openingBalance': TextEditingController(
//         text: v['openingBalance']?.toString() ?? '0',
//       ),
//     };
//   }

//   @override
//   void dispose() {
//     _controllers.values.forEach((c) => c.dispose());
//     super.dispose();
//   }

//   void _submit() {
//     if (_formKey.currentState?.validate() ?? false) {
//       final data = <String, String>{};
//       _controllers.forEach((key, ctrl) => data[key] = ctrl.text);

//       // Add Dropdown values
//       data['vendorCategory'] = _vendorCategory;
//       data['businessStructure'] = _businessStructure;
//       data['paymentTerms'] = _paymentTerms;

//       context.read<VendorUpdateBloc>().add(UpdateFormData(data));
//       context.read<VendorUpdateBloc>().add(UpdateVendor());

//       // Upload new images if any
//       if (_newShopImages.isNotEmpty) {
//         _uploadNewImages();
//       }
//     } else {
//       ToastHelper.showError("Please fill required fields");
//     }
//   }

//   Future<void> _pickShopImages() async {
//     final result = await FilePicker.platform.pickFiles(
//       allowMultiple: true,
//       type: FileType.custom,
//       allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
//     );
//     if (result != null) {
//       setState(() {
//         _newShopImages.addAll(result.paths.map((path) => File(path!)));
//       });
//     }
//   }

//   Future<void> _uploadNewImages() async {
//     // Note: This calls the separate document upload endpoint as per service structure
//     // If you need these to be "Shop Images", ensure the backend supports it or calls the right endpoint.
//     try {
//       await AccountsService.updateVendorDocuments(
//         id: widget.vendorData['_id'] ?? '',
//         files: _newShopImages,
//         organizationId: widget.vendorData['organizationId'],
//       );
//     } catch (e) {
//       // Handle silently or show toast, main update will proceed
//     }
//   }

//   Future<void> _pickFiles() async {
//     final result = await FilePicker.platform.pickFiles(
//       allowMultiple: true,
//       type: FileType.custom,
//       allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
//     );
//     if (result != null) {
//       setState(() {
//         _newFiles.addAll(result.paths.map((path) => File(path!)));
//       });
//     }
//   }

//   void _downloadDocument(String? url) async {
//     if (url != null && url.isNotEmpty) {
//       ToastHelper.showInfo("Downloading document...");
//       // Implement actual download logic here
//     }
//   }

//   Widget _buildGoogleMap(String mapUrl) {
//     try {
//       // Extract coordinates from Google Maps URL
//       final coordinates = _extractCoordinatesFromUrl(mapUrl);
//       if (coordinates != null) {
//         return GoogleMap(
//           initialCameraPosition: CameraPosition(
//             target: coordinates,
//             zoom: 15.0,
//           ),
//           markers: {
//             Marker(
//               markerId: const MarkerId('vendor_location'),
//               position: coordinates,
//               infoWindow: const InfoWindow(title: 'Vendor Location'),
//             ),
//           },
//           mapType: MapType.normal,
//           myLocationButtonEnabled: false,
//           zoomControlsEnabled: true,
//         );
//       }
//     } catch (e) {
//       // Fallback to placeholder
//     }

//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.grey.shade100,
//         borderRadius: BorderRadius.circular(8),
//       ),
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           const Icon(Icons.map_outlined, size: 40, color: Colors.grey),
//           const SizedBox(height: 8),
//           const Text("Invalid Map URL", style: TextStyle(color: Colors.grey)),
//           const SizedBox(height: 8),
//           TextButton.icon(
//             onPressed: () => _launchMap(mapUrl),
//             icon: const Icon(Icons.open_in_new, size: 16),
//             label: const Text("Open in Browser"),
//           ),
//         ],
//       ),
//     );
//   }

//   LatLng? _extractCoordinatesFromUrl(String url) {
//     try {
//       // Handle different Google Maps URL formats
//       if (url.contains('@')) {
//         final parts = url.split('@')[1].split(',');
//         if (parts.length >= 2) {
//           final lat = double.parse(parts[0]);
//           final lng = double.parse(parts[1]);
//           return LatLng(lat, lng);
//         }
//       } else if (url.contains('q=')) {
//         final query = Uri.parse(url).queryParameters['q'];
//         if (query != null && query.contains(',')) {
//           final coords = query.split(',');
//           if (coords.length >= 2) {
//             final lat = double.tryParse(coords[0]);
//             final lng = double.tryParse(coords[1]);
//             if (lat != null && lng != null) {
//               return LatLng(lat, lng);
//             }
//           }
//         }
//       }
//     } catch (e) {
//       // Return null if parsing fails
//     }
//     return null;
//   }

//   void _launchMap(String url) async {
//     if (url.isEmpty) return;
//     final uri = Uri.parse(url);
//     if (await canLaunchUrl(uri)) {
//       await launchUrl(uri, mode: LaunchMode.externalApplication);
//     } else {
//       ToastHelper.showError("Could not launch map URL");
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return BlocListener<VendorUpdateBloc, VendorUpdateState>(
//       listener: (context, state) {
//         if (state is VendorUpdated) {
//           ToastHelper.showSuccess('Vendor updated successfully');
//           Navigator.pop(context, true); // Return true to refresh
//         } else if (state is UpdateError) {
//           ToastHelper.showError(state.message);
//         }
//       },
//       child: Scaffold(
//         backgroundColor: const Color(0xFFF5F7FA),
//         appBar: AppBar(
//           title: const Text(
//             "Edit Vendor Details",
//             style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
//           ),
//           backgroundColor: Colors.white,
//           elevation: 1,
//           leading: IconButton(
//             icon: const Icon(Icons.arrow_back, color: Color(0xFF2563EB)),
//             onPressed: () => Navigator.pop(context),
//           ),
//           actions: [
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 16),
//               child: OutlinedButton(
//                 onPressed: () => Navigator.pop(context),
//                 child: const Text("Cancel"),
//               ),
//             ),
//             BlocBuilder<VendorUpdateBloc, VendorUpdateState>(
//               builder: (context, state) {
//                 final isLoading = state is UpdateLoading;
//                 return Padding(
//                   padding: const EdgeInsets.only(right: 16),
//                   child: ElevatedButton(
//                     onPressed: isLoading ? null : _submit,
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: const Color(0xFF10B981),
//                     ), // Green
//                     child: isLoading
//                         ? const SizedBox(
//                             width: 16,
//                             height: 16,
//                             child: CircularProgressIndicator(
//                               color: Colors.white,
//                               strokeWidth: 2,
//                             ),
//                           )
//                         : const Text("Save Changes"),
//                   ),
//                 );
//               },
//             ),
//           ],
//         ),
//         body: SingleChildScrollView(
//           padding: const EdgeInsets.all(16),
//           child: Form(
//             key: _formKey,
//             child: LayoutBuilder(
//               builder: (context, constraints) {
//                 bool isDesktop = constraints.maxWidth > 1000;
//                 if (isDesktop) {
//                   return Row(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       // LEFT COLUMN (Forms)
//                       Expanded(
//                         flex: 3,
//                         child: Column(
//                           children: [
//                             _buildBasicInfo(),
//                             const SizedBox(height: 16),
//                             _buildContactLocation(),
//                             const SizedBox(height: 16),
//                             _buildTaxStatutory(isDesktop),
//                             const SizedBox(height: 16),
//                             _buildBanking(isDesktop),
//                             const SizedBox(height: 16),
//                             _buildDocuments(),
//                           ],
//                         ),
//                       ),
//                       const SizedBox(width: 20),
//                       // RIGHT COLUMN (Images & Map)
//                       Expanded(
//                         flex: 2,
//                         child: Column(
//                           children: [
//                             _buildShopImagesSection(),
//                             const SizedBox(height: 16),
//                             _buildMapPreview(),
//                           ],
//                         ),
//                       ),
//                     ],
//                   );
//                 } else {
//                   return Column(
//                     children: [
//                       _buildBasicInfo(),
//                       const SizedBox(height: 16),
//                       _buildContactLocation(),
//                       const SizedBox(height: 16),
//                       _buildTaxStatutory(isDesktop),
//                       const SizedBox(height: 16),
//                       _buildBanking(isDesktop),
//                       const SizedBox(height: 16),
//                       _buildShopImagesSection(),
//                       const SizedBox(height: 16),
//                       _buildMapPreview(),
//                       const SizedBox(height: 16),
//                       _buildDocuments(),
//                     ],
//                   );
//                 }
//               },
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   // --- Widgets ---

//   Widget _buildSectionHeader(String title, IconData icon) {
//     return Row(
//       children: [
//         Icon(icon, size: 16, color: const Color(0xFF2563EB)),
//         const SizedBox(width: 8),
//         Text(
//           title,
//           style: const TextStyle(
//             fontWeight: FontWeight.bold,
//             fontSize: 13,
//             color: Color(0xFF374151),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildCard(Widget content) {
//     return Container(
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(8),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.03),
//             blurRadius: 5,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: content,
//     );
//   }

//   Widget _buildBasicInfo() {
//     return _buildCard(
//       Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _buildSectionHeader("BASIC INFORMATION", Icons.info),
//           const SizedBox(height: 20),
//           _buildTextField(
//             "VENDOR NAME *",
//             _controllers['firstName']!,
//             validator: RequiredValidator(errorText: "Required"),
//           ),
//           const SizedBox(height: 16),
//           _buildTextField("COMPANY NAME", _controllers['companyName']!),
//           const SizedBox(height: 16),
//           _buildTextField(
//             "SHOP / DISPLAY NAME",
//             _controllers['shopDisplayName']!,
//           ),
//           const SizedBox(height: 16),
//           _buildDropdown(
//             "VENDOR CATEGORY",
//             _vendorCategory,
//             ["consumables", "services", "hardware"],
//             (v) => setState(() => _vendorCategory = v!),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildContactLocation() {
//     return _buildCard(
//       Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _buildSectionHeader("CONTACT & LOCATION", Icons.location_on),
//           const SizedBox(height: 20),
//           _buildTextField(
//             "SHOP FULL ADDRESS",
//             _controllers['shopFullAddress']!,
//             maxLines: 2,
//           ),
//           const SizedBox(height: 16),
//           Row(
//             children: [
//               Expanded(
//                 child: _buildTextField("EMAIL ADDRESS", _controllers['email']!),
//               ),
//               const SizedBox(width: 16),
//               Expanded(
//                 child: _buildTextField(
//                   "GOOGLE MAP LINK",
//                   _controllers['mapUrl']!,
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 16),
//           Row(
//             children: [
//               Expanded(
//                 child: _buildTextField(
//                   "MOBILE NUMBER",
//                   _controllers['mobile']!,
//                 ),
//               ),
//               const SizedBox(width: 16),
//               Expanded(
//                 child: _buildTextField(
//                   "WORK / LANDLINE",
//                   _controllers['work']!,
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildTaxStatutory(bool isDesktop) {
//     return _buildCard(
//       Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _buildSectionHeader("TAX & STATUTORY DETAILS", Icons.description),
//           const SizedBox(height: 20),
//           Row(
//             children: [
//               Expanded(child: _buildTextField("GSTIN", _controllers['gstin']!)),
//               const SizedBox(width: 16),
//               Expanded(
//                 child: _buildTextField("PAN NUMBER", _controllers['pan']!),
//               ),
//               const SizedBox(width: 16),
//               Expanded(
//                 child: _buildTextField("TAN NUMBER", _controllers['tan']!),
//               ),
//             ],
//           ),
//           const SizedBox(height: 16),
//           Row(
//             children: [
//               Expanded(
//                 child: _buildTextField("MSME NO", _controllers['msmeNo']!),
//               ),
//               const SizedBox(width: 16),
//               Expanded(
//                 child: _buildTextField("CIN (PVT LTD)", _controllers['cin']!),
//               ),
//               const SizedBox(width: 16),
//               Expanded(
//                 child: _buildDropdown(
//                   "BUSINESS STRUCTURE",
//                   _businessStructure,
//                   ["proprietorship", "partnership", "llp", "private_ltd"],
//                   (v) => setState(() => _businessStructure = v!),
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildBanking(bool isDesktop) {
//     return _buildCard(
//       Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _buildSectionHeader("BANKING & FINANCIALS", Icons.account_balance),
//           const SizedBox(height: 20),
//           Row(
//             children: [
//               Expanded(
//                 child: _buildTextField("BANK NAME", _controllers['bankName']!),
//               ),
//               const SizedBox(width: 16),
//               Expanded(
//                 child: _buildTextField(
//                   "ACCOUNT HOLDER",
//                   _controllers['accHolderName']!,
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 16),
//           Row(
//             children: [
//               Expanded(
//                 child: _buildTextField(
//                   "ACCOUNT NUMBER",
//                   _controllers['bankAccNo']!,
//                 ),
//               ),
//               const SizedBox(width: 16),
//               Expanded(
//                 child: _buildTextField("IFSC CODE", _controllers['ifscCode']!),
//               ),
//             ],
//           ),
//           const SizedBox(height: 16),
//           Row(
//             children: [
//               Expanded(
//                 child: _buildTextField("BRANCH", _controllers['bankBranch']!),
//               ),
//               const SizedBox(width: 16),
//               Expanded(
//                 child: _buildTextField("UPI ID", _controllers['upiId']!),
//               ),
//             ],
//           ),
//           const SizedBox(height: 16),
//           Row(
//             children: [
//               Expanded(
//                 child: _buildDropdown(
//                   "PAYMENT TERMS",
//                   _paymentTerms,
//                   ["Net 7 days", "Net 15 days", "Immediate"],
//                   (v) => setState(() => _paymentTerms = v!),
//                 ),
//               ),
//               const SizedBox(width: 16),
//               Expanded(
//                 child: _buildTextField(
//                   "OPENING BALANCE",
//                   _controllers['openingBalance']!,
//                   isNumber: true,
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildShopImagesSection() {
//     final allImages = <String>[];
//     final allPdfs = <Map<String, dynamic>>[];

//     // Separate images and PDFs from existing documents
//     for (var doc in _existingShopImages) {
//       final url = doc['url'] ?? '';
//       if (url.toLowerCase().contains('.pdf')) {
//         allPdfs.add(doc);
//       } else {
//         allImages.add(url);
//       }
//     }

//     // Add new images
//     for (var file in _newShopImages) {
//       if (file.path.toLowerCase().endsWith('.pdf')) {
//         allPdfs.add({
//           'url': file.path,
//           'name': file.path.split('/').last,
//           'isNew': true,
//         });
//       } else {
//         allImages.add(file.path);
//       }
//     }

//     return _buildCard(
//       Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               _buildSectionHeader("DOCUMENTS", Icons.folder),
//               TextButton.icon(
//                 onPressed: _pickShopImages,
//                 icon: const Icon(Icons.add, size: 16),
//                 label: const Text("Add Files"),
//               ),
//             ],
//           ),
//           const SizedBox(height: 16),

//           if (allImages.isEmpty && allPdfs.isEmpty)
//             Container(
//               height: 100,
//               constraints: const BoxConstraints(maxWidth: double.infinity),
//               color: Colors.grey.shade50,
//               child: const Center(
//                 child: Text(
//                   "No documents available",
//                   style: TextStyle(color: Colors.grey, fontSize: 12),
//                 ),
//               ),
//             )
//           else ...[
//             // Images Gallery
//             if (allImages.isNotEmpty) ...[
//               const Text(
//                 "Images",
//                 style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
//               ),
//               const SizedBox(height: 8),
//               GridView.builder(
//                 shrinkWrap: true,
//                 physics: const NeverScrollableScrollPhysics(),
//                 gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                   crossAxisCount: 4,
//                   crossAxisSpacing: 8,
//                   mainAxisSpacing: 8,
//                   childAspectRatio: 1.0,
//                 ),
//                 itemCount: allImages.length,
//                 itemBuilder: (context, index) {
//                   final imagePath = allImages[index];
//                   final isNewImage = _newShopImages.any(
//                     (f) => f.path == imagePath,
//                   );

//                   return GestureDetector(
//                     onTap: () => Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                         builder: (context) => ImageGalleryViewer(
//                           imageUrls: allImages,
//                           initialIndex: index,
//                         ),
//                       ),
//                     ),
//                     child: ClipRRect(
//                       borderRadius: BorderRadius.circular(4),
//                       child: Stack(
//                         fit: StackFit.expand,
//                         children: [
//                           imagePath.startsWith('http')
//                               ? Image.network(imagePath, fit: BoxFit.cover)
//                               : Image.file(File(imagePath), fit: BoxFit.cover),
//                           if (isNewImage)
//                             Positioned(
//                               top: 2,
//                               right: 2,
//                               child: GestureDetector(
//                                 onTap: () => setState(
//                                   () => _newShopImages.removeWhere(
//                                     (f) => f.path == imagePath,
//                                   ),
//                                 ),
//                                 child: const CircleAvatar(
//                                   radius: 8,
//                                   backgroundColor: Colors.red,
//                                   child: Icon(
//                                     Icons.close,
//                                     size: 12,
//                                     color: Colors.white,
//                                   ),
//                                 ),
//                               ),
//                             ),
//                         ],
//                       ),
//                     ),
//                   );
//                 },
//               ),
//               const SizedBox(height: 16),
//             ],

//             // PDFs List
//             if (allPdfs.isNotEmpty) ...[
//               const Text(
//                 "PDFs",
//                 style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
//               ),
//               const SizedBox(height: 8),
//               ...allPdfs
//                   .map(
//                     (pdf) => Card(
//                       child: ListTile(
//                         leading: const Icon(
//                           Icons.picture_as_pdf,
//                           color: Colors.red,
//                         ),
//                         title: Text(
//                           pdf['name'] ??
//                               pdf['url']?.split('/').last ??
//                               'PDF Document',
//                         ),
//                         trailing: Row(
//                           mainAxisSize: MainAxisSize.min,
//                           children: [
//                             IconButton(
//                               icon: const Icon(Icons.open_in_new, size: 16),
//                               onPressed: () => _openPdf(pdf['url']),
//                             ),
//                             IconButton(
//                               icon: const Icon(Icons.download, size: 16),
//                               onPressed: () => _downloadPdf(pdf['url']),
//                             ),
//                             if (pdf['isNew'] == true)
//                               IconButton(
//                                 icon: const Icon(
//                                   Icons.close,
//                                   size: 16,
//                                   color: Colors.red,
//                                 ),
//                                 onPressed: () => setState(
//                                   () => _newShopImages.removeWhere(
//                                     (f) => f.path == pdf['url'],
//                                   ),
//                                 ),
//                               ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   )
//                   .toList(),
//             ],
//           ],
//         ],
//       ),
//     );
//   }

//   void _openPdf(String url) async {
//     final uri = Uri.parse(url);
//     if (await canLaunchUrl(uri)) {
//       await launchUrl(uri, mode: LaunchMode.externalApplication);
//     } else {
//       ToastHelper.showError("Could not open PDF");
//     }
//   }

//   void _downloadPdf(String url) async {
//     // Implement PDF download logic here
//     ToastHelper.showInfo("Downloading PDF...");
//   }

//   Widget _buildMapPreview() {
//     return _buildCard(
//       Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _buildSectionHeader("MAP PREVIEW", Icons.map),
//           const SizedBox(height: 12),
//           Container(
//             height: 200,
//             width: double.infinity,
//             decoration: BoxDecoration(
//               borderRadius: BorderRadius.circular(8),
//               border: Border.all(color: Colors.grey.shade300),
//             ),
//             child: _controllers['mapUrl']!.text.isNotEmpty
//                 ? _buildGoogleMap(_controllers['mapUrl']!.text)
//                 : Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       const Icon(
//                         Icons.location_on_outlined,
//                         size: 40,
//                         color: Colors.grey,
//                       ),
//                       const SizedBox(height: 8),
//                       const Text(
//                         "No Map URL Provided",
//                         style: TextStyle(
//                           color: Colors.grey,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ],
//                   ),
//           ),
//         ],
//       ),
//     );
//   }

//   // --- Small Components ---

//   Widget _buildTextField(
//     String label,
//     TextEditingController ctrl, {
//     String? Function(String?)? validator,
//     int maxLines = 1,
//     bool isNumber = false,
//   }) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         RichText(
//           text: TextSpan(
//             text: label,
//             style: const TextStyle(
//               fontSize: 10,
//               fontWeight: FontWeight.bold,
//               color: Color(0xFF6B7280),
//             ),
//             children: [
//               if (validator != null)
//                 const TextSpan(
//                   text: " *",
//                   style: TextStyle(color: Colors.red),
//                 ),
//             ],
//           ),
//         ),
//         const SizedBox(height: 6),
//         TextFormField(
//           controller: ctrl,
//           maxLines: maxLines,
//           keyboardType: isNumber ? TextInputType.number : TextInputType.text,
//           validator: validator,
//           style: const TextStyle(fontSize: 13),
//           decoration: InputDecoration(
//             isDense: true,
//             contentPadding: const EdgeInsets.symmetric(
//               horizontal: 12,
//               vertical: 12,
//             ),
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(4),
//               borderSide: BorderSide(color: Colors.grey.shade300),
//             ),
//             enabledBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(4),
//               borderSide: BorderSide(color: Colors.grey.shade300),
//             ),
//             filled: true,
//             fillColor: Colors.white,
//           ),
//         ),
//       ],
//     );
//   }
//   // ... inside _UpdateVendorViewState class ...

//   Widget _buildDocuments() {
//     final responsive = ResponsiveHelper(context);
//     final existingDocs = (widget.vendorData['documents'] as List?) ?? [];

//     // Separate existing documents into images and PDFs
//     final existingImages = <String>[];
//     final existingPdfs = <Map<String, dynamic>>[];

//     for (var doc in existingDocs) {
//       final url = doc['url'] ?? '';
//       final type = doc['type'] ?? '';
//       if (type.contains('image') ||
//           url.toLowerCase().contains('.jpg') ||
//           url.toLowerCase().contains('.png') ||
//           url.toLowerCase().contains('.jpeg')) {
//         existingImages.add(url);
//       } else if (type.contains('pdf') || url.toLowerCase().contains('.pdf')) {
//         existingPdfs.add(doc);
//       }
//     }

//     // Separate new files into images and PDFs
//     final newImages = <File>[];
//     final newPdfs = <File>[];

//     for (var file in _newFiles) {
//       final extension = file.path.toLowerCase();
//       if (extension.endsWith('.jpg') ||
//           extension.endsWith('.png') ||
//           extension.endsWith('.jpeg')) {
//         newImages.add(file);
//       } else if (extension.endsWith('.pdf')) {
//         newPdfs.add(file);
//       }
//     }

//     return _buildCard(
//       Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _buildSectionHeader("DOCUMENTS", Icons.folder),
//           const SizedBox(height: 20),

//           // 1. Existing Images Gallery
//           if (existingImages.isNotEmpty) ...[
//             Text(
//               'Existing Images:',
//               style: TextStyle(
//                 fontSize: responsive.getFontSize(14),
//                 fontWeight: FontWeight.bold,
//                 color: Colors.grey[700],
//               ),
//             ),
//             const SizedBox(height: 8),
//             GridView.builder(
//               shrinkWrap: true,
//               physics: const NeverScrollableScrollPhysics(),
//               gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                 crossAxisCount: 4,
//                 crossAxisSpacing: 8,
//                 mainAxisSpacing: 8,
//                 childAspectRatio: 1.0,
//               ),
//               itemCount: existingImages.length,
//               itemBuilder: (context, index) {
//                 return GestureDetector(
//                   onTap: () => Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (context) => ImageGalleryViewer(
//                         imageUrls: existingImages,
//                         initialIndex: index,
//                       ),
//                     ),
//                   ),
//                   child: ClipRRect(
//                     borderRadius: BorderRadius.circular(4),
//                     child: Image.network(
//                       existingImages[index],
//                       fit: BoxFit.cover,
//                     ),
//                   ),
//                 );
//               },
//             ),
//             const SizedBox(height: 16),
//           ],

//           // 2. Existing PDFs
//           if (existingPdfs.isNotEmpty) ...[
//             Text(
//               'Existing PDFs:',
//               style: TextStyle(
//                 fontSize: responsive.getFontSize(14),
//                 fontWeight: FontWeight.bold,
//                 color: Colors.grey[700],
//               ),
//             ),
//             const SizedBox(height: 8),
//             ...existingPdfs
//                 .map(
//                   (pdf) => Card(
//                     elevation: 0,
//                     color: Colors.grey.shade50,
//                     margin: const EdgeInsets.only(bottom: 8),
//                     child: ListTile(
//                       leading: const Icon(
//                         Icons.picture_as_pdf,
//                         color: Colors.red,
//                       ),
//                       title: Text(
//                         pdf['originalName'] ?? 'PDF Document',
//                         style: const TextStyle(fontSize: 13),
//                       ),
//                       subtitle: Text(
//                         'Uploaded: ${_formatDate(pdf['uploadedAt'])}',
//                         style: TextStyle(fontSize: 11, color: Colors.grey[600]),
//                       ),
//                       trailing: Row(
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//                           IconButton(
//                             icon: const Icon(Icons.open_in_new, size: 16),
//                             onPressed: () => _openDocument(pdf['url']),
//                             tooltip: "Open PDF",
//                           ),
//                           IconButton(
//                             icon: const Icon(Icons.download, size: 16),
//                             onPressed: () => _downloadDocument(pdf['url']),
//                             tooltip: "Download PDF",
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 )
//                 .toList(),
//             const SizedBox(height: 16),
//           ],

//           // 3. Upload New Documents Section
//           Text(
//             'Upload New Documents:',
//             style: TextStyle(
//               fontSize: responsive.getFontSize(14),
//               fontWeight: FontWeight.bold,
//               color: Colors.grey[700],
//             ),
//           ),
//           const SizedBox(height: 8),
//           ElevatedButton.icon(
//             onPressed: _pickFiles,
//             icon: const Icon(Icons.attach_file, size: 18),
//             label: const Text('Select Documents'),
//             style: ElevatedButton.styleFrom(
//               backgroundColor: const Color(0xFF2563EB),
//               foregroundColor: Colors.white,
//               padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(8),
//               ),
//             ),
//           ),
//           const SizedBox(height: 16),

//           // 4. Selected New Images Gallery
//           if (newImages.isNotEmpty) ...[
//             Text(
//               'Selected Images:',
//               style: TextStyle(
//                 fontSize: responsive.getFontSize(13),
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//             const SizedBox(height: 8),
//             GridView.builder(
//               shrinkWrap: true,
//               physics: const NeverScrollableScrollPhysics(),
//               gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                 crossAxisCount: 4,
//                 crossAxisSpacing: 8,
//                 mainAxisSpacing: 8,
//                 childAspectRatio: 1.0,
//               ),
//               itemCount: newImages.length,
//               itemBuilder: (context, index) {
//                 final file = newImages[index];
//                 return Stack(
//                   children: [
//                     ClipRRect(
//                       borderRadius: BorderRadius.circular(4),
//                       child: Image.file(
//                         file,
//                         fit: BoxFit.cover,
//                         width: double.infinity,
//                         height: double.infinity,
//                       ),
//                     ),
//                     Positioned(
//                       top: 2,
//                       right: 2,
//                       child: GestureDetector(
//                         onTap: () => setState(() => _newFiles.remove(file)),
//                         child: const CircleAvatar(
//                           radius: 8,
//                           backgroundColor: Colors.red,
//                           child: Icon(
//                             Icons.close,
//                             size: 12,
//                             color: Colors.white,
//                           ),
//                         ),
//                       ),
//                     ),
//                   ],
//                 );
//               },
//             ),
//             const SizedBox(height: 16),
//           ],

//           // 5. Selected New PDFs
//           if (newPdfs.isNotEmpty) ...[
//             Text(
//               'Selected PDFs:',
//               style: TextStyle(
//                 fontSize: responsive.getFontSize(13),
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//             const SizedBox(height: 8),
//             ...newPdfs
//                 .map(
//                   (file) => Card(
//                     elevation: 0,
//                     color: Colors.blue.shade50,
//                     margin: const EdgeInsets.only(bottom: 8),
//                     child: ListTile(
//                       dense: true,
//                       leading: const Icon(
//                         Icons.picture_as_pdf,
//                         color: Colors.red,
//                       ),
//                       title: Text(
//                         file.path.split('/').last,
//                         style: const TextStyle(fontSize: 13),
//                       ),
//                       trailing: Row(
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//                           IconButton(
//                             icon: const Icon(Icons.open_in_new, size: 16),
//                             onPressed: () => _openDocument(file.path),
//                           ),
//                           IconButton(
//                             icon: const Icon(
//                               Icons.remove_circle,
//                               color: Colors.red,
//                               size: 16,
//                             ),
//                             onPressed: () =>
//                                 setState(() => _newFiles.remove(file)),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 )
//                 .toList(),
//           ],
//         ],
//       ),
//     );
//   }

//   // --- Helper Methods required for the above widget ---

//   IconData _getDocumentIcon(String type) {
//     if (type.contains('pdf')) return Icons.picture_as_pdf;
//     if (type.contains('image') || type.contains('jpg') || type.contains('png'))
//       return Icons.image;
//     if (type.contains('word') || type.contains('doc')) return Icons.description;
//     return Icons.insert_drive_file;
//   }

//   String _formatDate(String? dateStr) {
//     if (dateStr == null) return 'N/A';
//     try {
//       final date = DateTime.parse(dateStr);
//       return DateFormat('dd MMM yyyy, hh:mm a').format(date);
//     } catch (e) {
//       return dateStr;
//     }
//   }

//   Future<void> _openDocument(String? url) async {
//     if (url != null && url.isNotEmpty) {
//       final uri = Uri.parse(url);
//       if (await canLaunchUrl(uri)) {
//         await launchUrl(uri, mode: LaunchMode.externalApplication);
//       } else {
//         ToastHelper.showError("Could not open document");
//       }
//     }
//   }

//   Widget _buildDropdown(
//     String label,
//     String value,
//     List<String> items,
//     Function(String?) onChanged,
//   ) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           label,
//           style: const TextStyle(
//             fontSize: 10,
//             fontWeight: FontWeight.bold,
//             color: Color(0xFF6B7280),
//           ),
//         ),
//         const SizedBox(height: 6),
//         Container(
//           padding: const EdgeInsets.symmetric(horizontal: 12),
//           decoration: BoxDecoration(
//             border: Border.all(color: Colors.grey.shade300),
//             borderRadius: BorderRadius.circular(4),
//             color: Colors.white,
//           ),
//           child: DropdownButtonHideUnderline(
//             child: DropdownButton<String>(
//               value: items.contains(value) ? value : null,
//               isExpanded: true,
//               hint: const Text("Select..."),
//               style: const TextStyle(fontSize: 13),
//               items: items
//                   .map((e) => DropdownMenuItem(value: e, child: Text(e)))
//                   .toList(),
//               onChanged: onChanged,
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import '../../../services/accounting/accounts_service.dart';

class UpdateVendorPage extends StatefulWidget {
  final String vendorId;
  final Map<String, dynamic> vendorData;

  const UpdateVendorPage({
    super.key,
    required this.vendorId,
    required this.vendorData,
  });

  @override
  State<UpdateVendorPage> createState() => _UpdateVendorPageState();
}

class _UpdateVendorPageState extends State<UpdateVendorPage> {
  final _formKey = GlobalKey<FormState>();
  bool _isSubmitting = false;

  // ── Controllers ────────────────────────────────────────────────────────────
  late final TextEditingController _nameCtrl;
  late final TextEditingController _companyCtrl;
  late final TextEditingController _shopDisplayCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _mobileCtrl;
  late final TextEditingController _workPhoneCtrl;
  late final TextEditingController _mapLinkCtrl;
  late final TextEditingController _gstinCtrl;
  late final TextEditingController _panCtrl;
  late final TextEditingController _tanCtrl;
  late final TextEditingController _msmeCtrl;
  late final TextEditingController _cinCtrl;
  late final TextEditingController _bankNameCtrl;
  late final TextEditingController _accHolderCtrl;
  late final TextEditingController _accNumCtrl;
  late final TextEditingController _ifscCtrl;
  late final TextEditingController _branchCtrl;
  late final TextEditingController _upiCtrl;
  late final TextEditingController _openingBalCtrl;
  final TextEditingController _tagInputCtrl = TextEditingController();

  // ── Dropdowns ──────────────────────────────────────────────────────────────
  String _category = 'Consumables';
  String _businessStructure = 'Proprietorship';
  String _paymentTerms = 'Net 7 days';

  // ── Tags ───────────────────────────────────────────────────────────────────
  List<String> _tags = [];

  // ── Files ──────────────────────────────────────────────────────────────────
  List<Map<String, dynamic>> _existingDocs = [];
  List<File> _newFiles = [];

  // ── Category options (match CreateVendorPage) ──────────────────────────────
  static const _categoryOptions = [
    'Consumables',
    'Services',
    'Hardware',
    'Raw Materials',
    'Equipment',
    'Other',
  ];
  static const _businessOptions = [
    'Proprietorship',
    'Partnership',
    'LLP',
    'Private Limited',
    'Public Limited',
  ];
  static const _paymentOptions = [
    'Net 7 days',
    'Net 15 days',
    'Net 30 days',
    'Immediate',
    'Advance',
  ];

  // ══════════════════════════════════════════════════════════════════════════
  // LIFECYCLE
  // ══════════════════════════════════════════════════════════════════════════

  @override
  void initState() {
    super.initState();
    _initData();
  }

  void _initData() {
    final v = widget.vendorData;

    // Phone
    String mobile = '';
    String work = '';
    if (v['phone'] is Map) {
      mobile = v['phone']['mobile']?.toString() ?? '';
      work = v['phone']['work']?.toString() ?? '';
    } else if (v['contactNo'] != null) {
      try {
        final decoded = jsonDecode(v['contactNo'].toString());
        mobile = decoded['mobile'] ?? '';
        work = decoded['work'] ?? '';
      } catch (_) {
        mobile = v['contactNo'].toString();
      }
    }

    // Existing documents
    if (v['documents'] is List) {
      _existingDocs = List<Map<String, dynamic>>.from(v['documents']);
    }

    // Tags
    if (v['tags'] is List) {
      _tags = List<String>.from(v['tags']);
    }

    // Dropdowns — normalise to title-case to match option lists
    _category = _matchOption(
      _categoryOptions,
      v['vendorCategory'],
      'Consumables',
    );
    _businessStructure = _matchOption(
      _businessOptions,
      v['businessStructure'],
      'Proprietorship',
    );
    _paymentTerms = _matchOption(
      _paymentOptions,
      v['paymentTerms'],
      'Net 7 days',
    );

    // Controllers
    _nameCtrl = TextEditingController(text: v['firstName'] ?? v['name'] ?? '');
    _companyCtrl = TextEditingController(text: v['companyName'] ?? '');
    _shopDisplayCtrl = TextEditingController(text: v['shopDisplayName'] ?? '');
    _addressCtrl = TextEditingController(
      text: v['shopFullAddress'] ?? v['address'] ?? '',
    );
    _emailCtrl = TextEditingController(text: v['email'] ?? '');
    _mobileCtrl = TextEditingController(text: mobile);
    _workPhoneCtrl = TextEditingController(text: work);
    _mapLinkCtrl = TextEditingController(
      text: v['googleMapLink'] ?? v['mapUrl'] ?? '',
    );
    _gstinCtrl = TextEditingController(text: v['gstin'] ?? '');
    _panCtrl = TextEditingController(text: v['pan'] ?? '');
    _tanCtrl = TextEditingController(text: v['tan'] ?? '');
    _msmeCtrl = TextEditingController(text: v['msmeNo'] ?? '');
    _cinCtrl = TextEditingController(text: v['cin'] ?? '');
    _bankNameCtrl = TextEditingController(text: v['bankName'] ?? '');
    _accHolderCtrl = TextEditingController(text: v['accHolderName'] ?? '');
    _accNumCtrl = TextEditingController(text: v['bankAccNo'] ?? '');
    _ifscCtrl = TextEditingController(text: v['ifscCode'] ?? '');
    _branchCtrl = TextEditingController(text: v['bankBranch'] ?? '');
    _upiCtrl = TextEditingController(text: v['upiId'] ?? '');
    _openingBalCtrl = TextEditingController(
      text: v['openingBalance']?.toString() ?? '0',
    );
  }

  /// Case-insensitive match against option list; falls back to [defaultVal].
  String _matchOption(List<String> options, dynamic raw, String defaultVal) {
    if (raw == null) return defaultVal;
    final lower = raw.toString().toLowerCase();
    return options.firstWhere(
      (o) => o.toLowerCase() == lower,
      orElse: () => defaultVal,
    );
  }

  @override
  void dispose() {
    for (final c in [
      _nameCtrl,
      _companyCtrl,
      _shopDisplayCtrl,
      _addressCtrl,
      _emailCtrl,
      _mobileCtrl,
      _workPhoneCtrl,
      _mapLinkCtrl,
      _gstinCtrl,
      _panCtrl,
      _tanCtrl,
      _msmeCtrl,
      _cinCtrl,
      _bankNameCtrl,
      _accHolderCtrl,
      _accNumCtrl,
      _ifscCtrl,
      _branchCtrl,
      _upiCtrl,
      _openingBalCtrl,
      _tagInputCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  // ── Tag helpers ────────────────────────────────────────────────────────────

  void _addTag(String value) {
    final tag = value.trim();
    if (tag.isNotEmpty && !_tags.contains(tag)) {
      setState(() {
        _tags.add(tag);
        _tagInputCtrl.clear();
      });
    }
  }

  void _removeTag(String tag) => setState(() => _tags.remove(tag));

  // ── File picker ────────────────────────────────────────────────────────────

  Future<void> _pickFiles() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.any,
    );
    if (result != null) {
      setState(() => _newFiles.addAll(result.paths.map((p) => File(p!))));
    }
  }

  // ── Submit ─────────────────────────────────────────────────────────────────

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);

    try {
      final phoneJson =
          '{"work":"${_workPhoneCtrl.text}","mobile":"${_mobileCtrl.text}"}';

      final additionalData = {
        'organizationId': widget.vendorData['organizationId'] ?? '',
        'firstName': _nameCtrl.text,
        'shopDisplayName': _shopDisplayCtrl.text,
        'vendorCategory': _category,
        'shopFullAddress': _addressCtrl.text,
        'googleMapLink': _mapLinkCtrl.text.trim(),
        'tags': _tags,
        'gstin': _gstinCtrl.text,
        'pan': _panCtrl.text,
        'tan': _tanCtrl.text,
        'msmeNo': _msmeCtrl.text,
        'cin': _cinCtrl.text,
        'businessStructure': _businessStructure,
        'bankName': _bankNameCtrl.text,
        'accHolderName': _accHolderCtrl.text,
        'bankAccNo': _accNumCtrl.text,
        'ifscCode': _ifscCtrl.text,
        'bankBranch': _branchCtrl.text,
        'upiId': _upiCtrl.text,
        'paymentTerms': _paymentTerms,
        'openingBalance': double.tryParse(_openingBalCtrl.text) ?? 0,
        'phone': phoneJson,
      };

      final res = await AccountsService.updateVendor(
        id: widget.vendorId,
        name: _nameCtrl.text,
        companyName: _companyCtrl.text,
        contactNo: phoneJson,
        email: _emailCtrl.text,
        address: _addressCtrl.text,
        additionalData: additionalData,
        shopName: _shopDisplayCtrl.text,
        contactPerson: _accHolderCtrl.text,
        phoneNumber: _mobileCtrl.text,
      );

      // Upload new files if any
      if (_newFiles.isNotEmpty) {
        await AccountsService.updateVendorDocuments(
          id: widget.vendorId,
          files: _newFiles,
          organizationId: widget.vendorData['organizationId'] ?? '',
        );
      }

      if (res.success || res.statusCode == 200 || res.statusCode == 201) {
        ToastHelper.showSuccess('Vendor Updated Successfully');
        Navigator.pop(context, true);
      } else {
        ToastHelper.showError(res.message);
      }
    } catch (e) {
      ToastHelper.showError('Error: $e');
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  // ══════════════════════════════════════════════════════════════════════════
  // BUILD
  // ══════════════════════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    return Scaffold(
      backgroundColor: AppColors.bgItem,
      appBar: _buildAppBar(r),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: EdgeInsets.all(r.getSpacing(16)),
            child: Column(
              children: [
                _buildBasicInfo(r),
                const SizedBox(height: 14),
                _buildContactLocation(r),
                const SizedBox(height: 14),
                _buildTaxStatutory(r),
                const SizedBox(height: 14),
                _buildBankingFinancials(r),
                const SizedBox(height: 14),
                _buildDocumentsSection(r),
                const SizedBox(height: 24),
                _buildSubmitButton(r),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── AppBar ─────────────────────────────────────────────────────────────────

  AppBar _buildAppBar(ResponsiveHelper r) => AppBar(
    backgroundColor: AppColors.bgItem,
    elevation: 0,
    titleSpacing: 0,
    leading: IconButton(
      icon: const Icon(
        Icons.arrow_back_ios_new,
        color: AppColors.textPrimary,
        size: 18,
      ),
      onPressed: () => Navigator.pop(context),
    ),
    title: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'Edit Vendor',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                gradient: AppColors.gradient,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 5),
            ShaderMask(
              shaderCallback: (b) => AppColors.gradient.createShader(b),
              child: const Text(
                'Update vendor details',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 10,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ],
    ),
    actions: [
      GestureDetector(
        onTap: _isSubmitting ? null : _submit,
        child: Container(
          margin: const EdgeInsets.only(right: 14, top: 10, bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            gradient: _isSubmitting ? null : AppColors.gradient,
            color: _isSubmitting ? AppColors.bgCard : null,
            borderRadius: BorderRadius.circular(8),
            boxShadow: _isSubmitting
                ? []
                : [
                    BoxShadow(
                      color: AppColors.accentBlue.withOpacity(0.3),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          child: _isSubmitting
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
              : const Text(
                  'Save Changes',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
        ),
      ),
    ],
  );

  // ══════════════════════════════════════════════════════════════════════════
  // SECTIONS
  // ══════════════════════════════════════════════════════════════════════════

  Widget _buildBasicInfo(ResponsiveHelper r) => _card(
    icon: Icons.person_outline,
    title: 'BASIC INFORMATION',
    r: r,
    child: Column(
      children: [
        _field(
          'Vendor Name',
          _nameCtrl,
          r,
          required: true,
          hint: 'Enter vendor name',
        ),
        const SizedBox(height: 12),
        _field('Company Name', _companyCtrl, r, hint: 'Enter company name'),
        const SizedBox(height: 12),
        _field(
          'Shop / Display Name',
          _shopDisplayCtrl,
          r,
          hint: 'Enter shop display name',
        ),
        const SizedBox(height: 12),
        _dropdown(
          label: 'Vendor Category',
          value: _category,
          items: _categoryOptions,
          onChanged: (v) => setState(() => _category = v!),
          r: r,
        ),
      ],
    ),
  );

  Widget _buildContactLocation(ResponsiveHelper r) => _card(
    icon: Icons.location_on_outlined,
    title: 'CONTACT & LOCATION',
    r: r,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _field(
          'Shop Full Address',
          _addressCtrl,
          r,
          hint: 'Enter full address including pincode',
          maxLines: 2,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _field(
                'Email Address',
                _emailCtrl,
                r,
                hint: 'email@example.com',
                keyboardType: TextInputType.emailAddress,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _field(
                'Google Map Link',
                _mapLinkCtrl,
                r,
                hint: 'https://maps.app.goo.gl...',
                keyboardType: TextInputType.url,
                onChanged: (_) => setState(() {}),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _field(
                'Mobile Number',
                _mobileCtrl,
                r,
                hint: '10 Digit Mobile',
                keyboardType: TextInputType.phone,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _field(
                'Work / Landline',
                _workPhoneCtrl,
                r,
                hint: 'STD + Number',
                keyboardType: TextInputType.phone,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildMapPreview(r),
        const SizedBox(height: 12),
        _buildTagsField(r),
      ],
    ),
  );

  Widget _buildMapPreview(ResponsiveHelper r) {
    final hasUrl = _mapLinkCtrl.text.trim().isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel('Map Preview', r),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          height: 140,
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: hasUrl
                  ? AppColors.accentBlue.withOpacity(0.3)
                  : AppColors.borderColor.withOpacity(0.2),
            ),
          ),
          child: hasUrl
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    color: AppColors.bgItem,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ShaderMask(
                          shaderCallback: (b) =>
                              AppColors.gradient.createShader(b),
                          child: const Icon(
                            Icons.map_outlined,
                            size: 36,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _mapLinkCtrl.text.trim(),
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 11,
                            color: AppColors.accentBlue,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 6),
                        GestureDetector(
                          onTap: () async {
                            final uri = Uri.parse(_mapLinkCtrl.text.trim());
                            if (await canLaunchUrl(uri)) {
                              await launchUrl(
                                uri,
                                mode: LaunchMode.externalApplication,
                              );
                            } else {
                              ToastHelper.showError('Could not open map URL');
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              gradient: AppColors.gradient,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.open_in_new,
                                  size: 12,
                                  color: Colors.white,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'Open in Maps',
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 11,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.location_off_outlined,
                      size: 32,
                      color: AppColors.textMuted.withOpacity(0.4),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Paste Map URL to see preview',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _buildTagsField(ResponsiveHelper r) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _fieldLabel('Tags', r),
      const SizedBox(height: 6),
      Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_tags.isNotEmpty) ...[
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: _tags
                    .map(
                      (tag) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.accentBlue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.accentBlue.withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              tag,
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 12,
                                color: AppColors.accentBlue,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(width: 6),
                            GestureDetector(
                              onTap: () => _removeTag(tag),
                              child: const Icon(
                                Icons.close,
                                size: 14,
                                color: AppColors.accentBlue,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 8),
              const Divider(height: 1, color: Color(0xFFEEEEEE)),
              const SizedBox(height: 8),
            ],
            TextField(
              controller: _tagInputCtrl,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 13,
                color: AppColors.textPrimary,
              ),
              decoration: const InputDecoration(
                hintText: 'Type and press Enter',
                hintStyle: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  color: AppColors.textMuted,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
              onSubmitted: _addTag,
              textInputAction: TextInputAction.done,
            ),
          ],
        ),
      ),
      const SizedBox(height: 4),
      const Text(
        'These tags are used to filter shops when sending procurement requests.',
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: 10,
          color: AppColors.textMuted,
          fontStyle: FontStyle.italic,
        ),
      ),
    ],
  );

  Widget _buildTaxStatutory(ResponsiveHelper r) => _card(
    icon: Icons.account_balance_outlined,
    title: 'TAX & STATUTORY DETAILS',
    r: r,
    child: Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _field('GSTIN', _gstinCtrl, r, hint: 'Enter GSTIN'),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _field('PAN Number', _panCtrl, r, hint: 'Enter PAN'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _field('TAN Number', _tanCtrl, r, hint: 'Enter TAN'),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _field('MSME No', _msmeCtrl, r, hint: 'Enter MSME No'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _field('CIN', _cinCtrl, r, hint: 'Enter CIN')),
            const SizedBox(width: 12),
            Expanded(
              child: _dropdown(
                label: 'Business Structure',
                value: _businessStructure,
                items: _businessOptions,
                onChanged: (v) => setState(() => _businessStructure = v!),
                r: r,
              ),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _buildBankingFinancials(ResponsiveHelper r) => _card(
    icon: Icons.account_balance_wallet_outlined,
    title: 'BANKING & FINANCIALS',
    r: r,
    child: Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _field(
                'Bank Name',
                _bankNameCtrl,
                r,
                hint: 'Enter bank name',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _field(
                'Account Holder',
                _accHolderCtrl,
                r,
                hint: 'Enter holder name',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _field(
                'Account Number',
                _accNumCtrl,
                r,
                hint: 'Enter account number',
                keyboardType: TextInputType.number,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _field('IFSC Code', _ifscCtrl, r, hint: 'Enter IFSC code'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _field(
                'Branch',
                _branchCtrl,
                r,
                hint: 'Enter branch name',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _field('UPI ID', _upiCtrl, r, hint: 'Enter UPI ID'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _dropdown(
                label: 'Payment Terms',
                value: _paymentTerms,
                items: _paymentOptions,
                onChanged: (v) => setState(() => _paymentTerms = v!),
                r: r,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _field(
                'Opening Balance',
                _openingBalCtrl,
                r,
                hint: '0.00',
                keyboardType: TextInputType.number,
                prefixText: '₹',
              ),
            ),
          ],
        ),
      ],
    ),
  );

  // ── Documents Section ──────────────────────────────────────────────────────

  Widget _buildDocumentsSection(ResponsiveHelper r) => _card(
    icon: Icons.cloud_upload_outlined,
    title: 'DOCUMENTS',
    r: r,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Existing docs
        if (_existingDocs.isNotEmpty) ...[
          _fieldLabel('Existing Files', r),
          const SizedBox(height: 8),
          ..._existingDocs.asMap().entries.map((e) {
            final doc = e.value;
            final url = doc['url']?.toString() ?? '';
            final name = doc['originalName'] ?? url.split('/').last;
            final isImage = _isImageUrl(url);
            final uploadedAt = _formatDate(doc['uploadedAt']);

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.bgItem,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.borderColor.withOpacity(0.2),
                ),
              ),
              child: Row(
                children: [
                  ShaderMask(
                    shaderCallback: (b) => AppColors.gradient.createShader(b),
                    child: Icon(
                      isImage
                          ? Icons.image_outlined
                          : Icons.picture_as_pdf_outlined,
                      size: 18,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 12,
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (uploadedAt.isNotEmpty)
                          Text(
                            uploadedAt,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 10,
                              color: AppColors.textMuted,
                            ),
                          ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => _openUrl(url),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppColors.accentBlue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(
                        Icons.open_in_new,
                        size: 14,
                        color: AppColors.accentBlue,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 14),
          const Divider(height: 1, color: Color(0xFFEEEEEE)),
          const SizedBox(height: 14),
        ],

        // Upload new
        GestureDetector(
          onTap: _pickFiles,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 28),
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _newFiles.isNotEmpty
                    ? AppColors.accentBlue.withOpacity(0.3)
                    : AppColors.borderColor.withOpacity(0.2),
                width: 1.5,
              ),
            ),
            child: Column(
              children: [
                ShaderMask(
                  shaderCallback: (b) => AppColors.gradient.createShader(b),
                  child: const Icon(
                    Icons.cloud_upload_outlined,
                    size: 36,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _newFiles.isEmpty
                      ? 'Click to upload new files'
                      : '${_newFiles.length} new file${_newFiles.length == 1 ? '' : 's'} selected',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    color: _newFiles.isEmpty
                        ? AppColors.textMuted
                        : AppColors.accentBlue,
                    fontWeight: _newFiles.isEmpty
                        ? FontWeight.normal
                        : FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'PDF, Images, or any document',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 11,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),

        // New file list
        if (_newFiles.isNotEmpty) ...[
          const SizedBox(height: 10),
          ..._newFiles.asMap().entries.map((e) {
            final name = e.value.path.split('/').last;
            return Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.bgItem,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.borderColor.withOpacity(0.2),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.insert_drive_file_outlined,
                    size: 16,
                    color: AppColors.accentBlue,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      name,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => setState(() => _newFiles.removeAt(e.key)),
                    child: const Icon(
                      Icons.close,
                      size: 16,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ],
    ),
  );

  // ── Submit Button ──────────────────────────────────────────────────────────

  Widget _buildSubmitButton(ResponsiveHelper r) => GestureDetector(
    onTap: _isSubmitting ? null : _submit,
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 15),
      decoration: BoxDecoration(
        gradient: _isSubmitting ? null : AppColors.gradient,
        color: _isSubmitting ? AppColors.bgCard : null,
        borderRadius: BorderRadius.circular(14),
        boxShadow: _isSubmitting
            ? []
            : [
                BoxShadow(
                  color: AppColors.accentBlue.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Center(
        child: _isSubmitting
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : const Text(
                'Update Vendor',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
      ),
    ),
  );

  // ══════════════════════════════════════════════════════════════════════════
  // SHARED CARD SHELL  (identical to CreateVendorPage)
  // ══════════════════════════════════════════════════════════════════════════

  Widget _card({
    required IconData icon,
    required String title,
    required Widget child,
    required ResponsiveHelper r,
  }) => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.04),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: const BoxDecoration(
            color: AppColors.bgItem,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  gradient: AppColors.gradient,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: Colors.white, size: 15),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
        Padding(padding: const EdgeInsets.all(14), child: child),
      ],
    ),
  );

  // ══════════════════════════════════════════════════════════════════════════
  // FIELD HELPERS  (identical to CreateVendorPage)
  // ══════════════════════════════════════════════════════════════════════════

  Widget _fieldLabel(String label, ResponsiveHelper r) => Text(
    label,
    style: TextStyle(
      fontFamily: 'Poppins',
      fontSize: r.getFontSize(12),
      fontWeight: FontWeight.w600,
      color: AppColors.textSecond,
    ),
  );

  Widget _field(
    String label,
    TextEditingController ctrl,
    ResponsiveHelper r, {
    bool required = false,
    String hint = '',
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? prefixText,
    Function(String)? onChanged,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      RichText(
        text: TextSpan(
          text: label,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: r.getFontSize(12),
            fontWeight: FontWeight.w600,
            color: AppColors.textSecond,
          ),
          children: [
            if (required)
              const TextSpan(
                text: ' *',
                style: TextStyle(color: Colors.red),
              ),
          ],
        ),
      ),
      const SizedBox(height: 6),
      TextFormField(
        controller: ctrl,
        maxLines: maxLines,
        keyboardType: keyboardType,
        onChanged: onChanged,
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: r.getFontSize(13),
          color: AppColors.textPrimary,
        ),
        validator: required
            ? (v) => (v == null || v.trim().isEmpty) ? 'Required' : null
            : null,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
            fontFamily: 'Poppins',
            fontSize: r.getFontSize(13),
            color: AppColors.textMuted,
          ),
          prefixText: prefixText,
          prefixStyle: TextStyle(
            fontFamily: 'Poppins',
            fontSize: r.getFontSize(13),
            color: AppColors.textSecond,
          ),
          filled: true,
          fillColor: AppColors.bgCard,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(
              color: AppColors.borderColor.withOpacity(0.2),
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(
              color: AppColors.borderColor.withOpacity(0.2),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(
              color: AppColors.accentBlue,
              width: 1.5,
            ),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Colors.redAccent, width: 1),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
          ),
          errorStyle: const TextStyle(
            fontFamily: 'Poppins',
            color: Colors.redAccent,
            fontSize: 10,
          ),
        ),
      ),
    ],
  );

  Widget _dropdown({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    required ResponsiveHelper r,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: r.getFontSize(12),
          fontWeight: FontWeight.w600,
          color: AppColors.textSecond,
        ),
      ),
      const SizedBox(height: 6),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: items.contains(value) ? value : null,
            isExpanded: true,
            dropdownColor: Colors.white,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: r.getFontSize(13),
              color: AppColors.textPrimary,
            ),
            icon: const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: AppColors.accentBlue,
              size: 20,
            ),
            items: items
                .map(
                  (e) => DropdownMenuItem(
                    value: e,
                    child: Text(
                      e,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: r.getFontSize(13),
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                )
                .toList(),
            onChanged: onChanged,
          ),
        ),
      ),
    ],
  );

  // ── Utilities ──────────────────────────────────────────────────────────────

  bool _isImageUrl(String url) {
    final lower = url.toLowerCase();
    return lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.endsWith('.png') ||
        lower.endsWith('.webp') ||
        lower.endsWith('.gif');
  }

  String _formatDate(dynamic dateStr) {
    if (dateStr == null) return '';
    try {
      final date = DateTime.parse(dateStr.toString());
      return DateFormat('dd MMM yyyy').format(date);
    } catch (_) {
      return dateStr.toString();
    }
  }

  Future<void> _openUrl(String url) async {
    if (url.isEmpty) return;
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      ToastHelper.showError('Could not open file');
    }
  }
}
