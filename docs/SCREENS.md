# قائمة شاشات تطبيق المرضى

المصدر: [demo/index.html](demo/index.html). كل سطر هو ملف في [demo/](demo/).

**الإجمالي:** 158 ملف · نشر: 2 · الآن: 75 · حالة: 71 · EN: 7 · Push: 3

**النطاق:** نبني كل ما يمكن الوصول إليه بروابط الديمو (`<a href>` و`onclick`) بدءاً من A2-Login.

**الحالة:** ⏳ لم تبدأ · 🔨 قيد العمل · ✅ مكتملة · ⏸️ مؤجلة

**النوع:**
- **الآن:** يمكن الوصول إليها بروابط الديمو. تُبنى الآن. بعضها حالة تفاعل داخل الشاشة نفسها (مثل الفلتر بعد الاختيار)، تظهر طبيعياً عند التفاعل.
- **حالة:** حالة لا يوصل إليها أي رابط (فراغ، خطأ، تحميل، تحقق من الحقول...). مؤجلة.
- **EN:** النسخة الإنجليزية، مؤجلة.
- **نشر:** شاشة البداية الأصلية للنظام، تُنفَّذ عند تجهيز iOS وAndroid.
- **Push:** إشعار نظام، يحتاج سيرفر.

## A · الدخول وإنشاء الحساب

| الملف | الوصف | النوع | الحالة |
|---|---|---|---|
| [A1-Splash](demo/A1-Splash.dc.html) | الافتتاح: الشعار على الأبيض | نشر | ⏸️ |
| [A1-Android12](demo/A1-Android12.dc.html) | شاشة النظام في Android 12 وما فوق | نشر | ⏸️ |
| [A2-Login](demo/A2-Login.dc.html) | تسجيل الدخول | الآن | ✅ |
| [A2-Error](demo/A2-Error.dc.html) | «الإيميل أو كلمة المرور غير صحيحة» | حالة | ⏸️ |
| [A2-Sending](demo/A2-Sending.dc.html) | وقت الإرسال | حالة | ⏸️ |
| [A3-Empty](demo/A3-Empty.dc.html) | إنشاء حساب فارغ | الآن | ✅ |
| [A3-Missing](demo/A3-Missing.dc.html) | خانات ناقصة | حالة | ⏸️ |
| [A3-Taken](demo/A3-Taken.dc.html) | «هالرقم مسجل من قبل» و«هالإيميل مسجل من قبل» | حالة | ⏸️ |
| [A3-NoAgree](demo/A3-NoAgree.dc.html) | بدون الموافقة | حالة | ⏸️ |
| [A3-EN](demo/A3-EN.dc.html) | Sign up (English): phone stays left to right | EN | ⏸️ |
| [A4-Prefilled](demo/A4-Prefilled.dc.html) | أكمل بياناتك: الاسم والإيميل من Apple | الآن | ✅ |
| [A4-Missing](demo/A4-Missing.dc.html) | خانات ناقصة | حالة | ⏸️ |
| [A5-Waiting](demo/A5-Waiting.dc.html) | انتظار الرمز مع العداد | الآن | ✅ |
| [A5-Wrong](demo/A5-Wrong.dc.html) | «الرمز غير صحيح» | حالة | ⏸️ |
| [A5-Resend](demo/A5-Resend.dc.html) | «إعادة الإرسال» متاحة | حالة | ⏸️ |
| [A6-Notifications](demo/A6-Notifications.dc.html) | فعّل الإشعارات | الآن | ✅ |
| [A7-Email](demo/A7-Email.dc.html) | نسيت كلمة السر: إدخال الإيميل | الآن | ✅ |
| [A7-Sent](demo/A7-Sent.dc.html) | تأكيد الإرسال | الآن | ✅ |

## B · الرئيسية

