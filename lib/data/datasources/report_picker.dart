import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../models/medical_report.dart';

/// Where the user picks a report from.
enum ReportSource { photos, files, camera }

/// The user refused the camera or photos permission.
class ReportPermissionDenied implements Exception {
  const ReportPermissionDenied();
}

/// Picks a file on the device. A null result means the user cancelled.
abstract interface class ReportPicker {
  /// Throws [ReportPermissionDenied] when the permission was refused.
  Future<PickedReport?> pick(ReportSource source);
}

/// The real pickers: gallery and camera through `image_picker`, files through
/// `file_picker` (limited to the formats the server accepts).
class DeviceReportPicker implements ReportPicker {
  final _images = ImagePicker();

  @override
  Future<PickedReport?> pick(ReportSource source) async {
    try {
      return switch (source) {
        ReportSource.photos => await _fromImage(ImageSource.gallery),
        ReportSource.camera => await _fromImage(ImageSource.camera),
        ReportSource.files => await _fromFile(),
      };
    } on PlatformException catch (e) {
      if (e.code.contains('access_denied')) {
        throw const ReportPermissionDenied();
      }
      rethrow;
    }
  }

  Future<PickedReport?> _fromImage(ImageSource source) async {
    final file = await _images.pickImage(source: source);
    if (file == null) return null;
    return PickedReport(
      name: file.name,
      sizeBytes: await file.length(),
      readBytes: file.readAsBytes,
    );
  }

  Future<PickedReport?> _fromFile() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png'],
    );
    if (file == null) return null;
    return PickedReport(
      name: file.name,
      sizeBytes: await file.length() ?? 0,
      readBytes: file.readAsBytes,
    );
  }
}
