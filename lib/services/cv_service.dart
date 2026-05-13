import 'dart:io';
import 'package:flutter/services.dart' show rootBundle;
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

/// Loads the bundled CV PDF from assets, writes it to a writable temp/downloads
/// directory, and opens it in the device's system PDF viewer.
///
/// Returns true on success; false (with optional [error]) on failure so the
/// caller can show a SnackBar without throwing.
class CvService {
  static const _assetPath = 'assets/Chridon_Panizza_CV.pdf';
  static const _fileName = 'Chridon_Panizza_CV.pdf';

  /// Copies the asset to a writable file and opens it. Falls back gracefully
  /// if the system can't open the PDF.
  static Future<CvOpenResult> openCv() async {
    try {
      final bytes = await rootBundle.load(_assetPath);

      // Prefer Downloads on Android so the user can find it later; fall back
      // to the app's temporary dir on platforms without external storage.
      Directory targetDir;
      if (Platform.isAndroid) {
        targetDir = await getApplicationDocumentsDirectory();
      } else {
        targetDir = await getTemporaryDirectory();
      }

      final file = File('${targetDir.path}/$_fileName');
      await file.writeAsBytes(
        bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
        flush: true,
      );

      final result = await OpenFilex.open(file.path);
      if (result.type == ResultType.done) {
        return CvOpenResult.success(file.path);
      }
      return CvOpenResult.failure('Could not open PDF: ${result.message}');
    } catch (e) {
      return CvOpenResult.failure('Could not open CV: $e');
    }
  }
}

class CvOpenResult {
  final bool ok;
  final String? path;
  final String? error;
  const CvOpenResult._(this.ok, this.path, this.error);
  factory CvOpenResult.success(String path) => CvOpenResult._(true, path, null);
  factory CvOpenResult.failure(String e) => CvOpenResult._(false, null, e);
}
