import '../../core/utils/ar_date.dart';
import '../models/clinic.dart';
import '../models/doctor.dart';
import '../models/offer.dart';
import 'server_text.dart';

/// Turns one `Branch` object of the patient API (GET /branches and
/// GET /branches/{id}) into app models, in the language [lang] (`ar`/`en`).
///
/// The server sends every text in both languages, so the same raw branch can
/// be mapped again after a language switch without a new request.
abstract final class BranchMapper {
  /// Active offers of [branch]: not paused and not ended.
  static List<Offer> offers(Map<String, dynamic> branch, String lang) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final clinic = serverText(branch['clinicName'], lang);
    final name = serverText(branch['profile']?['name'], lang);
    final departments = _departments(branch);

    // Service id -> name, from this branch's departments.
    final serviceNames = <int, String>{
      for (final d in departments)
        for (final s in d['services'] as List? ?? const [])
          s['id'] as int: serverText(s['name'], lang),
    };
    final departmentNames = <int, String>{
      for (final d in departments) d['id'] as int: serverText(d['name'], lang),
    };

    final result = <Offer>[];
    for (final o in branch['offers'] as List? ?? const []) {
      final end = DateTime.parse(o['to'] as String);
      // A non-null `paused` is treated as a paused offer.
      if (o['paused'] != null || end.isBefore(today)) continue;

      final services = [
        for (final id in o['serviceIds'] as List? ?? const [])
          if (serviceNames[id]?.isNotEmpty ?? false) serviceNames[id]!,
      ].join(lang == 'ar' ? '، ' : ', ');
      final text = o['text'] as String? ?? '';
      final title = text.isNotEmpty ? text : services;

      result.add(
        Offer(
          id: '${o['id']}',
          percent: (o['discount'] as num).toDouble(),
          title: title.isNotEmpty
              ? title
              : (lang == 'ar' ? 'عرض خاص' : 'Special offer'),
          clinicId: '${branch['id']}',
          clinicLabel: name.isEmpty ? clinic : '$clinic – $name',
          startDate: DateTime.tryParse(o['from'] as String? ?? ''),
          endDate: end,
          specialty: departmentNames[o['specialityId']],
        ),
      );
    }
    return result;
  }

  /// "خصم ٢٠٪ على تنظيف الأسنان" for the first active offer, or null.
  static String? offerLine(List<Offer> offers, String lang) {
    if (offers.isEmpty) return null;
    final o = offers.first;
    final title = o.title;
    return lang == 'ar'
        ? 'خصم ${o.percentLabel}٪${title.isEmpty ? '' : ' على $title'}'
        : '${o.percentLabel}% off${title.isEmpty ? '' : ' on $title'}';
  }

  /// The clinic with everything the list and the clinic page need.
  static Clinic clinic(
    Map<String, dynamic> branch,
    String lang, {
    String baseUrl = '',
  }) {
    final profile = branch['profile'] as Map<String, dynamic>?;
    final name = serverText(profile?['name'], lang);
    final active = offers(branch, lang);

    return Clinic(
      id: '${branch['id']}',
      name: serverText(branch['clinicName'], lang),
      branch: name.isEmpty ? null : name,
      address: _nullIfEmpty(serverText(profile?['address'], lang)),
      phone: _nullIfEmpty(profile?['phone'] as String? ?? ''),
      mapsUrl: _nullIfEmpty(profile?['mapsUrl'] as String? ?? ''),
      offerLine: offerLine(active, lang),
      emergency: branch['emergencyOn'] == true,
      insuranceIds: [
        for (final id in branch['insuranceIds'] as List? ?? const [])
          if (id is int) id,
      ],
      photoCount: (branch['insidePhotos'] as List? ?? const []).length,
      logoUrl: _url(branch['logo'], baseUrl),
      photoUrls: _photoUrls(branch, baseUrl),
      departments: [
        for (final d in _departments(branch))
          Department(
            id: '${d['id']}',
            name: serverText(d['name'], lang),
            services: [
              for (final s in d['services'] as List? ?? const [])
                serverText(s['name'], lang),
            ],
          ),
      ],
      workingHours: _workingHours(profile?['hours'] as List?, lang),
    );
  }

  /// Doctors of the branch; [departmentId] keeps only those working in it.
  static List<Doctor> doctors(
    Map<String, dynamic> branch,
    String lang, {
    String baseUrl = '',
    String? departmentId,
  }) {
    final departments = _departments(branch);
    final departmentNames = {
      for (final d in departments) d['id'] as int: serverText(d['name'], lang),
    };
    final serviceNames = {
      for (final d in departments)
        for (final s in d['services'] as List? ?? const [])
          s['id'] as int: serverText(s['name'], lang),
    };

    return [
      for (final d in branch['doctors'] as List? ?? const [])
        if (departmentId == null ||
            [for (final s in d['specialities'] as List) '$s']
                .contains(departmentId))
          _doctor(
            d as Map<String, dynamic>,
            lang,
            baseUrl,
            departmentNames,
            serviceNames,
          ),
    ];
  }

  static Doctor _doctor(
    Map<String, dynamic> d,
    String lang,
    String baseUrl,
    Map<int, String> departmentNames,
    Map<int, String> serviceNames,
  ) {
    String joined(Iterable<String> items) =>
        items.where((e) => e.isNotEmpty).join(lang == 'ar' ? '، ' : ', ');
    final about = serverText(d['about'], lang);
    return Doctor(
      id: '${d['id']}',
      name: serverText(d['name'], lang),
      title: serverText(d['title'], lang),
      specialty: joined([
        for (final id in d['specialities'] as List? ?? const [])
          departmentNames[id] ?? '',
      ]),
      services: [
        for (final id in d['services'] as List? ?? const [])
          if (serviceNames[id]?.isNotEmpty ?? false) serviceNames[id]!,
      ],
      about: about.isEmpty ? null : about,
      qualifications: [
        for (final c in d['certificates'] as List? ?? const [])
          serverText(c['name'], lang),
      ],
      hasInstagram: (d['instagram'] as String? ?? '').isNotEmpty,
      photoUrl: _url(d['photo'], baseUrl),
      departmentIds: [
        for (final s in d['specialities'] as List? ?? const []) '$s',
      ],
      schedule: _schedule(d),
      gender: switch (d['gender']) {
        'male' => DoctorGender.male,
        'female' => DoctorGender.female,
        _ => null,
      },
    );
  }

  /// `weekly` (7 weekdays from Sunday) and the `leave` exceptions.
  static DoctorSchedule _schedule(Map<String, dynamic> d) {
    final weekly = [
      for (final w in d['weekly'] as List? ?? const [])
        WeekdayTimes(
          enabled: w['enabled'] == true,
          times: [for (final t in w['times'] as List? ?? const []) '$t'],
        ),
    ];
    final leaves = <DateRange>[];
    for (final e in d['exceptions'] as List? ?? const []) {
      final from = DateTime.tryParse('${e['from']}');
      final to = DateTime.tryParse('${e['to']}');
      if (e['kind'] == 'leave' && from != null && to != null) {
        leaves.add(DateRange(from, to));
      }
    }
    return DoctorSchedule(
      weekly: weekly.length == DateTime.daysPerWeek
          ? weekly
          : List.filled(
              DateTime.daysPerWeek,
              const WeekdayTimes(enabled: false),
            ),
      leaves: leaves,
    );
  }

  static List<Map<String, dynamic>> _departments(Map<String, dynamic> branch) =>
      [
        for (final d in branch['profile']?['departments'] as List? ?? const [])
          d as Map<String, dynamic>,
      ];

  /// `hours` has one entry per weekday; each entry lists the open periods
  /// (empty = closed). Index 0 is assumed to be Sunday, and the list is shown
  /// from Saturday like the demo.
  static List<WorkingDay> _workingHours(List? hours, String lang) {
    if (hours == null || hours.length != 7) return const [];
    // 2027-01-03 is a Sunday: gives the weekday name of each index.
    String dayName(int i) =>
        ArDate.weekday(DateTime(2027, 1, 3 + i), lang: lang);

    String clock(String hhmm) {
      final p = hhmm.split(':');
      return ArDate.time(
        DateTime(2027, 1, 1, int.parse(p[0]), int.parse(p[1])),
        lang: lang,
      );
    }

    return [
      for (final i in const [6, 0, 1, 2, 3, 4, 5])
        WorkingDay(
          day: dayName(i),
          periods: [
            for (final p in hours[i] as List? ?? const [])
              '${clock(p['from'] as String)} – ${clock(p['to'] as String)}',
          ],
        ),
    ];
  }

  /// Gallery images: the branch's inside photos, or its cover photo when it
  /// has none.
  static List<String> _photoUrls(Map<String, dynamic> branch, String base) {
    final inside = [
      for (final p in branch['insidePhotos'] as List? ?? const [])
        ?_url(p['url'], base),
    ];
    if (inside.isNotEmpty) return inside;
    final cover = _url(branch['photo'], base);
    return cover == null ? const [] : [cover];
  }

  /// Relative server paths are resolved against the API [base].
  static String? _url(Object? value, String base) {
    if (value is! String || value.isEmpty) return null;
    return base.isEmpty ? value : Uri.parse(base).resolve(value).toString();
  }

  static String? _nullIfEmpty(String v) => v.isEmpty ? null : v;
}
