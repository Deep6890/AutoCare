import '../data/catalogue_api_client.dart';
import '../models/catalogue_product.dart';

/// Service coordinating asynchronous spare-parts catalogue retrieval.
class CatalogueService {
  CatalogueService({CatalogueApiClient? apiClient})
      : _apiClient = apiClient ?? CatalogueApiClient();

  final CatalogueApiClient _apiClient;

  /// Retrieves vehicle spare parts from the REST API.
  Future<List<CatalogueProduct>> getProducts() => _apiClient.fetchProducts();
}
