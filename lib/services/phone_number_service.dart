import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import 'dart:io' show Platform;
import 'package:sms_autofill/sms_autofill.dart';

class PhoneNumberService {
  static const String _phoneNumberKey = 'saved_phone_number';
  static const String _isFirstTimeKey = 'is_first_time_user';

  Future<bool> isFirstTimeUser() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_isFirstTimeKey) ?? true;
  }

  Future<void> setFirstTimeUser(bool isFirstTime) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isFirstTimeKey, isFirstTime);
  }

  Future<String?> getSavedPhoneNumber() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_phoneNumberKey);
  }

  Future<void> savePhoneNumber(String phoneNumber) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_phoneNumberKey, phoneNumber);
  }



  String _formatPhoneNumber(String phoneNumber) {
    String cleaned = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
    
    if (cleaned.startsWith('+1') && cleaned.length == 12) {
      return '(${cleaned.substring(2, 5)}) ${cleaned.substring(5, 8)}-${cleaned.substring(8)}';
    } else if (cleaned.length == 10) {
      return '(${cleaned.substring(0, 3)}) ${cleaned.substring(3, 6)}-${cleaned.substring(6)}';
    }
    
    return phoneNumber;
  }

  String formatPhoneNumber(String phoneNumber) {
    return _formatPhoneNumber(phoneNumber);
  }

  Future<void> clearUserData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_phoneNumberKey);
    await prefs.setBool(_isFirstTimeKey, true);
  }

  /// Get platform-specific phone number hint
  /// Only works on Android with SMS AutoFill
  Future<String?> getPhoneNumberHint() async {
    if (kIsWeb) {
      return null; // Web doesn't support SMS autofill
    }
    
    try {
      if (Platform.isAndroid) {
        return await SmsAutoFill().hint;
      }
    } catch (e) {
      // print('Error getting phone number hint: $e');
    }
    
    return null;
  }

  /// Check if platform supports SMS autofill
  bool get supportsSmsAutofill {
    if (kIsWeb) return false;
    try {
      return Platform.isAndroid;
    } catch (e) {
      return false;
    }
  }

  /// Get platform-specific formatting rules
  String getPlatformSpecificFormat(String phoneNumber) {
    if (kIsWeb) {
      return _formatPhoneNumber(phoneNumber);
    }
    
    try {
      if (Platform.isIOS || Platform.isMacOS) {
        return _formatPhoneNumber(phoneNumber);
      } else if (Platform.isAndroid) {
        return _formatPhoneNumber(phoneNumber);
      } else if (Platform.isWindows) {
        return _formatPhoneNumber(phoneNumber);
      }
    } catch (e) {
      // print('Platform detection error: $e');
    }
    
    return _formatPhoneNumber(phoneNumber);
  }
}
