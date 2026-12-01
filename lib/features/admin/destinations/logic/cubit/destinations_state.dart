import 'destinations_cubit.dart';

class DestinationsState {
  final List<Destination> destinations;
  final String searchQuery;
  final bool isLoading;
  final String? errorMessage;

  const DestinationsState({
    this.destinations = const [],
    this.searchQuery = '',
    this.isLoading = false,
    this.errorMessage,
  });

  List<Destination> get filteredDestinations {
    if (searchQuery.trim().isEmpty) return destinations;
    return destinations.where((destination) {
      return destination.name.toLowerCase().contains(searchQuery.toLowerCase());
    }).toList();
  }

  DestinationsState copyWith({
    List<Destination>? destinations,
    String? searchQuery,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) => DestinationsState(
    destinations: destinations ?? this.destinations,
    searchQuery: searchQuery ?? this.searchQuery,
    isLoading: isLoading ?? this.isLoading,
    errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
  );
}
