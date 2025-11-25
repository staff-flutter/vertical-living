import 'package:equatable/equatable.dart';

class Vendor extends Equatable {
  // Existing fields...
  // final String id;
  // final String name;
  // final String status;
  // final double totalAmount;
  // final DateTime? dueDate;
  final String? panNumber;
  final String currency; // e.g., 'INR'
  final String? accountsPayable; // e.g., account ID or name
  final double openingBalance;
  final String paymentTerms; // e.g., 'Due on Receipt'

  const Vendor({
    // Existing params...
    // required this.id, required this.name, required this.status, required this.totalAmount, this.dueDate,
    this.panNumber,
    required this.currency,
    this.accountsPayable,
    required this.openingBalance,
    required this.paymentTerms, required String firstName, required String lastName, required String companyName, required String email, required String phone, required String language,
  });

  @override
  Map<String, dynamic> toJson() => {
    // Existing...

    'panNumber': panNumber,
    'currency': currency,
    'accountsPayable': accountsPayable,
    'openingBalance': openingBalance,
    'paymentTerms': paymentTerms,
  };

  @override
  List<Object?> get props => [
    // Existing...
    panNumber, currency, accountsPayable, openingBalance, paymentTerms,
  ];
}