| الملف | الوصف | النوع | الحالة |
|---|---|---|---|
| [B1-Home](demo/B1-Home.dc.html) | الرئيسية كاملة | الآن | ✅ |
| [B1-NoUpcoming](demo/B1-NoUpcoming.dc.html) | بدون موعد قادم | حالة | ⏸️ |
| [B1-EmergencyCard](demo/B1-EmergencyCard.dc.html) | الكرت بحجز طوارئ | حالة | ⏸️ |
| [B1-DependantCard](demo/B1-DependantCard.dc.html) | الكرت بموعد مريض تابع | حالة | ⏸️ |
| [B1-Sparse](demo/B1-Sparse.dc.html) | أفقر حالة: بلا موعد ولا بنر ولا عروض ولا «الأكثر بحثاً» | حالة | ⏸️ |
| [B1-Filtered](demo/B1-Filtered.dc.html) | بعد الفلتر: «فلتر (٢)» أحمر | الآن | ✅ |
| [B1-NoResults](demo/B1-NoResults.dc.html) | بعد الفلتر: «ما في نتائج» | حالة | ⏸️ |
| [B1-Loading](demo/B1-Loading.dc.html) | التحميل | حالة | ⏸️ |
| [B1-Home-EN](demo/B1-Home-EN.dc.html) | Home (English) | EN | ⏸️ |
| [B2-SortMenu](demo/B2-SortMenu.dc.html) | ترتيب حسب | الآن | ✅ |
| [B3-Filter-Empty](demo/B3-Filter-Empty.dc.html) | فلتر الرئيسية: بدون اختيار | الآن | ✅ |
| [B3-Filter-Selected](demo/B3-Filter-Selected.dc.html) | خيارات مختارة والعدد | الآن | ✅ |
| [B3-Filter-InsOpen](demo/B3-Filter-InsOpen.dc.html) | «يقبل التأمين» مفتوحة | الآن | ✅ |
| [B3-Filter-InsAll](demo/B3-Filter-InsAll.dc.html) | «الكل» مختار | حالة | ⏸️ |
| [B3-Filter-InsCompanies](demo/B3-Filter-InsCompanies.dc.html) | شركات مختارة | حالة | ⏸️ |
| [B4-Offers](demo/B4-Offers.dc.html) | كل العروض: الترتيب الأساسي، ومعه عرض مكتوب بنص | الآن | ✅ |
| [B4-Offers-Filtered](demo/B4-Offers-Filtered.dc.html) | بعد الفلتر: «فلتر (٢)» | الآن | ✅ |
| [B4-Offers-FromClinic](demo/B4-Offers-FromClinic.dc.html) | مفتوحة من صفحة العيادة والعيادة مختارة | الآن | ✅ |
| [B4-Offers-None](demo/B4-Offers-None.dc.html) | «ما في عروض شغالة» | حالة | ⏸️ |
| [B4-Offers-NoMatch](demo/B4-Offers-NoMatch.dc.html) | «ما في عروض بهالاختيار» | حالة | ⏸️ |
| [B5-OffersFilter](demo/B5-OffersFilter.dc.html) | فلتر العروض: القوائم الثلاث | الآن | ✅ |
| [B5-OffersFilter-Open](demo/B5-OffersFilter-Open.dc.html) | قائمة مفتوحة مع اختيار | الآن | ✅ |
| [B6-OffersSort](demo/B6-OffersSort.dc.html) | ترتيب العروض | الآن | ✅ |

## C · البحث والخريطة

| الملف | الوصف | النوع | الحالة |
|---|---|---|---|
| [C1-BeforeTyping](demo/C1-BeforeTyping.dc.html) | قبل الكتابة | الآن | ✅ |
| [C1-AllTypes](demo/C1-AllTypes.dc.html) | نتائج بأنواعها الأربعة | الآن | ✅ |
| [C1-Service](demo/C1-Service.dc.html) | نتيجة خدمة مع تخصصها وعياداتها | حالة | ⏸️ |
| [C1-Chips](demo/C1-Chips.dc.html) | الاختيارات فوق النتائج و«فلتر (٣)» | الآن | ✅ |
| [C1-Emergency](demo/C1-Emergency.dc.html) | نتائج «طوارئ ٢٤/٧» | حالة | ⏸️ |
| [C1-Discount](demo/C1-Discount.dc.html) | نتيجة عيادة بسطر الخصم | حالة | ⏸️ |
| [C1-NoResults](demo/C1-NoResults.dc.html) | «ما في نتائج» | حالة | ⏸️ |
| [C2-Closed](demo/C2-Closed.dc.html) | فلتر البحث: القوائم مغلقة | الآن | ✅ |
| [C2-Typing](demo/C2-Typing.dc.html) | قائمة مفتوحة مع الكتابة | الآن | ✅ |
| [C2-Insurance](demo/C2-Insurance.dc.html) | قائمة «التأمين» مفتوحة | الآن | ✅ |
| [C2-Selected](demo/C2-Selected.dc.html) | اختيارات مع الأعداد، والمختار أول القائمة | حالة | ⏸️ |
| [C2-Switches](demo/C2-Switches.dc.html) | «طبيبة» والمفتاحان مفعّلة | الآن | ✅ |
| [C2-NoMatch](demo/C2-NoMatch.dc.html) | «ما في شي بهالاسم» | حالة | ⏸️ |
| [C3-WithLocation](demo/C3-WithLocation.dc.html) | الخريطة مع موقع المستخدم | الآن | ✅ |
| [C3-PinSelected](demo/C3-PinSelected.dc.html) | نقطة مختارة وبطاقة الفرع | الآن | ✅ |
| [C3-NoPermission](demo/C3-NoPermission.dc.html) | بدون صلاحية: الخريطة على الكويت | حالة | ⏸️ |
| [C3-Empty](demo/C3-Empty.dc.html) | لا فروع منشورة: الخريطة فارغة | حالة | ⏸️ |
| [C4-Permission](demo/C4-Permission.dc.html) | نافذة الجوال بجملة السبب | حالة | ⏸️ |

