import 'package:flutter/material.dart';
import 'package:vertical_living/views/common/shopdetailsPage.dart';

import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';

import '../../services/core/shop_library_service.dart';
// For getCurrentUserRole

class ShopLibraryPage extends StatefulWidget {
  final String organizationId;

  const ShopLibraryPage({Key? key, required this.organizationId}) : super(key: key);

  @override
  State<ShopLibraryPage> createState() => _ShopLibraryPageState();
}

class _ShopLibraryPageState extends State<ShopLibraryPage> {
  bool _loading = true;
  bool _authPassed = false;
  List<Map<String, dynamic>> _shops = [];
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _authenticateAndLoadShops();
  }

  Future<void> _authenticateAndLoadShops() async {
    setState(() {
      _loading = true;
    });

    final role = await ApiService.getCurrentUserRole();
    if (role == UserRole.owner || role == UserRole.cto || role == UserRole.staff) {
      setState(() {
        _authPassed = true;
      });
      await _loadShops();
    } else {
      setState(() {
        _errorMessage = "You don't have permission to access Shop Library.";
      });
    }

    setState(() {
      _loading = false;
    });
  }

  Future<void> _loadShops() async {
    setState(() {
      _loading = true;
    });
    final response = await ShopLibraryService.getShops(organizationId: widget.organizationId);
    if (response.success) {
      print(response.data); // See what you get here
      final shopsData = response.data?['data'] as List<dynamic>? ?? [];
      setState(() {
        _shops = shopsData.map((e) => Map<String, dynamic>.from(e)).toList();
      });
    } else {
      setState(() {
        _errorMessage = response.message ?? 'Failed to load shops';
      });
    }
    setState(() {
      _loading = false;
    });
  }


  Future<void> _showAddShopDialog() async {
    final shopNameController = TextEditingController();
    final addressController = TextEditingController();
    final contactPersonController = TextEditingController();
    final phoneNumberController = TextEditingController();

    final formKey = GlobalKey<FormState>();

    final created = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add New Shop'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: shopNameController,
                  decoration: const InputDecoration(labelText: 'Shop Name *'),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Shop Name is required';
                    }
                    return null;
                  },
                ),
                TextFormField(
                  controller: addressController,
                  decoration: const InputDecoration(labelText: 'Address'),
                ),
                TextFormField(
                  controller: contactPersonController,
                  decoration: const InputDecoration(labelText: 'Contact Person'),
                ),
                TextFormField(
                  controller: phoneNumberController,
                  decoration: const InputDecoration(labelText: 'Phone Number'),
                  keyboardType: TextInputType.phone,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                final response = await ShopLibraryService.createShop(
                  organizationId: widget.organizationId,
                  shopName: shopNameController.text.trim(),
                  address: addressController.text.trim(),
                  contactPerson: contactPersonController.text.trim(),
                  phoneNumber: phoneNumberController.text.trim(),
                );
                if (response.success) {
                  Navigator.pop(ctx, true);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(response.message ?? 'Failed to create shop')),
                  );
                }
              }
            },
            child: const Text('Create Shop'),
          ),
        ],
      ),
    );

    if (created == true) {
      await _loadShops();
    }
  }

  Future<void> _deleteShopDialog(String shopId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Shop'),
        content: const Text('Are you sure you want to delete this shop?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
        ],
      ),
    );

    if (confirmed == true) {
      final response = await ShopLibraryService.deleteShop(shopId: shopId);
      if (response.success) {
        await _loadShops();
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Shop deleted successfully')));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(response.message ?? 'Failed to delete shop')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (!_authPassed) {
      return Scaffold(
        body: Center(
          child: Text(_errorMessage.isEmpty ? 'Access denied' : _errorMessage),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Shop Library'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Add New Shop',
            onPressed: _showAddShopDialog,
          ),
        ],
      ),
      body: _shops.isEmpty
          ? Center(
        child: Text(
          'No shops available. Tap + to add a new shop.',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      )
          : ListView.separated(
        padding: const EdgeInsets.all(12),
        itemCount: _shops.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final shop = _shops[index];
          return Card(
            elevation: 3,
            child: InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ShopDetailPage(shop: shop), // Replace with your details page
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.store, color: Colors.blue),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(shop['shopName'] ?? '', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                        ),
                        IconButton(
                          icon: Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteShopDialog(shop['_id'] ?? ''),
                        ),
                      ],
                    ),
                    SizedBox(height: 5),
                    Row(
                      children: [
                        Icon(Icons.location_on, size: 18, color: Colors.grey[600]),
                        SizedBox(width: 5),
                        Text(
                          shop['address']?.toString().isNotEmpty == true
                              ? shop['address']!
                              : 'No Address',
                          style: TextStyle(fontSize: 14),
                        ),
                      ],
                    ),
                    SizedBox(height: 5),
                    Row(
                      children: [
                        Icon(Icons.person, size: 18, color: Colors.grey[600]),
                        SizedBox(width: 5),
                        Text(
                          shop['contactPerson']?.toString().isNotEmpty == true
                              ? shop['contactPerson']!
                              : 'No Contact',
                          style: TextStyle(fontSize: 14),
                        ),
                      ],
                    ),
                    SizedBox(height: 5),
                    Row(
                      children: [
                        Icon(Icons.phone, size: 18, color: Colors.grey[600]),
                        SizedBox(width: 5),
                        Text(
                          shop['phoneNumber']?.toString().isNotEmpty == true
                              ? shop['phoneNumber']!
                              : 'No Phone',
                          style: TextStyle(fontSize: 14),
                        ),
                      ],
                    ),
                    SizedBox(height: 10),
                    Divider(),
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          'Click here to view details',
                          style: TextStyle(fontSize: 14, color: Colors.blue, fontWeight: FontWeight.w500),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );

        },
      ),
    );
  }
}
