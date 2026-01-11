import 'package:uuid/uuid.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';

class InviteService {
  static const String _appName = 'Medi';
  static const String _appLink = 'https://www.medicord.in/'; 
  String generateInviteCode() {
    const uuid = Uuid();
    return uuid.v4().substring(0, 8).toUpperCase();
  }

  String createInviteMessage({
    required String memberName,
    required String relation,
    required String inviteCode,
  }) {
    return '''
Hi! 👋

You've been invited to join the $_appName family group!

Invited by: $memberName ($relation)
Invite Code: $inviteCode

Download the app and use this code to connect:
$_appLink/invite/$inviteCode

Stay connected and manage your family's health together! 💙
''';
  }

  Future<bool> sendSMSInvite({
    required String phoneNumber,
    required String memberName,
    required String relation,
    required String inviteCode,
  }) async {
    try {
      const message = 'https://www.medicord.in/';

      final cleanNumber = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
      
      final Uri smsUri = Uri(
        scheme: 'sms',
        path: cleanNumber,
        queryParameters: {'body': message},
      );

      if (await canLaunchUrl(smsUri)) {
        return await launchUrl(smsUri);
      }
      return false;
    } catch (e) {
      print('Error sending SMS invite: $e');
      return false;
    }
  }

  Future<void> shareInvite({
    required String memberName,
    required String relation,
    required String inviteCode,
  }) async {
    try {
      const message = 'https://www.medicord.in/';

      await Share.share(
        message,
        subject: 'Join MediCord',
      );
    } catch (e) {
      print('Error sharing invite: $e');
    }
  }

  String getQRCodeData({
    required String inviteCode,
    required String memberName,
    required String relation,
  }) {
    return 'https://www.medicord.in/';
  }

  bool isValidPhoneNumber(String phoneNumber) {
    // Indian phone number validation: +91 followed by 10 digits
    final phoneRegex = RegExp(r'^\+91[\s]?[6-9]\d{9}$');
    final phoneRegexWithoutPlus = RegExp(r'^91[\s]?[6-9]\d{9}$');
    final phoneRegexOnlyDigits = RegExp(r'^[6-9]\d{9}$');
    
    return phoneRegex.hasMatch(phoneNumber) || 
           phoneRegexWithoutPlus.hasMatch(phoneNumber) ||
           phoneRegexOnlyDigits.hasMatch(phoneNumber);
  }

  String formatPhoneNumber(String phoneNumber) {
    // Remove all whitespace and special characters except + and digits
    final cleaned = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
    
    // If already starts with +91, just format the digits
    if (cleaned.startsWith('+91')) {
      if (cleaned.length == 13) {
        final digits = cleaned.substring(3);
        return '+91 ${digits.substring(0, 5)} ${digits.substring(5)}';
      }
      return cleaned; // Return as-is if length doesn't match
    }
    
    // If starts with 91 (without +), add + and format
    if (cleaned.startsWith('91') && cleaned.length == 12) {
      final digits = cleaned.substring(2);
      return '+91 ${digits.substring(0, 5)} ${digits.substring(5)}';
    }
    
    // If just 10 digits starting with 6-9, add +91
    if (cleaned.length == 10 && cleaned.startsWith(RegExp(r'[6-9]'))) {
      return '+91 ${cleaned.substring(0, 5)} ${cleaned.substring(5)}';
    }
    
    // Return as-is if format doesn't match any expected pattern
    return phoneNumber;
  }
}
