
import 'package:permission_handler/permission_handler.dart';

class LocationPermissionService {
  static Future<bool> requestLocationPermissions() async {
    // First, request permission while the app is being used.
    final foregroundStatus =
        await Permission.locationWhenInUse.request();

    if (!foregroundStatus.isGranted) {
      return false;
    }

    // Background access is requested separately.
    final backgroundStatus =
        await Permission.locationAlways.request();

    return backgroundStatus.isGranted;
  }

  static Future<bool> requestNotificationPermission() async {
    final status = await Permission.notification.request();
    return status.isGranted;
  }
}
