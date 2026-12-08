import 'dart:convert';

import 'package:flutter/painting.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/app_constants.dart';

/// Fallback para la referencia web: el navegador no tiene un sistema de
/// archivos accesible como el móvil, así que el contenido del logo se guarda
/// localmente mientras el modelo sigue almacenando solo el nombre.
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

    final String extension = path.extension(picked.name).isEmpty
        ? '.jpg'
        : path.extension(picked.name);
    final String filename = '${const Uuid().v4()}$extension';
    final List<int> bytes = await picked.readAsBytes();
    final SharedPreferences preferences = await SharedPreferences.getInstance();

    await preferences.setString(
      '${AppConstants.webLogoStorageKeyPrefix}$filename',
      base64Encode(bytes),
    );

    return filename;
  }

  Future<void> deleteLogo(String filename) async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    await preferences.remove(
      '${AppConstants.webLogoStorageKeyPrefix}$filename',
    );
  }

  Future<ImageProvider?> resolveLogoImage(String filename) async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    final String? encoded = preferences.getString(
      '${AppConstants.webLogoStorageKeyPrefix}$filename',
    );

    if (encoded == null || encoded.isEmpty) {
      return null;
    }

    try {
      return MemoryImage(base64Decode(encoded));
    } catch (_) {
      return null;
    }
  }
}
