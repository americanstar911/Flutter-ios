import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'note_item.dart';
import 'storage_keys.dart';

class NotesScreen extends StatefulWidget {
  final SharedPreferences prefs;
  final bool isDark;
  final void Function(bool) onThemeChanged;

  const NotesScreen({
    super.key,
    required this.prefs,
    required this.isDark,
    required this.onThemeChanged,
  });

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController noteController = TextEditingController();

  String userName = 'Guest User';
  List<NoteItem> notes = [];

  @override
  void initState() {
    super.initState();
    loadUserName();
    loadNotes();
  }

  @override
  void dispose() {
    nameController.dispose();
    noteController.dispose();
    super.dispose();
  }

  void loadUserName() {
    userName = widget.prefs.getString(userNameKey) ?? 'Guest User';
    nameController.text = userName;
  }

  // JSON string -> list of NoteItem
  void loadNotes() {
    final String? text = widget.prefs.getString(notesKey);
    if (text == null) return;

    try {
      final List<dynamic> jsonList = jsonDecode(text) as List<dynamic>;
      for (final item in jsonList) {
        notes.add(NoteItem.fromJson(item as Map<String, dynamic>));
      }
    } catch (_) {
      notes = [];
    }
  }

  Future<void> saveName() async {
    final String name = nameController.text.trim();
    if (name.isEmpty) return;

    setState(() {
      userName = name;
    });
    await widget.prefs.setString(userNameKey, name);

    if (!mounted) return;
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Name saved'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  // list of NoteItem -> JSON string -> disk
  Future<void> saveNotes() async {
    final List<Map<String, dynamic>> jsonList = notes
        .map((note) => note.toJson())
        .toList();
    final String text = jsonEncode(jsonList);
    await widget.prefs.setString(notesKey, text);
  }

  String twoDigits(int number) {
    return number.toString().padLeft(2, '0');
  }

  String makeDateText(DateTime date) {
    return '${twoDigits(date.day)}.${twoDigits(date.month)}.${date.year}  '
        '${twoDigits(date.hour)}:${twoDigits(date.minute)}';
  }

  void addNote() {
    final String title = noteController.text.trim();
    if (title.isEmpty) return;

    final DateTime now = DateTime.now();
    final NoteItem note = NoteItem(
      id: now.millisecondsSinceEpoch.toString(),
      title: title,
      dateText: makeDateText(now),
    );

    setState(() {
      notes.insert(0, note);
    });
    noteController.clear();
    saveNotes();
  }

  void toggleNote(NoteItem note, bool? value) {
    setState(() {
      note.isCompleted = value ?? false;
    });
    saveNotes();
  }

  void deleteNote(NoteItem note) {
    setState(() {
      notes.remove(note);
    });
    saveNotes();
  }

  Widget buildNoteTile(NoteItem note) {
    return Card(
      child: ListTile(
        leading: Checkbox(
          value: note.isCompleted,
          onChanged: (value) => toggleNote(note, value),
        ),
        title: Text(
          note.title,
          style: TextStyle(
            decoration: note.isCompleted ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Text(note.dateText),
        trailing: IconButton(
          tooltip: 'Delete',
          icon: const Icon(Icons.delete_outline),
          onPressed: () => deleteNote(note),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Hello, $userName')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SwitchListTile(
                title: const Text('Dark mode'),
                value: widget.isDark,
                onChanged: widget.onThemeChanged,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Username',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(onPressed: saveName, child: const Text('Save')),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: noteController,
                      onSubmitted: (_) => addNote(),
                      decoration: const InputDecoration(
                        labelText: 'New note',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(onPressed: addNote, child: const Text('Add')),
                ],
              ),
              const SizedBox(height: 16),
              if (notes.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: Text('No notes yet')),
                ),
              for (final note in notes) buildNoteTile(note),
            ],
          ),
        ),
      ),
    );
  }
}
