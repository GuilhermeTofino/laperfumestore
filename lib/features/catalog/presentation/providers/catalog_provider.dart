import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/perfume.dart';
import '../../domain/entities/promo_banner.dart';
import '../../domain/entities/olfative_note.dart';
import '../../domain/repositories/catalog_repository.dart';
import '../../data/repositories/firestore_catalog_repository.dart';
import 'package:la_perfume_store/flavors.dart';
import 'package:la_perfume_store/features/auth/presentation/providers/auth_provider.dart';

// Provider do Repositório
final catalogRepositoryProvider = Provider<CatalogRepository>((ref) {
  return FirestoreCatalogRepository(flavor: F.appFlavor);
});

// Configurações da Loja (WhatsApp, etc.)
final storeConfigProvider = FutureProvider.autoDispose<Map<String, dynamic>>((ref) async {
  final repo = ref.watch(catalogRepositoryProvider);
  return repo.getStoreConfig();
});

// Banners da Home
final homeBannersProvider = FutureProvider.autoDispose<List<PromoBanner>>((ref) async {
  final repo = ref.watch(catalogRepositoryProvider);
  return repo.getBanners();
});

// Destaque da Semana
final weeklyHighlightProvider = FutureProvider.autoDispose<Perfume>((ref) async {
  final repo = ref.watch(catalogRepositoryProvider);
  return repo.getWeeklyHighlight();
});

// Catálogo Principal
final catalogProvider = FutureProvider.autoDispose<List<Perfume>>((ref) async {
  final repo = ref.watch(catalogRepositoryProvider);
  return repo.getPerfumes();
});

// Filtros e Busca (Mantidos Sincronizados com o catalogProvider)
final filteredCatalogProvider = Provider.autoDispose<AsyncValue<List<Perfume>>>((ref) {
  final catalogAsync = ref.watch(catalogProvider);
  final searchQuery = ref.watch(searchQueryProvider).toLowerCase();
  final selectedVibes = ref.watch(selectedVibesProvider);
  final user = ref.watch(currentUserProvider);
  final isAdmin = ref.watch(isAdminProvider);

  return catalogAsync.whenData((perfumes) {
    return perfumes.where((perfume) {
      // 1. Filtro de Busca
      final matchesSearch = perfume.name.toLowerCase().contains(searchQuery) ||
          perfume.brand.toLowerCase().contains(searchQuery);
      
      // 2. Filtro de Sensações
      final matchesVibes = selectedVibes.isEmpty ||
          selectedVibes.any((vibe) => perfume.vibes.contains(vibe));

      // 3. Regras de Negócio por Papel (RBAC)
      bool isVisible = false;

      if (isAdmin) {
        // Admin vê tudo (incluindo rascunhos não publicados)
        isVisible = true;
      } else if (user != null) {
        // Membro logado vê apenas o que está publicado (mesmo se for exclusivo)
        isVisible = perfume.isReleased;
      } else {
        // Visitante não logado vê apenas o que está publicado E NÃO é exclusivo
        isVisible = perfume.isReleased && !perfume.isExclusive;
      }

      return matchesSearch && matchesVibes && isVisible;
    }).toList();
  });
});

// --- Outros Providers Estáticos (Ou que podem ser movidos para o Repositório no futuro) ---

// Metadados de Notas Olfativas (Imagens e Descrições)
final olfativeNotesMetadataProvider = FutureProvider.autoDispose<List<OlfativeNote>>((ref) async {
  final repo = ref.watch(catalogRepositoryProvider);
  return repo.getOlfativeNotes();
});

final noteDetailsProvider = Provider.autoDispose.family<OlfativeNote, String>((ref, noteName) {
  final metadataState = ref.watch(olfativeNotesMetadataProvider);
  
  return metadataState.maybeWhen(
    data: (notes) {
      return notes.firstWhere(
        (n) => n.name == noteName,
        orElse: () => OlfativeNote(
          name: noteName,
          description: 'Uma nota olfativa preciosa deste perfume.',
          imageUrl: 'https://images.unsplash.com/photo-1512207739352-32a84976722c?q=80&w=800&auto=format&fit=crop',
        ),
      );
    },
    orElse: () => OlfativeNote(
      name: noteName,
      description: 'Uma nota olfativa preciosa.',
      imageUrl: 'https://images.unsplash.com/photo-1512207739352-32a84976722c?q=80&w=800&auto=format&fit=crop',
    ),
  );
});

final olfativeNotesProvider = Provider.autoDispose<List<String>>((ref) {
  final catalogAsync = ref.watch(catalogProvider);
  return catalogAsync.maybeWhen(
    data: (perfumes) {
      final released = perfumes.where((p) => p.isReleased).toList();
      final notes = <String>{};
      for (final p in released) {
        notes.addAll(p.topNotes);
        notes.addAll(p.middleNotes);
        notes.addAll(p.baseNotes);
      }
      final sorted = notes.toList()..sort();
      return sorted;
    },
    orElse: () => [],
  );
});

final sensoryVibesProvider = Provider.autoDispose<List<String>>((ref) {
  final catalogAsync = ref.watch(catalogProvider);
  return catalogAsync.maybeWhen(
    data: (perfumes) {
      final released = perfumes.where((p) => p.isReleased).toList();
      final vibes = <String>{};
      for (final p in released) {
        vibes.addAll(p.vibes);
      }
      final sorted = vibes.toList()..sort();
      return sorted;
    },
    orElse: () => [],
  );
});

final availableBrandsProvider = Provider.autoDispose<List<String>>((ref) {
  final catalogAsync = ref.watch(catalogProvider);
  return catalogAsync.maybeWhen(
    data: (perfumes) {
      final released = perfumes.where((p) => p.isReleased).toList();
      final brands = released.map((p) => p.brand).toSet().toList();
      brands.sort();
      return brands;
    },
    orElse: () => [],
  );
});


class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';
  void update(String query) => state = query;
}

final searchQueryProvider = NotifierProvider.autoDispose<SearchQueryNotifier, String>(SearchQueryNotifier.new);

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

final selectedVibesProvider = NotifierProvider.autoDispose<SelectedVibesNotifier, List<String>>(SelectedVibesNotifier.new);