## D · صفحة العيادة

| الملف | الوصف | النوع | الحالة |
|---|---|---|---|
| [D1-Clinic](demo/D1-Clinic.dc.html) | كاملة: صور، طوارئ، عدة عروض مع النقاط و«عرض الكل»، أقسام | الآن | ✅ |
| [D1-SingleBranch](demo/D1-SingleBranch.dc.html) | عيادة بفرع واحد: بدون اسم الفرع | حالة | ⏸️ |
| [D1-NoEmgNoOffers](demo/D1-NoEmgNoOffers.dc.html) | بدون طوارئ ولا عروض | حالة | ⏸️ |
| [D1-OneOffer](demo/D1-OneOffer.dc.html) | عرض واحد، و«عرض الكل» لأن العيادة عندها عروض بفروع ثانية | حالة | ⏸️ |
| [D1-ThreeActions](demo/D1-ThreeActions.dc.html) | ثلاثة أزرار: الفرع ما يقبل تأمين | حالة | ⏸️ |
| [D1-NoPhotos](demo/D1-NoPhotos.dc.html) | بديل الصورة | حالة | ⏸️ |
| [D1-Unavailable](demo/D1-Unavailable.dc.html) | «هالعيادة مو متاحة الحين» | حالة | ⏸️ |
| [D1-Clinic-EN](demo/D1-Clinic-EN.dc.html) | Clinic page (English) | EN | ⏸️ |
| [D2-Hours](demo/D2-Hours.dc.html) | أوقات العمل: فترة، فترتين، و«مغلق» | الآن | ✅ |
| [D3-Address](demo/D3-Address.dc.html) | العنوان | الآن | ✅ |
| [D4-Insurance-Short](demo/D4-Insurance-Short.dc.html) | شركات التأمين: قائمة قصيرة | الآن | ✅ |
| [D4-Insurance-Long](demo/D4-Insurance-Long.dc.html) | شركات التأمين: قائمة طويلة تنسحب | حالة | ⏸️ |

## E · الحجز العادي

