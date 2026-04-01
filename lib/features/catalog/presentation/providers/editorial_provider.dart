import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/editorial_article.dart';
import 'catalog_provider.dart';

// Agora o editorialProvider também busca os dados de forma assíncrona do Firestore
final editorialProvider = FutureProvider.autoDispose<List<EditorialArticle>>((ref) async {
  final repo = ref.watch(catalogRepositoryProvider);
  return repo.getArticles();
});
