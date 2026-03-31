import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../domain/entities/perfume.dart';
import '../../providers/catalog_provider.dart';

class PerfumeForm extends ConsumerStatefulWidget {
  const PerfumeForm({super.key});

  @override
  ConsumerState<PerfumeForm> createState() => _PerfumeFormState();
}

class _PerfumeFormState extends ConsumerState<PerfumeForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _brandController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _imageUrlController = TextEditingController();
  final _topNotesController = TextEditingController();
  final _middleNotesController = TextEditingController();
  final _baseNotesController = TextEditingController();
  final _vibesController = TextEditingController();

  bool _isSaving = false;

  void _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final perfume = Perfume(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text,
      brand: _brandController.text,
      description: _descriptionController.text,
      price: double.tryParse(_priceController.text) ?? 0.0,
      imageUrl: _imageUrlController.text,
      topNotes: _topNotesController.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList(),
      middleNotes: _middleNotesController.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList(),
      baseNotes: _baseNotesController.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList(),
      vibes: _vibesController.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList(),
    );

    try {
      final repo = ref.read(catalogRepositoryProvider);
      await repo.addPerfume(perfume);

      ref.invalidate(catalogProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Fragrância adicionada com sucesso!')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Erro ao salvar: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'NOVA FRAGRÂNCIA',
          style: TextStyle(fontSize: 12, letterSpacing: 2),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              _buildField('Nome do Perfume', _nameController),
              _buildField('Marca', _brandController),
              _buildField('Descrição', _descriptionController, maxLines: 3),
              _buildField(
                'Preço (R\$)',
                _priceController,
                keyboardType: TextInputType.number,
              ),
              _buildField('URL da Imagem', _imageUrlController),
              _buildField(
                'Notas de Topo (separadas por vírgula)',
                _topNotesController,
              ),
              _buildField(
                'Notas de Coração (separadas por vírgula)',
                _middleNotesController,
              ),
              _buildField(
                'Notas de Base (separadas por vírgula)',
                _baseNotesController,
              ),
              _buildField(
                'Vibrações/Tags (separadas por vírgula)',
                _vibesController,
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  child: _isSaving
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          'PUBLICAR NO CATÁLOGO',
                          style: TextStyle(
                            letterSpacing: 2,
                            color: Colors.white,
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

  Widget _buildField(
    String label,
    TextEditingController controller, {
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            maxLines: maxLines,
            keyboardType: keyboardType,
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.grey[50],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(4),
                borderSide: BorderSide(color: Colors.grey[200]!),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(4),
                borderSide: BorderSide(color: Colors.grey[100]!),
              ),
            ),
            validator: (value) =>
                value == null || value.isEmpty ? 'Campo obrigatório' : null,
          ),
        ],
      ),
    );
  }
}
