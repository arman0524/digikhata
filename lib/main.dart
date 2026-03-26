import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'app/app.dart';
import 'core/services/supabase_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment variables
  try {
    await dotenv.load(fileName: '.env');
    debugPrint('Loaded SUPABASE_URL: ${dotenv.env['SUPABASE_URL']}');
  } catch (e) {
    debugPrint('Error loading .env file: $e');
  }

  // Initialize Supabase
  await SupabaseService.initialize();

  runApp(const DigiKhataApp());
}
