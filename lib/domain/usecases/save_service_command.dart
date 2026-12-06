import '../../core/auth_exception.dart';
import '../../core/guards.dart';
import '../entities/market_service.dart';
import '../entities/user.dart';
import '../repositories/service_repository.dart';

/// Admin: add a new service or edit an existing one (incl. on/off).
class SaveServiceCommand {
  static const maxPriceCents = 100000000; // $1,000,000

  final ServiceRepository repository;

  SaveServiceCommand(this.repository);

  Future<int> execute(User actor, MarketService service) async {
    requireAdmin(actor);

    final name = service.name.trim();
    if (name.isEmpty) {
      throw const ValidationException('Please enter a service name');
    }
    if (service.priceCents <= 0) {
      throw const ValidationException('Price must be greater than zero');
    }
    if (service.priceCents > maxPriceCents) {
      throw const ValidationException('Price is too high');
    }
    if (service.id != null && await repository.getService(service.id!) == null) {
      throw const NotFoundException('Service not found');
    }

    return repository.saveService(service.copyWith(
      name: name,
      description: service.description.trim(),
    ));
  }
}
