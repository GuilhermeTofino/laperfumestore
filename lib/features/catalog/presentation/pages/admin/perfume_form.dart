import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:la_perfume_store/core/firebase/storage_service.dart';
import '../../../domain/entities/perfume.dart';
import '../../providers/catalog_provider.dart';

class PerfumeForm extends ConsumerStatefulWidget {
  final Perfume? initialPerfume;
  const PerfumeForm({super.key, this.initialPerfume});

  @override
  ConsumerState<PerfumeForm> createState() => _PerfumeFormState();
}

class _PerfumeFormState extends ConsumerState<PerfumeForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _brandController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _promoPriceController = TextEditingController();
  final _topNotesController = TextEditingController();
  final _middleNotesController = TextEditingController();
  final _baseNotesController = TextEditingController();
  final _vibesController = TextEditingController();

  XFile? _image;
  Uint8List? _imageBytes;
  String? _existingImageUrl;
  final _picker = ImagePicker();
  bool _isSaving = false;
  bool _isExclusive = false;
  bool _isReleased = true;

  @override
  void initState() {
    super.initState();
    if (widget.initialPerfume != null) {
      final p = widget.initialPerfume!;
      _nameController.text = p.name;
      _brandController.text = p.brand;
      _descriptionController.text = p.description;
      _priceController.text = p.price.toString();
      _promoPriceController.text = p.promoPrice?.toString() ?? '';
      _topNotesController.text = p.topNotes.join(', ');
      _middleNotesController.text = p.middleNotes.join(', ');
      _baseNotesController.text = p.baseNotes.join(', ');
      _vibesController.text = p.vibes.join(', ');
      _isExclusive = p.isExclusive;
      _isReleased = p.isReleased;
      _existingImageUrl = p.imageUrl;
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(
      source: source,
      imageQuality: 80,
      maxWidth: 1000,
    );

    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      setState(() {
        _image = pickedFile;
        _imageBytes = bytes;
      });
    }
  }

  void _showImageOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Galeria'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Câmera'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_image == null && _existingImageUrl == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, selecione uma foto.')),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final storageService = ref.read(storageServiceProvider);
      String imageUrl = _existingImageUrl ?? '';

      if (_image != null) {
        final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
        imageUrl = await storageService.uploadImage(
          bytes: _imageBytes!,
          fileName: fileName,
          folderName: 'perfumes',
        );
      }

      final perfume = Perfume(
        id: widget.initialPerfume?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text,
        brand: _brandController.text,
        description: _descriptionController.text,
        price: double.tryParse(_priceController.text) ?? 0.0,
        promoPrice: double.tryParse(_promoPriceController.text),
        imageUrl: imageUrl,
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
        isExclusive: _isExclusive,
        isReleased: _isReleased,
      );

      final repo = ref.read(catalogRepositoryProvider);
      await repo.addPerfume(perfume);

      ref.invalidate(catalogProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(widget.initialPerfume != null ? 'Edição salva!' : 'Fragrância adicionada!')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao salvar: $e')),
        );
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
        title: Text(
          widget.initialPerfume != null ? 'EDITAR FRAGRÂNCIA' : 'NOVA FRAGRÂNCIA',
          style: const TextStyle(fontSize: 12, letterSpacing: 2, fontWeight: FontWeight.bold),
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
              Row(
                children: [
                  Expanded(
                    child: _buildField(
                      'Preço (R\$)',
                      _priceController,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildField(
                      'Promoção (R\$)',
                      _promoPriceController,
                      keyboardType: TextInputType.number,
                      required: false,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _buildImagePicker(),
              const SizedBox(height: 24),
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
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          widget.initialPerfume != null ? 'SALVAR ALTERAÇÕES' : 'PUBLICAR NO CATÁLOGO',
                          style: const TextStyle(
                            letterSpacing: 2,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 24),
              SwitchListTile(
                title: const Text('EXCLUSIVO PARA MEMBROS'),
                subtitle: const Text('Apenas usuários logados verão este produto'),
                value: _isExclusive,
                onChanged: (val) => setState(() => _isExclusive = val),
                activeThumbColor: const Color(0xFFD4AF37),
                contentPadding: EdgeInsets.zero,
              ),
              SwitchListTile(
                title: const Text('PUBLICADO'),
                subtitle: const Text('Desative para salvar como rascunho (apenas admin vê)'),
                value: _isReleased,
                onChanged: (val) => setState(() => _isReleased = val),
                activeThumbColor: const Color(0xFFD4AF37),
                contentPadding: EdgeInsets.zero,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImagePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'FOTO DO PERFUME',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: Colors.black54,
          ),
        ),
        const SizedBox(height: 12),
        GestureDetector(
          onTap: _showImageOptions,
          child: Container(
            width: double.infinity,
            height: 200,
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: Colors.grey[200]!),
              image: _imageBytes != null
                  ? DecorationImage(
                      image: MemoryImage(_imageBytes!),
                      fit: BoxFit.cover,
                    )
                  : (_existingImageUrl != null)
                      ? DecorationImage(
                          image: NetworkImage(_existingImageUrl!),
                          fit: BoxFit.cover,
                        )
                      : null,
            ),
            child: (_image == null && _existingImageUrl == null)
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add_a_photo_outlined, color: Colors.grey[400]),
                      const SizedBox(height: 8),
                      Text(
                        'ADICIONAR FOTO',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey[400],
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  )
                : null,
          ),
        ),
      ],
    );
  }

  Widget _buildField(
    String label,
    TextEditingController controller, {
    int maxLines = 1,
    TextInputType? keyboardType,
    bool required = true,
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
            validator: required ? (value) => value == null || value.isEmpty ? 'Campo obrigatório' : null : null,
          ),
        ],
      ),
    );
  }
}
