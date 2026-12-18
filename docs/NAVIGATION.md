# خريطة التنقل: تطبيق المرضى

المصدر: الروابط داخل ملفات [demo/](demo/)، مستخرجة آلياً في [demo-links.json](demo-links.json).

## القاعدة
- **التنقل مطابق للديمو حرفياً.** لا نضيف أي رابط غير موجود فيه.
- **الروابط في الديمو نوعان، والاثنان محسوبان:** `<a href>`، و`onclick="location.href=…"` على الأزرار.
- أي زر لا يملك رابطاً في الديمو يبقى ظاهراً في الواجهة، لكن **بدون أي فعل**: لا تنقل ولا رسالة.
- **أمثلة على أزرار بلا فعل:**
  - «اسأل» في الرئيسية.
  - «تواصل معنا».
  - «اتصال» في صفحة العيادة.
  - الضغط على كرت الموعد.
- **روابط تنقل لنفس الشاشة بحالة أخرى:** مثل اختيار خيار في الفلتر (B3-Filter-Empty ← B3-Filter-Selected)، أو اختيار وقت (E3-Day ← E3-Time). تُنفَّذ كتفاعل داخل الشاشة نفسها، وليس كتنقل لشاشة جديدة.

## ملاحظات عامة
- **نقطة البداية:** A2-Login، كما في الديمو (`"start":"A2-Login"`). A1-Splash هي شاشة البداية الأصلية للنظام (native splash)، وتُضبط عند تجهيز النشر.
- **البلد:** الكويت. هاتف 8 أرقام، ومناطق الكويت.
- **البيانات:** نفس بيانات الديمو الوهمية حرفياً، مثل «عيادة تجريبية ١» و«د. طبيب تجريبي ١» و«مريم».
- **الأرقام:** هندية (٠١٢٣). الهاتف والإيميل LTR.
- **الشريط السفلي:** 3 تبويبات: **الرئيسية** (B1)، **مواعيد** (G1)، **الملف الشخصي** (H1).
- **صفحة العيادة:** كل بطاقات العيادات في الديمو تفتح D1-Clinic نفسها، ونحن نلتزم بذلك.

## المسارات (go_router)

| المسار | الشاشة |
|---|---|
| `/login` | A2-Login (البداية) |
| `/signup` | A3-Empty |
| `/complete-profile` | A4-Prefilled |
| `/otp` | A5-Waiting |
| `/enable-notifications` | A6-Notifications |
| `/forgot-password` | A7-Email |
| `/forgot-password/sent` | A7-Sent |
| `/home` (تبويب) | B1-Home |
| `/appointments` (تبويب) | G1-Upcoming / G1-Completed / G1-Cancelled |
| `/profile` (تبويب) | H1-Profile |
| `/offers` | B4-Offers |
| `/clinic-offers` | B4-Offers-FromClinic |
| `/home/search` (داخل تبويب الرئيسية) | C1-BeforeTyping |
| `/home/search/results` | C1-AllTypes |
| `/home/search/filter` | C2-Closed |
| `/map` | C3-WithLocation / C3-PinSelected (صورة ثابتة) |
| `/clinic` | D1-Clinic |
| `/doctors` | E1-Doctors |
| `/doctor` | E2-Doctor |
| `/booking` | E3-Day / E3-Time / E3-Dependants |
| `/booking/summary` | E4-Summary / E4-Summary-Dependant |
| `/booking/success` | E5-Success |
| `/emergency/summary` | F2-Summary |
| `/emergency/success` | F3-GoToClinic |
| `/notifications` | G4-Notifications / G4-AllRead |
| `/appointment` | G3-Confirmed / G3-YouCancelled |
| `/profile/edit` | H2-EditProfile |
| `/profile/medical` | H3-Medical-Empty |
| `/patients` | H4-Patients |
| `/patients/add` | H5-AddPatient / -Booking / -Emergency |
| `/patients/data` | H6-PatientData |
| `/settings` | I1-Settings |
| `/settings/change-password` | I2-ChangePassword |
| `/account/pending-deletion` | I4-PendingDeletion |
| `/about` | I5-About |
| `/content` | I6-ContentPage |

**نوافذ منبثقة (Sheets / Dialogs / Menus):**

| النافذة | فوق |
|---|---|
| B2-SortMenu (قائمة ترتيب) | الرئيسية |
| B3-Filter-* (فلتر العيادات) | الرئيسية |
| B5-OffersFilter* (فلتر العروض) | العروض |
| B6-OffersSort (قائمة ترتيب) | العروض |
| D2-Hours / D3-Address / D4-Insurance | صفحة العيادة |
| F1-Me / F1-Dependant (حجز الطوارئ) | صفحة العيادة |
| G2-CancelConfirm (تأكيد الإلغاء) | مواعيدي |
| G1-CancelToast (رسالة قصيرة بعد الإلغاء) | مواعيدي |
| I3-DeleteConfirm (تأكيد حذف الحساب) | الإعدادات |
| H5-RelationOpen (قائمة العلاقة) | إضافة مريض |
| X2-ReportPicker / X2-FilesPicker (إضافة ملف) | الحجز / إضافة مريض |
| X3-Permission / X3-Denied (صلاحية الكاميرا) | الحجز |

**حالات تفاعل داخل الشاشة (نفس المسار):**
- B1-Filtered
- B4-Offers-Filtered
- C1-Chips
- C2-*
- E3-Time / E3-Dependants
- G4-AllRead
- H3-Medical-Filled
- H5-Files
- I1-NotifOff

<!-- GENERATED:BUTTONS (gen_screens.py) -->
## الأزرار لكل شاشة (مولَّد من الديمو)

