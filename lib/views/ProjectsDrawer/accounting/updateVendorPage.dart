import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:form_field_validator/form_field_validator.dart';
import 'package:equatable/equatable.dart';
import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import '../../../services/accounting/accounts_service.dart';
import '../../../utiils/responsive_helper.dart';
import '../../../utiils/toast_helper.dart';


// Events
abstract class VendorUpdateEvent extends Equatable {
  const VendorUpdateEvent();
  @override
  List<Object?> get props => [];
}

class UpdateFormData extends VendorUpdateEvent {
  final Map<String, String> data;
  const UpdateFormData(this.data);
  @override
  List<Object?> get props => [data];
}

class UpdateVendor extends VendorUpdateEvent {}

// States
abstract class VendorUpdateState extends Equatable {
  const VendorUpdateState();
  @override
  List<Object?> get props => [];
}

class UpdateInitial extends VendorUpdateState {}
class UpdateLoading extends VendorUpdateState {}
class VendorUpdated extends VendorUpdateState {}
class UpdateError extends VendorUpdateState {
  final String message;
  const UpdateError(this.message);
  @override
  List<Object?> get props => [message];
}

// BLoC
class VendorUpdateBloc extends Bloc<VendorUpdateEvent, VendorUpdateState> {
  final Map<String, String> _formData = {};
  final String vendorId;
  final Map<String, dynamic> vendorData;

  VendorUpdateBloc(this.vendorId, this.vendorData) : super(UpdateInitial()) {
    on<UpdateFormData>(_onUpdateFormData);
    on<UpdateVendor>(_onUpdateVendor);
  }

  void _onUpdateFormData(UpdateFormData event, Emitter<VendorUpdateState> emit) {
    _formData.addAll(event.data);
  }

  void _onUpdateVendor(UpdateVendor event, Emitter<VendorUpdateState> emit) async {
    emit(UpdateLoading());
    
    try {
      final firstName = _formData['firstName']?.trim() ?? '';
      final lastName = _formData['lastName']?.trim() ?? '';
      final email = _formData['email']?.trim() ?? '';
      final phone = _formData['phone']?.trim() ?? '';
      final mobile = _formData['mobile']?.trim() ?? phone;
      
      // Create the phone as JSON string (like in create vendor)
      final phoneJson = '{"work":"$phone","mobile":"$mobile"}';
      
      final vendorName = '$firstName $lastName'.trim();
      final companyName = _formData['companyName']?.trim();
      final finalCompanyName = companyName?.isNotEmpty == true ? companyName! : vendorName;
      
      print('🔄 Calling updateVendor API with:');
      print('  - ID: $vendorId');
      print('  - Name: $vendorName');
      print('  - Company: $finalCompanyName');
      print('  - Email: $email');
      print('  - ContactNo: $phone');
      print('  - Phone JSON: $phoneJson');
      
      // Clean currency value (remove description)
      final currencyValue = _formData['currency']?.trim() ?? 'INR';
      final cleanCurrency = currencyValue.split(' ').first; // Get just 'INR' from 'INR - Indian Rupee'
      
      print('\n=== API COMPARISON DEBUG ===');
      print('📋 WHAT CREATE VENDOR SENDS:');
      print('  organizationId: "[ORG_ID]"');
      print('  firstName: "$firstName"');
      print('  lastName: "$lastName"');
      print('  companyName: "$finalCompanyName"');
      print('  email: "$email"');
      print('  vendorLanguage: "English"');
      print('  pan: ""');
      print('  currency: "INR"');
      print('  accountsPayable: ""');
      print('  openingBalance: "0"');
      print('  paymentTerms: "Due on Receipt"');
      print('  phone: "$phoneJson"');
      print('\n📤 WHAT UPDATE VENDOR IS SENDING:');
      print('  name: "$vendorName"');
      print('  companyName: "$finalCompanyName"');
      print('  contactNo: "$phoneJson"');
      print('  email: "$email"');
      print('\n🔍 VALIDATION CHECKS:');
      print('  - Vendor ID valid: ${vendorId.isNotEmpty}');
      print('  - Name not empty: ${vendorName.isNotEmpty}');
      print('  - Email not empty: ${email.isNotEmpty}');
      print('  - Phone not empty: ${phone.isNotEmpty}');
      print('  - Company not empty: ${finalCompanyName.isNotEmpty}');
      print('============================\n');
      
      final response = await AccountsService.updateVendor(
        id: vendorId,
        name: vendorName,
        companyName: finalCompanyName,
        contactNo: phoneJson,
        email: email,
        additionalData: {
          'organizationId': vendorData['organizationId'] ?? '',
          'vendorLanguage': _formData['language']?.trim() ?? 'English',
          'currency': cleanCurrency,
        },
      );
      
      print('📡 Update API Response:');
      print('  - Success: ${response.success}');
      print('  - Status Code: ${response.statusCode}');
      print('  - Message: ${response.message}');
      print('  - Data: ${response.data}');
      
      if (response.success || response.statusCode == 201) {
        print('✅ Vendor updated successfully');
        emit(VendorUpdated());
      } else {
        print('❌ Vendor update failed: ${response.message}');
        emit(UpdateError(response.message));
      }
    } catch (e) {
      emit(UpdateError(e.toString()));
    }
  }
}

