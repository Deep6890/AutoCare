import '../models/service_item_option.dart';

/// Predefined service catalog and pricing table from the practical spec.
abstract final class ServiceCatalog {
  static const List<ServiceItemOption> options = <ServiceItemOption>[
    ServiceItemOption(
      code: 'general_service',
      name: 'General service',
      twoWheelerPrice: 500,
      fourWheelerPrice: 1500,
    ),
    ServiceItemOption(
      code: 'oil_replacement',
      name: 'Oil replacement',
      twoWheelerPrice: 300,
      fourWheelerPrice: 800,
    ),
    ServiceItemOption(
      code: 'brake_maintenance',
      name: 'Brake maintenance',
      twoWheelerPrice: 400,
      fourWheelerPrice: 1200,
    ),
    ServiceItemOption(
      code: 'vehicle_washing',
      name: 'Vehicle washing',
      twoWheelerPrice: 150,
      fourWheelerPrice: 400,
    ),
    ServiceItemOption(
      code: 'electrical_maintenance',
      name: 'Electrical maintenance',
      twoWheelerPrice: 350,
      fourWheelerPrice: 1000,
    ),
  ];
}
