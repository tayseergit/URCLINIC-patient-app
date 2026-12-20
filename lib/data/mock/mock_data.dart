// Mock data copied verbatim from the demo (docs/demo). Do not "improve" it:
// the client reviews the app against the demo.

import '../models/app_notification.dart';
import '../models/appointment.dart';
import '../models/clinic.dart';
import '../models/doctor.dart';
import '../models/home_feed.dart';
import '../models/insurance_company.dart';
import '../models/offer.dart';
import '../models/patient.dart';

abstract final class MockData {
  /// The demo's "now": Friday 4 Dec 2026 (emergency booking #3057 is today).
  static final today = DateTime(2026, 12, 4);

  // ---------------------------------------------------------------- user
  static final user = UserProfile(
    firstName: 'مريم',
    secondName: 'محمد',
    lastName: 'تجريبي',
    email: 'maryam@example.com',
    phone: '5555 0123',
    birthDate: DateTime(1994, 1, 22),
    gender: Gender.female,
    unreadNotifications: 2,
  );

  static final dependants = [
    Dependant(
      id: 'dep1',
      firstName: 'مريض',
      secondName: 'تابع',
      lastName: 'تجريبي ١',
      relationship: Relationship.child,
      birthDate: DateTime(2018, 3, 14),
      gender: Gender.male,
      phone: '5555 0456',
      files: const ['blood-test.pdf', 'xray-2026.jpg'],
    ),
    const Dependant(
      id: 'dep2',
      firstName: 'مريض',
      secondName: 'تابع',
      lastName: 'تجريبي ٢',
      relationship: Relationship.parent,
      gender: Gender.female,
    ),
  ];

  static const medical = MedicalProfile(
    questions: {'هل لديك مرض الضغط؟': null, 'هل أنت مريض سكر؟': null},
  );

  /// H5-Files: files attached from X2-FilesPicker.
  static const patientFiles = ['blood-test.pdf', 'xray-2026.jpg'];

  /// I6 content page (placeholder text from the demo): heading → paragraphs.
  static const _lorem =
      'نص تجريبي مكان النص النهائي. هذي الفقرة توضح شكل الصفحة لما يكون فيها '
      'كلام طويل، وطول السطر والمسافات بين الفقرات والعناوين.';
  static const contentSections = <(String, List<String>)>[
    ('البيانات اللي نجمعها', [_lorem, _lorem]),
    ('كيف نستخدم البيانات', [_lorem, _lorem]),
    ('مشاركة البيانات مع العيادات', [_lorem]),
    ('حذف الحساب والبيانات', [_lorem, _lorem]),
    ('التواصل معنا', [_lorem]),
  ];

  /// I4: "حسابك بينحذف بعد ٢٤ يوم"
  static const deletionDaysLeft = 24;

  // ------------------------------------------------------------- clinics
  static const _fullHours = '٩:٠٠ صباحاً – ١:٠٠ مساءً';
  static const _eveningHours = '٤:٠٠ مساءً – ٩:٠٠ مساءً';

  static const clinic1 = Clinic(
    id: 'c1',
    name: 'عيادة تجريبية ١',
    branch: 'فرع السالمية',
    area: 'السالمية',
    offerLine: 'خصم ٢٠٪ على تنظيف الأسنان',
    emergency: true,
    insuranceIds: [1, 2, 3],
    photoCount: 4,
    address: 'السالمية، شارع تجريبي ١، قطعة ٣، مبنى ١٢، الدور الثاني',
    departments: [
      Department(
        name: 'تقويم الأسنان',
        services: ['تقويم معدني', 'تقويم شفاف', 'مثبّت أسنان'],
      ),
      Department(
        name: 'تجميل الأسنان',
        services: [
          'تبييض الأسنان',
          'عدسات تجميلية',
          'حشوة تجميلية',
          'تركيب تاج',
        ],
      ),
      Department(name: 'علاج العصب', services: ['علاج عصب', 'إعادة علاج عصب']),
      Department(
        name: 'طب أسنان الأطفال',
        services: ['حشوات الأطفال', 'تنظيف وفلورايد'],
      ),
    ],
    workingHours: [
      WorkingDay(day: 'السبت', periods: [_fullHours, _eveningHours]),
      WorkingDay(day: 'الأحد', periods: [_fullHours, _eveningHours]),
      WorkingDay(day: 'الاثنين', periods: [_fullHours, _eveningHours]),
      WorkingDay(day: 'الثلاثاء', periods: [_fullHours, _eveningHours]),
      WorkingDay(day: 'الأربعاء', periods: [_fullHours, _eveningHours]),
      WorkingDay(day: 'الخميس', periods: ['١٠:٠٠ صباحاً – ٤:٠٠ مساءً']),
      WorkingDay(day: 'الجمعة'),
    ],
    mapX: 236 / 390,
    mapY: 300 / 844,
  );

