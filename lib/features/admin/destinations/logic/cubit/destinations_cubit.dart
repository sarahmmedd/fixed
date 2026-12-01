import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'destinations_state.dart';

class Destination {
  final String id;
  final String name;
  final String description;
  final String image;
  final List<String> categories;
  final bool isActive;

  const Destination({
    required this.id,
    required this.name,
    required this.description,
    required this.image,
    this.categories = const [],
    this.isActive = true,
  });

  Destination copyWith({
    String? name,
    String? description,
    String? image,
    List<String>? categories,
    bool? isActive,
  }) => Destination(
    id: id,
    name: name ?? this.name,
    description: description ?? this.description,
    image: image ?? this.image,
    categories: categories ?? this.categories,
    isActive: isActive ?? this.isActive,
  );
}

class DestinationsCubit extends Cubit<DestinationsState> {
  DestinationsCubit({SupabaseClient? supabase})
      : _supabase = supabase ?? Supabase.instance.client,
        super(const DestinationsState()) {
    loadInitialDestinations();
    _channel = _supabase.channel('public:destinations-live')
      .onPostgresChanges(event: PostgresChangeEvent.all, schema: 'public', table: 'destinations', callback: (_) => loadInitialDestinations())
      .subscribe();
  }

  final SupabaseClient _supabase;
  RealtimeChannel? _channel;

  Future<void> loadInitialDestinations() async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      // Load the existing destination rows only; do not seed mock destinations.
      final response = await _supabase
          .from('destinations')
          .select('*, destination_categories(categories(name))')
          .order('name');

      final destinations = (response as List)
          .map((row) => _fromJson(Map<String, dynamic>.from(row)))
          .toList();
      emit(state.copyWith(destinations: destinations, isLoading: false));
    } catch (error) {
      // Fallback query supports projects where the nested relation is not exposed.
      try {
        final response = await _supabase
            .from('destinations')
            .select('id,name,description,image_url,is_active')
            .order('name');
        final destinations = (response as List)
            .map((row) => _fromJson(Map<String, dynamic>.from(row)))
            .toList();
        emit(state.copyWith(destinations: destinations, isLoading: false));
      } catch (fallbackError) {
        emit(state.copyWith(
          isLoading: false,
          errorMessage: fallbackError.toString(),
        ));
      }
    }
  }

  Destination _fromJson(Map<String, dynamic> json) {
    final relation = json['destination_categories'] as List<dynamic>? ?? [];
    final categoryNames = relation
        .map((item) {
          final category = item is Map ? item['categories'] : null;
          return category is Map ? category['name']?.toString() : null;
        })
        .whereType<String>()
        .toSet()
        .toList();
    final name = (json['name'] ?? '').toString();
    return Destination(
      id: json['id'].toString(),
      name: name,
      description: (json['description'] ?? '').toString(),
      image: (json['image_url'] ?? '').toString(),
      categories: categoryNames,
      isActive: json['is_active'] == null ? true : json['is_active'] == true,
    );
  }

  void searchDestinations(String query) =>
      emit(state.copyWith(searchQuery: query));

  Future<void> addDestination(Destination destination) async {
    final response = await _supabase
        .from('destinations')
        .insert({
          'name': destination.name,
          'description': destination.description,
          'image_url': destination.image,
          'is_active': true,
        })
        .select('id,name,description,image_url,is_active')
        .single();
    final added = _fromJson(Map<String, dynamic>.from(response));
    await _syncDestinationCategories(added.id, destination.categories);
    await loadInitialDestinations();
  }

  Future<void> updateDestination(Destination updatedDestination) async {
    await _supabase.from('destinations').update({
      'name': updatedDestination.name,
      'description': updatedDestination.description,
      'image_url': updatedDestination.image,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }).eq('id', updatedDestination.id);
    await _syncDestinationCategories(updatedDestination.id, updatedDestination.categories);
    emit(state.copyWith(
      destinations: state.destinations
          .map((destination) => destination.id == updatedDestination.id
              ? updatedDestination
              : destination)
          .toList(),
    ));
  }

  Future<void> _syncDestinationCategories(String destinationId, List<String> names) async {
    if (names.isEmpty) return;
    final categoryRows = await _supabase.from('categories').select('id,name').inFilter('name', names);
    final existingRows = await _supabase.from('destination_categories')
        .select('category_id').eq('destination_id', destinationId);
    final existingIds = (existingRows as List).map((row) => row['category_id'].toString()).toSet();
    final links = (categoryRows as List)
        .where((row) => !existingIds.contains(row['id'].toString()))
        .map((row) => {'destination_id': destinationId, 'category_id': row['id']})
        .toList();
    if (links.isNotEmpty) await _supabase.from('destination_categories').insert(links);
  }

  Future<void> deleteDestination(String id) async {
    await _supabase.from('destinations').delete().eq('id', id);
    emit(state.copyWith(
      destinations: state.destinations
          .where((destination) => destination.id != id)
          .toList(),
    ));
  }

  Destination? getDestination(String id) {
    for (final destination in state.destinations) {
      if (destination.id == id) return destination;
    }
    return null;
  }

  // UUIDs are generated by Supabase when a row is inserted.
  String generateId() => '';

  @override
  Future<void> close() async {
    if (_channel != null) await _supabase.removeChannel(_channel!);
    return super.close();
  }
}
