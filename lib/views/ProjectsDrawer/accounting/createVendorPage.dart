// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:form_field_validator/form_field_validator.dart';
// import 'package:equatable/equatable.dart';
//
// import '../../../services/accounting/accounts_service.dart';
// import '../../../utiils/responsive_helper.dart';
// import '../../../utiils/toast_helper.dart';
//
// // Events
// abstract class VendorCreateEvent extends Equatable {
//   const VendorCreateEvent();
//   @override
//   List<Object?> get props => [];
// }
//
// class UpdateFormData extends VendorCreateEvent {
//   final Map<String, String> data;
//   const UpdateFormData(this.data);
//   @override
//   List<Object?> get props => [data];
// }
//
// class SubmitVendor extends VendorCreateEvent {}
//
// // States
// abstract class VendorCreateState extends Equatable {
//   const VendorCreateState();
//   @override
//   List<Object?> get props => [];
// }
//
// class FormInitial extends VendorCreateState {}
// class CreateLoading extends VendorCreateState {}
// class VendorCreated extends VendorCreateState {}
// class CreateError extends VendorCreateState {
//   final String message;
//   const CreateError(this.message);
//   @override
//   List<Object?> get props => [message];
// }
//
// // BLoC
// class VendorCreateBloc extends Bloc<VendorCreateEvent, VendorCreateState> {
//   final Map<String, String> _formData = {};
//   final String organizationId;
//
//   VendorCreateBloc(this.organizationId) : super(FormInitial()) {
//     on<UpdateFormData>(_onUpdateFormData);
//     on<SubmitVendor>(_onSubmitVendor);
//   }
//
//   void _onUpdateFormData(UpdateFormData event, Emitter<VendorCreateState> emit) {
//
//     _formData.addAll(event.data);
//
//   }
//
//   void _onSubmitVendor(SubmitVendor event, Emitter<VendorCreateState> emit) async {
//
//     emit(CreateLoading());
//
//     try {
//       // Validate required fields
//       final firstName = _formData['firstName']?.trim() ?? '';
//       final lastName = _formData['lastName']?.trim() ?? '';
//       final email = _formData['email']?.trim() ?? '';
//       final phone = _formData['phone']?.trim() ?? '';
//
//       if (firstName.isEmpty || lastName.isEmpty) {
//         emit(CreateError('First name and last name are required'));
//         return;
//       }
//
//       if (email.isEmpty || !email.contains('@')) {
//         emit(CreateError('Valid email is required'));
//         return;
//       }
//
//       if (phone.isEmpty || phone.length < 10) {
//         emit(CreateError('Valid phone number is required'));
//         return;
//       }
//
//       if (organizationId.isEmpty) {
//         emit(CreateError('Organization ID is missing'));
//         return;
//       }
//
//       // Format phone as JSON object with separate work and mobile
//       final mobile = _formData['mobile']?.trim() ?? phone;
//       final phoneJson = '{"work":"$phone","mobile":"$mobile"}';
//
//       final additionalData = {
//         'organizationId': organizationId,
//         'firstName': firstName,
//         'lastName': lastName,
//         'companyName': _formData['companyName']?.trim() ?? '',
//         'email': email,
//         'vendorLanguage': _formData['language']?.trim() ?? 'English',
//         'pan': _formData['panNumber']?.trim() ?? '',
//         'currency': _formData['currency']?.trim() ?? 'INR',
//         'accountsPayable': _formData['accountsPayable']?.trim() ?? '',
//         'openingBalance': _formData['openingBalance']?.trim() ?? '0',
//         'paymentTerms': _formData['paymentTerms']?.trim() ?? 'Due on Receipt',
//         'phone': phoneJson,
//       };
//
//       additionalData.forEach((key, value) {
//
//       });
//
//       final response = await AccountsService.createVendor(
//         name: '',
//         companyName: '',
//         contactNo: '',
//         email: '',
//         address: '',
//         additionalData: additionalData,
//       );
//
//       if (response.success || response.statusCode == 201) {
//
//         emit(VendorCreated());
//       } else {
//         final errorMessage = response.message.isNotEmpty ? response.message : 'Failed to create vendor';
//
//         // Try to provide more specific error message
//         String userMessage = errorMessage;
//         if (errorMessage.toLowerCase().contains('validation')) {
//           userMessage = 'Please check all required fields are filled correctly';
//         }
//
//         emit(CreateError(userMessage));
//       }
//     } catch (e, stackTrace) {
//
//       emit(CreateError(e.toString()));
//     }
//   }
// }
//
// class CreateVendorPage extends StatelessWidget {
//   final String organizationId;
//   const CreateVendorPage({Key? key, required this.organizationId}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return BlocProvider(
//       create: (context) => VendorCreateBloc(organizationId),
//       child: BlocListener<VendorCreateBloc, VendorCreateState>(
//         listener: (context, state) {
//           if (state is VendorCreated) {
//             ToastHelper.showSuccess('Vendor created successfully');
//             Navigator.pop(context);
//           } else if (state is CreateError) {
//             ToastHelper.showError(state.message);
//           }
//         },
//         child: const CreateVendorView(),
//       ),
//     );
//   }
// }
//
// class CreateVendorView extends StatefulWidget {
//   const CreateVendorView({Key? key}) : super(key: key);
//
//   @override
//   State<CreateVendorView> createState() => _CreateVendorViewState();
// }
//
// class _CreateVendorViewState extends State<CreateVendorView> {
//   final _formKey = GlobalKey<FormState>();
//   final Map<String, TextEditingController> _controllers = {
//     'firstName': TextEditingController(),
//     'lastName': TextEditingController(),
//     'companyName': TextEditingController(),
//     'email': TextEditingController(),
//     'phone': TextEditingController(),
//     'mobile': TextEditingController(),
//     'language': TextEditingController(text: 'English'),
//     'panNumber': TextEditingController(),
//     'currency': TextEditingController(text: 'INR'),
//     'accountsPayable': TextEditingController(),
//     'openingBalance': TextEditingController(text: '0'),
//     'paymentTerms': TextEditingController(text: 'Due on Receipt'),
//   };
//
//   int _currentStep = 0;
//   final List<String> _steps = ['Main Information', 'Details', 'Documents'];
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
//   void _submitVendor() {
//
//     if (!_formKey.currentState!.validate()) {
//
//       return;
//     }
//
//     final formData = <String, String>{};
//     _controllers.forEach((key, controller) {
//       formData[key] = controller.text;
//
//     });
//
//     context.read<VendorCreateBloc>().add(UpdateFormData(formData));
//
//     context.read<VendorCreateBloc>().add(SubmitVendor());
//   }
//
//   Widget _buildStepContent(ResponsiveHelper responsive) {
//     switch (_currentStep) {
//       case 0:
//         return Form(
//           key: _formKey,
//           child: Column(
//             children: [
//               _buildTextField('firstName', 'First Name', Icons.person, responsive,
//                   validator: RequiredValidator(errorText: 'First name required')),
//               _buildTextField('lastName', 'Last Name', Icons.person_outline, responsive,
//                   validator: RequiredValidator(errorText: 'Last name required')),
//               _buildTextField('companyName', 'Company Name', Icons.business, responsive),
//               _buildTextField('email', 'Email', Icons.email, responsive,
//                   validator: MultiValidator([
//                     RequiredValidator(errorText: 'Email required'),
//                     EmailValidator(errorText: 'Invalid email'),
//                   ])),
//               _buildTextField('phone', 'Work Number', Icons.phone, responsive,
//                   validator: MultiValidator([
//                     RequiredValidator(errorText: 'Phone required'),
//                     MinLengthValidator(10, errorText: 'Invalid phone'),
//                   ])),
//               _buildTextField('mobile', 'Mobile Number', Icons.phone_android, responsive,
//                   validator: MultiValidator([
//                     RequiredValidator(errorText: 'Mobile required'),
//                     MinLengthValidator(10, errorText: 'Invalid mobile'),
//                   ])),
//               _buildDropdown('language', 'Language', ['English', 'Spanish', 'French'], responsive),
//               const SizedBox(height: 20),
//               BlocBuilder<VendorCreateBloc, VendorCreateState>(
//                 builder: (context, state) {
//                   final isLoading = state is CreateLoading;
//                   return SizedBox(
//                     width: double.infinity,
//                     child: ElevatedButton(
//                       onPressed: isLoading ? null : _submitVendor,
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Colors.green,
//                         padding: const EdgeInsets.symmetric(vertical: 16),
//                         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//                       ),
//                       child: isLoading
//                           ? const SizedBox(
//                               height: 20,
//                               width: 20,
//                               child: CircularProgressIndicator(
//                                 strokeWidth: 2,
//                                 valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
//                               ),
//                             )
//                           : const Text('Create Vendor', style: TextStyle(color: Colors.white, fontSize: 16)),
//                     ),
//                   );
//                 },
//               ),
//             ],
//           ),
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
//             const SizedBox(height: 20),
//             BlocBuilder<VendorCreateBloc, VendorCreateState>(
//               builder: (context, state) {
//                 final isLoading = state is CreateLoading;
//                 return SizedBox(
//                   width: double.infinity,
//                   child: ElevatedButton(
//                     onPressed: isLoading ? null : _submitVendor,
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.green,
//                       padding: const EdgeInsets.symmetric(vertical: 16),
//                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//                     ),
//                     child: isLoading
//                         ? const SizedBox(
//                             height: 20,
//                             width: 20,
//                             child: CircularProgressIndicator(
//                               strokeWidth: 2,
//                               valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
//                             ),
//                           )
//                         : const Text('Create Vendor', style: TextStyle(color: Colors.white, fontSize: 16)),
//                   ),
//                 );
//               },
//             ),
//           ],
//         );
//       case 2:
//         return Column(
//           children: [
//             Text('Upload Documents', style: TextStyle(fontSize: responsive.getFontSize(16))),
//             const SizedBox(height: 16),
//             ElevatedButton(
//               onPressed: () {},
//               child: const Text('Add Document'),
//             ),
//             const SizedBox(height: 20),
//             BlocBuilder<VendorCreateBloc, VendorCreateState>(
//               builder: (context, state) {
//                 final isLoading = state is CreateLoading;
//                 return SizedBox(
//                   width: double.infinity,
//                   child: ElevatedButton(
//                     onPressed: isLoading ? null : _submitVendor,
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.green,
//                       padding: const EdgeInsets.symmetric(vertical: 16),
//                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//                     ),
//                     child: isLoading
//                         ? const SizedBox(
//                             height: 20,
//                             width: 20,
//                             child: CircularProgressIndicator(
//                               strokeWidth: 2,
//                               valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
//                             ),
//                           )
//                         : const Text('Create Vendor', style: TextStyle(color: Colors.white, fontSize: 16)),
//                   ),
//                 );
//               },
//             ),
//           ],
//         );
//       default:
//         return const SizedBox.shrink();
//     }
//   }
//
//   Widget _buildTextField(String key, String label, IconData icon, ResponsiveHelper responsive,
//       {String? Function(String?)? validator, TextInputType? keyboardType, TextCapitalization textCapitalization = TextCapitalization.none}) {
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
//         validator: validator,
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
//   @override
//   Widget build(BuildContext context) {
//     final responsive = ResponsiveHelper(context);
//     return Scaffold(
//       backgroundColor: const Color(0xFFF5F7FA),
//       appBar: AppBar(
//         backgroundColor: Colors.white,
//         elevation: 1,
//         title: const Text(
//           'Create New Vendor',
//           style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF1F2937)),
//         ),
//         leading: IconButton(
//           icon: const Icon(Icons.close, color: Color(0xFF2563EB)),
//           onPressed: () => Navigator.pop(context),
//         ),
//       ),
//       body: SafeArea(
//         child: BlocConsumer<VendorCreateBloc, VendorCreateState>(
//           listener: (context, state) {
//             if (state is CreateError) {
//               ToastHelper.showError(state.message);
//             } else if (state is VendorCreated) {
//               ToastHelper.showSuccess('Vendor created successfully');
//               Navigator.pop(context, true);
//             }
//           },
//           builder: (context, state) {
//             return Column(
//               children: [
//                 // Step Indicators
//                 Container(
//                   padding: EdgeInsets.all(responsive.getSpacing(16)),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                     children: List.generate(_steps.length, (index) => _buildStepIndicator(index, responsive)),
//                   ),
//                 ),
//                 // Form Content
//                 Expanded(
//                   child: SingleChildScrollView(
//                     padding: EdgeInsets.all(responsive.getSpacing(16)),
//                     child: _buildStepContent(responsive),
//                   ),
//                 ),
//               ],
//             );
//           },
//         ),
//       ),
//       bottomNavigationBar: BlocBuilder<VendorCreateBloc, VendorCreateState>(
//         builder: (context, state) {
//           final isLoading = state is CreateLoading;
//           return Container(
//             padding: const EdgeInsets.all(16),
//             decoration: const BoxDecoration(
//               color: Colors.white,
//               boxShadow: [BoxShadow(offset: Offset(0, -2), blurRadius: 4, color: Colors.black12)],
//             ),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 TextButton(
//                   onPressed: _currentStep > 0 ? _previousStep : () => Navigator.pop(context),
//                   child: Text(
//                     _currentStep > 0 ? 'Previous' : 'Cancel',
//                     style: const TextStyle(color: Color(0xFF2563EB)),
//                   ),
//                 ),
//                 ElevatedButton(
//                   onPressed: !isLoading ? _submitVendor : null,
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: const Color(0xFF2563EB),
//                     padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//                     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//                   ),
//                   child: isLoading
//                       ? const SizedBox(
//                     width: 20,
//                     height: 20,
//                     child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
//                   )
//                       : const Text('Create Vendor', style: TextStyle(color: Colors.white)),
//                 ),
//                 if (_currentStep < _steps.length - 1)
//                   ElevatedButton(
//                     onPressed: !isLoading ? _nextStep : null,
//                     style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB)),
//                     child: const Text('Next', style: TextStyle(color: Colors.white)),
//                   )
//                 else
//                   const SizedBox(width: 60),
//               ],
//             ),
//           );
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
// import 'dart:io';
// import 'package:file_picker/file_picker.dart';
// import '../../../services/accounting/accounts_service.dart';
// import '../../../utils/responsive_helper.dart'; // Make sure utils path is correct
// import '../../../utils/toast_helper.dart';

