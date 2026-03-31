import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/catalog_provider.dart';
import 'catalog_page.dart';
import 'package:la_perfume_store/core/presentation/widgets/responsive_layout.dart';

class NoteDetailsPage extends ConsumerWidget {
  final String noteName;

  const NoteDetailsPage({super.key, required this.noteName});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final noteDetails = ref.watch(noteDetailsProvider(noteName));
    final catalogState = ref.watch(catalogProvider);

    return ResponsiveLayout(
      mobile: _buildMobileView(context, noteDetails, catalogState),
      desktop: _buildDesktopView(context, noteDetails, catalogState),
    );
  }

  Widget _buildMobileView(BuildContext context, dynamic noteDetails, AsyncValue<List<dynamic>> catalogState) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(context, noteDetails),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: _buildMainContent(noteDetails, catalogState),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopView(BuildContext context, dynamic noteDetails, AsyncValue<List<dynamic>> catalogState) {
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
      body: Row(
        children: [
          // Lado Esquerdo: Imagem da Nota
          Expanded(
            child: Container(
              height: double.infinity,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: NetworkImage(noteDetails.imageUrl),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          // Lado Direito: História e Perfumes
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 80, vertical: 60),
              child: _buildMainContent(noteDetails, catalogState),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent(dynamic noteDetails, AsyncValue<List<dynamic>> catalogState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          noteDetails.name.toUpperCase(),
          style: const TextStyle(
            fontSize: 48,
            letterSpacing: 8.0,
            fontWeight: FontWeight.w200,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 32),
        const Text(
          'A HISTÓRIA DA NOTA',
          style: TextStyle(
            fontSize: 12,
            letterSpacing: 2.0,
            fontWeight: FontWeight.bold,
            color: Color(0xFFD4AF37),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          noteDetails.description,
          style: TextStyle(
            fontSize: 18,
            height: 1.8,
            fontWeight: FontWeight.w300,
            color: Colors.black.withOpacity(0.8),
          ),
        ),
        const SizedBox(height: 48),
        _buildRelatedPerfumes(catalogState),
        const SizedBox(height: 60),
      ],
    );
  }

  Widget _buildAppBar(BuildContext context, dynamic note) {
    return SliverAppBar(
      expandedHeight: 350,
      pinned: true,
      elevation: 0,
      backgroundColor: Colors.white,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
        onPressed: () => Navigator.pop(context),
      ),
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          note.name.toUpperCase(),
          style: const TextStyle(
            color: Colors.white,
            letterSpacing: 4.0,
            fontSize: 16,
            fontWeight: FontWeight.w300,
          ),
        ),
        centerTitle: true,
        background: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              note.imageUrl,
              fit: BoxFit.cover,
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Colors.black.withOpacity(0.6),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRelatedPerfumes(AsyncValue<dynamic> catalogState) {
    return catalogState.when(
      data: (perfumes) {
        final filtered = (perfumes as List).where((p) {
          final pObj = p as dynamic;
          return pObj.topNotes.contains(noteName) || 
                 pObj.middleNotes.contains(noteName) || 
                 pObj.baseNotes.contains(noteName);
        }).toList();

        if (filtered.isEmpty) return const SizedBox();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'FRAGRÂNCIAS COM ESTA NOTA',
              style: TextStyle(
                fontSize: 12,
                letterSpacing: 2.0,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 320,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 16.0),
                    child: SizedBox(
                      width: 180,
                      child: PerfumeCard(perfume: filtered[index]),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => const SizedBox(),
    );
  }
}
