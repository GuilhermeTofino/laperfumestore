import '../../domain/entities/perfume.dart';
import '../../domain/entities/editorial_article.dart';
import '../../domain/entities/promo_banner.dart';

abstract class CatalogRepository {
  Future<List<Perfume>> getPerfumes();
  Future<List<EditorialArticle>> getArticles();
  Future<List<PromoBanner>> getBanners();
  Future<Perfume> getWeeklyHighlight();

  // Escrita (Admin)
  Future<void> addPerfume(Perfume perfume);
  Future<void> deletePerfume(String id);
  Future<void> addArticle(EditorialArticle article);
  Future<void> addBanner(PromoBanner banner);
  Future<void> updateWeeklyHighlight(Perfume perfume);
}
