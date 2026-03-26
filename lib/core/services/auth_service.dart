import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import '../models/business_model.dart';
import 'supabase_service.dart';

/// Authentication service for Supabase
class AuthService {
  AuthService._();

  static final _client = SupabaseService.client;

  /// Sign up with email and password
  static Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String businessName,
    required String ownerName,
    required String phone,
  }) async {
    debugPrint('AuthService: Starting signup for $email');

    final response = await _client.auth.signUp(
      email: email,
      password: password,
      data: {
        'business_name': businessName,
        'owner_name': ownerName,
        'phone': phone,
      },
    );

    debugPrint('AuthService: Signup response user: ${response.user?.id}');
    debugPrint(
      'AuthService: Session: ${response.session?.accessToken != null ? "exists" : "null"}',
    );

    // Create business record after successful signup
    if (response.user != null) {
      try {
        debugPrint(
          'AuthService: Creating business for user ${response.user!.id}',
        );

        // If no session (email confirmation required), we can't insert with RLS
        // In that case, we'll create business on first login
        if (response.session == null) {
          debugPrint(
            'AuthService: No session yet (email confirmation may be required). Business will be created on first login.',
          );
          return response;
        }

        final businessData = {
          'user_id': response.user!.id,
          'name': businessName,
          'owner_name': ownerName,
          'phone': phone,
          'email': email,
        };
        debugPrint('AuthService: Business data: $businessData');

        await _client.from(SupabaseConfig.businessesTable).insert(businessData);
        debugPrint('AuthService: Business created successfully');
      } catch (e) {
        debugPrint('AuthService: ERROR creating business: $e');
        rethrow;
      }
    }

    return response;
  }

  /// Sign in with email and password
  static Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  /// Sign out
  static Future<void> signOut() async {
    await _client.auth.signOut();
  }

  /// Reset password
  static Future<void> resetPassword(String email) async {
    await _client.auth.resetPasswordForEmail(email);
  }

  /// Send OTP to phone number for passwordless login
  static Future<void> sendPhoneOtp(String phone) async {
    await _client.auth.signInWithOtp(phone: phone);
  }

  /// Verify phone OTP and create a session
  static Future<AuthResponse> verifyPhoneOtp({
    required String phone,
    required String otp,
  }) async {
    return await _client.auth.verifyOTP(
      type: OtpType.sms,
      phone: phone,
      token: otp,
    );
  }

  /// Get the current user's business (creates one if doesn't exist)
  static Future<Business?> getCurrentBusiness() async {
    final user = SupabaseService.currentUser;
    debugPrint('AuthService: Getting business for user: ${user?.id}');

    if (user == null) {
      debugPrint('AuthService: No user logged in');
      return null;
    }

    try {
      final response = await _client
          .from(SupabaseConfig.businessesTable)
          .select()
          .eq('user_id', user.id)
          .maybeSingle();

      debugPrint('AuthService: Business response: $response');

      if (response != null) {
        return Business.fromJson(response);
      }

      // No business found - create one from user metadata
      debugPrint('AuthService: No business found, creating from user metadata');
      final metadata = user.userMetadata ?? {};
      final businessName =
          metadata['business_name'] as String? ?? 'My Business';
      final ownerName = metadata['owner_name'] as String? ?? 'Owner';

      final businessData = {
        'user_id': user.id,
        'name': businessName,
        'owner_name': ownerName,
        'phone': metadata['phone'] as String?,
        'email': user.email,
      };

      debugPrint('AuthService: Creating business with data: $businessData');

      try {
        final insertResponse = await _client
            .from(SupabaseConfig.businessesTable)
            .insert(businessData)
            .select()
            .single();

        debugPrint('AuthService: Business created: $insertResponse');
        return Business.fromJson(insertResponse);
      } catch (insertError) {
        debugPrint('AuthService: ERROR inserting business: $insertError');
        debugPrint(
          'AuthService: This likely means tables/RLS are not set up. Run supabase_setup.sql!',
        );
        // Return null - the app will show error
        return null;
      }
    } catch (e) {
      debugPrint('AuthService: ERROR getting/creating business: $e');
      return null;
    }
  }

  /// Update business details
  static Future<Business?> updateBusiness(Business business) async {
    final response = await _client
        .from(SupabaseConfig.businessesTable)
        .update({
          'name': business.name,
          'owner_name': business.ownerName,
          'phone': business.phone,
          'email': business.email,
          'address': business.address,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', business.id)
        .select()
        .single();

    return Business.fromJson(response);
  }

  /// Check if email exists
  static Future<bool> checkEmailExists(String email) async {
    // This is a workaround since Supabase doesn't provide direct email check
    try {
      await _client.auth.signInWithOtp(email: email);
      return true;
    } catch (e) {
      return false;
    }
  }
}