| الملف | الوصف | النوع | الحالة |
|---|---|---|---|
| [E1-Doctors](demo/E1-Doctors.dc.html) | اختيار الطبيب: الأطباء بخدماتهم | الآن | ✅ |
| [E1-OneDoctor](demo/E1-OneDoctor.dc.html) | طبيب واحد | حالة | ⏸️ |
| [E1-NoDoctors](demo/E1-NoDoctors.dc.html) | «ما في أطباء في هالتخصص» | حالة | ⏸️ |
| [E2-Doctor](demo/E2-Doctor.dc.html) | تفاصيل الطبيب مع «انستقرام» | الآن | ✅ |
| [E2-Doctor-NoIG](demo/E2-Doctor-NoIG.dc.html) | بدون «انستقرام» | حالة | ⏸️ |
| [E2-Doctor-TwoSpecs](demo/E2-Doctor-TwoSpecs.dc.html) | أكثر من تخصص | حالة | ⏸️ |
| [E2-Unavailable](demo/E2-Unavailable.dc.html) | «هالطبيب مو متاح» | حالة | ⏸️ |
| [E3-Day](demo/E3-Day.dc.html) | يوم مختار: أوقات متاحة ومحجوزة | الآن | ✅ |
| [E3-Time](demo/E3-Time.dc.html) | وقت مختار، التاريخ الطبي مكتوب مع العداد، وتقرير مرفق | الآن | ✅ |
| [E3-NoDayTimes](demo/E3-NoDayTimes.dc.html) | «ما في أوقات بهاليوم» | حالة | ⏸️ |
| [E3-NoPeriodTimes](demo/E3-NoPeriodTimes.dc.html) | «ما في أوقات بهالفترة» | حالة | ⏸️ |
| [E3-Leave](demo/E3-Leave.dc.html) | الطبيب في إجازة | حالة | ⏸️ |
| [E3-NoAppointments](demo/E3-NoAppointments.dc.html) | «لا توجد مواعيد متاحة»: فرع مجمّد | حالة | ⏸️ |
| [E3-Dependants](demo/E3-Dependants.dc.html) | «مريض تابع» مع القائمة | الآن | ✅ |
| [E3-NoDependants](demo/E3-NoDependants.dc.html) | «ليس لديك مريض تابع» | حالة | ⏸️ |
| [E3-DependantError](demo/E3-DependantError.dc.html) | «التالي» بدون اختيار تابع | حالة | ⏸️ |
| [E3-Taken](demo/E3-Taken.dc.html) | رجع من الملخص: «هالوقت انحجز، اختر وقت ثاني» | حالة | ⏸️ |
| [E3-Booking-EN](demo/E3-Booking-EN.dc.html) | Booking form (English) | EN | ⏸️ |
| [E4-Summary](demo/E4-Summary.dc.html) | ملخص الموعد لصاحب الحساب | الآن | ✅ |
| [E4-Summary-Dependant](demo/E4-Summary-Dependant.dc.html) | ملخص الموعد لتابع | الآن | ✅ |
| [E4-Summary-Sending](demo/E4-Summary-Sending.dc.html) | وقت الإرسال | حالة | ⏸️ |
| [E5-Success](demo/E5-Success.dc.html) | تم حجز الموعد بنجاح | الآن | ✅ |
| [E4-Summary-EN](demo/E4-Summary-EN.dc.html) | Appointment summary (English) | EN | ⏸️ |

## F · حجز الطوارئ

| الملف | الوصف | النوع | الحالة |
|---|---|---|---|
| [F1-Me](demo/F1-Me.dc.html) | حجز طوارئ: «أنا» مختار | الآن | ✅ |
| [F1-Dependant](demo/F1-Dependant.dc.html) | تابع مختار | الآن | ✅ |
| [F1-NoDependants](demo/F1-NoDependants.dc.html) | بدون تابعين | حالة | ⏸️ |
| [F2-Summary](demo/F2-Summary.dc.html) | ملخص حجز الطوارئ | الآن | ✅ |
| [F2-Paused](demo/F2-Paused.dc.html) | «الطوارئ مو متاحة في هالعيادة الحين» | حالة | ⏸️ |
| [F3-GoToClinic](demo/F3-GoToClinic.dc.html) | «تم حجز الطوارئ» بحالة «توجّه للعيادة» | الآن | ✅ |
| [F3-Arrived](demo/F3-Arrived.dc.html) | بحالة «وصل» | حالة | ⏸️ |
| [F3-NoShow](demo/F3-NoShow.dc.html) | بحالة «ما وصل» | حالة | ⏸️ |

## G · مواعيدي والإشعارات

