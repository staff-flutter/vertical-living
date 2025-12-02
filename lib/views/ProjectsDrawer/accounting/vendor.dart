import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../services/accounting/accounts_service.dart';
import '../../../utiils/responsive_helper.dart';
import '../../../utiils/toast_helper.dart';
import 'createVendorPage.dart';
import 'vendorDetailsPage.dart';

class VendorBloc extends Cubit<VendorState> {
  VendorBloc() : super(LoadingVendors());
  
  void loadVendors(String organizationId, {String? search}) async {
    try {
      emit(LoadingVendors());
      final response = await AccountsService.getAllVendors(
        organizationId: organizationId,
        search: search,
      );
      
      print('🔍 API Response: ${response.data}');
      
      if (response.success && response.data != null) {
        final vendorsData = response.data!['vendors'] as List;
        print('📋 Vendors Data: $vendorsData');
        
        final vendors = vendorsData.map((v) {
          print('👤 ===== SINGLE VENDOR DEBUG =====');
          print('👤 Full Vendor Object: $v');
          print('👤 Vendor Keys: ${v.keys.toList()}');
          print('👤 _id: ${v['_id']}');
          print('👤 name: ${v['name']}');
          print('👤 firstName: ${v['firstName']}');
          print('👤 lastName: ${v['lastName']}');
          print('👤 email: ${v['email']}');
          print('👤 contactNo: ${v['contactNo']}');
          print('👤 phone: ${v['phone']}');
          print('👤 companyName: ${v['companyName']}');
          print('👤 status: ${v['status']}');
          print('👤 ================================');
          
          final vendorName = v['name'] ?? (v['firstName'] != null ? '${v['firstName']} ${v['lastName'] ?? ''}' : 'Unknown Vendor');
          print('👤 Final Name: $vendorName');
          
          return Vendor(
            id: v['_id'] ?? '',
            name: vendorName,
            status: v['status'] ?? 'Active',
            totalAmount: (v['totalAmount'] ?? 0).toDouble(),
            dueDate: v['dueDate'] != null ? DateTime.parse(v['dueDate']) : null,
          );
        }).toList();
        emit(VendorsLoaded(vendors));
      } else {
        emit(VendorError(response.message));
      }
    } catch (e) {
      print('❌ Error loading vendors: $e');
      emit(VendorError(e.toString()));
    }
  }
  
  void deleteVendor(String vendorId, String organizationId) async {
    try {
      final response = await AccountsService.deleteVendor(id: vendorId);
      if (response.success) {
        loadVendors(organizationId);
      } else {
        emit(VendorError(response.message));
      }
    } catch (e) {
      emit(VendorError(e.toString()));
    }
  }
}

abstract class VendorState {}
class LoadingVendors extends VendorState {}
class VendorsLoaded extends VendorState {
  final List<Vendor> vendors;
  VendorsLoaded(this.vendors);
}
class VendorError extends VendorState {
  final String message;
  VendorError(this.message);
}

class Vendor {
  final String id;
  final String name;
  final String status;
  final double totalAmount;
  final DateTime? dueDate;
  Vendor({required this.id, required this.name, required this.status, required this.totalAmount, this.dueDate});
}

class VendorPage extends StatelessWidget {
  final String organizationId;
  const VendorPage({Key? key, required this.organizationId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => VendorBloc()..loadVendors(organizationId),
      child: VendorView(organizationId: organizationId),
    );
  }
}

class VendorView extends StatefulWidget {
  final String organizationId;
  const VendorView({Key? key, required this.organizationId}) : super(key: key);

  @override
  State<VendorView> createState() => _VendorViewState();
}

class _VendorViewState extends State<VendorView> {
  String selectedStatus = 'All';
  DateTimeRange? dateRange;
  final TextEditingController _searchController = TextEditingController();
  final List<String> statusOptions = ['All', 'Active', 'Inactive', 'Pending'];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onFilterChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onFilterChanged() {
    context.read<VendorBloc>().loadVendors(
      widget.organizationId,
      search: _searchController.text.isEmpty ? null : _searchController.text,
    );
  }

  void _onStatusChanged(String? value) {
    setState(() {
      selectedStatus = value ?? 'All';
    });
    _onFilterChanged();
  }

