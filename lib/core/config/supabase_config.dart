import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Supabase configuration
/// Credentials are loaded from .env file with fallback values
class SupabaseConfig {
  SupabaseConfig._();

  /// Your Supabase project URL
  static String get supabaseUrl =>
      dotenv.env['SUPABASE_URL'] ?? 'https://uurdicpgbkpviqgbuohm.supabase.co';

  /// Your Supabase anon/public key
  static String get supabaseAnonKey =>
      dotenv.env['SUPABASE_ANON_KEY'] ??
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InV1cmRpY3BnYmtwdmlxZ2J1b2htIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njg2MjcyOTcsImV4cCI6MjA4NDIwMzI5N30.t4zBjcK-v28KkmmZocHJNs9MzrcBmVi4sRKYkeGrIIo';

  /// Table names
  static const String businessesTable = 'businesses';
  static const String customersTable = 'customers';
  static const String transactionsTable = 'transactions';
  static const String reportsTable = 'reports';
}
