// TODO Implement this library.
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vertical_living/models/notification_model.dart';
import 'package:vertical_living/services/notification/notification_service.dart';
import 'notification_event.dart';
import 'notification_state.dart';

class NotificationBloc extends Bloc<NotificationEvent, NotificationState> {
  NotificationBloc() : super(NotificationInitial()) {
    on<LoadNotifications>(_onLoadNotifications);
    on<DeleteNotification>(_onDeleteNotification);
  }

  void _onLoadNotifications(
    LoadNotifications event,
    Emitter<NotificationState> emit,
  ) async {
    try {
      // Mark as read first
      await NotificationService.markAllAsRead();
      // Fetch notifications and unread count in parallel
      final results = await Future.wait([
        NotificationService.getAllNotifications(),
        NotificationService.getUnreadCount(),
      ]);

      final response = results[0];
      final unreadCountResponse = results[1];

      List<NotificationModel> notifications = [];
      // Check both possible response structures
      if (response.data != null && response.data['notifications'] is List) {
        notifications = (response.data['notifications'] as List)
            .map((i) => NotificationModel.fromJson(i))
            .toList();
      } else if (response.data != null &&
          response.data['data'] is Map &&
          response.data['data']['notifications'] is List) {
        notifications = (response.data['data']['notifications'] as List)
            .map((i) => NotificationModel.fromJson(i))
            .toList();
      }

      int unreadCount = 0;
      // Defensively access the unread count
      if (unreadCountResponse.success &&
          unreadCountResponse.data != null &&
          unreadCountResponse.data['count'] is int) {
        unreadCount = unreadCountResponse.data['count'];
      }

      emit(NotificationLoaded(notifications, unreadCount));
    } catch (e) {
      emit(NotificationError('Failed to load notifications: ${e.toString()}'));
    }
  }

  void _onDeleteNotification(
    DeleteNotification event,
    Emitter<NotificationState> emit,
  ) async {
    try {
      final response = await NotificationService.deleteNotification(
        event.notificationId,
      );
      if (response.success) {
        // Reload notifications after deletion
        add(LoadNotifications());
      } else {
        // Maybe show an error without fully reloading
        emit(NotificationError(response.message));
      }
    } catch (e) {
      emit(NotificationError('Failed to delete notification: ${e.toString()}'));
    }
  }
}
