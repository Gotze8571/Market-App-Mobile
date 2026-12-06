import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/error_message.dart';
import '../../domain/entities/market_service.dart';
import '../../domain/entities/user.dart';
import '../../domain/usecases/create_order_command.dart';
import '../../domain/usecases/get_services_query.dart';

class NewOrderState extends Equatable {
  final bool loading;
  final List<MarketService> services;
  final int? selectedServiceId;
  final int quantity;
  final bool submitting;
  final bool created;
  final String? error;

  const NewOrderState({
    this.loading = true,
    this.services = const [],
    this.selectedServiceId,
    this.quantity = 1,
    this.submitting = false,
    this.created = false,
    this.error,
  });

  MarketService? get selected {
    for (final s in services) {
      if (s.id == selectedServiceId) return s;
    }
    return null;
  }

  int get totalCents => (selected?.priceCents ?? 0) * quantity;

  NewOrderState copyWith({
    bool? loading,
    List<MarketService>? services,
    int? selectedServiceId,
    int? quantity,
    bool? submitting,
    bool? created,
    String? error,
    bool clearError = false,
  }) {
    return NewOrderState(
      loading: loading ?? this.loading,
      services: services ?? this.services,
      selectedServiceId: selectedServiceId ?? this.selectedServiceId,
      quantity: quantity ?? this.quantity,
      submitting: submitting ?? this.submitting,
      created: created ?? this.created,
      error: clearError ? null : (error ?? this.error),
    );
  }

  @override
  List<Object?> get props =>
      [loading, services, selectedServiceId, quantity, submitting, created, error];
}

class NewOrderCubit extends Cubit<NewOrderState> {
  final User user;
  final GetServicesQuery getServices;
  final CreateOrderCommand createOrder;

  NewOrderCubit({
    required this.user,
    required this.getServices,
    required this.createOrder,
  }) : super(const NewOrderState());

  Future<void> load() async {
    emit(state.copyWith(loading: true, clearError: true));
    try {
      final services = await getServices.execute(user);
      emit(state.copyWith(
        loading: false,
        services: services,
        selectedServiceId: services.isEmpty ? null : services.first.id,
      ));
    } catch (e) {
      emit(state.copyWith(loading: false, error: userMessageFor(e)));
    }
  }

  void selectService(int id) =>
      emit(state.copyWith(selectedServiceId: id, clearError: true));

  void setQuantity(int quantity) {
    final clamped = quantity.clamp(1, CreateOrderCommand.maxQuantity);
    emit(state.copyWith(quantity: clamped, clearError: true));
  }

  Future<void> submit({String notes = ''}) async {
    final serviceId = state.selectedServiceId;
    if (serviceId == null || state.submitting) return;

    emit(state.copyWith(submitting: true, clearError: true));
    try {
      await createOrder.execute(
        user,
        serviceId: serviceId,
        quantity: state.quantity,
        notes: notes,
      );
      emit(state.copyWith(submitting: false, created: true));
    } catch (e) {
      emit(state.copyWith(submitting: false, error: userMessageFor(e)));
    }
  }
}