| الملف | الوصف | النوع | الحالة |
|---|---|---|---|
| [G1-Upcoming](demo/G1-Upcoming.dc.html) | «القادمة»: طوارئ، موعد عادي، موعد لتابع | الآن | ✅ |
| [G1-CancelToast](demo/G1-CancelToast.dc.html) | بعد «إلغاء الموعد»: «تم إلغاء الموعد» | الآن | ✅ |
| [G1-Cancelled](demo/G1-Cancelled.dc.html) | «تم الإلغاء» بالأوصاف الثلاثة وسبب العيادة | الآن | ✅ |
| [G1-Completed](demo/G1-Completed.dc.html) | «مكتمل»: بدون حالة، تم الحضور، لم يتم الحضور، طوارئ «وصل» و«ما وصل» | الآن | ✅ |
| [G1-Empty](demo/G1-Empty.dc.html) | «ما في مواعيد» | حالة | ⏸️ |
| [G1-Upcoming-EN](demo/G1-Upcoming-EN.dc.html) | My appointments (English) | EN | ⏸️ |
| [G2-CancelConfirm](demo/G2-CancelConfirm.dc.html) | تأكيد الإلغاء مع «موعد #١٢٤٨» | الآن | ✅ |
| [G3-Confirmed](demo/G3-Confirmed.dc.html) | مؤكد | الآن | ✅ |
| [G3-ClinicCancelled](demo/G3-ClinicCancelled.dc.html) | ألغته العيادة مع السبب | حالة | ⏸️ |
| [G3-YouCancelled](demo/G3-YouCancelled.dc.html) | ألغيته أنت | الآن | ✅ |
| [G3-Attended](demo/G3-Attended.dc.html) | مكتمل بحالة «تم الحضور» | حالة | ⏸️ |
| [G3-HistoryReport](demo/G3-HistoryReport.dc.html) | مع تاريخ طبي وتقرير | حالة | ⏸️ |
| [G3-Dependant](demo/G3-Dependant.dc.html) | لتابع | حالة | ⏸️ |
| [G4-Notifications](demo/G4-Notifications.dc.html) | الأنواع الستة: غير مقروءة ومقروءة مع «اقرأ الكل» | الآن | ✅ |
| [G4-AllRead](demo/G4-AllRead.dc.html) | بعد «اقرأ الكل» | الآن | ✅ |
| [G4-Empty](demo/G4-Empty.dc.html) | «ما في إشعارات» | حالة | ⏸️ |
| [G5-ClinicCancel](demo/G5-ClinicCancel.dc.html) | إلغاء العيادة مع السبب ← يفتح «الإشعارات» | Push | ⏸️ |
| [G5-Reminder24h](demo/G5-Reminder24h.dc.html) | تذكير قبل ٢٤ ساعة ← يفتح «تفاصيل الموعد» | Push | ⏸️ |
| [G5-Reminder2h-Dependant](demo/G5-Reminder2h-Dependant.dc.html) | تذكير قبل ساعتين لتابع ← يفتح «تفاصيل الموعد» | Push | ⏸️ |

## H · الملف الشخصي والمرضى التابعون

| الملف | الوصف | النوع | الحالة |
|---|---|---|---|
| [H5-AddPatient](demo/H5-AddPatient.dc.html) | إضافة مريض: فارغة | الآن | ✅ |
| [H5-RelationError](demo/H5-RelationError.dc.html) | «حفظ» بدون علاقة: «اختر العلاقة» | حالة | ⏸️ |
| [H5-PhoneError](demo/H5-PhoneError.dc.html) | «رقم التلفون لازم يكون ٨ أرقام» | حالة | ⏸️ |
| [H5-RelationOpen](demo/H5-RelationOpen.dc.html) | قائمة العلاقة مفتوحة | الآن | ✅ |
| [H5-Files](demo/H5-Files.dc.html) | ملفات مرفوعة | الآن | ✅ |
| [H1-Profile-Verify](demo/H1-Profile-Verify.dc.html) | أعلى الصفحة مع تنبيه التوثيق | حالة | ⏸️ |
| [H1-Profile](demo/H1-Profile.dc.html) | بدون التنبيه | الآن | ✅ |
| [H1-Profile-Bottom](demo/H1-Profile-Bottom.dc.html) | آخر الصفحة | حالة | ⏸️ |
| [H1-LinkSent](demo/H1-LinkSent.dc.html) | «أرسلنا لك رابط التوثيق على إيميلك» | حالة | ⏸️ |
| [H2-EditProfile](demo/H2-EditProfile.dc.html) | البيانات معبّأة | الآن | ✅ |
| [H2-Unverified](demo/H2-Unverified.dc.html) | «غير موثّق · وثّق الآن» | حالة | ⏸️ |
| [H2-MissingField](demo/H2-MissingField.dc.html) | خانة ناقصة | حالة | ⏸️ |
| [H3-Medical-Empty](demo/H3-Medical-Empty.dc.html) | بدون إجابات | الآن | ✅ |
| [H3-Medical-Filled](demo/H3-Medical-Filled.dc.html) | إجابات وملفات مرفوعة | الآن | ✅ |
| [H4-Patients](demo/H4-Patients.dc.html) | قائمة التابعين | الآن | ✅ |
| [H4-NoPatients](demo/H4-NoPatients.dc.html) | «لم يتم العثور على مرضى» | حالة | ⏸️ |
| [H6-PatientData](demo/H6-PatientData.dc.html) | بيانات المريض معبّأة للتعديل | الآن | ✅ |
| [H5-AddPatient-Booking](demo/H5-AddPatient-Booking.dc.html) | إضافة مريض (من الحجز) | الآن | ✅ |
| [H5-AddPatient-Emergency](demo/H5-AddPatient-Emergency.dc.html) | إضافة مريض (من الطوارئ) | الآن | ✅ |

