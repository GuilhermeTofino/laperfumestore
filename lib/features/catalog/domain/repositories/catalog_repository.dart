import '../../domain/entities/perfume.dart';
import '../../domain/entities/editorial_article.dart';
import '../../domain/entities/promo_banner.dart';
import '../../domain/entities/olfative_note.dart';

abstract class CatalogRepository {
  Future<List<Perfume>> getPerfumes();
  Future<List<EditorialArticle>> getArticles();
  Future<List<PromoBanner>> getBanners();
  Future<List<OlfativeNote>> getOlfativeNotes();
  Future<Perfume> getWeeklyHighlight();

  // Escrita (Admin)
  Future<void> addPerfume(Perfume perfume);
  Future<void> deletePerfume(String id);
  Future<void> addArticle(EditorialArticle article);
  Future<void> deleteArticle(String id);
  Future<void> addBanner(PromoBanner banner);
  Future<void> deleteBanner(String id);
  Future<void> saveOlfativeNote(OlfativeNote note);
  Future<void> deleteOlfativeNote(String name);
  Future<void> updateWeeklyHighlight(Perfume perfume);
  
  // Configurações da Loja
  Future<Map<String, dynamic>> getStoreConfig();
  Future<void> updateStoreConfig(Map<String, dynamic> config);

}
