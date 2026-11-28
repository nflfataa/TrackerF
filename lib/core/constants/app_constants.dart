/// Konstanta aplikasi TrackerF
class AppConstants {
  AppConstants._();

  static const String appName = 'TrackerF';
  static const String appVersion = '1.0.0';

  // Transaction Types
  static const String typeExpense = 'expense';
  static const String typeIncome = 'income';

  // Database
  static const String dbName = 'tracker_f.db';
  static const int dbVersion = 1;

  static const String tableCategories = 'categories';
  static const String tableTransactions = 'transactions';

  // User Dummy (Persona Fata dari PRD)
  static const String defaultUserName = 'Fata';
  static const String defaultUserRole = 'Mahasiswa';
  static const String defaultUserEmail = 'fata@student.ac.id';
}