class UpdateVendorPage extends StatelessWidget {
  final String vendorId;
  final Map<String, dynamic> vendorData;
  
  const UpdateVendorPage({
    Key? key,
    required this.vendorId,
    required this.vendorData,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => VendorUpdateBloc(vendorId, vendorData),
      child: UpdateVendorView(vendorData: vendorData),
    );
  }
}

class UpdateVendorView extends StatefulWidget {
  final Map<String, dynamic> vendorData;
  
  const UpdateVendorView({Key? key, required this.vendorData}) : super(key: key);

  @override
  State<UpdateVendorView> createState() => _UpdateVendorViewState();
}

class _UpdateVendorViewState extends State<UpdateVendorView> {
  late Map<String, TextEditingController> _controllers;
  List<File> _selectedFiles = [];
  
  int _currentStep = 0;
  final List<String> _steps = ['Main Information', 'Details', 'Documents'];

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  void _initializeControllers() {
    Map<String, String> phoneData = {'work': '', 'mobile': ''};
    
    if (widget.vendorData['phone'] != null) {
      try {
        final phoneObj = widget.vendorData['phone'];
        if (phoneObj is Map) {
          phoneData['work'] = phoneObj['work']?.toString() ?? '';
          phoneData['mobile'] = phoneObj['mobile']?.toString() ?? '';
        }
      } catch (e) {
        print('Error parsing phone object: $e');
      }
    }
    
    if (phoneData['work']!.isEmpty && phoneData['mobile']!.isEmpty) {
      try {
        if (widget.vendorData['contactNo'] != null) {
          final contactData = widget.vendorData['contactNo'];
          if (contactData is String && contactData.startsWith('{')) {
            final phoneJson = jsonDecode(contactData);
            phoneData['work'] = phoneJson['work']?.toString() ?? '';
            phoneData['mobile'] = phoneJson['mobile']?.toString() ?? '';
          } else {
            phoneData['work'] = contactData.toString();
          }
        }
      } catch (e) {
        phoneData['work'] = widget.vendorData['contactNo']?.toString() ?? '';
      }
    }
    
    _controllers = {
      'firstName': TextEditingController(text: _extractFirstName()),
      'lastName': TextEditingController(text: _extractLastName()),
      'companyName': TextEditingController(text: widget.vendorData['companyName'] ?? ''),
      'email': TextEditingController(text: widget.vendorData['email'] ?? ''),
      'phone': TextEditingController(text: phoneData['work'] ?? ''),
      'mobile': TextEditingController(text: phoneData['mobile'] ?? ''),
      'language': TextEditingController(text: widget.vendorData['vendorLanguage'] ?? 'English'),
      'panNumber': TextEditingController(text: widget.vendorData['panNumber'] ?? ''),
      'currency': TextEditingController(text: widget.vendorData['currency'] ?? 'INR'),
      'accountsPayable': TextEditingController(text: widget.vendorData['accountsPayable'] ?? ''),
      'openingBalance': TextEditingController(text: widget.vendorData['openingBalance']?.toString() ?? '0'),
      'paymentTerms': TextEditingController(text: widget.vendorData['paymentTerms'] ?? 'Due on Receipt'),
    };
  }

  String _extractFirstName() {
    if (widget.vendorData['firstName'] != null && widget.vendorData['firstName'].toString().isNotEmpty) {
      return widget.vendorData['firstName'].toString();
    }
    
    final name = widget.vendorData['name']?.toString() ?? '';
    if (name.isEmpty) return '';
    
    final parts = name.split(' ');
    return parts.isNotEmpty ? parts.first : '';
  }

  String _extractLastName() {
    if (widget.vendorData['lastName'] != null && widget.vendorData['lastName'].toString().isNotEmpty) {
      return widget.vendorData['lastName'].toString();
    }
    
    final name = widget.vendorData['name']?.toString() ?? '';
    if (name.isEmpty) return '';
    
    final parts = name.split(' ');
    return parts.length > 1 ? parts.sublist(1).join(' ') : '';
  }