التبويبات السفلية محذوفة من الجدول: الرئيسية ← B1-Home · مواعيد ← G1-Upcoming · الملف الشخصي ← H1-Profile.

### A · الدخول وإنشاء الحساب

| الشاشة | الزر | إلى |
|---|---|---|
| A2-Login | هل نسيت كلمة السر؟ | A7-Email |
|  | تسجيل الدخول | B1-Home |
|  | الدخول بـ Apple | A4-Prefilled |
|  | الدخول بـ Google | A4-Prefilled |
|  | إنشاء حساب | A3-Empty |
| A3-Empty | الشروط والأحكام | I6-ContentPage |
|  | سياسة الخصوصية | I6-ContentPage |
|  | إنشاء حساب | A5-Waiting |
|  | تسجيل الدخول | A2-Login |
| A4-Prefilled | رجوع | A2-Login |
|  | الشروط والأحكام | I6-ContentPage |
|  | سياسة الخصوصية | I6-ContentPage |
|  | إنشاء حساب | A5-Waiting |
| A5-Waiting | رجوع | A3-Empty |
|  | رمز التحقق | A6-Notifications |
| A6-Notifications | تفعيل الإشعارات | B1-Home |
|  | لاحقاً | B1-Home |
| A7-Email | رجوع | A2-Login |
|  | إرسال | A7-Sent |
|  | تسجيل الدخول | A2-Login |
| A7-Sent | رجوع | A7-Email |
|  | تسجيل الدخول | A2-Login |

### B · الرئيسية

