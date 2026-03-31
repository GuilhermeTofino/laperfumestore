import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/perfume.dart';
import '../providers/catalog_provider.dart';
import '../providers/cart_provider.dart';
import 'catalog_page.dart';
import 'note_details_page.dart';
import 'cart_sheet.dart';
import 'package:la_perfume_store/core/presentation/widgets/responsive_layout.dart';
import '../providers/favorites_provider.dart';

class PerfumeDetailsPage extends ConsumerWidget {
  final Perfume perfume;
  final String? heroTag;

  const PerfumeDetailsPage({super.key, required this.perfume, this.heroTag});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ResponsiveLayout(
      mobile: _buildMobileView(context, ref),
      desktop: _buildDesktopView(context, ref),
    );
  }

  Widget _buildMobileView(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(context),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
              child: _buildMainContent(context, ref),
            ),
          ),
        ],
      ),
      bottomSheet: _buildBottomAction(context, ref),
    );
  }

  Widget _buildDesktopView(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      endDrawer: const Drawer(
        width: 450,
        child: CartSheet(),
      ),
      body: Row(
        children: [
          // Lado Esquerdo: Imagem Fixa e Imponente
          Expanded(
            child: Container(
              height: double.infinity,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: NetworkImage(perfume.imageUrl),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          // Lado Direito: Conteúdo de Texto e Narrativa
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 80, vertical: 60),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildMainContent(context, ref),
                  const SizedBox(height: 64),
                  _buildDesktopPurchaseSection(context, ref),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              perfume.brand.toUpperCase(),
              style: const TextStyle(
                fontSize: 14,
                letterSpacing: 4.0,
                fontWeight: FontWeight.w300,
                color: Colors.black54,
              ),
            ),
            const Spacer(),
            Consumer(
              builder: (context, ref, _) {
                final isFav = ref.watch(favoritesProvider.notifier).isFavorite(perfume.id);
                return IconButton(
                  icon: Icon(
                    isFav ? Icons.favorite : Icons.favorite_border,
                    color: isFav ? const Color(0xFFD4AF37) : Colors.black26,
                    size: 24,
                  ),
                  onPressed: () => ref.read(favoritesProvider.notifier).toggleFavorite(perfume),
                );
              },
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          perfume.name,
          style: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w400,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 32),
        const Text(
          'DESCRIÇÃO',
          style: TextStyle(
            fontSize: 12,
            letterSpacing: 2.0,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          perfume.description,
          style: TextStyle(
            fontSize: 16,
            height: 1.6,
            color: Colors.black.withOpacity(0.7),
            fontWeight: FontWeight.w300,
          ),
        ),
        const SizedBox(height: 48),
        _buildNotePyramid(context),
        const SizedBox(height: 64),
        _buildRelatedProducts(ref),
      ],
    );
  }

  Widget _buildDesktopPurchaseSection(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'INVESTIMENTO',
            style: TextStyle(
              fontSize: 10,
              letterSpacing: 2.0,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'R\$ ${perfume.price.toStringAsFixed(2)}',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w500,
              color: Color(0xFFD4AF37),
            ),
          ),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: () {
              ref.read(cartProvider.notifier).addItem(perfume);
              Scaffold.of(context).openEndDrawer();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 24),
              minimumSize: const Size(double.infinity, 0),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
            ),
            child: const Text('ADICIONAR À SACOLA'),
          ),
        ],
      ),
    );
  }

  Widget _buildRelatedProducts(WidgetRef ref) {
    final catalogState = ref.watch(catalogProvider);
    
    return catalogState.when(
      data: (perfumes) {
        final related = perfumes.where((p) => p.id != perfume.id).toList();
        if (related.isEmpty) return const SizedBox();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'VOCÊ TAMBÉM PODE GOSTAR',
              style: TextStyle(
                fontSize: 12,
                letterSpacing: 2.0,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 280,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: related.length,
                itemBuilder: (context, index) {
                  final p = related[index];
                  return Padding(
                    padding: const EdgeInsets.only(right: 16.0),
                    child: SizedBox(
                      width: 160,
                      child: PerfumeCard(
                        perfume: p,
                        heroTag: 'related_${p.id}',
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
      loading: () => const SizedBox(),
      error: (_, __) => const SizedBox(),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: MediaQuery.of(context).size.height * 0.5,
      pinned: true,
      elevation: 0,
      backgroundColor: Colors.white,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 20),
        onPressed: () => Navigator.pop(context),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Hero(
          tag: heroTag ?? 'perfume_${perfume.id}',
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.network(
                perfume.imageUrl,
                fit: BoxFit.cover,
              ),
              // Gradient sutil no topo para visibilidade dos ícones
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.center,
                      colors: [
                        Colors.black.withOpacity(0.1),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNotePyramid(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'PIRÂMIDE OLFATIVA',
          style: TextStyle(
            fontSize: 12,
            letterSpacing: 2.0,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 24),
        _NoteSection(label: 'NOTAS DE TOPO', notes: perfume.topNotes, icon: Icons.wb_sunny_outlined),
        const SizedBox(height: 24),
        _NoteSection(label: 'NOTAS DE CORAÇÃO', notes: perfume.middleNotes, icon: Icons.favorite_border),
        const SizedBox(height: 24),
        _NoteSection(label: 'NOTAS DE FUNDO', notes: perfume.baseNotes, icon: Icons.landscape_outlined),
      ],
    );
  }

  Widget _buildBottomAction(BuildContext context, WidgetRef ref) {
    return Container(
      padding: EdgeInsets.fromLTRB(24, 16, 24, MediaQuery.of(context).padding.bottom + 16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'VALOR ESTIMADO',
                  style: TextStyle(
                    fontSize: 9,
                    letterSpacing: 1.2,
                    color: Colors.black.withOpacity(0.4),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'R\$ ${perfume.price.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 2,
            child: Consumer(
              builder: (context, ref, _) {
                return ElevatedButton(
                  onPressed: () {
                    ref.read(cartProvider.notifier).addItem(perfume);
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (context) => const CartSheet(),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                    elevation: 0,
                  ),
                  child: const Text(
                    'RESERVAR AGORA',
                    style: TextStyle(
                      letterSpacing: 2.0,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _NoteSection extends StatelessWidget {
  final String label;
  final List<String> notes;
  final IconData icon;

  const _NoteSection({required this.label, required this.notes, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: const Color(0xFFD4AF37)),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 10,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.w600,
                  color: Colors.black45,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: notes.map((note) => InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => NoteDetailsPage(noteName: note),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(4),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade100),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      note,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w300,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                )).toList(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
