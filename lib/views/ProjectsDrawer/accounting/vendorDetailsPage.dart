import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'dart:convert';
import '../../../services/accounting/accounts_service.dart';
import '../../../utiils/responsive_helper.dart';
import 'updateVendorPage.dart';

// Events
abstract class VendorDetailsEvent extends Equatable {
  const VendorDetailsEvent();
  @override
  List<Object?> get props => [];
}

class LoadVendorDetails extends VendorDetailsEvent {
  final String vendorId;
  const LoadVendorDetails(this.vendorId);
  @override
  List<Object?> get props => [vendorId];
}

// States
abstract class VendorDetailsState extends Equatable {
  const VendorDetailsState();
  @override
  List<Object?> get props => [];
}

class VendorDetailsInitial extends VendorDetailsState {}
class VendorDetailsLoading extends VendorDetailsState {}
class VendorDetailsLoaded extends VendorDetailsState {
  final Map<String, dynamic> vendor;
  const VendorDetailsLoaded(this.vendor);
  @override
  List<Object?> get props => [vendor];
}
class VendorDetailsError extends VendorDetailsState {
  final String message;
  const VendorDetailsError(this.message);
  @override
  List<Object?> get props => [message];
}

// BLoC
class VendorDetailsBloc extends Bloc<VendorDetailsEvent, VendorDetailsState> {
  VendorDetailsBloc() : super(VendorDetailsInitial()) {
    on<LoadVendorDetails>(_onLoadVendorDetails);
  }

  void _onLoadVendorDetails(LoadVendorDetails event, Emitter<VendorDetailsState> emit) async {
    emit(VendorDetailsLoading());
    try {
      final response = await AccountsService.getSingleVendor(id: event.vendorId);
      print('🔍 ===== SINGLE VENDOR DETAILS DEBUG =====');
      print('🔍 Response Success: ${response.success}');
      print('🔍 Response Status Code: ${response.statusCode}');
      print('🔍 Response Message: ${response.message}');
      print('🔍 Response Data: ${response.data}');
      if (response.data != null) {
        print('🔍 Data Keys: ${response.data!.keys.toList()}');
        print('🔍 name: ${response.data!['name']}');
        print('🔍 firstName: ${response.data!['firstName']}');
        print('🔍 lastName: ${response.data!['lastName']}');
        print('🔍 email: ${response.data!['email']}');
        print('🔍 contactNo: ${response.data!['mobile']}');
        print('🔍 phone: ${response.data!['work']}');
        print('🔍 companyName: ${response.data!['companyName']}');
      }
      print('🔍 =====================================');
      
      if (response.success) {
        emit(VendorDetailsLoaded(response.data ?? {}));
      } else {
        emit(VendorDetailsError(response.message));
      }
    } catch (e) {
      print('❌ Error loading vendor details: $e');
      emit(VendorDetailsError(e.toString()));
    }
  }
}

class VendorDetailsPage extends StatelessWidget {
  final String vendorId;
  const VendorDetailsPage({Key? key, required this.vendorId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => VendorDetailsBloc()..add(LoadVendorDetails(vendorId)),
      child: VendorDetailsView(vendorId: vendorId),
    );
  }
}