| الشاشة | الزر | إلى |
|---|---|---|
| B1-Home | الخريطة | C3-WithLocation |
|  | الإشعارات، يوجد جديد | G4-Notifications |
|  | ابحث عن طبيب، عيادة، أو خدمة | C1-BeforeTyping |
|  | موعدك الجاي الأحد ٦ ديسمبر ٥:٣٠ مساءً د. طبيب… | G1-Upcoming |
|  | إعلان عيادة تجريبية ٢ – فرع حولي احجز موعدك م… | D1-Clinic |
|  | عيادة تجريبية ٣ – فرع الجابرية | D1-Clinic |
|  | عرض الكل | B4-Offers |
|  | ٢٠٪ خصم تنظيف الأسنان عيادة تجريبية ١ – فرع ا… | D1-Clinic |
|  | ١٥٪ خصم تبييض الأسنان عيادة تجريبية ٢ – فرع ح… | D1-Clinic |
|  | ٢٥٪ خصم تقويم شفاف عيادة تجريبية ٥ – فرع الجه… | D1-Clinic |
|  | عيادة تجريبية ١ | D1-Clinic |
|  | عيادة تجريبية ٢ | D1-Clinic |
|  | عيادة تجريبية ٣ | D1-Clinic |
|  | عيادة تجريبية ٤ | D1-Clinic |
|  | عيادة تجريبية ٥ | D1-Clinic |
|  | عيادة تجريبية ٦ | D1-Clinic |
|  | فلتر | B3-Filter-Empty |
|  | ترتيب حسب | B2-SortMenu |
|  | عيادة تجريبية ١ – فرع السالمية خصم ٢٠٪ على تن… | D1-Clinic |
|  | عيادة تجريبية ٢ – فرع حولي خصم ١٥٪ على جلسة ت… | D1-Clinic |
|  | عيادة تجريبية ٣ – فرع الجابرية طوارئ ٢٤/٧ | D1-Clinic |
|  | عيادة تجريبية ٤ – فرع الفروانية | D1-Clinic |
|  | عيادة تجريبية ٥ – فرع الجهراء خصم ٢٥٪ على تقو… | D1-Clinic |
| B1-Filtered | الخريطة | C3-WithLocation |
|  | الإشعارات، يوجد جديد | G4-Notifications |
|  | (بدون نص) | C1-BeforeTyping |
|  | موعدك الجاي الأحد ٦ ديسمبر ٥:٣٠ مساءً د. طبيب… | G3-Confirmed |
|  | إعلان عيادة تجريبية ٢ – فرع حولي احجز موعدك م… | D1-Clinic |
|  | عيادة تجريبية ٣ – فرع الجابرية | D1-Clinic |
|  | عرض الكل | B4-Offers |
|  | ٢٠٪ خصم تنظيف الأسنان عيادة تجريبية ١ – فرع ا… | D1-Clinic |
|  | ١٥٪ خصم تبييض الأسنان عيادة تجريبية ٢ – فرع ح… | D1-Clinic |
|  | ٢٥٪ خصم تقويم شفاف عيادة تجريبية ٥ – فرع الجه… | D1-Clinic |
|  | عيادة تجريبية ١ | D1-Clinic |
|  | عيادة تجريبية ٢ | D1-Clinic |
|  | عيادة تجريبية ٣ | D1-Clinic |
|  | عيادة تجريبية ٤ | D1-Clinic |
|  | عيادة تجريبية ٥ | D1-Clinic |
|  | عيادة تجريبية ٦ | D1-Clinic |
|  | فلتر (٢) | B3-Filter-Selected |
|  | ترتيب حسب | B2-SortMenu |
|  | عيادة تجريبية ١ – فرع السالمية خصم ٢٠٪ على تن… | D1-Clinic |
|  | عيادة تجريبية ٥ – فرع الجهراء خصم ٢٥٪ على تقو… | D1-Clinic |
| B2-SortMenu | عيادة تجريبية ١ | D1-Clinic |
|  | عيادة تجريبية ٢ | D1-Clinic |
|  | عيادة تجريبية ٣ | D1-Clinic |
|  | عيادة تجريبية ٤ | D1-Clinic |
|  | عيادة تجريبية ٥ | D1-Clinic |
|  | عيادة تجريبية ٦ | D1-Clinic |
|  | فلتر | B3-Filter-Empty |
|  | من أ إلى ي | B1-Home |
|  | من ي إلى أ | B1-Home |
|  | أقرب العيادات | B1-Home |
|  | يوجد خصومات | B1-Home |
|  | عيادة تجريبية ١ – فرع السالمية خصم ٢٠٪ على تن… | D1-Clinic |
|  | عيادة تجريبية ٢ – فرع حولي خصم ١٥٪ على جلسة ت… | D1-Clinic |
|  | عيادة تجريبية ٣ – فرع الجابرية طوارئ ٢٤/٧ | D1-Clinic |
|  | عيادة تجريبية ٤ – فرع الفروانية | D1-Clinic |
|  | عيادة تجريبية ٥ – فرع الجهراء خصم ٢٥٪ على تقو… | D1-Clinic |
| B3-Filter-Empty | الخريطة | C3-WithLocation |
|  | الإشعارات، يوجد جديد | G4-Notifications |
|  | موعدك الجاي الأحد ٦ ديسمبر ٥:٣٠ مساءً د. طبيب… | G3-Confirmed |
|  | إعلان عيادة تجريبية ٢ – فرع حولي احجز موعدك م… | D1-Clinic |
|  | عيادة تجريبية ٣ – فرع الجابرية | D1-Clinic |
|  | عرض الكل | B4-Offers |
|  | ٢٠٪ خصم تنظيف الأسنان عيادة تجريبية ١ – فرع ا… | D1-Clinic |
|  | ١٥٪ خصم تبييض الأسنان عيادة تجريبية ٢ – فرع ح… | D1-Clinic |
|  | ٢٥٪ خصم تقويم شفاف عيادة تجريبية ٥ – فرع الجه… | D1-Clinic |
|  | عيادة تجريبية ١ | D1-Clinic |
|  | عيادة تجريبية ٢ | D1-Clinic |
|  | عيادة تجريبية ٣ | D1-Clinic |
|  | عيادة تجريبية ٤ | D1-Clinic |
|  | عيادة تجريبية ٥ | D1-Clinic |
|  | عيادة تجريبية ٦ | D1-Clinic |
|  | ترتيب حسب | B2-SortMenu |
|  | عيادة تجريبية ١ – فرع السالمية خصم ٢٠٪ على تن… | D1-Clinic |
|  | عيادة تجريبية ٢ – فرع حولي خصم ١٥٪ على جلسة ت… | D1-Clinic |
|  | عيادة تجريبية ٣ – فرع الجابرية طوارئ ٢٤/٧ | D1-Clinic |
|  | عيادة تجريبية ٤ – فرع الفروانية | D1-Clinic |
|  | عيادة تجريبية ٥ – فرع الجهراء خصم ٢٥٪ على تقو… | D1-Clinic |
|  | طوارئ ٢٤/٧ العيادات اللي فيها طوارئ بس | B3-Filter-Selected |
|  | يوجد خصومات | B3-Filter-Selected |
|  | يقبل التأمين اختار شركة التأمين | B3-Filter-InsOpen |
|  | عرض النتائج (٥) | B1-Filtered |
|  | فلتر مسح طوارئ ٢٤/٧ العيادات اللي فيها طوارئ … | B1-Home |
| B3-Filter-Selected | الخريطة | C3-WithLocation |
|  | الإشعارات، يوجد جديد | G4-Notifications |
|  | موعدك الجاي الأحد ٦ ديسمبر ٥:٣٠ مساءً د. طبيب… | G3-Confirmed |
|  | إعلان عيادة تجريبية ٢ – فرع حولي احجز موعدك م… | D1-Clinic |
|  | عيادة تجريبية ٣ – فرع الجابرية | D1-Clinic |
|  | عرض الكل | B4-Offers |
|  | ٢٠٪ خصم تنظيف الأسنان عيادة تجريبية ١ – فرع ا… | D1-Clinic |
|  | ١٥٪ خصم تبييض الأسنان عيادة تجريبية ٢ – فرع ح… | D1-Clinic |
|  | ٢٥٪ خصم تقويم شفاف عيادة تجريبية ٥ – فرع الجه… | D1-Clinic |
|  | عيادة تجريبية ١ | D1-Clinic |
|  | عيادة تجريبية ٢ | D1-Clinic |
|  | عيادة تجريبية ٣ | D1-Clinic |
|  | عيادة تجريبية ٤ | D1-Clinic |
|  | عيادة تجريبية ٥ | D1-Clinic |
|  | عيادة تجريبية ٦ | D1-Clinic |
|  | فلتر | B3-Filter-Empty |
|  | ترتيب حسب | B2-SortMenu |
|  | عيادة تجريبية ١ – فرع السالمية خصم ٢٠٪ على تن… | D1-Clinic |
|  | عيادة تجريبية ٢ – فرع حولي خصم ١٥٪ على جلسة ت… | D1-Clinic |
|  | عيادة تجريبية ٣ – فرع الجابرية طوارئ ٢٤/٧ | D1-Clinic |
|  | عيادة تجريبية ٤ – فرع الفروانية | D1-Clinic |
|  | عيادة تجريبية ٥ – فرع الجهراء خصم ٢٥٪ على تقو… | D1-Clinic |
|  | مسح | B3-Filter-Empty |
|  | يقبل التأمين اختار شركة التأمين | B3-Filter-InsOpen |
|  | عرض النتائج (٢) | B1-Filtered |
|  | فلتر مسح طوارئ ٢٤/٧ العيادات اللي فيها طوارئ … | B1-Home |
| B3-Filter-InsOpen | الخريطة | C3-WithLocation |
|  | الإشعارات، يوجد جديد | G4-Notifications |
|  | موعدك الجاي الأحد ٦ ديسمبر ٥:٣٠ مساءً د. طبيب… | G3-Confirmed |
|  | إعلان عيادة تجريبية ٢ – فرع حولي احجز موعدك م… | D1-Clinic |
|  | عيادة تجريبية ٣ – فرع الجابرية | D1-Clinic |
|  | عرض الكل | B4-Offers |
|  | ٢٠٪ خصم تنظيف الأسنان عيادة تجريبية ١ – فرع ا… | D1-Clinic |
|  | ١٥٪ خصم تبييض الأسنان عيادة تجريبية ٢ – فرع ح… | D1-Clinic |
|  | ٢٥٪ خصم تقويم شفاف عيادة تجريبية ٥ – فرع الجه… | D1-Clinic |
|  | عيادة تجريبية ١ | D1-Clinic |
|  | عيادة تجريبية ٢ | D1-Clinic |
|  | عيادة تجريبية ٣ | D1-Clinic |
|  | عيادة تجريبية ٤ | D1-Clinic |
|  | عيادة تجريبية ٥ | D1-Clinic |
|  | عيادة تجريبية ٦ | D1-Clinic |
|  | فلتر | B3-Filter-Empty |
|  | ترتيب حسب | B2-SortMenu |
|  | عيادة تجريبية ١ – فرع السالمية خصم ٢٠٪ على تن… | D1-Clinic |
|  | عيادة تجريبية ٢ – فرع حولي خصم ١٥٪ على جلسة ت… | D1-Clinic |
|  | عيادة تجريبية ٣ – فرع الجابرية طوارئ ٢٤/٧ | D1-Clinic |
|  | عيادة تجريبية ٤ – فرع الفروانية | D1-Clinic |
|  | عيادة تجريبية ٥ – فرع الجهراء خصم ٢٥٪ على تقو… | D1-Clinic |
|  | مسح | B3-Filter-Empty |
|  | طوارئ ٢٤/٧ العيادات اللي فيها طوارئ بس | B3-Filter-Selected |
|  | يوجد خصومات | B3-Filter-Selected |
|  | عرض النتائج (٥) | B1-Filtered |
|  | فلتر مسح طوارئ ٢٤/٧ العيادات اللي فيها طوارئ … | B1-Home |
| B4-Offers | رجوع | B1-Home |
|  | فلتر | B5-OffersFilter |
|  | ترتيب: ينتهي قريب | B6-OffersSort |
|  | ٢٠٪ خصم تنظيف الأسنان عيادة تجريبية ١ – فرع ا… | D1-Clinic |
|  | ١٥٪ خصم تبييض الأسنان عيادة تجريبية ٢ – فرع ح… | D1-Clinic |
|  | ٢٥٪ خصم تقويم شفاف عيادة تجريبية ٥ – فرع الجه… | D1-Clinic |
|  | ١٠٪ خصم حشوة تجميلية عيادة تجريبية ١ – فرع ال… | D1-Clinic |
|  | ٣٠٪ خصم جلسة تنظيف وفحص للمرضى الجدد عيادة تج… | D1-Clinic |
| B4-Offers-Filtered | رجوع | B1-Home |
|  | فلتر (٢) | B5-OffersFilter |
|  | ترتيب: ينتهي قريب | B6-OffersSort |
|  | تقويم الأسنان | B4-Offers |
|  | تنظيف الأسنان | B4-Offers |
|  | ٢٠٪ خصم تنظيف الأسنان عيادة تجريبية ١ – فرع ا… | D1-Clinic |
|  | ٢٥٪ خصم تقويم شفاف عيادة تجريبية ٥ – فرع الجه… | D1-Clinic |
| B4-Offers-FromClinic | رجوع | D1-Clinic |
|  | فلتر (١) | B5-OffersFilter |
|  | ترتيب: ينتهي قريب | B6-OffersSort |
|  | عيادة تجريبية ١ | B4-Offers |
|  | ٢٠٪ خصم تنظيف الأسنان عيادة تجريبية ١ – فرع ا… | D1-Clinic |
|  | ١٠٪ خصم حشوة تجميلية عيادة تجريبية ١ – فرع ال… | D1-Clinic |
|  | ١٥٪ خصم تركيب تاج عيادة تجريبية ١ – فرع السال… | D1-Clinic |
| B5-OffersFilter | رجوع | B4-Offers |
|  | العيادة | B5-OffersFilter-Open |
|  | التخصصات | B5-OffersFilter-Open |
|  | الخدمات | B5-OffersFilter-Open |
|  | عرض النتائج (٥) | B4-Offers-Filtered |
|  | فلتر العروض مسح العيادة التخصصات الخدمات عرض … | B4-Offers |
| B5-OffersFilter-Open | رجوع | B4-Offers |
|  | مسح | B5-OffersFilter |
|  | عرض النتائج (١) | B4-Offers-Filtered |
|  | فلتر العروض مسح العيادة التخصصات ١ تقويم الأس… | B4-Offers |
| B6-OffersSort | رجوع | B4-Offers |
|  | الأعلى خصم | B4-Offers |
|  | الأقل خصم | B4-Offers |
|  | ينتهي قريب | B4-Offers |

