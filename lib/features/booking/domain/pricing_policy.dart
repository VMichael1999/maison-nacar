import '../../../core/utils/money.dart';
import '../../catalog/data/catalog_repository.dart';
import '../../catalog/domain/catalog_models.dart';

class PricingPolicy {
  const PricingPolicy(this._catalog);

  final CatalogRepository _catalog;

  int priceForServiceAndStylist(Service service, StylistChoice? stylistChoice) {
    if (stylistChoice == null || stylistChoice.isAny) {
      return service.basePrice;
    }
    final stylist = _catalog.getStylistById(stylistChoice.stylistId!);
    return Money.round5(service.basePrice * stylist.priceFactor);
  }

  int extrasTotal(Iterable<String> extraIds) {
    var total = 0;
    for (final id in extraIds) {
      total += _catalog.getExtraById(id).price;
    }
    return total;
  }

  int totalPrice({
    required Service service,
    required StylistChoice? stylistChoice,
    required Iterable<String> extraIds,
  }) {
    return priceForServiceAndStylist(service, stylistChoice) +
        extrasTotal(extraIds);
  }

  int totalDurationMin({
    required Service service,
    required Iterable<String> extraIds,
  }) {
    var total = service.durationMin;
    for (final id in extraIds) {
      total += _catalog.getExtraById(id).durationMin;
    }
    return total;
  }
}
