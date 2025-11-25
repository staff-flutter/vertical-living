import 'dart:io';
import 'package:flutter/foundation.dart';

class NetworkHelper {
  /// Check if the device can resolve the S3 hostname
  static Future<bool> canResolveS3Host() async {
    try {
      final result = await InternetAddress.lookup('verticalliving-files.s3.ap-south-1.amazonaws.com');
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Cannot resolve S3 hostname: $e');
      }
      return false;
    }
  }
  
  /// Check general internet connectivity
  static Future<bool> hasInternetConnection() async {
    try {
      final result = await InternetAddress.lookup('google.com');
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (e) {
      if (kDebugMode) {
        print('❌ No internet connection: $e');
      }
      return false;
    }
  }
  
  /// Get network status information
  static Future<Map<String, dynamic>> getNetworkStatus() async {
    final hasInternet = await hasInternetConnection();
    final canResolveS3 = await canResolveS3Host();
    
    return {
      'hasInternet': hasInternet,
      'canResolveS3': canResolveS3,
      'timestamp': DateTime.now().toIso8601String(),
    };
  }
  
  /// Test S3 connectivity with fallback options
  static Future<String?> getWorkingImageUrl(String filename) async {
    final baseUrls = [
      'https://verticalliving-files.s3.ap-south-1.amazonaws.com/images/uploads/',
      'https://s3.ap-south-1.amazonaws.com/verticalliving-files/images/uploads/',
      // Add more fallback URLs if needed
    ];
    
    for (final baseUrl in baseUrls) {
      try {
        final fullUrl = '$baseUrl$filename';
        final client = HttpClient();
        final request = await client.headUrl(Uri.parse(fullUrl));
        request.headers.set('User-Agent', 'VerticalLiving/1.0');
        final response = await request.close();
        
        if (response.statusCode == 200) {
          client.close();
          return fullUrl;
        }
        client.close();
      } catch (e) {
        if (kDebugMode) {
          print('❌ Failed to access image with base URL: $baseUrls');
        }
        continue;
      }
    }
    
    return null; // No working URL found
  }
}