### C · البحث والخريطة

| الشاشة | الزر | إلى |
|---|---|---|
| C1-BeforeTyping | رجوع | B1-Home |
|  | ابحث عن طبيب، عيادة، أو خدمة | C1-AllTypes |
|  | فلتر | C2-Closed |
| C1-AllTypes | رجوع | C1-BeforeTyping |
|  | فلتر | C2-Closed |
|  | طبيب د. طبيب تجريبي ١ | E2-Doctor |
|  | طبيب د. طبيبة تجريبية ٢ | E2-Doctor |
|  | عيادة مركز أسنان تجريبي – فرع شرق | D1-Clinic |
|  | تخصص طب الأسنان العام | E1-Doctors |
|  | تخصص طب أسنان الأطفال | E1-Doctors |
|  | خدمة تنظيف الأسنان التخصص: طب الأسنان العام | E1-Doctors |
| C1-Chips | رجوع | B1-Home |
|  | فلتر (٣) | C2-Closed |
|  | تقويم الأسنان | C1-AllTypes |
|  | شركة تأمين تجريبية ١ | C1-AllTypes |
|  | طبيبة | C1-AllTypes |
|  | طبيب د. طبيبة تجريبية ٢ | E2-Doctor |
|  | طبيب د. طبيبة تجريبية ٤ | E2-Doctor |
| C2-Closed | رجوع | C1-AllTypes |
|  | التخصصات | C2-Typing |
|  | العيادة | C2-Typing |
|  | الخدمات | C2-Typing |
|  | التأمين | C2-Insurance |
|  | طبيب | C2-Switches |
|  | طبيبة | C2-Switches |
|  | طوارئ ٢٤/٧ | C2-Switches |
|  | يوجد خصومات | C2-Switches |
|  | عرض النتائج (٦) | C1-AllTypes |
|  | فلتر مسح التخصصات العيادة الخدمات التأمين طبي… | C1-AllTypes |
| C2-Typing | رجوع | C1-AllTypes |
|  | مسح | C2-Closed |
|  | التأمين | C2-Insurance |
|  | طبيب | C2-Switches |
|  | طبيبة | C2-Switches |
|  | طوارئ ٢٤/٧ | C2-Switches |
|  | يوجد خصومات | C2-Switches |
|  | عرض النتائج (٦) | C1-Chips |
|  | فلتر مسح التخصصات تقويم الأسنان العيادة الخدم… | C1-AllTypes |
| C2-Insurance | رجوع | C1-AllTypes |
|  | مسح | C2-Closed |
|  | التخصصات | C2-Typing |
|  | العيادة | C2-Typing |
|  | الخدمات | C2-Typing |
|  | طبيب | C2-Switches |
|  | طبيبة | C2-Switches |
|  | طوارئ ٢٤/٧ | C2-Switches |
|  | يوجد خصومات | C2-Switches |
|  | عرض النتائج (٦) | C1-Chips |
|  | فلتر مسح التخصصات العيادة الخدمات التأمين شرك… | C1-AllTypes |
| C2-Switches | رجوع | C1-AllTypes |
|  | مسح | C2-Closed |
|  | التخصصات | C2-Typing |
|  | العيادة | C2-Typing |
|  | الخدمات | C2-Typing |
|  | التأمين ١ | C2-Insurance |
|  | عرض النتائج (٢) | C1-Chips |
|  | فلتر مسح التخصصات العيادة الخدمات التأمين ١ ط… | C1-AllTypes |
| C3-WithLocation | عيادة تجريبية ١ – فرع السالمية | C3-PinSelected |
|  | عيادة تجريبية ٢ – فرع حولي | C3-PinSelected |
|  | عيادة تجريبية ٣ – فرع الجابرية | C3-PinSelected |
|  | عيادة تجريبية ٤ – فرع الفروانية | C3-PinSelected |
|  | رجوع | B1-Home |
| C3-PinSelected | رجوع | B1-Home |
|  | حدد موقعي | C3-WithLocation |
|  | عيادة تجريبية ١ – فرع السالمية السالمية | D1-Clinic |

