import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:la_perfume_store/features/auth/presentation/providers/auth_provider.dart';
import 'perfume_form.dart';
import 'article_form.dart';
import 'banner_form.dart';

class AdminDashboardPage extends ConsumerWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    
    if (user == null) {
      return Scaffold(
        appBar: AppBar(backgroundColor: Colors.white, elevation: 0, foregroundColor: Colors.black),
        body: const Center(
          child: Text('ÁREA RESTRITA. POR FAVOR, FAÇA LOGIN.'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'PORTAL DO PROPRIETÁRIO',
          style: TextStyle(
            fontSize: 14,
            letterSpacing: 2.0,
            fontWeight: FontWeight.w300,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Gestão de Conteúdo',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w300,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 32),
            _buildAdminCard(
              context,
              title: 'Catálogo de Perfumes',
              subtitle: 'Adicionar novas fragrâncias e gerenciar estoque',
              icon: Icons.auto_awesome, 
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const PerfumeForm()),
              ),
            ),
            const SizedBox(height: 16),
            _buildAdminCard(
              context,
              title: 'O Jornal (Editorial)',
              subtitle: 'Publicar novas histórias e tendências',
              icon: Icons.article_outlined,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ArticleForm()),
              ),
            ),
            const SizedBox(height: 16),
            _buildAdminCard(
              context,
              title: 'Banners & Destaques',
              subtitle: 'Atualizar vitrine e promoções da home',
              icon: Icons.view_carousel_outlined,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const BannerForm()),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdminCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.grey[50],
          border: Border.all(color: Colors.grey[200]!),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Icon(icon, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.black26),
          ],
        ),
      ),
    );
  }
}
