import '../entities/perfume.dart';

abstract class CatalogRepository {
  Future<List<Perfume>> getPerfumes();
  Future<Perfume> getPerfumeById(String id);
}
