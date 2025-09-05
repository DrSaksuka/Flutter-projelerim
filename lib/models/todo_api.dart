// API'den gelen todo verisi için model
class TodoApi {
  final int userId;
  final int id;
  final String title;
  final bool completed;

  TodoApi({
    required this.userId,
    required this.id,
    required this.title,
    required this.completed,
  });

  // JSON'dan TodoApi objesi oluştur
  factory TodoApi.fromJson(Map<String, dynamic> json) {
    return TodoApi(
      userId: json['userId'] ?? 0,
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      completed: json['completed'] ?? false,
    );
  }

  // TodoApi'yi Note objesine çevir
  // Bu sayede mevcut sistemimizle uyumlu olur
  toNote() {
    return {
      'id': id.toString(),
      'title': title.length > 50 ? title.substring(0, 50) + '...' : title,
      'content': 'API\'den alınan görev: $title\n\nKullanici ID: $userId',
      'createdAt': DateTime.now().toIso8601String(),
      'reminderDate': null,
      'isCompleted': completed,
    };
  }
}
