import '../entities/perfume.dart';

abstract class PerfumeRepository {
  Future<List<Perfume>> getPerfumes();
  Future<Perfume> getPerfumeById(String id);
}
