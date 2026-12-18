import 'dart:typed_data';

import 'package:equatable/equatable.dart';

/// A medical report the patient (or a dependant) already uploaded.
class MedicalReport extends Equatable {
  const MedicalReport({required this.id, required this.name});

  final String id;

  /// The file name the report was uploaded with.
  final String name;

  @override
  List<Object?> get props => [id, name];
}

/// Why a picked file cannot be uploaded.
enum ReportIssue { tooLarge, unsupportedType }

/// A file the user just picked, not uploaded yet.
class PickedReport extends Equatable {
  const PickedReport({
    required this.name,
    required this.sizeBytes,
    required this.readBytes,
  });

  /// File name with its extension; it is also the report's name.
  final String name;
  final int sizeBytes;

  /// Reads the content only when it is uploaded (not while it is checked).
  final Future<Uint8List> Function() readBytes;

  /// Largest file the server accepts (10 MiB).
  static const maxBytes = 10 * 1024 * 1024;

  /// The server keeps the name up to 200 characters.
  static const maxNameLength = 200;

  /// Extension → content type of the formats the server accepts.
  static const _types = {
    'pdf': ('application', 'pdf'),
    'jpg': ('image', 'jpeg'),
    'jpeg': ('image', 'jpeg'),
    'png': ('image', 'png'),
  };

  String get extension {
    final dot = name.lastIndexOf('.');
    return dot < 0 ? '' : name.substring(dot + 1).toLowerCase();
  }

  /// `(type, subtype)` of the file, or null for an unsupported format.
  (String, String)? get contentType => _types[extension];

  /// The name sent to the server: shortened to 200 characters, keeping the
  /// extension.
  String get uploadName {
    if (name.length <= maxNameLength) return name;
    final ext = extension.isEmpty ? '' : '.$extension';
    return name.substring(0, maxNameLength - ext.length) + ext;
  }

  /// What is wrong with the file, or null when it can be uploaded.
  ReportIssue? get issue {
    if (contentType == null) return ReportIssue.unsupportedType;
    if (sizeBytes > maxBytes) return ReportIssue.tooLarge;
    return null;
  }

  @override
  List<Object?> get props => [name, sizeBytes];
}