  @override
  void dispose() {
    _controllers.values.forEach((c) => c.dispose());
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep < _steps.length - 1) {
      setState(() => _currentStep++);
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    }
  }

  void _updateVendor() {
    final formData = <String, String>{};
    _controllers.forEach((key, controller) {
      formData[key] = controller.text;
    });
    
    context.read<VendorUpdateBloc>().add(UpdateFormData(formData));
    context.read<VendorUpdateBloc>().add(UpdateVendor());
  }
  
  void _updateDocuments() async {
    if (_selectedFiles.isEmpty) {
      ToastHelper.showError('Please select documents to upload');
      return;
    }
    
    try {
      final response = await AccountsService.updateVendorDocuments(
        id: widget.vendorData['_id'] ?? '',
        files: _selectedFiles,
        organizationId: widget.vendorData['organizationId'],
      );
      
      if (response.success) {
        ToastHelper.showSuccess('Documents updated successfully');
        // Return updated vendor data to refresh the list
        Navigator.pop(context, response.data);
      } else {
        ToastHelper.showError(response.message);
      }
    } catch (e) {
      ToastHelper.showError(e.toString());
    }
  }
  
  void _pickFiles() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx', 'jpg', 'jpeg', 'png'],
      );
      
      if (result != null) {
        setState(() {
          _selectedFiles = result.paths.map((path) => File(path!)).toList();
        });
      }
    } catch (e) {
      ToastHelper.showError('Error picking files: $e');
    }
  }
  
  IconData _getDocumentIcon(String type) {
    switch (type.toLowerCase()) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'doc':
      case 'docx':
        return Icons.description;
      case 'jpg':
      case 'jpeg':
      case 'png':
        return Icons.image;
      default:
        return Icons.insert_drive_file;
    }
  }
  
  String _formatDate(String? dateStr) {
    if (dateStr == null) return 'Unknown';
    try {
      final date = DateTime.parse(dateStr);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return 'Unknown';
    }
  }
  
  void _openDocument(String? url) {
    if (url == null || url.isEmpty) {
      ToastHelper.showError('Document URL not available');
      return;
    }
    // TODO: Implement document opening with url_launcher
    ToastHelper.showInfo('Opening: $url');
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    
    return BlocListener<VendorUpdateBloc, VendorUpdateState>(
      listener: (context, state) {
        if (state is VendorUpdated) {
          ToastHelper.showSuccess('Vendor updated successfully');
          Navigator.pop(context);
        } else if (state is UpdateError) {
          ToastHelper.showError(state.message);
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F7FA),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 1,
          title: const Text(
            'Update Vendor',
            style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF1F2937)),
          ),
          leading: IconButton(
            icon: const Icon(Icons.close, color: Color(0xFF2563EB)),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: SafeArea(
          child: Column(
            children: [
              Container(
                padding: EdgeInsets.all(responsive.getSpacing(16)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(_steps.length, (index) => _buildStepIndicator(index, responsive)),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(responsive.getSpacing(16)),
                  child: _buildStepContent(responsive),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: BlocBuilder<VendorUpdateBloc, VendorUpdateState>(
          builder: (context, state) {
            final isLoading = state is UpdateLoading;
            return Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [BoxShadow(offset: Offset(0, -2), blurRadius: 4, color: Colors.black12)],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: _currentStep > 0 ? _previousStep : () => Navigator.pop(context),
                    child: Text(
                      _currentStep > 0 ? 'Previous' : 'Cancel',
                      style: const TextStyle(color: Color(0xFF2563EB)),
                    ),
                  ),
                  Row(
                    children: [
                      ElevatedButton(
                        onPressed: !isLoading ? (_currentStep == 2 ? _updateDocuments : _updateVendor) : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: Text(
                          _currentStep == 2 ? 'Update Documents' : 'Update Vendor',
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                      if (_currentStep < _steps.length - 1) ...[
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: !isLoading ? _nextStep : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2563EB),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          child: const Text('Next', style: TextStyle(color: Colors.white)),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildStepContent(ResponsiveHelper responsive) {
    switch (_currentStep) {
      case 0:
        return Column(
          children: [
            _buildTextField('firstName', 'First Name', Icons.person, responsive),
            _buildTextField('lastName', 'Last Name', Icons.person_outline, responsive),
            _buildTextField('companyName', 'Company Name', Icons.business, responsive),
            _buildTextField('email', 'Email', Icons.email, responsive),
            _buildTextField('phone', 'Work Number', Icons.phone, responsive),
            _buildTextField('mobile', 'Mobile Number', Icons.phone_android, responsive),
            _buildDropdown('language', 'Language', ['English', 'Spanish', 'French'], responsive),
          ],
        );
      case 1:
        return Column(
          children: [
            _buildTextField('panNumber', 'PAN Number', Icons.credit_card, responsive,
                textCapitalization: TextCapitalization.characters),
            _buildDropdown('currency', 'Currency', ['INR', 'USD', 'EUR'], responsive),
            _buildTextField('accountsPayable', 'Accounts Payable', Icons.account_balance_wallet, responsive),
            _buildTextField('openingBalance', 'Opening Balance', Icons.attach_money, responsive,
                keyboardType: const TextInputType.numberWithOptions(decimal: true)),
            _buildDropdown('paymentTerms', 'Payment Terms', ['Due on Receipt', 'Net 30', 'Net 60', 'Net 90'], responsive),
          ],
        );
      case 2:
        return Column(
          children: [
            Text('Documents', style: TextStyle(fontSize: responsive.getFontSize(18), fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            
            // Existing Documents
            if (widget.vendorData['documents'] != null && (widget.vendorData['documents'] as List).isNotEmpty) ...[
              Text('Existing Documents:', style: TextStyle(fontSize: responsive.getFontSize(16), fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              ...(widget.vendorData['documents'] as List).map((doc) => Card(
                child: ListTile(
                  leading: Icon(_getDocumentIcon(doc['type'] ?? 'file')),
                  title: Text(doc['originalName'] ?? 'Document'),
                  subtitle: Text('Uploaded: ${_formatDate(doc['uploadedAt'])}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.visibility, color: Color(0xFF2563EB)),
                    onPressed: () => _openDocument(doc['url']),
                  ),
                ),
              )).toList(),
              const SizedBox(height: 16),
            ],
            
            // Upload New Documents
            Text('Upload New Documents:', style: TextStyle(fontSize: responsive.getFontSize(16), fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: _pickFiles,
              icon: const Icon(Icons.attach_file),
              label: const Text('Select Documents'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                foregroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            if (_selectedFiles.isNotEmpty) ...[
              Text('Selected Files:', style: TextStyle(fontSize: responsive.getFontSize(14), fontWeight: FontWeight.w500)),
              const SizedBox(height: 8),
              ..._selectedFiles.map((file) => Card(
                child: ListTile(
                  leading: const Icon(Icons.insert_drive_file),
                  title: Text(file.path.split('/').last),
                  trailing: IconButton(
                    icon: const Icon(Icons.remove_circle, color: Colors.red),
                    onPressed: () {
                      setState(() {
                        _selectedFiles.remove(file);
                      });
                    },
                  ),
                ),
              )).toList(),
            ],
          ],
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildTextField(String key, String label, IconData icon, ResponsiveHelper responsive,
      {TextInputType? keyboardType, TextCapitalization textCapitalization = TextCapitalization.none}) {
    final controller = _controllers[key];
    if (controller == null) return const SizedBox();
    
    return Padding(
      padding: EdgeInsets.only(bottom: responsive.getSpacing(16)),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: const Color(0xFF2563EB)),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
        keyboardType: keyboardType ?? TextInputType.text,
        textCapitalization: textCapitalization,
      ),
    );
  }

  Widget _buildDropdown(String key, String label, List<String> options, ResponsiveHelper responsive) {
    final controller = _controllers[key];
    if (controller == null) return const SizedBox();
    
    final currentValue = controller.text.isNotEmpty ? controller.text : options.first;
    
    return Padding(
      padding: EdgeInsets.only(bottom: responsive.getSpacing(16)),
      child: DropdownButtonFormField<String>(
        value: options.contains(currentValue) ? currentValue : options.first,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: const Icon(Icons.arrow_drop_down, color: Color(0xFF2563EB)),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
        items: options.map((o) => DropdownMenuItem(value: o, child: Text(o))).toList(),
        onChanged: (value) {
          if (value != null) {
            controller.text = value;
          }
        },
      ),
    );
  }

  Widget _buildStepIndicator(int index, ResponsiveHelper responsive) {
    final isActive = index == _currentStep;
    final isCompleted = index < _currentStep;
    return Column(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: isActive
                ? const Color(0xFF2563EB)
                : isCompleted
                ? Colors.green
                : Colors.grey,
            shape: BoxShape.circle,
          ),
          child: isActive
              ? const Icon(Icons.radio_button_unchecked, color: Colors.white, size: 20)
              : isCompleted
              ? const Icon(Icons.check, color: Colors.white, size: 20)
              : null,
        ),
        const SizedBox(height: 4),
        Text(
          _steps[index],
          style: TextStyle(
            fontSize: responsive.getFontSize(12),
            fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
            color: isActive ? const Color(0xFF2563EB) : const Color(0xFF9CA3AF),
          ),
        ),
      ],
    );
  }
}