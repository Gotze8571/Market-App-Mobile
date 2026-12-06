import '../../domain/entities/market_service.dart';

class ServiceModel {
  static Map<String, dynamic> toMap(MarketService s) {
    return {
      'name': s.name,
      'description': s.description,
      'price_cents': s.priceCents,
      'active': s.active ? 1 : 0,
    };
  }

  static MarketService fromMap(Map<String, dynamic> map) {
    return MarketService(
      id: map['id'] as int,
      name: map['name'] as String,
      description: map['description'] as String? ?? '',
      priceCents: map['price_cents'] as int,
      active: (map['active'] as int) == 1,
    );
  }
}