  static const clinic2 = Clinic(
    id: 'c2',
    name: 'عيادة تجريبية ٢',
    branch: 'فرع حولي',
    area: 'حولي',
    offerLine: 'خصم ١٥٪ على جلسة تبييض للمرضى الجدد',
    insuranceIds: [1],
    mapX: 108 / 390,
    mapY: 410 / 844,
  );

  static const clinic3 = Clinic(
    id: 'c3',
    name: 'عيادة تجريبية ٣',
    branch: 'فرع الجابرية',
    area: 'الجابرية',
    emergency: true,
    mapX: 206 / 390,
    mapY: 580 / 844,
  );

  static const clinic4 = Clinic(
    id: 'c4',
    name: 'عيادة تجريبية ٤',
    branch: 'فرع الفروانية',
    area: 'الفروانية',
    mapX: 98 / 390,
    mapY: 700 / 844,
  );

  static const clinic5 = Clinic(
    id: 'c5',
    name: 'عيادة تجريبية ٥',
    branch: 'فرع الجهراء',
    area: 'الجهراء',
    offerLine: 'خصم ٢٥٪ على تقويم شفاف',
    emergency: true,
  );

  static const clinic6 = Clinic(id: 'c6', name: 'عيادة تجريبية ٦');

  /// C3 map: user location pin.
  static const mapMeX = 176 / 390;
  static const mapMeY = 452 / 844;

  /// B1 "العيادات" list.
  static const clinics = [clinic1, clinic2, clinic3, clinic4, clinic5];

  /// B1 "الأكثر بحثاً".
  static const mostSearched = [
    clinic1,
    clinic2,
    clinic3,
    clinic4,
    clinic5,
    clinic6,
  ];

  /// GET /insurance-companies in the demo: the clinic page lists the ones its
  /// `insuranceIds` point to.
  static const insuranceCompanies = [
    InsuranceCompany(id: 1, name: 'شركة تأمين تجريبية ١'),
    InsuranceCompany(id: 2, name: 'شركة تأمين تجريبية ٢'),
    InsuranceCompany(id: 3, name: 'شركة تأمين تجريبية ٣'),
    InsuranceCompany(id: 4, name: 'شركة تأمين تجريبية ٤'),
    InsuranceCompany(id: 5, name: 'شركة تأمين تجريبية ٥'),
  ];

  /// B5 offers filter "التخصصات".
  static const offerSpecialties = [
    'تقويم الأسنان',
    'تجميل الأسنان',
    'علاج العصب',
    'طب أسنان الأطفال',
  ];

  /// C3 map branches.
  static const mapBranches = [clinic1, clinic2, clinic3, clinic4];

  // -------------------------------------------------------------- offers
  static final _o20 = Offer(
    id: 'o1',
    percent: 20,
    title: 'تنظيف الأسنان',
    clinicId: 'c1',
    clinicLabel: clinic1.label,
    startDate: DateTime(2026, 12, 1),
    endDate: DateTime(2026, 12, 10),
  );

  /// B1 offers strip.
  static final homeOffers = [
    _o20,
    Offer(
      id: 'o2',
      percent: 15,
      title: 'تبييض الأسنان',
      specialty: 'تجميل الأسنان',
      clinicId: 'c2',
      clinicLabel: clinic2.label,
      endDate: DateTime(2026, 12, 18),
    ),
    Offer(
      id: 'o3',
      percent: 25,
      title: 'تقويم شفاف',
      specialty: 'تقويم الأسنان',
      clinicId: 'c5',
      clinicLabel: clinic5.label,
      endDate: DateTime(2026, 12, 24),
    ),
  ];

  /// B4 "كل العروض" (ترتيب: ينتهي قريب).
  static final allOffers = [
    ...homeOffers,
    Offer(
      id: 'o4',
      percent: 10,
      title: 'حشوة تجميلية',
      specialty: 'تجميل الأسنان',
      clinicId: 'c1',
      clinicLabel: 'عيادة تجريبية ١ – فرع الفروانية',
      endDate: DateTime(2026, 12, 31),
    ),
    Offer(
      id: 'o5',
      percent: 30,
      title: 'جلسة تنظيف وفحص للمرضى الجدد',
      clinicId: 'c3',
      clinicLabel: clinic3.label,
      endDate: DateTime(2027, 1, 15),
    ),
  ];

