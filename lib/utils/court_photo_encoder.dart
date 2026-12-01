import 'dart:typed_data';

import 'package:image/image.dart' as img;

import '../constants/app_constants.dart';

/// Mengecilkan hasil crop lalu menyimpannya sebagai JPEG.
/// Fungsi top-level agar bisa dijalankan lewat compute().
Uint8List encodeCourtPhoto(Uint8List bytes) {
  final decoded = img.decodeImage(bytes);
  if (decoded == null) {
    throw const FormatException('Foto tidak dapat dibaca');
  }

  final resized = decoded.width > AppConstants.courtPhotoOutputWidth
      ? img.copyResize(
          decoded,
          width: AppConstants.courtPhotoOutputWidth,
          interpolation: img.Interpolation.average,
        )
      : decoded;

  return img.encodeJpg(resized, quality: 85);
}
