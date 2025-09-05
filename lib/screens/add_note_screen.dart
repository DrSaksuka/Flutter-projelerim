import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/notes_controller.dart';
import '../models/note.dart';

class AddNoteScreen extends StatefulWidget {
  final Note? noteToEdit;

  AddNoteScreen({this.noteToEdit});

  @override
  _AddNoteScreenState createState() => _AddNoteScreenState();
}

class _AddNoteScreenState extends State<AddNoteScreen> {
  final NotesController notesController = Get.find<NotesController>();
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _titleController;
  late TextEditingController _contentController;
  DateTime? _selectedReminderDate;

  bool get isEditing => widget.noteToEdit != null;

  @override
  void initState() {
    super.initState();

    _titleController = TextEditingController(
      text: isEditing ? widget.noteToEdit!.title : '',
    );
    _contentController = TextEditingController(
      text: isEditing ? widget.noteToEdit!.content : '',
    );
    _selectedReminderDate = isEditing ? widget.noteToEdit!.reminderDate : null;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Not Duzenle' : 'Yeni Not'),
        backgroundColor: const Color.fromARGB(255, 235, 158, 95),
        foregroundColor: Colors.white,
        actions: [IconButton(icon: Icon(Icons.save), onPressed: _saveNote)],
      ),
      body: Form(
        key: _formKey,
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Başlık alanı
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: 'Not Basligi',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  filled: true,
                  fillColor: Colors.grey[50],
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Lutfen bir baslik girin';
                  }
                  return null;
                },
                textCapitalization: TextCapitalization.sentences,
              ),

              SizedBox(height: 16),

              // İçerik alanı
              Expanded(
                child: TextFormField(
                  controller: _contentController,
                  decoration: InputDecoration(
                    labelText: 'Not Icerigi',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    filled: true,
                    fillColor: Colors.grey[50],
                  ),
                  maxLines: null,
                  expands: true,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Lutfen not icerigi girin';
                    }
                    return null;
                  },
                  textCapitalization: TextCapitalization.sentences,
                ),
              ),

              SizedBox(height: 16),

              // Hatırlatıcı bölümü
              Card(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.alarm, color: Colors.orange),
                          SizedBox(width: 8),
                          Text(
                            'hatırlatıcı',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 12),

                      if (_selectedReminderDate != null) ...[
                        Container(
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.orange[50],
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.orange[200]!),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.schedule,
                                size: 20,
                                color: Colors.orange,
                              ),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _formatDateTime(_selectedReminderDate!),
                                  style: TextStyle(color: Colors.orange[800]),
                                ),
                              ),
                              IconButton(
                                icon: Icon(Icons.close, color: Colors.red),
                                onPressed: () {
                                  setState(() {
                                    _selectedReminderDate = null;
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 8),
                      ],

                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _selectDate,
                              icon: Icon(Icons.calendar_today),
                              label: Text('Tarih Sec'),
                            ),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _selectedReminderDate != null
                                  ? _selectTime
                                  : null,
                              icon: Icon(Icons.access_time),
                              label: Text('Saat Sec'),
                            ),
                          ),
                        ],
                      ),

                      if (_selectedReminderDate != null &&
                          _selectedReminderDate!.isBefore(DateTime.now())) ...[
                        SizedBox(height: 8),
                        Container(
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.red[50],
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.warning, size: 16, color: Colors.red),
                              SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  'Secilen tarih gecmiste!',
                                  style: TextStyle(
                                    color: Colors.red[800],
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              SizedBox(height: 16),

              // Kaydet butonu
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _saveNote,
                  icon: Icon(Icons.save),
                  label: Text(isEditing ? 'Guncelle' : 'Kaydet'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedReminderDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(Duration(days: 365)),
    );

    if (picked != null) {
      setState(() {
        if (_selectedReminderDate != null) {
          // Mevcut saati koru
          _selectedReminderDate = DateTime(
            picked.year,
            picked.month,
            picked.day,
            _selectedReminderDate!.hour,
            _selectedReminderDate!.minute,
          );
        } else {
          // Varsayılan saat
          _selectedReminderDate = DateTime(
            picked.year,
            picked.month,
            picked.day,
            DateTime.now().hour,
            DateTime.now().minute,
          );
        }
      });
    }
  }

  Future<void> _selectTime() async {
    if (_selectedReminderDate == null) return;

    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedReminderDate!),
    );

    if (picked != null) {
      setState(() {
        _selectedReminderDate = DateTime(
          _selectedReminderDate!.year,
          _selectedReminderDate!.month,
          _selectedReminderDate!.day,
          picked.hour,
          picked.minute,
        );
      });
    }
  }

  void _saveNote() {
    if (_formKey.currentState!.validate()) {
      if (isEditing) {
        notesController.updateNote(
          widget.noteToEdit!.id,
          _titleController.text.trim(),
          _contentController.text.trim(),
          reminderDate: _selectedReminderDate,
        );
      } else {
        notesController.addNote(
          _titleController.text.trim(),
          _contentController.text.trim(),
          reminderDate: _selectedReminderDate,
        );
      }
      Get.back();
    }
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} '
        '${dateTime.hour.toString().padLeft(2, '0')}:'
        '${dateTime.minute.toString().padLeft(2, '0')}';
  }
}