### D · صفحة العيادة

| الشاشة | الزر | إلى |
|---|---|---|
| D1-Clinic | رجوع | B1-Home |
|  | العنوان | D3-Address |
|  | الأوقات | D2-Hours |
|  | التأمين | D4-Insurance-Short |
|  | احجز الحين | F1-Me |
|  | عرض الكل (٤) | B4-Offers-FromClinic |
|  | ٢٠٪ خصم تنظيف الأسنان من ١ ديسمبر إلى ١٠ ديسم… | B4-Offers-FromClinic |
|  | ١٥٪ خصم تركيب تاج من ١ ديسمبر إلى ٢٠ يناير · … | B4-Offers-FromClinic |
|  | ١٠٪ خصم جلسة تنظيف وفحص للمرضى الجدد من ٤ ديس… | B4-Offers-FromClinic |
|  | اختر الطبيب | E1-Doctors |
| D2-Hours | رجوع | B1-Home |
|  | العنوان | D3-Address |
|  | التأمين | D4-Insurance-Short |
|  | احجز الحين | F1-Me |
|  | عرض الكل (٤) | B4-Offers-FromClinic |
|  | ٢٠٪ خصم تنظيف الأسنان من ١ ديسمبر إلى ١٠ ديسم… | B4-Offers-FromClinic |
|  | ١٥٪ خصم تركيب تاج من ١ ديسمبر إلى ٢٠ يناير · … | B4-Offers-FromClinic |
|  | ١٠٪ خصم جلسة تنظيف وفحص للمرضى الجدد من ٤ ديس… | B4-Offers-FromClinic |
|  | اختر الطبيب | E1-Doctors |
|  | إغلاق | D1-Clinic |
|  | أوقات العمل السبت ٩:٠٠ صباحاً – ١:٠٠ مساءً ٤:… | D1-Clinic |
| D3-Address | رجوع | B1-Home |
|  | الأوقات | D2-Hours |
|  | التأمين | D4-Insurance-Short |
|  | احجز الحين | F1-Me |
|  | عرض الكل (٤) | B4-Offers-FromClinic |
|  | ٢٠٪ خصم تنظيف الأسنان من ١ ديسمبر إلى ١٠ ديسم… | B4-Offers-FromClinic |
|  | ١٥٪ خصم تركيب تاج من ١ ديسمبر إلى ٢٠ يناير · … | B4-Offers-FromClinic |
|  | ١٠٪ خصم جلسة تنظيف وفحص للمرضى الجدد من ٤ ديس… | B4-Offers-FromClinic |
|  | اختر الطبيب | E1-Doctors |
|  | إغلاق | D1-Clinic |
|  | العنوان السالمية، شارع تجريبي ١، قطعة ٣، مبنى… | D1-Clinic |
| D4-Insurance-Short | رجوع | B1-Home |
|  | العنوان | D3-Address |
|  | الأوقات | D2-Hours |
|  | احجز الحين | F1-Me |
|  | عرض الكل (٤) | B4-Offers-FromClinic |
|  | ٢٠٪ خصم تنظيف الأسنان من ١ ديسمبر إلى ١٠ ديسم… | B4-Offers-FromClinic |
|  | ١٥٪ خصم تركيب تاج من ١ ديسمبر إلى ٢٠ يناير · … | B4-Offers-FromClinic |
|  | ١٠٪ خصم جلسة تنظيف وفحص للمرضى الجدد من ٤ ديس… | B4-Offers-FromClinic |
|  | اختر الطبيب | E1-Doctors |
|  | إغلاق | D1-Clinic |
|  | شركات التأمين المقبولة شركة تأمين تجريبية ١ ش… | D1-Clinic |

