import 'package:flutter/foundation.dart';

class NotificationModel {
  final String id;
  final String message;
  final String type;
  final bool isRead;
  final DateTime createdAt;
  final Navigation? navigation;

  NotificationModel({
    required this.id,
    required this.message,
    required this.type,
    required this.isRead,
    required this.createdAt,
    this.navigation,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['_id'],
      message: json['message'],
      type: json['type'],
      isRead: json['isRead'],
      createdAt: DateTime.parse(json['createdAt']),
      navigation:
          json['navigation'] != null ? Navigation.fromJson(json['navigation']) : null,
    );
  }
}

class Navigation {
  final String url;
  final String label;

  Navigation({required this.url, required this.label});

  factory Navigation.fromJson(Map<String, dynamic> json) {
    return Navigation(
      url: json['url'],
      label: json['label'],
    );
  }
}
