import 'package:flutter/foundation.dart';
import 'dart:io' show Platform;

class PlatformUtils {
  /// Get the current platform name
  static String get platformName {
    if (kIsWeb) {
      return 'Web';
    }
    
    try {
      if (Platform.isAndroid) return 'Android';
      if (Platform.isIOS) return 'iOS';
      if (Platform.isMacOS) return 'macOS';
      if (Platform.isWindows) return 'Windows';
      if (Platform.isLinux) return 'Linux';
      if (Platform.isFuchsia) return 'Fuchsia';
    } catch (e) {
      return 'Unknown';
    }
    
    return 'Unknown';
  }

  /// Check if the current platform is mobile
  static bool get isMobile {
    if (kIsWeb) return false;
    try {
      return Platform.isAndroid || Platform.isIOS;
    } catch (e) {
      return false;
    }
  }

  /// Check if the current platform is desktop
  static bool get isDesktop {
    if (kIsWeb) return false;
    try {
      return Platform.isMacOS || Platform.isWindows || Platform.isLinux;
    } catch (e) {
      return false;
    }
  }

  /// Get platform-specific feature support
  static Map<String, bool> get featureSupport {
    return {
      'sms_autofill': !kIsWeb && _isAndroid,
      'local_notifications': true,
      'file_system_access': !kIsWeb,
      'camera': !kIsWeb,
      'location': !kIsWeb,
      'biometrics': !kIsWeb && (Platform.isAndroid || Platform.isIOS),
    };
  }

  static bool get _isAndroid {
    try {
      return Platform.isAndroid;
    } catch (e) {
      return false;
    }
  }

  /// Get platform emoji
  static String get platformEmoji {
    switch (platformName) {
      case 'Android': return '🤖';
      case 'iOS': return '📱';
      case 'macOS': return '💻';
      case 'Windows': return '🖥️';
      case 'Web': return '🌐';
      case 'Linux': return '🐧';
      default: return '❓';
    }
  }

  /// Debug information about the current platform
  static Map<String, dynamic> get debugInfo {
    return {
      'platform': platformName,
      'emoji': platformEmoji,
      'is_mobile': isMobile,
      'is_desktop': isDesktop,
      'is_web': kIsWeb,
      'feature_support': featureSupport,
    };
  }
}