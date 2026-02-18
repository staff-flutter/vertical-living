import 'package:flutter/material.dart';
import 'package:vertical_living/widgets/upgrade_plan.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/widgets/oragnization_drawer.dart';

import '../utiils/toast_helper.dart';
import '../services/upgrade_pan_apis.dart';

class SubscriptionPlanPage extends StatefulWidget {
  final UserRole userRole;
  final Organization? organization;
  const SubscriptionPlanPage({super.key, required this.userRole, this.organization});

  @override
  State<SubscriptionPlanPage> createState() => _SubscriptionPlanPageState();
}

class _SubscriptionPlanPageState extends State<SubscriptionPlanPage> {
  bool _isLoading = false;

  // Test Key from your prompt
  final String _razorpayKeyId = "rzp_test_Lc5DxL3uS4I6F9";

  // --- 1. CHOOSE PLAN ---
  Future<void> _initiatePlan(String planType) async {
    if (widget.userRole != UserRole.owner) {
      ToastHelper.showError('Only owners can upgrade plans');
      return;
    }

    setState(() => _isLoading = true);

    final res = await SubscriptionService.chooseSubscriptionMode(newPlanType: planType);

    setState(() => _isLoading = false);

    if (res.success && res.data != null) {
      // Step 2: Open Contact Details (Image 3)
      _showContactDialog(
        orderId: res.data?['orderId'],
        amount: (res.data?['amount'] as num).toDouble(),
        currency: res.data?['currency'],
      );
    } else {
      ToastHelper.showError(res.message);
    }
  }

