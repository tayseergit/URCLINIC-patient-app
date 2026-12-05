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
  'B1-Home': DemoScreen('الرئيسية كاملة', [
    DemoLink('الخريطة', 'C3-WithLocation'),
    DemoLink('الإشعارات، يوجد جديد', 'G4-Notifications'),
    DemoLink('ابحث عن طبيب، عيادة، أو خدمة', 'C1-BeforeTyping'),
    DemoLink('موعدك الجاي الأحد ٦ ديسمبر ٥:٣٠ مساءً د.…', 'G1-Upcoming'),
    DemoLink('إعلان عيادة تجريبية ٢ – فرع حولي احجز مو…', 'D1-Clinic'),
    DemoLink('عرض الكل', 'B4-Offers'),
  ], hasTabs: true),
  'B4-Offers': DemoScreen('كل العروض: الترتيب الأساسي، ومعه عرض مكتوب بنص', [
    DemoLink('رجوع', 'B1-Home'),
    DemoLink('٢٠٪ خصم تنظيف الأسنان عيادة تجريبية ١ – …', 'D1-Clinic'),
  ]),
  'B4-Offers-FromClinic': DemoScreen('مفتوحة من صفحة العيادة والعيادة مختارة', [
    DemoLink('رجوع', 'D1-Clinic'),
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
  ], hasTabs: true),
  'C2-Closed': DemoScreen('فلتر البحث: القوائم مغلقة', [
    DemoLink('رجوع', 'C1-AllTypes'),
  ], hasTabs: true),
  'C3-PinSelected': DemoScreen('نقطة مختارة وبطاقة الفرع', [
    DemoLink('رجوع', 'B1-Home'),
    DemoLink('عيادة تجريبية ١ – فرع السالمية السالمية', 'D1-Clinic'),
  ]),
  'C3-WithLocation': DemoScreen('الخريطة مع موقع المستخدم', [
    DemoLink('عيادة تجريبية ١ – فرع السالمية', 'C3-PinSelected'),
    DemoLink('رجوع', 'B1-Home'),
  ]),
  'D1-Clinic': DemoScreen('كاملة: صور، طوارئ، عدة عروض مع النقاط و«عرض الكل»، أقسام', [
    DemoLink('رجوع', 'B1-Home'),
    DemoLink('احجز الحين', 'F1-Me'),
    DemoLink('عرض الكل (٤)', 'B4-Offers-FromClinic'),
    DemoLink('اختر الطبيب', 'E1-Doctors'),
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
    DemoLink('٩:٠٠', 'E3-Time'),
    DemoLink('مريض تابع', 'E3-Dependants'),
  ]),
  'E3-Dependants': DemoScreen('«مريض تابع» مع القائمة', [
    DemoLink('رجوع', 'E1-Doctors'),
    DemoLink('أنا', 'E3-Time'),
    DemoLink('إضافة مريض جديد', 'H5-AddPatient-Booking'),
    DemoLink('التالي', 'E4-Summary-Dependant'),
  ]),
  'E3-Time': DemoScreen('وقت مختار، التاريخ الطبي مكتوب مع العداد، وتقرير مرفق', [
    DemoLink('رجوع', 'E1-Doctors'),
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
    DemoLink('عرض الكل (٤)', 'B4-Offers-FromClinic'),
    DemoLink('أنا', 'F1-Me'),
    DemoLink('إضافة مريض جديد', 'H5-AddPatient-Emergency'),
    DemoLink('حجز', 'F2-Summary'),
  ]),
  'F1-Me': DemoScreen('حجز طوارئ: «أنا» مختار', [
    DemoLink('رجوع', 'D1-Clinic'),
    DemoLink('عرض الكل (٤)', 'B4-Offers-FromClinic'),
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
    DemoLink('مكتمل', 'G1-Completed'),
    DemoLink('تم الإلغاء', 'G1-Cancelled'),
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
  ]),
  'H4-Patients': DemoScreen('قائمة التابعين', [
    DemoLink('رجوع', 'H1-Profile'),
    DemoLink('مريض تابع تجريبي ١ أبناء', 'H6-PatientData'),
    DemoLink('إضافة مريض', 'H5-AddPatient'),
  ]),
  'H5-AddPatient': DemoScreen('إضافة مريض: فارغة', [
    DemoLink('رجوع', 'H4-Patients'),
  ]),
  'H5-AddPatient-Booking': DemoScreen('إضافة مريض (من الحجز)', [
    DemoLink('رجوع', 'E3-Dependants'),
  ]),
  'H5-AddPatient-Emergency': DemoScreen('إضافة مريض (من الطوارئ)', [
    DemoLink('رجوع', 'F1-Me'),
    DemoLink('حفظ', 'F1-Dependant'),
  ]),
  'H5-RelationOpen': DemoScreen('قائمة العلاقة مفتوحة', [
    DemoLink('رجوع', 'H4-Patients'),
  ]),
  'H6-PatientData': DemoScreen('بيانات المريض معبّأة للتعديل', [
    DemoLink('رجوع', 'H4-Patients'),
  ]),
  'I1-Settings': DemoScreen('العربية مختارة والإشعارات مفعّلة', [
    DemoLink('رجوع', 'H1-Profile'),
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
};
