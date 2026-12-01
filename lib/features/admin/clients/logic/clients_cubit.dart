import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/models/client_model.dart';
import '../data/repos/clients_repo.dart';
import 'clients_state.dart';

class ClientsCubit extends Cubit<ClientsState> {
  final ClientsRepo clientsRepo;

  ClientsCubit({required this.clientsRepo}) : super(const ClientsState());

  Future<void> getClients() async {
    emit(state.copyWith(isLoading: true, clearError: true));

    try {
      final clients = await clientsRepo.getClients();

      emit(state.copyWith(isLoading: false, clients: clients));
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  Future<void> updateClient({
    required String clientId,
    required String fullName,
    required String phone,
  }) async {
    try {
      await clientsRepo.updateClient(
        clientId: clientId,
        fullName: fullName,
        phone: phone,
      );

      await getClients();

      if (state.errorMessage != null) {
        throw Exception(state.errorMessage);
      }
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));

      rethrow;
    }
  }

  List<ClientModel> searchClients(String query) {
    if (query.trim().isEmpty) {
      return state.clients;
    }

    final searchQuery = query.toLowerCase().trim();

    return state.clients.where((client) {
      return client.fullName.toLowerCase().contains(searchQuery) ||
          client.email.toLowerCase().contains(searchQuery);
    }).toList();
  }

  Future<void> refreshClients() async {
    await getClients();
  }
}