// class CreateVendorPage extends StatefulWidget {
//   final String organizationId;
//   const CreateVendorPage({super.key, required this.organizationId});

//   @override
//   State<CreateVendorPage> createState() => _CreateVendorPageState();
// }

// class _CreateVendorPageState extends State<CreateVendorPage> {
//   final _formKey = GlobalKey<FormState>();
//   bool _isSubmitting = false;

//   // Controllers
//   final _nameCtrl = TextEditingController();
//   final _companyCtrl = TextEditingController();
//   final _shopDisplayCtrl = TextEditingController();
//   final _addressCtrl = TextEditingController();
//   final _emailCtrl = TextEditingController();
//   final _mobileCtrl = TextEditingController();
//   final _workPhoneCtrl = TextEditingController();
//   final _gstinCtrl = TextEditingController();
//   final _panCtrl = TextEditingController();
//   final _tanCtrl = TextEditingController();
//   final _msmeCtrl = TextEditingController();
//   final _cinCtrl = TextEditingController();

//   // Bank Details
//   final _bankNameCtrl = TextEditingController();
//   final _accHolderCtrl = TextEditingController();
//   final _accNumCtrl = TextEditingController();
//   final _ifscCtrl = TextEditingController();
//   final _branchCtrl = TextEditingController();
//   final _upiCtrl = TextEditingController();
//   final _openingBalCtrl = TextEditingController();

