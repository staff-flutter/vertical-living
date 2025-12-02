import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:form_field_validator/form_field_validator.dart';
import 'package:equatable/equatable.dart';

import '../../../services/accounting/accounts_service.dart';
import '../../../utiils/responsive_helper.dart';
import '../../../utiils/toast_helper.dart';

// Events
abstract class VendorCreateEvent extends Equatable {
  const VendorCreateEvent();
  @override
  List<Object?> get props => [];
}

class UpdateFormData extends VendorCreateEvent {
  final Map<String, String> data;
  const UpdateFormData(this.data);
  @override
  List<Object?> get props => [data];
}

class SubmitVendor extends VendorCreateEvent {}

// States
abstract class VendorCreateState extends Equatable {
  const VendorCreateState();
  @override
  List<Object?> get props => [];
}

class FormInitial extends VendorCreateState {}
class CreateLoading extends VendorCreateState {}
class VendorCreated extends VendorCreateState {}
class CreateError extends VendorCreateState {
  final String message;
  const CreateError(this.message);
  @override
  List<Object?> get props => [message];
}

// BLoC
class VendorCreateBloc extends Bloc<VendorCreateEvent, VendorCreateState> {
  final Map<String, String> _formData = {};
  final String organizationId;


  VendorCreateBloc(this.organizationId) : super(FormInitial()) {
    on<UpdateFormData>(_onUpdateFormData);
    on<SubmitVendor>(_onSubmitVendor);
  }

  void _onUpdateFormData(UpdateFormData event, Emitter<VendorCreateState> emit) {
    print('🔄 UpdateFormData called');
    print('📝 New form data: ${event.data}');
    _formData.addAll(event.data);
    print('📋 Complete form data: $_formData');
  }

  void _onSubmitVendor(SubmitVendor event, Emitter<VendorCreateState> emit) async {
    print('🚀 SubmitVendor called');
    print('📋 Organization ID: "$organizationId"');
    print('📋 Current form data: $_formData');
    
    emit(CreateLoading());
    
    try {
      // Validate required fields
      final firstName = _formData['firstName']?.trim() ?? '';
      final lastName = _formData['lastName']?.trim() ?? '';
      final email = _formData['email']?.trim() ?? '';
      final phone = _formData['phone']?.trim() ?? '';
      
      if (firstName.isEmpty || lastName.isEmpty) {
        emit(CreateError('First name and last name are required'));
        return;
      }
      
      if (email.isEmpty || !email.contains('@')) {
        emit(CreateError('Valid email is required'));
        return;
      }
      
      if (phone.isEmpty || phone.length < 10) {
        emit(CreateError('Valid phone number is required'));
        return;
      }
      
      if (organizationId.isEmpty) {
        emit(CreateError('Organization ID is missing'));
        return;
      }
      
      // Format phone as JSON object with separate work and mobile
      final mobile = _formData['mobile']?.trim() ?? phone;
      final phoneJson = '{"work":"$phone","mobile":"$mobile"}';
      
      final additionalData = {
        'organizationId': organizationId,
        'firstName': firstName,
        'lastName': lastName,
        'companyName': _formData['companyName']?.trim() ?? '',
        'email': email,
        'vendorLanguage': _formData['language']?.trim() ?? 'English',
        'pan': _formData['panNumber']?.trim() ?? '',
        'currency': _formData['currency']?.trim() ?? 'INR',
        'accountsPayable': _formData['accountsPayable']?.trim() ?? '',
        'openingBalance': _formData['openingBalance']?.trim() ?? '0',
        'paymentTerms': _formData['paymentTerms']?.trim() ?? 'Due on Receipt',
        'phone': phoneJson,
      };
      
      print('📤 Sending FormData:');
      additionalData.forEach((key, value) {
        print('  - $key: "$value"');
      });
      
      final response = await AccountsService.createVendor(
        name: '',
        companyName: '',
        contactNo: '',
        email: '',
        address: '',
        additionalData: additionalData,
      );
      
      print('📡 API Response received:');
      print('  - Success: ${response.success}');
      print('  - Status Code: ${response.statusCode}');
      print('  - Message: ${response.message}');
      print('  - Data: ${response.data}');
      
      if (response.success || response.statusCode == 201) {
        print('✅ Vendor created successfully');
        emit(VendorCreated());
      } else {
        final errorMessage = response.message.isNotEmpty ? response.message : 'Failed to create vendor';
        print('❌ Vendor creation failed: $errorMessage');
        
        // Try to provide more specific error message
        String userMessage = errorMessage;
        if (errorMessage.toLowerCase().contains('validation')) {
          userMessage = 'Please check all required fields are filled correctly';
        }
        
        emit(CreateError(userMessage));
      }
    } catch (e, stackTrace) {
      print('💥 Exception in _onSubmitVendor: $e');
      print('💥 Stack trace: $stackTrace');
      emit(CreateError(e.toString()));
    }
  }
}

class CreateVendorPage extends StatelessWidget {
  final String organizationId;
  const CreateVendorPage({Key? key, required this.organizationId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => VendorCreateBloc(organizationId),
      child: BlocListener<VendorCreateBloc, VendorCreateState>(
        listener: (context, state) {
          if (state is VendorCreated) {
            ToastHelper.showSuccess('Vendor created successfully');
            Navigator.pop(context);
          } else if (state is CreateError) {
            ToastHelper.showError(state.message);
          }
        },
        child: const CreateVendorView(),
      ),
    );
  }
}

class CreateVendorView extends StatefulWidget {
  const CreateVendorView({Key? key}) : super(key: key);

  @override
  State<CreateVendorView> createState() => _CreateVendorViewState();
}

