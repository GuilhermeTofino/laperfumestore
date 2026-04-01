import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:carousel_slider/carousel_slider.dart';
import '../providers/catalog_provider.dart';
import '../../domain/entities/perfume.dart';
import '../../domain/entities/promo_banner.dart';
import 'perfume_details_page.dart';
import 'note_details_page.dart';
import '../providers/cart_provider.dart';
import 'cart_sheet.dart';
import 'favorites_page.dart';
import 'quiz_page.dart';
import 'admin/admin_dashboard_page.dart';
import 'package:la_perfume_store/core/presentation/widgets/responsive_layout.dart';
import 'package:la_perfume_store/core/presentation/widgets/fade_in.dart';
import '../providers/favorites_provider.dart';
import '../providers/editorial_provider.dart';
import 'editorial_details_page.dart';
import '../../domain/entities/editorial_article.dart';
import 'package:la_perfume_store/features/auth/presentation/providers/auth_provider.dart';

class CatalogPage extends ConsumerWidget {
  const CatalogPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalogState = ref.watch(filteredCatalogProvider);
    final bannersState = ref.watch(homeBannersProvider);

    return Scaffold(
      drawer: _buildMobileDrawer(context),
      endDrawer: ResponsiveLayout.isDesktop(context)
          ? const Drawer(width: 450, child: CartSheet())
          : null,
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
            child: AppBar(
              title: const Text(
                'LPStore',
                style: TextStyle(
                  letterSpacing: 4.0,
                  fontWeight: FontWeight.w400,
                  fontSize: 24,
                  color: Color(0xFFD4AF37), // Dourado
                ),
              ),
              centerTitle: true,
              backgroundColor: Colors.white.withValues(alpha: 0.4),
              elevation: 0,
              leading: ResponsiveLayout.isMobile(context)
                  ? Builder(
                      builder: (context) => IconButton(
                        icon: const Icon(Icons.menu, color: Colors.black),
                        onPressed: () => Scaffold.of(context).openDrawer(),
                      ),
                    )
                  : null,
              actions: [
                if (ResponsiveLayout.isDesktop(context)) ...[
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const FavoritesPage(),
                        ),
                      );
                    },
                    child: const Text(
                      'BIBLIOTECA',
                      style: TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2.0,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () {},
                    child: const Text(
                      'COLEÇÕES',
                      style: TextStyle(
                        color: Colors.black54,
                        letterSpacing: 2.0,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const QuizPage(),
                        ),
                      );
                    },
                    child: const Text(
                      'EXPERIÊNCIA',
                      style: TextStyle(
                        color: Color(0xFFD4AF37),
                        letterSpacing: 2.0,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (ref.watch(currentUserProvider) == null)
                    TextButton(
                      onPressed: () => ref
                          .read(isGuestModeProvider.notifier)
                          .setGuestMode(false),
                      child: const Text(
                        'ENTRAR',
                        style: TextStyle(
                          color: Color(0xFFD4AF37),
                          letterSpacing: 2.0,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  const SizedBox(width: 24),
                ],
                Consumer(
                  builder: (context, ref, _) {
                    final cartItems = ref.watch(cartProvider);
                    return Badge(
                      label: Text(
                        cartItems.length.toString(),
                        style: const TextStyle(fontSize: 10),
                      ),
                      isLabelVisible: cartItems.isNotEmpty,
                      backgroundColor: const Color(0xFFD4AF37),
                      offset: const Offset(-8, 8),
                      child: IconButton(
                        icon: const Icon(
                          Icons.shopping_bag_outlined,
                          color: Color(0xFFD4AF37),
                        ),
                        onPressed: () => _showCartSheet(context),
                      ),
                    );
                  },
                ),
                const SizedBox(width: 16),
              ],
            ),
          ),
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
          // Subtle Overlay to ensure data readability
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withValues(alpha: 0.1),
                    Colors.white.withValues(alpha: 0.3),
                    Colors.white.withValues(alpha: 0.7),
                  ],
                ),
              ),
            ),
          ),
          // Main Scroll Content
          catalogState.when(
            data: (perfumes) =>
                _buildBody(context, ref, perfumes, bannersState),
            loading: () => const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFD4AF37)),
                strokeWidth: 2,
              ),
            ),
            error: (err, stack) =>
                Center(child: Text('Erro ao carregar catálogo: $err')),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    WidgetRef ref,
    List<Perfume> perfumes,
    AsyncValue<List<PromoBanner>> bannersState,
  ) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1400),
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // SliverTopPadding pra não sobrepor AppBar transparente
            SliverToBoxAdapter(
              child: SizedBox(
                height: MediaQuery.of(context).padding.top + kToolbarHeight,
              ),
            ),

            // 1. HERO CAROUSEL BANNER
            SliverToBoxAdapter(
              child: FadeIn(
                duration: const Duration(milliseconds: 1200),
                child: bannersState.when(
                  data: (banners) => _buildHeroCarousel(ref, banners),

                  loading: () => const SizedBox(
                    height: 350,
                    child: Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFFD4AF37),
                      ),
                    ),
                  ),
                  error: (err, _) => const SizedBox(),
                ),
              ),
            ),

            // 1.1 NOTAS OLFATIVAS
            SliverToBoxAdapter(
              child: FadeIn(
                delay: const Duration(milliseconds: 300),
                child: _buildOlfativeNotes(ref),
              ),
            ),

            // 2. TÍTULO DE NOVIDADES
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 40, 24, 20),
              sliver: SliverToBoxAdapter(
                child: FadeIn(
                  delay: const Duration(milliseconds: 500),
                  child: const Text(
                    'LANÇAMENTOS',
                    style: TextStyle(
                      fontSize: 16,
                      letterSpacing: 6.0,
                      fontWeight: FontWeight.w300,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ),
            ),

            // 3. HORIZONTAL LIST (NOVIDADES)
            SliverToBoxAdapter(
              child: FadeIn(
                delay: const Duration(milliseconds: 600),
                child: SizedBox(
                  height: 320,
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    itemCount: perfumes.length > 5 ? 5 : perfumes.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 16.0, bottom: 20),
                        child: AspectRatio(
                          aspectRatio: 0.65,
                          child: PerfumeCard(
                            perfume: perfumes[index],
                            heroTag: 'launch_${perfumes[index].id}',
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),

            // 4. O JORNAL (EDITORIAL)
            SliverToBoxAdapter(
              child: FadeIn(
                delay: const Duration(milliseconds: 700),
                child: _buildEditorialSection(context, ref),
              ),
            ),

            // 4.1 WEEKLY HIGHLIGHT (EDITORIAL)
            SliverToBoxAdapter(child: _buildWeeklyHighlight(context, ref)),

            // 4.2 SEÇÃO DE BUSCA E FILTROS SENSORIAIS
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 60, 24, 20),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSearchBar(ref),
                    const SizedBox(height: 24),
                    _buildSensoryVibeBar(ref),
                  ],
                ),
              ),
            ),

            // 5. GRID DE PRODUTOS
            SliverPadding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 8.0,
              ),
              sliver: SliverLayoutBuilder(
                builder: (context, constraints) {
                  final width = MediaQuery.of(context).size.width;
                  int crossAxisCount = 2;
                  double childAspectRatio = 0.65;

                  if (width > 1200) {
                    crossAxisCount = 5;
                    childAspectRatio = 0.7;
                  } else if (width > 800) {
                    crossAxisCount = 4;
                    childAspectRatio = 0.68;
                  } else if (width > 600) {
                    crossAxisCount = 3;
                    childAspectRatio = 0.65;
                  }

                  if (perfumes.isEmpty) {
                    return const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.search_off,
                              size: 48,
                              color: Colors.black12,
                            ),
                            SizedBox(height: 16),
                            Text(
                              'NENHUMA FRAGRÂNCIA ENCONTRADA',
                              style: TextStyle(
                                letterSpacing: 2.0,
                                fontSize: 12,
                                color: Colors.black38,
                                fontWeight: FontWeight.w300,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return SliverGrid(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      childAspectRatio: childAspectRatio,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 24,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => PerfumeCard(
                        perfume: perfumes[index],
                        heroTag: 'catalog_${perfumes[index].id}',
                      ),
                      childCount: perfumes.length,
                    ),
                  );
                },
              ),
            ),

            // Espaço final
            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar(WidgetRef ref) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Colors.white.withValues(alpha: 0.4)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: TextField(
            onChanged: (val) =>
                ref.read(searchQueryProvider.notifier).update(val),
            decoration: const InputDecoration(
              hintText: 'BUSCAR FRAGRÂNCIA OU MARCA...',
              hintStyle: TextStyle(
                letterSpacing: 2.0,
                fontSize: 11,
                color: Colors.black38,
              ),
              prefixIcon: Icon(Icons.search, color: Colors.black26, size: 20),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSensoryVibeBar(WidgetRef ref) {
    final vibes = ref.watch(sensoryVibesProvider);
    final selectedVibes = ref.watch(selectedVibesProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'FILTRAR POR SENSAÇÃO',
          style: TextStyle(
            fontSize: 10,
            letterSpacing: 1.5,
            fontWeight: FontWeight.w600,
            color: Colors.black45,
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 36,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: vibes.length,
            itemBuilder: (context, index) {
              final vibe = vibes[index];
              final isSelected = selectedVibes.contains(vibe);

              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: FilterChip(
                  label: Text(
                    vibe.toUpperCase(),
                    style: TextStyle(
                      fontSize: 10,
                      letterSpacing: 1.0,
                      color: isSelected ? Colors.white : Colors.black87,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.w400,
                    ),
                  ),
                  selected: isSelected,
                  onSelected: (selected) {
                    ref.read(selectedVibesProvider.notifier).toggle(vibe);
                  },
                  backgroundColor: Colors.white,
                  selectedColor: const Color(0xFFD4AF37),
                  checkmarkColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                    side: BorderSide(
                      color: isSelected
                          ? Colors.transparent
                          : Colors.grey.shade200,
                    ),
                  ),
                  showCheckmark: false,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _showCartSheet(BuildContext context) {
    if (ResponsiveLayout.isDesktop(context)) {
      Scaffold.of(context).openEndDrawer();
    } else {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => const CartSheet(),
      );
    }
  }

  Widget _buildHeroCarousel(WidgetRef ref, List<PromoBanner> banners) {
    return CarouselSlider(
      options: CarouselOptions(
        height: 400.0,
        autoPlay: true,
        autoPlayInterval: const Duration(seconds: 5),
        autoPlayAnimationDuration: const Duration(milliseconds: 1200),
        autoPlayCurve: Curves.easeInOutSine,
        viewportFraction: 1.0,
        enlargeCenterPage: false,
      ),
      items: banners.map((banner) {
        return Builder(
          builder: (BuildContext context) {
            return Container(
              width: MediaQuery.of(context).size.width,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: NetworkImage(banner.imageUrl),
                  fit: BoxFit.cover,
                  colorFilter: ColorFilter.mode(
                    Colors.black.withValues(alpha: 0.35),
                    BlendMode.darken,
                  ),
                ),
              ),
              child: Stack(
                children: [
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          banner.title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            letterSpacing: 4.0,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          banner.subtitle,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xFFD4AF37), // Dourado
                            fontSize: 16,
                            fontWeight: FontWeight.w300,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 32),
                        OutlinedButton(
                          onPressed: () {},
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(
                              color: Colors.white,
                              width: 1.0,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 40,
                              vertical: 16,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(0),
                            ),
                          ),
                          child: const Text(
                            'DESCUBRA',
                            style: TextStyle(letterSpacing: 2.0),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (ref.watch(isAdminProvider))
                    Positioned(
                      top: 100, // Debaixo do AppBar
                      right: 20,
                      child: IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.white70,
                        ),
                        onPressed: () => _confirmDelete(
                          context,
                          ref,
                          title: 'Excluir Banner',
                          content:
                              'Tem certeza que deseja remover este banner da home?',
                          onConfirm: () async {
                            await ref
                                .read(catalogRepositoryProvider)
                                .deleteBanner(banner.id);
                            ref.invalidate(homeBannersProvider);
                          },
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        );
      }).toList(),
    );
  }

  Widget _buildOlfativeNotes(WidgetRef ref) {
    final notes = ref.watch(olfativeNotesProvider);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
            child: Text(
              'EXPLORE POR NOTAS',
              style: TextStyle(
                fontSize: 12,
                letterSpacing: 2.0,
                fontWeight: FontWeight.w600,
                color: Colors.black45,
              ),
            ),
          ),
          SizedBox(
            height: 50,
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: notes.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              NoteDetailsPage(noteName: notes[index]),
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.grey.shade200),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                    ),
                    child: Text(
                      notes[index].toUpperCase(),
                      style: const TextStyle(
                        fontSize: 11,
                        letterSpacing: 1.2,
                        color: Colors.black87,
                        fontWeight: FontWeight.w400,
                      ),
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

  Widget _buildWeeklyHighlight(BuildContext context, WidgetRef ref) {
    final highlightAsync = ref.watch(weeklyHighlightProvider);

    return highlightAsync.when(
      data: (highlight) => Container(
        margin: const EdgeInsets.symmetric(vertical: 40),
        height: 400,
        width: double.infinity,
        child: Stack(
          children: [
            // Background Image
            Positioned.fill(
              child: Hero(
                tag: 'weekly_${highlight.id}',
                child: Image.network(highlight.imageUrl, fit: BoxFit.cover),
              ),
            ),
            // Gradient Overlay
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.7),
                      Colors.black.withValues(alpha: 0.1),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            // Text Content (Asymmetric)
            Positioned(
              left: 24,
              bottom: 60,
              right: 24,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD4AF37),
                      borderRadius: BorderRadius.circular(2),
                    ),
                    child: const Text(
                      'DESTAQUE DA SEMANA',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    highlight.name.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 42,
                      fontWeight: FontWeight.w300,
                      letterSpacing: 4.0,
                    ),
                  ),
                  Text(
                    highlight.brand.toUpperCase(),
                    style: const TextStyle(
                      color: Color(0xFFD4AF37),
                      fontSize: 14,
                      letterSpacing: 3.0,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const SizedBox(
                    height: 10,
                  ), // Reduced spacing without description
                  ClipRRect(
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.1),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.2),
                          ),
                        ),
                        child: TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => PerfumeDetailsPage(
                                  perfume: highlight,
                                  heroTag: 'weekly_${highlight.id}',
                                ),
                              ),
                            );
                          },
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 32,
                              vertical: 16,
                            ),
                          ),
                          child: const Text(
                            'RESERVAR AGORA',
                            style: TextStyle(
                              color: Colors.white,
                              letterSpacing: 2.0,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      loading: () =>
          const SizedBox(), // Esconde enquanto carrega para evitar "pulo" de layout se for vazio
      error: (err, _) => const SizedBox(),
    );
  }

  Widget _buildEditorialSection(BuildContext context, WidgetRef ref) {
    final editorialAsync = ref.watch(editorialProvider);

    return editorialAsync.when(
      data: (articles) {
        if (articles.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 40, 24, 20),
              child: Text(
                'O JORNAL',
                style: TextStyle(
                  fontSize: 16,
                  letterSpacing: 6.0,
                  fontWeight: FontWeight.w300,
                ),
              ),
            ),
            SizedBox(
              height: 250,
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: articles.length,
                itemBuilder: (context, index) {
                  final article = articles[index];
                  return _EditorialCard(article: article);
                },
              ),
            ),
          ],
        );
      },
      loading: () => const SizedBox(),
      error: (err, _) => const SizedBox(),
    );
  }

  Widget _buildMobileDrawer(BuildContext context) {
    return Consumer(
      builder: (context, ref, _) {
        final user = ref.watch(currentUserProvider);
        return Drawer(
          child: Container(
            color: Colors.white,
            child: Column(
              children: [
                DrawerHeader(
                  decoration: const BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage('assets/images/welcome_bg.png'),
                      fit: BoxFit.cover,
                    ),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'LPStore',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w300,
                            letterSpacing: 10.0,
                            color: Color(0xFFD4AF37),
                          ),
                        ),
                        if (user != null) ...[
                          const SizedBox(height: 12),
                          Text(
                            (user.displayName ?? user.email).toUpperCase(),
                            style: const TextStyle(
                              fontSize: 9,
                              color: Colors.black45,
                              letterSpacing: 2.0,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (user == null)
                  ListTile(
                    title: const Text(
                      'ENTRAR',
                      style: TextStyle(
                        letterSpacing: 2.0,
                        color: Color(0xFFD4AF37),
                      ),
                    ),
                    leading: const Icon(Icons.login, color: Color(0xFFD4AF37)),
                    onTap: () {
                      Navigator.pop(context);
                      ref
                          .read(isGuestModeProvider.notifier)
                          .setGuestMode(false);
                    },
                  )
                else
                  ListTile(
                    title: const Text(
                      'SAIR',
                      style: TextStyle(
                        letterSpacing: 2.0,
                        color: Colors.black45,
                      ),
                    ),
                    leading: const Icon(Icons.logout, color: Colors.black45),
                    onTap: () async {
                      Navigator.pop(context);
                      ref
                          .read(isGuestModeProvider.notifier)
                          .setGuestMode(false);
                      await ref.read(authRepositoryProvider).signOut();
                    },
                  ),
                const Divider(),
                ListTile(
                  title: const Text(
                    'MINHA BIBLIOTECA',
                    style: TextStyle(letterSpacing: 2.0),
                  ),
                  leading: const Icon(Icons.favorite_border),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const FavoritesPage()),
                    );
                  },
                ),
                ListTile(
                  title: const Text(
                    'COLEÇÕES',
                    style: TextStyle(letterSpacing: 2.0),
                  ),
                  leading: const Icon(Icons.auto_awesome_mosaic_outlined),
                  onTap: () => Navigator.pop(context),
                ),
                ListTile(
                  title: const Text(
                    'ENCONTRE SUA ESSÊNCIA',
                    style: TextStyle(
                      letterSpacing: 2.0,
                      color: Color(0xFFD4AF37),
                    ),
                  ),
                  leading: const Icon(
                    Icons.psychology_outlined,
                    color: Color(0xFFD4AF37),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const QuizPage()),
                    );
                  },
                ),
                if (user != null && ref.watch(isAdminProvider)) ...[
                  const Spacer(),
                  const Divider(),
                  ListTile(
                    title: const Text(
                      'ÁREA DO PROPRIETÁRIO',
                      style: TextStyle(
                        letterSpacing: 2.0,
                        fontSize: 11,
                        color: Colors.black45,
                      ),
                    ),
                    leading: const Icon(
                      Icons.admin_panel_settings_outlined,
                      color: Colors.black45,
                      size: 20,
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AdminDashboardPage(),
                        ),
                      );
                    },
                  ),
                ] else
                  const Spacer(),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }
}

