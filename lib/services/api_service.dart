import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/todo_api.dart';

class ApiService {
  static const String baseUrl = 'https://jsonplaceholder.typicode.com';

  // Todos API'sinden veri çek
  static Future<List<TodoApi>> fetchTodos() async {
    try {
      print('API\'den veri alınıyor...');

      final response = await http
          .get(
            Uri.parse('$baseUrl/todos'),
            headers: {'Content-Type': 'application/json'},
          )
          .timeout(Duration(seconds: 10)); // 10 saniye timeout

      print('API Yanıt kodu: ${response.statusCode}');

      if (response.statusCode == 200) {
        List<dynamic> jsonData = json.decode(response.body);
        print('${jsonData.length} adet todo alındı');

        // İlk 20 todo'yu al (çok fazla veri gelmesin)
        List<TodoApi> todos = jsonData
            .take(20)
            .map((todo) => TodoApi.fromJson(todo))
            .toList();

        return todos;
      } else {
        print('API Hatası: ${response.statusCode}');
        throw Exception('API\'den veri alınamadı: ${response.statusCode}');
      }
    } catch (e) {
      print('API Hata detayı: $e');

      // Hata durumunda boş liste döndür, uygulama çalışmaya devam etsin
      return [];
    }
  }

  // Belirli bir kullanıcının todos'larını al
  static Future<List<TodoApi>> fetchUserTodos(int userId) async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/todos?userId=$userId'),
            headers: {'Content-Type': 'application/json'},
          )
          .timeout(Duration(seconds: 10));

      if (response.statusCode == 200) {
        List<dynamic> jsonData = json.decode(response.body);
        List<TodoApi> todos = jsonData
            .map((todo) => TodoApi.fromJson(todo))
            .toList();

        return todos;
      } else {
        throw Exception('Kullanıcı todos\'ları alınamadı');
      }
    } catch (e) {
      print('Kullanıcı todos hata: $e');
      return [];
    }
  }

  // API bağlantısını test et
  static Future<bool> testConnection() async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/todos/1'),
            headers: {'Content-Type': 'application/json'},
          )
          .timeout(Duration(seconds: 5));

      return response.statusCode == 200;
    } catch (e) {
      print('Bağlantı testi başarısız: $e');
      return false;
    }
  }
}