### E · الحجز العادي

| الشاشة | الزر | إلى |
|---|---|---|
| E1-Doctors | رجوع | D1-Clinic |
|  | احجز الآن | E3-Day |
|  | عن الطبيب | E2-Doctor |
| E2-Doctor | رجوع | E1-Doctors |
|  | احجز موعد الآن | E3-Day |
| E3-Day | رجوع | E1-Doctors |
|  | مساءً | E3-Time |
|  | ٩:٠٠ | E3-Time |
|  | ٩:٤٥ | E3-Time |
|  | ١٠:١٠ | E3-Time |
|  | ١١:٠٠ | E3-Time |
|  | ١١:٤٠ | E3-Time |
|  | أنا | E3-Time |
|  | مريض تابع | E3-Dependants |
|  | إضافة تقرير طبي | X2-ReportPicker |
| E3-Time | رجوع | E1-Doctors |
|  | الجمعة ٤ | E3-Day |
|  | السبت ٥ | E3-Day |
|  | الأحد ٦ | E3-Day |
|  | الاثنين ٧ | E3-Day |
|  | الثلاثاء ٨ | E3-Day |
|  | الأربعاء ٩ | E3-Day |
|  | الخميس ١٠ | E3-Day |
|  | صباحاً | E3-Day |
|  | مريض تابع | E3-Dependants |
|  | التالي | E4-Summary |
| E3-Dependants | رجوع | E1-Doctors |
|  | الجمعة ٤ | E3-Day |
|  | السبت ٥ | E3-Day |
|  | الأحد ٦ | E3-Day |
|  | الاثنين ٧ | E3-Day |
|  | الثلاثاء ٨ | E3-Day |
|  | الأربعاء ٩ | E3-Day |
|  | الخميس ١٠ | E3-Day |
|  | صباحاً | E3-Day |
|  | مساءً | E3-Time |
|  | ٤:٠٠ | E3-Time |
|  | ٤:٣٠ | E3-Time |
|  | ٥:٣٠ | E3-Time |
|  | ٦:٠٠ | E3-Time |
|  | ٧:١٠ | E3-Time |
|  | ٧:٤٥ | E3-Time |
|  | ٨:٣٠ | E3-Time |
|  | أنا | E3-Time |
|  | إضافة مريض جديد | H5-AddPatient-Booking |
|  | إضافة تقرير طبي | X2-ReportPicker |
|  | التالي | E4-Summary-Dependant |
| E4-Summary | رجوع | E3-Time |
|  | تأكيد الحجز | E5-Success |
| E4-Summary-Dependant | رجوع | E3-Dependants |
|  | تأكيد الحجز | E5-Success |
| E5-Success | اذهب إلى المواعيد | G1-Upcoming |

### F · حجز الطوارئ

