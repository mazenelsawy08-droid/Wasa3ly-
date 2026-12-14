
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SupabaseService {
  static final SupabaseClient _client =
      Supabase.instance.client;

  static get result => null;

  // Register a vehicle
 

static Future<void> addVehicle(String plate) async {
  print('1. ADD VEHICLE STARTED');

  final user = FirebaseAuth.instance.currentUser;

  if (user == null) {
    throw Exception('Firebase user is not logged in.');
  }

  print('2. SENDING INSERT REQUEST');

  try {
    await _client.from('vehicles').insert({
      'owner_uid': user.uid,
      'plate': plate,
    });

    print('3. INSERT SUCCESS');
  } on PostgrestException catch (error) {
    print('SUPABASE DATABASE ERROR: ${error.message}');
    print('ERROR CODE: ${error.code}');
    print('ERROR DETAILS: ${error.details}');
    print('ERROR HINT: ${error.hint}');
    rethrow;
  } catch (error) {
    print('SUPABASE OTHER ERROR: $error');
    rethrow;
  }
}


  // Search for a vehicle by plate
  static Future<Map<String, dynamic>?> searchVehicle(
    String plate,
  ) async {
    return await _client
        .from('vehicles')
        .select('plate')
        .eq('plate', plate)
        .maybeSingle();
  }

  // Get the current user's vehicles
  static Future<List<Map<String, dynamic>>> getMyVehicles() async {
    final result = await _client.rpc('get_my_vehicles');

    return List<Map<String, dynamic>>.from(result);
  }
}
