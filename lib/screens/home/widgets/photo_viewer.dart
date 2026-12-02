import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

Uint8List? _decodeBase64(String value) {
  try {
    final encoded = value.startsWith('data:image/')
        ? value.substring(value.indexOf(',') + 1)
        : value;
    return base64Decode(encoded);
  } on FormatException {
    return null;
  }
}

class PhotoViewer extends StatelessWidget {
  const PhotoViewer({super.key, required this.photoPath});

  final String? photoPath;

  static Future<void> open(BuildContext context, String? photoPath) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PhotoViewer(photoPath: photoPath),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Foto presensi')),
      body: Center(
        child: _PhotoImage(
          photoPath: photoPath,
          fit: BoxFit.contain,
          interactive: true,
          loading: const Center(child: CircularProgressIndicator()),
          placeholder: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.image_not_supported_outlined, size: 56),
              SizedBox(height: 8),
              Text('Foto tidak tersedia'),
            ],
          ),
        ),
      ),
    );
  }
}

class PhotoThumbnail extends StatelessWidget {
  const PhotoThumbnail({super.key, required this.photoPath});

  final String? photoPath;

  @override
  Widget build(BuildContext context) {
    return _PhotoImage(
      photoPath: photoPath,
      fit: BoxFit.cover,
      interactive: false,
      loading: const Center(
        child: SizedBox.square(
          dimension: 18,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
      placeholder: const Center(
        child: Icon(Icons.image_not_supported_outlined),
      ),
    );
  }
}

class _PhotoImage extends StatelessWidget {
  const _PhotoImage({
    required this.photoPath,
    required this.fit,
    required this.interactive,
    required this.loading,
    required this.placeholder,
  });

  final String? photoPath;
  final BoxFit fit;
  final bool interactive;
  final Widget loading;
  final Widget placeholder;

  Widget _wrap(Widget image) =>
      interactive ? InteractiveViewer(child: image) : image;

  Widget _buildMemoryImage(String value) {
    final bytes = _decodeBase64(value);
    if (bytes == null) return placeholder;
    return _wrap(
      Image.memory(
        bytes,
        fit: fit,
        errorBuilder: (_, _, _) => placeholder,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final value = photoPath;
    if (value == null || value.isEmpty) return placeholder;

    if (kIsWeb || value.startsWith('data:image/')) {
      return _buildMemoryImage(value);
    }

    return FutureBuilder<bool>(
      future: File(value).exists(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return loading;
        }
        if (snapshot.data == true) {
          return _wrap(
            Image.file(
              File(value),
              fit: fit,
              errorBuilder: (_, _, _) => placeholder,
            ),
          );
        }
        return _buildMemoryImage(value);
      },
    );
  }
}
