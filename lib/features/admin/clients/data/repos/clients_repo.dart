import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/client_model.dart';
import '../models/client_trip_model.dart';

class ClientsRepo {
  final SupabaseClient supabase;

  ClientsRepo(this.supabase);

  Future<List<ClientModel>> getClients() async {
    final response = await supabase
        .from('profiles')
        .select()
        .eq('role', 'client')
        .order('created_at', ascending: false);

    return (response as List)
        .map((client) => ClientModel.fromJson(client))
        .toList();
  }

  Future<List<ClientTripModel>> getClientTrips(String clientId) async {
    final response = await supabase
        .from('trips')
        .select('''
          id,
          user_id,
          destination_id,
          budget,
          status,
          trip_date,
          created_at,
          destinations (
            name
          )
        ''')
        .eq('user_id', clientId)
        .order('created_at', ascending: false);

    return (response as List).map((trip) {
      final destination = trip['destinations'];

      return ClientTripModel.fromJson({
        ...trip,
        'destination_name': destination?['name'] ?? 'Unknown destination',
      });
    }).toList();
  }

  Future<void> updateClient({
    required String clientId,
    required String fullName,
    required String phone,
  }) async {
    await supabase
        .from('profiles')
        .update({'full_name': fullName, 'phone': phone})
        .eq('id', clientId);
  }
}