  static final _crown = Offer(
    id: 'o6',
    percent: 15,
    title: 'تركيب تاج',
    specialty: 'تجميل الأسنان',
    clinicId: 'c1',
    clinicLabel: clinic1.label,
    startDate: DateTime(2026, 12, 1),
    endDate: DateTime(2027, 1, 20),
  );

  /// B4-Offers-FromClinic (filter: عيادة تجريبية ١).
  static final clinicOffers = [_o20, allOffers[3], _crown];

  /// D1 offers of the open branch ("عرض الكل (٤)").
  static final branchOffers = [
    _o20,
    _crown,
    Offer(
      id: 'o7',
      percent: 10,
      title: 'جلسة تنظيف وفحص للمرضى الجدد',
      clinicId: 'c1',
      clinicLabel: clinic1.label,
      startDate: DateTime(2026, 12, 4),
      endDate: DateTime(2026, 12, 31),
    ),
  ];
  static const branchOffersTotal = 4;

  // ------------------------------------------------------------- doctors
  static const doctor1 = Doctor(
    id: 'd1',
    name: 'د. طبيب تجريبي ١',
    title: 'أخصائي تقويم الأسنان',
    specialty: 'تقويم الأسنان',
    services: ['تقويم معدني', 'تقويم شفاف'],
    about:
        'أعالج مشاكل اصطفاف الأسنان والفكين للكبار والأطفال، وأشرح لكل مريض '
        'خطة العلاج ومدتها قبل البداية.',
    qualifications: [
      'بكالوريوس طب وجراحة الفم والأسنان',
      'ماجستير تقويم الأسنان',
    ],
    hasInstagram: true,
  );

  /// E1 for department "تقويم الأسنان".
  static const doctors = [
    doctor1,
    Doctor(
      id: 'd2',
      name: 'د. طبيبة تجريبية ٢',
      title: 'استشارية تقويم الأسنان',
      specialty: 'تقويم الأسنان',
      services: ['تقويم معدني', 'تقويم شفاف', 'مثبّت أسنان'],
    ),
    Doctor(
      id: 'd3',
      name: 'د. طبيب تجريبي ٣',
      title: 'طبيب أسنان عام',
      specialty: 'تقويم الأسنان',
      services: ['مثبّت أسنان'],
    ),
  ];

  // ------------------------------------------------------------- booking
  /// E3 day strip: الجمعة ٤ ... الخميس ١٠ ديسمبر.
  static final bookingDays = [
    for (var d = 4; d <= 10; d++) DateTime(2026, 12, d),
  ];

  /// E3 selected day in the demo.
  static final bookingSelectedDay = DateTime(2026, 12, 6);

  static TimeSlot _slot(int h, int m, {bool booked = false}) =>
      TimeSlot(DateTime(2026, 12, 6, h, m), booked: booked);

  static final morningSlots = [
    _slot(9, 0),
    _slot(9, 20, booked: true),
    _slot(9, 45),
    _slot(10, 10),
    _slot(10, 30, booked: true),
    _slot(11, 0),
    _slot(11, 40),
  ];

  static final eveningSlots = [
    _slot(16, 0),
    _slot(16, 30),
    _slot(17, 0, booked: true),
    _slot(17, 30),
    _slot(18, 0),
    _slot(18, 40, booked: true),
    _slot(19, 10),
    _slot(19, 45),
    _slot(20, 30),
  ];

  /// E3-Time example text (demo shows it typed in).
  static const sampleMedicalHistory =
      'عندي حساسية من البنسلين، وأخذت مسكّن قبل يومين بسبب ألم في الضرس.';
  static const sampleReportFile = 'xray-report.pdf';
  static const medicalHistoryMax = 250;

  // -------------------------------------------------------- appointments
  static final _c1 = clinic1.label;

  static final upcoming = [
    Appointment(
      number: 3057,
      isEmergency: true,
      dateTime: DateTime(2026, 12, 4, 20, 15),
      clinicLabel: _c1,
      area: 'السالمية',
      status: AppointmentStatus.goToClinic,
    ),
    Appointment(
      number: 1248,
      dateTime: DateTime(2026, 12, 6, 17, 30),
      clinicLabel: _c1,
      doctorName: doctor1.name,
      specialty: 'تقويم الأسنان',
      area: 'السالمية',
      status: AppointmentStatus.confirmed,
    ),
    Appointment(
      number: 1252,
      dateTime: DateTime(2026, 12, 8, 10, 30),
      clinicLabel: _c1,
      doctorName: doctor1.name,
      specialty: 'تقويم الأسنان',
      dependantName: 'مريض تابع تجريبي ١',
      status: AppointmentStatus.confirmed,
    ),
  ];