  // --- 2. CONTACT DETAILS DIALOG (Image 3) ---
  void _showContactDialog({required String orderId, required double amount, required String currency}) {
    final phoneCtrl = TextEditingController(text: "+91");

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding: const EdgeInsets.all(24),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Contact details", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                IconButton(
                  icon: const Icon(Icons.close, size: 20),
                  onPressed: () => Navigator.pop(context),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                )
              ],
            ),
            const SizedBox(height: 8),
            const Text("Enter mobile number to continue", style: TextStyle(color: Colors.grey, fontSize: 12)),
            const SizedBox(height: 20),
            TextField(
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: "Mobile number",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.flag), // Simplify flag for now
                isDense: true,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  Navigator.pop(context); // Close Contact Dialog
                  await _sendOtpProcess(orderId, amount, currency, phoneCtrl.text);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0F172A), // Dark Navy
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text("Continue", style: TextStyle(color: Colors.white)),
              ),
            )
          ],
        ),
      ),
    );
  }

  // --- 3. SEND & VERIFY OTP PROCESS ---
  Future<void> _sendOtpProcess(String orderId, double amount, String currency, String contact) async {
    // Show Loading
    showDialog(context: context, barrierDismissible: false, builder: (_) => const Center(child: CircularProgressIndicator()));

    final success = await SubscriptionService.sendRazorpayOtp(keyId: _razorpayKeyId, contact: contact);

    Navigator.pop(context); // Hide Loading

    if (success) {
      _showOtpVerifyDialog(orderId, amount, currency, contact);
    } else {
      ToastHelper.showError("Failed to send OTP. Try again.");
    }
  }

  void _showOtpVerifyDialog(String orderId, double amount, String currency, String contact) {
    final otpCtrl = TextEditingController();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Verify OTP"),
        content: TextField(
          controller: otpCtrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(hintText: "Enter OTP"),
        ),
        actions: [
          TextButton(
            onPressed: () {
              if (Navigator.canPop(dialogContext)) {
                Navigator.pop(dialogContext);
              }
            }, 
            child: const Text("Cancel")
          ),
          ElevatedButton(
            onPressed: () async {
              // Close OTP Dialog first
              if (Navigator.canPop(dialogContext)) {
                Navigator.pop(dialogContext);
              }

              if (!mounted) return;

              // Show loading dialog
              showDialog(
                context: context, 
                barrierDismissible: false,
                builder: (_) => const Center(child: CircularProgressIndicator())
              );
              
              try {
                final verified = await SubscriptionService.verifyRazorpayOtp(
                  keyId: _razorpayKeyId, 
                  contact: contact, 
                  otp: otpCtrl.text
                );
                
                // Hide loading dialog
                if (mounted && Navigator.canPop(context)) {
                  Navigator.pop(context);
                }

                if (!mounted) return;

                if (verified) {
                  _showPaymentOptions(orderId, amount, currency, contact);
                } else {
                  ToastHelper.showError("Invalid OTP");
                }
              } catch (e) {
                // Hide loading dialog on error
                if (mounted && Navigator.canPop(context)) {
                  Navigator.pop(context);
                }
                ToastHelper.showError("OTP verification failed");
              }
            },
            child: const Text("Verify"),
          )
        ],
      ),
    );
  }

  // --- 4. PAYMENT OPTIONS (Image 2) ---
  void _showPaymentOptions(String orderId, double amount, String currency, String contact) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        insetPadding: const EdgeInsets.all(16),
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(maxHeight: 600),
          child: Row(
            children: [
              // Left Blue Panel
              Expanded(
                flex: 2,
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: const BoxDecoration(
                    color: Color(0xFF2563EB),
                    borderRadius: BorderRadius.only(topLeft: Radius.circular(16), bottomLeft: Radius.circular(16)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Container(
                          padding: const EdgeInsets.all(4),
                          color: Colors.white24,
                          child: const Text("V", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                        const SizedBox(width: 8),
                        const Text("Vertical Living", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                      ]),
                      const SizedBox(height: 30),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("Price Summary", style: TextStyle(color: Colors.grey)),
                            const SizedBox(height: 8),
                            Text("₹${(amount/100).toStringAsFixed(0)}", style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(children: [
                              const Icon(Icons.person_outline, size: 16, color: Colors.blue),
                              const SizedBox(width: 8),
                              Text("Using as $contact", style: const TextStyle(fontSize: 12)),
                            ]),
                            const Icon(Icons.chevron_right, size: 16, color: Colors.blue),
                          ],
                        ),
                      ),
                      const Spacer(),
                      const Text("Secured by Razorpay", style: TextStyle(color: Colors.white70, fontSize: 10)),
                    ],
                  ),
                ),
              ),

              // Right Options Panel
              Expanded(
                flex: 3,
                child: Container(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("Payment Options", style: TextStyle(fontWeight: FontWeight.bold)),
                          IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                        ],
                      ),
                      const Divider(),
                      Expanded(
                        child: ListView(
                          children: [
                            _buildPaymentOption(Icons.qr_code, "UPI QR", isSelected: true), // QR Selected state from image
                            _buildPaymentOption(Icons.credit_card, "Cards"),
                            _buildPaymentOption(Icons.account_balance, "Netbanking"),
                            _buildPaymentOption(Icons.account_balance_wallet, "Wallet"),
                            // The Specific "Pay Later" request
                            ListTile(
                              leading: const Icon(Icons.access_time, color: Colors.orange),
                              title: const Text("Pay Later"),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () {
                                Navigator.pop(context); // Close options
                                _processRazorpayPayment(orderId, amount, currency, contact);
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentOption(IconData icon, String title, {bool isSelected = false}) {
    return Container(
      color: isSelected ? Colors.grey.shade50 : null,
      child: ListTile(
        leading: Icon(icon, color: Colors.blueGrey),
        title: Text(title),
        trailing: isSelected ? null : const Icon(Icons.chevron_right, size: 18, color: Colors.grey),
      ),
    );
  }

  // --- 5. EXECUTE PAYMENT & WEBVIEW ---
  Future<void> _processRazorpayPayment(String orderId, double amount, String currency, String contact) async {
    showDialog(context: context, barrierDismissible: false, builder: (_) => const Center(child: CircularProgressIndicator()));

    // Call "ajax" create payment
    final paymentData = await SubscriptionService.createRazorpayPayment(
      keyId: _razorpayKeyId,
      contact: contact,
      currency: currency,
      amount: amount,
      orderId: orderId,
    );

    Navigator.pop(context); // Hide loading

    if (paymentData != null) {
      final paymentId = paymentData['payment_id'];
      final callbackUrl = paymentData['callback_url'];

      // Open Webview (Mock Bank Page - Image 1)
      if (callbackUrl != null && mounted) {
        try {
          final resultUrl = await Navigator.push<String>(
            context,
            MaterialPageRoute(
              builder: (_) => UpgradePlanPage(url: callbackUrl, callbackUrl: callbackUrl),
            ),
          );

          if (resultUrl != null && mounted) {
            // Verify on backend
            _verifyBackend(orderId, paymentId, "dummy_signature");
          }
        } catch (e) {
          if (mounted) {
            ToastHelper.showError("Payment process failed: $e");
          }
        }
      }
    } else {
      ToastHelper.showError("Failed to initiate payment gateway");
    }
  }

  Future<void> _verifyBackend(String orderId, String paymentId, String signature) async {
    setState(() => _isLoading = true);
    final res = await SubscriptionService.verifyPayment(
      razorpayOrderId: orderId,
      razorpayPaymentId: paymentId,
      razorpaySignature: signature,
    );
    setState(() => _isLoading = false);

    if (res.success) {
      // Success Dialog
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Icon(Icons.check_circle, color: Colors.green, size: 50),
          content: const Text("Plan upgraded successfully!", textAlign: TextAlign.center),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("OK"))
          ],
        ),
      );
    } else {
      ToastHelper.showError(res.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Responsive Layout for Plan Cards
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width > 900;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF374151)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Upgrade Plan',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1F2937),
          ),
        ),
        actions: widget.organization != null ? [
          Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu, color: Color(0xFF374151)),
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
          ),
        ] : null,
      ),
      drawer: widget.organization != null ? OrganizationrolesDrawer(
        currentRole: widget.userRole,
        onRoleSelected: (role) {},
        organization: widget.organization!,
      ) : null,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Text("Upgrade your Plan", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              const Text("Choose a subscription plan to match your needs", style: TextStyle(color: Colors.grey)),
              const SizedBox(height: 40),

              Wrap(
                spacing: 20,
                runSpacing: 20,
                alignment: WrapAlignment.center,
                children: [
                  _buildPlanCard("Basic", "₹ 1000", ["5 Roles Allowed", "Email Notification", "Timer Functionality"], true),
                  _buildPlanCard("Advanced", "Coming Soon", [], false),
                  _buildPlanCard("Enterprise", "Coming Soon", [], false),
                ],
              )
            ],
          ),
        ),
      ),
      // Loading overlay
      bottomSheet: _isLoading ? const LinearProgressIndicator() : null,
    );
  }

  Widget _buildPlanCard(String title, String price, List<String> features, bool active) {
    return Container(
      width: 300,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: active ? Colors.blue : Colors.grey.shade300, width: active ? 2 : 1),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        children: [
          Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: active ? Colors.blue : Colors.purple)),
          const Text("Billed every 30 days", style: TextStyle(fontSize: 10, color: Colors.grey)),
          const SizedBox(height: 16),
          Text(price, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          const Text("/ month", style: TextStyle(fontSize: 10, color: Colors.grey)),
          const SizedBox(height: 24),

          if (features.isNotEmpty)
            ...features.map((f) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(children: [
                const Icon(Icons.check, size: 16, color: Colors.green),
                const SizedBox(width: 8),
                Text(f, style: const TextStyle(fontSize: 12))
              ]),
            ))
          else
            const Padding(
              padding: EdgeInsets.all(20.0),
              child: Text("Features Coming Soon", style: TextStyle(color: Colors.grey)),
            ),

          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: active && widget.userRole == UserRole.owner ? () => _initiatePlan(title.toLowerCase()) : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: active && widget.userRole == UserRole.owner ? const Color(0xFF2563EB) : Colors.grey.shade300,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: Text(
                !active ? "Coming Soon" : 
                widget.userRole != UserRole.owner ? "Owner Only" : "Choose Plan"
              ),
            ),
          )
        ],
      ),
    );
  }
}