| الشاشة | الزر | إلى |
|---|---|---|
| F1-Me | رجوع | D1-Clinic |
|  | العنوان | D3-Address |
|  | الأوقات | D2-Hours |
|  | التأمين | D4-Insurance-Short |
|  | عرض الكل (٤) | B4-Offers-FromClinic |
|  | ٢٠٪ خصم تنظيف الأسنان من ١ ديسمبر إلى ١٠ ديسم… | B4-Offers-FromClinic |
|  | ١٥٪ خصم تركيب تاج من ١ ديسمبر إلى ٢٠ يناير · … | B4-Offers-FromClinic |
|  | ١٠٪ خصم جلسة تنظيف وفحص للمرضى الجدد من ٤ ديس… | B4-Offers-FromClinic |
|  | اختر الطبيب | E1-Doctors |
|  | إغلاق | D1-Clinic |
|  | مريض تابع تجريبي ١ أبناء | F1-Dependant |
|  | مريض تابع تجريبي ٢ أم | F1-Dependant |
|  | إضافة مريض جديد | H5-AddPatient-Emergency |
|  | حجز | F2-Summary |
|  | حجز طوارئ عيادة تجريبية ١ – فرع السالمية الحج… | D1-Clinic |
| F1-Dependant | رجوع | D1-Clinic |
|  | العنوان | D3-Address |
|  | الأوقات | D2-Hours |
|  | التأمين | D4-Insurance-Short |
|  | احجز الحين | F1-Me |
|  | عرض الكل (٤) | B4-Offers-FromClinic |
|  | ٢٠٪ خصم تنظيف الأسنان من ١ ديسمبر إلى ١٠ ديسم… | B4-Offers-FromClinic |
|  | ١٥٪ خصم تركيب تاج من ١ ديسمبر إلى ٢٠ يناير · … | B4-Offers-FromClinic |
|  | ١٠٪ خصم جلسة تنظيف وفحص للمرضى الجدد من ٤ ديس… | B4-Offers-FromClinic |
|  | اختر الطبيب | E1-Doctors |
|  | إغلاق | D1-Clinic |
|  | أنا | F1-Me |
|  | إضافة مريض جديد | H5-AddPatient-Emergency |
|  | حجز | F2-Summary |
|  | حجز طوارئ عيادة تجريبية ١ – فرع السالمية الحج… | D1-Clinic |
| F2-Summary | تأكيد الحجز | F3-GoToClinic |
|  | رجوع | F1-Me |
| F3-GoToClinic | رجوع | B1-Home |
|  | اذهب إلى المواعيد | G1-Upcoming |

### G · مواعيدي والإشعارات

| الشاشة | الزر | إلى |
|---|---|---|
| G1-Upcoming | مكتمل | G1-Completed |
|  | تم الإلغاء | G1-Cancelled |
|  | إلغاء | G2-CancelConfirm |
| G1-CancelToast | القادمة | G1-Upcoming |
|  | مكتمل | G1-Completed |
|  | تم الإلغاء | G1-Cancelled |
|  | إلغاء | G2-CancelConfirm |
| G1-Cancelled | القادمة | G1-Upcoming |
|  | مكتمل | G1-Completed |
| G1-Completed | القادمة | G1-Upcoming |
|  | تم الإلغاء | G1-Cancelled |
| G2-CancelConfirm | إلغاء الموعد | G1-CancelToast |
|  | رجوع | G1-Upcoming |
| G3-Confirmed | رجوع | G4-Notifications |
| G3-YouCancelled | رجوع | G4-Notifications |
| G4-Notifications | رجوع | B1-Home |
|  | اقرأ الكل | G4-AllRead |
|  | تم تأكيد حجزك موعدك رقم ١٢٤٨ يوم الأحد ٦ ديسم… | G3-Confirmed |
|  | موعدك بعد ساعتين مرحبا مريم، موعدك اليوم الخم… | G3-Confirmed |
|  | تذكير بموعدك مرحبا مريم، موعدك غداً الخميس ٣ … | G3-Confirmed |
|  | عنوان تجريبي من الإدارة نص تجريبي تكتبه الإدا… | B1-Home |
|  | تم إلغاء الموعد موعدك رقم ١٢١٥ يوم الأربعاء ٢… | G3-YouCancelled |
|  | تم إلغاء الموعد موعدك رقم ١١٩٨ يوم الخميس ١٥ … | I4-PendingDeletion |
| G4-AllRead | رجوع | B1-Home |
|  | تم تأكيد حجزك موعدك رقم ١٢٤٨ يوم الأحد ٦ ديسم… | G3-Confirmed |
|  | موعدك بعد ساعتين مرحبا مريم، موعدك اليوم الخم… | G3-Confirmed |
|  | تذكير بموعدك مرحبا مريم، موعدك غداً الخميس ٣ … | G3-Confirmed |
|  | عنوان تجريبي من الإدارة نص تجريبي تكتبه الإدا… | B1-Home |
|  | تم إلغاء الموعد موعدك رقم ١٢١٥ يوم الأربعاء ٢… | G3-YouCancelled |
|  | تم إلغاء الموعد موعدك رقم ١١٩٨ يوم الخميس ١٥ … | I4-PendingDeletion |

### H · الملف الشخصي والمرضى التابعون

| الشاشة | الزر | إلى |
|---|---|---|
| H5-AddPatient | رجوع | H4-Patients |
|  | اختر | H5-RelationOpen |
|  | إضافة ملفات طبية | X2-FilesPicker |
|  | حفظ | H4-Patients |
| H5-RelationOpen | رجوع | H4-Patients |
|  | أبناء | H5-Files |
|  | إضافة ملفات طبية | X2-FilesPicker |
| H5-Files | رجوع | H4-Patients |
|  | أبناء | H5-RelationOpen |
|  | إضافة ملفات طبية | X2-FilesPicker |
|  | حفظ | H4-Patients |
| H1-Profile | تعديل الملف الشخصي | H2-EditProfile |
|  | الملف الطبي | H3-Medical-Empty |
|  | مريض آخر | H4-Patients |
|  | مواعيدي شوف تفاصيل مواعيدك | G1-Completed |
|  | إشعارات ٢ | G4-Notifications |
|  | الإعدادات | I1-Settings |
|  | حول التطبيق | I5-About |
|  | تسجيل خروج | A2-Login |
| H2-EditProfile | رجوع | H1-Profile |
|  | تحديث | H1-Profile |
| H3-Medical-Empty | رجوع | H1-Profile |
|  | نعم | H3-Medical-Filled |
|  | لا | H3-Medical-Filled |
|  | إضافة ملفات طبية | H3-Medical-Filled |
| H3-Medical-Filled | رجوع | H1-Profile |
| H4-Patients | رجوع | H1-Profile |
|  | مريض تابع تجريبي ١ أبناء | H6-PatientData |
|  | مريض تابع تجريبي ٢ أم | H6-PatientData |
|  | إضافة مريض | H5-AddPatient |
| H6-PatientData | رجوع | H4-Patients |
|  | إضافة ملفات طبية | X2-FilesPicker |
|  | حفظ | H4-Patients |
| H5-AddPatient-Booking | رجوع | E3-Dependants |
|  | اختر | H5-RelationOpen |
|  | إضافة ملفات طبية | X2-FilesPicker |
|  | حفظ | E3-Dependants |
| H5-AddPatient-Emergency | رجوع | F1-Me |
|  | اختر | H5-RelationOpen |
|  | إضافة ملفات طبية | X2-FilesPicker |
|  | حفظ | F1-Dependant |