  static final completed = [
    Appointment(
      number: 1170,
      dateTime: DateTime(2026, 12, 3, 19, 10),
      clinicLabel: _c1,
      doctorName: doctor1.name,
      status: AppointmentStatus.completed,
    ),
    Appointment(
      number: 2984,
      isEmergency: true,
      dateTime: DateTime(2026, 11, 30, 23, 20),
      clinicLabel: _c1,
      status: AppointmentStatus.arrived,
    ),
    Appointment(
      number: 1142,
      dateTime: DateTime(2026, 11, 22, 18, 0),
      clinicLabel: _c1,
      doctorName: doctor1.name,
      status: AppointmentStatus.attended,
    ),
    Appointment(
      number: 1120,
      dateTime: DateTime(2026, 11, 17, 10, 10),
      clinicLabel: _c1,
      doctorName: doctor1.name,
      dependantName: 'مريض تابع تجريبي ١',
      status: AppointmentStatus.noShow,
    ),
    Appointment(
      number: 2901,
      isEmergency: true,
      dateTime: DateTime(2026, 10, 31, 2, 5),
      clinicLabel: _c1,
      status: AppointmentStatus.notArrived,
    ),
  ];

  static final cancelled = [
    Appointment(
      number: 1240,
      dateTime: DateTime(2026, 12, 7, 9, 45),
      clinicLabel: _c1,
      doctorName: doctor1.name,
      status: AppointmentStatus.cancelled,
      cancelledBy: CancelledBy.clinic,
      cancelReason: 'الطبيب ما راح يكون موجود بهاليوم، تقدر تحجز يوم ثاني.',
    ),
    Appointment(
      number: 1215,
      dateTime: DateTime(2026, 12, 2, 16, 30),
      clinicLabel: _c1,
      doctorName: doctor1.name,
      specialty: 'تقويم الأسنان',
      status: AppointmentStatus.cancelled,
      cancelledBy: CancelledBy.you,
    ),
    Appointment(
      number: 1198,
      dateTime: DateTime(2026, 10, 15, 18, 0),
      clinicLabel: _c1,
      doctorName: doctor1.name,
      status: AppointmentStatus.cancelled,
      cancelledBy: CancelledBy.accountDeletion,
    ),
  ];

  // -------------------------------------------------------- notifications
  static final notifications = [
    AppNotification(
      id: 1,
      type: NotificationType.clinicCancelled,
      title: 'تم إلغاء الموعد',
      body:
          'موعدك رقم ١٢٤٠ يوم الاثنين ٧ ديسمبر الساعة ٩:٤٥ صباحاً في عيادة '
          'تجريبية ١ – فرع السالمية تم إلغاؤه. السبب: الطبيب ما راح يكون موجود '
          'بهاليوم، تقدر تحجز يوم ثاني.',
      createdAt: _ago(minutes: 3),
      appointmentNumber: 1240,
    ),
    AppNotification(
      id: 2,
      type: NotificationType.bookingConfirmed,
      title: 'تم تأكيد حجزك',
      body:
          'موعدك رقم ١٢٤٨ يوم الأحد ٦ ديسمبر الساعة ٥:٣٠ مساءً في عيادة '
          'تجريبية ١ – فرع السالمية',
      createdAt: _ago(hours: 2),
      appointmentNumber: 1248,
      deepLink: '/appointment?number=1248',
    ),
    AppNotification(
      id: 3,
      type: NotificationType.reminder2h,
      title: 'موعدك بعد ساعتين',
      body:
          'مرحبا مريم، موعدك اليوم الخميس ٣ ديسمبر الساعة ٧:١٠ مساءً مع د. '
          'طبيب تجريبي ١ في عيادة تجريبية ١ – فرع السالمية.',
      createdAt: _ago(days: 1),
      read: true,
      appointmentNumber: 1170,
      deepLink: '/appointment?number=1248',
    ),
    AppNotification(
      id: 4,
      type: NotificationType.reminder24h,
      title: 'تذكير بموعدك',
      body:
          'مرحبا مريم، موعدك غداً الخميس ٣ ديسمبر الساعة ٧:١٠ مساءً مع د. '
          'طبيب تجريبي ١ في عيادة تجريبية ١ – فرع السالمية.',
      createdAt: _ago(days: 2),
      read: true,
      appointmentNumber: 1170,
      deepLink: '/appointment?number=1248',
    ),
    AppNotification(
      id: 5,
      type: NotificationType.admin,
      title: 'عنوان تجريبي من الإدارة',
      body: 'نص تجريبي تكتبه الإدارة للعروض والأخبار.',
      createdAt: _ago(days: 3),
      read: true,
      deepLink: '/home',
    ),
    AppNotification(
      id: 6,
      type: NotificationType.cancelled,
      title: 'تم إلغاء الموعد',
      body: 'موعدك رقم ١٢١٥ يوم الأربعاء ٢ ديسمبر الساعة ٤:٣٠ مساءً تم إلغاؤه.',
      createdAt: _ago(days: 4),
      read: true,
      appointmentNumber: 1215,
      deepLink: '/appointment?number=1215',
    ),
    AppNotification(
      id: 7,
      type: NotificationType.cancelled,
      title: 'تم إلغاء الموعد',
      body: 'موعدك رقم ١١٩٨ يوم الخميس ١٥ أكتوبر الساعة ٦:٠٠ مساءً تم إلغاؤه.',
      createdAt: _ago(days: 50),
      read: true,
      appointmentNumber: 1198,
      deepLink: '/account/pending-deletion',
    ),
  ];