## I · الإعدادات والحساب

| الملف | الوصف | النوع | الحالة |
|---|---|---|---|
| [I1-Settings](demo/I1-Settings.dc.html) | العربية مختارة والإشعارات مفعّلة | الآن | ✅ |
| [I1-NotifOff](demo/I1-NotifOff.dc.html) | الإشعارات موقوفة | الآن | ✅ |
| [I1-SSO](demo/I1-SSO.dc.html) | حساب Apple أو Google: بدون «تغيير كلمة المرور» | حالة | ⏸️ |
| [I1-Settings-EN](demo/I1-Settings-EN.dc.html) | Settings (English): «العربية» and «English» as written | EN | ⏸️ |
| [I2-ChangePassword](demo/I2-ChangePassword.dc.html) | تغيير كلمة المرور بعد رمز التحقق | الآن | ✅ (مربوطة بـ PUT /me/password) |
| [I2-Error](demo/I2-Error.dc.html) | خطأ في الخانة | حالة | ⏸️ |
| [I3-DeleteConfirm](demo/I3-DeleteConfirm.dc.html) | نافذة طلب حذف الحساب | الآن | ✅ |
| [I4-PendingDeletion](demo/I4-PendingDeletion.dc.html) | «حسابك بينحذف بعد [X] يوم» | الآن | ✅ |
| [I5-About](demo/I5-About.dc.html) | حول التطبيق: البنود الستة | الآن | ✅ |
| [I6-ContentPage](demo/I6-ContentPage.dc.html) | صفحة محتوى بنص مؤقت | الآن | ✅ |

## X · الأنماط المشتركة

| الملف | الوصف | النوع | الحالة |
|---|---|---|---|
| [X2-ReportPicker](demo/X2-ReportPicker.dc.html) | «إضافة تقرير طبي» | الآن | ✅ |
| [X3-Permission](demo/X3-Permission.dc.html) | نافذة الجوال بجملة السبب | الآن | ✅ |
| [X3-Denied](demo/X3-Denied.dc.html) | الصلاحية مرفوضة | الآن | ✅ |
| [X2-FilesPicker](demo/X2-FilesPicker.dc.html) | «إضافة ملفات طبية» | الآن | ✅ |
| [X4-Loading](demo/X4-Loading.dc.html) | التحميل | حالة | ⏸️ |
| [X4-Offline](demo/X4-Offline.dc.html) | «ما في اتصال بالإنترنت» مع «إعادة المحاولة» | حالة | ⏸️ |
| [X4-ServerError](demo/X4-ServerError.dc.html) | «صار خطأ، حاول مرة ثانية» وقت فتح صفحة | حالة | ⏸️ |
| [X4-ActionError](demo/X4-ActionError.dc.html) | «صار خطأ، حاول مرة ثانية» بعد فعل | حالة | ⏸️ |

## ربط الـ API (patient-v1.yaml)

| الشاشة | المصدر | الحالة |
|---|---|---|
| B1 الرئيسية | `GET /branches` + `GET /appointments` (الموعد القادم، إن فشل أُخفيت بطاقته فقط) | ✅ |
| D1 العيادة (الأقسام، الأوقات، الصور، الاتصال، الخريطة) | `GET /branches/{id}` | ✅ (الصور تحتاج إصلاح السيرفر) |
| E1/E2 الأطباء | `Branch.doctors` من نفس طلب الفرع، مفلترة بالقسم | ✅ |
| E3 الأيام والأوقات | `weekly` و`exceptions` (إجازة) من الطبيب + `GET /branches/{id}/doctors/{id}/times?day=` | ✅ |
| E4/E5 الحجز | `POST /appointments` مع `Idempotency-Key`؛ `slot_taken` يرجع للنموذج | ✅ |
| F1-F3 الطوارئ | `POST /branches/{id}/emergency` (201 جديد، 200 طلب قائم، 409 غير متاح) | ✅ |
| H4-H6 المرضى التابعون | `GET/POST /dependants` و`PUT /dependants/{id}` (الرقم المدني حقل جديد، والعلاقة 4 قيم) | ✅ |
| B4 العروض · C1/C2 البحث · C3 الخريطة · G4 الإشعارات | ما زالت mock | ⏳ |

الأخطاء: كل شاشة تجلب بيانات لها `status` وSkeleton، وعند الفشل `AppErrorView` (لا اتصال / خطأ عام).
