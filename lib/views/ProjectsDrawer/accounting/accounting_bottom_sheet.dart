// lib/views/accounting/create_accounting_bottom_sheet.dart
import 'package:flutter/material.dart';

import '../../../utiils/responsive_helper.dart';



class CreateAccountingBottomSheet extends StatelessWidget {
  const CreateAccountingBottomSheet({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    return Padding(
      padding: EdgeInsets.all(responsive.getSpacing(16)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Create New',
            style: TextStyle(
              fontSize: responsive.getFontSize(20),
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 24),
          _buildSection(context, 'Sales Transactions', responsive, ['Invoice', 'Retail Invoice', 'Sales Order', 'Purchase Order']),
          const SizedBox(height: 16),
          _buildSection(context, 'Expense Transactions', responsive, ['Expense', 'Bills', 'Vendor Payments']),
          const SizedBox(height: 16),
          _buildSection(context, 'Office Records', responsive, ['Customer', 'Vendor']),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildSection(BuildContext context, String title, ResponsiveHelper responsive, List<String> options) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: TextStyle(fontSize: responsive.getFontSize(16), fontWeight: FontWeight.w600, color: const Color(0xFF2563EB))),
        const SizedBox(height: 12),
        ...options.map((option) => ListTile(
          leading: const Icon(Icons.circle, color: Colors.grey, size: 8),
          title: Text(option),
          trailing: const Icon(Icons.arrow_forward_ios, size: 12, color: Colors.grey),
          onTap: () {
            Navigator.pop(context, option.toLowerCase());
          },
        )),
      ],
    );
  }
}
