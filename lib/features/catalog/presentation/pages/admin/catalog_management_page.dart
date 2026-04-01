import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:la_perfume_store/features/catalog/domain/entities/perfume.dart';
import 'package:la_perfume_store/features/catalog/presentation/providers/catalog_provider.dart';
import 'perfume_form.dart';



class CatalogManagementPage extends ConsumerStatefulWidget {
  const CatalogManagementPage({super.key});

  @override
  ConsumerState<CatalogManagementPage> createState() => _CatalogManagementPageState();
}

class _CatalogManagementPageState extends ConsumerState<CatalogManagementPage> {
  String _searchQuery = '';
  final _searchController = TextEditingController();

  void _confirmDelete(BuildContext context, WidgetRef ref, Perfume perfume) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('EXCLUIR FRAGRÂNCIA', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
        content: Text('Tem certeza que deseja remover ${perfume.name} do catálogo?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCELAR', style: TextStyle(color: Colors.black54)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await ref.read(catalogRepositoryProvider).deletePerfume(perfume.id);
              ref.invalidate(catalogProvider);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Item removido.')),
                );
              }
            },
            child: const Text('EXCLUIR', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _setAsHighlight(WidgetRef ref, Perfume perfume) async {
    try {
      await ref.read(catalogRepositoryProvider).updateWeeklyHighlight(perfume);
      ref.invalidate(weeklyHighlightProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${perfume.name} agora é o Destaque da Semana!')),
        );
      }
    } catch (e) {
       if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao definir destaque: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final catalogState = ref.watch(catalogProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'MEU CATÁLOGO',
          style: TextStyle(fontSize: 12, letterSpacing: 2, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const PerfumeForm()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              onChanged: (val) => setState(() => _searchQuery = val.toLowerCase()),
              decoration: InputDecoration(
                hintText: 'BUSCAR NO MEU CATÁLOGO...',
                hintStyle: const TextStyle(fontSize: 10, letterSpacing: 1.2),
                prefixIcon: const Icon(Icons.search, size: 18),
                filled: true,
                fillColor: Colors.grey[50],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey[100]!),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey[100]!),
                ),
              ),
            ),
          ),
          Expanded(
            child: catalogState.when(
              data: (perfumes) {
                final filtered = perfumes.where((p) {
                  return p.name.toLowerCase().contains(_searchQuery) ||
                         p.brand.toLowerCase().contains(_searchQuery);
                }).toList();

                if (filtered.isEmpty) {
                  return const Center(child: Text('Nenhum perfume encontrado.'));
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  separatorBuilder: (context, index) => const Divider(height: 32),
                  itemBuilder: (context, index) {
                    final p = filtered[index];
                    return _buildManagementItem(context, ref, p);
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator(color: Colors.black)),
              error: (err, _) => Center(child: Text('Erro ao carregar catálogo: $err')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildManagementItem(BuildContext context, WidgetRef ref, Perfume p) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Image thumbnail
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(4),
            image: DecorationImage(
              image: NetworkImage(p.imageUrl),
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(width: 16),
        // Info
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      p.name.toUpperCase(),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ),
                  if (!p.isReleased)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(2)),
                      child: const Text('RASCUNHO', style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold)),
                    ),
                ],
              ),
              Text(
                p.brand,
                style: TextStyle(color: Colors.grey[600], fontSize: 11),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    'R\$ ${p.price.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      decoration: p.promoPrice != null ? TextDecoration.lineThrough : null,
                      color: p.promoPrice != null ? Colors.grey : Colors.black,
                    ),
                  ),
                  if (p.promoPrice != null) ...[
                    const SizedBox(width: 8),
                    Text(
                      'R\$ ${p.promoPrice!.toStringAsFixed(2)}',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFFD4AF37)),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),
              // Actions
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _ActionButton(
                    label: 'EDITAR',
                    icon: Icons.edit_outlined,
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => PerfumeForm(initialPerfume: p)),
                    ),
                  ),
                  _ActionButton(
                    label: 'DESTAQUE',
                    icon: Icons.star_outline,
                    onPressed: () => _setAsHighlight(ref, p),
                  ),
                  _ActionButton(
                    label: 'EXCLUIR',
                    icon: Icons.delete_outline,
                    color: Colors.red.withValues(alpha: 0.1),
                    textColor: Colors.red,
                    onPressed: () => _confirmDelete(context, ref, p),
                  ),
                  _ActionButton(
                    label: p.isReleased ? 'OCULTAR' : 'PUBLICAR',
                    icon: p.isReleased ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                    onPressed: () async {
                      final updated = Perfume(
                        id: p.id,
                        name: p.name,
                        brand: p.brand,
                        description: p.description,
                        price: p.price,
                        promoPrice: p.promoPrice,
                        imageUrl: p.imageUrl,
                        topNotes: p.topNotes,
                        middleNotes: p.middleNotes,
                        baseNotes: p.baseNotes,
                        vibes: p.vibes,
                        occasions: p.occasions,
                        isExclusive: p.isExclusive,
                        isReleased: !p.isReleased,
                      );
                      await ref.read(catalogRepositoryProvider).addPerfume(updated);
                      ref.invalidate(catalogProvider);
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final Color? color;
  final Color? textColor;

  const _ActionButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.color,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(4),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: color ?? Colors.grey[50],
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: color?.withValues(alpha: 0.2) ?? Colors.grey[200]!),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: textColor ?? Colors.black87),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
                color: textColor ?? Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
