import 'dart:io';

import 'package:flutter/painting.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

/// Guarda los logos como archivos locales. El modelo solo persiste el nombre
/// del archivo, nunca sus bytes.
class LogoStorageService {
  LogoStorageService([ImagePicker? imagePicker])
    : _imagePicker = imagePicker ?? ImagePicker();

  final ImagePicker _imagePicker;

  Future<String?> pickAndSaveLogo() async {
    final XFile? picked = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      imageQuality: 85,
    );

    if (picked == null) {
      return null;
    }

    final Directory directory = await _logosDirectory();
    final String extension = path.extension(picked.path).isEmpty
        ? '.jpg'
        : path.extension(picked.path);
    final String filename = '${const Uuid().v4()}$extension';
    final File destination = File(path.join(directory.path, filename));

    await File(picked.path).copy(destination.path);
    return filename;
  }

  Future<void> deleteLogo(String filename) async {
    final Directory directory = await _logosDirectory();
    final File file = File(path.join(directory.path, filename));

    if (await file.exists()) {
      await file.delete();
    }
  }

  Future<File?> resolveLogoFile(String filename) async {
    final Directory directory = await _logosDirectory();
    final File file = File(path.join(directory.path, filename));

    return await file.exists() ? file : null;
  }

  Future<ImageProvider?> resolveLogoImage(String filename) async {
    final File? file = await resolveLogoFile(filename);
    return file == null ? null : FileImage(file);
  }

  Future<Directory> _logosDirectory() async {
    final Directory documents = await getApplicationDocumentsDirectory();
    final Directory logos = Directory(path.join(documents.path, 'logos'));

    if (!await logos.exists()) {
      await logos.create(recursive: true);
    }

    return logos;
  }
}
