import 'dart:async';
import 'package:flutter/material.dart';
import '../models/reminder.dart';
import '../services/notification_service.dart';

class ReminderProvider extends ChangeNotifier {
  final List<Reminder> _reminders = [];
  final NotificationService _notificationService = NotificationService();
  Timer? _timer;

  Function(Reminder)? onInAppNotification;

  ReminderProvider() {
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final now = DateTime.now();
      bool shouldNotify = false;

      for (var reminder in _reminders) {
        if (!reminder.isTriggered && now.isAfter(reminder.dateTime)) {
          reminder.isTriggered = true;
          shouldNotify = true;
          onInAppNotification?.call(reminder);
        }
      }

      if (shouldNotify) {
        notifyListeners();
      }
    });
  }

  List<Reminder> get reminders {
    _reminders.sort((a, b) => a.dateTime.compareTo(b.dateTime));
    return _reminders;
  }

  Future<void> addReminder(String title, String description, DateTime dateTime) async {
    final int id = DateTime.now().millisecondsSinceEpoch.remainder(100000);

    final newReminder = Reminder(
      id: id,
      title: title,
      description: description,
      dateTime: dateTime,
      isTriggered: dateTime.isBefore(DateTime.now()),
    );

    _reminders.add(newReminder);

    await _notificationService.scheduleNotification(
      id: id,
      title: title,
      body: description,
      scheduledTime: dateTime,
    );

    notifyListeners();
  }

  Future<void> deleteReminder(int id) async {
    _reminders.removeWhere((reminder) => reminder.id == id);
    await _notificationService.cancelNotification(id);
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}