import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/perfume.dart';
import '../../domain/entities/promo_banner.dart';
import '../../domain/entities/olfative_note.dart';
import '../../domain/repositories/catalog_repository.dart';
import '../../data/repositories/firestore_catalog_repository.dart';
import 'package:la_perfume_store/flavors.dart';

// Provider do Repositório
final catalogRepositoryProvider = Provider<CatalogRepository>((ref) {
  return FirestoreCatalogRepository(flavor: F.appFlavor);
});

// Banners da Home
final homeBannersProvider = FutureProvider<List<PromoBanner>>((ref) async {
  final repo = ref.watch(catalogRepositoryProvider);
  return repo.getBanners();
});

// Destaque da Semana
final weeklyHighlightProvider = FutureProvider<Perfume>((ref) async {
  final repo = ref.watch(catalogRepositoryProvider);
  return repo.getWeeklyHighlight();
});

// Catálogo Principal
final catalogProvider = FutureProvider<List<Perfume>>((ref) async {
  final repo = ref.watch(catalogRepositoryProvider);
  return repo.getPerfumes();
});

// Filtros e Busca (Mantidos Sincronizados com o catalogProvider)
final filteredCatalogProvider = Provider<AsyncValue<List<Perfume>>>((ref) {
  final catalogAsync = ref.watch(catalogProvider);
  final searchQuery = ref.watch(searchQueryProvider).toLowerCase();
  final selectedVibes = ref.watch(selectedVibesProvider);

  return catalogAsync.whenData((perfumes) {
    return perfumes.where((perfume) {
      final matchesSearch = perfume.name.toLowerCase().contains(searchQuery) ||
          perfume.brand.toLowerCase().contains(searchQuery);
      
      final matchesVibes = selectedVibes.isEmpty ||
          selectedVibes.any((vibe) => perfume.vibes.contains(vibe));

      return matchesSearch && matchesVibes;
    }).toList();
  });
});

// --- Outros Providers Estáticos (Ou que podem ser movidos para o Repositório no futuro) ---

final noteDetailsProvider = Provider.family<OlfativeNote, String>((ref, noteName) {
  // Mantemos estático por enquanto até haver necessidade de CMS para notas
  final Map<String, OlfativeNote> details = {
    'Oud': const OlfativeNote(
      name: 'Oud',
      description: 'O segredo mais bem guardado do Oriente...',
      imageUrl: 'https://images.unsplash.com/photo-1615486511262-e7df96944033?q=80&w=800&auto=format&fit=crop',
    ),
    // ... reduzi para brevidade
  };

  return details[noteName] ?? OlfativeNote(
    name: noteName,
    description: 'Uma nota olfativa preciosa.',
    imageUrl: 'https://images.unsplash.com/photo-1512207739352-32a84976722c?q=80&w=800&auto=format&fit=crop',
  );
});

final olfativeNotesProvider = Provider<List<String>>((ref) {
  return ['Oud', 'Bergamota', 'Rosa', 'Âmbar', 'Cardamomo', 'Florais', 'Amadeirados'];
});

final sensoryVibesProvider = Provider<List<String>>((ref) {
  return ['Enigmático', 'Solar', 'Sedução', 'Fresco', 'Poderoso', 'Minimalista', 'Majestoso', 'Opulento'];
});

class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';
  void update(String query) => state = query;
}

final searchQueryProvider = NotifierProvider<SearchQueryNotifier, String>(SearchQueryNotifier.new);

class SelectedVibesNotifier extends Notifier<List<String>> {
  @override
  List<String> build() => [];
  
  void toggle(String vibe) {
    if (state.contains(vibe)) {
      state = state.where((v) => v != vibe).toList();
    } else {
      state = [...state, vibe];
    }
  }
}

final selectedVibesProvider = NotifierProvider<SelectedVibesNotifier, List<String>>(SelectedVibesNotifier.new);
