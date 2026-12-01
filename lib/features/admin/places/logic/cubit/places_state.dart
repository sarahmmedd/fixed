import 'places_cubit.dart';
class PlacesState {
  final List<Place> places;
  final bool isLoading;
  final String? errorMessage;
  const PlacesState({this.places = const [], this.isLoading = false, this.errorMessage});
  List<Place> placesForDestination(String id) => places.where((p) => p.destinationId == id).toList();
  PlacesState copyWith({List<Place>? places, bool? isLoading, String? errorMessage, bool clearError = false}) => PlacesState(places: places ?? this.places, isLoading: isLoading ?? this.isLoading, errorMessage: clearError ? null : (errorMessage ?? this.errorMessage));
}
