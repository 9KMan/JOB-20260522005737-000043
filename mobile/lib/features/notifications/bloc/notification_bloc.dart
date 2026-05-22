import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../data/notification_repository.dart';

// Events
abstract class NotificationEvent extends Equatable {
  const NotificationEvent();
  @override
  List<Object?> get props => [];
}

class LoadNotificationsEvent extends NotificationEvent {
  final int page;
  final int pageSize;

  const LoadNotificationsEvent({
    this.page = 1,
    this.pageSize = 20,
  });

  @override
  List<Object?> get props => [page, pageSize];
}

class MarkNotificationReadEvent extends NotificationEvent {
  final String notificationId;

  const MarkNotificationReadEvent(this.notificationId);

  @override
  List<Object?> get props => [notificationId];
}

class MarkAllNotificationsReadEvent extends NotificationEvent {
  const MarkAllNotificationsReadEvent();
}

// States
abstract class NotificationState extends Equatable {
  const NotificationState();
  @override
  List<Object?> get props => [];
}

class NotificationInitial extends NotificationState {
  const NotificationInitial();
}

class NotificationLoading extends NotificationState {
  const NotificationLoading();
}

class NotificationsLoaded extends NotificationState {
  final List<NotificationModel> notifications;
  final int totalCount;
  final int unreadCount;
  final int currentPage;
  final bool hasMore;

  const NotificationsLoaded({
    required this.notifications,
    required this.totalCount,
    required this.unreadCount,
    required this.currentPage,
    required this.hasMore,
  });

  @override
  List<Object?> get props => [notifications, totalCount, unreadCount, currentPage, hasMore];
}

class NotificationError extends NotificationState {
  final String message;

  const NotificationError(this.message);

  @override
  List<Object?> get props => [message];
}

// Notification Model
class NotificationModel {
  final String id;
  final String type;
  final String title;
  final String body;
  final Map<String, dynamic>? data;
  final bool isRead;
  final DateTime createdAt;

  NotificationModel({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    this.data,
    required this.isRead,
    required this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] ?? '',
      type: json['type'] ?? '',
      title: json['title'] ?? '',
      body: json['body'] ?? '',
      data: json['data'],
      isRead: json['isRead'] ?? json['is_read'] ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}

// BLoC
class NotificationBloc extends Bloc<NotificationEvent, NotificationState> {
  final NotificationRepository _notificationRepository;

  NotificationBloc({required NotificationRepository notificationRepository})
      : _notificationRepository = notificationRepository,
        super(const NotificationInitial()) {
    on<LoadNotificationsEvent>(_onLoadNotifications);
    on<MarkNotificationReadEvent>(_onMarkNotificationRead);
    on<MarkAllNotificationsReadEvent>(_onMarkAllNotificationsRead);
  }

  Future<void> _onLoadNotifications(
    LoadNotificationsEvent event,
    Emitter<NotificationState> emit,
  ) async {
    if (event.page == 1) {
      emit(const NotificationLoading());
    }

    try {
      final result = await _notificationRepository.getNotifications(
        page: event.page,
        pageSize: event.pageSize,
      );

      if (result.isSuccess && result.notifications != null) {
        final notifications = result.notifications!;
        final unreadCount = notifications.where((n) => !n.isRead).length;

        emit(NotificationsLoaded(
          notifications: notifications,
          totalCount: result.totalCount ?? notifications.length,
          unreadCount: unreadCount,
          currentPage: event.page,
          hasMore: notifications.length >= event.pageSize,
        ));
      } else {
        emit(NotificationError(result.message ?? 'Failed to load notifications'));
      }
    } catch (e) {
      emit(NotificationError(e.toString()));
    }
  }

  Future<void> _onMarkNotificationRead(
    MarkNotificationReadEvent event,
    Emitter<NotificationState> emit,
  ) async {
    try {
      await _notificationRepository.markAsRead(event.notificationId);

      if (state is NotificationsLoaded) {
        final currentState = state as NotificationsLoaded;
        final updatedNotifications = currentState.notifications.map((n) {
          if (n.id == event.notificationId) {
            return NotificationModel(
              id: n.id,
              type: n.type,
              title: n.title,
              body: n.body,
              data: n.data,
              isRead: true,
              createdAt: n.createdAt,
            );
          }
          return n;
        }).toList();

        emit(NotificationsLoaded(
          notifications: updatedNotifications,
          totalCount: currentState.totalCount,
          unreadCount: updatedNotifications.where((n) => !n.isRead).length,
          currentPage: currentState.currentPage,
          hasMore: currentState.hasMore,
        ));
      }
    } catch (_) {}
  }

  Future<void> _onMarkAllNotificationsRead(
    MarkAllNotificationsReadEvent event,
    Emitter<NotificationState> emit,
  ) async {
    try {
      await _notificationRepository.markAllAsRead();

      if (state is NotificationsLoaded) {
        final currentState = state as NotificationsLoaded;
        final updatedNotifications = currentState.notifications.map((n) {
          return NotificationModel(
            id: n.id,
            type: n.type,
            title: n.title,
            body: n.body,
            data: n.data,
            isRead: true,
            createdAt: n.createdAt,
          );
        }).toList();

        emit(NotificationsLoaded(
          notifications: updatedNotifications,
          totalCount: currentState.totalCount,
          unreadCount: 0,
          currentPage: currentState.currentPage,
          hasMore: currentState.hasMore,
        ));
      }
    } catch (_) {}
  }
}