  void _showDateRangePicker() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      initialDateRange: dateRange,
    );
    if (picked != null) {
      setState(() {
        dateRange = picked;
      });
      _onFilterChanged();
    }
  }

  void _deleteVendor(String vendorId) {
    context.read<VendorBloc>().deleteVendor(vendorId, widget.organizationId);
  }

  void _navigateToVendorDetails(String vendorId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => VendorDetailsPage(vendorId: vendorId),
      ),
    ).then((_) {
      // Refresh vendor list after returning from details page
      context.read<VendorBloc>().loadVendors(widget.organizationId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: Row(
          children: [
            const Icon(Icons.business, color: Color(0xFF2563EB)),
            const SizedBox(width: 12),
            Text(
              'Vendors',
              style: TextStyle(
                fontSize: responsive.getFontSize(18),
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1F2937),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Color(0xFF2563EB)),
            onPressed: () {
              Navigator.push(
                context, 
                MaterialPageRoute(builder: (context) => CreateVendorPage(organizationId: widget.organizationId))
              ).then((value) {
                if (value == true) {
                  context.read<VendorBloc>().loadVendors(widget.organizationId);
                }
              });
            },
          ),
        ],
      ),
      body: SafeArea(
        child: BlocConsumer<VendorBloc, VendorState>(
          listener: (context, state) {
            if (state is VendorError) {
              ToastHelper.showError(state.message);
            }
          },
          builder: (context, state) {
            if (state is LoadingVendors) {
              return const Center(child: CircularProgressIndicator());
            }
            return SingleChildScrollView(
              padding: EdgeInsets.all(responsive.getSpacing(16)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildFilterSection(responsive),
                  const SizedBox(height: 20),
                  _buildVendorsTable(responsive, state),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildFilterSection(ResponsiveHelper responsive) {
    return Container(
      padding: responsive.getCardPadding(),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Filter Vendors',
            style: TextStyle(
              fontSize: responsive.getFontSize(16),
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              labelText: 'Search Vendors',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: selectedStatus,
            decoration: InputDecoration(
              labelText: 'Status',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            ),
            items: statusOptions.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
            onChanged: _onStatusChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildVendorsTable(ResponsiveHelper responsive, VendorState state) {
    List<Vendor> vendors = [];
    if (state is VendorsLoaded) {
      vendors = state.vendors;
    }
    return Container(
      padding: responsive.getCardPadding(),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Vendors (${vendors.length})',
            style: TextStyle(
              fontSize: responsive.getFontSize(16),
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 16),
          if (vendors.isEmpty)
            Center(
              child: Padding(
                padding: EdgeInsets.all(responsive.getSpacing(32)),
                child: Column(
                  children: [
                    const Icon(Icons.inbox_outlined, size: 64, color: Colors.grey),
                    Text('No vendors found', style: TextStyle(fontSize: responsive.getFontSize(14), color: const Color(0xFF9CA3AF))),
                  ],
                ),
              ),
            )
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('Vendor Name')),
                  DataColumn(label: Text('Status')),
                  DataColumn(label: Text('Total Amount')),
                  DataColumn(label: Text('Due Date')),
                  DataColumn(label: Text('Actions')),
                ],
                rows: vendors.map((vendor) => DataRow(cells: [
                  DataCell(
                    GestureDetector(
                      onTap: () => _navigateToVendorDetails(vendor.id),
                      child: Text(
                        vendor.name,
                        style: const TextStyle(
                          color: Color(0xFF2563EB),
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ),
                  DataCell(Text(vendor.status)),
                  DataCell(Text('\$${vendor.totalAmount.toStringAsFixed(2)}')),
                  DataCell(Text(vendor.dueDate != null ? DateFormat('dd/MM/yyyy').format(vendor.dueDate!) : '')),
                  DataCell(Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.visibility, color: Color(0xFF2563EB)), 
                        onPressed: () => _navigateToVendorDetails(vendor.id)
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red), 
                        onPressed: () => _deleteVendor(vendor.id)
                      ),
                    ],
                  )),
                ])).toList(),
              ),
            ),
        ],
      ),
    );
  }
}