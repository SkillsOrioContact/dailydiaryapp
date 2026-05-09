import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../models/diary_entry.dart';
import '../providers/diary_provider.dart';

class EditorScreen extends ConsumerStatefulWidget {
  final DiaryEntry? entry;

  EditorScreen({this.entry});

  @override
  _EditorScreenState createState() => _EditorScreenState();
}

class _EditorScreenState extends ConsumerState<EditorScreen> {
  late TextEditingController _titleController;
  late TextEditingController _bodyController;
  late TextEditingController _tagsController;
  String _selectedMood = '😊';

  final List<String> _moods = ['😊', '😂', '😐', '😢', '😡', '😴', '🤯'];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.entry?.title ?? '');
    _bodyController = TextEditingController(text: widget.entry?.body ?? '');
    _tagsController = TextEditingController(text: widget.entry?.tags.join(', ') ?? '');
    _selectedMood = widget.entry?.mood ?? '😊';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  void _saveEntry() {
    if (_titleController.text.isEmpty && _bodyController.text.isEmpty) {
      Navigator.pop(context);
      return;
    }

    final tags = _tagsController.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();

    final newEntry = DiaryEntry(
      id: widget.entry?.id ?? const Uuid().v4(),
      title: _titleController.text,
      body: _bodyController.text,
      date: widget.entry?.date ?? DateTime.now(),
      mood: _selectedMood,
      tags: tags,
    );

    if (widget.entry == null) {
      ref.read(diaryEntriesProvider.notifier).addEntry(newEntry);
    } else {
      ref.read(diaryEntriesProvider.notifier).updateEntry(newEntry);
    }

    Navigator.pop(context);
  }

  void _deleteEntry() {
    if (widget.entry != null) {
      ref.read(diaryEntriesProvider.notifier).deleteEntry(widget.entry!.id);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.entry == null ? 'New Entry' : 'Edit Entry', style: TextStyle(fontWeight: FontWeight.w300)),
        actions: [
          if (widget.entry != null)
            IconButton(
              icon: Icon(Icons.delete_outline, color: Colors.redAccent),
              onPressed: _deleteEntry,
            ),
          IconButton(
            icon: Icon(Icons.check, color: Colors.tealAccent),
            onPressed: _saveEntry,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Mood Selector
            Container(
              height: 60,
              decoration: BoxDecoration(
                color: Color(0xFF2C2C2C),
                borderRadius: BorderRadius.circular(16),
              ),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _moods.length,
                itemBuilder: (context, index) {
                  final mood = _moods[index];
                  final isSelected = mood == _selectedMood;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedMood = mood),
                    child: Container(
                      margin: EdgeInsets.symmetric(horizontal: 12),
                      alignment: Alignment.center,
                      child: Text(
                        mood,
                        style: TextStyle(
                          fontSize: isSelected ? 32 : 24,
                          shadows: isSelected ? [Shadow(color: Colors.tealAccent, blurRadius: 10)] : [],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            SizedBox(height: 16),
            // Title Input
            TextField(
              controller: _titleController,
              style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                hintText: 'Title',
                hintStyle: TextStyle(color: Colors.white30, fontSize: 24),
                border: InputBorder.none,
              ),
            ),
            // Body Input
            Expanded(
              child: TextField(
                controller: _bodyController,
                maxLines: null,
                expands: true,
                style: TextStyle(color: Colors.white, fontSize: 16, height: 1.5),
                decoration: InputDecoration(
                  hintText: 'What happened today?',
                  hintStyle: TextStyle(color: Colors.white30, fontSize: 16),
                  border: InputBorder.none,
                ),
              ),
            ),
            // Tags Input
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Color(0xFF2C2C2C),
                borderRadius: BorderRadius.circular(16),
              ),
              child: TextField(
                controller: _tagsController,
                style: TextStyle(color: Colors.tealAccent, fontSize: 14),
                decoration: InputDecoration(
                  icon: Icon(Icons.tag, color: Colors.tealAccent, size: 18),
                  hintText: 'Tags (comma separated)',
                  hintStyle: TextStyle(color: Colors.white30, fontSize: 14),
                  border: InputBorder.none,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
