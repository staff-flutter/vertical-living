// import 'dart:io';

// import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:vertical_living/models/user_role.dart';
// import 'package:vertical_living/services/accounting/accounts_service.dart';
// import 'package:vertical_living/services/core/api_service_auth.dart';

// class ShopLibraryPage extends StatefulWidget {
//   final String organizationId;

//   const ShopLibraryPage({Key? key, required this.organizationId})
//     : super(key: key);

//   @override
//   State<ShopLibraryPage> createState() => _ShopLibraryPageState();
// }

// class _ShopLibraryPageState extends State<ShopLibraryPage> {
//   bool _loading = true;
//   bool _authPassed = false;
//   List<Map<String, dynamic>> _vendors = [];
//   String _errorMessage = '';

//   @override
//   void initState() {
//     super.initState();
//     _init();
//   }
//   // 🔥 ADD THIS FUNCTION AT TOP INSIDE CLASS

//   void _showCreateVendorDialog() {
//     final nameCtrl = TextEditingController();
//     final companyCtrl = TextEditingController();
//     final phoneCtrl = TextEditingController();
//     final emailCtrl = TextEditingController();
//     final addressCtrl = TextEditingController();

//     showDialog(
//       context: context,
//       builder: (_) => AlertDialog(
//         title: const Text("Create Vendor"),
//         content: SingleChildScrollView(
//           child: Column(
//             children: [
//               TextField(
//                 controller: nameCtrl,
//                 decoration: const InputDecoration(labelText: "Name"),
//               ),
//               TextField(
//                 controller: companyCtrl,
//                 decoration: const InputDecoration(labelText: "Company"),
//               ),
//               TextField(
//                 controller: phoneCtrl,
//                 decoration: const InputDecoration(labelText: "Phone"),
//               ),
//               TextField(
//                 controller: emailCtrl,
//                 decoration: const InputDecoration(labelText: "Email"),
//               ),
//               TextField(
//                 controller: addressCtrl,
//                 decoration: const InputDecoration(labelText: "Address"),
//               ),
//             ],
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text("Cancel"),
//           ),

//           ElevatedButton(
//             onPressed: () async {
//               final res = await AccountsService.createVendor(
//                 name: nameCtrl.text.trim(),
//                 companyName: companyCtrl.text.trim(),
//                 contactNo: phoneCtrl.text.trim(),
//                 email: emailCtrl.text.trim(),
//                 address: addressCtrl.text.trim(),
//               );

//               if (res.success) {
//                 Navigator.pop(context);

//                 ScaffoldMessenger.of(context).showSnackBar(
//                   const SnackBar(content: Text("Vendor created successfully")),
//                 );

//                 await _loadVendors(); // 🔥 REFRESH
//               } else {
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   SnackBar(content: Text(res.message ?? "Failed")),
//                 );
//               }
//             },
//             child: const Text("Create"),
//           ),
//         ],
//       ),
//     );
//   }

//   Future<void> _init() async {
//     final role = await ApiService.getCurrentUserRole();
//     if (role == UserRole.owner ||
//         role == UserRole.cto ||
//         role == UserRole.staff) {
//       _authPassed = true;
//       await _loadVendors();
//     } else {
//       _errorMessage = 'No permission';
//     }
//     setState(() => _loading = false);
//   }

//   Future<void> _loadVendors() async {
//     final response = await AccountsService.getAllVendors(
//       organizationId: widget.organizationId,
//     );
//     if (response.success && response.data != null) {
//       setState(() {
//         _vendors = List<Map<String, dynamic>>.from(
//           response.data!['vendors'] ?? [],
//         );
//       });
//     } else {
//       _errorMessage = response.message ?? 'Failed to load vendors';
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     if (_loading) {
//       return const Scaffold(body: Center(child: CircularProgressIndicator()));
//     }

//     if (!_authPassed) {
//       return Scaffold(body: Center(child: Text(_errorMessage)));
//     }

//     return Scaffold(
//       /// 🔥 GRADIENT APP BAR
//       appBar: AppBar(
//         elevation: 0,

//         /// 🔥 SOFT GRADIENT (better than previous)
//         flexibleSpace: Container(
//           decoration: const BoxDecoration(
//             gradient: LinearGradient(
//               colors: [
//                 Color(0xFF6366F1), // soft indigo
//                 Color(0xFF818CF8), // light violet
//               ],
//               begin: Alignment.topLeft,
//               end: Alignment.bottomRight,
//             ),
//           ),
//         ),

//         /// 🔙 BACK BUTTON (LEFT)
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back),
//           onPressed: () => Navigator.pop(context),
//         ),

