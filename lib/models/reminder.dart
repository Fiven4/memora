class Reminder {
  final int id;
  final String title;
  final String description;
  final DateTime dateTime;
  bool isTriggered;

  Reminder({
    required this.id,
    required this.title,
    required this.description,
    required this.dateTime,
    this.isTriggered = false,
  });
}