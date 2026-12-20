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
  final double percent;

  /// "10" or "12.5": no trailing ".0" on a whole percent.
  String get percentLabel =>
      percent == percent.roundToDouble() ? '${percent.round()}' : '$percent';

  /// "تنظيف الأسنان"
  final String title;
  final String clinicId;

  /// "عيادة تجريبية ١ – فرع السالمية"
  final String clinicLabel;
  final DateTime? startDate;
  final DateTime endDate;

  /// Department used by the offers filter, e.g. "تقويم الأسنان".
  final String? specialty;

  /// Every shown field: a language switch changes the texts, not the id.
  @override
  List<Object?> get props => [
    id,
    percent,
    title,
    clinicId,
    clinicLabel,
    startDate,
    endDate,
    specialty,
  ];
}
