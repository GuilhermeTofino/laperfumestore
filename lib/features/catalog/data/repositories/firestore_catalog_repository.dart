import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/perfume.dart';
import '../../domain/entities/editorial_article.dart';
import '../../domain/entities/promo_banner.dart';
import '../../domain/repositories/catalog_repository.dart';
import 'package:la_perfume_store/flavors.dart';

class FirestoreCatalogRepository implements CatalogRepository {
  final FirebaseFirestore _firestore;
  final Flavor _flavor;

  FirestoreCatalogRepository({
    FirebaseFirestore? firestore,
    required Flavor flavor,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _flavor = flavor;

  // Coleções baseadas em environment (Pode ser ajustado conforme preferência)
  String get _perfumesColl => 'perfumes_${_flavor.name}';
  String get _articlesColl => 'articles_${_flavor.name}';
  String get _bannersColl => 'banners_${_flavor.name}';
  String get _configColl => 'config_${_flavor.name}';

  @override
  Future<List<Perfume>> getPerfumes() async {
    final snapshot = await _firestore.collection(_perfumesColl).get();
    return snapshot.docs
        .map((doc) => Perfume.fromMap(doc.data(), doc.id))
        .toList();
  }

  @override
  Future<List<EditorialArticle>> getArticles() async {
    final snapshot = await _firestore.collection(_articlesColl)
        .orderBy('date', descending: true)
        .get();
    return snapshot.docs
        .map((doc) => EditorialArticle.fromMap(doc.data(), doc.id))
        .toList();
  }

  @override
  Future<List<PromoBanner>> getBanners() async {
    final snapshot = await _firestore.collection(_bannersColl).get();
    return snapshot.docs
        .map((doc) => PromoBanner.fromMap(doc.data(), doc.id))
        .toList();
  }

  @override
  Future<Perfume> getWeeklyHighlight() async {
    final doc = await _firestore.collection(_configColl).doc('weekly_highlight').get();
    if (doc.exists && doc.data() != null) {
      return Perfume.fromMap(doc.data()!, doc.id);
    }
    throw Exception('Destaque da semana não configurado no Firestore.');
  }

  @override
  Future<void> addPerfume(Perfume perfume) async {
    await _firestore.collection(_perfumesColl).doc(perfume.id).set(perfume.toMap());
  }

  @override
  Future<void> deletePerfume(String id) async {
    await _firestore.collection(_perfumesColl).doc(id).delete();
  }

  @override
  Future<void> addArticle(EditorialArticle article) async {
    await _firestore.collection(_articlesColl)
        .doc(article.id.isEmpty ? null : article.id)
        .set(article.toMap());
  }

  @override
  Future<void> addBanner(PromoBanner banner) async {
    await _firestore.collection(_bannersColl)
        .doc(banner.id.isEmpty ? null : banner.id)
        .set(banner.toMap());
  }

  @override
  Future<void> updateWeeklyHighlight(Perfume perfume) async {
    await _firestore.collection(_configColl).doc('weekly_highlight').set(perfume.toMap());
  }
}
