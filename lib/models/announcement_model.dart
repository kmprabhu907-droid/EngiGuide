class AnnouncementModel {
  final String id;
  final String title;
  final String content;
  final String category;
  final DateTime date;
  final bool isImportant;

  AnnouncementModel({
    required this.id,
    required this.title,
    required this.content,
    required this.category,
    required this.date,
    this.isImportant = false,
  });
}
