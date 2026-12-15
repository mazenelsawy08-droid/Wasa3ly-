
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SupabaseService {
  static final SupabaseClient _client =
      Supabase.instance.client;

  // Register a vehicle
  static Future<void> addVehicle(String plate) async {
    print('1. ADD VEHICLE STARTED');

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('Firebase user is not logged in.');
    }
final tokenResult = await user.getIdTokenResult(true);

print('SUPABASE REQUEST DIAGNOSTICS');
print('Firebase UID: ${user.uid}');
print('Token role: ${tokenResult.claims?['role']}');
print('Token subject: ${tokenResult.claims?['sub']}');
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
  final user = FirebaseAuth.instance.currentUser;

  print('===== SEARCH DIAGNOSTICS =====');
  print('Logged in UID: ${user?.uid}');
  print('Search plate: "$plate"');

  final token = await user?.getIdTokenResult(true);

  print('Token role: ${token?.claims?['role']}');
  print('Token subject: ${token?.claims?['sub']}');

  try {
    final result = await _client
        .from('vehicles')
        .select('plate, owner_uid')
        .eq('plate', plate);

    print('SEARCH RESULT: $result');

    return result.isEmpty ? null : result.first;
  } catch (error) {
    print('SEARCH ERROR: $error');
    rethrow;
  }
}
  // Get the current user's vehicles
  static Future<List<Map<String, dynamic>>> getMyVehicles() async {
    final result = await _client.rpc('get_my_vehicles');

    return List<Map<String, dynamic>>.from(result);
  }

  // Start a conversation using a vehicle plate
  static Future<String> startConversation(String plate) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('Please log in first.');
    }

    final result = await _client.rpc(
      'start_vehicle_conversation',
      params: {
        'p_plate': plate,
      },
    );

    return result.toString();
  }

// Get all conversations belonging to the current user
static Future<List<Map<String, dynamic>>> getMyConversations() async {
  final result = await _client.rpc('get_my_conversations');

  return List<Map<String, dynamic>>.from(result);
}

  // Listen to messages in a conversation
  static Stream<List<Map<String, dynamic>>> watchMessages(
    String conversationId,
  ) {
    return _client
        .from('messages')
        .stream(primaryKey: ['id'])
        .eq('conversation_id', conversationId)
        .order('created_at');
  }

 // Send a message
static Future<void> sendMessage({
  required String conversationId,
  required String message,
}) async {
  final user = FirebaseAuth.instance.currentUser;

  if (user == null) {
    throw Exception('Please log in first.');
  }

  final text = message.trim();

  if (text.isEmpty) return;

  if (text.length > 2000) {
    throw Exception('Message cannot exceed 2000 characters.');
  }

  await _client.from('messages').insert({
    'conversation_id': conversationId,
    'body': text,
  });
}
}