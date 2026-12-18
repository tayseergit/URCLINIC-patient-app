import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_patient_app/core/l10n/l10n.dart';
import 'package:urclinic_patient_app/core/locale/app_locale_cubit.dart';
import 'package:urclinic_patient_app/core/storage/locale_storage.dart';
import 'package:urclinic_patient_app/core/widgets/app_controls.dart';
import 'package:urclinic_patient_app/data/repositories/profile_repository.dart';
import 'package:urclinic_patient_app/features/settings/view/settings_screens.dart';

Widget _app(Widget child) => RepositoryProvider<ProfileRepository>(
  create: (_) => MockProfileRepository(),
  child: BlocProvider(
    create: (_) => AppLocaleCubit(LocaleStorage()),
    child: MaterialApp(
      locale: const Locale('ar'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Directionality(textDirection: TextDirection.rtl, child: child),
    ),
  ),
);

void main() {
  testWidgets('I1: notifications on, toggles off (I1-NotifOff)', (t) async {
    await t.pumpWidget(_app(const SettingsScreen()));
    final toggle = find.byType(AppToggle);
    expect(t.widget<AppToggle>(toggle).value, isTrue);
    await t.tap(toggle);
    await t.pump();
    expect(t.widget<AppToggle>(toggle).value, isFalse);
    for (final s in [
      'اللغة',
      'العربية',
      'English',
      'تغيير كلمة المرور',
      'حذف الحساب',
    ]) {
      expect(find.text(s), findsOneWidget, reason: s);
    }
  });

  testWidgets('I3: delete dialog text', (t) async {
    await t.pumpWidget(_app(const SettingsScreen()));
    await t.tap(find.text('حذف الحساب'));
    await t.pumpAndSettle();
    expect(find.text('تأكيد طلب الحذف'), findsOneWidget);
    expect(find.textContaining('بعد ٣٠ يوم'), findsOneWidget);
  });

  testWidgets('I5: six items', (t) async {
    await t.pumpWidget(_app(const AboutScreen()));
    for (final s in [
      'سياسة الخصوصية',
      'الشروط والأحكام',
      'المساعدة والدعم',
      'سياسة الإلغاء',
      'طلب حذف البيانات',
      'من نحن',
    ]) {
      expect(find.text(s), findsOneWidget, reason: s);
    }
  });

  test('I4 days left and I6 sections', () async {
    final r = MockProfileRepository();
    expect(await r.deletionDaysLeft(), 24);
    expect((await r.contentPage('x')).length, 5);
  });
}