### I · الإعدادات والحساب

| الشاشة | الزر | إلى |
|---|---|---|
| I1-Settings | رجوع | H1-Profile |
|  | English | I1-Settings-EN |
|  | الإشعارات | I1-NotifOff |
|  | تغيير كلمة المرور | I2-ChangePassword |
|  | حذف الحساب | I3-DeleteConfirm |
| I1-NotifOff | رجوع | H1-Profile |
|  | العربية | I1-Settings |
|  | English | I1-Settings-EN |
|  | الإشعارات | I1-Settings |
|  | تغيير كلمة المرور | I2-ChangePassword |
|  | حذف الحساب | I3-DeleteConfirm |
| I1-Settings-EN | Back | H1-Profile |
|  | العربية | I1-Settings |
|  | Change password | I2-ChangePassword |
|  | Delete account | I3-DeleteConfirm |
| I2-ChangePassword | رجوع | I1-Settings |
|  | تغيير كلمة المرور | I1-Settings |
| I3-DeleteConfirm | تأكيد طلب الحذف | I4-PendingDeletion |
|  | رجوع | I1-Settings |
| I4-PendingDeletion | استرجاع الحساب | B1-Home |
|  | تسجيل الخروج | A2-Login |
| I5-About | رجوع | H1-Profile |
|  | سياسة الخصوصية | I6-ContentPage |
|  | الشروط والأحكام | I6-ContentPage |
|  | المساعدة والدعم | I6-ContentPage |
|  | سياسة الإلغاء | I6-ContentPage |
|  | طلب حذف البيانات | I3-DeleteConfirm |
|  | من نحن | I6-ContentPage |
| I6-ContentPage | رجوع | I5-About |

### X · الأنماط المشتركة

| الشاشة | الزر | إلى |
|---|---|---|
| X2-ReportPicker | رجوع | E3-Day |
|  | إغلاق | E3-Day |
|  | ألبوم الصور | E3-Time |
|  | الملفات | E3-Time |
|  | الكاميرا | X3-Permission |
|  | إضافة تقرير طبي ألبوم الصور الملفات الكاميرا … | E3-Day |
| X3-Permission | عدم السماح | X3-Denied |
|  | سماح | E3-Time |
| X3-Denied | رجوع | E1-Doctors |
|  | الجمعة ٤ | E3-Day |
|  | السبت ٥ | E3-Day |
|  | الأحد ٦ | E3-Day |
|  | الاثنين ٧ | E3-Day |
|  | الثلاثاء ٨ | E3-Day |
|  | الأربعاء ٩ | E3-Day |
|  | الخميس ١٠ | E3-Day |
|  | صباحاً | E3-Day |
|  | مساءً | E3-Time |
|  | ٤:٠٠ | E3-Time |
|  | ٤:٣٠ | E3-Time |
|  | ٥:٣٠ | E3-Time |
|  | ٦:٠٠ | E3-Time |
|  | ٧:١٠ | E3-Time |
|  | ٧:٤٥ | E3-Time |
|  | ٨:٣٠ | E3-Time |
|  | أنا | E3-Time |
|  | مريض تابع | E3-Dependants |
|  | إضافة تقرير طبي | X2-ReportPicker |
|  | التالي | E4-Summary |
| X2-FilesPicker | رجوع | H5-AddPatient |
|  | إغلاق | H5-AddPatient |
|  | ألبوم الصور | H5-Files |
|  | الملفات | H5-Files |
|  | الكاميرا | H5-Files |
|  | إضافة ملفات طبية ألبوم الصور الملفات الكاميرا… | H5-AddPatient |

<!-- /GENERATED:BUTTONS -->

## وسائط الروابط بعد ربط الـ API

المعرّفات حقيقية (أرقام السيرفر) وتمر في الرابط. إن غاب `clinic` تُستعمل بيانات الديمو (`c1`).

| المسار | الوسائط |
|---|---|
| `/clinic` | `id` = رقم الفرع |
| `/doctors` | `clinic` + `deptId` (رقم القسم) + `dept` (اسمه للعنوان) |
| `/doctor` | `clinic` + `id` (الطبيب) + `deptId` + `dept` |
| `/booking` | `clinic` + `doctor` + `deptId` + `dept` |
| `/booking/summary` | `extra`: `BookingDraft`. يرجع `true` إذا انحجز الوقت (يعيد النموذج تحميل الأوقات) |
| `/booking/success` | `extra`: `(BookingDraft, رقم الموعد)` |
| `/emergency/summary` | `extra`: `EmergencyDraft` |
| `/emergency/success` | `extra`: `(EmergencyDraft, EmergencyReceipt)` |
| `/patients/add` · `/patients/data` | يرجعان `true` عند الحفظ، فتُحدَّث القائمة التي فتحتهما (المرضى، الحجز، الطوارئ) |
