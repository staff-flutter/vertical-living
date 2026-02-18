import 'package:http/http.dart' as http;
import 'dart:convert';

Future<void> testConnectivity() async {

  try {
    // Test basic connectivity
    final response = await http.get(
      Uri.parse('https://houseofram.in'),
      headers: {'Accept': 'text/html'},
    ).timeout(const Duration(seconds: 10));

    // Test API endpoint
    final apiResponse = await http.post(
      Uri.parse('https://houseofram.in/api/auth/login'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({'test': 'connectivity'}),
    ).timeout(const Duration(seconds: 10));

  } catch (e) {
    
  }
}