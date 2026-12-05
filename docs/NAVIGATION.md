# خريطة التنقل: تطبيق المرضى

المصدر: الروابط داخل ملفات [demo/](demo/)، مستخرجة آلياً في [demo-links.json](demo-links.json).

## القاعدة
- **التنقل مطابق للديمو حرفياً.** لا نضيف أي رابط غير موجود فيه.
- أي زر لا يملك رابطاً في الديمو يبقى ظاهراً في الواجهة، لكن **بدون أي فعل**: لا تنقل ولا رسالة.
- **أمثلة على أزرار بلا فعل:**
  - الترتيب والفلتر في الرئيسية والعروض.
  - ساعات العمل والعنوان والتأمين في صفحة العيادة.
  - الضغط على كرت الموعد.
  - أزرار الحفظ في H2 وH3 وH6 وI2.
  - إضافة تقرير أو ملفات.
- **التفاعل داخل الشاشة نفسها مسموح، لأنه ليس تنقلاً:** اختيار وقت أو يوم، اختيار «أنا» أو «مريض تابع»، فتح قائمة العلاقة في H5، والكتابة في الحقول.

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

**نوافذ منبثقة (Sheets / Dialogs):**
- F1-Me / F1-Dependant: حجز الطوارئ، فوق صفحة العيادة.
- G2-CancelConfirm: تأكيد الإلغاء.
- G1-CancelToast: رسالة قصيرة بعد الإلغاء.
- I3-DeleteConfirm: تأكيد حذف الحساب.
- H5-RelationOpen: قائمة العلاقة داخل استمارة إضافة مريض.

## الأزرار لكل شاشة (من الديمو فقط)

### A · الدخول
| الشاشة | الزر | إلى |
|---|---|---|
| A2-Login | تسجيل الدخول | B1-Home |
| | الدخول بـ Apple / Google | A4-Prefilled |
| | إنشاء حساب | A3-Empty |
| | هل نسيت كلمة السر؟ | A7-Email |
| A3-Empty | إنشاء حساب | A5-Waiting |
| | تسجيل الدخول | A2-Login |
| | الشروط والأحكام / سياسة الخصوصية | I6-ContentPage |
| A4-Prefilled | إنشاء حساب | A5-Waiting |
| | رجوع | A2-Login |
| | الشروط / الخصوصية | I6-ContentPage |
| A5-Waiting | رمز التحقق (عند الإدخال) | A6-Notifications |
| | رجوع | A3-Empty |
| A6-Notifications | تفعيل الإشعارات / لاحقاً | B1-Home |
| A7-Email | إرسال | A7-Sent |
| | تسجيل الدخول / رجوع | A2-Login |
| A7-Sent | تسجيل الدخول | A2-Login |
| | رجوع | A7-Email |

### B · الرئيسية والعروض
| الشاشة | الزر | إلى |
|---|---|---|
| B1-Home | خانة البحث | C1-BeforeTyping |
| | الخريطة | C3-WithLocation |
| | الجرس (الإشعارات) | G4-Notifications |
| | كرت «موعدك الجاي» | G1-Upcoming |
| | البنر، وبطاقات العيادات، و«الأكثر بحثاً»، والعروض | D1-Clinic |
| | عرض الكل (العروض) | B4-Offers |
| B4-Offers | بطاقة عرض | D1-Clinic |
| | رجوع | B1-Home |
| B4-Offers-FromClinic | بطاقة عرض | D1-Clinic |
| | رجوع | D1-Clinic |

### C · البحث والخريطة
| الشاشة | الزر | إلى |
|---|---|---|
| C1-BeforeTyping | خانة البحث | C1-AllTypes |
| | رجوع | B1-Home |
| C1-AllTypes | طبيب | E2-Doctor |
| | عيادة | D1-Clinic |
| | تخصص / خدمة | E1-Doctors |
| | فلتر | C2-Closed |
| | رجوع | C1-BeforeTyping |
| C2-Closed | عرض النتائج (٦) / رجوع | C1-AllTypes |
| C3-WithLocation | نقطة فرع | C3-PinSelected |
| | رجوع | B1-Home |
| C3-PinSelected | بطاقة الفرع | D1-Clinic |
| | رجوع | B1-Home |

### D · العيادة
| الشاشة | الزر | إلى |
|---|---|---|
| D1-Clinic | اختر الطبيب | E1-Doctors |
| | احجز الحين | F1-Me |
| | عرض الكل (٤) / بطاقة عرض | B4-Offers-FromClinic |
| | رجوع | B1-Home |