class VendorDetailsView extends StatelessWidget {
  final String vendorId;
  const VendorDetailsView({Key? key, required this.vendorId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: const Text(
          'Vendor Details',
          style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF1F2937)),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF2563EB)),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          BlocBuilder<VendorDetailsBloc, VendorDetailsState>(
            builder: (context, state) {
              if (state is VendorDetailsLoaded) {
                return IconButton(
                  icon: const Icon(Icons.edit, color: Color(0xFF2563EB)),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => UpdateVendorPage(
                          vendorId: vendorId,
                          vendorData: state.vendor,
                        ),
                      ),
                    ).then((_) {
                      // Reload vendor details after update
                      context.read<VendorDetailsBloc>().add(LoadVendorDetails(vendorId));
                    });
                  },
                );
              }
              return const SizedBox();
            },
          ),
        ],
      ),
      body: BlocBuilder<VendorDetailsBloc, VendorDetailsState>(
        builder: (context, state) {
          if (state is VendorDetailsLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is VendorDetailsError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error, size: 64, color: Colors.red[300]),
                  const SizedBox(height: 16),
                  Text(state.message, style: const TextStyle(fontSize: 16)),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => context.read<VendorDetailsBloc>().add(LoadVendorDetails(vendorId)),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          } else if (state is VendorDetailsLoaded) {
            final vendor = state.vendor;
            return SingleChildScrollView(
              padding: EdgeInsets.all(responsive.getSpacing(16)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInfoCard('Basic Information', [
                    _buildInfoRow('Name', _getVendorName(vendor)),
                    _buildInfoRow('Company', vendor['companyName'] ?? 'N/A'),
                    _buildInfoRow('Email', vendor['email'] ?? 'N/A'),
                    ..._getPhoneRows(vendor),
                    _buildInfoRow('Address', vendor['address'] ?? 'N/A'),
                  ]),
                  const SizedBox(height: 16),
                  _buildInfoCard('Financial Details', [
                    _buildInfoRow('Currency', vendor['currency'] ?? 'N/A'),
                    _buildInfoRow('Opening Balance', vendor['openingBalance']?.toString() ?? '0'),
                    _buildInfoRow('Payment Terms', vendor['paymentTerms'] ?? 'N/A'),
                    _buildInfoRow('PAN Number', vendor['panNumber'] ?? 'N/A'),
                  ]),
                ],
              ),
            );
          }
          return const SizedBox();
        },
      ),
    );
  }

  Widget _buildInfoCard(String title, List<Widget> children) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F2937),
              ),
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  String _getVendorName(Map<String, dynamic> vendor) {
    if (vendor['name'] != null && vendor['name'].toString().isNotEmpty) {
      return vendor['name'];
    }
    
    final firstName = vendor['firstName'] ?? '';
    final lastName = vendor['lastName'] ?? '';
    
    if (firstName.isNotEmpty || lastName.isNotEmpty) {
      return '$firstName $lastName'.trim();
    }
    
    return 'N/A';
  }
  
  String _getContactInfo(Map<String, dynamic> vendor) {
    // Check for phone object first
    if (vendor['phone'] != null) {
      try {
        final phoneData = vendor['phone'];
        if (phoneData is Map) {
          final work = phoneData['work']?.toString() ?? '';
          final mobile = phoneData['mobile']?.toString() ?? '';
          List<String> phones = [];
          if (work.isNotEmpty) phones.add('Work: $work');
          if (mobile.isNotEmpty) phones.add('Mobile: $mobile');
          return phones.isNotEmpty ? phones.join(', ') : 'N/A';
        }
      } catch (e) {
        print('Error parsing phone data: $e');
      }
    }
    
    // Fallback to contactNo
    if (vendor['contactNo'] != null) {
      try {
        final contactData = vendor['contactNo'];
        if (contactData is String && contactData.startsWith('{')) {
          final phoneJson = jsonDecode(contactData);
          final work = phoneJson['work']?.toString() ?? '';
          final mobile = phoneJson['mobile']?.toString() ?? '';
          List<String> phones = [];
          if (work.isNotEmpty) phones.add('Work: $work');
          if (mobile.isNotEmpty) phones.add('Mobile: $mobile');
          return phones.isNotEmpty ? phones.join(', ') : 'N/A';
        }
        return contactData.toString();
      } catch (e) {
        return vendor['contactNo'].toString();
      }
    }
    return 'N/A';
  }
  
  List<Widget> _getPhoneRows(Map<String, dynamic> vendor) {
    List<Widget> phoneRows = [];
    
    if (vendor['phone'] != null && vendor['phone'] is Map) {
      final phoneData = vendor['phone'] as Map;
      final work = phoneData['work']?.toString() ?? '';
      final mobile = phoneData['mobile']?.toString() ?? '';
      
      if (work.isNotEmpty) {
        phoneRows.add(_buildInfoRow('Work Phone', work));
      }
      if (mobile.isNotEmpty) {
        phoneRows.add(_buildInfoRow('Mobile Phone', mobile));
      }
    }
    
    if (phoneRows.isEmpty) {
      phoneRows.add(_buildInfoRow('Contact', _getContactInfo(vendor)));
    }
    
    return phoneRows;
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: Color(0xFF6B7280),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Color(0xFF1F2937),
              ),
            ),
          ),
        ],
      ),
    );
  }
}