//         /// 🔥 TITLE
//         title: const Text(
//           'Vendor Library',
//           style: TextStyle(fontWeight: FontWeight.bold),
//         ),

//         centerTitle: true,

//         /// ➕ ADD VENDOR (RIGHT)
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.add),
//             tooltip: "Add Vendor",
//             onPressed: _showCreateVendorDialog,
//           ),
//         ],
//       ),

//       /// 🔥 BODY
//       body: _vendors.isEmpty
//           ? const Center(child: Text('No vendors found'))
//           : ListView.builder(
//               padding: const EdgeInsets.all(16),
//               itemCount: _vendors.length,
//               itemBuilder: (context, index) {
//                 final vendor = _vendors[index];

//                 final name =
//                     (vendor['shopDisplayName'] != null &&
//                         vendor['shopDisplayName'].toString().isNotEmpty)
//                     ? vendor['shopDisplayName']
//                     : vendor['firstName'] ?? 'Unknown';

//                 final category = vendor['vendorCategory'] ?? 'GENERAL';
//                 final phone = vendor['phone']?['mobile'] ?? 'No Phone';

//                 return GestureDetector(
//                   onTap: () {
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                         builder: (_) => VendorDetailPage(vendor: vendor),
//                       ),
//                     );
//                   },

//                   /// 🔥 CARD DESIGN
//                   child: Container(
//                     margin: const EdgeInsets.only(bottom: 14),
//                     padding: const EdgeInsets.all(16),
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       borderRadius: BorderRadius.circular(16),
//                       boxShadow: [
//                         BoxShadow(
//                           color: Colors.grey.withOpacity(0.1),
//                           blurRadius: 10,
//                           offset: const Offset(0, 4),
//                         ),
//                       ],
//                     ),