//   // Dropdowns
//   String _category = 'Consumables';
//   String _businessStructure = 'Proprietorship';
//   String _paymentTerms = 'Net 7 days';

//   List<File> _shopImages = [];
//   List<File> _documents = [];

//   Future<void> _pickFiles(bool isImage) async {
//     final result = await FilePicker.platform.pickFiles(
//       allowMultiple: true,
//       type: isImage ? FileType.image : FileType.any,
//     );

//     if (result != null) {
//       setState(() {
//         if (isImage) {
//           _shopImages.addAll(result.paths.map((path) => File(path!)));
//         } else {
//           _documents.addAll(result.paths.map((path) => File(path!)));
//         }
//       });
//     }
//   }

//   Future<void> _submit() async {
//     if (!_formKey.currentState!.validate()) return;
//     setState(() => _isSubmitting = true);

//     try {
//       final phoneJson = '{"work":"${_workPhoneCtrl.text}","mobile":"${_mobileCtrl.text}"}';

//       final additionalData = {
//         'organizationId': widget.organizationId,
//         'firstName': _nameCtrl.text, // Assuming name is first name for now
//         'shopDisplayName': _shopDisplayCtrl.text,
//         'vendorCategory': _category,
//         'shopFullAddress': _addressCtrl.text,
//         'gstin': _gstinCtrl.text,
//         'pan': _panCtrl.text,
//         'tan': _tanCtrl.text,
//         'msmeNo': _msmeCtrl.text,
//         'cin': _cinCtrl.text,
//         'businessStructure': _businessStructure,
//         'bankName': _bankNameCtrl.text,
//         'accHolderName': _accHolderCtrl.text,
//         'bankAccNo': _accNumCtrl.text,
//         'ifscCode': _ifscCtrl.text,
//         'bankBranch': _branchCtrl.text,
//         'upiId': _upiCtrl.text,
//         'paymentTerms': _paymentTerms,
//         'openingBalance': double.tryParse(_openingBalCtrl.text) ?? 0,
//       };

