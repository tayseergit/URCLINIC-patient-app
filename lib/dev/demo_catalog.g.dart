// GENERATED from docs/demo (index.html + demo-links.json). TEMPORARY:
// drives placeholder screens until each real screen is built. Delete at the end.

class DemoLink {
  const DemoLink(this.label, this.target);
  final String label;
  final String target;
}

class DemoScreen {
  const DemoScreen(this.title, this.links, {this.hasTabs = false});
  final String title;
  final List<DemoLink> links;
  final bool hasTabs;
}

const demoCatalog = <String, DemoScreen>{
  'A2-Login': DemoScreen('تسجيل الدخول', [
    DemoLink('هل نسيت كلمة السر؟', 'A7-Email'),
    DemoLink('تسجيل الدخول', 'B1-Home'),
    DemoLink('الدخول بـ Apple', 'A4-Prefilled'),
    DemoLink('إنشاء حساب', 'A3-Empty'),
  ]),
  'A3-Empty': DemoScreen('إنشاء حساب فارغ', [
    DemoLink('الشروط والأحكام', 'I6-ContentPage'),
    DemoLink('إنشاء حساب', 'A5-Waiting'),
    DemoLink('تسجيل الدخول', 'A2-Login'),
  ]),
  'A4-Prefilled': DemoScreen('أكمل بياناتك: الاسم والإيميل من Apple', [
    DemoLink('رجوع', 'A2-Login'),
    DemoLink('الشروط والأحكام', 'I6-ContentPage'),
    DemoLink('إنشاء حساب', 'A5-Waiting'),
  ]),
  'A5-Waiting': DemoScreen('انتظار الرمز مع العداد', [
    DemoLink('رجوع', 'A3-Empty'),
    DemoLink('رمز التحقق', 'A6-Notifications'),
  ]),
  'A6-Notifications': DemoScreen('فعّل الإشعارات', [
    DemoLink('تفعيل الإشعارات', 'B1-Home'),
  ]),
  'A7-Email': DemoScreen('نسيت كلمة السر: إدخال الإيميل', [
    DemoLink('رجوع', 'A2-Login'),
    DemoLink('إرسال', 'A7-Sent'),
  ]),
  'A7-Sent': DemoScreen('تأكيد الإرسال', [
    DemoLink('رجوع', 'A7-Email'),
    DemoLink('تسجيل الدخول', 'A2-Login'),
  ]),
  'B1-Filtered': DemoScreen('بعد الفلتر: «فلتر (٢)» أحمر', [
    DemoLink('الخريطة', 'C3-WithLocation'),
    DemoLink('الإشعارات، يوجد جديد', 'G4-Notifications'),
    DemoLink('', 'C1-BeforeTyping'),
    DemoLink('موعدك الجاي الأحد ٦ ديسمبر ٥:٣٠ مساءً د.…', 'G3-Confirmed'),
    DemoLink('إعلان عيادة تجريبية ٢ – فرع حولي احجز مو…', 'D1-Clinic'),
    DemoLink('عرض الكل', 'B4-Offers'),
    DemoLink('فلتر (٢)', 'B3-Filter-Selected'),
    DemoLink('ترتيب حسب', 'B2-SortMenu'),
  ], hasTabs: true),
  'B1-Home': DemoScreen('الرئيسية كاملة', [
    DemoLink('الخريطة', 'C3-WithLocation'),
    DemoLink('الإشعارات، يوجد جديد', 'G4-Notifications'),
    DemoLink('ابحث عن طبيب، عيادة، أو خدمة', 'C1-BeforeTyping'),
    DemoLink('موعدك الجاي الأحد ٦ ديسمبر ٥:٣٠ مساءً د.…', 'G1-Upcoming'),
    DemoLink('إعلان عيادة تجريبية ٢ – فرع حولي احجز مو…', 'D1-Clinic'),
    DemoLink('عرض الكل', 'B4-Offers'),
    DemoLink('فلتر', 'B3-Filter-Empty'),
    DemoLink('ترتيب حسب', 'B2-SortMenu'),
  ], hasTabs: true),
  'B2-SortMenu': DemoScreen('ترتيب حسب', [
    DemoLink('عيادة تجريبية ١', 'D1-Clinic'),
    DemoLink('فلتر', 'B3-Filter-Empty'),
    DemoLink('من أ إلى ي', 'B1-Home'),
  ], hasTabs: true),
  'B3-Filter-Empty': DemoScreen('فلتر الرئيسية: بدون اختيار', [
    DemoLink('الخريطة', 'C3-WithLocation'),
    DemoLink('الإشعارات، يوجد جديد', 'G4-Notifications'),
    DemoLink('موعدك الجاي الأحد ٦ ديسمبر ٥:٣٠ مساءً د.…', 'G3-Confirmed'),
    DemoLink('إعلان عيادة تجريبية ٢ – فرع حولي احجز مو…', 'D1-Clinic'),
    DemoLink('عرض الكل', 'B4-Offers'),
    DemoLink('ترتيب حسب', 'B2-SortMenu'),
    DemoLink('طوارئ ٢٤/٧ العيادات اللي فيها طوارئ بس', 'B3-Filter-Selected'),
    DemoLink('يقبل التأمين اختار شركة التأمين', 'B3-Filter-InsOpen'),
    DemoLink('عرض النتائج (٥)', 'B1-Filtered'),
    DemoLink('فلتر مسح طوارئ ٢٤/٧ العيادات اللي فيها ط…', 'B1-Home'),
  ], hasTabs: true),
  'B3-Filter-InsOpen': DemoScreen('«يقبل التأمين» مفتوحة', [
    DemoLink('الخريطة', 'C3-WithLocation'),
    DemoLink('الإشعارات، يوجد جديد', 'G4-Notifications'),
    DemoLink('موعدك الجاي الأحد ٦ ديسمبر ٥:٣٠ مساءً د.…', 'G3-Confirmed'),
    DemoLink('إعلان عيادة تجريبية ٢ – فرع حولي احجز مو…', 'D1-Clinic'),
    DemoLink('عرض الكل', 'B4-Offers'),
    DemoLink('فلتر', 'B3-Filter-Empty'),
    DemoLink('ترتيب حسب', 'B2-SortMenu'),
    DemoLink('طوارئ ٢٤/٧ العيادات اللي فيها طوارئ بس', 'B3-Filter-Selected'),
    DemoLink('عرض النتائج (٥)', 'B1-Filtered'),
    DemoLink('فلتر مسح طوارئ ٢٤/٧ العيادات اللي فيها ط…', 'B1-Home'),
  ], hasTabs: true),
  'B3-Filter-Selected': DemoScreen('خيارات مختارة والعدد', [
    DemoLink('الخريطة', 'C3-WithLocation'),
    DemoLink('الإشعارات، يوجد جديد', 'G4-Notifications'),
    DemoLink('موعدك الجاي الأحد ٦ ديسمبر ٥:٣٠ مساءً د.…', 'G3-Confirmed'),
    DemoLink('إعلان عيادة تجريبية ٢ – فرع حولي احجز مو…', 'D1-Clinic'),
    DemoLink('عرض الكل', 'B4-Offers'),
    DemoLink('فلتر', 'B3-Filter-Empty'),
    DemoLink('ترتيب حسب', 'B2-SortMenu'),
    DemoLink('يقبل التأمين اختار شركة التأمين', 'B3-Filter-InsOpen'),
    DemoLink('عرض النتائج (٢)', 'B1-Filtered'),
    DemoLink('فلتر مسح طوارئ ٢٤/٧ العيادات اللي فيها ط…', 'B1-Home'),
  ], hasTabs: true),
  'B4-Offers': DemoScreen('كل العروض: الترتيب الأساسي، ومعه عرض مكتوب بنص', [
    DemoLink('رجوع', 'B1-Home'),
    DemoLink('فلتر', 'B5-OffersFilter'),
    DemoLink('ترتيب: ينتهي قريب', 'B6-OffersSort'),
    DemoLink('٢٠٪ خصم تنظيف الأسنان عيادة تجريبية ١ – …', 'D1-Clinic'),
  ]),
  'B4-Offers-Filtered': DemoScreen('بعد الفلتر: «فلتر (٢)»', [
    DemoLink('رجوع', 'B1-Home'),
    DemoLink('فلتر (٢)', 'B5-OffersFilter'),
    DemoLink('ترتيب: ينتهي قريب', 'B6-OffersSort'),
    DemoLink('تقويم الأسنان', 'B4-Offers'),
    DemoLink('٢٠٪ خصم تنظيف الأسنان عيادة تجريبية ١ – …', 'D1-Clinic'),
  ]),
  'B4-Offers-FromClinic': DemoScreen('مفتوحة من صفحة العيادة والعيادة مختارة', [
    DemoLink('رجوع', 'D1-Clinic'),
    DemoLink('فلتر (١)', 'B5-OffersFilter'),
    DemoLink('ترتيب: ينتهي قريب', 'B6-OffersSort'),
    DemoLink('عيادة تجريبية ١', 'B4-Offers'),
  ]),
  'B5-OffersFilter': DemoScreen('فلتر العروض: القوائم الثلاث', [
    DemoLink('رجوع', 'B4-Offers'),
    DemoLink('العيادة', 'B5-OffersFilter-Open'),
    DemoLink('عرض النتائج (٥)', 'B4-Offers-Filtered'),
  ]),
  'B5-OffersFilter-Open': DemoScreen('قائمة مفتوحة مع اختيار', [
    DemoLink('رجوع', 'B4-Offers'),
    DemoLink('مسح', 'B5-OffersFilter'),
    DemoLink('عرض النتائج (١)', 'B4-Offers-Filtered'),
  ]),
  'B6-OffersSort': DemoScreen('ترتيب العروض', [
    DemoLink('رجوع', 'B4-Offers'),
  ]),
  'C1-AllTypes': DemoScreen('نتائج بأنواعها الأربعة', [
    DemoLink('رجوع', 'C1-BeforeTyping'),
    DemoLink('فلتر', 'C2-Closed'),
    DemoLink('طبيب د. طبيب تجريبي ١', 'E2-Doctor'),
    DemoLink('عيادة مركز أسنان تجريبي – فرع شرق', 'D1-Clinic'),
    DemoLink('تخصص طب الأسنان العام', 'E1-Doctors'),
  ], hasTabs: true),
  'C1-BeforeTyping': DemoScreen('قبل الكتابة', [
    DemoLink('رجوع', 'B1-Home'),
    DemoLink('ابحث عن طبيب، عيادة، أو خدمة', 'C1-AllTypes'),
    DemoLink('فلتر', 'C2-Closed'),
  ], hasTabs: true),
  'C1-Chips': DemoScreen('الاختيارات فوق النتائج و«فلتر (٣)»', [
    DemoLink('رجوع', 'B1-Home'),
    DemoLink('فلتر (٣)', 'C2-Closed'),
    DemoLink('تقويم الأسنان', 'C1-AllTypes'),
    DemoLink('طبيب د. طبيبة تجريبية ٢', 'E2-Doctor'),
  ], hasTabs: true),
  'C2-Closed': DemoScreen('فلتر البحث: القوائم مغلقة', [
    DemoLink('رجوع', 'C1-AllTypes'),
    DemoLink('التخصصات', 'C2-Typing'),
    DemoLink('التأمين', 'C2-Insurance'),
    DemoLink('طبيب', 'C2-Switches'),
  ], hasTabs: true),
  'C2-Insurance': DemoScreen('قائمة «التأمين» مفتوحة', [
    DemoLink('رجوع', 'C1-AllTypes'),
    DemoLink('مسح', 'C2-Closed'),
    DemoLink('التخصصات', 'C2-Typing'),
    DemoLink('طبيب', 'C2-Switches'),
    DemoLink('عرض النتائج (٦)', 'C1-Chips'),
  ], hasTabs: true),
  'C2-Switches': DemoScreen('«طبيبة» والمفتاحان مفعّلة', [
    DemoLink('رجوع', 'C1-AllTypes'),
    DemoLink('مسح', 'C2-Closed'),
    DemoLink('التخصصات', 'C2-Typing'),
    DemoLink('التأمين ١', 'C2-Insurance'),
    DemoLink('عرض النتائج (٢)', 'C1-Chips'),
  ], hasTabs: true),
  'C2-Typing': DemoScreen('قائمة مفتوحة مع الكتابة', [
    DemoLink('رجوع', 'C1-AllTypes'),
    DemoLink('مسح', 'C2-Closed'),
    DemoLink('التأمين', 'C2-Insurance'),
    DemoLink('طبيب', 'C2-Switches'),
    DemoLink('عرض النتائج (٦)', 'C1-Chips'),
  ], hasTabs: true),
  'C3-PinSelected': DemoScreen('نقطة مختارة وبطاقة الفرع', [
    DemoLink('رجوع', 'B1-Home'),
    DemoLink('حدد موقعي', 'C3-WithLocation'),
    DemoLink('عيادة تجريبية ١ – فرع السالمية السالمية', 'D1-Clinic'),
  ]),
  'C3-WithLocation': DemoScreen('الخريطة مع موقع المستخدم', [
    DemoLink('عيادة تجريبية ١ – فرع السالمية', 'C3-PinSelected'),
    DemoLink('رجوع', 'B1-Home'),
  ]),
  'D1-Clinic': DemoScreen('كاملة: صور، طوارئ، عدة عروض مع النقاط و«عرض الكل»، أقسام', [
    DemoLink('رجوع', 'B1-Home'),
    DemoLink('العنوان', 'D3-Address'),
    DemoLink('الأوقات', 'D2-Hours'),
    DemoLink('التأمين', 'D4-Insurance-Short'),
    DemoLink('احجز الحين', 'F1-Me'),
    DemoLink('عرض الكل (٤)', 'B4-Offers-FromClinic'),
    DemoLink('اختر الطبيب', 'E1-Doctors'),
  ]),
  'D2-Hours': DemoScreen('أوقات العمل: فترة، فترتين، و«مغلق»', [
    DemoLink('رجوع', 'B1-Home'),
    DemoLink('العنوان', 'D3-Address'),
    DemoLink('التأمين', 'D4-Insurance-Short'),
    DemoLink('احجز الحين', 'F1-Me'),
    DemoLink('عرض الكل (٤)', 'B4-Offers-FromClinic'),
    DemoLink('اختر الطبيب', 'E1-Doctors'),
    DemoLink('إغلاق', 'D1-Clinic'),
  ]),
  'D3-Address': DemoScreen('العنوان', [
    DemoLink('رجوع', 'B1-Home'),
    DemoLink('الأوقات', 'D2-Hours'),
    DemoLink('التأمين', 'D4-Insurance-Short'),
    DemoLink('احجز الحين', 'F1-Me'),
    DemoLink('عرض الكل (٤)', 'B4-Offers-FromClinic'),
    DemoLink('اختر الطبيب', 'E1-Doctors'),
    DemoLink('إغلاق', 'D1-Clinic'),
  ]),
  'D4-Insurance-Short': DemoScreen('شركات التأمين: قائمة قصيرة', [
    DemoLink('رجوع', 'B1-Home'),
    DemoLink('العنوان', 'D3-Address'),
    DemoLink('الأوقات', 'D2-Hours'),
    DemoLink('احجز الحين', 'F1-Me'),
    DemoLink('عرض الكل (٤)', 'B4-Offers-FromClinic'),
    DemoLink('اختر الطبيب', 'E1-Doctors'),
    DemoLink('إغلاق', 'D1-Clinic'),
  ]),
  'E1-Doctors': DemoScreen('اختيار الطبيب: الأطباء بخدماتهم', [
    DemoLink('رجوع', 'D1-Clinic'),
    DemoLink('احجز الآن', 'E3-Day'),
    DemoLink('عن الطبيب', 'E2-Doctor'),
  ]),
  'E2-Doctor': DemoScreen('تفاصيل الطبيب مع «انستقرام»', [
    DemoLink('رجوع', 'E1-Doctors'),
    DemoLink('احجز موعد الآن', 'E3-Day'),
  ]),
  'E3-Day': DemoScreen('يوم مختار: أوقات متاحة ومحجوزة', [
    DemoLink('رجوع', 'E1-Doctors'),
    DemoLink('مساءً', 'E3-Time'),
    DemoLink('مريض تابع', 'E3-Dependants'),
    DemoLink('إضافة تقرير طبي', 'X2-ReportPicker'),
  ]),
  'E3-Dependants': DemoScreen('«مريض تابع» مع القائمة', [
    DemoLink('رجوع', 'E1-Doctors'),
    DemoLink('الجمعة ٤', 'E3-Day'),
    DemoLink('مساءً', 'E3-Time'),
    DemoLink('إضافة مريض جديد', 'H5-AddPatient-Booking'),
    DemoLink('إضافة تقرير طبي', 'X2-ReportPicker'),
    DemoLink('التالي', 'E4-Summary-Dependant'),
  ]),
  'E3-Time': DemoScreen('وقت مختار، التاريخ الطبي مكتوب مع العداد، وتقرير مرفق', [
    DemoLink('رجوع', 'E1-Doctors'),
    DemoLink('الجمعة ٤', 'E3-Day'),
    DemoLink('مريض تابع', 'E3-Dependants'),
    DemoLink('التالي', 'E4-Summary'),
  ]),
  'E4-Summary': DemoScreen('ملخص الموعد لصاحب الحساب', [
    DemoLink('رجوع', 'E3-Time'),
    DemoLink('تأكيد الحجز', 'E5-Success'),
  ]),
  'E4-Summary-Dependant': DemoScreen('ملخص الموعد لتابع', [
    DemoLink('رجوع', 'E3-Dependants'),
    DemoLink('تأكيد الحجز', 'E5-Success'),
  ]),
  'E5-Success': DemoScreen('تم حجز الموعد بنجاح', [
    DemoLink('اذهب إلى المواعيد', 'G1-Upcoming'),
  ]),
  'F1-Dependant': DemoScreen('تابع مختار', [
    DemoLink('رجوع', 'D1-Clinic'),
    DemoLink('العنوان', 'D3-Address'),
    DemoLink('الأوقات', 'D2-Hours'),
    DemoLink('التأمين', 'D4-Insurance-Short'),
    DemoLink('احجز الحين', 'F1-Me'),
    DemoLink('عرض الكل (٤)', 'B4-Offers-FromClinic'),
    DemoLink('اختر الطبيب', 'E1-Doctors'),
    DemoLink('إضافة مريض جديد', 'H5-AddPatient-Emergency'),
    DemoLink('حجز', 'F2-Summary'),
  ]),
  'F1-Me': DemoScreen('حجز طوارئ: «أنا» مختار', [
    DemoLink('رجوع', 'D1-Clinic'),
    DemoLink('العنوان', 'D3-Address'),
    DemoLink('الأوقات', 'D2-Hours'),
    DemoLink('التأمين', 'D4-Insurance-Short'),
    DemoLink('عرض الكل (٤)', 'B4-Offers-FromClinic'),
    DemoLink('اختر الطبيب', 'E1-Doctors'),
    DemoLink('مريض تابع تجريبي ١ أبناء', 'F1-Dependant'),
    DemoLink('إضافة مريض جديد', 'H5-AddPatient-Emergency'),
    DemoLink('حجز', 'F2-Summary'),
  ]),
  'F2-Summary': DemoScreen('ملخص حجز الطوارئ', [
    DemoLink('تأكيد الحجز', 'F3-GoToClinic'),
    DemoLink('رجوع', 'F1-Me'),
  ]),
  'F3-GoToClinic': DemoScreen('«تم حجز الطوارئ» بحالة «توجّه للعيادة»', [
    DemoLink('رجوع', 'B1-Home'),
    DemoLink('اذهب إلى المواعيد', 'G1-Upcoming'),
  ]),
  'G1-CancelToast': DemoScreen('بعد «إلغاء الموعد»: «تم إلغاء الموعد»', [
    DemoLink('القادمة', 'G1-Upcoming'),
    DemoLink('مكتمل', 'G1-Completed'),
    DemoLink('تم الإلغاء', 'G1-Cancelled'),
    DemoLink('إلغاء', 'G2-CancelConfirm'),
  ], hasTabs: true),
  'G1-Cancelled': DemoScreen('«تم الإلغاء» بالأوصاف الثلاثة وسبب العيادة', [
    DemoLink('القادمة', 'G1-Upcoming'),
    DemoLink('مكتمل', 'G1-Completed'),
  ], hasTabs: true),
  'G1-Completed': DemoScreen('«مكتمل»: بدون حالة، تم الحضور، لم يتم الحضور، طوارئ «وصل» و«ما وصل»', [
    DemoLink('القادمة', 'G1-Upcoming'),
    DemoLink('تم الإلغاء', 'G1-Cancelled'),
  ], hasTabs: true),
  'G1-Upcoming': DemoScreen('«القادمة»: طوارئ، موعد عادي، موعد لتابع', [
    DemoLink('مكتمل', 'G1-Completed'),
    DemoLink('تم الإلغاء', 'G1-Cancelled'),
    DemoLink('إلغاء', 'G2-CancelConfirm'),
  ], hasTabs: true),
  'G2-CancelConfirm': DemoScreen('تأكيد الإلغاء مع «موعد #١٢٤٨»', [
    DemoLink('إلغاء الموعد', 'G1-CancelToast'),
    DemoLink('رجوع', 'G1-Upcoming'),
  ], hasTabs: true),
  'G3-Confirmed': DemoScreen('مؤكد', [
    DemoLink('رجوع', 'G4-Notifications'),
  ]),
  'G3-YouCancelled': DemoScreen('ألغيته أنت', [
    DemoLink('رجوع', 'G4-Notifications'),
  ]),
  'G4-AllRead': DemoScreen('بعد «اقرأ الكل»', [
    DemoLink('رجوع', 'B1-Home'),
    DemoLink('تم تأكيد حجزك موعدك رقم ١٢٤٨ يوم الأحد ٦…', 'G3-Confirmed'),
    DemoLink('تم إلغاء الموعد موعدك رقم ١٢١٥ يوم الأرب…', 'G3-YouCancelled'),
    DemoLink('تم إلغاء الموعد موعدك رقم ١١٩٨ يوم الخمي…', 'I4-PendingDeletion'),
  ]),
  'G4-Notifications': DemoScreen('الأنواع الستة: غير مقروءة ومقروءة مع «اقرأ الكل»', [
    DemoLink('رجوع', 'B1-Home'),
    DemoLink('اقرأ الكل', 'G4-AllRead'),
    DemoLink('تم تأكيد حجزك موعدك رقم ١٢٤٨ يوم الأحد ٦…', 'G3-Confirmed'),
    DemoLink('تم إلغاء الموعد موعدك رقم ١٢١٥ يوم الأرب…', 'G3-YouCancelled'),
    DemoLink('تم إلغاء الموعد موعدك رقم ١١٩٨ يوم الخمي…', 'I4-PendingDeletion'),
  ]),
  'H1-Profile': DemoScreen('بدون التنبيه', [
    DemoLink('تعديل الملف الشخصي', 'H2-EditProfile'),
    DemoLink('الملف الطبي', 'H3-Medical-Empty'),
    DemoLink('مريض آخر', 'H4-Patients'),
    DemoLink('مواعيدي شوف تفاصيل مواعيدك', 'G1-Completed'),
    DemoLink('إشعارات ٢', 'G4-Notifications'),
    DemoLink('الإعدادات', 'I1-Settings'),
    DemoLink('حول التطبيق', 'I5-About'),
    DemoLink('تسجيل خروج', 'A2-Login'),
  ], hasTabs: true),
  'H2-EditProfile': DemoScreen('البيانات معبّأة', [
    DemoLink('رجوع', 'H1-Profile'),
  ]),
  'H3-Medical-Empty': DemoScreen('بدون إجابات', [
    DemoLink('رجوع', 'H1-Profile'),
    DemoLink('نعم', 'H3-Medical-Filled'),
  ]),
  'H3-Medical-Filled': DemoScreen('إجابات وملفات مرفوعة', [
    DemoLink('رجوع', 'H1-Profile'),
  ]),
  'H4-Patients': DemoScreen('قائمة التابعين', [
    DemoLink('رجوع', 'H1-Profile'),
    DemoLink('مريض تابع تجريبي ١ أبناء', 'H6-PatientData'),
    DemoLink('إضافة مريض', 'H5-AddPatient'),
  ]),
  'H5-AddPatient': DemoScreen('إضافة مريض: فارغة', [
    DemoLink('رجوع', 'H4-Patients'),
    DemoLink('اختر', 'H5-RelationOpen'),
    DemoLink('إضافة ملفات طبية', 'X2-FilesPicker'),
  ]),
  'H5-AddPatient-Booking': DemoScreen('إضافة مريض (من الحجز)', [
    DemoLink('رجوع', 'E3-Dependants'),
    DemoLink('اختر', 'H5-RelationOpen'),
    DemoLink('إضافة ملفات طبية', 'X2-FilesPicker'),
  ]),
  'H5-AddPatient-Emergency': DemoScreen('إضافة مريض (من الطوارئ)', [
    DemoLink('رجوع', 'F1-Me'),
    DemoLink('اختر', 'H5-RelationOpen'),
    DemoLink('إضافة ملفات طبية', 'X2-FilesPicker'),
    DemoLink('حفظ', 'F1-Dependant'),
  ]),
  'H5-Files': DemoScreen('ملفات مرفوعة', [
    DemoLink('رجوع', 'H4-Patients'),
    DemoLink('أبناء', 'H5-RelationOpen'),
    DemoLink('إضافة ملفات طبية', 'X2-FilesPicker'),
  ]),
  'H5-RelationOpen': DemoScreen('قائمة العلاقة مفتوحة', [
    DemoLink('رجوع', 'H4-Patients'),
    DemoLink('أبناء', 'H5-Files'),
    DemoLink('إضافة ملفات طبية', 'X2-FilesPicker'),
  ]),
  'H6-PatientData': DemoScreen('بيانات المريض معبّأة للتعديل', [
    DemoLink('رجوع', 'H4-Patients'),
    DemoLink('إضافة ملفات طبية', 'X2-FilesPicker'),
  ]),
  'I1-NotifOff': DemoScreen('الإشعارات موقوفة', [
    DemoLink('رجوع', 'H1-Profile'),
    DemoLink('العربية', 'I1-Settings'),
    DemoLink('تغيير كلمة المرور', 'I2-ChangePassword'),
    DemoLink('حذف الحساب', 'I3-DeleteConfirm'),
  ]),
  'I1-Settings': DemoScreen('العربية مختارة والإشعارات مفعّلة', [
    DemoLink('رجوع', 'H1-Profile'),
    DemoLink('الإشعارات', 'I1-NotifOff'),
    DemoLink('تغيير كلمة المرور', 'I2-ChangePassword'),
    DemoLink('حذف الحساب', 'I3-DeleteConfirm'),
  ]),
  'I2-ChangePassword': DemoScreen('تغيير كلمة المرور بعد رمز التحقق', [
    DemoLink('رجوع', 'I1-Settings'),
  ]),
  'I3-DeleteConfirm': DemoScreen('نافذة طلب حذف الحساب', [
    DemoLink('تأكيد طلب الحذف', 'I4-PendingDeletion'),
    DemoLink('رجوع', 'I1-Settings'),
  ]),
  'I4-PendingDeletion': DemoScreen('«حسابك بينحذف بعد [X] يوم»', [
    DemoLink('استرجاع الحساب', 'B1-Home'),
    DemoLink('تسجيل الخروج', 'A2-Login'),
  ]),
  'I5-About': DemoScreen('حول التطبيق: البنود الستة', [
    DemoLink('رجوع', 'H1-Profile'),
    DemoLink('سياسة الخصوصية', 'I6-ContentPage'),
    DemoLink('طلب حذف البيانات', 'I3-DeleteConfirm'),
  ]),
  'I6-ContentPage': DemoScreen('صفحة محتوى بنص مؤقت', [
    DemoLink('رجوع', 'I5-About'),
  ]),
  'X2-FilesPicker': DemoScreen('«إضافة ملفات طبية»', [
    DemoLink('رجوع', 'H5-AddPatient'),
    DemoLink('ألبوم الصور', 'H5-Files'),
  ]),
  'X2-ReportPicker': DemoScreen('«إضافة تقرير طبي»', [
    DemoLink('رجوع', 'E3-Day'),
    DemoLink('ألبوم الصور', 'E3-Time'),
    DemoLink('الكاميرا', 'X3-Permission'),
  ]),
  'X3-Denied': DemoScreen('الصلاحية مرفوضة', [
    DemoLink('رجوع', 'E1-Doctors'),
    DemoLink('الجمعة ٤', 'E3-Day'),
    DemoLink('مساءً', 'E3-Time'),
    DemoLink('مريض تابع', 'E3-Dependants'),
    DemoLink('إضافة تقرير طبي', 'X2-ReportPicker'),
    DemoLink('التالي', 'E4-Summary'),
  ]),
  'X3-Permission': DemoScreen('نافذة الجوال بجملة السبب', [
    DemoLink('عدم السماح', 'X3-Denied'),
    DemoLink('سماح', 'E3-Time'),
  ]),
};
