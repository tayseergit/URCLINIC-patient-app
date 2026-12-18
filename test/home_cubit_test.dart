import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:urclinic_patient_app/data/mock/mock_data.dart';
import 'package:urclinic_patient_app/data/models/advert.dart';
import 'package:urclinic_patient_app/data/models/appointment.dart';
import 'package:urclinic_patient_app/data/models/clinic.dart';
import 'package:urclinic_patient_app/data/repositories/appointment_repository.dart';
import 'package:urclinic_patient_app/data/repositories/clinic_repository.dart';
import 'package:urclinic_patient_app/data/repositories/home_repository.dart';
import 'package:urclinic_patient_app/features/home/cubit/home_cubit.dart';

class _Home extends HomeRepository {
  _Home({this.error}) : super(Dio());

  final Object? error;

  @override
  Future<HomeRemote> fetchHome() async {
    if (error != null) throw error!;
    return (
      adverts: const <Advert>[],
      offers: MockData.homeFeed.offers,
      clinics: MockData.homeFeed.clinics,
      mostSearched: const <Clinic>[],
    );
  }
}

class _FailingAppointments extends MockAppointmentRepository {
  @override
  Future<List<Appointment>> list(AppointmentsTab tab) async =>
      throw Exception('boom');
}

Future<HomeCubit> _load(HomeCubit cubit) async {
  await cubit.stream.firstWhere((s) => s.status != HomeStatus.loading);
  return cubit;
}

void main() {
  final clinics = MockClinicRepository();

  test('starts loading, then ready with the next appointment', () async {
    final cubit = HomeCubit(clinics, _Home(), MockAppointmentRepository());
    expect(cubit.state.status, HomeStatus.loading);
    await _load(cubit);
    expect(cubit.state.status, HomeStatus.ready);
    expect(cubit.state.feed!.nextAppointment, isNotNull);
  });

  test('no connection: failure with offline = true and no feed', () async {
    final error = DioException(
      requestOptions: RequestOptions(),
      type: DioExceptionType.connectionError,
    );
    final cubit = HomeCubit(
      clinics,
      _Home(error: error),
      MockAppointmentRepository(),
    );
    await _load(cubit);
    expect(cubit.state.status, HomeStatus.failure);
    expect(cubit.state.offline, isTrue);
    expect(cubit.state.feed, isNull);
  });

  test('any other error: failure with offline = false', () async {
    final cubit = HomeCubit(
      clinics,
      _Home(error: Exception('x')),
      MockAppointmentRepository(),
    );
    await _load(cubit);
    expect(cubit.state.status, HomeStatus.failure);
    expect(cubit.state.offline, isFalse);
  });

  test('appointment failure hides only its card, home stays ready', () async {
    final cubit = HomeCubit(clinics, _Home(), _FailingAppointments());
    await _load(cubit);
    expect(cubit.state.status, HomeStatus.ready);
    expect(cubit.state.feed!.nextAppointment, isNull);
    expect(cubit.state.feed!.clinics, isNotEmpty);
  });
}
