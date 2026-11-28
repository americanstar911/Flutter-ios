import 'dart:io';

import 'package:flutter/material.dart';

import '../models/diary_entry.dart';

class DiaryCard extends StatelessWidget {
  final DiaryEntry entry;

  const DiaryCard({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.file(
            File(entry.photoPath),
            width: 56,
            height: 56,
            fit: BoxFit.cover,
          ),
        ),
        title: Text(entry.caption),
        subtitle: Text('${entry.coordinatesText}\n${entry.formattedTime}'),
        isThreeLine: true,
      ),
    );
  }
}
