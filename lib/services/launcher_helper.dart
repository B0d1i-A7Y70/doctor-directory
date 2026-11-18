import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class LauncherHelper {
  static Future<void> makePhoneCall(BuildContext context, String phoneNumber) async {
    final cleaned = phoneNumber.replaceAll(RegExp(r'\s+|-'), '');
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: cleaned,
    );
    try {
      if (await canLaunchUrl(launchUri)) {
        await launchUrl(launchUri);
      } else {
        await launchUrl(launchUri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('تعذر فتح تطبيق الهاتف: $phoneNumber'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  static Future<void> openWhatsApp(BuildContext context, String phoneNumber, {String? message}) async {
    // Format Egyptian numbers (e.g., 01xxxxxxxxx -> +201xxxxxxxxx)
    var cleaned = phoneNumber.replaceAll(RegExp(r'\s+|-|\+'), '');
    if (cleaned.startsWith('01')) {
      cleaned = '20$cleaned';
    }
    
    final defaultMsg = message ?? 'السلام عليكم، أود الاستفسار عن مواعيد العيادة والحضور.';
    final Uri uri = Uri.parse('https://wa.me/$cleaned?text=${Uri.encodeComponent(defaultMsg)}');

    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        throw 'Could not launch $uri';
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('تعذر فتح تطبيق واتساب لرقم: $phoneNumber'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }

  static Future<void> openMaps(BuildContext context, String address) async {
    final Uri uri = Uri.parse('https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(address)}');
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('تعذر فتح الخرائط للعنوان: $address'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  static Future<void> callAmbulance(BuildContext context) async {
    final Uri uri = Uri(scheme: 'tel', path: '123');
    try {
      await launchUrl(uri);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('الاتصال برقم طوارئ الإسعاف: 123'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
