import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'places_state.dart';

class Place {
  final String id;
  final String destinationId;
  final String categoryId;
  final String name;
  final String description;
  final String image;
  final String category;
  final double price;
  final bool freeEntry;

  const Place({
    required this.id,
    required this.destinationId,
    this.categoryId = '',
    required this.name,
    required this.description,
    required this.image,
    required this.category,
    required this.price,
    this.freeEntry = false,
  });
}

class PlacesCubit extends Cubit<PlacesState> {
  PlacesCubit({SupabaseClient? supabase}) : _supabase = supabase ?? Supabase.instance.client, super(const PlacesState()) {
    loadInitialPlaces();
    _channel = _supabase.channel('public:places-live')
      .onPostgresChanges(event: PostgresChangeEvent.all, schema: 'public', table: 'places', callback: (_) => loadInitialPlaces())
      .subscribe();
  }
  final SupabaseClient _supabase;
  RealtimeChannel? _channel;

  Future<void> loadInitialPlaces() async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final rows = await _supabase.from('places').select('id,destination_id,category_id,name,description,image_url,estimated_cost,categories!places_category_id_fkey(name)').order('name');
      final places = (rows as List).map((row) {
        final j = Map<String, dynamic>.from(row);
        final cat = j['categories'];
        final cost = j['estimated_cost'];
        final amount = cost is num ? cost.toDouble() : 0.0;
        return Place(id: j['id'].toString(), destinationId: j['destination_id'].toString(), categoryId: (j['category_id'] ?? '').toString(), name: (j['name'] ?? '').toString(), description: (j['description'] ?? '').toString(), image: (j['image_url'] ?? '').toString(), category: cat is Map ? (cat['name'] ?? 'Other').toString() : 'Other', price: amount, freeEntry: amount <= 0);
      }).toList();
      emit(state.copyWith(places: places, isLoading: false));
    } catch (e) { emit(state.copyWith(isLoading: false, errorMessage: e.toString())); }
  }

  Future<void> addPlace(Place p) async {
    if (p.categoryId.isEmpty) throw Exception('Choose a category assigned to this destination.');
    await _supabase.from('places').insert({'destination_id': p.destinationId, 'category_id': p.categoryId, 'name': p.name, 'description': p.description, 'image_url': p.image.isEmpty ? null : p.image, 'estimated_cost': p.price});
    await loadInitialPlaces();
  }
  Future<void> updatePlace(Place p) async {
    if (p.categoryId.isEmpty) throw Exception('Choose a category assigned to this destination.');
    await _supabase.from('places').update({'destination_id': p.destinationId, 'category_id': p.categoryId, 'name': p.name, 'description': p.description, 'image_url': p.image.isEmpty ? null : p.image, 'estimated_cost': p.price, 'updated_at': DateTime.now().toUtc().toIso8601String()}).eq('id', p.id);
    await loadInitialPlaces();
  }
  Future<void> deletePlace(String id) async { await _supabase.from('places').delete().eq('id', id); emit(state.copyWith(places: state.places.where((p) => p.id != id).toList())); }
  Place? getPlace(String id) { for (final p in state.places) { if (p.id == id) return p; } return null; }
  String generateId() => '';
  @override
  Future<void> close() async { if (_channel != null) await _supabase.removeChannel(_channel!); return super.close(); }
}