class _CreateVendorViewState extends State<CreateVendorView> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> _controllers = {
    'firstName': TextEditingController(),
    'lastName': TextEditingController(),
    'companyName': TextEditingController(),
    'email': TextEditingController(),
    'phone': TextEditingController(),
    'mobile': TextEditingController(),
    'language': TextEditingController(text: 'English'),
    'panNumber': TextEditingController(),
    'currency': TextEditingController(text: 'INR'),
    'accountsPayable': TextEditingController(),
    'openingBalance': TextEditingController(text: '0'),
    'paymentTerms': TextEditingController(text: 'Due on Receipt'),
  };
  
  int _currentStep = 0;
  final List<String> _steps = ['Main Information', 'Details', 'Documents'];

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

  void _submitVendor() {
    print('🎯 _submitVendor called from UI');
    
    if (!_formKey.currentState!.validate()) {
      print('❌ Form validation failed');
      return;
    }
    
    final formData = <String, String>{};
    _controllers.forEach((key, controller) {
      formData[key] = controller.text;
      print('📝 Form field "$key": "${controller.text}"');
    });
    
    print('📋 Complete form data collected: $formData');
    print('🔄 Updating BLoC with form data...');
    
    context.read<VendorCreateBloc>().add(UpdateFormData(formData));
    
    print('🚀 Triggering vendor submission...');
    context.read<VendorCreateBloc>().add(SubmitVendor());
  }

  Widget _buildStepContent(ResponsiveHelper responsive) {
    switch (_currentStep) {
      case 0:
        return Form(
          key: _formKey,
          child: Column(
            children: [
              _buildTextField('firstName', 'First Name', Icons.person, responsive,
                  validator: RequiredValidator(errorText: 'First name required')),
              _buildTextField('lastName', 'Last Name', Icons.person_outline, responsive,
                  validator: RequiredValidator(errorText: 'Last name required')),
              _buildTextField('companyName', 'Company Name', Icons.business, responsive),
              _buildTextField('email', 'Email', Icons.email, responsive,
                  validator: MultiValidator([
                    RequiredValidator(errorText: 'Email required'),
                    EmailValidator(errorText: 'Invalid email'),
                  ])),
              _buildTextField('phone', 'Work Number', Icons.phone, responsive,
                  validator: MultiValidator([
                    RequiredValidator(errorText: 'Phone required'),
                    MinLengthValidator(10, errorText: 'Invalid phone'),
                  ])),
              _buildTextField('mobile', 'Mobile Number', Icons.phone_android, responsive,
                  validator: MultiValidator([
                    RequiredValidator(errorText: 'Mobile required'),
                    MinLengthValidator(10, errorText: 'Invalid mobile'),
                  ])),
              _buildDropdown('language', 'Language', ['English', 'Spanish', 'French'], responsive),
              const SizedBox(height: 20),
              BlocBuilder<VendorCreateBloc, VendorCreateState>(
                builder: (context, state) {
                  final isLoading = state is CreateLoading;
                  return SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isLoading ? null : _submitVendor,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Text('Create Vendor', style: TextStyle(color: Colors.white, fontSize: 16)),
                    ),
                  );
                },
              ),
            ],
          ),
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
            const SizedBox(height: 20),
            BlocBuilder<VendorCreateBloc, VendorCreateState>(
              builder: (context, state) {
                final isLoading = state is CreateLoading;
                return SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : _submitVendor,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Text('Create Vendor', style: TextStyle(color: Colors.white, fontSize: 16)),
                  ),
                );
              },
            ),
          ],
        );
      case 2:
        return Column(
          children: [
            Text('Upload Documents', style: TextStyle(fontSize: responsive.getFontSize(16))),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {},
              child: const Text('Add Document'),
            ),
            const SizedBox(height: 20),
            BlocBuilder<VendorCreateBloc, VendorCreateState>(
              builder: (context, state) {
                final isLoading = state is CreateLoading;
                return SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : _submitVendor,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Text('Create Vendor', style: TextStyle(color: Colors.white, fontSize: 16)),
                  ),
                );
              },
            ),
          ],
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildTextField(String key, String label, IconData icon, ResponsiveHelper responsive,
      {String? Function(String?)? validator, TextInputType? keyboardType, TextCapitalization textCapitalization = TextCapitalization.none}) {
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
        validator: validator,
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

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: const Text(
          'Create New Vendor',
          style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF1F2937)),
        ),
        leading: IconButton(
          icon: const Icon(Icons.close, color: Color(0xFF2563EB)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: BlocConsumer<VendorCreateBloc, VendorCreateState>(
          listener: (context, state) {
            if (state is CreateError) {
              ToastHelper.showError(state.message);
            } else if (state is VendorCreated) {
              ToastHelper.showSuccess('Vendor created successfully');
              Navigator.pop(context, true);
            }
          },
          builder: (context, state) {
            return Column(
              children: [
                // Step Indicators
                Container(
                  padding: EdgeInsets.all(responsive.getSpacing(16)),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(_steps.length, (index) => _buildStepIndicator(index, responsive)),
                  ),
                ),
                // Form Content
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(responsive.getSpacing(16)),
                    child: _buildStepContent(responsive),
                  ),
                ),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: BlocBuilder<VendorCreateBloc, VendorCreateState>(
        builder: (context, state) {
          final isLoading = state is CreateLoading;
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
                ElevatedButton(
                  onPressed: !isLoading ? _submitVendor : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: isLoading
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                      : const Text('Create Vendor', style: TextStyle(color: Colors.white)),
                ),
                if (_currentStep < _steps.length - 1)
                  ElevatedButton(
                    onPressed: !isLoading ? _nextStep : null,
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB)),
                    child: const Text('Next', style: TextStyle(color: Colors.white)),
                  )
                else
                  const SizedBox(width: 60),
              ],
            ),
          );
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