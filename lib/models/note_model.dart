
class NoteModel {
  final String id;
  final String title;
  final String description;

  NoteModel({
    required this.id,
    required this.title,
    required this.description,
  });

  factory NoteModel.fromMap(
      String id,
      Map<String, dynamic> data,
      ) {
    return NoteModel(
      id: id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'createdAt': DateTime.now(),
    };
  }
}