  static DateTime _ago({int days = 0, int hours = 0, int minutes = 0}) =>
      DateTime.now().subtract(
        Duration(days: days, hours: hours, minutes: minutes),
      );

  // ---------------------------------------------------------------- home
  static final homeFeed = HomeFeed(
    greeting: 'مساء الخير',
    firstName: user.firstName,
    hasUnreadNotifications: true,
    nextAppointment: upcoming[1],
    banners: [
      HomeBanner(
        clinicId: 'c2',
        clinicLabel: clinic2.label,
        text: 'احجز موعدك من التطبيق',
      ),
      HomeBanner(clinicId: 'c3', clinicLabel: clinic3.label),
    ],
    offers: homeOffers,
    mostSearched: mostSearched,
    clinics: clinics,
  );

  // -------------------------------------------------------------- search
  /// C1-AllTypes for the query "أسنان".
  static const searchQuery = 'أسنان';
  static const searchResults = [
    SearchResult(
      type: SearchResultType.doctor,
      title: 'د. طبيب تجريبي ١',
      targetId: 'd1',
    ),
    SearchResult(
      type: SearchResultType.doctor,
      title: 'د. طبيبة تجريبية ٢',
      targetId: 'd2',
    ),
    SearchResult(
      type: SearchResultType.clinic,
      title: 'مركز أسنان تجريبي – فرع شرق',
      targetId: 'c1',
    ),
    SearchResult(type: SearchResultType.specialty, title: 'طب الأسنان العام'),
    SearchResult(type: SearchResultType.specialty, title: 'طب أسنان الأطفال'),
    SearchResult(
      type: SearchResultType.service,
      title: 'تنظيف الأسنان',
      subtitle: 'التخصص: طب الأسنان العام',
    ),
  ];

  /// C1-Chips: results after "تقويم الأسنان" + insurer + "طبيبة".
  static const filteredSearchResults = [
    SearchResult(
      type: SearchResultType.doctor,
      title: 'د. طبيبة تجريبية ٢',
      targetId: 'd2',
    ),
    SearchResult(
      type: SearchResultType.doctor,
      title: 'د. طبيبة تجريبية ٤',
      targetId: 'd4',
    ),
  ];

  /// C2 filter option lists.
  static const searchFilterOptions = SearchFilterOptions(
    specialties: [
      'تقويم الأسنان',
      'تجميل الأسنان',
      'علاج العصب',
      'طب أسنان الأطفال',
      'طب الأسنان العام',
    ],
    clinics: [
      'عيادة تجريبية ١ – فرع السالمية',
      'عيادة تجريبية ٢ – فرع حولي',
      'عيادة تجريبية ٣ – فرع الجابرية',
      'عيادة تجريبية ٤ – فرع الفروانية',
      'عيادة تجريبية ٥ – فرع الجهراء',
      'عيادة تجريبية ٦',
    ],
    services: [
      'تقويم شفاف',
      'تقويم معدني',
      'تركيب تقويم ثابت',
      'تنظيف الأسنان',
      'تبييض الأسنان',
    ],
    insurers: [
      'شركة تأمين تجريبية ١',
      'شركة تأمين تجريبية ٢',
      'شركة تأمين تجريبية ٣',
      'شركة تأمين تجريبية ٤',
      'شركة تأمين تجريبية ٥',
    ],
  );
}
