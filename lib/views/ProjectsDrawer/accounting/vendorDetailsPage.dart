// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:equatable/equatable.dart';
// import 'dart:convert';
// import '../../../services/accounting/accounts_service.dart';
// import '../../../utiils/responsive_helper.dart';
// import 'updateVendorPage.dart';
//
// // Events
// abstract class VendorDetailsEvent extends Equatable {
//   const VendorDetailsEvent();
//   @override
//   List<Object?> get props => [];
// }
//
// class LoadVendorDetails extends VendorDetailsEvent {
//   final String vendorId;
//   const LoadVendorDetails(this.vendorId);
//   @override
//   List<Object?> get props => [vendorId];
// }
//
// // States
// abstract class VendorDetailsState extends Equatable {
//   const VendorDetailsState();
//   @override
//   List<Object?> get props => [];
// }
//
// class VendorDetailsInitial extends VendorDetailsState {}
// class VendorDetailsLoading extends VendorDetailsState {}
// class VendorDetailsLoaded extends VendorDetailsState {
//   final Map<String, dynamic> vendor;
//   const VendorDetailsLoaded(this.vendor);
//   @override
//   List<Object?> get props => [vendor];
// }
// class VendorDetailsError extends VendorDetailsState {
//   final String message;
//   const VendorDetailsError(this.message);
//   @override
//   List<Object?> get props => [message];
// }
//
// // BLoC
// class VendorDetailsBloc extends Bloc<VendorDetailsEvent, VendorDetailsState> {
//   VendorDetailsBloc() : super(VendorDetailsInitial()) {
//     on<LoadVendorDetails>(_onLoadVendorDetails);
//   }
//
//   void _onLoadVendorDetails(LoadVendorDetails event, Emitter<VendorDetailsState> emit) async {
//     emit(VendorDetailsLoading());
//     try {
//       final response = await AccountsService.getSingleVendor(id: event.vendorId);
//
//       if (response.data != null) {
//
//       }
//
//       if (response.success) {
//         emit(VendorDetailsLoaded(response.data ?? {}));
//       } else {
//         emit(VendorDetailsError(response.message));
//       }
//     } catch (e) {
//
//       emit(VendorDetailsError(e.toString()));
//     }
//   }
// }
//
// class VendorDetailsPage extends StatelessWidget {
//   final String vendorId;
//   const VendorDetailsPage({Key? key, required this.vendorId}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return BlocProvider(
//       create: (context) => VendorDetailsBloc()..add(LoadVendorDetails(vendorId)),
//       child: VendorDetailsView(vendorId: vendorId),
//     );
//   }
// }
//
// class VendorDetailsView extends StatelessWidget {
//   final String vendorId;
//   const VendorDetailsView({Key? key, required this.vendorId}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     final responsive = ResponsiveHelper(context);
//
//     return Scaffold(
//       backgroundColor: const Color(0xFFF5F7FA),
//       appBar: AppBar(
//         backgroundColor: Colors.white,
//         elevation: 1,
//         title: const Text(
//           'Vendor Details',
//           style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF1F2937)),
//         ),
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: Color(0xFF2563EB)),
//           onPressed: () => Navigator.pop(context),
//         ),
//         actions: [
//           BlocBuilder<VendorDetailsBloc, VendorDetailsState>(
//             builder: (context, state) {
//               if (state is VendorDetailsLoaded) {
//                 return IconButton(
//                   icon: const Icon(Icons.edit, color: Color(0xFF2563EB)),
//                   onPressed: () {
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                         builder: (context) => UpdateVendorPage(
//                           vendorId: vendorId,
//                           vendorData: state.vendor,
//                         ),
//                       ),
//                     ).then((_) {
//                       // Reload vendor details after update
//                       context.read<VendorDetailsBloc>().add(LoadVendorDetails(vendorId));
//                     });
//                   },
//                 );
//               }
//               return const SizedBox();
//             },
//           ),
//         ],
//       ),
//       body: BlocBuilder<VendorDetailsBloc, VendorDetailsState>(
//         builder: (context, state) {
//           if (state is VendorDetailsLoading) {
//             return const Center(child: CircularProgressIndicator());
//           } else if (state is VendorDetailsError) {
//             return Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Icon(Icons.error, size: 64, color: Colors.red[300]),
//                   const SizedBox(height: 16),
//                   Text(state.message, style: const TextStyle(fontSize: 16)),
//                   const SizedBox(height: 16),
//                   ElevatedButton(
//                     onPressed: () => context.read<VendorDetailsBloc>().add(LoadVendorDetails(vendorId)),
//                     child: const Text('Retry'),
//                   ),
//                 ],
//               ),
//             );
//           } else if (state is VendorDetailsLoaded) {
//             final vendor = state.vendor;
//             return SingleChildScrollView(
//               padding: EdgeInsets.all(responsive.getSpacing(16)),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   _buildInfoCard('Basic Information', [
//                     _buildInfoRow('Name', _getVendorName(vendor)),
//                     _buildInfoRow('Company', vendor['companyName'] ?? 'N/A'),
//                     _buildInfoRow('Email', vendor['email'] ?? 'N/A'),
//                     ..._getPhoneRows(vendor),
//                     _buildInfoRow('Address', vendor['address'] ?? 'N/A'),
//                   ]),
//                   const SizedBox(height: 16),
//                   _buildInfoCard('Financial Details', [
//                     _buildInfoRow('Currency', vendor['currency'] ?? 'N/A'),
//                     _buildInfoRow('Opening Balance', vendor['openingBalance']?.toString() ?? '0'),
//                     _buildInfoRow('Payment Terms', vendor['paymentTerms'] ?? 'N/A'),
//                     _buildInfoRow('PAN Number', vendor['panNumber'] ?? 'N/A'),
//                   ]),
//                 ],
//               ),
//             );
//           }
//           return const SizedBox();
//         },
//       ),
//     );
//   }
//
//   Widget _buildInfoCard(String title, List<Widget> children) {
//     return Card(
//       elevation: 2,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               title,
//               style: const TextStyle(
//                 fontSize: 18,
//                 fontWeight: FontWeight.bold,
//                 color: Color(0xFF1F2937),
//               ),
//             ),
//             const SizedBox(height: 12),
//             ...children,
//           ],
//         ),
//       ),
//     );
//   }
//
//   String _getVendorName(Map<String, dynamic> vendor) {
//     if (vendor['name'] != null && vendor['name'].toString().isNotEmpty) {
//       return vendor['name'];
//     }
//
//     final firstName = vendor['firstName'] ?? '';
//     final lastName = vendor['lastName'] ?? '';
//
//     if (firstName.isNotEmpty || lastName.isNotEmpty) {
//       return '$firstName $lastName'.trim();
//     }
//
//     return 'N/A';
//   }
//
//   String _getContactInfo(Map<String, dynamic> vendor) {
//     // Check for phone object first
//     if (vendor['phone'] != null) {
//       try {
//         final phoneData = vendor['phone'];
//         if (phoneData is Map) {
//           final work = phoneData['work']?.toString() ?? '';
//           final mobile = phoneData['mobile']?.toString() ?? '';
//           List<String> phones = [];
//           if (work.isNotEmpty) phones.add('Work: $work');
//           if (mobile.isNotEmpty) phones.add('Mobile: $mobile');
//           return phones.isNotEmpty ? phones.join(', ') : 'N/A';
//         }
//       } catch (e) {
//
//       }
//     }
//
//     // Fallback to contactNo
//     if (vendor['contactNo'] != null) {
//       try {
//         final contactData = vendor['contactNo'];
//         if (contactData is String && contactData.startsWith('{')) {
//           final phoneJson = jsonDecode(contactData);
//           final work = phoneJson['work']?.toString() ?? '';
//           final mobile = phoneJson['mobile']?.toString() ?? '';
//           List<String> phones = [];
//           if (work.isNotEmpty) phones.add('Work: $work');
//           if (mobile.isNotEmpty) phones.add('Mobile: $mobile');
//           return phones.isNotEmpty ? phones.join(', ') : 'N/A';
//         }
//         return contactData.toString();
//       } catch (e) {
//         return vendor['contactNo'].toString();
//       }
//     }
//     return 'N/A';
//   }
//
//   List<Widget> _getPhoneRows(Map<String, dynamic> vendor) {
//     List<Widget> phoneRows = [];
//
//     if (vendor['phone'] != null && vendor['phone'] is Map) {
//       final phoneData = vendor['phone'] as Map;
//       final work = phoneData['work']?.toString() ?? '';
//       final mobile = phoneData['mobile']?.toString() ?? '';
//
//       if (work.isNotEmpty) {
//         phoneRows.add(_buildInfoRow('Work Phone', work));
//       }
//       if (mobile.isNotEmpty) {
//         phoneRows.add(_buildInfoRow('Mobile Phone', mobile));
//       }
//     }
//
//     if (phoneRows.isEmpty) {
//       phoneRows.add(_buildInfoRow('Contact', _getContactInfo(vendor)));
//     }
//
//     return phoneRows;
//   }
//
//   Widget _buildInfoRow(String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 4),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           SizedBox(
//             width: 120,
//             child: Text(
//               '$label:',
//               style: const TextStyle(
//                 fontWeight: FontWeight.w500,
//                 color: Color(0xFF6B7280),
//               ),
//             ),
//           ),
//           Expanded(
//             child: Text(
//               value,
//               style: const TextStyle(
//                 color: Color(0xFF1F2937),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../services/accounting/accounts_service.dart';
import '../../../utiils/toast_helper.dart';
import '../../../utils/responsive_helper.dart'; // Ensure utils path correct
import '../../../widgets/image_gallery_viewer.dart';
import 'updateVendorPage.dart';

class VendorDetailsPage extends StatefulWidget {
  final String vendorId;
  const VendorDetailsPage({super.key, required this.vendorId});

  @override
  State<VendorDetailsPage> createState() => _VendorDetailsPageState();
}

class _VendorDetailsPageState extends State<VendorDetailsPage> {
  bool _loading = true;
  Map<String, dynamic>? _vendor;

  @override
  void initState() {
    super.initState();
    _fetchDetails();
  }

  Future<void> _fetchDetails() async {
    final res = await AccountsService.getSingleVendor(id: widget.vendorId);
    if (res.success) {
      setState(() {
        _vendor = res.data;
        _loading = false;
      });
    }
  }

  void _onEdit() {
    if (_vendor == null) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => UpdateVendorPage(vendorId: widget.vendorId, vendorData: _vendor!)),
    ).then((_) => _fetchDetails());
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (_vendor == null) return const Scaffold(body: Center(child: Text("Vendor Not Found")));

    final v = _vendor!;
    final images = (v['shopImages'] as List?) ?? [];
    final docs = (v['documents'] as List?) ?? [];

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text("Vendor Details", style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 1,
        iconTheme: const IconThemeData(color: Colors.black),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: ElevatedButton.icon(
              onPressed: _onEdit,
              icon: const Icon(Icons.edit, size: 16),
              label: const Text("Edit Details"),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
            ),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Top Row: Basic Info & Images
            LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth > 900) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _buildInfoCard(v)),
                        const SizedBox(width: 16),
                        Expanded(child: _buildImagesCard(images)),
                      ],
                    );
                  } else {
                    return Column(
                      children: [
                        _buildInfoCard(v),
                        const SizedBox(height: 16),
                        _buildImagesCard(images),
                      ],
                    );
                  }
                }
            ),
            const SizedBox(height: 16),

            // Map Preview
            if (v['location'] != null || v['mapUrl'] != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("MAP PREVIEW", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.blue)),
                      const SizedBox(height: 12),
                      Container(
                        height: 200,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: (v['mapUrl'] != null && v['mapUrl'].toString().isNotEmpty)
                            ? _buildGoogleMap(v['mapUrl'].toString())
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.location_on_outlined, size: 40, color: Colors.grey),
                                  const SizedBox(height: 8),
                                  const Text("No Map URL Available", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                                ],
                              ),
                      )
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 16),
            _buildSectionCard("TAX & STATUTORY DETAILS", [
              _infoItem("GSTIN", v['gstin']),
              _infoItem("PAN", v['pan']),
              _infoItem("TAN", v['tan']),
              _infoItem("MSME NO", v['msmeNo']),
              _infoItem("CIN", v['cin']),
              _infoItem("Structure", v['businessStructure']),
            ]),

            const SizedBox(height: 16),
            _buildSectionCard("BANKING & FINANCIALS", [
              _infoItem("Bank Name", v['bankName']),
              _infoItem("Holder", v['accHolderName']),
              _infoItem("Acc No", v['bankAccNo']),
              _infoItem("IFSC", v['ifscCode']),
              _infoItem("Branch", v['bankBranch']),
              _infoItem("UPI ID", v['upiId']),
              _infoItem("Terms", v['paymentTerms']),
              _infoItem("Opening Bal", "₹${v['openingBalance']}"),
            ]),

            const SizedBox(height: 16),
            if (docs.isNotEmpty)
              _buildSectionCard("ATTACHED DOCUMENTS", [
                // Render documents list

              ]),
          ],
        ),
      ),
    );
  }
  Widget _buildGoogleMap(String mapUrl) {
    try {
      // Extract coordinates from Google Maps URL
      final coordinates = _extractCoordinatesFromUrl(mapUrl);
      if (coordinates != null) {
        return GoogleMap(
          initialCameraPosition: CameraPosition(
            target: coordinates,
            zoom: 15.0,
          ),
          markers: {
            Marker(
              markerId: const MarkerId('vendor_location'),
              position: coordinates,
              infoWindow: const InfoWindow(title: 'Vendor Location'),
            ),
          },
          mapType: MapType.normal,
          myLocationButtonEnabled: false,
          zoomControlsEnabled: true,
        );
      }
    } catch (e) {
      // Fallback to placeholder
    }
    
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.map_outlined, size: 40, color: Colors.grey),
          const SizedBox(height: 8),
          const Text("Invalid Map URL", style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: () => _launchMap(mapUrl),
            icon: const Icon(Icons.open_in_new, size: 16),
            label: const Text("Open in Browser"),
          ),
        ],
      ),
    );
  }
  
  LatLng? _extractCoordinatesFromUrl(String url) {
    try {
      // Handle different Google Maps URL formats
      if (url.contains('@')) {
        final parts = url.split('@')[1].split(',');
        if (parts.length >= 2) {
          final lat = double.parse(parts[0]);
          final lng = double.parse(parts[1]);
          return LatLng(lat, lng);
        }
      } else if (url.contains('q=')) {
        final query = Uri.parse(url).queryParameters['q'];
        if (query != null && query.contains(',')) {
          final coords = query.split(',');
          if (coords.length >= 2) {
            final lat = double.tryParse(coords[0]);
            final lng = double.tryParse(coords[1]);
            if (lat != null && lng != null) {
              return LatLng(lat, lng);
            }
          }
        }
      }
    } catch (e) {
      // Return null if parsing fails
    }
    return null;
  }
  
  void _launchMap(String url) async {
    if (url.isEmpty) return;
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      ToastHelper.showError("Could not launch map URL");
    }
  }

  Widget _buildInfoCard(Map<String, dynamic> v) {
    final phone = v['phone'] is Map ? v['phone'] as Map<String, dynamic> : <String, dynamic>{};
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("BASIC INFORMATION", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.blue)),
            const Divider(height: 24),
            _infoRow("Vendor Name", v['firstName']?.toString() ?? v['name']?.toString()),
            _infoRow("Company Name", v['companyName']?.toString()),
            _infoRow("Category", v['vendorCategory']?.toString()),
            const SizedBox(height: 16),
            const Text("CONTACT & LOCATION", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.blue)),
            const Divider(height: 24),
            _infoRow("Address", v['shopFullAddress']?.toString()),
            _infoRow("Email", v['email']?.toString()),
            _infoRow("Mobile", phone['mobile']?.toString() ?? v['contactNo']?.toString()),
            _infoRow("Work", phone['work']?.toString()),
          ],
        ),
      ),
    );
  }

  Widget _buildImagesCard(List images) {
    final imageUrls = images.map((img) => img['url'] as String).toList();
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("SHOP IMAGES", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.blue)),
            const SizedBox(height: 12),
            if (images.isEmpty)
              const SizedBox(height: 100, child: Center(child: Text("No images")))
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 8, mainAxisSpacing: 8),
                itemCount: images.length,
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ImageGalleryViewer(
                          imageUrls: imageUrls,
                          initialIndex: index,
                        ),
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: Image.network(images[index]['url'], fit: BoxFit.cover),
                    ),
                  );
                },
              )
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard(String title, List<Widget> children) {
    if (title == "ATTACHED DOCUMENTS") {
      final docs = (_vendor?['documents'] as List?) ?? [];
      final images = <String>[];
      final pdfs = <Map<String, dynamic>>[];
      
      for (var doc in docs) {
        final url = doc['url'] ?? '';
        final type = doc['type'] ?? '';
        if (type.contains('image') || url.toLowerCase().contains('.jpg') || url.toLowerCase().contains('.png') || url.toLowerCase().contains('.jpeg')) {
          images.add(url);
        } else if (type.contains('pdf') || url.toLowerCase().contains('.pdf')) {
          pdfs.add(doc);
        }
      }
      
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.blue)),
              const SizedBox(height: 12),
              
              if (images.isNotEmpty) ...[
                const Text("Images", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                const SizedBox(height: 8),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    childAspectRatio: 1.0
                  ),
                  itemCount: images.length,
                  itemBuilder: (context, index) {
                    return GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ImageGalleryViewer(
                            imageUrls: images,
                            initialIndex: index,
                          ),
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: Image.network(images[index], fit: BoxFit.cover),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
              ],
              
              if (pdfs.isNotEmpty) ...[
                const Text("PDFs", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                const SizedBox(height: 8),
                ...pdfs.map((pdf) => Card(
                  elevation: 0,
                  color: Colors.grey.shade50,
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    dense: true,
                    leading: const Icon(Icons.picture_as_pdf, color: Colors.red),
                    title: Text(pdf['originalName'] ?? 'PDF Document', style: const TextStyle(fontSize: 12)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.open_in_new, size: 16),
                          onPressed: () async {
                            final url = pdf['url'];
                            if (url != null) {
                              final uri = Uri.parse(url);
                              if (await canLaunchUrl(uri)) {
                                await launchUrl(uri, mode: LaunchMode.externalApplication);
                              }
                            }
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.download, size: 16),
                          onPressed: () {},
                        ),
                      ],
                    ),
                  ),
                )).toList(),
              ],
              
              if (images.isEmpty && pdfs.isEmpty)
                const Text("No documents available", style: TextStyle(color: Colors.grey)),
            ],
          ),
        ),
      );
    }
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.blue)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 24,
              runSpacing: 16,
              children: children,
            )
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(), style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold)),
          const SizedBox(height: 2),
          Text(value ?? 'N/A', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _infoItem(String label, dynamic value) {
    return SizedBox(
      width: 150,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(), style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.all(8),
            width: double.infinity,
            decoration: BoxDecoration(
                color: Colors.grey.shade50,
                border: Border.all(color: Colors.grey.shade200),
                borderRadius: BorderRadius.circular(4)
            ),
            child: Text(value?.toString() ?? 'N/A', style: const TextStyle(fontSize: 13)),
          ),
        ],
      ),
    );
  }
}