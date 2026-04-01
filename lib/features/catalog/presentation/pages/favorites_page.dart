import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/favorites_provider.dart';
import 'catalog_page.dart';
import 'package:la_perfume_store/core/presentation/widgets/responsive_layout.dart';
import 'package:la_perfume_store/core/presentation/widgets/fade_in.dart';

class FavoritesPage extends ConsumerWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoritesProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'BIBLIOTECA',
          style: TextStyle(
            color: Colors.black,
            fontSize: 16,
            letterSpacing: 8.0,
            fontWeight: FontWeight.w300,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          // Fixed Premium Background
          Positioned.fill(
            child: Image.asset(
              'assets/images/welcome_bg.png',
              fit: BoxFit.cover,
            ),
          ),
          // Subtle Overlay
          Positioned.fill(
            child: Container(
              color: Colors.white.withValues(alpha: 0.3),
            ),
          ),
          favorites.isEmpty
              ? _buildEmptyState(context)
              : _buildFavoritesGrid(context, favorites),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: FadeIn(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'LPStore',
              style: TextStyle(
                fontSize: 24,
                letterSpacing: 12.0,
                color: Color(0xFFD4AF37),
                fontWeight: FontWeight.w300,
              ),
            ),
            const SizedBox(height: 48),
            const Text(
              'Sua biblioteca está vazia.',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w300,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Explore o catálogo e comece sua curadoria.',
              style: TextStyle(
                color: Colors.black.withValues(alpha: 0.4),
                fontWeight: FontWeight.w400,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 48),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'VOLTAR AO CATÁLOGO',
                style: TextStyle(
                  color: Colors.black,
                  letterSpacing: 4.0,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFavoritesGrid(BuildContext context, List<dynamic> favorites) {
    final isDesktop = ResponsiveLayout.isDesktop(context);
    final crossAxisCount = isDesktop ? 4 : 2;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 120, 24, 40),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              childAspectRatio: 0.65,
              crossAxisSpacing: 20,
              mainAxisSpacing: 24,
            ),
            itemCount: favorites.length,
            itemBuilder: (context, index) {
              final perfume = favorites[index];
              return FadeIn(
                delay: Duration(milliseconds: index * 100),
                child: PerfumeCard(
                  perfume: perfume,
                  heroTag: 'fav_${perfume.id}',
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
