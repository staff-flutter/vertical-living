import 'package:http/http.dart' as http;
import 'dart:convert';

Future<void> testConnectivity() async {
  print('🔍 Testing server connectivity...');
  
  try {
    // Test basic connectivity
    final response = await http.get(
      Uri.parse('https://houseofram.in'),
      headers: {'Accept': 'text/html'},
    ).timeout(const Duration(seconds: 10));
    
    print('✅ Server reachable: ${response.statusCode}');
    
    // Test API endpoint
    final apiResponse = await http.post(
      Uri.parse('https://houseofram.in/api/auth/login'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({'test': 'connectivity'}),
    ).timeout(const Duration(seconds: 10));
    
    print('✅ API endpoint response: ${apiResponse.statusCode}');
    print('Response: ${apiResponse.body}');
    
  } catch (e) {
    print('❌ Connection failed: $e');
  }
}