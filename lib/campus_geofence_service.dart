
import 'dart:developer';

import 'package:geofence_foreground_service/geofence_foreground_service.dart';
import 'package:geofence_foreground_service/exports.dart';
import 'package:geofence_foreground_service/models/zone.dart';
import 'package:geofence_foreground_service/constants/geofence_event_type.dart';
import 'package:geofence_foreground_service/constants/location_update_mode.dart';
import 'package:latlng/latlng.dart';

const double eueLatitude = 30.0409049;
const double eueLongitude = 31.7091296;

@pragma('vm:entry-point')
void campusGeofenceCallbackDispatcher() {
  GeofenceForegroundService().handleTrigger(
    backgroundTriggerHandler: (zoneId, triggerType) {
      if (triggerType == GeofenceEventType.enter) {
        log('Student entered EUE campus');
      } else if (triggerType == GeofenceEventType.exit) {
        log('Student exited EUE campus');
      }

      return Future.value(true);
    },
  );
}

class CampusGeofenceService {
  static const String campusZoneId = 'eue_campus';

  static Future<bool> startMonitoring() async {
    final service = GeofenceForegroundService();

    final started = await service.startGeofencingService(
      contentTitle: 'WASA3LY Smart Parking',
      contentText: 'Campus location monitoring is active.',
      notificationChannelId: 'wasa3ly_campus_geofence',
      serviceId: 1001,
      callbackDispatcher: campusGeofenceCallbackDispatcher,
      locationUpdateMode: LocationUpdateMode.off,
    );

    if (!started) {
      return false;
    }

    final added = await service.addGeofenceZone(
      zone: Zone(
        id: campusZoneId,
        radius: 200,
        coordinates: [
          LatLng.degree(eueLatitude, eueLongitude),
        ],
        triggers: [
          GeofenceEventType.enter,
          GeofenceEventType.exit,
        ],
        initialTriggers: [
          GeofenceEventType.enter,
          GeofenceEventType.exit,
        ],
      ),
    );

    return added;
  }

  static Future<bool> stopMonitoring() async {
    return GeofenceForegroundService().stopGeofencingService();
  }
}
