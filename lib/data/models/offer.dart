import 'package:equatable/equatable.dart';

class Offer extends Equatable {
  const Offer({
    required this.id,
    required this.percent,
    required this.title,
    required this.clinicId,
    required this.clinicLabel,
    required this.endDate,
    this.startDate,
    this.specialty,
  });

  final String id;
  final int percent;

  /// "تنظيف الأسنان"
  final String title;
  final String clinicId;

  /// "عيادة تجريبية ١ – فرع السالمية"
  final String clinicLabel;
  final DateTime? startDate;
  final DateTime endDate;

  /// Department used by the offers filter, e.g. "تقويم الأسنان".
  final String? specialty;

  @override
  List<Object?> get props => [id];
}
