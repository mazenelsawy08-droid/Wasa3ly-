
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static final SupabaseClient _client = Supabase.instance.client;

  // Get the currently logged-in Supabase user
  static User? get currentUser => _client.auth.currentUser;

  // Register a vehicle
  static Future<void> addVehicle(String plate) async {
    final user = currentUser;

    if (user == null) {
      throw Exception('Please log in first.');
    }

    await _client.from('vehicles').insert({
      'owner_uid': user.id,
      'plate': plate,
    });
  }

  // Search for a vehicle by plate
  static Future<Map<String, dynamic>?> searchVehicle(
    String plate,
  ) async {
    final result = await _client
        .from('vehicles')
        .select('plate, owner_uid')
        .eq('plate', plate);

    return result.isEmpty ? null : result.first;
  }

  // Get the current user's vehicles
  static Future<List<Map<String, dynamic>>> getMyVehicles() async {
    final result = await _client.rpc('get_my_vehicles');

    return List<Map<String, dynamic>>.from(result);
  }

  // Start a conversation using a vehicle plate
  static Future<String> startConversation(String plate) async {
    if (currentUser == null) {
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
    if (currentUser == null) {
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