//       // Combine all files
//       List<File> allFiles = [..._shopImages, ..._documents];

//       final res = await AccountsService.createVendor(
//         name: _nameCtrl.text,
//         companyName: _companyCtrl.text,
//         contactNo: phoneJson,
//         email: _emailCtrl.text,
//         address: _addressCtrl.text,
//         files: allFiles.isNotEmpty ? allFiles : null,
//         additionalData: additionalData,
//       );

//       if (res.success) {
//         ToastHelper.showSuccess("Vendor Created Successfully");
//         Navigator.pop(context, true);
//       } else {
//         ToastHelper.showError(res.message);
//       }
//     } catch (e) {
//       ToastHelper.showError("Error: $e");
//     } finally {
//       setState(() => _isSubmitting = false);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF5F7FA),
//       appBar: AppBar(
//         title: const Text("Create Vendor", style: TextStyle(color: Colors.black)),
//         backgroundColor: Colors.white,
//         elevation: 1,
//         iconTheme: const IconThemeData(color: Colors.black),
//         actions: [
//           Padding(
//             padding: const EdgeInsets.only(right: 16.0),
//             child: ElevatedButton(
//               onPressed: _isSubmitting ? null : _submit,
//               style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
//               child: _isSubmitting
//                   ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
//                   : const Text("Save Changes"),
//             ),
//           )
//         ],
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Form(
//           key: _formKey,
//           child: Column(
//             children: [
//               _buildSection("BASIC INFORMATION", [
//                 _buildTextField("Vendor Name *", _nameCtrl, required: true),
//                 _buildTextField("Company Name", _companyCtrl),
//                 _buildTextField("Shop / Display Name", _shopDisplayCtrl),
//                 _buildDropdown("Vendor Category", _category, ["Consumables", "Services", "Hardware"], (v) => setState(() => _category = v!)),
//               ]),

//               _buildSection("CONTACT & LOCATION", [
//                 _buildTextField("Shop Full Address", _addressCtrl, maxLines: 2),
//                 Row(children: [
//                   Expanded(child: _buildTextField("Email Address", _emailCtrl)),
//                   const SizedBox(width: 16),
//                   Expanded(child: _buildTextField("Work / Landline", _workPhoneCtrl)),
//                 ]),
//                 Row(children: [
//                   Expanded(child: _buildTextField("Mobile Number", _mobileCtrl)),
//                   const SizedBox(width: 16),
//                   // Placeholder for map link or google map logic
//                   const Expanded(child: SizedBox()),
//                 ]),
//               ]),

//               _buildSection("TAX & STATUTORY DETAILS", [
//                 Row(children: [
//                   Expanded(child: _buildTextField("GSTIN", _gstinCtrl)),
//                   const SizedBox(width: 16),
//                   Expanded(child: _buildTextField("PAN Number", _panCtrl)),
//                   const SizedBox(width: 16),
//                   Expanded(child: _buildTextField("TAN Number", _tanCtrl)),
//                 ]),
//                 Row(children: [
//                   Expanded(child: _buildTextField("MSME No", _msmeCtrl)),
//                   const SizedBox(width: 16),
//                   Expanded(child: _buildTextField("CIN", _cinCtrl)),
//                   const SizedBox(width: 16),
//                   Expanded(child: _buildDropdown("Business Structure", _businessStructure, ["Proprietorship", "Partnership", "LLP"], (v) => setState(() => _businessStructure = v!))),
//                 ]),
//               ]),

//               _buildSection("BANKING & FINANCIALS", [
//                 Row(children: [
//                   Expanded(child: _buildTextField("Bank Name", _bankNameCtrl)),
//                   const SizedBox(width: 16),
//                   Expanded(child: _buildTextField("Account Holder", _accHolderCtrl)),
//                 ]),
//                 Row(children: [
//                   Expanded(child: _buildTextField("Account Number", _accNumCtrl)),
//                   const SizedBox(width: 16),
//                   Expanded(child: _buildTextField("IFSC Code", _ifscCtrl)),
//                 ]),
//                 Row(children: [
//                   Expanded(child: _buildTextField("Branch", _branchCtrl)),
//                   const SizedBox(width: 16),
//                   Expanded(child: _buildTextField("UPI ID", _upiCtrl)),
//                 ]),
//                 Row(children: [
//                   Expanded(child: _buildDropdown("Payment Terms", _paymentTerms, ["Net 7 days", "Net 15 days", "Immediate"], (v) => setState(() => _paymentTerms = v!))),
//                   const SizedBox(width: 16),
//                   Expanded(child: _buildTextField("Opening Balance", _openingBalCtrl, isNumber: true)),
//                 ]),
//               ]),

//               _buildSection("UPLOAD DOCUMENTS", [
//                 InkWell(
//                   onTap: () => _pickFiles(false),
//                   child: Container(
//                     height: 100,
//                     width: double.infinity,
//                     decoration: BoxDecoration(
//                         border: Border.all(color: Colors.grey.shade300, style: BorderStyle.solid),
//                         borderRadius: BorderRadius.circular(8),
//                         color: Colors.white
//                     ),
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         const Icon(Icons.cloud_upload_outlined, size: 30, color: Colors.grey),
//                         const SizedBox(height: 8),
//                         Text("Click to upload files (${_documents.length + _shopImages.length} selected)", style: const TextStyle(color: Colors.grey)),
//                       ],
//                     ),
//                   ),
//                 )
//               ]),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildSection(String title, List<Widget> children) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 20),
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(children: [
//             const Icon(Icons.info_outline, size: 16, color: Colors.blue),
//             const SizedBox(width: 8),
//             Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87)),
//           ]),
//           const Divider(height: 24),
//           ...children.map((c) => Padding(padding: const EdgeInsets.only(bottom: 12), child: c)),
//         ],
//       ),
//     );
//   }

//   Widget _buildTextField(String label, TextEditingController ctrl, {bool required = false, int maxLines = 1, bool isNumber = false}) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         RichText(text: TextSpan(text: label, style: const TextStyle(fontSize: 11, color: Colors.black54, fontWeight: FontWeight.bold), children: [if(required) const TextSpan(text: " *", style: TextStyle(color: Colors.red))])),
//         const SizedBox(height: 6),
//         TextFormField(
//           controller: ctrl,
//           maxLines: maxLines,
//           keyboardType: isNumber ? TextInputType.number : TextInputType.text,
//           validator: required ? (v) => (v == null || v.isEmpty) ? "Required" : null : null,
//           decoration: InputDecoration(
//             isDense: true,
//             border: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: BorderSide(color: Colors.grey.shade300)),
//             enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: BorderSide(color: Colors.grey.shade300)),
//             filled: true,
//             fillColor: Colors.white,
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildDropdown(String label, String value, List<String> items, Function(String?) onChanged) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(label, style: const TextStyle(fontSize: 11, color: Colors.black54, fontWeight: FontWeight.bold)),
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
//               items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
//               onChanged: onChanged,
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import '../../../services/accounting/accounts_service.dart';

class CreateVendorPage extends StatefulWidget {
  final String organizationId;
  const CreateVendorPage({super.key, required this.organizationId});

  @override
  State<CreateVendorPage> createState() => _CreateVendorPageState();
}

class _CreateVendorPageState extends State<CreateVendorPage> {
  final _formKey = GlobalKey<FormState>();
  bool _isSubmitting = false;

  // ── Controllers ────────────────────────────────────────────────────────────
  final _nameCtrl = TextEditingController();
  final _companyCtrl = TextEditingController();
  final _shopDisplayCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _mobileCtrl = TextEditingController();
  final _workPhoneCtrl = TextEditingController();
  final _mapLinkCtrl = TextEditingController(); // NEW: Google Map Link
  final _gstinCtrl = TextEditingController();
  final _panCtrl = TextEditingController();
  final _tanCtrl = TextEditingController();
  final _msmeCtrl = TextEditingController();
  final _cinCtrl = TextEditingController();
  final _bankNameCtrl = TextEditingController();
  final _accHolderCtrl = TextEditingController();
  final _accNumCtrl = TextEditingController();
  final _ifscCtrl = TextEditingController();
  final _branchCtrl = TextEditingController();
  final _upiCtrl = TextEditingController();
  final _openingBalCtrl = TextEditingController();
  final _tagInputCtrl = TextEditingController(); // NEW: Tags input

  // ── Dropdowns ──────────────────────────────────────────────────────────────
  String _category = 'Consumables';
  String _businessStructure = 'Proprietorship';
  String _paymentTerms = 'Net 7 days';

  // ── NEW: Tags list ─────────────────────────────────────────────────────────
  List<String> _tags = [];

  // ── Files ──────────────────────────────────────────────────────────────────
  List<File> _shopImages = [];
  List<File> _documents = [];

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

  // ── File picker ────────────────────────────────────────────────────────────

  Future<void> _pickFiles(bool isImage) async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: isImage ? FileType.image : FileType.any,
    );
    if (result != null) {
      setState(() {
        if (isImage) {
          _shopImages.addAll(result.paths.map((p) => File(p!)));
        } else {
          _documents.addAll(result.paths.map((p) => File(p!)));
        }
      });
    }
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

  // ── Submit ─────────────────────────────────────────────────────────────────

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);
    try {
      final phoneJson =
          '{"work":"${_workPhoneCtrl.text}","mobile":"${_mobileCtrl.text}"}';

      final additionalData = {
        'organizationId': widget.organizationId,
        'firstName': _nameCtrl.text,
        'shopDisplayName': _shopDisplayCtrl.text,
        'vendorCategory': _category,
        'shopFullAddress': _addressCtrl.text,
        'googleMapLink': _mapLinkCtrl.text.trim(), // NEW
        'tags': _tags, // NEW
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
      };

      final allFiles = [..._shopImages, ..._documents];

      final res = await AccountsService.createVendor(
        name: _nameCtrl.text,
        companyName: _companyCtrl.text,
        contactNo: phoneJson,
        email: _emailCtrl.text,
        address: _addressCtrl.text,
        files: allFiles.isNotEmpty ? allFiles : null,
        additionalData: additionalData,
      );

      if (res.success) {
        ToastHelper.showSuccess('Vendor Created Successfully');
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
                _buildUploadSection(r),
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
          'Create Vendor',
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
                'Fill vendor details',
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

  // ── Basic Information ──────────────────────────────────────────────────────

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
          items: const [
            'Consumables',
            'Services',
            'Hardware',
            'Raw Materials',
            'Equipment',
            'Other',
          ],
          onChanged: (v) => setState(() => _category = v!),
          r: r,
        ),
      ],
    ),
  );

  // ── Contact & Location ─────────────────────────────────────────────────────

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

        // Email + Google Map Link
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

        // Mobile + Work phone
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

        // Map Preview — shows when URL is pasted
        _buildMapPreview(r),

        const SizedBox(height: 12),

        // Tags
        _buildTagsField(r),
      ],
    ),
  );

  // ── Map Preview widget ─────────────────────────────────────────────────────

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
              ? Stack(
                  children: [
                    ClipRRect(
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
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                gradient: AppColors.gradient,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                'Map URL Saved',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 11,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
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

  // ── Tags Field ─────────────────────────────────────────────────────────────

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
            // Chips for added tags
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
            // Input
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

  // ── Tax & Statutory ────────────────────────────────────────────────────────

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
                items: const [
                  'Proprietorship',
                  'Partnership',
                  'LLP',
                  'Private Limited',
                  'Public Limited',
                ],
                onChanged: (v) => setState(() => _businessStructure = v!),
                r: r,
              ),
            ),
          ],
        ),
      ],
    ),
  );

  // ── Banking & Financials ───────────────────────────────────────────────────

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
                items: const [
                  'Net 7 days',
                  'Net 15 days',
                  'Net 30 days',
                  'Immediate',
                  'Advance',
                ],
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

  // ── Upload Documents ───────────────────────────────────────────────────────

  Widget _buildUploadSection(ResponsiveHelper r) => _card(
    icon: Icons.cloud_upload_outlined,
    title: 'UPLOAD DOCUMENTS',
    r: r,
    child: Column(
      children: [
        GestureDetector(
          onTap: () => _pickFiles(false),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 28),
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _documents.isNotEmpty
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
                  _documents.isEmpty
                      ? 'Click to upload files'
                      : '${_documents.length} file${_documents.length == 1 ? '' : 's'} selected',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    color: _documents.isEmpty
                        ? AppColors.textMuted
                        : AppColors.accentBlue,
                    fontWeight: _documents.isEmpty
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
        // File list preview
        if (_documents.isNotEmpty) ...[
          const SizedBox(height: 10),
          ..._documents.asMap().entries.map((e) {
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
                    onTap: () => setState(() => _documents.removeAt(e.key)),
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
                'Save Vendor',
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
  // SHARED CARD SHELL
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
        // Card header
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
  // FIELD HELPERS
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
}
