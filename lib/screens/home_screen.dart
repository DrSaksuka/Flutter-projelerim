import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/notes_controller.dart';
import '../models/note.dart';
import 'add_note_screen.dart';

class HomeScreen extends StatelessWidget {
  final NotesController notesController = Get.find<NotesController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Notlarim'),
        backgroundColor: const Color.fromARGB(255, 235, 158, 95),
        foregroundColor: Colors.white,
        actions: [
          Obx(
            () => IconButton(
              icon: Icon(
                notesController.showCompleted.value
                    ? Icons.visibility
                    : Icons.visibility_off,
              ),
              onPressed: () => notesController.toggleShowCompleted(),
              tooltip: 'Tamamlanan notlari goster/gizle',
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Arama bar
          Padding(
            padding: EdgeInsets.all(16.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Not ara...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                filled: true,
                fillColor: Colors.grey[100],
              ),
              onChanged: (value) => notesController.searchNotes(value),
            ),
          ),

          // Not listesi
          Expanded(
            child: Obx(() {
              final filteredNotes = notesController.filteredNotes;

              if (filteredNotes.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.note_add, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text(
                        'Henuz not yok\nIlk notunuzu ekleyin!',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: EdgeInsets.symmetric(horizontal: 16.0),
                itemCount: filteredNotes.length,
                itemBuilder: (context, index) {
                  Note note = filteredNotes[index];
                  return NoteCard(note: note);
                },
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Get.to(() => AddNoteScreen()),
        child: Icon(Icons.add),
        backgroundColor: const Color.fromARGB(255, 235, 158, 95),
        foregroundColor: Colors.white,
      ),
    );
  }
}

class NoteCard extends StatelessWidget {
  final Note note;
  final NotesController notesController = Get.find<NotesController>();

  NoteCard({required this.note});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.only(bottom: 12.0),
      elevation: 2,
      child: ListTile(
        contentPadding: EdgeInsets.all(16.0),
        title: Text(
          note.title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            decoration: note.isCompleted ? TextDecoration.lineThrough : null,
            color: note.isCompleted ? Colors.grey : null,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 8),
            Text(
              note.content,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                decoration: note.isCompleted
                    ? TextDecoration.lineThrough
                    : null,
                color: note.isCompleted ? Colors.grey : null,
              ),
            ),
            SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.schedule, size: 14, color: Colors.grey),
                SizedBox(width: 4),
                Text(
                  _formatDate(note.createdAt),
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                if (note.reminderDate != null) ...[
                  SizedBox(width: 16),
                  Icon(
                    Icons.notification_important,
                    size: 14,
                    color: note.reminderDate!.isAfter(DateTime.now())
                        ? Colors.orange
                        : Colors.grey,
                  ),
                  SizedBox(width: 4),
                  Text(
                    'hatırlatıcı: ${_formatDate(note.reminderDate!)}',
                    style: TextStyle(
                      fontSize: 12,
                      color: note.reminderDate!.isAfter(DateTime.now())
                          ? Colors.orange
                          : Colors.grey,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
        leading: Checkbox(
          value: note.isCompleted,
          onChanged: (value) => notesController.toggleNoteCompletion(note.id),
        ),
        trailing: PopupMenuButton(
          itemBuilder: (context) => [
            PopupMenuItem(
              child: ListTile(
                leading: Icon(Icons.edit),
                title: Text('Duzenle'),
                contentPadding: EdgeInsets.zero,
              ),
              value: 'edit',
            ),
            PopupMenuItem(
              child: ListTile(
                leading: Icon(Icons.delete, color: Colors.red),
                title: Text('Sil', style: TextStyle(color: Colors.red)),
                contentPadding: EdgeInsets.zero,
              ),
              value: 'delete',
            ),
          ],
          onSelected: (value) {
            if (value == 'edit') {
              Get.to(() => AddNoteScreen(noteToEdit: note));
            } else if (value == 'delete') {
              _showDeleteDialog(context, note);
            }
          },
        ),
        onTap: () => _showNoteDetails(context, note),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  void _showNoteDetails(BuildContext context, Note note) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(note.title),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(note.content),
              SizedBox(height: 16),
              Text(
                'Olusturulma: ${_formatDate(note.createdAt)}',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              if (note.reminderDate != null)
                Text(
                  'hatırlatıcı: ${_formatDate(note.reminderDate!)}',
                  style: TextStyle(fontSize: 12, color: Colors.orange),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text('Kapat')),
          TextButton(
            onPressed: () {
              Get.back();
              Get.to(() => AddNoteScreen(noteToEdit: note));
            },
            child: Text('Duzenle'),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, Note note) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Not Sil'),
        content: Text('Bu notu silmek istediginize emin misiniz?'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text('Iptal')),
          TextButton(
            onPressed: () {
              Get.back();
              notesController.deleteNote(note.id);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text('Sil'),
          ),
        ],
      ),
    );
  }
}
