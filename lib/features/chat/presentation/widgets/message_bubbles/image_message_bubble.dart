import 'dart:io';
import 'package:flutter/material.dart';
import '../../../domain/entities/chat_message.dart';

class ImageMessageBubble extends StatelessWidget {
  final ChatMessage message;

  const ImageMessageBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final data = message.data;
    final String? path = data?['path'];

    if (path == null) {
      return const Text('Error: No image path');
    }

    return Container(
      width: 240,
      height: 320,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        image: DecorationImage(image: FileImage(File(path)), fit: BoxFit.cover),
      ),
    );
  }
}
