import 'package:equatable/equatable.dart';

/// An insurance company from GET /insurance-companies. A branch lists the
/// ones it accepts by [id] (`Branch.insuranceIds`).
class InsuranceCompany extends Equatable {
  const InsuranceCompany({required this.id, required this.name, this.logoUrl});

  final int id;
  final String name;

  /// Absolute image URL; null = no logo yet.
  final String? logoUrl;

  @override
  List<Object?> get props => [id, name, logoUrl];
}
