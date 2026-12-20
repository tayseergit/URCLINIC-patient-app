import 'package:equatable/equatable.dart';

class Department extends Equatable {
  const Department({required this.name, required this.services, this.id = ''});

  /// Server id (empty for the mock); the doctors list is filtered by it.
  final String id;
  final String name;
  final List<String> services;

  @override
  List<Object?> get props => [id, name, services];
}

class WorkingDay extends Equatable {
  const WorkingDay({required this.day, this.periods = const []});

  final String day;

  /// e.g. ['٩:٠٠ صباحاً – ١:٠٠ مساءً']. Empty = closed ("مغلق").
  final List<String> periods;

  bool get isClosed => periods.isEmpty;

  @override
  List<Object?> get props => [day, periods];
}

class Clinic extends Equatable {
  const Clinic({
    required this.id,
    required this.name,
    this.branch,
    this.area,
    this.offerLine,
    this.emergency = false,
    this.photoCount = 0,
    this.logoUrl,
    this.photoUrls = const [],
    this.address,
    this.phone,
    this.mapsUrl,
    this.departments = const [],
    this.workingHours = const [],
    this.insuranceIds = const [],
    this.mapX,
    this.mapY,
  });

  final String id;

  /// "عيادة تجريبية ١"
  final String name;

  /// "فرع السالمية"
  final String? branch;

  /// "السالمية"
  final String? area;

  /// Orange line under the clinic in lists, e.g. "خصم ٢٠٪ على تنظيف الأسنان".
  final String? offerLine;
  final bool emergency;

  /// Ids of the insurance companies the branch accepts (names come from
  /// GET /insurance-companies). Empty = no insurance.
  final List<int> insuranceIds;
  bool get acceptsInsurance => insuranceIds.isNotEmpty;
  final int photoCount;

  /// Logo and gallery images (API only; empty = placeholder).
  final String? logoUrl;
  final List<String> photoUrls;
  final String? address;

  /// Branch phone and Google Maps link (API only).
  final String? phone;
  final String? mapsUrl;
  final List<Department> departments;
  final List<WorkingDay> workingHours;

  /// Pin position on the static map image (0..1).
  final double? mapX;
  final double? mapY;

  /// "عيادة تجريبية ١ – فرع السالمية"
  String get label => branch == null ? name : '$name – $branch';

  /// Every shown field: a language switch changes the texts, not the id, and
  /// the screens must redraw.
  @override
  List<Object?> get props => [
    id,
    name,
    branch,
    area,
    offerLine,
    emergency,
    photoCount,
    logoUrl,
    photoUrls,
    address,
    phone,
    mapsUrl,
    departments,
    workingHours,
    insuranceIds,
    mapX,
    mapY,
  ];
}