class PerfumeCard extends StatefulWidget {
  final Perfume perfume;
  final String? heroTag;

  const PerfumeCard({super.key, required this.perfume, this.heroTag});

  @override
  State<PerfumeCard> createState() => _PerfumeCardState();
}

class _PerfumeCardState extends State<PerfumeCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PerfumeDetailsPage(
                perfume: widget.perfume,
                heroTag: widget.heroTag ?? 'perfume_${widget.perfume.id}',
              ),
            ),
          );
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
          transform: Matrix4.translationValues(0, _isHovered ? -8.0 : 0.0, 0),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withValues(alpha: 0.4)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: _isHovered ? 0.08 : 0.02),
                blurRadius: _isHovered ? 20 : 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Image Section
                  Expanded(
                    flex: 4,
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(12),
                      ),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Container(color: const Color(0xFFFAFAFA)),
                          Hero(
                            tag:
                                widget.heroTag ??
                                'perfume_${widget.perfume.id}',
                            child: Image.network(
                              widget.perfume.imageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  const Center(
                                    child: Icon(
                                      Icons.image_not_supported,
                                      color: Colors.black26,
                                    ),
                                  ),
                            ),
                          ),
                          // Badges (Exclusive/Draft/Promo)
                          if (widget.perfume.isExclusive ||
                              !widget.perfume.isReleased ||
                              widget.perfume.promoPrice != null)
                            Positioned(
                              top: 12,
                              left: 12,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (!widget.perfume.isReleased)
                                    _buildBadge('RASCUNHO', Colors.grey[800]!),
                                  if (widget.perfume.isExclusive)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 4.0),
                                      child: _buildBadge(
                                        'EXCLUSIVO',
                                        const Color(0xFF4A4A4A),
                                      ),
                                    ),
                                  if (widget.perfume.promoPrice != null)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 4.0),
                                      child: _buildBadge(
                                        'OFERTA',
                                        const Color(0xFFD4AF37),
                                      ),
                                    ),
                                ],
                              ),
                            ),

                          // Favorite Icon
                          Positioned(
                            top: 8,
                            right: 8,
                            child: Consumer(
                              builder: (context, ref, _) {
                                final isFav = ref
                                    .watch(favoritesProvider.notifier)
                                    .isFavorite(widget.perfume.id);
                                final isAdmin = ref.watch(isAdminProvider);

                                return Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (isAdmin)
                                      IconButton(
                                        icon: const Icon(
                                          Icons.delete_outline,
                                          color: Colors.black26,
                                          size: 20,
                                        ),
                                        onPressed: () => _confirmDelete(
                                          context,
                                          ref,
                                          title: 'Excluir Fragrância',
                                          content:
                                              'Deseja remover "${widget.perfume.name}" permanentemente?',
                                          onConfirm: () async {
                                            await ref
                                                .read(catalogRepositoryProvider)
                                                .deletePerfume(
                                                  widget.perfume.id,
                                                );
                                            ref.invalidate(catalogProvider);
                                          },
                                        ),
                                      ),
                                    IconButton(
                                      icon: Icon(
                                        isFav
                                            ? Icons.favorite
                                            : Icons.favorite_border,
                                        color: isFav
                                            ? const Color(0xFFD4AF37)
                                            : Colors.black12,
                                        size: 20,
                                      ),
                                      onPressed: () => ref
                                          .read(favoritesProvider.notifier)
                                          .toggleFavorite(widget.perfume),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),

                          // Hover Overlay (Show Add to Cart)
                          AnimatedOpacity(
                            duration: const Duration(milliseconds: 250),
                            opacity: _isHovered ? 1.0 : 0.0,
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                  colors: [
                                    Colors.black.withValues(alpha: 0.4),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                              alignment: Alignment.bottomCenter,
                              padding: const EdgeInsets.all(12),
                              child: Consumer(
                                builder: (context, ref, _) {
                                  return GestureDetector(
                                    onTap: () {
                                      ref
                                          .read(cartProvider.notifier)
                                          .addItem(widget.perfume);
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            '${widget.perfume.name} adicionado à sua seleção',
                                          ),
                                          backgroundColor: const Color(
                                            0xFFD4AF37,
                                          ),
                                          duration: const Duration(seconds: 2),
                                          action: SnackBarAction(
                                            label: 'VER',
                                            textColor: Colors.white,
                                            onPressed: () =>
                                                _showCartSheet(context),
                                          ),
                                        ),
                                      );
                                    },
                                    child: const Text(
                                      'ADICIONAR',
                                      style: TextStyle(
                                        color: Color(0xFFD4AF37),
                                        letterSpacing: 2.0,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 12,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Info Section
                  Expanded(
                    flex: 3,
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            widget.perfume.brand.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 10,
                              letterSpacing: 1.5,
                              color: Colors.black54,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            widget.perfume.name,
                            style: const TextStyle(
                              fontSize: 15,
                              color: Colors.black87,
                              fontWeight: FontWeight.w400,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'R\$ ${widget.perfume.price.toStringAsFixed(2)}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: widget.perfume.promoPrice != null
                                      ? Colors.black26
                                      : Colors.black54,
                                  decoration: widget.perfume.promoPrice != null
                                      ? TextDecoration.lineThrough
                                      : null,
                                  fontWeight: FontWeight.w300,
                                ),
                              ),
                              if (widget.perfume.promoPrice != null) ...[
                                const SizedBox(width: 8),
                                Text(
                                  'R\$ ${widget.perfume.promoPrice!.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFFD4AF37),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 10),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(2),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 8,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.0,
        ),
      ),
    );
  }

  void _showCartSheet(BuildContext context) {
    if (ResponsiveLayout.isDesktop(context)) {
      Scaffold.of(context).openEndDrawer();
    } else {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => const CartSheet(),
      );
    }
  }
}

class _EditorialCard extends StatelessWidget {
  final EditorialArticle article;
  const _EditorialCard({required this.article});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => EditorialDetailsPage(article: article),
          ),
        );
      },
      child: Container(
        width: 320,
        margin: const EdgeInsets.only(right: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          image: DecorationImage(
            image: NetworkImage(article.imageUrl),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.black.withValues(alpha: 0.35),
              BlendMode.darken,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Stack(
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    article.category.toUpperCase(),
                    style: const TextStyle(
                      color: Color(0xFFD4AF37),
                      fontSize: 10,
                      letterSpacing: 2.0,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    article.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w300,
                      height: 1.2,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
              Consumer(
                builder: (context, ref, _) {
                  if (!ref.watch(isAdminProvider)) return const SizedBox();
                  return Positioned(
                    top: 0,
                    right: 0,
                    child: IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Colors.white70,
                        size: 20,
                      ),
                      onPressed: () => _confirmDelete(
                        context,
                        ref,
                        title: 'Excluir Artigo',
                        content: 'Remover este artigo do Jornal?',
                        onConfirm: () async {
                          await ref
                              .read(catalogRepositoryProvider)
                              .deleteArticle(article.id);
                          ref.invalidate(editorialProvider);
                        },
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> _confirmDelete(
  BuildContext context,
  WidgetRef ref, {
  required String title,
  required String content,
  required Future<void> Function() onConfirm,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(
        title,
        style: const TextStyle(
          letterSpacing: 1.0,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
      content: Text(content, style: const TextStyle(fontSize: 14)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text(
            'CANCELAR',
            style: TextStyle(
              color: Colors.black54,
              fontSize: 12,
              letterSpacing: 1,
            ),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text(
            'EXCLUIR',
            style: TextStyle(
              color: Colors.red,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
        ),
      ],
    ),
  );

  if (result == true) {
    try {
      await onConfirm();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Item removido com sucesso.')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Erro ao excluir: $e')));
      }
    }
  }
}
