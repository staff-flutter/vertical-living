import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class UpgradePlanPage extends StatefulWidget {
  final String url;
  final String callbackUrl; // The URL Razorpay redirects to on success/failure

  const UpgradePlanPage({super.key, required this.url, required this.callbackUrl});

  @override
  State<UpgradePlanPage> createState() => _UpgradePlanPageState();
}

class _UpgradePlanPageState extends State<UpgradePlanPage> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (NavigationRequest request) {
            // Check if we reached the callback URL (Success/Failure)
            if (request.url.startsWith(widget.callbackUrl) || request.url.contains('payment/status')) {
              // Extract parameters if needed, or just return success
              // In a real scenario, parsing query params (razorpay_payment_id, etc.) is key
              if (mounted && Navigator.canPop(context)) {
                Navigator.pop(context, request.url);
              }
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Completing Payment")),
      body: WebViewWidget(controller: _controller),
    );
  }
}