
import 'package:url_launcher/url_launcher.dart';

class GoogleMapsService {
  static const double eueLatitude = 30.0409049;
  static const double eueLongitude = 31.7091296;

  // Opens the Egyptian EUE campus.
  static Future<void> openEueCampus() async {
    final Uri url = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=30.0409049,31.7091296',
    );

    final bool opened = await launchUrl(
      url,
      mode: LaunchMode.externalApplication,
    );

    if (!opened) {
      throw Exception('Could not open EUE campus');
    }
  }

  // Opens a location using coordinates.
  static Future<void> openLocation({
    required double latitude,
    required double longitude,
  }) async {
    final Uri url = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude',
    );

    final bool opened = await launchUrl(
      url,
      mode: LaunchMode.externalApplication,
    );

    if (!opened) {
      throw Exception('Could not open Google Maps');
    }
  }

  // Keeps compatibility with the existing main.dart call.
  // University searches are redirected to the Egyptian EUE campus.
  static Future<void> searchLocation(String location) async {
    final String normalized = location.toLowerCase();

    if (normalized.contains('university of east london') ||
        normalized.contains('eue') ||
        normalized.contains('european universities')) {
      await openEueCampus();
      return;
    }

    final Uri url = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(location)}',
    );

    final bool opened = await launchUrl(
      url,
      mode: LaunchMode.externalApplication,
    );

    if (!opened) {
      throw Exception('Could not open Google Maps');
    }
  }
}
