import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:la_perfume_store/core/firebase/storage_service.dart';
import 'package:la_perfume_store/features/catalog/domain/entities/olfative_note.dart';
import 'package:la_perfume_store/features/catalog/presentation/providers/catalog_provider.dart';

class NoteMetadataForm extends ConsumerStatefulWidget {
  final String noteName;
  final OlfativeNote? initialMetadata;

  const NoteMetadataForm({
    super.key,
    required this.noteName,
    this.initialMetadata,
  });

  @override
  ConsumerState<NoteMetadataForm> createState() => _NoteMetadataFormState();
}

class _NoteMetadataFormState extends ConsumerState<NoteMetadataForm> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  
  XFile? _image;
  Uint8List? _imageBytes;
  String? _existingImageUrl;
  final _picker = ImagePicker();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialMetadata != null) {
      _descriptionController.text = widget.initialMetadata!.description;
      _existingImageUrl = widget.initialMetadata!.imageUrl;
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
        final fileName = 'note_${widget.noteName}_${DateTime.now().millisecondsSinceEpoch}.jpg';
        imageUrl = await storageService.uploadImage(
          bytes: _imageBytes!,
          fileName: fileName,
          folderName: 'notes',
        );
      }

      final note = OlfativeNote(
        name: widget.noteName,
        description: _descriptionController.text,
        imageUrl: imageUrl,
      );

      final repo = ref.read(catalogRepositoryProvider);
      await repo.saveOlfativeNote(note);

      ref.invalidate(olfativeNotesMetadataProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Metadados da nota salvos com sucesso!')),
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
          'GESTÃO DA NOTA: ${widget.noteName.toUpperCase()}',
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildField('História / Descrição da Nota', _descriptionController, maxLines: 6),
              const SizedBox(height: 8),
              _buildImagePicker(),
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
                      : const Text(
                          'SALVAR METADADOS',
                          style: TextStyle(letterSpacing: 2, color: Colors.white),
                        ),
                ),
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
          'FOTO ARTÍSTICA DA NOTA',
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
            height: 250,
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
