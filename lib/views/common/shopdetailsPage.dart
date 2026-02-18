import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../services/core/shop_library_service.dart';

class ShopDetailPage extends StatefulWidget {
  final Map<String, dynamic> shop;

  const ShopDetailPage({Key? key, required this.shop}) : super(key: key);

  @override
  State<ShopDetailPage> createState() => _ShopDetailPageState();
}

class _ShopDetailPageState extends State<ShopDetailPage> {
  late Map<String, dynamic> shop;

  @override
  void initState() {
    super.initState();
    shop = widget.shop; // Local mutable copy for UI updates
  }

  void _showEditDialog() async {
    final shopNameController = TextEditingController(text: shop['shopName'] ?? '');
    final phoneNumberController = TextEditingController(text: shop['phoneNumber'] ?? '');
    final contactPersonController = TextEditingController(text: shop['contactPerson'] ?? '');
    final addressController = TextEditingController(text: shop['address'] ?? '');

    final formKey = GlobalKey<FormState>();
    final mq = MediaQuery.of(context);
    final isWide = mq.size.width > 600;

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        contentPadding: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Icon(Icons.store, size: 18, color: Colors.grey[700]),
                    SizedBox(width: 8),
                    Expanded(
                      child: TextFormField(
                        controller: shopNameController,
                        decoration: InputDecoration(labelText: 'Shop Name *'),
                        validator: (val) => (val == null || val.trim().isEmpty) ? 'Required' : null,
                      ),
                    ),
                    SizedBox(width: 16),
                    Icon(Icons.phone, size: 18, color: Colors.grey[700]),
                    SizedBox(width: 8),
                    Expanded(
                      child: TextFormField(
                        controller: phoneNumberController,
                        decoration: InputDecoration(labelText: 'Phone Number'),
                        keyboardType: TextInputType.phone,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16),
                Row(
                  children: [
                    Icon(Icons.person, size: 18, color: Colors.grey[700]),
                    SizedBox(width: 8),
                    Expanded(
                      child: TextFormField(
                        controller: contactPersonController,
                        decoration: InputDecoration(labelText: 'Contact Person'),
                      ),
                    ),
                    SizedBox(width: 16),
                    Icon(Icons.location_on, size: 18, color: Colors.grey[700]),
                    SizedBox(width: 8),
                    Expanded(
                      child: TextFormField(
                        controller: addressController,
                        decoration: InputDecoration(labelText: 'Address'),
                        minLines: 1,
                        maxLines: 3,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 18),
                Divider(),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: Icon(Icons.clear, color: Colors.grey),
                        label: Text('Cancel'),
                        onPressed: () => Navigator.pop(context, false),
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        icon: Icon(Icons.save, color: Colors.white),
                        label: Text('Save Changes',style: TextStyle(fontSize: isWide ? 17 : 14,color: Colors.white)),
                        onPressed: () async {
                          if (formKey.currentState!.validate()) {
                            final response = await ShopLibraryService.updateShop(
                              shopId: shop['_id'],
                              shopName: shopNameController.text.trim(),
                              address: addressController.text.trim(),
                              contactPerson: contactPersonController.text.trim(),
                              phoneNumber: phoneNumberController.text.trim(),
                            );
                            if (response.success) {
                              Navigator.pop(context, true);
                              // Optionally show a success snackbar
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Shop updated successfully')),
                              );
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(response.message ?? 'Failed to update shop')),
                              );
                            }
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFF2563EB),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );

    // If result is true, update local UI
    if (result == true) {
      setState(() {
        shop = {
          ...shop,
          'shopName': shopNameController.text.trim(),
          'phoneNumber': phoneNumberController.text.trim(),
          'contactPerson': contactPersonController.text.trim(),
          'address': addressController.text.trim(),
        };
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final shopName = shop['shopName'] ?? '-';
    final phoneNumber = shop['phoneNumber']?.toString().isNotEmpty == true
        ? shop['phoneNumber']
        : '-';
    final contactPerson = shop['contactPerson']?.toString().isNotEmpty == true
        ? shop['contactPerson']
        : '-';
    final address = shop['address']?.toString().isNotEmpty == true
        ? shop['address']
        : '-';

    final clipboardText = 'Shop: $shopName\nAddress: $address\nContact: $contactPerson\nPhone: $phoneNumber';
    final mq = MediaQuery.of(context);
    final isWide = mq.size.width > 600; // Tablet/desktop

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        elevation: 1,
        backgroundColor: Colors.white,
        title: Text(
          'Shop Details',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: const Color(0xFF1F2937),
            fontSize: isWide ? 25 : 21,
          ),
        ),
        centerTitle: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: isWide ? 20 : 8),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7))),
              icon: const Icon(Icons.edit),
              label: Text('Edit Shop', style: TextStyle(fontSize: isWide ? 17 : 14,color: Colors.white)),
              onPressed: () {
                // edit action
                _showEditDialog();
              },
            ),
          )
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
      final isWide = constraints.maxWidth > 600;
      return Padding(
        padding: EdgeInsets.symmetric(
          vertical: 16,
          horizontal: isWide ? constraints.maxWidth * 0.2 : 12,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _shopDetailsCard(shopName, phoneNumber, contactPerson, address, isWide),
            SizedBox(height: isWide ? 32 : 18),
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                  child: Padding(
                    padding: EdgeInsets.all(isWide ? 24 : 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Icon(Icons.bolt, color: Colors.amber, size: isWide ? 26 : 20),
                          SizedBox(width: 7),
                          Text('Quick Actions', style: TextStyle(fontWeight: FontWeight.w700, fontSize: isWide ? 18 : 14)),
                        ]),
                        SizedBox(height: isWide ? 18 : 10),
                        Wrap(
                          spacing: isWide ? 16 : 8,
                          runSpacing: isWide ? 16 : 8,
                          children: [
                            _actionCard(Icons.edit, 'Edit Details', 'Update shop information', const Color(0xFF2563EB), isWide, () =>_showEditDialog()),
                            _actionCard(Icons.copy, 'Copy Details', 'Copy to clipboard', const Color(0xFF22C55E), isWide, () async {
                              await Clipboard.setData(ClipboardData(text: clipboardText));
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Shop details copied to clipboard')),
                              );
                            }),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _shopInfoColumn(
      String shopName, String phone, String person, String address, bool isWide) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.store, color: const Color(0xFF2563EB), size: isWide ? 28 : 22),
            SizedBox(width: 7),
            Text('Shop Name', style: TextStyle(fontSize: isWide ? 16 : 13, color: Colors.grey[700])),
            SizedBox(width: isWide ? 40 : 16),
            Icon(Icons.phone, color: Color(0xFF374151), size: isWide ? 22 : 18),
            SizedBox(width: 7),
            Text('Phone Number', style: TextStyle(fontSize: isWide ? 16 : 13, color: Colors.grey[700])),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: Text(shopName, style: TextStyle(fontWeight: FontWeight.w700, fontSize: isWide ? 18 : 15)),
            ),
            Expanded(
              child: Text(phone, style: TextStyle(fontWeight: FontWeight.w600, fontSize: isWide ? 17 : 14, color: Colors.black87)),
            ),
          ],
        ),
        SizedBox(height: isWide ? 18 : 11),
        Row(
          children: [
            Icon(Icons.person, color: Color(0xFF374151), size: isWide ? 22 : 18),
            SizedBox(width: 7),
            Text('Contact Person', style: TextStyle(fontSize: isWide ? 16 : 13, color: Colors.grey[700])),
            SizedBox(width: isWide ? 40 : 16),
            Icon(Icons.location_on, color: Color(0xFF374151), size: isWide ? 22 : 18),
            SizedBox(width: 7),
            Text('Address', style: TextStyle(fontSize: isWide ? 16 : 13, color: Colors.grey[700])),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: Text(person, style: TextStyle(fontWeight: FontWeight.w600, fontSize: isWide ? 17 : 14)),
            ),
            Expanded(
              child: Text(address, style: TextStyle(fontWeight: FontWeight.w600, fontSize: isWide ? 17 : 14)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _actionCard(IconData icon, String title, String subtitle, Color iconColor, bool isWide, VoidCallback onTap) {
    return SizedBox(
      width: isWide ? 200 : double.infinity,
      child: Card(
        color: const Color(0xFFF1F5F9),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: EdgeInsets.all(isWide ? 16 : 10),
            child: Column(
              children: [
                Icon(icon, color: iconColor, size: isWide ? 28 : 22),
                SizedBox(height: 2),
                Text(title, style: TextStyle(fontWeight: FontWeight.w600, fontSize: isWide ? 15 : 13)),
                Text(subtitle,
                    style: TextStyle(color: const Color(0xFF64748B), fontSize: isWide ? 12 : 10)),
              ],
            ),
          ),
        ),
      ),
    );
  }
  Widget _shopDetailsCard(String shopName, String phone, String contactPerson, String address, bool isWide) {
    final labelStyle = TextStyle(fontSize: isWide ? 16 : 14, color: Colors.grey[700]);
    final valueStyle = TextStyle(fontWeight: FontWeight.w700, fontSize: isWide ? 17 : 15);

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 0,
      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical: isWide ? 22 : 14,
          horizontal: isWide ? 26 : 14,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _detailRow(Icons.store, 'Shop Name', shopName, labelStyle, valueStyle),
            const SizedBox(height: 10),
            _detailRow(Icons.phone, 'Phone Number', phone, labelStyle, valueStyle),
            const SizedBox(height: 10),
            _detailRow(Icons.person, 'Contact Person', contactPerson, labelStyle, valueStyle),
            const SizedBox(height: 10),
            _detailRow(Icons.location_on, 'Address', address, labelStyle, valueStyle),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(
      IconData icon,
      String label,
      String value,
      TextStyle labelStyle,
      TextStyle valueStyle,
      ) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF2563EB)),
        const SizedBox(width: 10),
        Text(label, style: labelStyle),
        const SizedBox(width: 10),
        Expanded(child: Text(value, style: valueStyle)),
      ],
    );
  }

}
