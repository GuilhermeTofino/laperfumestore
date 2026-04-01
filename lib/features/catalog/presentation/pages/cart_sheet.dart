import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:la_perfume_store/core/presentation/widgets/responsive_layout.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/catalog_provider.dart';
import '../providers/cart_provider.dart';

class CartSheet extends ConsumerWidget {
  const CartSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartItems = ref.watch(cartProvider);
    final totalPrice = ref.read(cartProvider.notifier).totalValue;
    final storeConfigAsync = ref.watch(storeConfigProvider);

    final isDesktop = ResponsiveLayout.isDesktop(context);

    return Container(
      constraints: isDesktop ? const BoxConstraints(maxWidth: 450) : null,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: isDesktop ? BorderRadius.zero : const BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        mainAxisSize: isDesktop ? MainAxisSize.max : MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'SUA SELEÇÃO',
                style: TextStyle(
                  fontSize: 18,
                  letterSpacing: 4.0,
                  fontWeight: FontWeight.w300,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, size: 20),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 32),

          // Items List
          if (cartItems.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 60.0),
              child: Center(
                child: Text(
                  'Sua sacola está vazia.',
                  style: TextStyle(
                    color: Colors.black38,
                    fontWeight: FontWeight.w300,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            )
          else
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: cartItems.length,
                separatorBuilder: (context, index) => const Divider(height: 48, color: Color(0xFFF5F5F5)),
                itemBuilder: (context, index) {
                  final item = cartItems[index];
                  return Row(
                    children: [
                      // Product Image
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          image: DecorationImage(
                            image: NetworkImage(item.perfume.imageUrl),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(width: 20),
                      // Details
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.perfume.brand.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 10,
                                letterSpacing: 1.5,
                                color: Colors.black45,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item.perfume.name,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'R\$ ${item.perfume.price.toStringAsFixed(2)}',
                              style: const TextStyle(
                                color: Color(0xFFD4AF37),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Remove Action
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline, color: Colors.black12, size: 20),
                        onPressed: () => ref.read(cartProvider.notifier).removeItem(item.id),
                      ),
                    ],
                  );
                },
              ),
            ),

          const SizedBox(height: 48),

          // Footer
          if (cartItems.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'VALOR ESTIMADO',
                  style: TextStyle(
                    fontSize: 12,
                    letterSpacing: 1.5,
                    color: Colors.black54,
                    fontWeight: FontWeight.w300,
                  ),
                ),
                Text(
                  'R\$ ${totalPrice.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: cartItems.isEmpty || storeConfigAsync.isLoading 
                ? null 
                : () {
                    storeConfigAsync.when(
                      data: (config) {
                        final whatsapp = config['whatsapp'] as String?;
                        if (whatsapp == null || whatsapp.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Número de atendimento não configurado.')),
                          );
                        } else {
                          _launchWhatsApp(cartItems, totalPrice, whatsapp, context);
                        }
                      },
                      loading: () {}, // Handled by onPressed being null
                      error: (err, _) => ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Erro ao carregar configurações: $err')),
                      ),
                    );
                  },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 20),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                elevation: 0,
              ),
              child: storeConfigAsync.isLoading
                ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Text(
                    'FINALIZAR RESERVA POR WHATSAPP',
                    style: TextStyle(
                      letterSpacing: 2.0,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _launchWhatsApp(List<dynamic> items, double total, String phone, BuildContext context) async {
    String message = "✨ *Reserva Exclusiva - Le Perfume Store*\n\n";
    message += "Olá! Gostaria de solicitar a reserva dos seguintes itens da minha curadoria:\n\n";
    
    for (var item in items) {
      message += "▫️ *${item.perfume.brand}* - ${item.perfume.name}\n";
    }
    
    message += "\n*Valor Total Estimado:* R\$ ${total.toStringAsFixed(2)}\n\n";
    message += "Como podemos prosseguir com o atendimento personalizado?";
    
    // Links wa.me funcionam melhor para redundância entre App e Web
    final uri = Uri.parse("https://wa.me/$phone?text=${Uri.encodeComponent(message)}");
    
    try {
      // No modo externalApplication ele tenta abrir o app e cai no browser se falhar
      final launched = await launchUrl(
        uri, 
        mode: LaunchMode.externalApplication,
      );
      
      if (!launched && context.mounted) {
        throw 'Não foi possível detectar o WhatsApp.';
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao abrir WhatsApp: $e')),
        );
      }
    }
  }
}