### E · الحجز العادي
| الشاشة | الزر | إلى |
|---|---|---|
| E1-Doctors | احجز الآن | E3-Day |
| | عن الطبيب | E2-Doctor |
| | رجوع | D1-Clinic |
| E2-Doctor | احجز موعد الآن | E3-Day |
| | رجوع | E1-Doctors |
| E3-Day | وقت متاح | E3-Time |
| | مريض تابع | E3-Dependants |
| | رجوع | E1-Doctors |
| E3-Time | التالي | E4-Summary |
| | مريض تابع | E3-Dependants |
| E3-Dependants | أنا | E3-Time |
| | إضافة مريض جديد | H5-AddPatient-Booking |
| | التالي | E4-Summary-Dependant |
| E4-Summary | تأكيد الحجز | E5-Success |
| | رجوع | E3-Time |
| E4-Summary-Dependant | تأكيد الحجز | E5-Success |
| | رجوع | E3-Dependants |
| E5-Success | اذهب إلى المواعيد | G1-Upcoming |

### F · حجز الطوارئ
| الشاشة | الزر | إلى |
|---|---|---|
| F1-Me | مريض تابع | F1-Dependant |
| | إضافة مريض جديد | H5-AddPatient-Emergency |
| | حجز | F2-Summary |
| | إغلاق / رجوع | D1-Clinic |
| | عرض الكل / عرض | B4-Offers-FromClinic |
| F1-Dependant | أنا | F1-Me |
| | (باقي الأزرار مثل F1-Me) | |
| F2-Summary | تأكيد الحجز | F3-GoToClinic |
| | رجوع | F1-Me |
| F3-GoToClinic | اذهب إلى المواعيد | G1-Upcoming |
| | رجوع | B1-Home |

### G · مواعيدي والإشعارات
| الشاشة | الزر | إلى |
|---|---|---|
| G1-Upcoming | مكتمل / تم الإلغاء | G1-Completed / G1-Cancelled |
| | إلغاء | G2-CancelConfirm |
| G1-Completed | القادمة / تم الإلغاء | G1-Upcoming / G1-Cancelled |
| G1-Cancelled | القادمة / مكتمل | G1-Upcoming / G1-Completed |
| G2-CancelConfirm | إلغاء الموعد | G1-CancelToast |
| | رجوع | G1-Upcoming |
| G1-CancelToast | مكتمل / تم الإلغاء | G1-Completed / G1-Cancelled |
| G4-Notifications | اقرأ الكل | G4-AllRead |
| | تأكيد حجز / تذكير ساعتين / تذكير بموعد | G3-Confirmed |
| | إشعار الإدارة | B1-Home |
| | تم إلغاء الموعد (١٢١٥) | G3-YouCancelled |
| | تم إلغاء الموعد (١١٩٨) | I4-PendingDeletion (كما في الديمو) |
| | رجوع | B1-Home |
| G4-AllRead | نفس روابط G4 | |
| G3-Confirmed / G3-YouCancelled | رجوع | G4-Notifications |

### H · الملف الشخصي والتابعون
| الشاشة | الزر | إلى |
|---|---|---|
| H1-Profile | تعديل الملف الشخصي | H2-EditProfile |
| | الملف الطبي | H3-Medical-Empty |
| | مريض آخر | H4-Patients |
| | مواعيدي | G1-Completed |
| | إشعارات | G4-Notifications |
| | الإعدادات | I1-Settings |
| | حول التطبيق | I5-About |
| | تسجيل خروج | A2-Login |
| H2-EditProfile / H3-Medical-Empty | رجوع | H1-Profile |
| H4-Patients | مريض تابع | H6-PatientData |
| | إضافة مريض | H5-AddPatient |
| | رجوع | H1-Profile |
| H5-AddPatient | حفظ / رجوع | H4-Patients |
| H5-AddPatient-Booking | حفظ / رجوع | E3-Dependants |
| H5-AddPatient-Emergency | حفظ | F1-Dependant |
| | رجوع | F1-Me |
| H6-PatientData | رجوع | H4-Patients |

### I · الإعدادات
| الشاشة | الزر | إلى |
|---|---|---|
| I1-Settings | تغيير كلمة المرور | I2-ChangePassword |
| | حذف الحساب | I3-DeleteConfirm |
| | English | (مؤجل مع نسخة EN، بلا فعل حالياً) |
| | رجوع | H1-Profile |
| I2-ChangePassword | رجوع | I1-Settings |
| I3-DeleteConfirm | تأكيد طلب الحذف | I4-PendingDeletion |
| | رجوع | I1-Settings |
| I4-PendingDeletion | استرجاع الحساب | B1-Home |
| | تسجيل الخروج | A2-Login |
| I5-About | الخصوصية / الشروط / المساعدة / سياسة الإلغاء / من نحن | I6-ContentPage |
| | طلب حذف البيانات | I3-DeleteConfirm |
| | رجوع | H1-Profile |
| I6-ContentPage | رجوع | I5-About |

### التبويبات السفلية (في كل شاشة تظهر فيها)
الرئيسية ← B1-Home · مواعيد ← G1-Upcoming · الملف الشخصي ← H1-Profile
