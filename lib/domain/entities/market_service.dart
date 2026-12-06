import 'package:equatable/equatable.dart';

/// Something customers can order from the marketplace (cleaning, delivery...).
class MarketService extends Equatable {
  final int? id;
  final String name;
  final String description;

  /// Price per unit, in cents, to avoid floating-point money errors.
  final int priceCents;
  final bool active;

  const MarketService({
    this.id,
    required this.name,
    this.description = '',
    required this.priceCents,
    this.active = true,
  });

  MarketService copyWith({
    String? name,
    String? description,
    int? priceCents,
    bool? active,
  }) {
    return MarketService(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      priceCents: priceCents ?? this.priceCents,
      active: active ?? this.active,
    );
  }

  @override
  List<Object?> get props => [id, name, description, priceCents, active];
}
