/// Route paths. See docs/NAVIGATION.md for the demo screen behind each one.
abstract final class AppRoutes {
  // A · Auth
  static const login = '/login';
  static const signup = '/signup';
  static const completeProfile = '/complete-profile';
  static const otp = '/otp';
  static const enableNotifications = '/enable-notifications';
  static const forgotPassword = '/forgot-password';
  static const forgotPasswordSent = '/forgot-password/sent';

  // Tabs (StatefulShellRoute branches)
  static const home = '/home';
  static const search = '/home/search';
  static const searchResults = '/home/search/results';
  static const searchFilter = '/home/search/filter';
  static const appointments = '/appointments';
  static const profile = '/profile';

  // B · Offers
  static const offers = '/offers';
  static const clinicOffers = '/clinic-offers';

  // C · Map
  static const map = '/map';

  // D / E · Clinic & booking
  static const clinic = '/clinic';
  static const doctors = '/doctors';
  static const doctor = '/doctor';
  static const booking = '/booking';
  static const bookingSummary = '/booking/summary';
  static const bookingSuccess = '/booking/success';

  // F · Emergency
  static const emergencySummary = '/emergency/summary';
  static const emergencySuccess = '/emergency/success';

  // G · Notifications & appointment details
  static const notifications = '/notifications';
  static const appointment = '/appointment';

  // H · Profile & patients
  static const editProfile = '/profile/edit';
  static const medical = '/profile/medical';
  static const patients = '/patients';
  static const addPatient = '/patients/add';
  static const patientData = '/patients/data';

  // I · Settings
  static const settings = '/settings';
  static const changePassword = '/settings/change-password';
  static const pendingDeletion = '/account/pending-deletion';
  static const about = '/about';
  static const content = '/content';
}