//                     child: Row(
//                       children: [
//                         /// 🔥 AVATAR ICON
//                         Container(
//                           padding: const EdgeInsets.all(12),
//                           decoration: BoxDecoration(
//                             color: const Color(0xFFDBEAFE),
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                           child: const Icon(
//                             Icons.store,
//                             color: Color(0xFF2563EB),
//                             size: 26,
//                           ),
//                         ),

//                         const SizedBox(width: 14),

//                         /// 🔥 TEXT SECTION
//                         Expanded(
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Text(
//                                 name,
//                                 style: const TextStyle(
//                                   fontWeight: FontWeight.bold,
//                                   fontSize: 16,
//                                   color: Color(0xFF1F2937),
//                                 ),
//                               ),

//                               const SizedBox(height: 6),

//                               /// CATEGORY TAG
//                               Container(
//                                 padding: const EdgeInsets.symmetric(
//                                   horizontal: 10,
//                                   vertical: 4,
//                                 ),
//                                 decoration: BoxDecoration(
//                                   color: const Color(0xFFE0F2FE),
//                                   borderRadius: BorderRadius.circular(20),
//                                 ),
//                                 child: Text(
//                                   category,
//                                   style: const TextStyle(
//                                     fontSize: 12,
//                                     color: Color(0xFF0284C7),
//                                   ),
//                                 ),
//                               ),

//                               const SizedBox(height: 8),

//                               Row(
//                                 children: [
//                                   const Icon(
//                                     Icons.person,
//                                     size: 14,
//                                     color: Colors.grey,
//                                   ),
//                                   const SizedBox(width: 6),
//                                   Text(vendor['firstName'] ?? ''),
//                                 ],
//                               ),

//                               const SizedBox(height: 4),

//                               Row(
//                                 children: [
//                                   const Icon(
//                                     Icons.phone,
//                                     size: 14,
//                                     color: Colors.grey,
//                                   ),
//                                   const SizedBox(width: 6),
//                                   Text(phone),
//                                 ],
//                               ),
//                             ],
//                           ),
//                         ),

//                         /// 🔥 RIGHT ARROW
//                         const Icon(
//                           Icons.arrow_forward_ios,
//                           size: 16,
//                           color: Colors.grey,
//                         ),
//                       ],
//                     ),
//                   ),
//                 );
//               },
//             ),
//     );
//   }
// }

// // ── Vendor detail page ────────────────────────────────────────────────────────

// String getValue(dynamic value) {
//   if (value == null) return 'N/A';
//   if (value.toString().trim().isEmpty) return 'N/A';
//   return value.toString();
// }

// class VendorDetailPage extends StatefulWidget {
//   final Map<String, dynamic> vendor;

//   const VendorDetailPage({super.key, required this.vendor});

//   @override
//   State<VendorDetailPage> createState() => _VendorDetailPageState();
// }

// class _VendorDetailPageState extends State<VendorDetailPage> {
//   Map<String, dynamic> vendorData = {};

//   @override
//   void initState() {
//     super.initState();
//     vendorData = widget.vendor;
//   }

//   /// 🔥 RELOAD
//   Future<void> _reloadVendor() async {
//     final res = await AccountsService.getSingleVendor(id: vendorData['_id']);

//     if (res.success && res.data != null) {
//       setState(() {
//         vendorData = res.data!;
//       });
//     }
//   }

//   /// 🔥 IMAGE UPLOAD
//   Future<void> _uploadImages() async {
//     final picker = ImagePicker();

//     final pickedFiles = await picker.pickMultiImage();

//     if (pickedFiles.isEmpty) return;

//     final files = pickedFiles.map((e) => File(e.path)).toList();

//     final res = await AccountsService.uploadVendorImages(
//       id: vendorData['_id'],
//       files: files,
//     );

//     print("🔥 RESPONSE SUCCESS: ${res.success}");
//     print("🔥 RESPONSE MESSAGE: ${res.message}");
//     print("🔥 RESPONSE DATA: ${res.data}");
//     print("🔥 UPLOADING FILES: ${files.length}");
//     print("🔥 VENDOR ID: ${vendorData['_id']}");

//     if (res.success) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(const SnackBar(content: Text("Images uploaded")));
//       await _reloadVendor();
//     } else {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text(res.message ?? "Upload failed")));
//     }
//   }

//   /// 🔥 EDIT
//   void _showEditDialog() {
//     final nameCtrl = TextEditingController(text: vendorData['firstName'] ?? '');
//     final companyCtrl = TextEditingController(
//       text: vendorData['companyName'] ?? '',
//     );
//     final phoneCtrl = TextEditingController(
//       text: vendorData['phone']?['mobile'] ?? '',
//     );
//     final addressCtrl = TextEditingController(
//       text: vendorData['shopFullAddress'] ?? '',
//     );

//     showDialog(
//       context: context,
//       builder: (_) => AlertDialog(
//         title: const Text("Edit Vendor"),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             TextField(
//               controller: nameCtrl,
//               decoration: const InputDecoration(labelText: "Name"),
//             ),
//             TextField(
//               controller: companyCtrl,
//               decoration: const InputDecoration(labelText: "Company"),
//             ),
//             TextField(
//               controller: phoneCtrl,
//               decoration: const InputDecoration(labelText: "Phone"),
//             ),
//             TextField(
//               controller: addressCtrl,
//               decoration: const InputDecoration(labelText: "Address"),
//             ),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text("Cancel"),
//           ),

//           ElevatedButton(
//             onPressed: () async {
//               final res = await AccountsService.updateVendor(
//                 id: vendorData['_id'],
//                 name: nameCtrl.text,
//                 companyName: companyCtrl.text,
//                 contactNo: phoneCtrl.text,
//                 address: addressCtrl.text,
//                 shopName: nameCtrl
//                     .text, // or a dedicated shopName controller if you have one
//                 contactPerson:
//                     nameCtrl.text, // or a dedicated contactPerson controller
//                 phoneNumber: phoneCtrl.text, // or a dedicated phone controller
//               );

//               if (res.success) {
//                 Navigator.pop(context);
//                 ScaffoldMessenger.of(
//                   context,
//                 ).showSnackBar(const SnackBar(content: Text("Vendor updated")));
//                 await _reloadVendor();
//               }
//             },
//             child: const Text("Save"),
//           ),
//         ],
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final name =
//         (vendorData['shopDisplayName'] != null &&
//             vendorData['shopDisplayName'].toString().isNotEmpty)
//         ? vendorData['shopDisplayName']
//         : vendorData['firstName'];

//     final phone = vendorData['phone']?['mobile'];
//     final address = vendorData['shopFullAddress'];
//     final email = vendorData['email'];
//     final category = vendorData['vendorCategory'];
//     final images = vendorData['shopImages'] ?? [];

//     return Scaffold(
//       appBar: AppBar(
//         title: Text(getValue(name)),
//         actions: [
//           IconButton(icon: const Icon(Icons.edit), onPressed: _showEditDialog),
//         ],
//       ),

//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: [
//             /// 🔥 TOP CARD
//             Container(
//               padding: const EdgeInsets.all(16),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(16),
//                 border: Border.all(color: Colors.grey.shade300),
//               ),
//               child: Row(
//                 children: [
//                   const CircleAvatar(radius: 40, child: Icon(Icons.store)),

//                   const SizedBox(width: 16),

//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           getValue(name),
//                           style: const TextStyle(
//                             fontWeight: FontWeight.bold,
//                             fontSize: 16,
//                           ),
//                         ),

//                         const SizedBox(height: 8),

//                         Row(
//                           children: [
//                             const Icon(Icons.phone, size: 14),
//                             const SizedBox(width: 6),
//                             Text(getValue(phone)),
//                           ],
//                         ),

//                         const SizedBox(height: 6),

//                         Row(
//                           children: [
//                             const Icon(Icons.email, size: 14),
//                             const SizedBox(width: 6),
//                             Text(getValue(email)),
//                           ],
//                         ),

//                         const SizedBox(height: 6),

//                         Row(
//                           children: [
//                             const Icon(Icons.location_on, size: 14),
//                             const SizedBox(width: 6),
//                             Expanded(child: Text(getValue(address))),
//                           ],
//                         ),

//                         const SizedBox(height: 6),

//                         Container(
//                           padding: const EdgeInsets.symmetric(
//                             horizontal: 10,
//                             vertical: 4,
//                           ),
//                           decoration: BoxDecoration(
//                             color: Colors.blue.shade100,
//                             borderRadius: BorderRadius.circular(20),
//                           ),
//                           child: Text(getValue(category)),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),

//             const SizedBox(height: 20),

//             /// 🔥 GALLERY HEADER + UPLOAD
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 const Text(
//                   "Prominent Shop Gallery",
//                   style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
//                 ),

//                 TextButton.icon(
//                   onPressed: _uploadImages,
//                   icon: const Icon(Icons.add),
//                   label: const Text("Upload"),
//                 ),
//               ],
//             ),

//             const SizedBox(height: 10),

//             /// 🔥 IMAGE COUNT
//             Text("${images.length} Photos Available"),

//             const SizedBox(height: 10),

//             /// 🔥 IMAGE GRID
//             images.isEmpty
//                 ? Container(
//                     width: double.infinity,
//                     padding: const EdgeInsets.all(30),
//                     decoration: BoxDecoration(
//                       border: Border.all(color: Colors.grey.shade300),
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: const Center(
//                       child: Text("No additional gallery photos uploaded"),
//                     ),
//                   )
//                 : GridView.builder(
//                     shrinkWrap: true,
//                     physics: const NeverScrollableScrollPhysics(),
//                     itemCount: images.length,
//                     gridDelegate:
//                         const SliverGridDelegateWithFixedCrossAxisCount(
//                           crossAxisCount: 3,
//                           crossAxisSpacing: 10,
//                           mainAxisSpacing: 10,
//                         ),
//                     itemBuilder: (_, i) {
//                       final img = images[i]['url'];

//                       return ClipRRect(
//                         borderRadius: BorderRadius.circular(10),
//                         child: Image.network(
//                           img,
//                           fit: BoxFit.cover,
//                           errorBuilder: (_, __, ___) =>
//                               const Icon(Icons.broken_image),
//                         ),
//                       );
//                     },
//                   ),
//           ],
//         ),
//       ),
//     );
//   }
// }
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/services/accounting/accounts_service.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';

// ── Global Colors ─────────────────────────────────────────────────────────────

abstract final class AppColors {
  static const gradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF5B89FF), Color(0xFFA4B9FF)],
  );

  static const accentBlue = Color(0xFF5B89FF);
  static const borderColor = Color(0xFF5B89FF);

  static const textPrimary = Color(0xFF343D49);
  static const textSecond = Color(0xFF64748B);
  static const textMuted = Color(0xFF94A3B8);

  static const bgCard = Color(0xFFF8FAFF);
  static const bgItem = Color(0xFFF1F5FF);

  static Color? get bgSurface => null;
}

// ── Helpers ───────────────────────────────────────────────────────────────────

String getValue(dynamic value) {
  if (value == null) return 'N/A';
  if (value.toString().trim().isEmpty) return 'N/A';
  return value.toString();
}

TextStyle _poppins({
  double size = 14,
  FontWeight weight = FontWeight.normal,
  Color color = AppColors.textPrimary,
}) => TextStyle(
  fontFamily: 'Poppins',
  fontSize: size,
  fontWeight: weight,
  color: color,
);

// ── ShopLibraryPage ───────────────────────────────────────────────────────────

class ShopLibraryPage extends StatefulWidget {
  final String organizationId;

  const ShopLibraryPage({Key? key, required this.organizationId})
    : super(key: key);

  @override
  State<ShopLibraryPage> createState() => _ShopLibraryPageState();
}

class _ShopLibraryPageState extends State<ShopLibraryPage> {
  bool _loading = true;
  bool _authPassed = false;
  List<Map<String, dynamic>> _vendors = [];
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _init();
  }

  // ── Create Vendor Dialog ──────────────────────────────────────────────────

  void _showCreateVendorDialog() {
    final nameCtrl = TextEditingController();
    final companyCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final addressCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        titlePadding: EdgeInsets.zero,
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(
            gradient: AppColors.gradient,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Create Vendor',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                  color: Colors.white,
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.pop(ctx),
                child: const Icon(Icons.close, color: Colors.white, size: 18),
              ),
            ],
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _dialogField(nameCtrl, 'Name', Icons.person_outline),
              const SizedBox(height: 12),
              _dialogField(companyCtrl, 'Company', Icons.business_outlined),
              const SizedBox(height: 12),
              _dialogField(
                phoneCtrl,
                'Phone',
                Icons.phone_outlined,
                type: TextInputType.phone,
              ),
              const SizedBox(height: 12),
              _dialogField(
                emailCtrl,
                'Email',
                Icons.email_outlined,
                type: TextInputType.emailAddress,
              ),
              const SizedBox(height: 12),
              _dialogField(addressCtrl, 'Address', Icons.location_on_outlined),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Cancel',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.textSecond,
              ),
            ),
          ),
          GestureDetector(
            onTap: () async {
              final res = await AccountsService.createVendor(
                name: nameCtrl.text.trim(),
                companyName: companyCtrl.text.trim(),
                contactNo: phoneCtrl.text.trim(),
                email: emailCtrl.text.trim(),
                address: addressCtrl.text.trim(),
              );
              if (res.success) {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Vendor created successfully')),
                );
                await _loadVendors();
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(res.message ?? 'Failed')),
                );
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: const BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.all(Radius.circular(10)),
              ),
              child: const Text(
                'Create',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dialogField(
    TextEditingController ctrl,
    String label,
    IconData icon, {
    TextInputType type = TextInputType.text,
  }) {
    return TextField(
      controller: ctrl,
      keyboardType: type,
      style: const TextStyle(
        fontFamily: 'Poppins',
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(
          fontFamily: 'Poppins',
          color: AppColors.textMuted,
        ),
        prefixIcon: Icon(icon, size: 18, color: AppColors.accentBlue),
        filled: true,
        fillColor: AppColors.bgItem,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: AppColors.borderColor,
            width: 1.5,
          ),
        ),
      ),
    );
  }

  // ── Logic ─────────────────────────────────────────────────────────────────

  Future<void> _init() async {
    final role = await ApiService.getCurrentUserRole();
    if (role == UserRole.owner ||
        role == UserRole.cto ||
        role == UserRole.staff) {
      _authPassed = true;
      await _loadVendors();
    } else {
      _errorMessage = 'No permission';
    }
    setState(() => _loading = false);
  }

  Future<void> _loadVendors() async {
    final response = await AccountsService.getAllVendors(
      organizationId: widget.organizationId,
    );
    if (response.success && response.data != null) {
      setState(() {
        _vendors = List<Map<String, dynamic>>.from(
          response.data!['vendors'] ?? [],
        );
      });
    } else {
      _errorMessage = response.message ?? 'Failed to load vendors';
    }
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        backgroundColor: AppColors.bgCard,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.accentBlue),
        ),
      );
    }

    if (!_authPassed) {
      return Scaffold(
        backgroundColor: AppColors.bgCard,
        body: Center(
          child: Text(
            _errorMessage,
            style: _poppins(color: AppColors.textSecond),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.bgCard,
      appBar: AppBar(
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppColors.gradient),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.white,
            size: 18,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Vendor Library',
          style: _poppins(
            size: 17,
            weight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              icon: const Icon(
                Icons.add_circle_outline_rounded,
                color: Colors.white,
              ),
              tooltip: 'Add Vendor',
              onPressed: _showCreateVendorDialog,
            ),
          ),
        ],
      ),
      body: _vendors.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.store_outlined,
                    size: 56,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'No vendors found',
                    style: _poppins(size: 14, color: AppColors.textMuted),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              itemCount: _vendors.length,
              itemBuilder: (context, index) {
                final vendor = _vendors[index];

                final name =
                    (vendor['shopDisplayName'] != null &&
                        vendor['shopDisplayName'].toString().isNotEmpty)
                    ? vendor['shopDisplayName']
                    : vendor['firstName'] ?? 'Unknown';

                final category = vendor['vendorCategory'] ?? 'GENERAL';
                final phone = vendor['phone']?['mobile'] ?? 'No Phone';

                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => VendorDetailPage(vendor: vendor),
                      ),
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.accentBlue.withOpacity(0.07),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        // Avatar
                        Container(
                          padding: const EdgeInsets.all(11),
                          decoration: BoxDecoration(
                            color: AppColors.bgItem,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.store_outlined,
                            color: AppColors.accentBlue,
                            size: 24,
                          ),
                        ),

                        const SizedBox(width: 12),

                        // Text
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                style: _poppins(
                                  size: 14,
                                  weight: FontWeight.w600,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 5),
                              // Category chip
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.bgItem,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  category,
                                  style: _poppins(
                                    size: 11,
                                    color: AppColors.accentBlue,
                                    weight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 7),
                              _infoRow(
                                Icons.person_outline,
                                vendor['firstName'] ?? '',
                                AppColors.textSecond,
                              ),
                              const SizedBox(height: 4),
                              _infoRow(
                                Icons.phone_outlined,
                                phone,
                                AppColors.textSecond,
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(width: 6),

                        const Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 14,
                          color: AppColors.textMuted,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _infoRow(IconData icon, String text, Color color) {
    return Row(
      children: [
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            text,
            style: _poppins(size: 12, color: color),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

// ── VendorDetailPage ──────────────────────────────────────────────────────────

class VendorDetailPage extends StatefulWidget {
  final Map<String, dynamic> vendor;

  const VendorDetailPage({super.key, required this.vendor});

  @override
  State<VendorDetailPage> createState() => _VendorDetailPageState();
}

class _VendorDetailPageState extends State<VendorDetailPage> {
  Map<String, dynamic> vendorData = {};

  @override
  void initState() {
    super.initState();
    vendorData = widget.vendor;
  }

  Future<void> _reloadVendor() async {
    final res = await AccountsService.getSingleVendor(id: vendorData['_id']);
    if (res.success && res.data != null) {
      setState(() => vendorData = res.data!);
    }
  }

  Future<void> _uploadImages() async {
    final picker = ImagePicker();
    final pickedFiles = await picker.pickMultiImage();
    if (pickedFiles.isEmpty) return;

    final files = pickedFiles.map((e) => File(e.path)).toList();

    final res = await AccountsService.uploadVendorImages(
      id: vendorData['_id'],
      files: files,
    );

    if (res.success) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Images uploaded')));
      await _reloadVendor();
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(res.message ?? 'Upload failed')));
    }
  }

  void _showEditDialog() {
    final nameCtrl = TextEditingController(text: vendorData['firstName'] ?? '');
    final companyCtrl = TextEditingController(
      text: vendorData['companyName'] ?? '',
    );
    final phoneCtrl = TextEditingController(
      text: vendorData['phone']?['mobile'] ?? '',
    );
    final addressCtrl = TextEditingController(
      text: vendorData['shopFullAddress'] ?? '',
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        titlePadding: EdgeInsets.zero,
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(
            gradient: AppColors.gradient,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Edit Vendor',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                  color: Colors.white,
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.pop(ctx),
                child: const Icon(Icons.close, color: Colors.white, size: 18),
              ),
            ],
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _editField(nameCtrl, 'Name', Icons.person_outline),
              const SizedBox(height: 12),
              _editField(companyCtrl, 'Company', Icons.business_outlined),
              const SizedBox(height: 12),
              _editField(
                phoneCtrl,
                'Phone',
                Icons.phone_outlined,
                type: TextInputType.phone,
              ),
              const SizedBox(height: 12),
              _editField(addressCtrl, 'Address', Icons.location_on_outlined),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Cancel',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.textSecond,
              ),
            ),
          ),
          GestureDetector(
            onTap: () async {
              final res = await AccountsService.updateVendor(
                id: vendorData['_id'],
                name: nameCtrl.text,
                companyName: companyCtrl.text,
                contactNo: phoneCtrl.text,
                address: addressCtrl.text,
                shopName: nameCtrl.text,
                contactPerson: nameCtrl.text,
                phoneNumber: phoneCtrl.text,
              );
              if (res.success) {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('Vendor updated')));
                await _reloadVendor();
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: const BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.all(Radius.circular(10)),
              ),
              child: const Text(
                'Save',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _editField(
    TextEditingController ctrl,
    String label,
    IconData icon, {
    TextInputType type = TextInputType.text,
  }) {
    return TextField(
      controller: ctrl,
      keyboardType: type,
      style: const TextStyle(
        fontFamily: 'Poppins',
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(
          fontFamily: 'Poppins',
          color: AppColors.textMuted,
        ),
        prefixIcon: Icon(icon, size: 18, color: AppColors.accentBlue),
        filled: true,
        fillColor: AppColors.bgItem,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: AppColors.borderColor,
            width: 1.5,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final name =
        (vendorData['shopDisplayName'] != null &&
            vendorData['shopDisplayName'].toString().isNotEmpty)
        ? vendorData['shopDisplayName']
        : vendorData['firstName'];

    final phone = vendorData['phone']?['mobile'];
    final address = vendorData['shopFullAddress'];
    final email = vendorData['email'];
    final category = vendorData['vendorCategory'];
    final images = vendorData['shopImages'] ?? [];

    return Scaffold(
      backgroundColor: AppColors.bgCard,
      appBar: AppBar(
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppColors.gradient),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.white,
            size: 18,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          getValue(name),
          style: _poppins(
            size: 16,
            weight: FontWeight.w600,
            color: Colors.white,
          ),
          overflow: TextOverflow.ellipsis,
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              icon: const Icon(
                Icons.edit_outlined,
                color: Colors.white,
                size: 20,
              ),
              onPressed: _showEditDialog,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Profile Card ───────────────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accentBlue.withOpacity(0.08),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Avatar
                  Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      gradient: AppColors.gradient,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.store_outlined,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),

                  const SizedBox(width: 14),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          getValue(name),
                          style: _poppins(size: 15, weight: FontWeight.w700),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),

                        // Category
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.bgItem,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            getValue(category),
                            style: _poppins(
                              size: 11,
                              color: AppColors.accentBlue,
                              weight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),

                        _detailRow(Icons.phone_outlined, getValue(phone)),
                        const SizedBox(height: 5),
                        _detailRow(Icons.email_outlined, getValue(email)),
                        const SizedBox(height: 5),
                        _detailRow(
                          Icons.location_on_outlined,
                          getValue(address),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ── Gallery Section ────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    'Shop Gallery',
                    style: _poppins(size: 15, weight: FontWeight.w600),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                TextButton.icon(
                  onPressed: _uploadImages,
                  icon: const Icon(
                    Icons.add_photo_alternate_outlined,
                    size: 18,
                    color: AppColors.accentBlue,
                  ),
                  label: Text(
                    'Upload',
                    style: _poppins(
                      size: 13,
                      color: AppColors.accentBlue,
                      weight: FontWeight.w500,
                    ),
                  ),
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.bgItem,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 6),

            Text(
              '${images.length} photo${images.length == 1 ? '' : 's'} available',
              style: _poppins(size: 12, color: AppColors.textMuted),
            ),

            const SizedBox(height: 12),

            // ── Image Grid ─────────────────────────────────────────
            images.isEmpty
                ? Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      vertical: 36,
                      horizontal: 20,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.bgItem, width: 1.5),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.image_not_supported_outlined,
                          size: 40,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'No gallery photos uploaded yet',
                          style: _poppins(size: 13, color: AppColors.textMuted),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                : GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: images.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                    itemBuilder: (_, i) {
                      final img = images[i]['url'];
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          img,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            color: AppColors.bgItem,
                            child: const Icon(
                              Icons.broken_image_outlined,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 14, color: AppColors.accentBlue),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: _poppins(size: 12, color: AppColors.textSecond),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
