import 'package:get/get.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import '../models/note.dart';
import '../models/todo_api.dart';
import '../services/api_service.dart';
import '../main.dart';

class NotesController extends GetxController {
  // Observable liste - notlar burada saklanır
  var notes = <Note>[].obs;

  // Filtreleme ve arama için
  var searchQuery = ''.obs;
  var showCompleted = true.obs;
  // API loading durumu
  var isLoadingFromApi = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadSampleNotes(); // Örnek notlar yükle
  }

  // Örnek notlar yükle
  void loadSampleNotes() {
    notes.addAll([
      Note(
        id: '1',
        title: 'Ornek Not 1',
        content:
            'Bu ilk ornek notunuz. Buradan not ekleme, silme ve duzenleme yapabilirsiniz.',
        createdAt: DateTime.now(),
      ),
      Note(
        id: '2',
        title: 'hatırlatıcı Not',
        content: 'Bu not icin bir hatırlatıcı ekleyebilirsiniz.',
        createdAt: DateTime.now().subtract(Duration(hours: 1)),
        reminderDate: DateTime.now().add(Duration(minutes: 30)),
      ),
    ]);
  }

  // Filtrelenmiş notları getir
  List<Note> get filteredNotes {
    List<Note> filtered = notes.where((note) {
      bool matchesSearch =
          searchQuery.value.isEmpty ||
          note.title.toLowerCase().contains(searchQuery.value.toLowerCase()) ||
          note.content.toLowerCase().contains(searchQuery.value.toLowerCase());

      bool matchesStatus = showCompleted.value || !note.isCompleted;

      return matchesSearch && matchesStatus;
    }).toList();

    // Son eklenenler önce gelsin
    filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return filtered;
  }

  // Not ekle
  void addNote(String title, String content, {DateTime? reminderDate}) {
    String id = DateTime.now().millisecondsSinceEpoch.toString();

    Note newNote = Note(
      id: id,
      title: title,
      content: content,
      createdAt: DateTime.now(),
      reminderDate: reminderDate,
    );

    notes.add(newNote);

    // Hatırlatıcı varsa bildirim ayarla
    if (reminderDate != null && reminderDate.isAfter(DateTime.now())) {
      scheduleNotification(newNote);
    }

    Get.snackbar(
      'Basarili',
      'Not eklendi!',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  // Not güncelle
  void updateNote(
    String id,
    String title,
    String content, {
    DateTime? reminderDate,
  }) {
    int index = notes.indexWhere((note) => note.id == id);
    if (index != -1) {
      Note updatedNote = notes[index].copyWith(
        title: title,
        content: content,
        reminderDate: reminderDate,
      );

      notes[index] = updatedNote;

      // Eski bildirimi iptal et
      cancelNotification(int.parse(id));

      // Yeni hatırlatıcı varsa bildirim ayarla
      if (reminderDate != null && reminderDate.isAfter(DateTime.now())) {
        scheduleNotification(updatedNote);
      }

      Get.snackbar(
        'Basarili',
        'Not guncellendi!',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  // Not sil
  void deleteNote(String id) {
    // Bildirim iptal et
    cancelNotification(int.parse(id));

    notes.removeWhere((note) => note.id == id);

    Get.snackbar(
      'Basarili',
      'Not silindi!',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  // Notu tamamlandı olarak işaretle
  void toggleNoteCompletion(String id) {
    int index = notes.indexWhere((note) => note.id == id);
    if (index != -1) {
      notes[index] = notes[index].copyWith(
        isCompleted: !notes[index].isCompleted,
      );
    }
  }

  // Arama fonksiyonu
  void searchNotes(String query) {
    searchQuery.value = query;
  }

  // Tamamlanan notları göster/gizle
  void toggleShowCompleted() {
    showCompleted.value = !showCompleted.value;
  }

  // Bildirim zamanla
  Future<void> scheduleNotification(Note note) async {
    if (note.reminderDate == null) return;

    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
          'note_reminders',
          'Not hatırlatıcılar',
          channelDescription: 'Not hatırlatıcı bildirimleri',
          importance: Importance.max,
          priority: Priority.high,
        );

    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
    );

    await flutterLocalNotificationsPlugin.zonedSchedule(
      int.parse(note.id),
      'Not hatırlatıcısi',
      '${note.title}: ${note.content}',
      tz.TZDateTime.from(note.reminderDate!, tz.local),
      platformChannelSpecifics,
      androidAllowWhileIdle: true,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  // Bildirimi iptal et
  Future<void> cancelNotification(int id) async {
    await flutterLocalNotificationsPlugin.cancel(id);
  }

  // API'den notlar yükle
  Future<void> loadNotesFromApi() async {
    isLoadingFromApi.value = true;

    try {
      // Önce bağlantıyı test et
      bool isConnected = await ApiService.testConnection();
      if (!isConnected) {
        Get.snackbar(
          'Bağlantı Hatası',
          'İnternet bağlantınızı kontrol edin',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      List<TodoApi> apiTodos = await ApiService.fetchTodos();

      if (apiTodos.isNotEmpty) {
        // API verilerini Note formatına çevir
        for (TodoApi apiTodo in apiTodos) {
          Map<String, dynamic> noteJson = apiTodo.toNote();
          Note newNote = Note.fromJson(noteJson);

          // Aynı ID'li not varsa ekleme
          bool exists = notes.any((note) => note.id == newNote.id);
          if (!exists) {
            notes.add(newNote);
          }
        }

        Get.snackbar(
          'Başarılı',
          '${apiTodos.length} adet not API\'den yüklendi!',
          snackPosition: SnackPosition.BOTTOM,
        );
      } else {
        Get.snackbar(
          'Uyarı',
          'API\'den veri alınamadı',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      print('API yükleme hatası: $e');
      Get.snackbar(
        'Hata',
        'API verisi yüklenirken hata oluştu',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoadingFromApi.value = false;
    }
  }

  // Belirli kullanıcının notlarını yükle
  Future<void> loadUserNotes(int userId) async {
    isLoadingFromApi.value = true;

    try {
      List<TodoApi> userTodos = await ApiService.fetchUserTodos(userId);

      if (userTodos.isNotEmpty) {
        for (TodoApi apiTodo in userTodos) {
          Map<String, dynamic> noteJson = apiTodo.toNote();
          Note newNote = Note.fromJson(noteJson);

          bool exists = notes.any((note) => note.id == newNote.id);
          if (!exists) {
            notes.add(newNote);
          }
        }

        Get.snackbar(
          'Başarılı',
          'Kullanıcı $userId\'in ${userTodos.length} notu yüklendi!',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Hata',
        'Kullanıcı notları yüklenemedi',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoadingFromApi.value = false;
    }
  }

  // Tüm bildirimleri iptal et
  Future<void> cancelAllNotifications() async {
    await flutterLocalNotificationsPlugin.cancelAll();
  }
}
